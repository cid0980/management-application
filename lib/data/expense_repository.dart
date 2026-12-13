/// WHERE EXPENSES COME FROM
///
/// The rules are in `domain/expenses/expense.dart`; the stores apply them on
/// the write, so a hidden button is not the only thing stopping a staff
/// member editing yesterday's rent.
library;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/expenses/expense.dart';

abstract class ExpenseRepository extends ChangeNotifier {
  /// Newest first.
  List<Expense> get expenses;
  bool get loading;
  String? get error;

  Future<void> load();

  /// The live list holds every expense from this moment on; null when it
  /// holds them all. A report reaching back past it asks [fetchBetween], so
  /// no money out is left off an older month.
  DateTime? get completeSince;

  /// Expenses spent between [from] and [to], both included.
  Future<List<Expense>> fetchBetween(DateTime from, DateTime to);

  Expense? byId(String id);

  /// A fresh id for one not saved yet.
  String newId();

  /// Add, or (owner only) change. Null when saved.
  /// [viaLink]: the Salary card changing its own expense; anything else
  /// is refused for a linked one (ExpenseBlock.linked).
  Future<ExpenseBlock?> save(
    Expense expense,
    ExpenseActor actor, {
    bool viaLink = false,
  });

  /// Owner only. Null when deleted.
  Future<ExpenseBlock?> delete(
    String id,
    ExpenseActor actor, {
    bool viaLink = false,
  });
}

/// Shared by both stores: the record as it should be written.
Expense stampExpense(Expense e, Expense? existing, ExpenseActor actor) {
  final now = DateTime.now();
  return e.copyWith(
    kind: e.kind.trim(),
    note: e.note.trim(),
    paidBy: existing?.paidBy.isNotEmpty == true ? existing!.paidBy : actor.uid,
    paidByName: existing?.paidByName.isNotEmpty == true
        ? existing!.paidByName
        : actor.name,
    createdAt: existing?.createdAt ?? now,
    updatedAt: now,
  );
}

class InMemoryExpenseStore extends ChangeNotifier implements ExpenseRepository {
  InMemoryExpenseStore({List<Expense>? seed, this.isAdmin = true}) {
    _all = [...(seed ?? _seed())];
  }

  /// Staff never see what the Salary card wrote (the server hides it too,
  /// firestore.rules).
  final bool isAdmin;

  late List<Expense> _all;
  int _next = 1;

  @override
  List<Expense> get expenses => List.unmodifiable(
    newestFirst(isAdmin ? _all : _all.where((e) => !e.isLinked).toList()),
  );

  @override
  bool get loading => false;

  @override
  String? get error => null;

  @override
  Future<void> load() async {}

  @override
  DateTime? get completeSince => null;

  @override
  Future<List<Expense>> fetchBetween(DateTime from, DateTime to) async => [
    for (final e in expenses)
      if (!e.spentAt.isBefore(from) && !e.spentAt.isAfter(to)) e,
  ];

  @override
  Expense? byId(String id) => _all.firstWhereOrNull((e) => e.id == id);

  @override
  String newId() => 'exp-new-${_next++}';

  @override
  Future<ExpenseBlock?> save(
    Expense expense,
    ExpenseActor actor, {
    bool viaLink = false,
  }) async {
    final existing = byId(expense.id);
    if ((existing?.isLinked ?? false) && !viaLink) return ExpenseBlock.linked;
    if (expense.isLinked && !actor.isAdmin) return ExpenseBlock.adminOnly;
    final block = expenseSaveBlock(expense, actor, isNew: existing == null);
    if (block != null) return block;
    final stored = stampExpense(expense, existing, actor);
    final i = _all.indexWhere((e) => e.id == stored.id);
    if (i >= 0) {
      _all[i] = stored;
    } else {
      _all.add(stored);
    }
    notifyListeners();
    return null;
  }

  @override
  Future<ExpenseBlock?> delete(
    String id,
    ExpenseActor actor, {
    bool viaLink = false,
  }) async {
    if (!actor.isAdmin) return ExpenseBlock.adminOnly;
    if ((byId(id)?.isLinked ?? false) && !viaLink) return ExpenseBlock.linked;
    _all.removeWhere((e) => e.id == id);
    notifyListeners();
    return null;
  }
}

/// A few days of a small shop's spending, for trying the app and for tours.
List<Expense> _seed() {
  final now = DateTime.now();
  DateTime at(int daysAgo, int h) =>
      DateTime(now.year, now.month, now.day - daysAgo, h);
  return [
    Expense(
      id: 'exp-1',
      amount: 60,
      kind: 'Tea & food',
      spentAt: at(0, 11),
      paidByName: 'Mani',
    ),
    Expense(
      id: 'exp-2',
      amount: 1800,
      kind: 'Parts',
      note: 'A54 display from Ritchie Street',
      method: 'UPI',
      spentAt: at(0, 13),
    ),
    Expense(
      id: 'exp-3',
      amount: 120,
      kind: 'Transport',
      note: 'Auto to the market',
      spentAt: at(1, 16),
    ),
    Expense(
      id: 'exp-4',
      amount: 15000,
      kind: 'Rent',
      method: 'UPI',
      spentAt: at(3, 10),
    ),
  ];
}
