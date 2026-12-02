import 'package:flutter/foundation.dart';

import '../../domain/attendance/attendance_rules.dart';
import '../../domain/attendance/punch_checks.dart';
import '../../domain/attendance/punch.dart';

/// Why a punch was not written.
class PunchRefused implements Exception {
  const PunchRefused(this.offline);

  /// No connection to the server: the punch cannot get a true time, so the
  /// screen offers a request instead.
  final bool offline;
}

/// STAFF ATTENDANCE (docs/ATTENDANCE_DESIGN.md)
///
/// [enabled]: on unless the shop owner switched it off in Settings (rules
/// `off`). It used to be limits/{shop}.attendance, set by the app's
/// owner): off, the module appears nowhere. An owner sees everyone's punches
/// and requests; staff see their own.
abstract class AttendanceRepository extends ChangeNotifier {
  /// Why attendance could not be read, or null. Said, never shown as "nobody
  /// in" or "nothing waiting".
  String? get error => null;

  /// Starts the readers again after a failure.
  Future<void> reload() async {}

  bool get enabled;
  bool get loading;
  AttendanceRules get rules;

  /// The loaded window: this month and the last (owner: everyone; staff:
  /// their own). Older months come from [punchesIn].
  List<Punch> get punches;

  /// Owner: every pending request; staff: their own recent ones.
  List<PunchRequest> get requests;

  Future<void> load();

  /// The signed-in person's own punch, at the server's time. Throws
  /// [PunchRefused] when it cannot be stamped truthfully.
  Future<void> punch(Punch punch);

  Future<void> request(PunchRequest request);

  /// The owner marks a punch by hand (someone without a phone, an approved
  /// request) at [at].
  Future<void> addByOwner(Punch punch);

  Future<void> voidPunch(
    String id, {
    required String reason,
    required String by,
  });

  /// Approve (writes the punch at [at]) or refuse a request.
  Future<void> decide(
    PunchRequest request, {
    required bool approve,
    required String by,
    DateTime? at,
  });

  Future<void> saveRules(AttendanceRules rules);

  /// One person's punches in a month, from the server when it is outside
  /// the loaded window.
  Future<List<Punch>> punchesIn(String uid, int year, int month);
}

/// In memory: tests, the web preview, the tour.
class InMemoryAttendanceStore extends AttendanceRepository {
  InMemoryAttendanceStore({
    bool enabled = true,
    AttendanceRules initialRules = const AttendanceRules(),
    List<Punch> seed = const [],
    List<PunchRequest> requests = const [],
    DateTime Function()? clock,
  }) : shopOn = enabled,
       _rules = initialRules,
       _punches = [...seed],
       _requests = [...requests],
       _clock = clock ?? DateTime.now;

  /// Off only in tests that need the shop without attendance; the shop
  /// owner's own switch is [AttendanceRules.off].
  final bool shopOn;

  @override
  bool get enabled => shopOn && !_rules.off;
  AttendanceRules _rules;
  final List<Punch> _punches;
  final List<PunchRequest> _requests;
  final DateTime Function() _clock;
  var _next = 0;

  /// Tests: pretend the phone is offline.
  bool offline = false;

  @override
  bool get loading => false;
  @override
  AttendanceRules get rules => _rules;
  @override
  List<Punch> get punches => List.unmodifiable(_punches);
  @override
  List<PunchRequest> get requests => List.unmodifiable(_requests);

  @override
  Future<void> load() async {}

  Punch _stamped(Punch p, DateTime at) => Punch(
    id: 'punch-${_next++}',
    uid: p.uid,
    kind: p.kind,
    at: at,
    source: p.source,
    by: p.by,
    lat: p.lat,
    lng: p.lng,
    accuracyM: p.accuracyM,
    distanceM: p.distanceM,
    outsideShop: p.outsideShop,
    note: p.note,
  );

  void _check(
    Punch p, {
    required DateTime at,
    bool live = false,
    bool isRequest = false,
  }) {
    final problem = punchProblem(
      uid: p.uid,
      kind: p.kind,
      at: at,
      now: _clock(),
      punches: _punches,
      requests: _requests,
      live: live,
      isRequest: isRequest,
    );
    if (problem != null) throw PunchProblemException(problem);
  }

  @override
  Future<void> punch(Punch punch) async {
    if (offline) throw const PunchRefused(true);
    _check(punch, at: _clock(), live: true);
    _punches.add(_stamped(punch, _clock()));
    notifyListeners();
  }

  @override
  Future<void> request(PunchRequest request) async {
    _check(
      Punch(
        id: '',
        uid: request.uid,
        kind: request.kind,
        at: request.claimedAt,
        source: 'request',
        by: request.uid,
      ),
      at: request.claimedAt,
      isRequest: true,
    );
    _requests.add(
      PunchRequest(
        id: 'req-${_next++}',
        uid: request.uid,
        kind: request.kind,
        claimedAt: request.claimedAt,
        reason: request.reason,
        note: request.note,
        name: request.name,
        createdAt: _clock(),
      ),
    );
    notifyListeners();
  }

  @override
  Future<void> addByOwner(Punch punch) async {
    _check(punch, at: punch.at);
    _punches.add(_stamped(punch, punch.at));
    notifyListeners();
  }

  @override
  Future<void> voidPunch(
    String id, {
    required String reason,
    required String by,
  }) async {
    final i = _punches.indexWhere((p) => p.id == id);
    if (i < 0) return;
    _punches[i] = _punches[i].copyWith(
      voided: true,
      voidReason: reason,
      voidBy: by,
    );
    notifyListeners();
  }

  @override
  Future<void> decide(
    PunchRequest request, {
    required bool approve,
    required String by,
    DateTime? at,
  }) async {
    if (approve) {
      final when = at ?? request.claimedAt;
      _check(
        Punch(
          id: '',
          uid: request.uid,
          kind: request.kind,
          at: when,
          source: 'request',
          by: by,
        ),
        at: when,
      );
    }
    final i = _requests.indexWhere((r) => r.id == request.id);
    if (i >= 0) _requests.removeAt(i);
    if (approve) {
      _punches.add(
        _stamped(
          Punch(
            id: '',
            uid: request.uid,
            kind: request.kind,
            at: at ?? request.claimedAt,
            source: 'request',
            by: by,
            note: request.note,
          ),
          at ?? request.claimedAt,
        ),
      );
    }
    notifyListeners();
  }

  @override
  Future<void> saveRules(AttendanceRules rules) async {
    _rules = rules;
    notifyListeners();
  }

  @override
  Future<List<Punch>> punchesIn(String uid, int year, int month) async => [
    for (final p in _punches)
      if (p.uid == uid && p.at.year == year && p.at.month == month) p,
  ];
}
