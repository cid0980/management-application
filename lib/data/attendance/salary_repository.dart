import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/attendance/salary.dart';
import '../../domain/expenses/expense.dart';
import '../../domain/shops/membership.dart';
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

  /// Each person's pay and own hours, by uid. Pay still waiting on an
  /// invite is never in here (see [invitePay]).
  Map<String, PayRate> get rates;

  /// Pay set on an invite to somebody who has not joined yet, by email
  /// (owner only; see "Pay set on an invite" in salary.dart).
  Map<String, PayRate> get invitePay => const {};

  /// Takes away the pay waiting on an invite to [email].
  Future<void> removeInvitePay(String email) async {}

  final _handedOver = <String>{};

  /// Hands pay waiting on an invite to whoever in [members] has joined with
  /// that email: it becomes theirs, unless the owner has set their pay since
  /// (then the waiting one only goes). The joining phone normally does this
  /// itself (auth_state.dart); this is the owner's phone catching any that
  /// could not. Each email is tried once per sign-in, so a refused write is
  /// not tried over and over.
  Future<void> applyInvitePay(Iterable<ShopMember> members) async {
    final moves = invitePayToApply(
      rates: rates,
      waiting: invitePay,
      members: members,
    );
    for (final move in moves) {
      if (!_handedOver.add(move.email)) continue;
      try {
        if (move.give != null) await setRate(move.give!);
        await removeInvitePay(move.email);
      } catch (_) {
        // Tried again at the next sign-in.
      }
    }
  }

  /// Whether the pay rates have been read (an empty map before that is not
  /// "no pay set").
  bool get ratesLoaded => true;

  /// Whether the saved months have been read. Before that a month not in
  /// [months] may still be on the server, with its bonus and cut lines: a
  /// save then would write it without them (R-134).
  bool get monthsLoaded => true;
  List<SalaryAdvance> get advances;
  List<SalaryMonth> get months;

  /// Opens the listeners (only when the module is used).
  Future<void> load();

  Future<void> setRate(PayRate rate);

  /// Marks [day] as leave for [uid], or takes the mark off. Saved on their
  /// pay, so it needs the pay set first; with none it does nothing.
  Future<void> setLeave(String uid, DateTime day, {required bool leave}) async {
    final current = rates[uid];
    if (current == null) return;
    final key = PayRate.leaveKey(day);
    final days = {...current.leave};
    if (leave) {
      days.add(key);
    } else {
      days.remove(key);
    }
    await setRate(current.withLeave(days.toList()..sort()));
  }

  /// [rate], with the leave already saved for that person when [rate]
  /// carries none (the pay sheet never does).
  PayRate keepLeave(PayRate rate) => rate.leaveDays != null
      ? rate
      : rate.withLeave(rates[rate.uid]?.leaveDays);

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
    String payNote = '',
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
  // A refused expense is said, never carried on from: the advance or month
  // would otherwise point at an expense that was not saved (bug review 48).
  final block = await expenses.save(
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
  if (block != null) throw _blockText(block);
  return id;
}

/// A refused expense, as the sentence guardSave shows.
String _blockText(ExpenseBlock block) =>
    block == ExpenseBlock.adminOnly ? kErrNotAllowed : kErrGeneric;

/// Takes away the expense [id] through [expenses], said when refused.
Future<void> _deleteExpense(
  ExpenseRepository expenses,
  String id,
  ExpenseActor actor,
) async {
  final block = await expenses.delete(id, actor, viaLink: true);
  if (block != null) throw _blockText(block);
}

/// The amounts paying [month] carried into the next month (A4).
List<SalaryAdvance> _carriedBy(
  SalaryMonth month,
  List<SalaryAdvance> advances,
) {
  if (month.method != kCarried) return const [];
  final note = 'Carried from ${_monthLabel(month.year, month.month)}';
  return [
    for (final a in advances)
      if (a.uid == month.uid && a.carried && a.note == note) a,
  ];
}

class InMemorySalaryStore extends SalaryRepository {
  InMemorySalaryStore({
    Map<String, PayRate> rates = const {},
    Map<String, PayRate> invitePay = const {},
    List<SalaryAdvance> advances = const [],
    List<SalaryMonth> months = const [],
  }) : _rates = {...rates},
       _invitePay = {...invitePay},
       _advances = [...advances],
       _months = [...months];

