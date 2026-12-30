import 'big_box.dart';

import 'package:flutter/material.dart';

import '../../domain/settings/shop_settings.dart';
import '../../l10n/l10n.dart';
import 'card_charge_picker.dart';
import 'input_rules.dart';
import 'input_sheet.dart';
import 'pay_fields.dart';
import 'pay_row.dart';
import 'shop_ui.dart';

/// THE ONE SHEET FOR MONEY TAKEN OR PAID (flow review 40, change A)
///
/// How much, with "All ₹X" under the box when there is a balance ([owed]),
/// and how it was paid ([PayRow]: Cash, UPI, Card, Split). Collect on a bill,
/// Collect all on Due payments and the customer page, a repair's balance, a
/// repair's advance, Pay seller, Pay supplier and Pay outside labour (joined
/// 2026-12-29, owner) all open this one sheet, so
/// a fix to one is a fix to all of them. It used to be written once per page
/// and the copies drifted (card charges were fixed in one and not another).
///
/// Nothing is filled in for them (owner, 2026-12-24): the amount box starts
/// empty. How it was paid starts on the shop's usual way to pay when the
/// owner set one in Settings (owner, 2026-12-29), else nothing is picked. A
/// split is each part as its own payment; whatever is not typed stays owed.
///
/// What it gives back: one payment, or the cash part and the UPI part of a
/// split, each as [MoneyTaken]. Null when closed.
///
/// Open it with `showInputSheet(askBeforeClose: true)`: it asks before it
/// closes with something typed (flow review 47).
class MoneySheet extends StatefulWidget {
  const MoneySheet({
    super.key,
    required this.name,
    required this.title,
    required this.amountLabel,
    required this.check,
    required this.confirm,
    this.subtitle,
    this.help,
    this.intro,
    this.above,
    this.alsoCheck,
    this.owed,
    this.amountRequired = false,
    this.amountIcon = false,
    this.amountHelper,
    this.autofocus = false,
    this.confirmKey,
    this.confirmIcon,
    this.cancel = false,
    this.settings,
    this.cardCharge = true,
    this.chargeOf,
    this.split = true,
    this.moneyOut = false,
    this.keyOf,
    this.rowKey,
    this.initial,
  });

  /// Starts the keys: `'<name>-amount'`, `'<name>-fill'`, `'<name>-method-Cash'`,
  /// `'<name>-split-Cash'`, `'<name>-confirm'`.
  final String name;
  final String title;
  final String? subtitle;

  /// Behind the (i) beside the title.
  final String? help;

  /// A line over the amount ("Ravi: ₹3,000 still owed").
  final String? intro;

  /// A box of the page's own over the amount: who is paid.
  final Widget? above;

  /// Asked on save about [above]: false when it is not right. The page says
  /// what is wrong under its own box.
  final bool Function()? alsoCheck;

  /// The balance: "All ₹X" fills it, and a split says what stays owed. Null
  /// where there is no balance (an advance).
  final num? owed;

  final String amountLabel;
  final bool amountRequired;
  final bool amountIcon;
  final String? amountHelper;
  final bool autofocus;

  /// The amount's problem in the page's own words (nothing typed, more than
  /// is owed), or null. Asked of the whole amount, the two parts of a split
  /// added up.
  final String? Function(num amount) check;

  final String confirm;
  final Key? confirmKey;
  final IconData? confirmIcon;

  /// A Cancel button beside the main one.
  final bool cancel;

  /// For the card charge.
  final ShopSettings? settings;

  /// Ask which card by card: money coming in.
  final bool cardCharge;

  /// The card charge on an amount at a rate, over the bills it pays.
  final num Function(num amount, num pct)? chargeOf;

  final bool split;

  /// Money going out: what a split leaves is "still to pay", not "due".
  final bool moneyOut;

  final Key Function(String way)? keyOf;
  final Key? rowKey;

  /// A starting way of paying in place of the shop's usual way to pay
  /// ([PayChoice.usual]). No page passes one today.
  final String? initial;

  @override
  State<MoneySheet> createState() => _MoneySheetState();
}

class _MoneySheetState extends State<MoneySheet> {
  /// Empty: "All ₹X" under it fills the whole balance (owner, 2026-12-24).
  final _amount = TextEditingController();

  /// Starts on the shop's usual way to pay (owner, 2026-12-29), by card
  /// with its kind where the kind is asked.
  late final PayChoice _pay;

