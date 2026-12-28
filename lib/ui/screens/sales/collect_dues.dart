import '../../../domain/shops/permissions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/sales/card_charge.dart';
import '../../../domain/sales/due_payments.dart';
import '../../../domain/sales/due_split.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../../l10n/value_labels.dart';
import '../../widgets/card_charge_picker.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/pay_fields.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/shop_ui.dart';

/// COLLECT WHAT ONE PERSON OWES, IN ONE GO
///
/// Due payments and the customer page: one amount and how it came in, put
/// against their oldest bills and repairs first ([splitOldestFirst]). Each
/// part goes through that bill's own collect step or that repair's own
/// collect-due step, in order, so every rule those steps keep still holds:
/// only an admin collects, never more than is owed, and a payment that
/// clears what is owed needs internet (its message is said as it is).
///
/// Nothing is collected when there is nothing owed. If a step is refused
/// part-way, what went through before it is said, so nobody takes it twice.
Future<void> collectOldestFirst(
  BuildContext context, {
  Iterable<Sale> bills = const [],
  Iterable<ServiceOrder> repairs = const [],
}) async {
  final messenger = ScaffoldMessenger.of(context);
  bool isAdmin;
  try {
    isAdmin = context.read<AuthState>().can(Perm.collectDue);
  } on ProviderNotFoundException {
    isAdmin = false;
  }
  if (!isAdmin) {
    // The same refusal the bill page gives, before any sheet opens.
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ruleText(context, kCollectionMessages[CollectionRefusal.notAdmin]!),
        ),
      ),
    );
    return;
  }
  final items = dueItemsOf(bills: bills, repairs: repairs);
  final owed = totalDue(items);
  if (owed <= 0) return;
  final sales = context.read<SalesRepository>();
  final service = context.read<ServiceRepository>();
  final settings = shopSettingsOf(context);
  final picked = await showInputSheet<MoneyTaken>(
    context: context,
    builder: (_) => CollectAllSheet(
      owed: owed,
      settings: settings,
      // Charged bill by bill, as it is saved.
      chargeOf: (amount, pct) => roundMoney(
        splitOldestFirst(
          items,
          amount,
        ).fold<num>(0, (t, part) => t + cardChargeFor(part.amount, pct)),
      ),
    ),
  );
  if (picked == null || !context.mounted) return;
  final (:amount, :method, :cardKind, :cardChargePct) = picked;

  num collected = 0;
  String? refused;
  await guardSave<bool>(context, () async {
    for (final part in splitOldestFirst(items, amount)) {
      switch (part.item.kind) {
        case DueKind.bill:
          final check = await sales.collect(
            part.item.id,
            part.amount,
            isAdmin: isAdmin,
            method: method,
            cardKind: cardKind,
            cardChargePct: cardChargePct,
          );
          if (!check.isAllowed) {
            refused = check.message;
            return false;
          }
        case DueKind.repair:
          await service.collectDue(
            part.item.id,
            amount: part.amount,
            method: method,
            cardKind: cardKind,
            cardChargePct: cardChargePct,
          );
      }
      collected = roundMoney(collected + part.amount);
    }
    return true;
  });
  if (!context.mounted) return;
  final l10n = context.l10n;
  final left = roundMoney(owed - collected);
  final String said;
  if (collected > 0) {
    said = left > 0
        ? l10n.collectedStillOwed(
            formatIndianNumber(collected),
            formatIndianNumber(left),
          )
        : l10n.collectedSettled(formatIndianNumber(collected));
  } else if (refused != null) {
    said = ruleText(context, refused!);
  } else {
    // Nothing went through; the save guard has said why.
    return;
  }
  messenger.showSnackBar(SnackBar(content: Text(said)));
}

/// The amount and how it came in, against everything [owed] by one person.
class CollectAllSheet extends StatefulWidget {
  const CollectAllSheet({
    super.key,
    required this.owed,
    this.settings,
    this.chargeOf,
  });

  final num owed;

  /// For the card charge.
  final ShopSettings? settings;

  /// The card charge on an amount at a rate, over the bills it pays.
  final num Function(num amount, num pct)? chargeOf;

  @override
  State<CollectAllSheet> createState() => _CollectAllSheetState();
}

class _CollectAllSheetState extends State<CollectAllSheet> {
  /// Empty: "All ₹X" under it fills the whole balance (owner, 2026-12-24).
  final _controller = TextEditingController();

  /// How it came in, so Reports can count it against the drawer or the bank.
  /// Nothing picked until tapped (owner, 2026-12-24).
  String? _method;
  String? _cardKind;

  /// Said in the sheet, with what was typed kept.
  String? _error;
  String? _methodError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InputSheet(
    title: Text(context.l10n.collectFromCustomer),
    subtitle: context.l10n.billsCollectOldestFirst,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AmountWithAll(
          amount: widget.owed,
          controller: _controller,
          allKey: const Key('collect-all-fill'),
          onFilled: () => setState(() => _error = null),
          field: TextField(
          textInputAction: TextInputAction.next,
          key: const Key('collect-all-amount'),
          inputFormatters: moneyInput(),
          controller: _controller,
          keyboardType: moneyKeyboard,
          decoration: InputDecoration(
            labelText: context.l10n.amount,
            helperText: context.l10n.owedPartPaymentsFine(
              formatIndianNumber(widget.owed),
            ),
            errorText: _error,
          ),
          onChanged: (_) {
            setState(() => _error = null);
          },
        ),
        ),
        ChoiceRow(
          values: const ['Cash', 'UPI', 'Card'],
          selected: _method,
          labelOf: (m) => shopValue(context, m),
          keyOf: (m) => Key('collect-all-method-$m'),
          onPicked: (m) => setState(() {
            _method = m;
            _methodError = null;
          }),
        ),
        PickError(_methodError),
        if (_method == 'Card')
          CardChargePicker(
            name: 'collect-all',
            settings: widget.settings,
            kind: _cardKind,
            amount: asAmount(_controller.text),
            chargeOf: widget.chargeOf == null
                ? null
                : (pct) => widget.chargeOf!(asAmount(_controller.text), pct),
            onKind: (k) => setState(() {
              _cardKind = k;
              _methodError = null;
            }),
          ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        key: const Key('collect-all-confirm'),
        onPressed: () {
          final amount = asAmount(_controller.text);
          if (amount <= 0) {
            setState(
              () => _error = ruleText(
                context,
                kCollectionMessages[CollectionRefusal.notAnAmount]!,
              ),
            );
            return;
          }
          if (amount > widget.owed) {
            setState(() => _error = context.l10n.billsCollectTooMuch);
            return;
          }
          final howPaid = howPaidError(
            context,
            method: _method,
            cardKind: _cardKind,
            settings: widget.settings,
          );
          if (howPaid != null) {
            setState(() => _methodError = howPaid);
            return;
          }
          Navigator.of(context)
              .pop(moneyTaken(amount, _method!, _cardKind, widget.settings));
        },
        child: Text(context.l10n.collect),
      ),
    ],
  );
}
