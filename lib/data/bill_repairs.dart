/// REPAIRS HANDED BACK ON A BILL (owner, 2026-12-24)
///
/// A finished bill with repair lines hands each job back: the job gets the
/// charge its line went out at, the discount, and the bill's id and number,
/// and takes no money of its own (the bill has it; `repair_line.dart`).
///
/// Run by the bill form when the bill completes, by the waiting-bills
/// completer for a bill finished once the phone was back online, and by
/// that completer again for any finished bill whose job is still open (the
/// phone lost its connection between the two writes), so a job is never
/// left open on a paid bill. A cancelled bill's jobs are opened again the
/// same way: by the bill page, then by the completer for any job still on
/// it.
library;

import '../domain/sales/repair_line.dart';
import '../domain/sales/sale.dart';
import 'service_repository.dart';

/// Hands back the open jobs on [sale], once it is completed. Answers the
/// job numbers that could not be handed back (empty when all went).
Future<List<String>> handBackRepairsOnBill(
  ServiceRepository repairs,
  Sale sale,
) async {
  final missed = <String>[];
  if (!sale.completed) return missed;
  // A bill made since flow review 38: the advances paid the whole bill,
  // and only what is left goes back, the way tapped on the bill.
  final change = sale.advancePaysBill ? repairChangeByJob(sale) : null;
  for (final line in repairsToHandBack(sale, repairs.byId)) {
    final id = line.recordId ?? '';
    final job = repairs.byId(id);
    if (job == null) continue;
    final charge = repairChargeOnBill(sale, line);
    try {
      final check = await repairs.complete(
        id,
        finalPrice: charge.finalPrice,
        discount: charge.discount,
        discountReason: charge.discount > 0
            ? 'On bill ${sale.invoiceNumber}'
            : '',
        discountBy: charge.discount > 0 ? sale.soldBy : '',
        // An advance more than the charge: the rest went back, in cash on
        // a bill from before; on a bill since, only what the bill did not
        // take, the way tapped.
        changeMethod: change != null && sale.repairChangeMethod.isNotEmpty
            ? sale.repairChangeMethod
            : 'Cash',
        changeBack: change == null ? null : (change[id] ?? 0),
        saleId: sale.id,
        saleNumber: sale.invoiceNumber,
      );
      if (!check.allowed) missed.add(job.orderNumber);
    } catch (_) {
      missed.add(job.orderNumber);
    }
  }
  return missed;
}

/// A bill with repair lines was cancelled: each job on it is open again,
/// ready to hand back on a new bill, without the bill's discount. Answers
/// the job numbers that could not be opened again (empty when all were);
/// those are tried again by the waiting-bills step as soon as it can, the
/// same way a job left open on a finished bill is (flow review 17).
Future<List<String>> reopenRepairsOnBill(
  ServiceRepository repairs,
  Sale sale,
) async {
  final missed = <String>[];
  for (final line in sale.repairLines) {
    final id = line.recordId ?? '';
    if (id.isEmpty) continue;
    try {
      await repairs.reopenFromBill(id, saleId: sale.id);
    } catch (_) {
      // The bill is cancelled either way; the job says what it was on,
      // and the waiting-bills step opens it again later.
      missed.add(repairs.byId(id)?.orderNumber ?? id);
    }
  }
  return missed;
}
