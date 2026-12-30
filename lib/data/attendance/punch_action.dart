import '../../domain/attendance/attendance_rules.dart';
import '../../domain/attendance/salary.dart' show PayRate;
import '../../domain/attendance/punch.dart';
import '../../domain/attendance/punch_checks.dart';
import 'attendance_repository.dart';
import 'location_reader.dart';
import 'wifi_reader.dart';

/// How a punch went.
enum PunchOutcome {
  done,

  /// Not written: the screen offers to send it to the owner as a request,
  /// with [PunchResult.reason].
  needsRequest,

  /// A fake (mock) location: refused, and said so.
  mocked,

  /// Refused by the punch check (a second "In" with no "Out" — A5).
  refused,

  /// The owner has not finished setting up attendance (shop location,
  /// opening hours, this person's pay): nothing is written and no request
  /// is offered, because a punch without them means nothing.
  notSetUp,
}

class PunchResult {
  const PunchResult(
    this.outcome, {
    this.reason,
    this.distanceM,
    this.problem,
    this.fix,
    this.gaps = const [],
  });
  final PunchOutcome outcome;

  /// Why the location could not be used (off, not allowed, not read): the
  /// screen says which, instead of a vague "could not be read".
  final FixProblem? fix;
  final PunchProblem? problem;
  final RequestReason? reason;
  final double? distanceM;

  /// With [PunchOutcome.notSetUp]: what is still missing.
  final List<PunchSetup> gaps;
}

/// Where a punch has got to, so the button can say so.
enum PunchStage { readingLocation, saving }

/// THE PUNCH BUTTON'S WORK
///
/// Nothing is recorded until the owner has set the shop's location, the
/// opening hours and (for staff) their pay.
///
/// The shop's Wi-Fi is looked at first, then the location, each only if the
/// owner switched it on and only now (never in the background). Neither at
/// the shop, not read, or offline: nothing is written, and the person can send it to the owner instead.
Future<PunchResult> punchNow({
  required AttendanceRepository repo,
  required LocationReader reader,
  WifiReader wifiReader = const DeviceWifiReader(),
  required String uid,
  required PunchKind kind,
  void Function(PunchStage stage)? onStage,

  /// Staff need a pay rate before they can punch; the owner does not.
  bool needsPay = false,
  num payRate = 0,

  /// This person's rules (the shop's with their own hours, see
  /// [PayRate.rulesFor]): a person with their own punch-in and punch-out
  /// times can punch even before the shop's hours are set.
  AttendanceRules? personRules,
}) async {
  final AttendanceRules rules = repo.rules;
  final gaps = punchSetupGaps(
    personRules ?? rules,
    needsPay: needsPay,
    payRate: payRate,
  );
  if (gaps.isNotEmpty) {
    return PunchResult(PunchOutcome.notSetUp, gaps: gaps);
  }
  double? lat, lng, acc, dist;
  var onWifi = '';
  if (rules.checksWifi) {
    onStage?.call(PunchStage.readingLocation);
    final seen = await wifiReader.readOnce();
    final wifi = seen.wifi;
    if (wifi != null && rules.isShopWifi(wifi)) {
      onWifi = wifi.name;
    } else if (!rules.checksLocation) {
      final problem = seen.problem ?? FixProblem.notOnWifi;
      return PunchResult(
        PunchOutcome.needsRequest,
        reason: problem == FixProblem.notOnWifi
            ? RequestReason.notOnWifi
            : RequestReason.noLocation,
        fix: problem,
      );
    }
  }
  // On the shop's Wi-Fi is enough; the location is the other way.
  if (onWifi.isEmpty && rules.checksLocation) {
    onStage?.call(PunchStage.readingLocation);
    final fix = await reader.readOnce();
    if (fix.problem == FixProblem.mocked) {
      return const PunchResult(PunchOutcome.mocked);
    }
    if (!fix.ok) {
      return PunchResult(
        PunchOutcome.needsRequest,
        reason: RequestReason.noLocation,
        fix: fix.problem,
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
  onStage?.call(PunchStage.saving);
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
        note: onWifi.isEmpty ? '' : 'Wi-Fi: $onWifi',
      ),
    );
  } on PunchRefused {
    return const PunchResult(
      PunchOutcome.needsRequest,
      reason: RequestReason.offline,
    );
  } on PunchProblemException catch (e) {
    return PunchResult(PunchOutcome.refused, problem: e.problem);
  }
  return const PunchResult(PunchOutcome.done);
}
