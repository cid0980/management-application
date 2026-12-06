// The owner's four decisions (after build 113): salary expenses are the
// owner's alone, the salary line says what it is, a struck-out punch stays
// visible with its reason, and a former staff member's month can still be
// opened.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/shop_repository.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/domain/shops/membership.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_screens.dart';
import 'package:fm_shop/ui/screens/shops/staff_screen.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

const _staff = ExpenseActor(uid: 's', isAdmin: false, name: 'Ravi');

Expense _salaryExpense() => Expense(
  id: 'x1',
  amount: 14000,
  kind: 'Salary',
  spentAt: DateTime(2026, 12, 1),
  link: 'salaryMonth:ravi_202611',
);

Expense _tea() => Expense(
  id: 'x2',
  amount: 60,
  kind: 'Tea & food',
  spentAt: DateTime(2026, 12, 1),
);

class _Shops extends ShopRepository {
  _Shops(this.former);
  final List<FormerMember> former;

  @override
  Stream<List<ShopMember>> watchMembers(String shopId) => Stream.value(const [
    ShopMember(uid: 'o', role: ShopRole.admin, name: 'Owner', isOwner: true),
  ]);

  @override
  Stream<List<ShopInvite>> watchInvites(String shopId) =>
      Stream.value(const []);

  @override
  Stream<List<FormerMember>> watchFormerMembers(String shopId) =>
      Stream.value(former);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _host(List<SingleChildWidget> providers, Widget home) => MultiProvider(
  providers: providers,
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: home),
  ),
);

