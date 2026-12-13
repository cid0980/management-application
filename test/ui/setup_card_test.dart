// The owner's "Get your shop ready" list on Home.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/shop_repository.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/dashboard/setup_steps.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/shops/membership.dart';
import 'package:fm_shop/domain/shops/shop.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/dashboard/setup_card.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _Prefs extends SetupPrefs {
  _Prefs();
  bool hiddenNow = false;
  Set<SetupStep> done = {};

  @override
  Future<bool> hidden(String shop) async => hiddenNow;
  @override
  Future<void> setHidden(String shop, bool hidden) async => hiddenNow = hidden;
  @override
  Future<Set<SetupStep>> remembered(String shop) async => done;
  @override
  Future<void> remember(String shop, Set<SetupStep> d) async => done = {...d};
}

class _Shops extends ShopRepository {
  _Shops({this.shop, this.staff = false, this.failing = false});
  final Shop? shop;
  final bool staff;
  final bool failing;
  int loads = 0;

  @override
  Future<Shop?> load(String shopId) async {
    loads++;
    if (failing) throw Exception('offline');
    return shop;
  }

  @override
  Stream<List<ShopMember>> watchMembers(String shopId) {
    if (failing) return Stream.error(Exception('offline'));
    return Stream.value([
      const ShopMember(
        uid: 'o',
        role: ShopRole.admin,
        name: 'Owner',
        email: 'o@shop.com',
        isOwner: true,
      ),
      if (staff)
        const ShopMember(
          uid: 'r',
          role: ShopRole.staff,
          name: 'Ravi',
          email: 'r@shop.com',
        ),
    ]);
  }

  @override
  Stream<List<ShopInvite>> watchInvites(String shopId) =>
      failing ? Stream.error(Exception('offline')) : Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<List<String>> _pump(
  WidgetTester tester, {
  required _Prefs prefs,
  ShopRepository? shops,
  InMemorySettingsStore? settings,
  bool withShops = true,
  bool stocked = false,
}) async {
  tester.view.physicalSize = const Size(420, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final opened = <String>[];
  final settingsStore = settings ?? InMemorySettingsStore();
  final customers = InMemoryCustomerStore(
    seed: stocked ? const [Customer(id: 'c1', name: 'Ramesh')] : const [],
  );
  final products = InMemoryProductStore(
    seed: stocked ? const [Product(id: 'p1', name: 'Charger')] : const [],
  );
  addTearDown(customers.dispose);
  addTearDown(products.dispose);
  Widget page(String path) => Builder(
    builder: (context) {
      opened.add(path);
      return Scaffold(body: Text('page $path'));
    },
  );
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: ListView(
            children: [SetupCard(shopId: 'shop-1', prefs: prefs)],
          ),
        ),
      ),
      for (final s in SetupStep.values)
        GoRoute(path: s.route, builder: (_, _) => page(s.route)),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        if (withShops)
          ChangeNotifierProvider<ShopRepository?>.value(value: shops),
        ChangeNotifierProvider<SettingsRepository>.value(value: settingsStore),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<ProductRepository>.value(value: products),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return opened;
}

