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
import '../settings/option_set.dart' show normalizeOption;
import 'condition_grade.dart';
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

/// [device] with the line its repair [job] went on it as brought up to date,
/// for costs put right on the job after Repair done (R-115): that line
/// swapped for what the job costs now ([jobRepairCost]), or taken off when
/// it now costs nothing. Null when no line on the phone names the job, or
/// the line already says what the job costs. The asking price is left as
/// it is.
SecondHandDevice? withJobCostUpdated(
  SecondHandDevice device,
  ServiceOrder job,
) {
  if (job.id.isEmpty) return null;
  final at = device.repairs.indexWhere((r) => r.job == job.id);
  if (at < 0) return null;
  final was = device.repairs[at];
  final now = jobRepairCost(job);
  if (now != null &&
      now.amount == was.amount &&
      now.description == was.description) {
    return null;
  }
  final repairs = [...device.repairs];
  if (now == null) {
    repairs.removeAt(at);
  } else {
    repairs[at] = now;
  }
  return device.copyWith(repairs: repairs);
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

/// The purchase checklist's lines (condition_grade.dart) that name the same
/// fault as one of the shop's complaint types (complaints.dart), so a phone
/// sent to the bench starts with what was found when it was bought already
/// ticked. Only lines that clearly mean the same thing: a display "not
/// clear", a replaced display or a weak battery could be several repairs,
/// and are left for the person to pick.
const Map<String, String> kChecklistComplaints = {
  'front_camera': 'Front camera fault',
  'rear_camera': 'Rear camera fault',
  'earpiece': 'Earpiece not working',
  'loudspeaker': 'Speaker not working',
  'microphone': 'Microphone not working',
  'mobile_data': 'Network / signal issue',
  'bluetooth': 'Bluetooth not working',
  'wifi': 'Wi-Fi not working',
  'power_button': 'Buttons not working',
  'volume_buttons': 'Buttons not working',
  'mute_switch': 'Buttons not working',
  'sim_slot': 'SIM not detected',
  'sim_slot_1': 'SIM not detected',
  'sim_slot_2': 'SIM not detected',
  'fingerprint': 'Fingerprint not working',
  'face_unlock': 'Face unlock not working',
};

/// The complaints a phone goes to the bench with before anything is tapped:
/// what was found when it was bought ([complaintsFromCondition]), less what
/// a repair line on the phone already names (it was fixed: a repair done
/// before resale, or an earlier "Repair done"). So nothing found or fixed
/// once is asked a second time.
List<String> complaintsFromPurchase(SecondHandDevice device) =>
    notYetRepaired(
      complaintsFromCondition(
        brand: device.brand,
        cameIn: device.cameIn,
        answers: device.conditionAnswers,
      ),
      device.repairs,
    );

/// What a phone was found to have when it was bought, as the shop's
/// complaints: the issue its "does it work" answer always means ("Dead / no
/// power" for a dead phone, "Display broken" for one that shows nothing,
/// the same as Take in a repair ticks), then each fault ticked on the
/// Condition step that is one of the shop's complaints, in the checklist's
/// order, each once.
List<String> complaintsFromCondition({
  required String brand,
  required String cameIn,
  required Map<String, bool?> answers,
}) {
  final out = <String>[];
  void add(String complaint) {
    if (!out.contains(complaint)) out.add(complaint);
  }

  if (issueForCondition(cameIn) case final issue?) add(issue);
  for (final item in checklistFor(brand)) {
    if (passed(item, answers)) continue;
    final complaint = kChecklistComplaints[item.key];
    if (complaint != null) add(complaint);
  }
  return out;
}

/// [complaints] without those a line of [repairs] already names. A repair
/// line picked from the issues list is the names joined with ", ", so each
/// part of it is a complaint that was seen to (case and spaces aside). The
/// whole line counts too, for an issue whose own name has a comma.
List<String> notYetRepaired(
  List<String> complaints,
  Iterable<RepairCost> repairs,
) {
  final done = <String>{
    for (final r in repairs) ...[
      normalizeOption(r.description),
      for (final part in r.description.split(',')) normalizeOption(part),
    ],
  }..remove('');
  if (done.isEmpty) return complaints;
  return [
    for (final c in complaints)
      if (!done.contains(normalizeOption(c))) c,
  ];
}
