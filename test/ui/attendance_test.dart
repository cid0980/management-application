import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/data/attendance/location_reader.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_screens.dart';
import 'package:provider/provider.dart';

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
}) async {
  tester.view.physicalSize = const Size(540, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'ravi@shop.com', role: role);
  final repo = store ?? InMemoryAttendanceStore();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<AttendanceRepository>.value(value: repo),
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
    // Two days back and three days back, this month or the last (both in
    // the loaded window).
    final d1 = DateTime(now.year, now.month, now.day - 3);
    final d2 = DateTime(now.year, now.month, now.day - 2);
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
    // Shown on whichever month the days fall in; move back if needed.
    if (find.byKey(Key('att-day-${d1.day}')).evaluate().isEmpty) {
      await tester.tap(find.byKey(const Key('month-prev')));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('8.0 h'), findsOneWidget);
    expect(find.text('Late 30 min'), findsOneWidget);
    expect(find.text('Open: no punch out'), findsOneWidget);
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
    tester.view.physicalSize = const Size(540, 2400);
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

    await tester.tap(find.byKey(const Key('salary-advance')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('advance-amount')), '200');
    await tester.tap(find.byKey(const Key('advance-save')));
    await tester.pumpAndSettle();
    expect(expenses.expenses.single.kind, 'Salary');
    expect(expenses.expenses.single.amount, 200);

    // One day at 600, less the 200 advance.
    expect(find.text('₹400'), findsOneWidget);
    await tester.tap(find.text('Mark paid'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('salary-pay-confirm')));
    await tester.pumpAndSettle();
    expect(expenses.expenses.length, 2);
    expect(expenses.expenses.map((e) => e.amount), containsAll([200, 400]));
    expect(salary.months.single.paid, isTrue);
    expect(find.byKey(const Key('salary-paid')), findsOneWidget);
  });
}
