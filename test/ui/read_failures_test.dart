// Backend hunt (after fix prompt 113): a read that fails is SAID, never shown
// as an empty answer. Pay that could not be read must not read "No pay set
// yet" (the owner could set a second rate over the real one), and attendance
// that could not be read must not read "Nothing waiting".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_screens.dart';
import 'package:provider/provider.dart';

class _NoAttendance extends InMemoryAttendanceStore {
  int reloads = 0;
  @override
  String? get error => "You do not have access to this shop's attendance.";
  @override
  Future<void> reload() async => reloads++;
}

class _NoPay extends InMemorySalaryStore {
  int reloads = 0;
  @override
  String? get error => "You do not have access to this shop's pay.";
  @override
  Future<void> reload() async => reloads++;
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  required AttendanceRepository attendance,
  required SalaryRepository salary,
}) async {
  tester.view.physicalSize = const Size(540, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<AttendanceRepository>.value(value: attendance),
        ChangeNotifierProvider<SalaryRepository>.value(value: salary),
        ChangeNotifierProvider<ExpenseRepository>.value(
          value: InMemoryExpenseStore(seed: const []),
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
}

void main() {
  testWidgets('attendance that could not be read says so, and can try again', (
    tester,
  ) async {
    final att = _NoAttendance();
    await _pump(
      tester,
      const AttendanceScreen(),
      attendance: att,
      salary: InMemorySalaryStore(),
    );
    expect(find.text('Attendance could not be loaded'), findsOneWidget);
    expect(find.textContaining('do not have access'), findsOneWidget);
    expect(find.text('Nothing waiting'), findsNothing);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(att.reloads, 1);
  });

  testWidgets('pay that could not be read is not "no pay set yet"', (
    tester,
  ) async {
    final pay = _NoPay();
    await _pump(
      tester,
      const MonthSheetScreen(uid: 'u', name: 'Ravi'),
      attendance: InMemoryAttendanceStore(),
      salary: pay,
    );
    expect(find.byKey(const Key('salary-error')), findsOneWidget);
    expect(find.text('Pay could not be loaded'), findsOneWidget);
    expect(find.text('No pay set yet'), findsNothing);
    expect(find.byKey(const Key('salary-set-rate')), findsNothing);
    await tester.tap(find.byKey(const Key('salary-error-retry')));
    await tester.pumpAndSettle();
    expect(pay.reloads, 1);
  });

  testWidgets('when it reads fine, nothing of this shows', (tester) async {
    await _pump(
      tester,
      const MonthSheetScreen(uid: 'u', name: 'Ravi'),
      attendance: InMemoryAttendanceStore(),
      salary: InMemorySalaryStore(),
    );
    expect(find.byKey(const Key('salary-error')), findsNothing);
    expect(find.text('No pay set yet'), findsOneWidget);
  });
}
