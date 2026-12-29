/// WALLET POINTS ON A COMPLETED BILL
///
/// What a bill earns goes on the customer's wallet once the bill is
/// complete: at the counter, or later by itself for a bill kept on the phone
/// while the internet was down (pending_bills.dart). The bill form says
/// "this bill earns ₹X" either way, so both give it the same way.
///
/// AND ON A REPAIR'S OWN MONEY (flow review 39, owner 29 Dec: "Yes, earn
/// points")
///
/// The advance when it is taken (new repair form, Take advance), more
/// advance later, what is paid at an old-style hand-over and a balance paid
/// later earn by the same rule ([ShopSettings.rewardFor]) on the same
/// wallet, once each (a line of its own per job, [walletRepairPointsKey]).
/// Money given back on the job (an advance brought down, change, a refund
/// on a phone returned unrepaired) takes its points back on a line of its
/// own ([walletRepairPointsBackKey]), the way a cancelled bill does: only
/// if they are still on the wallet, and never without internet. A bill
/// leaves a repair's advance out of its own points ([Sale.counterPaid]), so
/// the advance counts once. The repair store calls [giveRepairPoints]
/// whenever a job's money changes.
library;

import '../domain/common/money.dart';
import '../domain/customers/wallet.dart';
import '../domain/sales/sale.dart';
import '../domain/service/service_order.dart';
import '../domain/settings/shop_settings.dart';
import 'customer_repository.dart';

/// Puts [done]'s points on its customer's wallet: on what was paid at the
/// counter, for a customer with a record, when the shop gives points.
/// Returns what was given (0 when nothing was).
Future<num> givePoints({
  required CustomerRepository customers,
  required ShopSettings? settings,
  required Sale done,
}) async {
  final reward = settings?.rewardFor(done.counterPaid) ?? 0;
  final customerId = done.customerId;
  if (reward <= 0 || customerId == null || customerId.isEmpty) return 0;
  await customers.moveWallet(
    customerId,
    WalletMove(
      kind: WalletMoveKind.credit,
      amount: reward,
      reason: '$kPointsReason ${done.invoiceNumber}',
      reference: done.id,
      // Once a bill, whoever asks: the counter, or a bill that waited (B-12).
      onceKey: walletPointsKey(done.id),
      at: DateTime.now(),
    ),
  );
  return reward;
}

/// Repair money counts for points from this day (flow review 39). Money
/// taken on a job before earned nothing then, so it is not given points, or
/// taken back, now: as with bills, nothing old becomes worth points.
final DateTime kRepairPointsFrom = DateTime(2026, 12, 29);

/// The repair money points are worked on, from [kRepairPointsFrom]:
/// [highest], the most the customer had paid on the job at any time (what
/// earns), and [kept], what is paid now after what went back. An advance
/// only moved from cash to UPI is not more money. The card charge and the
/// wallet part are left out, as on a bill (only what was paid at the
/// counter). Nothing for the shop's own phone.
({num highest, num kept}) repairPointsMoney(ServiceOrder o) {
  if (o.isShopStock) return (highest: 0, kept: 0);
  // In the order the money moved; the same moment keeps its order.
  final moves = repairPayments(o).indexed.toList()
    ..sort((a, b) {
      final at = (a.$2.at ?? DateTime(0)).compareTo(b.$2.at ?? DateTime(0));
      return at != 0 ? at : a.$1.compareTo(b.$1);
    });
  num paid = 0;
  num highest = 0;
  for (final (_, p) in moves) {
    final at = p.at;
    if (at == null || at.isBefore(kRepairPointsFrom)) continue;
    paid = roundMoney(paid + p.amount);
    // Giving back money taken before that day takes nothing off what is
    // paid since.
    if (paid < 0) paid = 0;
    if (paid > highest) highest = paid;
  }
  return (highest: highest, kept: paid);
}

/// What [o] puts on the wallet ([earned]) and what of that has gone back
/// ([back]), by the shop's points rule.
({num earned, num back}) repairPoints(ShopSettings? settings, ServiceOrder o) {
  final money = repairPointsMoney(o);
  final earned = settings?.rewardFor(money.highest) ?? 0;
  final back = roundMoney(earned - (settings?.rewardFor(money.kept) ?? 0));
  return (earned: earned, back: back > 0 ? back : 0);
}

/// Going from [before] to [after] takes points off the customer's wallet,
/// which needs internet, as a cancelled bill's points do: the reason to
/// say, or null. With points off, nothing moves, so nothing waits.
String? repairPointsNeedInternet(
  ShopSettings? settings,
  ServiceOrder before,
  ServiceOrder after,
) {
  if ((settings?.rewardEvery ?? 0) <= 0) return null;
  if ((after.customerId ?? '').isEmpty && after.customerPhone.trim().isEmpty) {
    return null;
  }
  final was = repairPoints(settings, before);
  final now = repairPoints(settings, after);
  return now.back > was.back || now.earned < was.earned
      ? kWalletRefusalMessages[WalletRefusal.needsInternet]
      : null;
}

/// Puts [order]'s points on its customer's wallet as they stand now, and
/// takes back the points of money that went back: each its one line per
/// job, so asking again moves only the difference. The customer is the
/// job's, or the one in the book with its number (a new customer is filed
/// just after the repair form saves). No customer, the shop's own phone, or
/// points off in Settings: nothing moves (what was given stays). Points
/// that cannot be taken back because they were spent stay, as on a
/// cancelled bill.
Future<void> giveRepairPoints({
  required CustomerRepository customers,
  required ShopSettings? settings,
  required ServiceOrder order,
}) async {
  if (order.isShopStock || (settings?.rewardEvery ?? 0) <= 0) return;
  final linked = order.customerId;
  final customer = linked != null && linked.isNotEmpty
      ? customers.byId(linked)
      : customers.byPhone(order.customerPhone);
  if (customer == null) return;
  final points = repairPoints(settings, order);
  final job = order.orderNumber.isEmpty ? order.device : order.orderNumber;
  final now = DateTime.now();
  await customers.moveWallet(
    customer.id,
    WalletMove(
      kind: WalletMoveKind.credit,
      amount: points.earned,
      reason: '$kRepairPointsReason $job',
      reference: order.id,
      onceKey: walletRepairPointsKey(order.id),
      at: now,
    ),
  );
  await customers.moveWallet(
    customer.id,
    WalletMove(
      kind: WalletMoveKind.debit,
      amount: points.back,
      reason: 'Points taken back: repair $job',
      reference: order.id,
      onceKey: walletRepairPointsBackKey(order.id),
      at: now,
    ),
  );
}
