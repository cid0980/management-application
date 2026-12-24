import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/data/attendance/location_reader.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/shops/membership.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_screens.dart';
import 'package:provider/provider.dart';

import '../more.dart';

class _Here implements LocationReader {
  _Here(this.fix);
  LocationFix fix;
  @override
  Future<LocationFix> readOnce() async => fix;
}

Future<(InMemoryAttendanceStore, AuthState)> pump(
  WidgetTester tester,
  Widget home, {
  required Role role,
  InMemoryAttendanceStore? store,
  LocationReader? reader,
  SalaryRepository? salary,
}) async {
  tester.view.physicalSize = const Size(540, 3400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'ravi@shop.com', role: role);
  final repo =
      store ??
      InMemoryAttendanceStore(
        initialRules: const AttendanceRules(
          locationCheck: true,
          shopLat: 11,
          shopLng: 77,
          opensAt: '09:00',
          closesAt: '18:00',
        ),
      );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<AttendanceRepository>.value(value: repo),
        if (salary != null)
          ChangeNotifierProvider<SalaryRepository>.value(value: salary),
        Provider<LocationReader>.value(
          value: reader ?? _Here(const LocationFix.ok(11, 77, 5)),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: home),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (repo, auth);
}

void main() {
  group('punching waits for the owner to set things up', () {
    testWidgets('staff see what is missing and have no punch button', (
      tester,
    ) async {
      await pump(
        tester,
        const PunchCard(),
        role: Role.staff,
        store: InMemoryAttendanceStore(),
      );
      expect(find.byKey(const Key('punch-not-ready')), findsOneWidget);
      expect(find.byKey(const Key('punch-button')), findsNothing);
      expect(find.byKey(const Key('punch-forgot')), findsNothing);
      expect(find.byKey(const Key('punch-gap-location')), findsOneWidget);
      expect(find.byKey(const Key('punch-gap-hours')), findsOneWidget);
      expect(find.textContaining('Ask the owner'), findsOneWidget);
      expect(find.byKey(const Key('punch-setup')), findsNothing);
    });

    testWidgets('the owner gets a button to the setup page', (tester) async {
      await pump(
        tester,
        const PunchCard(),
        role: Role.admin,
        store: InMemoryAttendanceStore(),
      );
      expect(find.byKey(const Key('punch-not-ready')), findsOneWidget);
      expect(find.byKey(const Key('punch-setup')), findsOneWidget);
      expect(find.byKey(const Key('punch-gap-pay')), findsNothing);
    });

    testWidgets('staff with no pay set cannot punch, with pay they can', (
      tester,
    ) async {
      await pump(
        tester,
        const PunchCard(),
        role: Role.staff,
        salary: InMemorySalaryStore(),
      );
      expect(find.byKey(const Key('punch-gap-pay')), findsOneWidget);
      expect(find.byKey(const Key('punch-gap-location')), findsNothing);
      expect(find.byKey(const Key('punch-button')), findsNothing);
    });

    testWidgets('with pay set the button is there', (tester) async {
      await pump(
        tester,
        const PunchCard(),
        role: Role.staff,
        salary: InMemorySalaryStore(
          rates: {
            'local-staff': const PayRate(
              uid: 'local-staff',
              basis: PayBasis.monthly,
              rate: 15000,
            ),
          },
        ),
      );
      expect(find.byKey(const Key('punch-button')), findsOneWidget);
      expect(find.byKey(const Key('punch-not-ready')), findsNothing);
    });
  });

  testWidgets('switched off: the punch card draws nothing', (tester) async {
    await pump(
      tester,
      const PunchCard(),
      role: Role.staff,
      store: InMemoryAttendanceStore(enabled: false),
    );
    expect(find.byKey(const Key('punch-card')), findsNothing);
  });

  testWidgets('punch in, then out, on Home', (tester) async {
    final (repo, auth) = await pump(
      tester,
      const PunchCard(),
      role: Role.staff,
    );
    expect(find.text('Not in yet'), findsOneWidget);
    await tester.tap(find.byKey(const Key('punch-button')));
    await tester.pumpAndSettle();
    expect(repo.punches.single.kind, PunchKind.pin);
    expect(repo.punches.single.uid, auth.user!.uid);
    expect(find.text('Punch out'), findsOneWidget);
    await tester.tap(find.byKey(const Key('punch-button')));
    await tester.pumpAndSettle();
    expect(repo.punches.last.kind, PunchKind.pout);
  });

  testWidgets('outside the shop: nothing punched, sent to the owner instead', (
    tester,
  ) async {
    final store = InMemoryAttendanceStore(
      initialRules: const AttendanceRules(
        locationCheck: true,
        shopLat: 11,
        shopLng: 77,
        opensAt: '09:00',
        closesAt: '18:00',
      ),
    );
    final (repo, _) = await pump(
      tester,
      const PunchCard(),
      role: Role.staff,
      store: store,
      reader: _Here(const LocationFix.ok(11.05, 77, 5)),
    );
    await tester.tap(find.byKey(const Key('punch-button')));
    await tester.pumpAndSettle();
    expect(repo.punches, isEmpty);
    expect(find.text('Not at the shop'), findsOneWidget);
    await tester.tap(find.byKey(const Key('request-send')));
    await tester.pumpAndSettle();
    expect(repo.requests.single.reason, RequestReason.outsideShop);
    expect(find.text('1 waiting for the owner'), findsOneWidget);
  });

  testWidgets('the owner approves a request and sees who is in', (
    tester,
  ) async {
    // Yesterday: a time that has not come is refused (fix prompt 108, A3), so
    // a test that runs before 9:50 AM must not ask for "today 9:50".
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day - 1);
    final store = InMemoryAttendanceStore(
      requests: [
        PunchRequest(
          id: 'q1',
          uid: 'ravi',
          kind: PunchKind.pin,
          claimedAt: DateTime(day.year, day.month, day.day, 9, 50),
          reason: RequestReason.offline,
          name: 'Ravi',
        ),
      ],
    );
    final (repo, _) = await pump(
      tester,
      const AttendanceScreen(),
      role: Role.admin,
      store: store,
    );
    expect(
      find.text('No internet: the time could not be checked'),
      findsOneWidget,
    );
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(repo.requests, isEmpty);
    expect(repo.punches.single.source, 'request');
    expect(
      repo.punches.single.at,
      DateTime(day.year, day.month, day.day, 9, 50),
    );
  });

  testWidgets('the month sheet: hours, a late mark, an open day flagged', (
    tester,
  ) async {
    final now = DateTime.now();
    // Two days in LAST month (in the loaded window), so both are on the one
    // page whatever today's date is (on the 1st to 3rd, "three days back" and
    // "two days back" used to fall in different months).
    final d1 = DateTime(now.year, now.month - 1, 10);
    final d2 = DateTime(now.year, now.month - 1, 11);
    final store = InMemoryAttendanceStore(
      initialRules: const AttendanceRules(opensAt: '10:00'),
      seed: [
        Punch(
          id: 'a',
          uid: 'u',
          kind: PunchKind.pin,
          at: d1.add(const Duration(hours: 10, minutes: 30)),
        ),
        Punch(
          id: 'b',
          uid: 'u',
          kind: PunchKind.pout,
          at: d1.add(const Duration(hours: 18, minutes: 30)),
        ),
        Punch(
          id: 'c',
          uid: 'u',
          kind: PunchKind.pin,
          at: d2.add(const Duration(hours: 9, minutes: 55)),
        ),
      ],
    );
    await pump(
      tester,
      const MonthSheetScreen(uid: 'u'),
      role: Role.admin,
      store: store,
    );
    await tester.tap(find.byKey(const Key('month-prev')));
    await tester.pumpAndSettle();
    // The calendar opens on the last day worked: the 11th, still open.
    expect(find.text('Open: no punch out'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cal-day-10')));
    await tester.pumpAndSettle();
    expect(find.textContaining('8.0 h'), findsOneWidget);
    expect(find.text('Late 30 min'), findsOneWidget);
  });

  testWidgets('the owner strikes out a wrong punch, with a reason', (
    tester,
  ) async {
    final now = DateTime.now();
    final at = DateTime(now.year, now.month, now.day, 9);
    final store = InMemoryAttendanceStore(
      seed: [Punch(id: 'a', uid: 'u', kind: PunchKind.pin, at: at)],
    );
    final (repo, _) = await pump(
      tester,
      const MonthSheetScreen(uid: 'u'),
      role: Role.admin,
      store: store,
    );
    await tester.tap(find.textContaining('In · '));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('void-confirm')));
    await tester.pumpAndSettle();
    expect(repo.punches.single.voided, isFalse, reason: 'a reason is needed');
    await tester.enterText(find.byKey(const Key('void-reason')), 'Wrong day');
    await tester.tap(find.byKey(const Key('void-confirm')));
    await tester.pumpAndSettle();
    expect(repo.punches.single.voided, isTrue);
    expect(repo.punches.single.voidReason, 'Wrong day');
  });

  testWidgets('the owner sets the pay, gives an advance and pays the month: '
      'both go out as Salary expenses', (tester) async {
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
    final salary = InMemorySalaryStore();
    final expenses = InMemoryExpenseStore(seed: const []);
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
          home: const Scaffold(
            body: MonthSheetScreen(uid: 'u', name: 'Ravi'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No pay set yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('salary-set-rate')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily'));
    await tester.enterText(find.byKey(const Key('salary-rate')), '600');
    await tester.tap(find.byKey(const Key('salary-rate-save')));
    await tester.pumpAndSettle();
    expect(salary.rates['u']!.basis, PayBasis.daily);

    await tapMoreRow(tester, 'salary-more', 'salary-advance');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('advance-amount')), '200');
    // How it is paid is tapped (owner, 2026-12-24).
    await tester.tap(find.byKey(const Key('advance-method-Cash')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('advance-save')));
    await tester.pumpAndSettle();
    expect(expenses.expenses.single.kind, 'Salary');
    expect(expenses.expenses.single.amount, 200);

    // One day at 600, less the 200 advance.
    expect(find.text('₹400'), findsOneWidget);
    await tester.tap(find.text('Mark paid'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('salary-method-Cash')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('salary-pay-confirm')));
    await tester.pumpAndSettle();
    expect(expenses.expenses.length, 2);
    expect(expenses.expenses.map((e) => e.amount), containsAll([200, 400]));
    expect(salary.months.single.paid, isTrue);
    expect(find.byKey(const Key('salary-paid')), findsOneWidget);
  });

  testWidgets('the pay sheet keeps a person\'s own overtime rate', (
    tester,
  ) async {
    final salary = InMemorySalaryStore();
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
            value: InMemoryAttendanceStore(),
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
    await tester.tap(find.byKey(const Key('salary-set-rate')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hourly'));
    await tester.enterText(find.byKey(const Key('salary-rate')), '70');
    await tester.enterText(find.byKey(const Key('salary-overtime')), '110');
    await tester.tap(find.byKey(const Key('salary-rate-save')));
    await tester.pumpAndSettle();
    expect(salary.rates['u']!.basis, PayBasis.hourly);
    expect(salary.rates['u']!.rate, 70);
    expect(salary.rates['u']!.overtimePerHour, 110);
    await openMore(tester, 'salary-more');
    expect(find.byKey(const Key('salary-print')), findsOneWidget);
  });

  group('pay slips for everybody', () {
    const rules = AttendanceRules(closesAt: '18:00', overtimePerHour: 60);
    ShopMember member(String uid, String name) => ShopMember(
      uid: uid,
      role: ShopRole.staff,
      email: '$uid@shop.com',
      name: name,
      addedAt: DateTime(2026, 1, 1),
    );
    List<Punch> days(String uid) => [
      for (var d = 2; d <= 4; d++) ...[
        Punch(
          id: '$uid-i$d',
          uid: uid,
          kind: PunchKind.pin,
          at: DateTime(2026, 11, d, 10),
        ),
        Punch(
          id: '$uid-o$d',
          uid: uid,
          kind: PunchKind.pout,
          at: DateTime(2026, 11, d, 19),
        ),
      ],
    ];

    test('only people with pay set get a slip, each with their own rate', () {
      final salary = InMemorySalaryStore(
        rates: const {
          'a': PayRate(uid: 'a', basis: PayBasis.daily, rate: 500),
          'b': PayRate(
            uid: 'b',
            basis: PayBasis.hourly,
            rate: 70,
            overtimePerHour: 120,
          ),
        },
      );
      final slips = payslipsFor(
        members: [
          member('a', 'Mani'),
          member('b', 'Priya'),
          member('c', 'Raj'),
        ],
        salary: salary,
        punches: [...days('a'), ...days('b'), ...days('c')],
        rules: rules,
        year: 2026,
        month: 11,
        now: DateTime(2026, 12, 5),
      );
      expect(slips.map((s) => s.name), ['Mani', 'Priya']);
      // Three days at 500 for the daily one, plus 3 hours of overtime at the
      // shop's 60.
      expect(slips[0].month.overtimePay, 180);
      // The hourly one has their own 120 an hour.
      expect(slips[1].month.overtimePay, 360);
    });

    test('a month already paid prints as it was paid', () {
      const rate = PayRate(uid: 'a', basis: PayBasis.daily, rate: 500);
      final worked = calculateSalary(
        uid: 'a',
        year: 2026,
        month: 11,
        rate: rate,
        rules: rules,
        summary: monthSummary(
          days('a'),
          rules,
          year: 2026,
          month: 11,
          now: DateTime(2026, 12, 5),
        ),
        advances: const [],
        lines: const [],
      );
      final paid = worked.copyWith(status: SalaryStatus.paid, method: 'Cash');
      final slips = payslipsFor(
        members: [member('a', 'Mani')],
        salary: InMemorySalaryStore(rates: const {'a': rate}, months: [paid]),
        punches: days('a'),
        rules: rules,
        year: 2026,
        month: 11,
        now: DateTime(2026, 12, 5),
      );
      expect(slips.single.month.paid, isTrue);
      expect(slips.single.month.method, 'Cash');
    });

    testWidgets('the owner list has the button; with no pay set it says so', (
      tester,
    ) async {
      await pump(
        tester,
        const AttendanceScreen(),
        role: Role.admin,
        salary: InMemorySalaryStore(),
      );
      expect(find.byKey(const Key('payslips-all')), findsOneWidget);
      await tester.tap(find.byKey(const Key('payslips-all')));
      await tester.pumpAndSettle();
      final now = DateTime.now();
      await tester.tap(
        find.byKey(Key('payslips-month-${now.year}-${now.month}')),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('No one has pay set for this month yet.'),
        findsOneWidget,
      );
    });
  });
}
