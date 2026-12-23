/// EXPENSES, OUT OF FIRESTORE
///
/// `shops/{shopId}/expenses`, newest first. The last 400 are kept live —
/// months of a small shop's spending — which is what the list and the
/// reports read.
///
/// What the Salary card writes (a paid month, an advance) lives apart, in
/// `payrollExpenses`, which only an admin can read (firestore.rules). Staff
/// never load it, so a colleague's pay is not in their phone at all. The
/// owner's phone reads both and shows one list.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/expenses/expense.dart';
import 'expense_repository.dart';
import 'firestore_errors.dart';
import 'firestore_paths.dart';

class FirestoreExpenseStore extends ChangeNotifier
    implements ExpenseRepository {
  FirestoreExpenseStore({required this.scope, this.isAdmin = false});

  final ShopScope scope;

  /// Only an admin reads (and writes) the payroll collection.
  final bool isAdmin;

  List<Expense> _plain = const [];
  List<Expense> _payroll = const [];

  /// How many of each collection are kept live.
  static const _kept = 400;

  /// The oldest day of each live list when it was cut at [_kept]; null when
  /// it holds every record.
  DateTime? _plainFrom;
  DateTime? _payrollFrom;
  List<Expense> _all = const [];
  bool _loading = true;
  bool _plainIn = false;
  bool _payrollIn = false;
  String? _error;
  bool _listening = false;
  final _subs = <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];

  /// Ids being moved to the payroll collection, so one is moved once.
  final _moving = <String>{};

  @override
  List<Expense> get expenses => _all;

  @override
  bool get loading => _loading;

  @override
  String? get error => _error;

  void _merge() {
    final byId = <String, Expense>{};
    for (final e in _plain) {
      // A salary expense an older build wrote in the open collection: staff
      // phones hide it at once; an admin's phone moves it (below).
      if (e.isLinked && !isAdmin) continue;
      byId[e.id] = e;
    }
    for (final e in _payroll) {
      byId[e.id] = e;
    }
    _all = List.unmodifiable(newestFirst(byId.values.toList()));
    _loading = !(_plainIn && (_payrollIn || !isAdmin));
    notifyListeners();
  }

  /// Older builds wrote salary expenses with the others. An admin's phone
  /// moves each to the payroll collection (one batch each: written there,
  /// then removed here), so staff can no longer read them.
  void _moveLinked(List<Expense> plain) {
    if (!isAdmin) return;
    for (final e in plain.where((e) => e.isLinked)) {
      if (!_moving.add(e.id)) continue;
      final batch = scope.firestore.batch()
        ..set(scope.payrollExpenses.doc(e.id), e.toMap())
        ..delete(scope.expenses.doc(e.id));
      localWrite(batch.commit()).catchError((Object _) {
        // Tried again the next time the list reloads.
        _moving.remove(e.id);
      });
    }
  }

  @override
  Future<void> load() async {
    if (_listening) return;
    _listening = true;
    _loading = true;
    _error = null;
    notifyListeners();
    void fail(Object e) {
      _loading = false;
      _error = describeFirestoreError(e, 'expenses');
      notifyListeners();
    }

    _subs.add(
      scope.expenses
          .orderBy('spentAt', descending: true)
          .limit(_kept)
          .snapshots()
          .listen((snap) {
            _plain = [
              for (final d in snap.docs) Expense.fromMap(d.id, d.data()),
            ];
            _plainFrom = _oldestIfCut(_plain);
            _plainIn = true;
            _error = null;
            _moveLinked(_plain);
            _merge();
          }, onError: fail),
    );
    if (isAdmin) {
      _subs.add(
        scope.payrollExpenses
            .orderBy('spentAt', descending: true)
            .limit(_kept)
            .snapshots()
            .listen((snap) {
              _payroll = [
                for (final d in snap.docs) Expense.fromMap(d.id, d.data()),
              ];
              _payrollFrom = _oldestIfCut(_payroll);
              _payrollIn = true;
              _merge();
            }, onError: fail),
      );
    }
  }

  static DateTime? _oldestIfCut(List<Expense> list) => list.length < _kept
      ? null
      : list.map((e) => e.spentAt).reduce((a, b) => a.isBefore(b) ? a : b);

  @override
  DateTime? get completeSince {
    final a = _plainFrom;
    final b = _payrollFrom;
    if (a == null || b == null) return a ?? b;
    return a.isAfter(b) ? a : b;
  }

  @override
  Future<List<Expense>> fetchBetween(DateTime from, DateTime to) async {
    // Both shapes a day was ever stored in: ISO text, and an older build's
    // timestamps. A range question matches only its own shape.
    Future<List<Expense>> read(
      CollectionReference<Map<String, dynamic>> col,
    ) async {
      final out = <Expense>[];
      for (final (f, t) in [
        (from.toIso8601String(), to.toIso8601String()),
        (Timestamp.fromDate(from), Timestamp.fromDate(to)),
      ]) {
        final snap = await col
            .where('spentAt', isGreaterThanOrEqualTo: f)
            .where('spentAt', isLessThanOrEqualTo: t)
            .get();
        out.addAll([
          for (final d in snap.docs) Expense.fromMap(d.id, d.data()),
        ]);
      }
      return out;
    }

    final plain = [
      for (final e in await read(scope.expenses))
        // Staff never see a salary an older build filed with the others.
        if (isAdmin || !e.isLinked) e,
    ];
    final payroll = isAdmin ? await read(scope.payrollExpenses) : <Expense>[];
    final byId = {
      for (final e in [...plain, ...payroll]) e.id: e,
    };
    return newestFirst(byId.values.toList());
  }

  @override
  Expense? byId(String id) {
    for (final e in _all) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  String newId() => scope.expenses.doc().id;

  @override
  Future<ExpenseBlock?> save(
    Expense expense,
    ExpenseActor actor, {
    bool viaLink = false,
  }) async {
    final existing = byId(expense.id);
    if ((existing?.isLinked ?? false) && !viaLink) return ExpenseBlock.linked;
    // A salary expense is the owner's alone.
    if (expense.isLinked && !actor.isAdmin) return ExpenseBlock.adminOnly;
    final block = expenseSaveBlock(expense, actor, isNew: existing == null);
    if (block != null) return block;
    final stored = stampExpense(expense, existing, actor);
    final col = stored.isLinked ? scope.payrollExpenses : scope.expenses;
    await localWrite(col.doc(stored.id).set(stored.toMap()));
    return null;
  }

  @override
  Future<ExpenseBlock?> delete(
    String id,
    ExpenseActor actor, {
    bool viaLink = false,
  }) async {
    if (!actor.isAdmin) return ExpenseBlock.adminOnly;
    final linked = byId(id)?.isLinked ?? false;
    if (linked && !viaLink) return ExpenseBlock.linked;
    if (viaLink) {
      // A payment's own expense. One too old for the lists kept here cannot
      // say which collection holds it (an older build used the open one), so
      // it goes from both; deleting what is not there does nothing (R-30).
      final batch = scope.firestore.batch()
        ..delete(scope.payrollExpenses.doc(id))
        ..delete(scope.expenses.doc(id));
      await localWrite(batch.commit());
      return null;
    }
    await localWrite(scope.expenses.doc(id).delete());
    return null;
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
