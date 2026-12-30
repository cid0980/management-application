/// THE DISCOUNT SHEET
///
/// One discount, in rupees or as a percent of [DiscountSheet.max], never
/// more than it, always with a reason. Used for a whole bill on a sale and
/// for the charge when a repaired phone is handed back. Returns the amount in
/// rupees and the reason.
library;

import 'big_box.dart';
import 'easy_numbers.dart';

import 'package:flutter/material.dart';

import '../../domain/common/money.dart';
import '../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../l10n/l10n.dart';
import '../theme/form_look.dart';
import 'input_rules.dart';
import 'input_sheet.dart';
import 'shop_ui.dart';

/// How the discount is typed: in rupees, as a percent of the bill, or as
/// the price agreed.
enum DiscountTyped { rupees, percent, finalPrice }

class DiscountSheet extends StatefulWidget {
  const DiscountSheet({
    super.key,
    required this.max,
    this.title,
    this.finalPrice = false,
    this.cost,
    this.tooLow,
    this.amount = 0,
    this.reason = '',
    this.onBack,
    this.kind = DiscountTyped.rupees,
    this.typed = 0,
    this.reportKind = false,
  });

  /// How the discount on now was typed, and the number typed (the percent
  /// or the price agreed): it opens as it was given.
  final DiscountTyped kind;
  final num typed;

  /// Pop how it was typed too: (rupees, reason, [DiscountTyped], number
  /// typed), so a bill can keep a percent a percent when its lines change.
  /// Otherwise (rupees, reason).
  final bool reportKind;

  /// Offer "Final price" too: the price agreed at the counter is typed and
  /// the discount worked out (the bill, 2026-12-23).
  final bool finalPrice;

  /// What the goods cost the shop, to say what profit is left. Null: not
  /// known, or the person may not see it, and nothing is said.
  final num? cost;

  /// For a person who may not see [cost] (flow review 23): whether the total
  /// left is under what the shop paid. Answers yes or no only, so the cost
  /// is never in this sheet; they read "This price is too low. Ask the
  /// owner." in the spot where [cost] would say how far below it is. Null:
  /// nothing is said.
  final bool Function(num after)? tooLow;

  /// The discount already on, to change it.
  final num amount;
  final String reason;

  /// Back to the list this was opened from; null shows no way back.
  final VoidCallback? onBack;

  /// The sheet's heading; the whole-bill one when not given.
  final String? title;

  /// What the lines come to: the discount cannot be more.
  final num max;

  @override
  State<DiscountSheet> createState() => DiscountSheetState();
}

class DiscountSheetState extends State<DiscountSheet> {
  late final _amount = _box(
    widget.kind != DiscountTyped.rupees && widget.typed > 0
        ? formatIndianNumber(widget.typed)
        : widget.amount > 0
        ? formatIndianNumber(widget.amount)
        : '',
  );

  /// With commas while typing, in a form that has them.
  TextEditingController _box(String text) => context.bigTyping
      ? MoneyBoxController(text: text)
      : TextEditingController(text: text);
  late final _why = TextEditingController(text: widget.reason);
  String? _amountError;
  String? _whyError;

  /// Typed in rupees, as a percent of the bill, or as the price agreed.
  late DiscountTyped _kind =
      widget.kind != DiscountTyped.rupees && widget.typed > 0
      ? widget.kind
      : DiscountTyped.rupees;

  /// The discount in rupees, whichever way it was typed.
  num get _rupees {
    final typed = asAmount(_amount.text);
    return switch (_kind) {
      DiscountTyped.rupees => typed,
      DiscountTyped.percent => (widget.max * typed / 100).roundToDouble(),
      // An empty box is no answer yet, not a price of nothing.
      DiscountTyped.finalPrice =>
        _amount.text.trim().isEmpty ? 0 : roundMoney(widget.max - typed),
    };
  }

