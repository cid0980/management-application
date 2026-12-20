import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/sales/due_payments.dart';
import '../../../domain/sales/due_split.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../../l10n/value_labels.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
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
    isAdmin = context.read<AuthState>().isAdmin;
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
  final picked = await showInputSheet<(num, String)>(
    context: context,
    builder: (_) => CollectAllSheet(owed: owed),
  );
  if (picked == null || !context.mounted) return;
  final (amount, method) = picked;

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
  const CollectAllSheet({super.key, required this.owed});

  final num owed;

  @override
  State<CollectAllSheet> createState() => _CollectAllSheetState();
}

class _CollectAllSheetState extends State<CollectAllSheet> {
  late final _controller = TextEditingController(text: widget.owed.toString());

  /// How it came in, so Reports can count it against the drawer or the bank.
  String _method = 'Cash';

  /// Said in the sheet, with what was typed kept.
  String? _error;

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
        TextField(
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
            if (_error != null) setState(() => _error = null);
          },
        ),
        const SizedBox(height: 12),
        ChoiceRow(
          values: const ['Cash', 'UPI', 'Card'],
          selected: _method,
          labelOf: (m) => shopValue(context, m),
          keyOf: (m) => Key('collect-all-method-$m'),
          onPicked: (m) => setState(() => _method = m),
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
          Navigator.of(context).pop((amount, _method));
        },
        child: Text(context.l10n.collect),
      ),
    ],
  );
}
