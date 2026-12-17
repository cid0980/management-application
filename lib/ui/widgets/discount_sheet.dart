/// THE DISCOUNT SHEET
///
/// One discount, in rupees or as a percent of [DiscountSheet.max], never
/// more than it, always with a reason. Used for a whole bill on a sale and
/// for the charge when a repaired phone is handed back. Returns the amount in
/// rupees and the reason.
library;

import 'package:flutter/material.dart';

import '../../domain/common/money.dart';
import '../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../l10n/l10n.dart';
import 'input_rules.dart';
import 'input_sheet.dart';
import 'shop_ui.dart';

class DiscountSheet extends StatefulWidget {
  const DiscountSheet({super.key, required this.max, this.title});

  /// The sheet's heading; the whole-bill one when not given.
  final String? title;

  /// What the lines come to: the discount cannot be more.
  final num max;

  @override
  State<DiscountSheet> createState() => DiscountSheetState();
}

class DiscountSheetState extends State<DiscountSheet> {
  final _amount = TextEditingController();
  final _why = TextEditingController();
  String? _amountError;
  String? _whyError;

  /// Typed as a percent of the bill rather than in rupees (the design).
  bool _percent = false;

  /// The discount in rupees, whichever way it was typed.
  num get _rupees {
    final typed = asAmount(_amount.text);
    return _percent ? (widget.max * typed / 100).roundToDouble() : typed;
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
    return InputSheet(
      title: Text(widget.title ?? l10n.billDiscountButton),
      closable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // In rupees, or as a part of the bill: "10% off" is how it is
          // often said at the counter.
          ChoiceRow<bool>(
            key: const Key('bill-discount-kind'),
            values: const [false, true],
            selected: _percent,
            labelOf: (p) =>
                p ? l10n.billDiscountPercent : l10n.billDiscountRupees,
            keyOf: (p) => Key('bill-discount-${p ? 'percent' : 'rupees'}'),
            onPicked: (p) => setState(() {
              _percent = p;
              _amountError = null;
            }),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('bill-discount-amount'),
            controller: _amount,
            autofocus: true,
            keyboardType: moneyKeyboard,
            inputFormatters: moneyInput(),
            decoration: InputDecoration(
              label: FieldLabel(l10n.billDiscountAmount, required: true),
              prefixIcon: _percent
                  ? null
                  : const Icon(Icons.currency_rupee, size: 20),
              suffixText: _percent ? '%' : null,
              errorText: _amountError,
            ),
            onChanged: (_) => setState(() => _amountError = null),
          ),
          if (asAmount(_amount.text) > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.billDiscountNewTotal(
                  rupees(_rupees),
                  rupees((widget.max - _rupees).clamp(0, widget.max)),
                ),
                key: const Key('bill-discount-new-total'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          const SizedBox(height: 10),
          TextField(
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
        FilledButton(
          key: const Key('bill-discount-save'),
          onPressed: () {
            final a = _rupees;
            setState(() {
              _amountError = a <= 0
                  ? l10n.amountNeeded
                  : a > widget.max
                  ? l10n.billDiscountTooMuch(rupees(widget.max))
                  : null;
              _whyError = _why.text.trim().isEmpty
                  ? l10n.billDiscountNeedWhy
                  : null;
            });
            if (_amountError != null || _whyError != null) return;
            Navigator.of(context).pop((a, _why.text.trim()));
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
