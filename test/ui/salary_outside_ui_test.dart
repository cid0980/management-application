// Fix prompt 113, A1 on the page: a month before the person joined, or after
// they left, shows why and offers no pay, no "Save the month", no advance.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/shop_repository.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/shops/membership.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_screens.dart';
import 'package:provider/provider.dart';

class _Shops extends ShopRepository {
  _Shops({this.members = const [], this.former = const []});
  final List<ShopMember> members;
  final List<FormerMember> former;

  @override
  Stream<List<ShopMember>> watchMembers(String shopId) => Stream.value(members);

  @override
  Stream<List<FormerMember>> watchFormerMembers(String shopId) =>
      Stream.value(former);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pump(WidgetTester tester, _Shops shops) async {
  tester.view.physicalSize = const Size(540, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final salary = InMemorySalaryStore();
  await salary.setRate(
    const PayRate(uid: 'dee', basis: PayBasis.monthly, rate: 4000),
  );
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
        ChangeNotifierProvider<ShopRepository>.value(value: shops),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: MonthSheetScreen(uid: 'dee', name: 'Joiner Dee'),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final now = DateTime.now();
  final thisMonth = DateTime(now.year, now.month);

  testWidgets('the month before joining: why, and nothing to pay', (
    tester,
  ) async {
    await _pump(
      tester,
      _Shops(
        members: [
          ShopMember(
            uid: 'dee',
            role: ShopRole.staff,
            name: 'Joiner Dee',
            addedAt: DateTime(thisMonth.year, thisMonth.month, 1, 1, 28),
          ),
        ],
      ),
    );
    await tester.tap(find.byKey(const Key('month-prev')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('salary-outside')), findsOneWidget);
    expect(find.textContaining('Joined on 01/'), findsOneWidget);
    expect(find.text('Mark paid'), findsNothing);
    expect(find.byKey(const Key('salary-advance')), findsNothing);
    expect(find.text('Pay for the days worked'), findsNothing);
    expect(find.textContaining('Monthly salary'), findsNothing);
  });

  testWidgets('a person who has left: no pay for a month after they left', (
    tester,
  ) async {
    await _pump(
      tester,
      _Shops(
        former: [
          FormerMember(
            uid: 'dee',
            name: 'Joiner Dee',
            joinedAt: DateTime(thisMonth.year, thisMonth.month - 3, 5),
            leftAt: DateTime(thisMonth.year, thisMonth.month - 1, 10),
          ),
        ],
      ),
    );
    // This month began after they left.
    expect(find.byKey(const Key('salary-outside')), findsOneWidget);
    expect(find.textContaining('Left on 10/'), findsOneWidget);
    expect(find.text('Mark paid'), findsNothing);
    expect(find.byKey(const Key('salary-advance')), findsNothing);
  });

  // Fix prompt 113, A4: a request from somebody who has left.
  testWidgets('a waiting request from a person who left says so, and where '
      'its punch goes', (tester) async {
    tester.view.physicalSize = const Size(540, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final day = DateTime(now.year, now.month, now.day - 1);
    final store = InMemoryAttendanceStore(
      requests: [
        PunchRequest(
          id: 'q1',
          uid: 'dee',
          kind: PunchKind.pin,
          claimedAt: DateTime(day.year, day.month, day.day, 2, 40),
          reason: RequestReason.forgot,
          name: 'Joiner Dee',
        ),
      ],
    );
    final auth = AuthState();
    await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthState>.value(value: auth),
          ChangeNotifierProvider<AttendanceRepository>.value(value: store),
          ChangeNotifierProvider<ShopRepository>.value(
            value: _Shops(
              members: const [
                ShopMember(uid: 'o', role: ShopRole.admin, name: 'Owner'),
              ],
              former: [
                FormerMember(
                  uid: 'dee',
                  name: 'Joiner Dee',
                  leftAt: DateTime(day.year, day.month, day.day, 2, 49),
                ),
              ],
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: AttendanceScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('att-request-left-q1')), findsOneWidget);
    expect(find.textContaining('Left the shop on'), findsOneWidget);
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(store.punches.single.uid, 'dee');
    expect(find.textContaining('Former staff'), findsOneWidget);
  });

  testWidgets('a request from somebody still here has no such line', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(540, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final day = DateTime(now.year, now.month, now.day - 1);
    final auth = AuthState();
    await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthState>.value(value: auth),
          ChangeNotifierProvider<AttendanceRepository>.value(
            value: InMemoryAttendanceStore(
              requests: [
                PunchRequest(
                  id: 'q2',
                  uid: 'ravi',
                  kind: PunchKind.pin,
                  claimedAt: DateTime(day.year, day.month, day.day, 9, 50),
                  reason: RequestReason.forgot,
                  name: 'Ravi',
                ),
              ],
            ),
          ),
          ChangeNotifierProvider<ShopRepository>.value(
            value: _Shops(
              members: const [
                ShopMember(uid: 'ravi', role: ShopRole.staff, name: 'Ravi'),
              ],
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: AttendanceScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('att-request-left-q2')), findsNothing);
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    expect(find.textContaining("Ravi's page"), findsOneWidget);
  });
}
