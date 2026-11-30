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
  Map<String, PayRate> get rates;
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

  /// Marks the month paid: the net goes out as a "Salary" expense.
  Future<void> markPaid(
    SalaryMonth month, {
    required String method,
    required String name,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  });
}

String _monthLabel(int year, int month) =>
    '${month.toString().padLeft(2, '0')}/$year';

Future<void> _expense(
  ExpenseRepository expenses,
  ExpenseActor actor, {
  required num amount,
  required String method,
  required String note,
}) async {
  if (amount <= 0) return;
  await expenses.save(
    Expense(
      id: expenses.newId(),
      amount: amount,
      kind: 'Salary',
      spentAt: DateTime.now(),
      method: method,
      note: note,
    ),
    actor,
  );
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
    _advances.add(
      SalaryAdvance(
        id: 'adv-${_next++}',
        uid: advance.uid,
        amount: advance.amount,
        at: advance.at,
        method: advance.method,
        note: advance.note,
        by: advance.by,
      ),
    );
    await _expense(
      expenses,
      actor,
      amount: advance.amount,
      method: advance.method,
      note: 'Advance: $name',
    );
    notifyListeners();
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
  }) async {
    await _expense(
      expenses,
      actor,
      amount: month.net,
      method: method,
      note: 'Salary: $name, ${_monthLabel(month.year, month.month)}',
    );
    await saveMonth(
      month.copyWith(
        status: SalaryStatus.paid,
        paidAt: DateTime.now(),
        method: method,
      ),
    );
  }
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
          notifyListeners();
        }, onError: (_) {}),
      );
    } else {
      _subs.add(
        _rateCol.doc(uid).snapshots().listen((d) {
          _rates = {
            if (d.exists) uid: PayRate.fromMap(uid, d.data() ?? const {}),
          };
          notifyListeners();
        }, onError: (_) {}),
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
        notifyListeners();
      }, onError: (_) {}),
    );
    _subs.add(
      mine(_monthCol).snapshots().listen((s) {
        _months = [for (final d in s.docs) SalaryMonth.fromMap(d.data())];
        notifyListeners();
      }, onError: (_) {}),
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
    await localWrite(_advCol.doc().set(advance.toMap()));
    await _expense(
      expenses,
      actor,
      amount: advance.amount,
      method: advance.method,
      note: 'Advance: $name',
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
  }) async {
    await _expense(
      expenses,
      actor,
      amount: month.net,
      method: method,
      note: 'Salary: $name, ${_monthLabel(month.year, month.month)}',
    );
    await saveMonth(
      month.copyWith(
        status: SalaryStatus.paid,
        paidAt: DateTime.now(),
        method: method,
      ),
    );
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}
