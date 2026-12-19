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

/// Every job of [device] in Repairs whose costs are not on it yet, newest
/// first: each job that names this phone and that no line on the phone
/// names. Every linked job is looked at, not only the newest, so a job
/// handed over before a newer one was made is still costed (P9).
List<ServiceOrder> jobsNotYetCosted(
  SecondHandDevice device,
  Iterable<ServiceOrder> orders,
) {
  final costed = {
    for (final r in device.repairs)
      if (r.job.isNotEmpty) r.job,
  };
  final jobs = [
    for (final o in orders)
      if (o.stockDeviceId == device.id && !costed.contains(o.id)) o,
  ];
  jobs.sort((a, b) {
    final at = a.receivedAt ?? a.createdAt;
    final bt = b.receivedAt ?? b.createdAt;
    if (at == null && bt == null) return 0;
    if (at == null) return 1;
    if (bt == null) return -1;
    return bt.compareTo(at);
  });
  return jobs;
}

/// The newest of [jobsNotYetCosted], or null when every job of the phone
/// is already on it.
ServiceOrder? jobNotYetCosted(
  SecondHandDevice device,
  Iterable<ServiceOrder> orders,
) {
  final jobs = jobsNotYetCosted(device, orders);
  return jobs.isEmpty ? null : jobs.first;
}

/// The phone's job in Repairs to show on its page: the open one when there
/// is one, else the newest it went through (a job already handed over), or
/// null when it never went to Repairs.
ServiceOrder? currentJobOf(
  SecondHandDevice device,
  Iterable<ServiceOrder> orders,
) {
  ServiceOrder? open;
  ServiceOrder? newest;
  DateTime? openAt;
  DateTime? newestAt;
  bool later(DateTime? at, DateTime? than) =>
      at != null && (than == null || at.isAfter(than));
  for (final o in orders) {
    if (o.stockDeviceId != device.id) continue;
    final at = o.receivedAt ?? o.createdAt;
    if (newest == null || later(at, newestAt)) {
      newest = o;
      newestAt = at;
    }
    if (!o.closed && (open == null || later(at, openAt))) {
      open = o;
      openAt = at;
    }
  }
  return open ?? newest;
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
