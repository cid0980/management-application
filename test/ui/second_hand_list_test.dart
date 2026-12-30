import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flutter/services.dart';
import 'package:fm_shop/ui/widgets/contact_buttons.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/label_repository.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/labels/label_target.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/ui/screens/second_hand/second_hand_list_screen.dart';
import 'package:fm_shop/ui/screens/second_hand/stock_badges.dart';

/// Scrolling the tab into view first: the tab track scrolls sideways on a
/// phone, so the later tabs are off-screen and a tap on one lands nowhere.
/// The tab chip whose name and count are [label] — "In stock 2".
Finder tab(String label) {
  final parts = label.split(' ');
  final count = parts.removeLast();
  final name = parts.join(' ');
  // One segment of the In stock / Sold / All bar: its words read
  // "In stock  2".
  return find.ancestor(
    of: find.text('$name  $count', findRichText: true),
    matching: find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('stock-tab-'),
    ),
  );
}

Future<void> tapTab(WidgetTester tester, String label) async {
  final chip = tab(label);
  await tester.ensureVisible(chip);
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

/// A repository that failed to load, which is the case the list has to tell
/// apart from an empty shelf. Staff read a blank list as "no stock", and a
/// blank list is what a broken query looks like.
class _BrokenStore extends ChangeNotifier implements SecondHandRepository {
  @override
  List<SecondHandDevice> get devices => const [];
  @override
  bool get loading => false;
  @override
  String? get error => 'The counter PC is offline';
  @override
  Future<void> load() async {}
  @override
  SecondHandDevice? byId(String id) => null;
  @override
  DateTime? get liveSince => null;
  @override
  Future<SecondHandDevice> addSellerPayment(String id, SellerPayment payment) =>
      throw UnimplementedError();
  @override
  Future<SecondHandDevice?> fetchById(String id) async => null;
  @override
  Future<List<SecondHandDevice>> fetchOlder({
    String? sellerCustomerId,
    String? sellerPhone,
    String? imei,
  }) async => const [];
  @override
  Future<List<SecondHandDevice>> fetchActiveBetween(
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<List<SecondHandDevice>> fetchMoneyBetween(
    DateTime from,
    DateTime to,
  ) async => const [];
  @override
  Future<SecondHandDevice> save(
    SecondHandDevice device, {
    SecondHandDevice? opened,
  }) async => device;
  @override
  Future<SecondHandDevice> setRepairing(String id, {required bool repairing}) =>
      throw UnimplementedError();
  @override
  Future<SecondHandDevice> settleExchange(Sale sale) =>
      throw UnimplementedError();
  @override
  Future<SecondHandDevice> markSold(
    String id, {
    required num soldPrice,
    String method = '',
    String note = '',
    String saleId = '',
    String buyerName = '',
    String buyerPhone = '',
    String buyerCustomerId = '',
    DateTime? soldAt,
  }) => throw UnimplementedError();
  @override
  Future<SecondHandDevice> linkSeller(String id, String customerId) =>
      throw UnimplementedError();
  @override
  Future<SecondHandDevice> attachLabel(String id, int number) =>
      throw UnimplementedError();
  @override
  Map<String, Object?>? labelSnapshot(String id) => null;
  @override
  Future<SecondHandDevice> returnToStock(String id, {required String reason}) =>
      throw UnimplementedError();
}

Future<void> pumpList(WidgetTester tester, SecondHandRepository repo) async {
  tester.view.physicalSize = const Size(420, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final settingsStore = InMemorySettingsStore();

  addTearDown(settingsStore.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsRepository>.value(value: settingsStore),
        ChangeNotifierProvider<SecondHandRepository>.value(value: repo),
        ChangeNotifierProvider<LabelRepository>.value(
          value: InMemoryLabelStore(
            targets: {
              LabelTargetKind.secondHand: LabelTargetBinding(
                snapshot: repo.labelSnapshot,
                attach: (id, number) => repo.attachLabel(id, number),
              ),
            },
          ),
        ),
        Provider<PrintServer>.value(value: RecordingPrintServer()),
      ],
      child: const MaterialApp(home: SecondHandListScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a failed load says so rather than showing an empty shelf', (
    tester,
  ) async {
    final repo = _BrokenStore();
    addTearDown(repo.dispose);
    await pumpList(tester, repo);

    expect(find.text('Stock could not be loaded'), findsOneWidget);
    expect(find.text('The counter PC is offline'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    // Not the "nothing in stock" message, which means something different.
    expect(find.textContaining('Nothing in'), findsNothing);
  });

  testWidgets('an empty tab says it is empty, and how to fill it', (
    tester,
  ) async {
    final repo = InMemorySecondHandStore(seed: []);
    addTearDown(repo.dispose);
    await pumpList(tester, repo);

    expect(find.textContaining('Nothing in'), findsOneWidget);
    // The button itself stands above the bottom bar (navigation_test).
    expect(find.textContaining('with the + at the bottom'), findsOneWidget);
  });

  testWidgets('the tabs count what the current search holds', (tester) async {
    final repo = InMemorySecondHandStore();
    addTearDown(repo.dispose);
    await pumpList(tester, repo);

    // The seed is two on the shelf (one of them written by an older build with
    // a status this one has never seen), one on the bench, one sold.
    // The one on the bench is still stock: no tab of its own.
    expect(tab('In stock 3'), findsOneWidget);
    expect(find.textContaining('Repairing'), findsNothing);
    expect(tab('Sold 1'), findsOneWidget);
    expect(tab('All 4'), findsOneWidget);

    // No total of all asking prices on top: it says nothing about money the
    // shop has (owner, 2026-12-30).
    expect(find.byKey(const Key('mobiles-summary')), findsNothing);
    expect(find.textContaining('Selling for'), findsNothing);

    await tester.enterText(find.byType(TextField), 'xiaomi');
    await tester.pumpAndSettle();
    expect(tab('In stock 1'), findsOneWidget);
    expect(tab('All 1'), findsOneWidget);
  });

  testWidgets('a sold row shows what it made, not what it hoped for', (
    tester,
  ) async {
    final repo = InMemorySecondHandStore();
    addTearDown(repo.dispose);
    await pumpList(tester, repo);

    await tapTab(tester, 'Sold 1');
    // Seed sh-3: bought 19000, sold 24000.
    expect(find.text('₹24,000'), findsOneWidget);
    expect(find.text('+₹5,000'), findsOneWidget);
    expect(find.text('Sold'), findsWidgets);
  });

  testWidgets('a device on the bench is labelled as such, not as stock', (
    tester,
  ) async {
    final repo = InMemorySecondHandStore();
    addTearDown(repo.dispose);
    await pumpList(tester, repo);

    // Under In stock, with its badge saying it is being repaired.
    expect(find.text(kStockLabels[kRepairing]!), findsOneWidget);
    expect(find.text('Xiaomi Redmi Note 12'), findsOneWidget);
  });

  // Owner's look U2, 2026-12-30.
  testWidgets('RAM and storage stand in boxes, low battery and long waits say '
      'so, and Kept long lists only the long ones', (tester) async {
    final now = DateTime.now();
    final repo = InMemorySecondHandStore(
      seed: [
        SecondHandDevice(
          id: 'new',
          brand: 'Vivo',
          model: 'Y21',
          ram: '4GB',
          rom: '64GB',
          colour: 'Blue',
          imei: '354879104523681',
          batteryHealth: 91,
          askingPrice: 9500,
          sellerPhone: '9876543210',
          purchasedAt: now,
        ),
        SecondHandDevice(
          id: 'old',
          brand: 'Oppo',
          model: 'A78',
          batteryHealth: 55,
          askingPrice: 13200,
          purchasedAt: now.subtract(const Duration(days: 46)),
        ),
      ],
    );
    addTearDown(repo.dispose);
    await pumpList(tester, repo);

    expect(find.text('RAM'), findsOneWidget);
    expect(find.text('4GB'), findsOneWidget);
    expect(find.text('Storage'), findsOneWidget);
    expect(find.text('64GB'), findsOneWidget);
    expect(find.text('Colour'), findsOneWidget);
    expect(find.text('Blue'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.textContaining('354879104523681'), findsNothing);
    expect(find.text('Battery 55%'), findsOneWidget);
    expect(find.text('46 days'), findsOneWidget);
    // The slide to call or write is still there.
    expect(find.byKey(const ValueKey('swipe-new')), findsOneWidget);
    expect(find.byType(SwipeGrip), findsOneWidget);

    await tapTab(tester, 'Kept long 1');
    expect(find.text('Oppo A78'), findsOneWidget);
    expect(find.text('Vivo Y21'), findsNothing);
  });

  testWidgets('every card is three rows and the same height, a very long '
      'price keeps its profit beside it', (tester) async {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SecondHandDevice phone(String id, num price, num paid) => SecondHandDevice(
      id: id,
      brand: 'Samsung',
      model: 'Galaxy A54',
      ram: '4GB',
      rom: '128GB',
      colour: 'Awesome Violet',
      batteryHealth: 60,
      purchasePrice: paid,
      askingPrice: price,
      purchasedAt: DateTime.now(),
    );
    final repo = InMemorySecondHandStore(
      seed: [phone('a', 18500, 14500), phone('b', 50000000, 5000000)],
    );
    addTearDown(repo.dispose);
    await pumpList(tester, repo);
    expect(tester.takeException(), isNull);
    double high(String id) => tester
        .getSize(
          find
              .ancestor(
                of: find.byKey(Key('stock-corner-$id')),
                matching: find.byType(InkWell),
              )
              .first,
        )
        .height;
    expect(high('a'), closeTo(high('b'), 1));
    final price = tester.getRect(find.text('₹5,00,00,000'));
    final profit = tester.getRect(find.text('+₹4,50,00,000'));
    expect(profit.left, greaterThan(price.right));
    expect(profit.center.dy, closeTo(price.center.dy, 4));
  });

  // Owner's pick C, 2026-12-21: phones with no selling price wait; a strip
  // on top says how many, Show lists only them, and they are not In stock.
  testWidgets('phones waiting for a price: a strip, Show, and not In stock', (
    tester,
  ) async {
    final repo = InMemorySecondHandStore(
      seed: const [
        SecondHandDevice(
          id: 'p',
          brand: 'Vivo',
          model: 'Y21',
          askingPrice: 9500,
        ),
        SecondHandDevice(id: 'w', brand: 'Realme', model: 'Narzo 50'),
      ],
    );
    addTearDown(repo.dispose);
    await pumpList(tester, repo);

    expect(find.text('1 phone waits for a price'), findsOneWidget);
    expect(tab('In stock 1'), findsOneWidget);
    expect(tab('All 2'), findsOneWidget);
    // Named on the strip, but no card of its own under In stock.
    expect(find.byKey(const Key('no-price-w')), findsNothing);

    await tester.tap(find.byKey(const Key('waiting-for-price')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('no-price-w')), findsOneWidget);
    expect(find.textContaining('Vivo'), findsNothing);
    expect(find.text('Show all'), findsOneWidget);

    await tapTab(tester, 'In stock 1');
    expect(find.textContaining('Vivo'), findsWidgets);
    expect(find.text('Show'), findsOneWidget);
  });

  testWidgets('R-116: a phone waiting for its price shows no profit, and '
      'the header profit is only over phones with a price', (tester) async {
    final repo = InMemorySecondHandStore(
      seed: const [
        SecondHandDevice(
          id: 'p',
          brand: 'Vivo',
          model: 'Y21',
          purchasePrice: 6000,
          askingPrice: 9000,
        ),
        SecondHandDevice(
          id: 'w',
          brand: 'Realme',
          model: 'Narzo 50',
          purchasePrice: 5000,
        ),
      ],
    );
    addTearDown(repo.dispose);
    await pumpList(tester, repo);

    // Paid for both; the profit is the priced phone's alone.
    expect(find.textContaining('+₹3,000', findRichText: true), findsWidgets);
    expect(find.textContaining('−₹2,000', findRichText: true), findsNothing);

    await tester.tap(find.byKey(const Key('waiting-for-price')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('no-price-w')), findsOneWidget);
    expect(find.byType(ProfitPill), findsNothing);
  });

  testWidgets('a phone slides to call or write: the seller while it is here, '
      'the buyer once sold', (tester) async {
    final opened = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          (call) async {
            if (call.method == 'launch') {
              opened.add((call.arguments as Map)['url'] as String);
            }
            return true;
          },
        );
    final seed = InMemorySecondHandStore();
    addTearDown(seed.dispose);
    final sold = seed.devices.firstWhere((d) => d.isSold);
    final here = seed.devices.firstWhere((d) => !d.isSold);
    final repo = InMemorySecondHandStore(
      seed: [
        here.copyWith(sellerName: 'Asha', sellerPhone: '9876543210'),
        sold.copyWith(
          sellerPhone: '9876500001',
          buyerName: 'Bala',
          buyerPhone: '9876500002',
        ),
      ],
    );
    addTearDown(repo.dispose);
    await pumpList(tester, repo);
    await tapTab(tester, 'All 2');
    Future<void> slide(String id, double dx) async {
      await tester.drag(find.byKey(ValueKey('swipe-$id')), Offset(dx, 0));
      await tester.pumpAndSettle();
    }

    await slide(here.id, 300);
    expect(opened.last, 'tel:9876543210');
    await slide(here.id, -300);
    expect(opened.last, contains('wa.me/919876543210'));
    expect(opened.last, contains('Asha'));
    await slide(sold.id, 300);
    expect(opened.last, 'tel:9876500002');
    expect(find.byType(SwipeGrip), findsNWidgets(2));
  });
}
