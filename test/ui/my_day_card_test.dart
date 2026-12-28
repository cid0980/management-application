import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/location_reader.dart';
import 'package:fm_shop/data/rating_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/shop_repository.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/ratings/rating.dart';
import 'package:fm_shop/domain/ratings/rating_rewards.dart';
import 'package:fm_shop/domain/settings/rating_reward_rates.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/domain/service/repair_history.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/shops/membership.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/shell/my_day_card.dart';
import 'package:fm_shop/ui/shell/profile_screen.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:provider/provider.dart';

class _Here implements LocationReader {
  @override
  Future<LocationFix> readOnce() async => const LocationFix.ok(11, 77, 5);
}

/// Only the members list: the card reads nothing else of the shop.
class _Shops extends ChangeNotifier implements ShopRepository {
  _Shops(this.members);
  final List<ShopMember> members;

  @override
  Stream<List<ShopMember>> watchMembers(String shopId) =>
      Stream.value(members);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DateTime at(int hour, [int minute = 0]) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day, hour, minute);
}

Punch punchOf(String uid, PunchKind kind, DateTime when) =>
    Punch(id: '$uid-${when.millisecondsSinceEpoch}', uid: uid, kind: kind, at: when);

/// The card (or [child]) for [role], with the shop's day in the stores.
Future<AuthState> pumpMyDay(
  WidgetTester tester, {
  required Role role,
  List<Punch> punches = const [],
  List<ServiceOrder> orders = const [],
  List<Rating> ratings = const [],
  List<int>? rewards,
  List<RewardPayout> payouts = const [],
  List<ShopMember>? members,
  bool attendanceOn = true,
  Widget? child,
  Size size = const Size(412, 900),
  bool settle = true,
  double pixelRatio = 1.0,
}) async {
  tester.view.physicalSize = size * pixelRatio;
  tester.view.devicePixelRatio = pixelRatio;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'ravi@shop.com', role: role);
  final attendance = InMemoryAttendanceStore(
    enabled: attendanceOn,
    initialRules: const AttendanceRules(
      locationCheck: true,
      shopLat: 11,
      shopLng: 77,
      opensAt: '09:00',
      // Closing late, so a run in the evening does not find everybody
      // punched out at closing by the app (flow review 42).
      closesAt: '23:59',
    ),
    seed: punches,
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<AttendanceRepository>.value(value: attendance),
        ChangeNotifierProvider<ServiceRepository>.value(
          value: InMemoryServiceStore(seed: orders),
        ),
        ChangeNotifierProvider<RatingRepository>.value(
          value: InMemoryRatingStore(seed: ratings, payouts: payouts),
        ),
        if (rewards != null)
          ChangeNotifierProvider<SettingsRepository>.value(
            value: InMemorySettingsStore(
              seed: ShopSettings.initial().copyWith(
                ratingRewards: [
                  RatingRewardRates(from: DateTime(2026), amounts: rewards),
                ],
              ),
            ),
          ),
        if (members != null)
          ChangeNotifierProvider<ShopRepository>.value(value: _Shops(members)),
        Provider<LocationReader>.value(value: _Here()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: child ??
              const Padding(
                padding: EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: MyDayCard(),
                ),
              ),
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }
  return auth;
}

