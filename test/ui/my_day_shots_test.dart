// Pictures of the My day card and the profile page, for the owner to look
// at. Not part of the app's tests: run with --update-goldens.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/ratings/rating.dart';
import 'package:fm_shop/domain/ratings/rating_rewards.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/repair_history.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/shops/membership.dart';
import 'package:fm_shop/ui/shell/more_screen.dart';
import 'package:fm_shop/ui/shell/profile_screen.dart';
import 'package:provider/provider.dart';

import 'my_day_card_test.dart';

Future<void> loadAllFonts() async {
  final all = jsonDecode(await rootBundle.loadString('FontManifest.json'));
  for (final f in all as List) {
    final loader = FontLoader((f as Map)['family'] as String);
    for (final a in f['fonts'] as List) {
      loader.addFont(rootBundle.load((a as Map)['asset'] as String));
    }
    await loader.load();
  }
  // Buttons with no font of their own fall to the phone's font, which a
  // test does not have: Inter stands in for it.
  final roboto = FontLoader('Roboto');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    roboto.addFont(rootBundle.load('assets/fonts/Inter-$w.otf'));
  }
  await roboto.load();
}

class _Sales extends ChangeNotifier implements SalesRepository {
  _Sales(this.sales);
  @override
  final List<Sale> sales;
  @override
  bool get loading => false;
  @override
  String? get error => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(loadAllFonts);
  const size = Size(412, 760);

  final jobs = [
    for (final id in ['a', 'b', 'c'])
      ServiceOrder(
        id: id,
        technicianUid: 'local-staff',
        status: 'Ready',
        history: [RepairEvent(at: at(11), kind: 'status', detail: 'Ready')],
      ),
    for (final id in ['d', 'e'])
      ServiceOrder(id: id, technicianUid: 'local-staff', status: 'Completed'),
  ];
  final ratings = [
    for (final (id, stars) in [('a', 5), ('b', 5), ('c', 4), ('d', 5), ('e', 4)])
      Rating(
        token: id,
        shopId: 'local',
        orderId: id,
        stars: stars,
        ratedAt: DateTime(2026, 12, 20),
      ),
  ];

  Widget withSales(Widget child) => ChangeNotifierProvider<SalesRepository>.value(
    value: _Sales([
      Sale(
        id: 's1',
        soldByUid: 'local-staff',
        status: SaleStatus.completed,
        completedAt: at(12),
        items: const [
          SaleItem(
            description: 'Samsung A14',
            unitPrice: 9000,
            source: LineSource.secondHand,
          ),
        ],
      ),
    ]),
    child: child,
  );

  testWidgets('staff, in', (tester) async {
    await pumpMyDay(
      tester,
      role: Role.staff,
      size: size,
      pixelRatio: 2.5,
      settle: false,
      orders: jobs,
      ratings: ratings,
      punches: [punchOf('local-staff', PunchKind.pin, at(10, 4))],
      rewards: const [0, 0, 0, 20, 50],
      payouts: [
        RewardPayout(
          id: 'p1',
          staffKey: 'uid:local-staff',
          amount: 150,
          at: DateTime(2026, 12, 21),
        ),
      ],
      child: withSales(const MoreScreen()),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/my_day_staff_in.png'),
    );
  });

  testWidgets('staff, not in yet', (tester) async {
    await pumpMyDay(
      tester,
      role: Role.staff,
      size: size,
      pixelRatio: 2.5,
      orders: jobs,
      ratings: ratings,
      child: withSales(const MoreScreen()),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/my_day_staff_not_in.png'),
    );
  });

  testWidgets('owner', (tester) async {
    await pumpMyDay(
      tester,
      role: Role.admin,
      size: size,
      pixelRatio: 2.5,
      members: const [
        ShopMember(uid: 'local-admin', role: ShopRole.admin, name: 'Cid'),
        ShopMember(uid: 'ravi', role: ShopRole.staff, name: 'Ravi Kumar'),
        ShopMember(uid: 'selvi', role: ShopRole.staff, name: 'Selvi'),
        ShopMember(uid: 'mani', role: ShopRole.staff, name: 'Mani'),
      ],
      punches: [
        punchOf('ravi', PunchKind.pin, at(9, 55)),
        punchOf('selvi', PunchKind.pin, at(10, 2)),
      ],
      child: const MoreScreen(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/my_day_owner.png'),
    );
  });

  testWidgets('profile, staff', (tester) async {
    await pumpMyDay(
      tester,
      role: Role.staff,
      size: size,
      pixelRatio: 2.5,
      child: const ProfileScreen(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/profile_staff.png'),
    );
  });
}
