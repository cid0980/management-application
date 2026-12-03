/// WHAT MAY BE RECORDED AS A PUNCH (fix prompt 108, A3 and A5)
///
/// One check for every way a punch or a request is recorded: the staff
/// member's own punch, "Forgot to punch", the owner's "Other time" on a
/// request, and "Add a punch by hand". The rules (firestore.rules) refuse a
/// time that has not come as well.
library;

import 'punch.dart';

enum PunchProblem {
  /// Today, later than now: something that has not happened.
  future,

  /// The same request already waits for the owner.
  requestWaiting,

  /// A punch of that kind at that minute is already there.
  sameAsPunch,

  /// A second "In" with no "Out" since (or a second "Out").
  sameKindTwice,
}

/// A minute of slack for phone clocks a little ahead of the server.
const Duration kPunchClockSlack = Duration(minutes: 1);

bool _sameMinute(DateTime a, DateTime b) {
  final x = a.toLocal();
  final y = b.toLocal();
  return x.year == y.year &&
      x.month == y.month &&
      x.day == y.day &&
      x.hour == y.hour &&
      x.minute == y.minute;
}

/// Why a punch of [kind] at [at] for [uid] may not be recorded, or null.
///
/// [live]: the person's own punch, now — then the last punch of the day
/// must not be of the same kind (A5: a second "In" with no "Out").
PunchProblem? punchProblem({
  required String uid,
  required PunchKind kind,
  required DateTime at,
  required DateTime now,
  required Iterable<Punch> punches,
  Iterable<PunchRequest> requests = const [],
  bool isRequest = false,
  bool live = false,
}) {
  if (at.isAfter(now.add(kPunchClockSlack))) return PunchProblem.future;
  final mine = punches.where((p) => p.uid == uid && !p.voided);
  if (mine.any((p) => p.kind == kind && _sameMinute(p.at, at))) {
    return PunchProblem.sameAsPunch;
  }
  if (isRequest &&
      requests.any(
        (r) =>
            r.pending &&
            r.uid == uid &&
            r.kind == kind &&
            _sameMinute(r.claimedAt, at),
      )) {
    return PunchProblem.requestWaiting;
  }
  if (live) {
    final today = mine.where((p) {
      final d = p.at.toLocal();
      final n = now.toLocal();
      return d.year == n.year && d.month == n.month && d.day == n.day;
    }).toList()..sort((a, b) => a.at.compareTo(b.at));
    if (today.isNotEmpty && today.last.kind == kind) {
      return PunchProblem.sameKindTwice;
    }
  }
  return null;
}

/// The ONE kind a punch for [uid] at [at] can be, from what they did before.
///
/// After an "Out" (or with nothing before it) the next is an "In"; after an
/// "In" it is an "Out", on the same day or within [kMaxShift] of it (a shift
/// that runs past midnight). An "In" left open since an earlier day is a day
/// the owner settles: a new day starts with an "In" again. A waiting request
/// counts as the punch it will become. The "Forgot to punch" sheet offers only
/// this, so nobody is asked to choose between a right and a wrong answer.
PunchKind nextKindFor({
  required String uid,
  required DateTime at,
  required Iterable<Punch> punches,
  Iterable<PunchRequest> requests = const [],
}) {
  final before = <({DateTime at, PunchKind kind})>[
    for (final p in punches)
      if (p.uid == uid && !p.voided && p.at.isBefore(at))
        (at: p.at, kind: p.kind),
    for (final r in requests)
      if (r.uid == uid && r.pending && r.claimedAt.isBefore(at))
        (at: r.claimedAt, kind: r.kind),
  ]..sort((a, b) => a.at.compareTo(b.at));
  if (before.isEmpty) return PunchKind.pin;
  final last = before.last;
  if (last.kind == PunchKind.pout) return PunchKind.pin;
  final la = last.at.toLocal();
  final ta = at.toLocal();
  final sameDay =
      la.year == ta.year && la.month == ta.month && la.day == ta.day;
  return sameDay || at.difference(last.at) <= kMaxShiftForPunch
      ? PunchKind.pout
      : PunchKind.pin;
}

/// How long an "In" waits for its "Out" (the same 16 hours the day sheet uses).
const Duration kMaxShiftForPunch = Duration(hours: 16);

/// Thrown by the stores when [punchProblem] refuses a write.
class PunchProblemException implements Exception {
  const PunchProblemException(this.problem);
  final PunchProblem problem;
}
