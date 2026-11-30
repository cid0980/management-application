import '../../domain/attendance/attendance_rules.dart';
import '../../domain/attendance/punch.dart';
import 'attendance_repository.dart';
import 'location_reader.dart';

/// How a punch went.
enum PunchOutcome {
  done,

  /// Not written: the screen offers to send it to the owner as a request,
  /// with [PunchResult.reason].
  needsRequest,

  /// A fake (mock) location: refused, and said so.
  mocked,
}

class PunchResult {
  const PunchResult(this.outcome, {this.reason, this.distanceM});
  final PunchOutcome outcome;
  final RequestReason? reason;
  final double? distanceM;
}

/// THE PUNCH BUTTON'S WORK
///
/// The location is read only when the shop checks it, and only now (never
/// in the background). Outside the shop, no location, or offline: nothing is
/// written, and the person can send it to the owner instead.
Future<PunchResult> punchNow({
  required AttendanceRepository repo,
  required LocationReader reader,
  required String uid,
  required PunchKind kind,
}) async {
  final AttendanceRules rules = repo.rules;
  double? lat, lng, acc, dist;
  if (rules.checksLocation) {
    final fix = await reader.readOnce();
    if (fix.problem == FixProblem.mocked) {
      return const PunchResult(PunchOutcome.mocked);
    }
    if (!fix.ok) {
      return const PunchResult(
        PunchOutcome.needsRequest,
        reason: RequestReason.noLocation,
      );
    }
    lat = fix.lat;
    lng = fix.lng;
    acc = fix.accuracyM;
    dist = distanceMeters(fix.lat, fix.lng, rules.shopLat!, rules.shopLng!);
    if (dist > rules.radiusM) {
      return PunchResult(
        PunchOutcome.needsRequest,
        reason: RequestReason.outsideShop,
        distanceM: dist,
      );
    }
  }
  try {
    await repo.punch(
      Punch(
        id: '',
        uid: uid,
        kind: kind,
        at: DateTime.now(),
        by: uid,
        lat: lat,
        lng: lng,
        accuracyM: acc,
        distanceM: dist,
      ),
    );
  } on PunchRefused {
    return const PunchResult(
      PunchOutcome.needsRequest,
      reason: RequestReason.offline,
    );
  }
  return const PunchResult(PunchOutcome.done);
}
