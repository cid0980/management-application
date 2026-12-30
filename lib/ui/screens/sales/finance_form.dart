import '../../widgets/big_box.dart';
import '../../widgets/easy_numbers.dart';

import 'package:flutter/material.dart';

import '../../../domain/common/money.dart';
import '../../../domain/sales/payment_methods.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../../l10n/value_labels.dart';
import '../../theme/app_theme.dart';
import '../../theme/form_look.dart';
import '../../widgets/field_help.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/pay_row.dart';
import '../../widgets/search_dropdown.dart';
import '../../widgets/small_form.dart';

/// What is on a financed bill besides its items. [company] is empty until one
/// is tapped; [down] is the whole down payment, also when it is a split.
typedef FinanceTyped = ({
  String company,
  String down,
  String? downWay,
  String downCash,
  String downUpi,
  String ref,
  bool noRef,
});

/// FINANCE, IN A SMALL FORM OVER THE BILL (owner, 2026-12-29)
///
/// The company, the down payment and how it was paid, and the loan number.
/// They grew down the payment step and pushed the total out of sight.
///
/// Nothing on the bill changes until Done. What is missing does not stop
/// Done: a bill can be kept as a draft without it, and Complete asks, as it
/// always did. Opened again after that ([tried]), it says what is missing.
/// Which card a down payment by card was is asked on the bill, with its
/// charge.
class FinanceForm extends StatefulWidget {
  const FinanceForm({
    super.key,
    required this.start,
    required this.total,
    required this.owed,
    this.tried = false,
  });

  final FinanceTyped start;

  /// The bill's total: the down payment may not be more.
  final num total;

  /// What is left of it after the wallet and a repair's advance.
  final num owed;
  final bool tried;

  @override
  State<FinanceForm> createState() => _FinanceFormState();
}

class _FinanceFormState extends State<FinanceForm> {
  late String _company = widget.start.company;
  late final _down = MoneyBoxController(text: widget.start.down);
  late final _ref = TextEditingController(text: widget.start.ref);
  late bool _noRef = widget.start.noRef;
  late final _way = PayChoice(initial: widget.start.downWay, commas: true)
    ..cash.text = widget.start.downCash
    ..upi.text = widget.start.downUpi;

  /// As it opened: closing asks first only when something was changed.
  late final FinanceTyped _opened;

  @override
  void initState() {
    super.initState();
    _opened = _typed;
  }

  @override
  void dispose() {
    _down.dispose();
    _ref.dispose();
    _way.dispose();
    super.dispose();
  }

  num get _paid => _way.amountFrom(_down);

  FinanceTyped get _typed {
    final paid = _paid;
    return (
      company: _company,
      down: paid <= 0
          ? ''
          : _way.isSplit
          ? formatIndianNumber(paid)
          : _down.text.trim(),
      downWay: _way.method,
      downCash: _way.cash.text.trim(),
      downUpi: _way.upi.text.trim(),
      ref: _ref.text.trim(),
      noRef: _noRef,
    );
  }

  /// Close over its box, which keeps an empty strip for a name of its own.
  Widget _name(String text) =>
      Text(text, style: Theme.of(context).textTheme.titleSmall);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tooMuch = _paid > widget.total
        ? ruleText(context, 'The down payment cannot be more than the bill')
        : null;
    final left = widget.owed - _paid;
    final rest = roundMoney(left > 0 ? left : 0);
    return SmallForm(
      title: shopValue(context, 'Finance'),
      subtitle: '${l10n.total}: ${rupees(widget.total)}',
      typed: () => _typed != _opened,
      doneKey: const Key('finance-done'),
      onDone: () => Navigator.of(context).pop(_typed),
      children: [
        const SizedBox(height: 8),
        _name(l10n.financeCompany),
        SearchDropdown(
          key: const Key('sale-finance-company'),
          fieldKey: const Key('sale-finance-search'),
          arrowKey: const Key('sale-finance-arrow'),
          // Empty until a company is tapped (flow review 24).
          value: _company,
          values: kFinanceProviders,
          optionKey: (c) => Key('sale-finance-$c'),
          hint: l10n.financeCompanySearch,
          emptyText: l10n.financeCompanyNone,
          onPicked: (c) => setState(() => _company = c),
        ),
        if (widget.tried && _company.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.pickFinanceCompany,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        const SizedBox(height: 14),
        // The (i) stands right after the name, not in the box (owner,
        // 2026-12-23).
        Row(
          children: [
            Flexible(
              child: Text(
                l10n.downPaymentAtCounter,
                style: theme.textTheme.titleSmall,
              ),
            ),
            HelpButton(
              key: const Key('sale-down-help'),
              title: l10n.downPaymentAtCounter,
              body: l10n.downPaymentEmptyMeansNone,
              size: 18,
            ),
          ],
        ),
        // Split in cash and UPI: the two boxes under its way say it instead
        // (change A).
        if (!_way.isSplit)
          BigBox(
            controller: _down,
            child: TextField(
              key: const Key('sale-down-amount'),
              controller: _down,
              textInputAction: TextInputAction.next,
              keyboardType: moneyKeyboard,
              inputFormatters: commaMoneyInput(),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixText: '₹ ',
                hintText: '0',
                errorText: tooMuch,
              ),
            ),
          ),
        // What the company pays (B10), while typing. The whole bill typed as
        // the down payment leaves it nothing: said, not stopped (owner,
        // 2026-12-23).
        if (_company.isNotEmpty && widget.total > 0 && tooMuch == null)
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 6, 2, 0),
            child: Text(
              rest > 0
                  ? l10n.financeRest(_company, rupees(rest))
                  : l10n.financeNothing(_company),
              key: const Key('sale-financed'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: rest > 0
                    ? context.look.accentInk
                    : context.shopColors.wait,
              ),
            ),
          ),
        // A down payment is money in the drawer or the bank: say which.
        if (_paid > 0 || _way.isSplit) ...[
          const SizedBox(height: 14),
          _name(l10n.downPaymentPaidBy),
          const SizedBox(height: 8),
          PayRow(
            // The bill has the one payment note, under its ways.
            note: false,
            name: 'sale-down',
            choice: _way,
            amount: _down,
            rowKey: const Key('sale-down-method'),
            keyOf: (m) => Key('sale-down-$m'),
            // Which card is asked on the bill, as for the whole bill.
            cardCharge: false,
            error: widget.tried && _paid > 0 && _way.method == null
                ? l10n.pickHowPaid
                : null,
            amountError: tooMuch,
            onChanged: () => setState(() {
              // The two parts are the down payment: the one box keeps their
              // sum, also when another way is picked after.
              if (_way.isSplit) {
                final sum = _way.splitTotal;
                _down.text = sum > 0 ? formatIndianNumber(sum) : '';
              }
            }),
          ),
        ],
        // Its loan / application number, for matching its payment.
        const SizedBox(height: 14),
        _name(l10n.financeRefLabel),
        BigBox(
          controller: _ref,
          child: TextField(
            key: const Key('sale-finance-ref'),
            controller: _ref,
            textCapitalization: TextCapitalization.characters,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              errorText: widget.tried && _ref.text.trim().isEmpty && !_noRef
                  ? l10n.financeRefNeeded
                  : null,
            ),
          ),
        ),
        CheckboxListTile(
          key: const Key('sale-finance-no-ref'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
          value: _noRef,
          title: Text(l10n.financeNoRefYet),
          onChanged: (v) => setState(() => _noRef = v ?? false),
        ),
      ],
    );
  }
}
