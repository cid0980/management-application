/// A REPAIR ON A BILL (owner, 2026-12-24)
///
/// The hand-over page checks the phone; the bill takes the money. The job
/// goes on a bill as a line, with anything else the customer takes (a
/// handset, a cover), and is paid for there: the price, a discount, the
/// wallet and how it was paid are all the bill's. The advance already taken
/// on the job is shown under the total as paid before, so the customer pays
/// only the rest.
///
/// Completing the bill hands the phone back: the job gets the charge its
/// line went out at (after its share of a discount on the whole bill), the
/// discount, and the bill's id and number. It takes no money of its own,
/// so nothing is counted twice: the cash book counts the bill's counter
/// money, and the advance on the day it was taken.
library;

import '../common/money.dart';
import '../service/service_order.dart';
import 'sale.dart';
import 'sale_item.dart';

/// The bill line for [order]: its charge before any discount, the discount
/// already on it, and the advance paid on it.
SaleItem repairSaleLine(ServiceOrder order) {
  final what = order.complaints.where((c) => c.trim().isNotEmpty).join(', ');
  final device = order.device;
  final name = [
    'Repair',
    if (order.orderNumber.isNotEmpty) order.orderNumber,
  ].join(' ');
  final detail = [
    if (device.isNotEmpty) device,
    if (what.isNotEmpty) '($what)',
  ].join(' ');
  final charge = order.chargeBeforeDiscount;
  return SaleItem(
    description: detail.isEmpty ? name : '$name: $detail',
    unitPrice: charge < 0 ? 0 : charge,
    discount: order.discount,
    source: LineSource.repair,
    recordId: order.id,
    paidBefore: order.advancePaid > 0 ? order.advancePaid : 0,
  );
}

/// What the job is charged when [sale] completes: its line after its share
/// of a discount on the whole bill, and what came off its price.
({num finalPrice, num discount}) repairChargeOnBill(Sale sale, SaleItem line) {
  final net = lineNetOfBillDiscount(sale, line);
  final off = roundMoney(line.gross - net);
  return (finalPrice: net < 0 ? 0 : net, discount: off < 0 ? 0 : off);
}

/// Why the job on a repair line cannot go out on [saleId], or null when it
/// can. [order] is the job as it stands now (null when it is gone).
String? repairLineProblem(ServiceOrder? order, String saleId) {
  if (order == null) return 'A repair on this bill is gone';
  if (order.onBill && order.saleId != saleId) {
    return '${order.orderNumber} is already on another bill';
  }
  if (order.closed && order.saleId != saleId) {
    return '${order.orderNumber} was already handed back';
  }
  return null;
}

/// The jobs on bills not finished yet: kept as a draft or waiting for the
/// internet. [except] is the bill being made or finished, left out. A job on
/// one of these is not offered for another bill (flow review 15).
Set<String> repairsOnOpenBills(Iterable<Sale> sales, {String? except}) => {
  for (final s in sales)
    if ((s.pendingCompletion || (!s.completed && !s.cancelled)) &&
        s.id != except)
      for (final l in s.repairLines) ?l.recordId,
};

/// The bill kept as a draft with the job [orderId] on it, the newest first:
/// Make the bill opens that one, so no second bill is built whose Complete is
/// refused (R-147). One waiting for the internet is not a kept one.
Sale? keptBillWith(Iterable<Sale> sales, String orderId) {
  Sale? found;
  for (final s in sales) {
    if (s.status != SaleStatus.draft || s.pendingCompletion) continue;
    if (!s.repairLines.any((l) => l.recordId == orderId)) continue;
    final at = s.updatedAt, was = found?.updatedAt;
    if (found == null || (at != null && (was == null || at.isAfter(was)))) {
      found = s;
    }
  }
  return found;
}

/// The repair lines on [sale] whose job is still open: what is left to
/// hand back once the bill has completed.
List<SaleItem> repairsToHandBack(
  Sale sale,
  ServiceOrder? Function(String id) jobOf,
) {
  final out = <SaleItem>[];
  for (final line in sale.repairLines) {
    final job = jobOf(line.recordId ?? '');
    if (job != null && !job.closed) out.add(line);
  }
  return out;
}

/// A finished [bill] that carries [job] but left it open: handing it back
/// on the bill was refused or failed (R-111). The hand-over page says so and
/// closes as not handed back, rather than as if nothing happened.
bool billLeftRepairOpen(Sale? bill, ServiceOrder? job) =>
    bill != null &&
    bill.completed &&
    job != null &&
    !job.closed &&
    bill.repairLines.any((l) => l.recordId == job.id);

/// The repair lines on a cancelled [sale] whose job still says it went out
/// on it: what is left to open again (flow review 17). A job opened again
/// is off the bill, so it drops out of this list.
List<SaleItem> repairsToReopen(
  Sale sale,
  ServiceOrder? Function(String id) jobOf,
) {
  if (!sale.cancelled) return const [];
  final out = <SaleItem>[];
  for (final line in sale.repairLines) {
    final job = jobOf(line.recordId ?? '');
    if (job != null && sale.id.isNotEmpty && job.saleId == sale.id) {
      out.add(line);
    }
  }
  return out;
}
