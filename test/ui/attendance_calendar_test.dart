// THE ATTENDANCE CALENDAR AND LEAVE (owner, 16 Dec 2026).
//
// A tick for a day worked, a red cross for a past working day with no
// punch, and an empty day for leave. A cross is taken off a monthly salary;
// a leave day is not.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_screens.dart';
import 'package:provider/provider.dart';

import '../more.dart';

List<Punch> _workedOn(int year, int month, List<int> days) => [
  for (final d in days) ...[
    Punch(
      id: 'i$d',
      uid: 'u',
      kind: PunchKind.pin,
      at: DateTime(year, month, d, 10),
    ),
    Punch(
      id: 'o$d',
      uid: 'u',
      kind: PunchKind.pout,
      at: DateTime(year, month, d, 18),
    ),
  ],
];

void main() {
  group('the month adds up leave apart from absent days', () {
    // November 2026, looked at on 5 December; joined on 1 November. No
    // weekly day off, so every day is a working day.
    const rules = AttendanceRules();
    final punches = _workedOn(2026, 11, [2, 4]);
    MonthSummary month({Set<DateTime> leave = const {}}) => monthSummary(
      punches,
      rules,
      year: 2026,
      month: 11,
      now: DateTime(2026, 12, 5),
      since: DateTime(2026, 11, 1),
      leave: leave,
    );

    test('a day marked as leave is not absent', () {
      final plain = month();
      final withLeave = month(leave: {DateTime(2026, 11, 3)});
      expect(withLeave.absent, plain.absent - 1);
      expect(withLeave.leaveDays, 1);
      expect(plain.leaveDays, 0);
    });

    test('each day says what the calendar shows', () {
      final s = month(leave: {DateTime(2026, 11, 3)});
      expect(s.marks[DateTime(2026, 11, 2)], DayMark.present);
      expect(s.marks[DateTime(2026, 11, 3)], DayMark.leave);
      expect(s.marks[DateTime(2026, 11, 5)], DayMark.absent);
      expect(s.marks.length, 30);
    });

    test('a day worked stays worked, even if it was marked as leave', () {
      final s = month(leave: {DateTime(2026, 11, 2)});
      expect(s.marks[DateTime(2026, 11, 2)], DayMark.present);
      expect(s.leaveDays, 0);
    });

    test('days still to come, and before joining, are neither', () {
      final s = monthSummary(
        punches,
        rules,
        year: 2026,
        month: 11,
        now: DateTime(2026, 11, 20),
        since: DateTime(2026, 11, 2),
      );
      expect(s.marks[DateTime(2026, 11, 1)], DayMark.outside);
      expect(s.marks[DateTime(2026, 11, 25)], DayMark.upcoming);
    });

    test('a monthly salary loses a day for a cross, not for leave', () {
      num gross(MonthSummary s) => calculateSalary(
        uid: 'u',
        year: 2026,
        month: 11,
        rate: const PayRate(uid: 'u', basis: PayBasis.monthly, rate: 3000),
        rules: rules,
        summary: s,
      ).gross;
      // A day of pay is 3000 / 30 = 100.
      final plain = gross(month());
      final withLeave = gross(month(leave: {DateTime(2026, 11, 3)}));
      expect(withLeave - plain, 100);
    });

    test('a daily pay still pays only the days worked', () {
      num gross(MonthSummary s) => calculateSalary(
        uid: 'u',
        year: 2026,
        month: 11,
        rate: const PayRate(uid: 'u', basis: PayBasis.daily, rate: 500),
        rules: rules,
        summary: s,
      ).gross;
      expect(gross(month(leave: {DateTime(2026, 11, 3)})), 1000);
    });
  });

  group('leave is kept on the person\'s pay', () {
    test('marked and taken off again', () async {
      final store = InMemorySalaryStore(
        rates: {
          'u': const PayRate(uid: 'u', basis: PayBasis.monthly, rate: 3000),
        },
      );
      await store.setLeave('u', DateTime(2026, 11, 3), leave: true);
      expect(store.rates['u']!.leave, ['2026-11-03']);
      expect(store.rates['u']!.leaveDates, {DateTime(2026, 11, 3)});
      await store.setLeave('u', DateTime(2026, 11, 3), leave: false);
      expect(store.rates['u']!.leave, isEmpty);
    });

    test('saving the pay again keeps the leave marked', () async {
      final store = InMemorySalaryStore(
        rates: {
          'u': const PayRate(uid: 'u', basis: PayBasis.monthly, rate: 3000),
        },
      );
      await store.setLeave('u', DateTime(2026, 11, 3), leave: true);
      // The pay sheet never carries leave.
      await store.setRate(
        const PayRate(uid: 'u', basis: PayBasis.monthly, rate: 3500),
      );
      expect(store.rates['u']!.rate, 3500);
      expect(store.rates['u']!.leave, ['2026-11-03']);
    });

    test('with no pay set, nothing is marked', () async {
      final store = InMemorySalaryStore();
      await store.setLeave('u', DateTime(2026, 11, 3), leave: true);
      expect(store.rates['u'], isNull);
    });

    test('written to the database and read back', () {
      const rate = PayRate(
        uid: 'u',
        basis: PayBasis.monthly,
        rate: 3000,
        leaveDays: ['2026-11-03'],
      );
      final back = PayRate.fromMap('u', rate.toMap());
      expect(back.leave, ['2026-11-03']);
      expect(
        PayRate.fromMap(
          'u',
          const PayRate(uid: 'u', basis: PayBasis.daily, rate: 1).toMap(),
        ).leave,
        isEmpty,
      );
    });
  });

  group('the month page', () {
    Future<InMemorySalaryStore> pumpPage(
      WidgetTester tester, {
      required List<Punch> seed,
      PayRate? rate,
    }) async {
      tester.view.physicalSize = const Size(540, 3400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final salary = InMemorySalaryStore(
        rates: {'u': ?rate},
      );
      final auth = AuthState();
      await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthState>.value(value: auth),
            ChangeNotifierProvider<AttendanceRepository>.value(
              value: InMemoryAttendanceStore(seed: seed),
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
      return salary;
    }

    // Last month is wholly past, whatever today is.
    final now = DateTime.now();
    final last = DateTime(now.year, now.month - 1);
    final seed = _workedOn(last.year, last.month, [10]);

    testWidgets('a tick for the day worked, a cross for a day missed', (
      tester,
    ) async {
      await pumpPage(tester, seed: seed);
      await tester.tap(find.byKey(const Key('month-prev')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('month-calendar')), findsOneWidget);
      expect(find.byKey(const Key('cal-mark-present-10')), findsOneWidget);
      expect(find.byKey(const Key('cal-mark-absent-11')), findsOneWidget);
      // Before their first punch is not their time here: no cross.
      expect(find.byKey(const Key('cal-mark-absent-9')), findsNothing);
    });

    testWidgets('the calendar is first on the page, above the summary and '
        'the pay, on a phone-sized screen', (tester) async {
      await pumpPage(tester, seed: seed);
      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpAndSettle();
      final cal = find.byKey(const Key('month-calendar'));
      expect(cal, findsOneWidget);
      // Seen without scrolling: its top is on the first screen.
      expect(tester.getTopLeft(cal).dy, lessThan(300));
    });

    testWidgets('tapping a day shows that day', (tester) async {
      await pumpPage(tester, seed: seed);
      await tester.tap(find.byKey(const Key('month-prev')));
      await tester.pumpAndSettle();
      // The last day worked is shown first.
      expect(find.byKey(const Key('att-day-10')), findsOneWidget);
      expect(find.textContaining('8.0 h'), findsOneWidget);
      await tester.tap(find.byKey(const Key('cal-day-11')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('att-day-11')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('att-day-11')),
          matching: find.text('Absent'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the owner marks a missed day as leave, and takes it off', (
      tester,
    ) async {
      final salary = await pumpPage(
        tester,
        seed: seed,
        rate: const PayRate(uid: 'u', basis: PayBasis.monthly, rate: 3000),
      );
      await tester.tap(find.byKey(const Key('month-prev')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cal-day-11')));
      await tester.pumpAndSettle();
      expect(find.text('Mark as leave'), findsOneWidget);
      await tester.tap(find.byKey(const Key('att-leave-toggle')));
      await tester.pumpAndSettle();
      expect(
        salary.rates['u']!.leaveDates,
        {DateTime(last.year, last.month, 11)},
      );
      expect(find.byKey(const Key('cal-mark-absent-11')), findsNothing);
      expect(find.byKey(const Key('cal-mark-leave-11')), findsOneWidget);
      expect(find.text('Leave days'), findsOneWidget);
      expect(find.text('1 leave day, not taken off'), findsOneWidget);

      await tester.tap(find.byKey(const Key('att-leave-toggle')));
      await tester.pumpAndSettle();
      expect(salary.rates['u']!.leave, isEmpty);
      expect(find.byKey(const Key('cal-mark-absent-11')), findsOneWidget);
    });

    testWidgets('with no pay set, leave cannot be marked yet, and it says why',
        (tester) async {
      await pumpPage(tester, seed: seed);
      await tester.tap(find.byKey(const Key('month-prev')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cal-day-11')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('att-leave-toggle')), findsNothing);
      expect(find.byKey(const Key('att-leave-needs-pay')), findsOneWidget);
    });

    testWidgets('the pay card: one Mark paid, and the rest under More', (
      tester,
    ) async {
      await pumpPage(
        tester,
        seed: seed,
        rate: const PayRate(uid: 'u', basis: PayBasis.daily, rate: 500),
      );
      expect(find.byKey(const Key('salary-mark-paid')), findsOneWidget);
      expect(find.byKey(const Key('salary-advance')), findsNothing);
      expect(find.byKey(const Key('salary-steps')), findsNothing);
      await openMore(tester, 'salary-more');
      expect(find.byKey(const Key('salary-advance')), findsOneWidget);
      expect(find.byKey(const Key('salary-line')), findsOneWidget);
      expect(find.byKey(const Key('salary-save')), findsOneWidget);
      expect(find.byKey(const Key('salary-print')), findsOneWidget);
    });
  });
}
