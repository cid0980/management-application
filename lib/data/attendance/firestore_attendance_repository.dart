import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/attendance/attendance_rules.dart';
import '../../domain/attendance/punch_checks.dart';
import '../../domain/attendance/punch.dart';
import '../firestore_errors.dart';
import '../firestore_paths.dart';
import 'attendance_repository.dart';

/// ATTENDANCE IN FIRESTORE
///
/// Who may read and write what is in firestore.rules (tested in
/// test/rules/attendance.test.mjs); this only asks for what the rules allow:
/// staff query their own punches (`where uid == me`), never the collection.
///
/// A punch is written in a transaction with the server's time. A transaction
/// fails offline instead of waiting in the queue, so a punch is never stamped
/// with the time it happened to sync: offline, the screen offers a request.
class FirestoreAttendanceStore extends AttendanceRepository {
  FirestoreAttendanceStore({
    required this.scope,
    required this.uid,
    required this.isAdmin,
  });

  final ShopScope scope;
  final String uid;
  final bool isAdmin;

  bool _enabled = false;
  bool _loading = true;
  AttendanceRules _rules = const AttendanceRules();
  List<Punch> _punches = const [];
  List<PunchRequest> _requests = const [];
  final _subs = <StreamSubscription<Object?>>[];
  bool _started = false;
  String? _error;

  @override
  String? get error => _error;

  /// A dropped connection is not an error: Firestore keeps working on its
  /// copy. Anything else (not allowed, say) is said.
  void _fail(Object e) {
    if (e is FirebaseException && e.code == 'unavailable') return;
    _error = describeFirestoreError(e, 'attendance');
    _loading = false;
    notifyListeners();
  }

