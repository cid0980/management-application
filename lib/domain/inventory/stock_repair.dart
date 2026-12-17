/// THE SHOP'S OWN PHONE, BACK FROM ITS REPAIR
///
/// A phone from the shop's stock is repaired as a job in Repairs. What that
/// job used — parts from stock at their cost, raw material, outside labour —
/// went into this phone, so it is part of what the phone cost the shop and
/// comes off its margin when it sells. "Repair done" puts it on the phone,
/// once, as its own line naming the job.
library;

import '../common/money.dart';
import '../service/intake_condition.dart';
import '../service/service_order.dart';
import 'purchase_costing.dart';
import 'second_hand_device.dart';

/// The job whose costs are not on [device] yet, or null: its newest job in
/// Repairs (a phone goes on the bench only through "Send to repair", which
/// makes a new job each time), unless a line on the phone already names it.
ServiceOrder? jobNotYetCosted(
  SecondHandDevice device,
  Iterable<ServiceOrder> orders,
) {
  ServiceOrder? newest;
  DateTime? newestAt;
  for (final o in orders) {
    if (o.stockDeviceId != device.id) continue;
    final at = o.receivedAt ?? o.createdAt;
    if (newest == null ||
        (at != null && (newestAt == null || at.isAfter(newestAt)))) {
      newest = o;
      newestAt = at;
    }
  }
  if (newest == null) return null;
  final id = newest.id;
  return device.repairs.any((r) => r.job == id) ? null : newest;
}

/// The line [job]'s costs go on the phone as, or null when it cost nothing:
/// stock parts at their cost, raw material and outside labour, named after
/// the job and the parts so the phone's page says where it came from.
RepairCost? jobRepairCost(ServiceOrder job) {
  final amount = roundMoney(job.costs);
  if (amount <= 0) return null;
  final parts = [
    for (final p in job.partsUsed)
      p.quantity > 1 ? '${p.name} × ${p.quantity}' : p.name,
  ];
  final name = job.orderNumber.isEmpty ? 'Repair job' : job.orderNumber;
  return RepairCost(
    description: parts.isEmpty ? name : '$name: ${parts.join(', ')}',
    amount: amount,
    job: job.id,
  );
}

/// [device] with what its repair [job] found out: a phone bought dead gets
/// the model and IMEI that were read once it turned on. What the phone's own
/// record already says is kept.
SecondHandDevice withDetailsFromJob(
  SecondHandDevice device,
  ServiceOrder? job,
) {
  if (job == null || !isUntestable(device.cameIn)) return device;
  final model = device.model.trim().isEmpty ? job.model.trim() : '';
  final imei = device.imei.isEmpty ? job.imei : '';
  return device.copyWith(
    model: model.isEmpty ? null : model,
    notSure: model.isEmpty
        ? null
        : [
            for (final f in device.notSure)
              if (f != 'model') f,
          ],
    imei: imei.isEmpty ? null : imei,
  );
}