void main() {
  testWidgets('a new shop sees what is left to set up, three at a time', (
    tester,
  ) async {
    final prefs = _Prefs();
    await _pump(
      tester,
      prefs: prefs,
      shops: _Shops(
        shop: const Shop(id: 'shop-1', name: 'FM'),
      ),
    );
    expect(find.text('Get your shop ready'), findsOneWidget);
    // Nothing set yet: 0 of all 8.
    expect(find.text('0 of 8 done'), findsOneWidget);
    expect(find.text('Add shop phone and address'), findsOneWidget);
    expect(find.text('Add your shop logo'), findsOneWidget);
    expect(find.text('Turn on wallet points'), findsOneWidget);
    expect(find.text('Check your discounts'), findsNothing);
    await tester.tap(find.text('See all 8'));
    await tester.pumpAndSettle();
    // The usual three come with every shop: shown, so the owner can check.
    expect(find.text('Check your discounts'), findsOneWidget);
    expect(
      find.text(
        'Bills offer Family 10%, Friends 5%, Regular 3%. Make them '
        'yours.',
      ),
      findsOneWidget,
    );
    expect(find.text('Add your products'), findsOneWidget);
    expect(find.text('Show less'), findsOneWidget);
  });

  testWidgets('what is already set is counted done and not asked again', (
    tester,
  ) async {
    final prefs = _Prefs();
    final settings = InMemorySettingsStore();
    await settings.setRewards(every: 100, points: 1, value: 1);
    await settings.setDiscountTypes({'Student': 5});
    final shops = _Shops(
      shop: const Shop(
        id: 'shop-1',
        name: 'FM',
        phone: '9876543210',
        address: 'Main road',
      ),
      staff: true,
    );
    await _pump(tester, prefs: prefs, shops: shops, settings: settings);
    expect(find.text('4 of 8 done'), findsOneWidget);
    expect(find.text('Turn on wallet points'), findsNothing);
    expect(find.text('Add shop phone and address'), findsNothing);
    expect(find.text('Invite your staff'), findsNothing);
    // Seen done once: kept on the phone, so not read again next start.
    expect(prefs.done, {SetupStep.shopDetails, SetupStep.staff});
  });

  testWidgets('offline: shop details and staff are left out, not shown as to '
      'do', (tester) async {
    final prefs = _Prefs();
    await _pump(tester, prefs: prefs, shops: _Shops(failing: true));
    expect(find.text('Add shop phone and address'), findsNothing);
    await tester.tap(find.textContaining('See all'));
    await tester.pumpAndSettle();
    expect(find.text('Invite your staff'), findsNothing);
    // The logo, the settings and the lists were read: 6 steps known.
    expect(find.text('0 of 6 done'), findsOneWidget);
  });

  testWidgets('a step opens its page; coming back reads it again', (
    tester,
  ) async {
    final prefs = _Prefs();
    final shops = _Shops(
      shop: const Shop(id: 'shop-1', name: 'FM'),
    );
    final opened = await _pump(tester, prefs: prefs, shops: shops);
    expect(shops.loads, 1);
    await tester.tap(find.text('Turn on wallet points'));
    await tester.pumpAndSettle();
    expect(opened, contains('/admin/settings/rewards'));
    expect(find.text('page /admin/settings/rewards'), findsOneWidget);
    final router = GoRouter.of(
      tester.element(find.text('page /admin/settings/rewards')),
    );
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Get your shop ready'), findsOneWidget);
    expect(shops.loads, 2);
  });

  testWidgets('Hide puts it away and says where to bring it back', (
    tester,
  ) async {
    final prefs = _Prefs();
    await _pump(
      tester,
      prefs: prefs,
      shops: _Shops(
        shop: const Shop(id: 'shop-1', name: 'FM'),
      ),
    );
    await tester.tap(find.byKey(const Key('home-setup-hide')));
    await tester.pumpAndSettle();
    expect(find.text('Get your shop ready'), findsNothing);
    expect(prefs.hiddenNow, isTrue);
    expect(
      find.text('Hidden. You can bring it back from Settings.'),
      findsOneWidget,
    );
  });

  testWidgets('discounts: looked at from the card counts as done', (
    tester,
  ) async {
    final prefs = _Prefs();
    await _pump(
      tester,
      prefs: prefs,
      shops: _Shops(
        shop: const Shop(id: 'shop-1', name: 'FM'),
      ),
    );
    await tester.tap(find.text('See all 8'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check your discounts'));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.text('page /admin/settings/discounts')))
        .pop();
    await tester.pumpAndSettle();
    expect(prefs.done, contains(SetupStep.discounts));
    expect(find.text('1 of 8 done'), findsOneWidget);
  });

  testWidgets('hidden before: nothing is drawn and nothing is read', (
    tester,
  ) async {
    final prefs = _Prefs()..hiddenNow = true;
    final shops = _Shops(
      shop: const Shop(id: 'shop-1', name: 'FM'),
    );
    await _pump(tester, prefs: prefs, shops: shops);
    expect(find.text('Get your shop ready'), findsNothing);
    expect(shops.loads, 0);
  });

  testWidgets('everything done: the card goes for good', (tester) async {
    final prefs = _Prefs()
      ..done = {SetupStep.shopDetails, SetupStep.logo, SetupStep.staff};
    final settings = InMemorySettingsStore();
    await settings.setRewards(every: 100, points: 1, value: 1);
    await settings.setDiscountTypes({'Student': 5});
    await settings.setRepairWarrantyDays(30);
    await settings.setLogo(Uint8List.fromList([1, 2, 3]));
    final shops = _Shops(
      shop: const Shop(id: 'shop-1', name: 'FM'),
    );
    await _pump(
      tester,
      prefs: prefs,
      shops: shops,
      settings: settings,
      stocked: true,
    );
    expect(find.text('Get your shop ready'), findsNothing);
    // Gone for good: not drawn, and not read, on the next start.
    expect(prefs.hiddenNow, isTrue);
    // Remembered steps are not read again.
    expect(shops.loads, 0);
  });

  testWidgets('6 of 8 done: still shown, with what is left', (tester) async {
    final prefs = _Prefs()
      ..done = {SetupStep.shopDetails, SetupStep.logo, SetupStep.staff};
    final settings = InMemorySettingsStore();
    await settings.setRewards(every: 100, points: 1, value: 1);
    await settings.setDiscountTypes({'Student': 5});
    await settings.setRepairWarrantyDays(30);
    await _pump(tester, prefs: prefs, shops: _Shops(), settings: settings);
    expect(find.text('6 of 8 done'), findsOneWidget);
    expect(find.text('Bring in your customers'), findsOneWidget);
    expect(find.text('Add your products'), findsOneWidget);
    expect(prefs.hiddenNow, isFalse);
  });
}
