// Fix prompt 113, A5: six slips in the words of attendance and salary.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/l10n/app_localizations_en.dart';
import 'package:fm_shop/l10n/app_localizations_hi.dart';
import 'package:fm_shop/l10n/app_localizations_ta.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_screens.dart';
import 'package:provider/provider.dart';

final _now = DateTime.now();
final _thisMonth = DateTime(_now.year, _now.month);

SalaryMonth _calc(
  PayRate rate, {
  List<SalaryAdvance> advances = const [],
  List<SalaryLine> lines = const [],
  int year = 2026,
  int month = 11,
}) {
  final summary = monthSummary(
    const [],
    const AttendanceRules(),
    year: year,
    month: month,
    now: DateTime(2026, 12, 5),
    since: DateTime(2026, 1, 1),
  );
  return calculateSalary(
    uid: 'u',
    year: year,
    month: month,
    rate: rate,
    rules: const AttendanceRules(),
    summary: summary,
    advances: advances,
    lines: lines,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required InMemorySalaryStore salary,
  InMemoryAttendanceStore? attendance,
}) async {
  tester.view.physicalSize = const Size(540, 3400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<AttendanceRepository>.value(
          value: attendance ?? InMemoryAttendanceStore(),
        ),
        ChangeNotifierProvider<SalaryRepository>.value(value: salary),
        ChangeNotifierProvider<ExpenseRepository>.value(
          value: InMemoryExpenseStore(seed: const []),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: MonthSheetScreen(uid: 'u', name: 'Ravi'),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  const monthly3100 = PayRate(uid: 'u', basis: PayBasis.monthly, rate: 3100);

  test('3. an amount carried in is its own line, not an advance', () {
    final m = _calc(
      monthly3100,
      advances: [
        SalaryAdvance(
          id: 'a',
          uid: 'u',
          amount: 1000,
          at: DateTime(2026, 11, 10),
        ),
        SalaryAdvance(
          id: 'c',
          uid: 'u',
          amount: 500,
          at: DateTime(2026, 11, 1, 12),
          method: kCarried,
        ),
      ],
    );
    expect(m.advances, 1000);
    expect(m.carriedIn, 500);
    expect(m.net, m.gross - 1500);
    // And it is kept with the month.
    final back = SalaryMonth.fromMap(m.toMap());
    expect(back.carriedIn, 500);
    expect(back.advances, 1000);
  });

  test('4. "1 days" is "1 day" in all three languages', () {
    expect(AppLocalizationsEn().salOpenDays(1), contains('1 day without'));
    expect(AppLocalizationsEn().salOpenDays(1), isNot(contains('days')));
    expect(AppLocalizationsEn().salOpenDays(3), contains('3 days without'));
    expect(AppLocalizationsTa().salOpenDays(1), contains('1 நாள்'));
    expect(AppLocalizationsHi().salOpenDays(1), contains('1 दिन'));
  });

  test('2. the words do not blame advances when there is none', () {
    final en = AppLocalizationsEn();
    expect(en.salNegative, isNot(contains('advance')));
    expect(en.salOwesBody('₹500'), isNot(contains('advance')));
    expect(AppLocalizationsTa().salNegative, isNot(contains('முன்பணம்')));
    expect(AppLocalizationsHi().salNegative, isNot(contains('एडवांस')));
  });

  testWidgets('1. another month: its own name, not "This month"', (
    tester,
  ) async {
    await _pump(tester, salary: InMemorySalaryStore());
    // The month by name, "December 2026" (owner, 22 Dec 2026).
    final here = DateFormat.yMMMM('en').format(_thisMonth);
    expect(find.text('Summary · $here'), findsOneWidget);
    expect(find.text('No punches in $here'), findsOneWidget);
    await tester.tap(find.byKey(const Key('month-prev')));
    await tester.pumpAndSettle();
    final prev = DateTime(_thisMonth.year, _thisMonth.month - 1);
    final there = DateFormat.yMMMM('en').format(prev);
    expect(find.text('Summary · $there'), findsOneWidget);
    expect(find.text('No punches in $there'), findsOneWidget);
    expect(find.text('This month'), findsNothing);
    expect(find.textContaining('this month'), findsNothing);
  });

  testWidgets('5. a closed month shows the pay it was closed with', (
    tester,
  ) async {
    final salary = InMemorySalaryStore();
    await salary.setRate(monthly3100);
    final month = _calc(
      monthly3100,
      year: _thisMonth.year,
      month: _thisMonth.month,
    ).copyWith(status: SalaryStatus.paid, method: 'Cash', paidAt: _now);
    await salary.saveMonth(month);
    // The rate is changed afterwards.
    await salary.setRate(
      const PayRate(uid: 'u', basis: PayBasis.monthly, rate: 4000),
    );
    await _pump(tester, salary: salary);
    expect(find.textContaining('₹3,100'), findsWidgets);
    expect(find.text('Monthly: ₹4,000'), findsNothing);
    expect(find.textContaining('₹4,000'), findsNothing);
  });

  testWidgets('6. the bin beside an advance says what it does', (tester) async {
    final salary = InMemorySalaryStore();
    await salary.setRate(monthly3100);
    await salary.addAdvance(
      SalaryAdvance(id: '', uid: 'u', amount: 5000, at: _now),
      name: 'Ravi',
      expenses: InMemoryExpenseStore(seed: const []),
      actor: const ExpenseActor(uid: 'o', isAdmin: true, name: 'Owner'),
    );
    await _pump(tester, salary: salary);
    expect(find.byTooltip('Remove the advance of ₹5,000'), findsOneWidget);
    expect(find.byTooltip('Remove this advance?'), findsNothing);
  });

  testWidgets('3. the card has a line "Carried from last month"', (
    tester,
  ) async {
    final salary = InMemorySalaryStore();
    await salary.setRate(monthly3100);
    final expenses = InMemoryExpenseStore(seed: const []);
    const actor = ExpenseActor(uid: 'o', isAdmin: true, name: 'Owner');
    await salary.addAdvance(
      SalaryAdvance(id: '', uid: 'u', amount: 5000, at: _now),
      name: 'Ravi',
      expenses: expenses,
      actor: actor,
    );
    await salary.addAdvance(
      SalaryAdvance(id: '', uid: 'u', amount: 500, at: _now, method: kCarried),
      name: 'Ravi',
      expenses: expenses,
      actor: actor,
    );
    await _pump(tester, salary: salary);
    expect(find.text('Advances this month'), findsOneWidget);
    expect(find.text('Carried from last month'), findsOneWidget);
    expect(find.text('− ₹5,000'), findsOneWidget);
    expect(find.text('− ₹500'), findsOneWidget);
  });
}
