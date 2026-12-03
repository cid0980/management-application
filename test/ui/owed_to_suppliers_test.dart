// Home shows what the shop still owes suppliers; paying it off clears the card.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/enquiry_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/supplier_repository.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/dashboard/dashboard_screen.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:provider/provider.dart';

SupplierPurchase _owing() => SupplierPurchase(
  id: 'sp-1',
  supplier: 'Ritchie Mobiles',
  amount: 5000,
  boughtAt: DateTime(2026, 11, 20),
  payments: [
    SupplierPayment(amount: 3000, method: 'Cash', at: DateTime(2026, 11, 20)),
  ],
);

Future<InMemorySupplierStore> _pumpHome(
  WidgetTester tester, {
  required List<SupplierPurchase> purchases,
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
  final stock = InMemorySecondHandStore(seed: const []);
  final suppliers = InMemorySupplierStore(seed: purchases);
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
    suppliers,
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
        ChangeNotifierProvider<SupplierRepository>.value(value: suppliers),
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
  return suppliers;
}

void main() {
  testWidgets('Home shows the total owed to suppliers and how many', (t) async {
    await _pumpHome(t, purchases: [_owing()]);
    final card = find.byKey(const Key('home-owed-suppliers'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.text('₹2,000')),
      findsOneWidget,
    );
  });

  testWidgets('nothing owed: no card; staff never see it', (t) async {
    await _pumpHome(t, purchases: const []);
    expect(find.byKey(const Key('home-owed-suppliers')), findsNothing);
    await _pumpHome(t, purchases: [_owing()], admin: false);
    expect(find.byKey(const Key('home-owed-suppliers')), findsNothing);
  });

  testWidgets('paying the rest makes the card go', (t) async {
    final store = await _pumpHome(t, purchases: [_owing()]);
    expect(find.byKey(const Key('home-owed-suppliers')), findsOneWidget);
    await store.pay(
      'sp-1',
      SupplierPayment(amount: 2000, method: 'UPI', at: DateTime(2026, 12, 3)),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('home-owed-suppliers')), findsNothing);
  });
}
