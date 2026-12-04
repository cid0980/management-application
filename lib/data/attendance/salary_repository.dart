import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/attendance/salary.dart';
import '../../domain/expenses/expense.dart';
import '../expense_repository.dart';
import '../firestore_errors.dart';
import '../firestore_paths.dart';

/// PAY (phase 2, docs/ATTENDANCE_DESIGN.md)
///
/// Rates, advances and worked-out months. The owner reads and writes all;
/// a staff member reads only their own (firestore.rules). Money handed over
/// — an advance, a month paid — is also written as a "Salary" expense, so
/// Reports and the drawer see it.
abstract class SalaryRepository extends ChangeNotifier {
  /// Why pay could not be read, or null. A failed read is said, never shown
  /// as "no pay set yet": the owner could set a second rate over the real one.
  String? get error => null;

  /// Starts the readers again after a failure.
  Future<void> reload() async {}

  Map<String, PayRate> get rates;

  /// Whether the pay rates have been read (an empty map before that is not
  /// "no pay set").
  bool get ratesLoaded => true;
  List<SalaryAdvance> get advances;
  List<SalaryMonth> get months;

  /// Opens the listeners (only when the module is used).
  Future<void> load();

  Future<void> setRate(PayRate rate);

  /// Gives an advance: kept against the month, and money out today.
  Future<void> addAdvance(
    SalaryAdvance advance, {
    required String name,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  });

  /// Saves the month as worked out (a draft until paid).
  Future<void> saveMonth(SalaryMonth month);

  /// Marks the month paid: the net goes out as a "Salary" expense. A month
  /// that ends owing (net below zero) is never "paid": what is owed is
  /// carried to the next month as a deduction, and no money moves (A4).
  Future<void> markPaid(
    SalaryMonth month, {
    required String method,
    required String name,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  });

  /// Takes an advance back off the books, with the expense it wrote: one
  /// payment, two views (fix prompt 108, A2).
  Future<void> removeAdvance(
    SalaryAdvance advance, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  });

  /// Opens a paid month again: its "Salary" expense (or the amount carried
  /// to the next month) goes, and the month can be changed (A4).
  Future<void> reopenMonth(
    SalaryMonth month, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  });
}

/// The first day of the month after [year]/[month], at noon.
DateTime _nextMonthStart(int year, int month) =>
    DateTime(year, month + 1, 1, 12);

String _monthLabel(int year, int month) =>
    '${month.toString().padLeft(2, '0')}/$year';

Future<String> _expense(
  ExpenseRepository expenses,
  ExpenseActor actor, {
  required num amount,
  required String method,
  required String note,
  required String link,
}) async {
  if (amount <= 0) return '';
  final id = expenses.newId();
  await expenses.save(
    Expense(
      id: id,
      amount: amount,
      kind: 'Salary',
      spentAt: DateTime.now(),
      method: method,
      note: note,
      link: link,
    ),
    actor,
    viaLink: true,
  );
  return id;
}

class InMemorySalaryStore extends SalaryRepository {
  InMemorySalaryStore({
    Map<String, PayRate> rates = const {},
    List<SalaryAdvance> advances = const [],
    List<SalaryMonth> months = const [],
  }) : _rates = {...rates},
       _advances = [...advances],
       _months = [...months];

  final Map<String, PayRate> _rates;
  final List<SalaryAdvance> _advances;
  final List<SalaryMonth> _months;
  var _next = 0;

  @override
  Map<String, PayRate> get rates => Map.unmodifiable(_rates);
  @override
  List<SalaryAdvance> get advances => List.unmodifiable(_advances);
  @override
  List<SalaryMonth> get months => List.unmodifiable(_months);

  @override
  Future<void> load() async {}

  @override
  Future<void> setRate(PayRate rate) async {
    _rates[rate.uid] = rate;
    notifyListeners();
  }