  @override
  Future<void> reload() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    _error = null;
    _started = false;
    _listening = false;
    _enabled = false;
    _loading = true;
    notifyListeners();
    await load();
  }

  @override
  bool get enabled => _enabled;
  @override
  bool get loading => _loading;
  @override
  AttendanceRules get rules => _rules;
  @override
  List<Punch> get punches => _punches;
  @override
  List<PunchRequest> get requests => _requests;

  CollectionReference<Map<String, dynamic>> get _punchCol =>
      scope.collection('punches');
  CollectionReference<Map<String, dynamic>> get _requestCol =>
      scope.collection('punchRequests');
  DocumentReference<Map<String, dynamic>> get _rulesDoc =>
      scope.doc('attendanceRules', 'current');

  @override
  Future<void> load() async {
    if (_started || uid.isEmpty) return;
    _started = true;
    // On for every shop unless its owner switched it off (the rules
    // document's `off`); punches and requests are read only while it is on.
    _subs.add(
      _rulesDoc.snapshots().listen((s) {
        _rules = AttendanceRules.fromMap(s.data() ?? const {});
        final on = !_rules.off;
        if (on != _enabled) {
          _enabled = on;
          if (on) _listen();
        }
        _loading = false;
        _error = null;
        notifyListeners();
      }, onError: _fail),
    );
  }

  bool _listening = false;
  void _listen() {
    if (_listening) return;
    _listening = true;
    final now = DateTime.now();
    final since = DateTime(now.year, now.month - 1).toUtc();
    final fromSince = Timestamp.fromDate(since);
    // Staff read their own punches of the last month and this one, not
    // every punch they ever made (700 a year, each time the app opens).
    // Asked by person and time: the index in firestore.indexes.json. Until
    // it is deployed the server refuses the question; then all of theirs
    // are read and the older ones dropped here, as before.
    void listen(Query<Map<String, dynamic>> q, {bool fallback = false}) {
      _subs.add(
        q.snapshots().listen(
          (s) {
            _punches = [for (final d in s.docs) Punch.fromMap(d.id, d.data())]
                .where((p) => isAdmin || !p.at.isBefore(since))
                .toList();
            _error = null;
            notifyListeners();
          },
          onError: (Object e) {
            if (!fallback && _needsIndex(e)) {
              listen(_punchCol.where('uid', isEqualTo: uid), fallback: true);
              return;
            }
            _fail(e);
          },
        ),
      );
    }

    listen(
      isAdmin
          ? _punchCol.where('at', isGreaterThanOrEqualTo: fromSince)
          : _punchCol
                .where('uid', isEqualTo: uid)
                .where('at', isGreaterThanOrEqualTo: fromSince),
      fallback: isAdmin,
    );
    final rq = isAdmin
        ? _requestCol.where('status', isEqualTo: 'pending')
        : _requestCol.where('uid', isEqualTo: uid);
    _subs.add(
      rq.snapshots().listen((s) {
        _requests = [
          for (final d in s.docs) PunchRequest.fromMap(d.id, d.data()),
        ]..sort((a, b) => b.claimedAt.compareTo(a.claimedAt));
        _error = null;
        notifyListeners();
      }, onError: _fail),
    );
  }

  /// The shared check, against what this phone has loaded (the rules refuse
  /// a future time on the server as well).
  void _check(
    String uid,
    PunchKind kind,
    DateTime at, {
    bool live = false,
    bool isRequest = false,
  }) {
    final problem = punchProblem(
      uid: uid,
      kind: kind,
      at: at,
      now: DateTime.now(),
      punches: _punches,
      requests: _requests,
      live: live,
      isRequest: isRequest,
    );
    if (problem != null) throw PunchProblemException(problem);
  }

  @override
  Future<void> punch(Punch punch) async {
    _check(punch.uid, punch.kind, DateTime.now(), live: true);
    final ref = _punchCol.doc();
    try {
      await scope.firestore.runTransaction((tx) async {
        tx.set(ref, {...punch.toMap(), 'at': FieldValue.serverTimestamp()});
      }, timeout: const Duration(seconds: 12));
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
        throw const PunchRefused(true);
      }
      rethrow;
    } on TimeoutException {
      throw const PunchRefused(true);
    }
  }

  @override
  Future<void> request(PunchRequest request) {
    _check(request.uid, request.kind, request.claimedAt, isRequest: true);
    return localWrite(
      _requestCol.doc().set({
        ...request.toMap(),
        // A timestamp, so the rules can refuse a time that has not come.
        'claimedAt': Timestamp.fromDate(request.claimedAt),
        'createdAt': FieldValue.serverTimestamp(),
      }),
    );
  }

  @override
  Future<void> addByOwner(Punch punch) {
    _check(punch.uid, punch.kind, punch.at);
    return localWrite(
      _punchCol.doc().set({
        ...punch.toMap(),
        'at': Timestamp.fromDate(punch.at),
      }),
    );
  }

  @override
  Future<void> voidPunch(
    String id, {
    required String reason,
    required String by,
  }) => localWrite(
    _punchCol.doc(id).update({
      'void': true,
      'voidReason': reason,
      'voidBy': by,
    }),
  );

  @override
  Future<void> decide(
    PunchRequest request, {
    required bool approve,
    required String by,
    DateTime? at,
  }) async {
    if (approve) {
      _check(request.uid, request.kind, at ?? request.claimedAt);
    }
    final batch = scope.firestore.batch();
    batch.update(_requestCol.doc(request.id), {
      'status': approve ? 'approved' : 'refused',
      'decidedBy': by,
      'decidedAt': FieldValue.serverTimestamp(),
    });
    if (approve) {
      batch.set(_punchCol.doc(), {
        ...Punch(
          id: '',
          uid: request.uid,
          kind: request.kind,
          at: at ?? request.claimedAt,
          source: 'request',
          by: by,
          note: request.note,
        ).toMap(),
        'at': Timestamp.fromDate(at ?? request.claimedAt),
      });
    }
    await localWrite(batch.commit());
  }

  @override
  Future<void> saveRules(AttendanceRules rules) =>
      localWrite(_rulesDoc.set(rules.toMap()));

  @override
  Future<List<Punch>> punchesIn(String who, int year, int month) async {
    // That month's punches only, by person and time (the index in
    // firestore.indexes.json). Until the index is deployed, all of that
    // person's punches, and the month picked here.
    final from = DateTime(year, month);
    final to = DateTime(year, month + 1);
    QuerySnapshot<Map<String, dynamic>> s;
    try {
      s = await _punchCol
          .where('uid', isEqualTo: who)
          .where('at', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
          .where('at', isLessThan: Timestamp.fromDate(to))
          .get();
    } catch (e) {
      if (!_needsIndex(e)) rethrow;
      s = await _punchCol.where('uid', isEqualTo: who).get();
    }
    return [for (final d in s.docs) Punch.fromMap(d.id, d.data())]
        .where((p) => !p.at.isBefore(from) && p.at.isBefore(to))
        .toList();
  }

  /// The server's answer to a question its indexes cannot serve yet.
  static bool _needsIndex(Object e) =>
      e is FirebaseException && e.code == 'failed-precondition';

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
