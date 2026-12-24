// Home shows what the shop still owes sellers for part-paid phones, and the
// list behind it opens each phone.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/enquiry_repository.dart';
import 'package:fm_shop/data/offline_write.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/dashboard/dashboard_screen.dart';
import 'package:fm_shop/ui/screens/second_hand/owed_to_sellers_screen.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:fm_shop/ui/widgets/contact_buttons.dart';

SecondHandDevice _owing() => SecondHandDevice(
  id: 'sh-1',
  brand: 'Honor',
  model: 'Hot 30',
  purchasePrice: 6000,
  sellerName: 'Ramesh Kumar',
  sellerPhone: '9876543210',
  purchasedAt: DateTime(2026, 11, 20),
  sellerPayments: const [SellerPayment(amount: 4000, method: 'Cash')],
);

Future<InMemorySecondHandStore> _pumpHome(
  WidgetTester tester, {
  required List<SecondHandDevice> phones,
  bool admin = true,
}) async {
  tester.view.physicalSize = const Size(600, 2800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(
    email: 'o@shop.com',
    role: admin ? Role.admin : Role.staff,
  );
  final customers = InMemoryCustomerStore(seed: const []);
  final service = InMemoryServiceStore(seed: const []);
  final products = InMemoryProductStore(seed: const []);
  final stock = InMemorySecondHandStore(seed: phones);
  final sales = InMemorySalesStore(
    seed: const [],
    stock: stock,
    products: products,
    customers: customers,
  );
  final enquiries = InMemoryEnquiryStore(seed: const []);
  for (final d in [
    auth,
    customers,
    service,
    products,
    stock,
    sales,
    enquiries,
  ]) {
    addTearDown(d.dispose);
  }
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<ServiceRepository>.value(value: service),
        ChangeNotifierProvider<ProductRepository>.value(value: products),
        ChangeNotifierProvider<SecondHandRepository>.value(value: stock),
        ChangeNotifierProvider<SalesRepository>.value(value: sales),
        ChangeNotifierProvider<EnquiryRepository>.value(value: enquiries),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: DashboardScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return stock;
}

/// A store whose seller payments need internet, as a payment that clears
/// what is owed does when the phone is offline.
class _NoInternetStore extends InMemorySecondHandStore {
  _NoInternetStore({super.seed});

  @override
  Future<SecondHandDevice> addSellerPayment(String id, SellerPayment payment) =>
      Future.error(const NeedsInternet(kNeedsInternetClosingPayment));
}

Future<void> _pumpList(
  WidgetTester tester,
  InMemorySecondHandStore stock,
) async {
  tester.view.physicalSize = const Size(600, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  addTearDown(stock.dispose);
  await tester.pumpWidget(
    ChangeNotifierProvider<SecondHandRepository>.value(
      value: stock,
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: OwedToSellersScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Home shows the total owed and how many sellers', (tester) async {
    await _pumpHome(tester, phones: [_owing()]);
    final card = find.byKey(const Key('home-owed-sellers'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.text('Owed to sellers')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('₹2,000')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('1 to pay')),
      findsOneWidget,
    );
  });

  testWidgets('nothing owed: no card; staff never see it', (tester) async {
    await _pumpHome(tester, phones: const []);
    expect(find.byKey(const Key('home-owed-sellers')), findsNothing);
    await _pumpHome(tester, phones: [_owing()], admin: false);
    expect(find.byKey(const Key('home-owed-sellers')), findsNothing);
  });

  testWidgets('paying the rest makes the card go', (tester) async {
    final stock = await _pumpHome(tester, phones: [_owing()]);
    expect(find.byKey(const Key('home-owed-sellers')), findsOneWidget);
    await stock.save(
      _owing().copyWith(
        sellerPayments: const [
          SellerPayment(amount: 4000, method: 'Cash'),
          SellerPayment(amount: 2000, method: 'UPI'),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-owed-sellers')), findsNothing);
  });

  testWidgets('the list names the seller and opens the phone', (tester) async {
    tester.view.physicalSize = const Size(600, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final stock = InMemorySecondHandStore(seed: [_owing()]);
    addTearDown(stock.dispose);
    final opened = <String>[];
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: OwedToSellersScreen()),
        ),
        GoRoute(
          path: '/inventory/second-hand/:id',
          builder: (_, s) {
            opened.add(s.pathParameters['id']!);
            return const Scaffold(body: Text('phone page'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ChangeNotifierProvider<SecondHandRepository>.value(
        value: stock,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ramesh Kumar'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('owed-sellers-total')),
        matching: find.text('₹2,000'),
      ),
      findsOneWidget,
    );
    expect(find.text('Still to pay to 1 seller'), findsOneWidget);
    await tester.tap(find.byKey(const Key('owed-phone-sh-1')));
    await tester.pumpAndSettle();
    expect(opened, ['sh-1']);
  });

  testWidgets('nothing owed: the list says so', (tester) async {
    final stock = InMemorySecondHandStore(seed: const []);
    addTearDown(stock.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider<SecondHandRepository>.value(
        value: stock,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: OwedToSellersScreen()),
        ),
      ),
    );
    expect(find.byKey(const Key('owed-sellers-none')), findsOneWidget);
  });

  testWidgets('Pay on a phone in the list records a payment there', (
    tester,
  ) async {
    final stock = InMemorySecondHandStore(seed: [_owing()]);
    await _pumpList(tester, stock);
    await tester.tap(find.byKey(const Key('owed-pay-sh-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pay-seller-amount')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('pay-seller-amount')), '500');
    // How it was paid is tapped (owner, 2026-12-24).
    await tester.tap(find.byKey(const Key('pay-seller-method-Cash')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pay-seller-save')));
    await tester.pumpAndSettle();
    expect(stock.byId('sh-1')!.owedToSeller, 1500);
    expect(find.text('Paid to the seller'), findsOneWidget);
  });

  testWidgets('without internet, paying off the seller says why', (
    tester,
  ) async {
    final stock = _NoInternetStore(seed: [_owing()]);
    await _pumpList(tester, stock);
    await tester.tap(find.byKey(const Key('owed-pay-sh-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pay-seller-fill')));
    await tester.tap(find.byKey(const Key('pay-seller-method-Cash')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pay-seller-save')));
    await tester.pumpAndSettle();
    expect(find.text(kNeedsInternetClosingPayment), findsOneWidget);
    expect(stock.byId('sh-1')!.owedToSeller, 2000);
  });

  testWidgets(
    'a seller with a number slides to call; without, it stays still',
    (tester) async {
      await _pumpList(tester, InMemorySecondHandStore(seed: [_owing()]));
      SwipeCard card() => tester.widget<SwipeCard>(find.byType(SwipeCard));
      expect(card().right!.label, 'Call');
      // Only Call was ever here: nothing on the other side.
      expect(card().left, isNull);
      expect(find.byType(SwipeGrip), findsOneWidget);
      await _pumpList(
        tester,
        InMemorySecondHandStore(seed: [_owing().copyWith(sellerPhone: '')]),
      );
      expect(card().right, isNull);
      expect(find.byType(SwipeGrip), findsNothing);
    },
  );
}