  final Map<String, PayRate> _rates;
  final Map<String, PayRate> _invitePay;

  @override
  Map<String, PayRate> get invitePay => Map.unmodifiable(_invitePay);

  @override
  Future<void> removeInvitePay(String email) async {
    _invitePay.remove(email);
    notifyListeners();
  }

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
    _rates[rate.uid] = keepLeave(rate);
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
            note: _withNote('Advance: $name', advance.note),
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
      await _deleteExpense(expenses, advance.expenseId, actor);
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
    String payNote = '',
    required String name,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) => _markPaid(this, month, method, payNote, name, expenses, actor);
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
  Map<String, PayRate> _invitePay = const {};
  List<ShopMember> _members = const [];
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
    _monthsLoaded = false;
    notifyListeners();
    await load();
  }

  bool _ratesLoaded = false;
  @override
  bool get ratesLoaded => _ratesLoaded;
  bool _monthsLoaded = false;
  @override
  bool get monthsLoaded => _monthsLoaded;
  @override
  Map<String, PayRate> get rates => _rates;
  @override
  Map<String, PayRate> get invitePay => _invitePay;
  @override
  List<SalaryAdvance> get advances => _advances;
  @override
  List<SalaryMonth> get months => _months;

  CollectionReference<Map<String, dynamic>> get _rateCol => scope.payRates;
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
          final rates = <String, PayRate>{};
          final waiting = <String, PayRate>{};
          for (final d in s.docs) {
            final email = invitePayEmail(d.id);
            if (email == null) {
              rates[d.id] = PayRate.fromMap(d.id, d.data());
            } else {
              waiting[email] = PayRate.fromMap(d.id, d.data());
            }
          }
          _rates = rates;
          _invitePay = waiting;
          _ratesLoaded = true;
          _ok();
          _handOver();
        }, onError: _fail),
      );
      // Who has joined, so pay waiting on their invite reaches them (the
      // same query the staff page listens to: Firestore serves both from one
      // listen, so this costs no second read).
      _subs.add(
        scope.members.snapshots().listen((s) {
          _members = [
            for (final d in s.docs) ShopMember.fromMap(d.id, d.data()),
          ];
          _handOver();
        }, onError: (_) {}),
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
        _monthsLoaded = true;
        _ok();
      }, onError: _fail),
    );
  }

  void _handOver() {
    if (_invitePay.isEmpty || _members.isEmpty) return;
    applyInvitePay(_members);
  }

  @override
  Future<void> setRate(PayRate rate) =>
      localWrite(_rateCol.doc(rate.uid).set(keepLeave(rate).toMap()));

  @override
  Future<void> removeInvitePay(String email) =>
      localWrite(_rateCol.doc(invitePayId(email)).delete());

  /// The "Salary" expense of a payment, put in [batch] beside the record it
  /// belongs to, so the two are saved together or not at all: with only one
  /// of them refused (attendance switched off, say) the money out and the
  /// card no longer agreed (bug review 48). The same record the expense
  /// store writes for a linked expense (payrollExpenses, owner only).
  String _expenseIn(
    WriteBatch batch,
    ExpenseActor actor, {
    required num amount,
    required String method,
    required String note,
    required String link,
  }) {
    if (amount <= 0) return '';
    if (!actor.isAdmin) throw kErrNotAllowed;
    final expense = Expense(
      id: scope.expenses.doc().id,
      amount: amount,
      kind: 'Salary',
      spentAt: DateTime.now(),
      method: method,
      note: note,
      link: link,
    );
    final block = expenseSaveBlock(expense, actor, isNew: true);
    if (block != null) throw _blockText(block);
    batch.set(
      scope.payrollExpenses.doc(expense.id),
      stampExpense(expense, null, actor).toMap(),
    );
    return expense.id;
  }

  /// A payment's own expense, from both collections (an older build used the
  /// open one; deleting what is not there does nothing, R-30).
  void _deleteExpenseIn(WriteBatch batch, String id) {
    if (id.isEmpty) return;
    batch
      ..delete(scope.payrollExpenses.doc(id))
      ..delete(scope.expenses.doc(id));
  }

  @override
  Future<void> addAdvance(
    SalaryAdvance advance, {
    required String name,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    final ref = _advCol.doc();
    final batch = scope.firestore.batch();
    final expenseId = advance.carried
        ? ''
        : _expenseIn(
            batch,
            actor,
            amount: advance.amount,
            method: advance.method,
            note: _withNote('Advance: $name', advance.note),
            link: 'salaryAdvance:${ref.id}',
          );
    batch.set(ref, {...advance.toMap(), 'expenseId': expenseId});
    await localWrite(batch.commit());
  }

  @override
  Future<void> removeAdvance(
    SalaryAdvance advance, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    if (!actor.isAdmin) throw kErrNotAllowed;
    // One write: the advance and its expense go together, or neither does
    // (bug review 48).
    final batch = scope.firestore.batch();
    _deleteExpenseIn(batch, advance.expenseId);
    batch.delete(_advCol.doc(advance.id));
    await localWrite(batch.commit());
  }

  @override
  Future<void> reopenMonth(
    SalaryMonth month, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    if (!actor.isAdmin) throw kErrNotAllowed;
    // One write: the month's expense (or what it carried) goes and the month
    // opens again together, or nothing changes (bug review 48).
    final batch = scope.firestore.batch();
    _deleteExpenseIn(batch, month.expenseId);
    for (final a in _carriedBy(month, _advances)) {
      _deleteExpenseIn(batch, a.expenseId);
      batch.delete(_advCol.doc(a.id));
    }
    batch.set(
      _monthCol.doc(month.id),
      month
          .copyWith(status: SalaryStatus.draft, method: '', expenseId: '')
          .toMap(),
    );
    await localWrite(batch.commit());
  }

  @override
  Future<void> saveMonth(SalaryMonth month) =>
      localWrite(_monthCol.doc(month.id).set(month.toMap()));

  @override
  Future<void> markPaid(
    SalaryMonth month, {
    required String method,
    String payNote = '',
    required String name,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    final batch = scope.firestore.batch();
    if (month.net < 0) {
      // Owed by the person: carried into next month, no money moves (A4).
      // The carried amount and the closed month in one write.
      final carried = SalaryAdvance(
        id: '',
        uid: month.uid,
        amount: -month.net,
        at: _nextMonthStart(month.year, month.month),
        method: kCarried,
        note: 'Carried from ${_monthLabel(month.year, month.month)}',
        by: actor.uid,
      );
      batch
        ..set(_advCol.doc(), {...carried.toMap(), 'expenseId': ''})
        ..set(
          _monthCol.doc(month.id),
          month
              .copyWith(
                status: SalaryStatus.paid,
                paidAt: DateTime.now(),
                method: kCarried,
                expenseId: '',
              )
              .toMap(),
        );
    } else {
      final expenseId = _expenseIn(
        batch,
        actor,
        amount: month.net,
        method: method,
        note: _withNote(
          'Salary: $name, ${_monthLabel(month.year, month.month)}',
          payNote,
        ),
        link: 'salaryMonth:${month.id}',
      );
      batch.set(
        _monthCol.doc(month.id),
        month
            .copyWith(
              status: SalaryStatus.paid,
              paidAt: DateTime.now(),
              method: method,
              expenseId: expenseId,
            )
            .toMap(),
      );
    }
    await localWrite(batch.commit());
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }
}

/// Pays a month, or carries what is owed (net below zero) into the next.
/// What the expense says, with the payment note typed (owner, 2026-12-29).
String _withNote(String what, String note) =>
    note.trim().isEmpty ? what : '$what · ${note.trim()}';

Future<void> _markPaid(
  SalaryRepository repo,
  SalaryMonth month,
  String method,
  String payNote,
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
    note: _withNote(
      'Salary: $name, ${_monthLabel(month.year, month.month)}',
      payNote,
    ),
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
    await _deleteExpense(expenses, month.expenseId, actor);
  }
  for (final a in _carriedBy(month, [...advances])) {
    await removeAdvance(a, expenses: expenses, actor: actor);
  }
}