  @override
  Future<void> addAdvance(
    SalaryAdvance advance, {
    required String name,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    final id = 'adv-${_next++}';
    final expenseId = advance.carried
        ? ''
        : await _expense(
            expenses,
            actor,
            amount: advance.amount,
            method: advance.method,
            note: 'Advance: $name',
            link: 'salaryAdvance:$id',
          );
    _advances.add(
      SalaryAdvance(
        id: id,
        uid: advance.uid,
        amount: advance.amount,
        at: advance.at,
        method: advance.method,
        note: advance.note,
        by: advance.by,
        expenseId: expenseId,
      ),
    );
    notifyListeners();
  }

  @override
  Future<void> removeAdvance(
    SalaryAdvance advance, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    if (advance.expenseId.isNotEmpty) {
      await expenses.delete(advance.expenseId, actor, viaLink: true);
    }
    _advances.removeWhere((a) => a.id == advance.id);
    notifyListeners();
  }

  @override
  Future<void> reopenMonth(
    SalaryMonth month, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    await _undoPaid(month, expenses, actor, _advances, removeAdvance);
    await saveMonth(
      month.copyWith(status: SalaryStatus.draft, method: '', expenseId: ''),
    );
  }

  @override
  Future<void> saveMonth(SalaryMonth month) async {
    _months.removeWhere((m) => m.id == month.id);
    _months.add(month);
    notifyListeners();
  }

  @override
  Future<void> markPaid(
    SalaryMonth month, {
    required String method,
    required String name,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) => _markPaid(this, month, method, name, expenses, actor);
}

class FirestoreSalaryStore extends SalaryRepository {
  FirestoreSalaryStore({
    required this.scope,
    required this.uid,
    required this.isAdmin,
  });

  final ShopScope scope;
  final String uid;
  final bool isAdmin;

  Map<String, PayRate> _rates = const {};
  List<SalaryAdvance> _advances = const [];
  List<SalaryMonth> _months = const [];
  final _subs = <StreamSubscription<Object?>>[];
  bool _started = false;
  String? _error;

  @override
  String? get error => _error;

  void _ok() {
    if (_error != null) _error = null;
    notifyListeners();
  }

  /// A dropped connection is not an error: Firestore keeps working on its
  /// copy. Anything else (not allowed, say) is said.
  void _fail(Object e) {
    if (e is FirebaseException && e.code == 'unavailable') return;
    _error = describeFirestoreError(e, 'pay');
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
    notifyListeners();
    await load();
  }

  bool _ratesLoaded = false;
  @override
  bool get ratesLoaded => _ratesLoaded;
  @override
  Map<String, PayRate> get rates => _rates;
  @override
  List<SalaryAdvance> get advances => _advances;
  @override
  List<SalaryMonth> get months => _months;

  CollectionReference<Map<String, dynamic>> get _rateCol =>
      scope.collection('payRates');
  CollectionReference<Map<String, dynamic>> get _advCol =>
      scope.collection('salaryAdvances');
  CollectionReference<Map<String, dynamic>> get _monthCol =>
      scope.collection('salaryMonths');

  @override
  Future<void> load() async {
    if (_started || uid.isEmpty) return;
    _started = true;
    // Staff: only their own (the rules refuse anything wider).
    if (isAdmin) {
      _subs.add(
        _rateCol.snapshots().listen((s) {
          _rates = {
            for (final d in s.docs) d.id: PayRate.fromMap(d.id, d.data()),
          };
          _ratesLoaded = true;
          _ok();
        }, onError: _fail),
      );
    } else {
      _subs.add(
        _rateCol.doc(uid).snapshots().listen((d) {
          _rates = {
            if (d.exists) uid: PayRate.fromMap(uid, d.data() ?? const {}),
          };
          _ratesLoaded = true;
          _ok();
        }, onError: _fail),
      );
    }
    Query<Map<String, dynamic>> mine(
      CollectionReference<Map<String, dynamic>> c,
    ) => isAdmin ? c : c.where('uid', isEqualTo: uid);
    _subs.add(
      mine(_advCol).snapshots().listen((s) {
        _advances = [
          for (final d in s.docs) SalaryAdvance.fromMap(d.id, d.data()),
        ];
        _ok();
      }, onError: _fail),
    );
    _subs.add(
      mine(_monthCol).snapshots().listen((s) {
        _months = [for (final d in s.docs) SalaryMonth.fromMap(d.data())];
        _ok();
      }, onError: _fail),
    );
  }

  @override
  Future<void> setRate(PayRate rate) =>
      localWrite(_rateCol.doc(rate.uid).set(rate.toMap()));

  @override
  Future<void> addAdvance(
    SalaryAdvance advance, {
    required String name,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    final ref = _advCol.doc();
    final expenseId = advance.carried
        ? ''
        : await _expense(
            expenses,
            actor,
            amount: advance.amount,
            method: advance.method,
            note: 'Advance: $name',
            link: 'salaryAdvance:${ref.id}',
          );
    await localWrite(ref.set({...advance.toMap(), 'expenseId': expenseId}));
  }

  @override
  Future<void> removeAdvance(
    SalaryAdvance advance, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    if (advance.expenseId.isNotEmpty) {
      await expenses.delete(advance.expenseId, actor, viaLink: true);
    }
    await localWrite(_advCol.doc(advance.id).delete());
  }

  @override
  Future<void> reopenMonth(
    SalaryMonth month, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    await _undoPaid(month, expenses, actor, _advances, removeAdvance);
    await saveMonth(
      month.copyWith(status: SalaryStatus.draft, method: '', expenseId: ''),
    );
  }

  @override
  Future<void> saveMonth(SalaryMonth month) =>
      localWrite(_monthCol.doc(month.id).set(month.toMap()));

  @override
  Future<void> markPaid(
    SalaryMonth month, {
    required String method,
    required String name,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) => _markPaid(this, month, method, name, expenses, actor);

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}

/// Pays a month, or carries what is owed (net below zero) into the next.
Future<void> _markPaid(
  SalaryRepository repo,
  SalaryMonth month,
  String method,
  String name,
  ExpenseRepository expenses,
  ExpenseActor actor,
) async {
  if (month.net < 0) {
    // Owed by the person: never "paid". It comes off next month's pay as a
    // carried amount; no money moves (fix prompt 108, A4).
    await repo.addAdvance(
      SalaryAdvance(
        id: '',
        uid: month.uid,
        amount: -month.net,
        at: _nextMonthStart(month.year, month.month),
        method: kCarried,
        note: 'Carried from ${_monthLabel(month.year, month.month)}',
        by: actor.uid,
      ),
      name: name,
      expenses: expenses,
      actor: actor,
    );
    await repo.saveMonth(
      month.copyWith(
        status: SalaryStatus.paid,
        paidAt: DateTime.now(),
        method: kCarried,
        expenseId: '',
      ),
    );
    return;
  }
  final expenseId = await _expense(
    expenses,
    actor,
    amount: month.net,
    method: method,
    note: 'Salary: $name, ${_monthLabel(month.year, month.month)}',
    link: 'salaryMonth:${month.id}',
  );
  await repo.saveMonth(
    month.copyWith(
      status: SalaryStatus.paid,
      paidAt: DateTime.now(),
      method: method,
      expenseId: expenseId,
    ),
  );
}

/// What paying [month] wrote, taken back: its expense, or the amount it
/// carried into the next month.
Future<void> _undoPaid(
  SalaryMonth month,
  ExpenseRepository expenses,
  ExpenseActor actor,
  List<SalaryAdvance> advances,
  Future<void> Function(
    SalaryAdvance, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  })
  removeAdvance,
) async {
  if (month.expenseId.isNotEmpty) {
    await expenses.delete(month.expenseId, actor, viaLink: true);
  }
  if (month.method == kCarried) {
    final note = 'Carried from ${_monthLabel(month.year, month.month)}';
    for (final a in [...advances]) {
      if (a.uid == month.uid && a.carried && a.note == note) {
        await removeAdvance(a, expenses: expenses, actor: actor);
      }
    }
  }
}
