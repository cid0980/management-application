import '../../../domain/shops/permissions.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/offline_write.dart' show refuseHalfSplitOffline;
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/common/money.dart';
import '../../../domain/sales/card_charge.dart';
import '../../../domain/sales/due_payments.dart';
import '../../../domain/sales/due_split.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/card_charge_picker.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/money_sheet.dart';
import '../../widgets/save_guard.dart';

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
  final picked = await showInputSheet<List<MoneyTaken>>(
    context: context,
    askBeforeClose: true,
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
  if (picked == null || picked.isEmpty || !context.mounted) return;

  num collected = 0;
  String? refused;
  await guardSave<bool>(context, () async {
    // One payment, or the cash part then the UPI part of a split (change
    // A): each goes on oldest first from where the one before stopped.
    final placed = splitEachOldestFirst(items, [
      for (final p in picked) p.amount,
    ]);
    // Of a split, no bill or repair may get only its first half.
    for (final item in items) {
      refuseHalfSplitOffline([
        for (final parts in placed)
          for (final p in parts)
            if (p.item.kind == item.kind && p.item.id == item.id) p.amount,
      ], item.owed);
    }
    for (final (i, money) in picked.indexed) {
      for (final part in placed[i]) {
        switch (part.item.kind) {
          case DueKind.bill:
            final check = await sales.collect(
              part.item.id,
              part.amount,
              isAdmin: isAdmin,
              method: money.method,
              cardKind: money.cardKind,
              cardChargePct: money.cardChargePct,
              note: money.note,
            );
            if (!check.isAllowed) {
              refused = check.message;
              return false;
            }
          case DueKind.repair:
            await service.collectDue(
              part.item.id,
              amount: part.amount,
              method: money.method,
              cardKind: money.cardKind,
              cardChargePct: money.cardChargePct,
              note: money.note,
            );
        }
        collected = roundMoney(collected + part.amount);
      }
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

/// The amount and how it came in, against everything [owed] by one person:
/// the one money sheet ([MoneySheet]) with its words for Collect all.
class CollectAllSheet extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MoneySheet(
      name: 'collect-all',
      title: l10n.collectFromCustomer,
      help: l10n.billsCollectOldestFirst,
      owed: owed,
      amountLabel: l10n.amount,
      amountHelper: l10n.owedPartPaymentsFine(formatIndianNumber(owed)),
      check: (amount) => amount <= 0
          ? ruleText(
              context,
              kCollectionMessages[CollectionRefusal.notAnAmount]!,
            )
          : amount > owed
          ? l10n.billsCollectTooMuch
          : null,
      confirm: l10n.collect,
      cancel: true,
      settings: settings,
      chargeOf: chargeOf,
    );
  }
}