  @override
  void dispose() {
    _amount.dispose();
    _why.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final off = _rupees;
    final after = (widget.max - off).clamp(0, widget.max);
    final left = widget.cost == null ? null : roundMoney(after - widget.cost!);
    return InputSheet(
      title: Text(widget.title ?? l10n.billDiscountButton),
      closable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // In rupees, or as a part of the bill: "10% off" is how it is
          // often said at the counter.
          ChoiceRow<DiscountTyped>(
            key: const Key('bill-discount-kind'),
            values: [
              DiscountTyped.rupees,
              DiscountTyped.percent,
              if (widget.finalPrice) DiscountTyped.finalPrice,
            ],
            selected: _kind,
            labelOf: (k) => switch (k) {
              DiscountTyped.rupees => l10n.billDiscountRupees,
              DiscountTyped.percent => l10n.billDiscountPercent,
              DiscountTyped.finalPrice => l10n.finalPrice,
            },
            keyOf: (k) => Key('bill-discount-${k.name}'),
            onPicked: (k) => setState(() {
              // The number does not carry over: 500 typed as rupees read as
              // 500% once switched, and a price is not a discount.
              if (k != _kind) _amount.clear();
              _kind = k;
              _amountError = null;
            }),
          ),
          const SizedBox(height: 18),
          BigBox(
            controller: _amount,
            child: TextField(
              key: const Key('bill-discount-amount'),
              controller: _amount,
              autofocus: true,
              keyboardType: moneyKeyboard,
              inputFormatters: moneyInputFor(_amount),
              decoration: InputDecoration(
                label: FieldLabel(switch (_kind) {
                  DiscountTyped.rupees => l10n.billDiscountAmount,
                  DiscountTyped.percent => l10n.billDiscountPercent,
                  DiscountTyped.finalPrice => l10n.finalPrice,
                }, required: true),
                prefixIcon: _kind == DiscountTyped.percent
                    ? null
                    : const Icon(Icons.currency_rupee, size: 20),
                suffixText: _kind == DiscountTyped.percent ? '%' : null,
                errorText: _amountError,
              ),
              onChanged: (_) => setState(() => _amountError = null),
            ),
          ),
          if (off > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.billDiscountNewTotal(rupees(off), rupees(after)),
                key: const Key('bill-discount-new-total'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          if (left != null && off > 0)
            Text(
              left < 0
                  ? l10n.belowCost(rupees(-left))
                  : l10n.profitLeft(rupees(left)),
              key: const Key('bill-discount-profit'),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: left < 0
                    ? Theme.of(context).colorScheme.error
                    : context.look.accentInk,
              ),
            )
          // Under cost, for a person who may not see it: no amount.
          else if (left == null &&
              off > 0 &&
              (widget.tooLow?.call(after) ?? false))
            Text(
              l10n.priceTooLowAskOwner,
              key: const Key('bill-discount-too-low'),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          const SizedBox(height: 20),
          BigBox(
            controller: _why,
            child: TextField(
              key: const Key('bill-discount-why'),
              controller: _why,
              decoration: InputDecoration(
                label: FieldLabel(l10n.billDiscountWhy, required: true),
                errorText: _whyError,
              ),
              onChanged: (_) {
                if (_whyError != null) setState(() => _whyError = null);
              },
            ),
          ),
          PickRow(
            keyPrefix: 'bill-discount-why',
            typed: _why.text,
            values: [
              l10n.reasonRegularCustomer,
              l10n.reasonBargained,
              l10n.reasonRoundOff,
            ],
            onPicked: (v) => setState(() {
              _why.text = v;
              _whyError = null;
            }),
          ),
        ],
      ),
      actions: [
        if (widget.onBack case final back?)
          TextButton(
            key: const Key('bill-discount-back'),
            onPressed: back,
            child: Text(l10n.wizBack),
          ),
        FilledButton(
          key: const Key('bill-discount-save'),
          onPressed: () {
            final a = _rupees;
            setState(() {
              _amountError = a <= 0
                  ? (_kind == DiscountTyped.finalPrice
                        ? l10n.finalPriceBelow(rupees(widget.max))
                        : l10n.amountNeeded)
                  : a > widget.max
                  ? l10n.billDiscountTooMuch(rupees(widget.max))
                  : null;
              _whyError = _why.text.trim().isEmpty
                  ? l10n.billDiscountNeedWhy
                  : null;
            });
            if (_amountError != null || _whyError != null) return;
            Navigator.of(context).pop(
              widget.reportKind
                  ? (a, _why.text.trim(), _kind, asAmount(_amount.text))
                  : (a, _why.text.trim()),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