void main() {
  group('1. salary expenses are the owner\'s alone', () {
    test('a staff phone never lists them, the owner\'s does', () {
      final seed = [_salaryExpense(), _tea()];
      final staff = InMemoryExpenseStore(seed: seed, isAdmin: false);
      final owner = InMemoryExpenseStore(seed: seed);
      expect(staff.expenses.map((e) => e.id), ['x2']);
      expect(owner.expenses.map((e) => e.id).toSet(), {'x1', 'x2'});
    });

    test('staff cannot write one either', () async {
      final store = InMemoryExpenseStore(seed: const [], isAdmin: false);
      expect(
        await store.save(_salaryExpense(), _staff, viaLink: true),
        ExpenseBlock.adminOnly,
      );
      expect(store.expenses, isEmpty);
    });
  });

  group('3. a struck-out punch stays, never counted', () {
    final day = DateTime(2026, 12, 1);
    final punches = [
      Punch(
        id: 'a',
        uid: 'u',
        kind: PunchKind.pin,
        at: day.add(const Duration(hours: 9)),
      ),
      Punch(
        id: 'b',
        uid: 'u',
        kind: PunchKind.pout,
        at: day.add(const Duration(hours: 17)),
      ),
      Punch(
        id: 'c',
        uid: 'u',
        kind: PunchKind.pin,
        at: day.add(const Duration(hours: 12)),
        voided: true,
        voidReason: 'Wrong phone',
      ),
    ];

    test('it is on its day, with the reason, and adds no time', () {
      final days = workDays(
        punches,
        const AttendanceRules(),
        now: DateTime(2026, 12, 5),
      );
      expect(days.single.struck.single.voidReason, 'Wrong phone');
      expect(days.single.punches.length, 2);
      expect(days.single.minutes, 8 * 60);
    });

    test('a day with only a struck punch is still absent', () {
      final s = monthSummary(
        [punches.last],
        const AttendanceRules(),
        year: 2026,
        month: 12,
        now: DateTime(2026, 12, 5),
      );
      expect(s.present, 0);
      expect(s.minutes, 0);
    });

    testWidgets('the month page shows it, crossed out, with why', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(540, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final now = DateTime.now();
      final at = DateTime(now.year, now.month, now.day, 9);
      final store = InMemoryAttendanceStore(
        seed: [
          Punch(id: 'a', uid: 'u', kind: PunchKind.pin, at: at),
          Punch(
            id: 'b',
            uid: 'u',
            kind: PunchKind.pin,
            at: at.add(const Duration(hours: 1)),
            voided: true,
            voidReason: 'Wrong day',
          ),
        ],
      );
      final auth = AuthState();
      await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
      await tester.pumpWidget(
        _host([
          ChangeNotifierProvider<AuthState>.value(value: auth),
          ChangeNotifierProvider<AttendanceRepository>.value(value: store),
        ], const MonthSheetScreen(uid: 'u')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('struck out: Wrong day'), findsOneWidget);
    });
  });

  group('2. the salary line says what it is', () {
    Future<void> pumpMonth(WidgetTester tester, PayBasis basis) async {
      tester.view.physicalSize = const Size(540, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final now = DateTime.now();
      final first = DateTime(now.year, now.month, 1);
      // A punch on every day so far: nothing missed.
      final seed = <Punch>[];
      for (var d = 1; d <= now.day; d++) {
        final base = DateTime(now.year, now.month, d);
        seed
          ..add(
            Punch(
              id: 'i$d',
              uid: 'u',
              kind: PunchKind.pin,
              at: base.add(const Duration(hours: 9)),
            ),
          )
          ..add(
            Punch(
              id: 'o$d',
              uid: 'u',
              kind: PunchKind.pout,
              at: base.add(const Duration(hours: 17)),
            ),
          );
      }
      expect(first.month, now.month);
      final salary = InMemorySalaryStore();
      await salary.setRate(PayRate(uid: 'u', basis: basis, rate: 3100));
      final auth = AuthState();
      await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
      await tester.pumpWidget(
        _host([
          ChangeNotifierProvider<AuthState>.value(value: auth),
          ChangeNotifierProvider<AttendanceRepository>.value(
            value: InMemoryAttendanceStore(seed: seed),
          ),
          ChangeNotifierProvider<SalaryRepository>.value(value: salary),
          ChangeNotifierProvider<ExpenseRepository>.value(
            value: InMemoryExpenseStore(seed: const []),
          ),
        ], const MonthSheetScreen(uid: 'u', name: 'Ravi')),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('monthly: "Monthly salary", not "days worked"', (tester) async {
      await pumpMonth(tester, PayBasis.monthly);
      expect(find.text('Monthly salary'), findsOneWidget);
      expect(find.text('Pay for the days worked'), findsNothing);
    });

    testWidgets('daily and hourly say what they multiply', (tester) async {
      await pumpMonth(tester, PayBasis.daily);
      expect(find.text('Days worked × daily pay'), findsOneWidget);
      await pumpMonth(tester, PayBasis.hourly);
      expect(find.text('Hours worked × hourly pay'), findsOneWidget);
    });
  });

  group('4. a former staff member\'s month can still be opened', () {
    test('what is kept when someone leaves, and read back', () {
      const m = ShopMember(
        uid: 'r',
        role: ShopRole.staff,
        name: 'Ravi',
        email: 'ravi@shop.com',
      );
      final back = FormerMember.fromMap(
        'r',
        FormerMember.recordOf(m, DateTime(2026, 12, 1, 10)),
      );
      expect(back.label, 'Ravi');
      expect(back.leftAt, DateTime(2026, 12, 1, 10));
      expect(const FormerMember(uid: 'z').label, isEmpty);
    });

    testWidgets('Staff lists them; somebody back in the shop is not listed', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(540, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final auth = AuthState();
      await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
      final salary = InMemorySalaryStore();
      // Removed before leaving was kept: known only by a pay rate.
      await salary.setRate(
        const PayRate(uid: 'old-one', basis: PayBasis.daily, rate: 500),
      );
      await tester.pumpWidget(
        _host([
          ChangeNotifierProvider<AuthState>.value(value: auth),
          ChangeNotifierProvider<ShopRepository?>.value(
            value: _Shops([
              FormerMember(
                uid: 'ravi',
                name: 'Ravi',
                leftAt: DateTime(2026, 11, 20),
              ),
              // Joined again: shown as staff, not as former.
              const FormerMember(uid: 'o', name: 'Owner'),
            ]),
          ),
          ChangeNotifierProvider<SalaryRepository>.value(value: salary),
        ], const StaffScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('staff-roles-card')), findsOneWidget);
      expect(find.text('Who can do what'), findsOneWidget);
      expect(find.byKey(const Key('former-staff-title')), findsOneWidget);
      expect(find.byKey(const Key('former-ravi')), findsOneWidget);
      expect(find.text('Left on 20/11/2026'), findsOneWidget);
      expect(find.byKey(const Key('former-old-one')), findsOneWidget);
      expect(find.text('Former staff member'), findsOneWidget);
      expect(find.byKey(const Key('former-o')), findsNothing);
    });
  });
}
