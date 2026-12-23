// Pictures of the assistant button and its sheets, for the owner to look
// at. Writes PNGs to build/shots/ (not a test of behaviour).
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/enquiry_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/supplier_repository.dart';
import 'package:fm_shop/domain/enquiries/enquiry.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/dashboard/dashboard_screen.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:fm_shop/ui/widgets/assistant/assistant_bubble.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _fonts() async {
  final manifest =
      json.decode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final f in manifest) {
    final loader = FontLoader((f as Map)['family'] as String);
    for (final a in f['fonts'] as List) {
      loader.addFont(rootBundle.load((a as Map)['asset'] as String));
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_fonts);
  setUp(() {
    AssistantBubble.enabled = true;
    AssistantBubble.peek = true;
    AssistantBubble.resetPeek();
    SharedPreferences.setMockInitialValues({});
  });

  final now = DateTime.now();
  DateTime ago(int hours) => now.subtract(Duration(hours: hours));

  final orders = [
    ServiceOrder(
      id: 'r1',
      orderNumber: 'RO-101',
      customerId: 'c-ravi',
      customerName: 'Ravi',
      customerPhone: '9876543210',
      brand: 'Redmi',
      model: 'Note 12',
      status: 'Ready',
      completedAt: ago(3),
      receivedAt: ago(30),
    ),
    ServiceOrder(
      id: 'r2',
      orderNumber: 'RO-102',
      customerId: 'c-priya',
      customerName: 'Priya',
      customerPhone: '9876500001',
      brand: 'Apple',
      model: 'iPhone 11',
      status: 'In Progress',
      expectedCompletionAt: ago(50),
      receivedAt: ago(100),
    ),
    ServiceOrder(
      id: 'r3',
      orderNumber: 'RO-090',
      customerId: 'c-ravi',
      customerName: 'Ravi',
      customerPhone: '9876543210',
      brand: 'Vivo',
      model: 'Y20',
      status: 'Completed',
      finalPrice: 1200,
      creditLeft: 1200,
      completedAt: ago(24 * 4),
      receivedAt: ago(24 * 6),
    ),
  ];
  final stock = [
    SecondHandDevice(
      id: 'a14',
      brand: 'Samsung',
      model: 'Galaxy A14',
      status: kAvailable,
      purchasePrice: 25000,
      askingPrice: 30000,
      sellerName: 'Kumar',
      sellerPhone: '9876511111',
      purchasedAt: ago(5),
      sellerPayments: [
        SellerPayment(amount: 15000, method: 'Cash', at: ago(5)),
      ],
    ),
  ];
  final enquiries = [
    Enquiry(
      id: 'e1',
      customerName: 'Suresh',
      customerPhone: '9876522222',
      brand: 'Samsung',
      model: 'Galaxy A54',
      followUpAt: ago(1),
    ),
  ];
  final purchases = [
    SupplierPurchase(
      id: 'sp1',
      supplier: 'Sri Mobiles',
      amount: 8000,
      boughtAt: ago(24 * 3),
    ),
  ];

  Future<void> shot(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('shot')),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 880);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final auth = AuthState();
    await auth.signInLocally(email: 'cid@shop.com', role: Role.admin);
    final customers = InMemoryCustomerStore(seed: const []);
    final products = InMemoryProductStore(seed: const []);
    final phones = InMemorySecondHandStore(seed: stock);
    final sales = InMemorySalesStore(
      seed: const [],
      stock: phones,
      products: products,
      customers: customers,
    );
    await tester.pumpWidget(
      RepaintBoundary(
        key: const Key('shot'),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthState>.value(value: auth),
            ChangeNotifierProvider<CustomerRepository>.value(value: customers),
            ChangeNotifierProvider<ProductRepository>.value(value: products),
            ChangeNotifierProvider<SecondHandRepository>.value(value: phones),
            ChangeNotifierProvider<ServiceRepository>.value(
              value: InMemoryServiceStore(seed: orders),
            ),
            ChangeNotifierProvider<SalesRepository>.value(value: sales),
            ChangeNotifierProvider<EnquiryRepository>.value(
              value: InMemoryEnquiryStore(seed: enquiries),
            ),
            ChangeNotifierProvider<SupplierRepository>.value(
              value: InMemorySupplierStore(seed: purchases),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: GreenWhitePage.theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Stack(
              fit: StackFit.expand,
              children: [
                Scaffold(body: DashboardScreen()),
                Positioned.fill(
                  child: AssistantBubble(barRoom: 24, plusRoom: 68),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    // The line above the button shows for 5 seconds after the app opens:
    // take its picture then, before Home's own animations run out the clock.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shot(tester, 'new-1-button-and-line');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  testWidgets('the button, the messages, a person', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('assistant-bubble')));
    await tester.pumpAndSettle();
    await shot(tester, 'new-2-todays-messages');
    await tester.drag(
      find.byKey(const Key('assistant-sheet')),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await shot(tester, 'new-3-messages-lower');
    await tester.drag(
      find.byKey(const Key('assistant-sheet')),
      const Offset(0, 900),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('assistant-tap-ready-r1-customer')),
    );
    await tester.pumpAndSettle();
    await shot(tester, 'new-4-person-inside-sheet');
    await tester.tap(find.byKey(const Key('assistant-person-back')));
    await tester.pumpAndSettle();
    final g = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('assistant-msg-ready-r1'))),
    );
    await g.moveBy(const Offset(-20, 0));
    await tester.pump();
    await g.moveBy(const Offset(-140, 0));
    await tester.pump(const Duration(milliseconds: 50));
    await shot(tester, 'new-5-swipe-to-hide');
    await g.up();
    await tester.pumpAndSettle();
  });
}