  @override
  void initState() {
    super.initState();
    // Read here, not on first use: a sheet closed untouched would first
    // read it in dispose, when the settings can no longer be looked up.
    _pay = widget.initial != null
        ? PayChoice(initial: widget.initial)
        : PayChoice.usual(
            widget.settings ?? shopSettingsOf(context),
            askKind: widget.cardCharge,
          );
  }

  /// Said in the sheet, with what was typed kept.
  String? _error;
  String? _methodError;

  @override
  void dispose() {
    _amount.dispose();
    _pay.dispose();
    super.dispose();
  }

  bool get _typed =>
      _amount.text.trim().isNotEmpty ||
      _pay.cash.text.trim().isNotEmpty ||
      _pay.upi.text.trim().isNotEmpty ||
      _pay.noteText.isNotEmpty;

  void _save() {
    final aboveIsRight = widget.alsoCheck?.call() ?? true;
    final amount = _pay.amountFrom(_amount);
    final problem = widget.check(amount);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    final howPaid = _pay.problem(
      context,
      settings: widget.settings,
      cardCharge: widget.cardCharge,
    );
    if (howPaid != null) {
      setState(() => _methodError = howPaid);
      return;
    }
    if (!aboveIsRight) return;
    final List<MoneyTaken> taken = _pay.taken(
      amount,
      widget.cardCharge ? widget.settings : null,
    );
    Navigator.of(context).pop(taken);
  }

  @override
  Widget build(BuildContext context) {
    final owed = widget.owed;
    final field = BigBox(
      controller: _amount,
      child: TextField(
        key: Key('${widget.name}-amount'),
        controller: _amount,
        autofocus: widget.autofocus,
        textInputAction: TextInputAction.next,
        keyboardType: moneyKeyboard,
        inputFormatters: moneyInput(),
        onChanged: (_) => setState(() => _error = null),
        decoration: InputDecoration(
          // A plain name where the page had one, a starred one where the
          // page marked it needed: each sheet looks as it did.
          labelText: widget.amountRequired ? null : widget.amountLabel,
          label: widget.amountRequired
              ? FieldLabel(widget.amountLabel, required: true)
              : null,
          prefixIcon: widget.amountIcon
              ? const Icon(Icons.currency_rupee, size: 20)
              : null,
          errorText: _error,
          helperText: widget.amountHelper,
        ),
      ),
    );
    final chargeOf = widget.chargeOf;
    return AskBeforeClose(
      typed: () => _typed,
      child: InputSheet(
        title: Text(widget.title),
        subtitle: widget.subtitle,
        help: widget.help,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.intro case final intro?) ...[
              Text(intro),
              const SizedBox(height: 12),
            ],
            if (widget.above case final above?) ...[
              above,
              const SizedBox(height: 6),
            ],
            PayRow(
              name: widget.name,
              choice: _pay,
              amount: _amount,
              amountBox: owed != null && owed > 0
                  ? AmountWithAll(
                      amount: owed,
                      controller: _amount,
                      allKey: Key('${widget.name}-fill'),
                      onFilled: () => setState(() => _error = null),
                      field: field,
                    )
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: field,
                    ),
              split: widget.split,
              keyOf: widget.keyOf,
              rowKey: widget.rowKey,
              settings: widget.settings,
              cardCharge: widget.cardCharge,
              chargeOf: chargeOf == null
                  ? null
                  : (pct) => chargeOf(_pay.amountFrom(_amount), pct),
              error: _methodError,
              amountError: _error,
              leftOf: owed == null
                  ? null
                  : widget.moneyOut
                  ? stillToPay(context, owed)
                  : staysDue(context, owed),
              onChanged: () => setState(() {
                _error = null;
                _methodError = null;
              }),
            ),
          ],
        ),
        actions: [
          if (widget.cancel)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.l10n.cancel),
            ),
          if (widget.confirmIcon case final icon?)
            FilledButton.icon(
              key: widget.confirmKey ?? Key('${widget.name}-confirm'),
              onPressed: _save,
              icon: Icon(icon),
              label: Text(widget.confirm),
            )
          else
            FilledButton(
              key: widget.confirmKey ?? Key('${widget.name}-confirm'),
              onPressed: _save,
              child: Text(widget.confirm),
            ),
        ],
      ),
    );
  }
}
