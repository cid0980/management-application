/// WHAT THE PHONE SAYS ALOUD (owner, 30 Dec 2026)
///
/// Worked out from the repairs this phone has, for the person holding it:
/// a new job, and a job soon due. Only which jobs and when; the words are in
/// the shop's languages (l10n) and the voice is the phone's own.
library;

import '../service/order_state.dart';
import '../service/service_order.dart';
import 'repair_alarms.dart' show assignmentKey, isMyJob;

/// One thing to say, once.
class VoiceLine {
  const VoiceLine({required this.key, required this.order, this.minutes});

  final String key;
  final ServiceOrder order;

  /// Minutes left before it is promised; null for a new job.
  final int? minutes;
}

bool _open(ServiceOrder o) => !isClosed(o.status) && !isReady(o.status);

/// How long after it came a new job is still said: opening the app in the
/// afternoon does not read out the morning.
const kVoiceNewJobFor = Duration(minutes: 30);

/// Jobs somebody else gave to this person and, for an admin, every repair
/// somebody else took in. Only what came after [since].
List<VoiceLine> newJobLines(
  Iterable<ServiceOrder> orders, {
  required String myUid,
  required bool isAdmin,
  required DateTime since,
  required DateTime now,
  required Set<String> said,
}) {
  if (myUid.isEmpty) return const [];
  bool fresh(DateTime? at) =>
      at != null && at.isAfter(since) && now.difference(at) <= kVoiceNewJobFor;
  final out = <VoiceLine>[];
  for (final o in orders) {
    if (!_open(o)) continue;
    String? key;
    if (o.technicianUid == myUid &&
        o.assignedBy != myUid &&
        fresh(o.assignedAt)) {
      key = 'job:${assignmentKey(o)}';
    } else if (isAdmin) {
      for (final e in o.history) {
        if (e.kind != 'received') continue;
        if (e.byUid.isNotEmpty && e.byUid != myUid && fresh(e.at)) {
          key = 'job:${o.id}';
        }
        break;
      }
    }
    if (key != null && !said.contains(key)) {
      out.add(VoiceLine(key: key, order: o));
    }
  }
  return out;
}

/// This person's jobs (for an admin, nobody's jobs too) promised within the
/// next [before] minutes, the soonest first. Each promised time once.
List<VoiceLine> dueSoonLines(
  Iterable<ServiceOrder> orders, {
  required String myUid,
  required bool isAdmin,
  required int before,
  required DateTime now,
  required Set<String> said,
}) {
  final out = <VoiceLine>[];
  for (final o in orders) {
    final due = o.expectedCompletionAt;
    if (due == null || !_open(o) || !due.isAfter(now)) continue;
    if (!isMyJob(o, myUid: myUid, isAdmin: isAdmin)) continue;
    final left = (due.difference(now).inSeconds / 60).ceil();
    if (left > before) continue;
    final key = 'due:${o.id}@${due.millisecondsSinceEpoch}';
    if (!said.contains(key)) {
      out.add(VoiceLine(key: key, order: o, minutes: left));
    }
  }
  return out..sort((a, b) => a.minutes!.compareTo(b.minutes!));
}

/// The job's number as a person says it: SO-20261022-002 is "2".
String spokenJobNumber(String orderNumber) {
  final last = RegExp(r'(\d+)\D*$').firstMatch(orderNumber)?.group(1);
  if (last == null) return orderNumber;
  final short = last.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  return short;
}
