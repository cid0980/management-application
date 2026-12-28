/// A REPAIR PICKED ON A NEW SALE (owner, 2026-12-24)
///
/// A repair goes on a bill like a phone or a product: picked from a list
/// with a search, the repair list's filters and a scan. Only a job still in
/// the shop can go on: not one handed back, not the shop's own phone (it is
/// never billed), not one already on a bill.
///
/// Picking it does not put it on the bill at once. A Ready job goes
/// through the hand-over steps first (every check ticked, both costs), the
/// same as from its own page; a job not ready yet is opened to be made
/// ready and handed over. Only then does its line go on the sale, so the
/// checks and costs are never skipped by adding it from the sale.
library;

import '../inventory/imei.dart';
import '../labels/shop_match.dart' show sameImei;
import 'order_list.dart';
import 'order_state.dart';
import 'service_order.dart';

/// The filters over the repair list on a sale, in the repair list's own
/// order: every job still in the shop first, then each state it can be in.
/// No handed-back tabs: those jobs cannot go on a bill.
const List<String> kBillRepairTabs = [
  'Open',
  'Ready',
  'Overdue',
  'Due Today',
  'Received',
  'In Progress',
  'Parts Awaiting',
  'Awaiting Customer Approval',
];

/// Why a job cannot go on the sale being made, or null when it can.
enum RepairBillBlock {
  /// Handed back or returned already.
  closed,

  /// The shop's own phone: it goes back to the shelf, not on a bill.
  shopStock,

  /// A finished bill already holds it.
  onAnotherBill,

  /// A bill holding it is waiting on this phone for the internet.
  billWaiting,

  /// It is a line on this same sale already.
  onThisBill,
}

/// Why [o] cannot go on the sale, or null when it can. [onThisBill] is the
/// job ids already on the sale; [waiting] the job ids on bills waiting for
/// the internet.
RepairBillBlock? repairBillBlock(
  ServiceOrder o, {
  Set<String> onThisBill = const {},
  Set<String> waiting = const {},
}) {
  if (o.closed) return RepairBillBlock.closed;
  if (o.isShopStock) return RepairBillBlock.shopStock;
  if (onThisBill.contains(o.id)) return RepairBillBlock.onThisBill;
  if (o.onBill) return RepairBillBlock.onAnotherBill;
  if (waiting.contains(o.id)) return RepairBillBlock.billWaiting;
  return null;
}

/// THE VISIT'S OTHER PHONES ON THE SAME BILL (flow review 15)
///
/// A customer who brought several phones in one visit collects them on one
/// bill. When Make the bill opens the bill for [order], these are the other
/// phones of its visit that can go on it too: Ready, still in the shop, not
/// the shop's own phone, not on a finished bill, and not on a bill kept or
/// waiting for the internet ([held]: the job ids on such bills). None is
/// put on without a tap, and each one picked still goes through its own
/// hand-over steps on the bill.
List<ServiceOrder> visitReadyForBill(
  ServiceOrder order,
  Iterable<ServiceOrder> all, {
  Set<String> held = const {},
}) {
  if (!order.inVisit) return const [];
  return [
    for (final o in visitOf(order, all))
      if (o.id != order.id &&
          isReady(o.status) &&
          repairBillBlock(o, waiting: held) == null)
        o,
  ];
}

/// The jobs the repair picker lists for [tab] and [query]: every job still
/// in the shop that is not the shop's own phone, newest first, as the
/// repair list orders them. Jobs that cannot go on this sale are still
/// listed (the picker says why), so one is never looked for and not found.
List<ServiceOrder> repairsForBill(
  Iterable<ServiceOrder> all, {
  String tab = 'Open',
  String? query,
  required DateTime now,
}) => orderRows(
  all.where((o) => !o.closed && !o.isShopStock),
  tab: tab,
  query: query,
  now: now,
);

/// How many jobs each filter holds for [query].
Map<String, int> billRepairCounts(
  Iterable<ServiceOrder> all, {
  String? query,
  required DateTime now,
}) {
  final counts = {for (final t in kBillRepairTabs) t: 0};
  for (final o in all) {
    if (o.closed || o.isShopStock || !o.matches(query)) continue;
    for (final t in kBillRepairTabs) {
      if (matchesTab(o.asState, t, now: now)) counts[t] = counts[t]! + 1;
    }
  }
  return counts;
}

/// What a scan in the repair picker found.
sealed class RepairScan {
  const RepairScan();
}

/// The job the code belongs to.
class RepairScanFound extends RepairScan {
  const RepairScanFound(this.order);
  final ServiceOrder order;
}

/// No job answers to the code.
class RepairScanNothing extends RepairScan {
  const RepairScanNothing(this.code);
  final String code;
}

/// The job a scanned code belongs to: the repair's sticker (its label
/// number, resolved to [labelRecordId] by the label registry), its job
/// number, or the phone's IMEI. A job still in the shop is found before an
/// older one on the same phone; a closed one is still found, so the picker
/// can say it was handed back rather than "not found".
RepairScan findRepairForBill(
  String raw,
  Iterable<ServiceOrder> jobs, {
  String? labelRecordId,
}) {
  final code = raw.trim();
  if (code.isEmpty) return RepairScanNothing(code);
  final list = jobs.toList();
  if (labelRecordId != null && labelRecordId.isNotEmpty) {
    for (final o in list) {
      if (o.id == labelRecordId) return RepairScanFound(o);
    }
  }
  final upper = code.toUpperCase();
  for (final o in list) {
    if (o.orderNumber.isNotEmpty && o.orderNumber.toUpperCase() == upper) {
      return RepairScanFound(o);
    }
  }
  final digits = normalizeImei(code);
  if (digits.length >= 14 && digits.length <= 16) {
    final key = digits.substring(0, 14);
    ServiceOrder? closed;
    for (final o in list) {
      if (!sameImei(o.imei, key)) continue;
      if (!o.closed) return RepairScanFound(o);
      closed ??= o;
    }
    if (closed != null) return RepairScanFound(closed);
  }
  return RepairScanNothing(code);
}