void main() {
  group('staff', () {
    testWidgets('the punch row says how the day stands and how late', (
      tester,
    ) async {
      await pumpMyDay(
        tester,
        role: Role.staff,
        punches: [
          punchOf('local-staff', PunchKind.pin, at(9, 8)),
          punchOf('local-staff', PunchKind.pout, at(13)),
        ],
      );
      expect(find.byKey(const Key('my-day-punch')), findsOneWidget);
      expect(find.text('You left at 1:00\u00A0PM'), findsOneWidget);
      expect(find.byKey(const Key('my-day-late')), findsOneWidget);
      expect(find.text('You came in 8 min late'), findsOneWidget);
      // Out for now: the button punches in again.
      expect(
        find.descendant(
          of: find.byKey(const Key('my-day-punch-button')),
          matching: find.text('Punch in'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('not in yet: no lateness, and the button punches in', (
      tester,
    ) async {
      await pumpMyDay(tester, role: Role.staff);
      expect(find.text("You're not in yet"), findsOneWidget);
      expect(find.byKey(const Key('my-day-late')), findsNothing);
      await tester.tap(find.byKey(const Key('my-day-punch-button')));
      await tester.pumpAndSettle();
      // The same punch as Home: written to the store, said in a snackbar.
      expect(find.text('Punched in'), findsOneWidget);
    });

    testWidgets('today\'s repairs done and the rating are counted', (
      tester,
    ) async {
      await pumpMyDay(
        tester,
        role: Role.staff,
        orders: [
          ServiceOrder(
            id: 'a',
            technicianUid: 'local-staff',
            status: 'Ready',
            history: [RepairEvent(at: at(11), kind: 'status', detail: 'Ready')],
          ),
          const ServiceOrder(id: 'b', technicianUid: 'someone-else'),
        ],
        ratings: const [
          Rating(token: 't1', shopId: 'local', orderId: 'a', stars: 4),
        ],
      );
      Finder inCell(String key, String text) => find.descendant(
        of: find.byKey(Key(key)),
        matching: find.text(text),
      );
      expect(inCell('my-day-repairs', '1'), findsOneWidget);
      expect(inCell('my-day-phones', '0'), findsOneWidget);
      expect(inCell('my-day-rating', '4.0'), findsOneWidget);
      expect(find.byKey(const Key('my-day-reward')), findsNothing);
    });

    testWidgets('rating rewards: what is left to collect, earned less paid', (
      tester,
    ) async {
      await pumpMyDay(
        tester,
        role: Role.staff,
        orders: const [
          ServiceOrder(id: 'a', technicianUid: 'local-staff'),
          ServiceOrder(id: 'b', technicianUid: 'local-staff'),
        ],
        ratings: [
          Rating(
            token: 't1',
            shopId: 'local',
            orderId: 'a',
            stars: 5,
            ratedAt: DateTime(2026, 12, 1),
          ),
          Rating(
            token: 't2',
            shopId: 'local',
            orderId: 'b',
            stars: 4,
            ratedAt: DateTime(2026, 12, 2),
          ),
        ],
        rewards: const [0, 0, 0, 20, 50],
        payouts: [
          RewardPayout(
            id: 'p1',
            staffKey: 'uid:local-staff',
            amount: 30,
            at: DateTime(2026, 12, 3),
          ),
        ],
      );
      // 50 + 20 earned, 30 paid.
      expect(
        find.descendant(
          of: find.byKey(const Key('my-day-reward')),
          matching: find.text('₹40'),
        ),
        findsOneWidget,
      );
      expect(find.text('To collect'), findsOneWidget);
    });

    testWidgets('no reward earned: no fourth figure', (tester) async {
      await pumpMyDay(tester, role: Role.staff, rewards: const [0, 0, 0, 0, 0]);
      expect(find.byKey(const Key('my-day-reward')), findsNothing);
    });

    testWidgets('attendance off: no punch row, the figures stay', (
      tester,
    ) async {
      await pumpMyDay(tester, role: Role.staff, attendanceOn: false);
      expect(find.byKey(const Key('my-day-punch')), findsNothing);
      expect(find.byKey(const Key('my-day-repairs')), findsOneWidget);
    });
  });

  group('owner', () {
    testWidgets('who is in now, with a letter for each person', (tester) async {
      await pumpMyDay(
        tester,
        role: Role.admin,
        members: const [
          ShopMember(uid: 'local-admin', role: ShopRole.admin, name: 'Cid'),
          ShopMember(uid: 'ravi', role: ShopRole.staff, name: 'Ravi Kumar'),
          ShopMember(uid: 'mani', role: ShopRole.staff, name: 'Mani'),
        ],
        punches: [
          punchOf('ravi', PunchKind.pin, at(9)),
          punchOf('mani', PunchKind.pin, at(9)),
          punchOf('mani', PunchKind.pout, at(10)),
        ],
      );
      expect(find.text('1 of 2 are in now'), findsOneWidget);
      expect(find.byKey(const Key('my-day-face-ravi-in')), findsOneWidget);
      expect(find.byKey(const Key('my-day-face-mani-out')), findsOneWidget);
      // No punch and no figures for the owner here: Home has them.
      expect(find.byKey(const Key('my-day-punch')), findsNothing);
      expect(find.byKey(const Key('my-day-repairs')), findsNothing);
    });

    testWidgets('nobody else in the shop yet', (tester) async {
      await pumpMyDay(tester, role: Role.admin);
      expect(find.text('No staff added yet'), findsOneWidget);
    });
  });

  group('profile', () {
    testWidgets('staff: role, the shop\'s language, payslips, logout asked', (
      tester,
    ) async {
      final auth = await pumpMyDay(
        tester,
        role: Role.staff,
        child: const ProfileScreen(),
      );
      expect(find.byKey(const Key('profile-name')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('profile-role')),
          matching: find.text('Staff'),
        ),
        findsOneWidget,
      );
      expect(find.text('Set for the whole shop by the owner'), findsOneWidget);
      expect(find.byKey(const Key('profile-payslips')), findsOneWidget);
      expect(find.byKey(const Key('profile-delete-account')), findsOneWidget);
      await tester.tap(find.byKey(const Key('profile-logout')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('logout-confirm')));
      await tester.pumpAndSettle();
      expect(auth.signedIn, isFalse);
    });

    testWidgets('attendance off: no payslips row', (tester) async {
      await pumpMyDay(
        tester,
        role: Role.admin,
        attendanceOn: false,
        child: const ProfileScreen(),
      );
      expect(find.byKey(const Key('profile-payslips')), findsNothing);
      expect(find.text('Set for the whole shop by the owner'), findsNothing);
    });
  });
}
