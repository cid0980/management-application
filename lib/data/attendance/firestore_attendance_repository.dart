import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/attendance/attendance_rules.dart';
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
    // The switch: nothing else is read while it is off.
    _subs.add(
      scope.firestore.doc('limits/${scope.shopId}').snapshots().listen((s) {
        final on = s.data()?['attendance'] == true;
        if (on != _enabled) {
          _enabled = on;
          if (on) _listen();
          notifyListeners();
        }
        _loading = false;
      }, onError: (_) {}),
    );
  }

  bool _listening = false;
  void _listen() {
    if (_listening) return;
    _listening = true;
    _subs.add(
      _rulesDoc.snapshots().listen((s) {
        _rules = AttendanceRules.fromMap(s.data() ?? const {});
        notifyListeners();
      }, onError: (_) {}),
    );
    final now = DateTime.now();
    final since = DateTime(now.year, now.month - 1).toUtc();
    Query<Map<String, dynamic>> q = _punchCol.where(
      'at',
      isGreaterThanOrEqualTo: Timestamp.fromDate(since),
    );
    if (!isAdmin) q = _punchCol.where('uid', isEqualTo: uid);
    _subs.add(
      q.snapshots().listen((s) {
        _punches = [for (final d in s.docs) Punch.fromMap(d.id, d.data())]
            .where((p) => isAdmin || !p.at.isBefore(since))
            .toList();
        notifyListeners();
      }, onError: (_) {}),
    );
    final rq = isAdmin
        ? _requestCol.where('status', isEqualTo: 'pending')
        : _requestCol.where('uid', isEqualTo: uid);
    _subs.add(
      rq.snapshots().listen((s) {
        _requests = [
          for (final d in s.docs) PunchRequest.fromMap(d.id, d.data()),
        ]..sort((a, b) => b.claimedAt.compareTo(a.claimedAt));
        notifyListeners();
      }, onError: (_) {}),
    );
  }

  @override
  Future<void> punch(Punch punch) async {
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
  Future<void> request(PunchRequest request) => localWrite(
    _requestCol.doc().set({
      ...request.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  Future<void> addByOwner(Punch punch) => localWrite(
    _punchCol.doc().set({...punch.toMap(), 'at': Timestamp.fromDate(punch.at)}),
  );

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
    // By person only, the month picked here: a uid + time query would need
    // a composite index set up by hand in every project.
    final from = DateTime(year, month);
    final to = DateTime(year, month + 1);
    final s = await _punchCol.where('uid', isEqualTo: who).get();
    return [for (final d in s.docs) Punch.fromMap(d.id, d.data())]
        .where((p) => !p.at.isBefore(from) && p.at.isBefore(to))
        .toList();
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
