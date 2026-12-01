// Fix prompt 108, A2 and A4: one payment, two views; closing a month says
// what it closes, can be undone, and never "pays" a month that ends owing.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/expenses/expense.dart';

const _owner = ExpenseActor(uid: 'o', isAdmin: true, name: 'Owner');

SalaryMonth _month(num net) => SalaryMonth(
  uid: 'ravi',
  year: 2026,
  month: 11,
  basis: PayBasis.monthly,
  rate: 3100,
  rules: const {},
  daysWorked: 1,
  paidDays: 1,
  hours: 8,
  lateMarks: 0,
  overtimeHours: 0,
  openDays: 0,
  gross: 3100,
  lateDeduction: 0,
  overtimePay: 0,
  advances: 0,
  lines: const [],
  net: net,
);

void main() {
  late InMemorySalaryStore salary;
  late InMemoryExpenseStore expenses;
  setUp(() {
    salary = InMemorySalaryStore();
    expenses = InMemoryExpenseStore(seed: const []);
  });

  test('an advance is one payment: its expense cannot be changed or deleted '
      'on its own, and removing the advance removes the expense', () async {
    await salary.addAdvance(
      SalaryAdvance(
        id: '',
        uid: 'ravi',
        amount: 5000,
        at: DateTime(2026, 12, 1),
      ),
      name: 'Ravi',
      expenses: expenses,
      actor: _owner,
    );
    final exp = expenses.expenses.single;
    expect(exp.isLinked, isTrue);
    expect(salary.advances.single.expenseId, exp.id);

    expect(
      await expenses.save(exp.copyWith(amount: 1000), _owner),
      ExpenseBlock.linked,
    );
    expect(await expenses.delete(exp.id, _owner), ExpenseBlock.linked);
    expect(expenses.expenses.single.amount, 5000);

    await salary.removeAdvance(
      salary.advances.single,
      expenses: expenses,
      actor: _owner,
    );
    expect(salary.advances, isEmpty);
    expect(expenses.expenses, isEmpty);
  });

  test('a paid month can be opened again, and its expense goes', () async {
    await salary.markPaid(
      _month(3100),
      method: 'Cash',
      name: 'Ravi',
      expenses: expenses,
      actor: _owner,
    );
    final paid = salary.months.single;
    expect(paid.paid, isTrue);
    expect(expenses.expenses.single.id, paid.expenseId);

    await salary.reopenMonth(paid, expenses: expenses, actor: _owner);
    expect(salary.months.single.paid, isFalse);
    expect(expenses.expenses, isEmpty);
  });

  test('a month that ends owing is never paid: it is carried to the next, '
      'and no money moves', () async {
    await salary.markPaid(
      _month(-1700),
      method: 'Cash',
      name: 'Ravi',
      expenses: expenses,
      actor: _owner,
    );
    expect(expenses.expenses, isEmpty);
    final carried = salary.advances.single;
    expect(carried.carried, isTrue);
    expect(carried.amount, 1700);
    expect(carried.at.month, 12);
    expect(salary.months.single.method, kCarried);

    await salary.reopenMonth(
      salary.months.single,
      expenses: expenses,
      actor: _owner,
    );
    expect(salary.advances, isEmpty);
    expect(salary.months.single.paid, isFalse);
  });
}
