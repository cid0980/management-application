// Setting a new person's pay and work hours as they are added (Staff), and
// changing anybody's from the same page.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/shop_repository.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/shops/membership.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/shops/staff_screen.dart';
import 'package:provider/provider.dart';

class _Shops extends ShopRepository {
  _Shops({this.invites = const []});
  final List<ShopInvite> invites;

  String? invitedEmail;
  PayRate? invitedPay;
  var inviteCalls = 0;

  @override
  Stream<List<ShopMember>> watchMembers(String shopId) => Stream.value(const [
    ShopMember(
      uid: 'local-admin',
      role: ShopRole.admin,
      name: 'Owner',
      email: 'o@shop.com',
      isOwner: true,
    ),
    ShopMember(
      uid: 'ravi',
      role: ShopRole.staff,
      name: 'Ravi',
      email: 'ravi@shop.com',
    ),
  ]);

  @override
  Stream<List<ShopInvite>> watchInvites(String shopId) => Stream.value(invites);

  @override
  Future<MemberResult> invite({
    required String shopId,
    required String shopName,
    required String email,
    required ShopRole role,
    required ShopMember? actor,
    required List<ShopMember> existing,
    PayRate? pay,
    bool? canManage,
  }) async {
    inviteCalls++;
    invitedEmail = email;
    invitedPay = pay;
    return const MemberResult.ok();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _shopRules = AttendanceRules(
  opensAt: '10:00',
  closesAt: '20:00',
  halfDayHours: 4,
);

Future<void> _open(
  WidgetTester tester, {
  required _Shops shops,
  required InMemorySalaryStore salary,
  bool attendanceOn = true,
  ServiceRepository? service,
}) async {
  tester.view.physicalSize = const Size(480, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<ShopRepository?>.value(value: shops),
        ChangeNotifierProvider<AttendanceRepository>.value(
          value: InMemoryAttendanceStore(
            enabled: attendanceOn,
            initialRules: _shopRules,
          ),
        ),
        ChangeNotifierProvider<SalaryRepository>.value(value: salary),
        if (service != null)
          ChangeNotifierProvider<ServiceRepository>.value(value: service),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: StaffScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _startInvite(WidgetTester tester, String email) async {
  await tester.tap(find.byKey(const Key('staff-invite')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).first, email);
}

Future<void> _save(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('invite-save')));
  await tester.tap(find.byKey(const Key('invite-save')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the owner sets pay type, amount and half day while inviting', (
    tester,
  ) async {
    final shops = _Shops();
    await _open(tester, shops: shops, salary: InMemorySalaryStore());
    await _startInvite(tester, 'nila@shop.com');
    expect(find.byKey(const Key('invite-pay-title')), findsOneWidget);
    // The shop's times are shown beside the boxes.
    expect(find.textContaining("10:00\u00A0AM, the shop's"), findsOneWidget);
    expect(find.textContaining("8:00\u00A0PM, the shop's"), findsOneWidget);

    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    expect(find.text('Pay for one day'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('salary-rate')), '750');
    await tester.ensureVisible(find.text('Under 5 h'));
    await tester.tap(find.text('Under 5 h'));
    await tester.pumpAndSettle();
    await _save(tester);

    expect(shops.inviteCalls, 1);
    expect(shops.invitedEmail, 'nila@shop.com');
    final pay = shops.invitedPay!;
    expect(pay.basis, PayBasis.daily);
    expect(pay.rate, 750);
    expect(pay.halfDayHours, 5);
    // Times left as the shop's.
    expect(pay.startsAt, '');
    expect(pay.endsAt, '');
  });

  testWidgets('pay may be left for later: the invite goes without it', (
    tester,
  ) async {
    final shops = _Shops();
    await _open(tester, shops: shops, salary: InMemorySalaryStore());
    await _startInvite(tester, 'later@shop.com');
    await _save(tester);
    expect(shops.inviteCalls, 1);
    expect(shops.invitedPay, isNull);
  });

  testWidgets('hours without an amount are said, and nothing is sent', (
    tester,
  ) async {
    final shops = _Shops();
    await _open(tester, shops: shops, salary: InMemorySalaryStore());
    await _startInvite(tester, 'half@shop.com');
    await tester.ensureVisible(find.text('Under 3 h'));
    await tester.tap(find.text('Under 3 h'));
    await tester.pumpAndSettle();
    await _save(tester);
    expect(shops.inviteCalls, 0);
    expect(
      find.text('Enter the pay to keep these hours, or clear them.'),
      findsOneWidget,
    );
  });

  testWidgets('with attendance switched off there is no pay to set', (
    tester,
  ) async {
    final shops = _Shops();
    await _open(
      tester,
      shops: shops,
      salary: InMemorySalaryStore(),
      attendanceOn: false,
    );
    await _startInvite(tester, 'x@shop.com');
    expect(find.byKey(const Key('invite-pay-title')), findsNothing);
    expect(find.byKey(const Key('salary-rate')), findsNothing);
  });

  testWidgets('a waiting invite shows the pay kept with it', (tester) async {
    final shops = _Shops(
      invites: const [ShopInvite(email: 'kavi@shop.com', role: ShopRole.staff)],
    );
    final salary = InMemorySalaryStore(
      invitePay: const {
        'kavi@shop.com': PayRate(
          uid: 'invite:kavi@shop.com',
          basis: PayBasis.monthly,
          rate: 15000,
          startsAt: '09:00',
        ),
      },
    );
    await _open(tester, shops: shops, salary: salary);
    expect(
      find.textContaining('Pay from their first day: Monthly: ₹15,000'),
      findsOneWidget,
    );
    expect(find.textContaining('9:00\u00A0AM to 8:00\u00A0PM'), findsOneWidget);
  });

  testWidgets('each person shows their pay; staff with none are flagged; '
      '"Pay and work hours" changes it', (tester) async {
    final salary = InMemorySalaryStore();
    await _open(tester, shops: _Shops(), salary: salary);
    expect(find.byKey(const Key('member-pay-ravi')), findsOneWidget);
    expect(find.text('No pay set yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('member-actions-ravi')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('member-pay')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hourly'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('salary-rate')), '90');
    await tester.tap(find.byKey(const Key('salary-rate-save')));
    await tester.pumpAndSettle();

    expect(salary.rates['ravi']!.basis, PayBasis.hourly);
    expect(salary.rates['ravi']!.rate, 90);
    expect(find.textContaining('Hourly: ₹90'), findsOneWidget);
  });

  testWidgets('Remove counts the open repairs still on them, as their card '
      'does (flow review 44)', (tester) async {
    ServiceOrder job(String id, String status) => ServiceOrder(
      id: id,
      technician: 'Ravi',
      technicianUid: 'ravi',
      orderNumber: 'SO-$id',
      customerName: 'Kumar',
      customerPhone: '9876543210',
      brand: 'Apple',
      model: 'iPhone 11',
      status: status,
    );
    final service = InMemoryServiceStore(
      seed: [job('o1', 'Received'), job('o2', 'Received'), job('o3', 'Delivered')],
    );
    addTearDown(service.dispose);
    await _open(
      tester,
      shops: _Shops(),
      salary: InMemorySalaryStore(),
      service: service,
    );
    final open = service.orders
        .where((o) => o.technicianUid == 'ravi' && !o.closed)
        .length;
    expect(open, greaterThan(0));
    expect(find.byKey(const Key('member-jobs-ravi')), findsOneWidget);

    await tester.tap(find.byKey(const Key('member-actions-ravi')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('member-remove')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Repairs still on them: $open'), findsOneWidget);
  });

  testWidgets('a punch-out before the punch-in is refused', (tester) async {
    final salary = InMemorySalaryStore(
      rates: const {
        'ravi': PayRate(
          uid: 'ravi',
          basis: PayBasis.monthly,
          rate: 12000,
          startsAt: '21:00',
        ),
      },
    );
    await _open(tester, shops: _Shops(), salary: salary);
    await tester.tap(find.byKey(const Key('member-actions-ravi')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('member-pay')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('salary-rate-save')));
    await tester.pumpAndSettle();
    expect(
      find.text('The punch-out time must be after the punch-in time.'),
      findsOneWidget,
    );
    // The punch-in goes back to the shop's: now it can be saved.
    await tester.tap(find.byKey(const Key('pay-starts-clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('salary-rate-save')));
    await tester.pumpAndSettle();
    expect(salary.rates['ravi']!.startsAt, '');
    expect(salary.rates['ravi']!.rate, 12000);
  });
}
