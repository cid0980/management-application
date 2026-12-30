import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/busy_button.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_screens.dart';
import 'package:provider/provider.dart';

import '../more.dart';

/// Paying a month waits for [gate], as on a slow line.
class _SlowSalaryStore extends InMemorySalaryStore {
  _SlowSalaryStore({super.months, this.monthsReady = true});

  final gate = Completer<void>();
  int paidCalls = 0;

  /// False: the saved months are still being read, as on a slow line
  /// (R-134). Until then none is in [months].
  bool monthsReady;

  @override
  bool get monthsLoaded => monthsReady;

  @override
  List<SalaryMonth> get months => monthsReady ? super.months : const [];

  void monthsArrive() {
    monthsReady = true;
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
  }) async {
    paidCalls++;
    await gate.future;
    return super.markPaid(
      month,
      method: method,
      name: name,
      expenses: expenses,
      actor: actor,
    );
  }
}

Future<void> _pumpCard(
  WidgetTester tester, {
  required SalaryRepository salary,
  required ExpenseRepository expenses,
}) async {
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, 1);
  final store = InMemoryAttendanceStore(
    seed: [
      Punch(
        id: 'a',
        uid: 'u',
        kind: PunchKind.pin,
        at: day.add(const Duration(hours: 10)),
      ),
      Punch(
        id: 'b',
        uid: 'u',
        kind: PunchKind.pout,
        at: day.add(const Duration(hours: 19)),
      ),
    ],
  );
  tester.view.physicalSize = const Size(540, 3400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<AttendanceRepository>.value(value: store),
        ChangeNotifierProvider<SalaryRepository>.value(value: salary),
        ChangeNotifierProvider<ExpenseRepository>.value(value: expenses),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: MonthSheetScreen(uid: 'u', name: 'Ravi')),
      ),
    ),
  );
  await tester.pumpAndSettle();
  // Daily pay, set as the owner does it.
  await tester.tap(find.byKey(const Key('salary-set-rate')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Daily'));
  await tester.enterText(find.byKey(const Key('salary-rate')), '600');
  await tester.tap(find.byKey(const Key('salary-rate-save')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Mark paid tapped again while the first is saving writes no '
      'second salary expense (bug review 2)', (tester) async {
    final salary = _SlowSalaryStore();
    final expenses = InMemoryExpenseStore(seed: const []);
    await _pumpCard(tester, salary: salary, expenses: expenses);

    await tester.tap(find.byKey(const Key('salary-mark-paid')));
    await tester.pumpAndSettle();
    // How it is paid is tapped (owner, 2026-12-24).
    await tester.tap(find.byKey(const Key('salary-method-Cash')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('salary-pay-confirm')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // Still saving: the button takes no second tap.
    await tester.tap(
      find.byKey(const Key('salary-mark-paid')),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(find.byKey(const Key('salary-pay-confirm')), findsNothing);

    salary.gate.complete();
    await tester.pumpAndSettle();
    expect(salary.paidCalls, 1);
    expect(expenses.expenses, hasLength(1));
    expect(salary.months.single.paid, isTrue);
  });

  testWidgets('a bonus line is kept as soon as it is added, so leaving the '
      'page before Save does not lose it (bug review 47)', (tester) async {
    final salary = InMemorySalaryStore();
    final expenses = InMemoryExpenseStore(seed: const []);
    await _pumpCard(tester, salary: salary, expenses: expenses);

    await tapMoreRow(tester, 'salary-more', 'salary-line');
    await tester.enterText(find.byKey(const Key('line-label')), 'Diwali');
    await tester.enterText(find.byKey(const Key('line-amount')), '500');
    await tester.tap(find.byKey(const Key('line-save')));
    await tester.pumpAndSettle();

    final month = salary.months.single;
    expect(month.paid, isFalse);
    expect(month.lines.single.label, 'Diwali');
    expect(month.lines.single.amount, 500);
  });

  testWidgets('a bonus or cut line can be taken off again, and the month '
      'is kept without it (R-132)', (tester) async {
    final salary = InMemorySalaryStore();
    final expenses = InMemoryExpenseStore(seed: const []);
    await _pumpCard(tester, salary: salary, expenses: expenses);

    await tapMoreRow(tester, 'salary-more', 'salary-line');
    await tester.enterText(find.byKey(const Key('line-label')), 'Diwali');
    await tester.enterText(find.byKey(const Key('line-amount')), '500');
    await tester.tap(find.byKey(const Key('line-save')));
    await tester.pumpAndSettle();
    expect(salary.months.single.lines, hasLength(1));

    final bin = find.byKey(const Key('salary-line-remove-0'));
    await tester.ensureVisible(bin);
    await tester.tap(bin);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('salary-line-remove-confirm')));
    await tester.pumpAndSettle();

    expect(salary.months.single.lines, isEmpty);
    expect(find.byKey(const Key('salary-line-remove-0')), findsNothing);
  });

  testWidgets('the card opened before the saved months are read does not '
      'save the month without its lines (R-134)', (tester) async {
    final now = DateTime.now();
    final kept = SalaryMonth(
      uid: 'u',
      year: now.year,
      month: now.month,
      basis: PayBasis.daily,
      rate: 600,
      rules: const {},
      daysWorked: 1,
      paidDays: 1,
      hours: 9,
      lateMarks: 0,
      overtimeHours: 0,
      openDays: 0,
      gross: 600,
      lateDeduction: 0,
      overtimePay: 0,
      advances: 0,
      lines: const [SalaryLine('Diwali', 500)],
      net: 1100,
    );
    final salary = _SlowSalaryStore(months: [kept], monthsReady: false);
    final expenses = InMemoryExpenseStore(seed: const []);
    await _pumpCard(tester, salary: salary, expenses: expenses);

    // Still reading: nothing that saves the month can be tapped.
    final pay = tester.widget<BusyButton>(
      find.byKey(const Key('salary-mark-paid')),
    );
    expect(pay.onPressed, isNull);
    await openMore(tester, 'salary-more');
    expect(find.byKey(const Key('salary-line')), findsNothing);
    expect(find.byKey(const Key('salary-save')), findsNothing);
    // Giving an advance does not save the month, so it stays.
    expect(find.byKey(const Key('salary-advance')), findsOneWidget);
    Navigator.of(tester.element(find.byKey(const Key('salary-advance')))).pop();
    await tester.pumpAndSettle();

    salary.monthsArrive();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('salary-line-remove-0')), findsOneWidget);
    expect(
      tester
          .widget<BusyButton>(find.byKey(const Key('salary-mark-paid')))
          .onPressed,
      isNotNull,
    );

    await tapMoreRow(tester, 'salary-more', 'salary-save');
    expect(salary.months.single.lines.single.label, 'Diwali');
  });

  test('an advance whose expense cannot be removed stays, and the refusal '
      'is said (bug review 48)', () async {
    final at = DateTime(2026, 12, 2);
    final expenses = InMemoryExpenseStore(
      seed: [
        Expense(
          id: 'e1',
          amount: 200,
          kind: 'Salary',
          spentAt: at,
          link: 'salaryAdvance:adv-1',
        ),
      ],
    );
    final advance = SalaryAdvance(
      id: 'adv-1',
      uid: 'u',
      amount: 200,
      at: at,
      expenseId: 'e1',
    );
    final salary = InMemorySalaryStore(advances: [advance]);
    const staff = ExpenseActor(uid: 's', isAdmin: false);
    await expectLater(
      salary.removeAdvance(advance, expenses: expenses, actor: staff),
      throwsA(anything),
    );
    expect(salary.advances, hasLength(1));
    expect(expenses.byId('e1'), isNotNull);
  });
}
