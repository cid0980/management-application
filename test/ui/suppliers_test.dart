// Suppliers: what was bought, what was paid, what is still owed — typed in
// here, or made by receiving stock with its cost.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/supplier_repository.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/products/stock_movement.dart';
import 'package:fm_shop/domain/service/raw_buy.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/settings/option_learning.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/suppliers/supplier_detail_screen.dart';
import 'package:fm_shop/ui/screens/suppliers/suppliers_screen.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:provider/provider.dart';

SupplierPurchase _bought(String id, String supplier, num amount, num paid) =>
    SupplierPurchase(
      id: id,
      supplier: supplier,
      amount: amount,
      boughtAt: DateTime(2026, 12, 1),
      invoiceNo: 'INV-$id',
      payments: [
        if (paid > 0)
          SupplierPayment(
            amount: paid,
            method: 'Cash',
            at: DateTime(2026, 12, 1),
          ),
      ],
    );

Future<InMemorySupplierStore> _pump(
  WidgetTester tester, {
  List<SupplierPurchase> seed = const [],
  InMemoryProductStore? products,
  InMemoryServiceStore? repairs,
  Map<String, String> phones = const {},
}) async {
  tester.view.physicalSize = const Size(600, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
  final store = InMemorySupplierStore(seed: seed);
  final settings = InMemorySettingsStore();
  await settings.append(
    const OptionAdditions(
      values: {
        OptionKind.suppliers: ['Kumar Traders'],
      },
    ),
  );
  for (final e in phones.entries) {
    await settings.setSupplierPhone(e.key, e.value);
  }
  for (final d in [auth, store, settings]) {
    addTearDown(d.dispose);
  }
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<SupplierRepository>.value(value: store),
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        if (repairs != null)
          ChangeNotifierProvider<ServiceRepository>.value(value: repairs),
        if (products != null)
          ChangeNotifierProvider<ProductRepository>.value(value: products),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SuppliersScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  test('paid now is dated with the purchase, not today (bug review 39)', () {
    final purchase = PurchaseDraft(
      supplier: 'Raj Traders',
      amount: 1000,
      paidNow: 400,
      method: 'Cash',
      invoiceNo: 'A1',
      boughtAt: DateTime(2026, 11, 20),
    ).toPurchase(id: 'p1');
    expect(purchase.boughtAt.day, 20);
    expect(purchase.payments.single.at.year, 2026);
    expect(purchase.payments.single.at.month, 11);
    expect(purchase.payments.single.at.day, 20);
  });

  test('a payment refused by the store is said in the shop\'s language '
      '(bug review 41)', () {
    final ta = lookupAppLocalizations(const Locale('ta'));
    final p = _bought('1', 'X', 1000, 400);
    expect(
      supplierRefusalText(ta, supplierPaymentProblem(p, 700)!),
      ta.rewardMoreThanDue('₹600'),
    );
    expect(
      supplierRefusalText(ta, supplierPaymentProblem(p, 0)!),
      ta.amountNeeded,
    );
    expect(supplierPaymentRefusal(p, 600), isNull);
  });

  testWidgets('a supplier shows the repairs whose raw material came from them, '
      'and nothing more is owed (owner, 2026-12-29)', (t) async {
    final repairs = InMemoryServiceStore(
      seed: [
        ServiceOrder(
          id: 'r1',
          orderNumber: 'SO-1',
          customerName: 'Ramesh K',
          customerPhone: '9876543210',
          brand: 'Samsung',
          model: 'Galaxy M14',
          rawMaterialCost: 450,
          rawMaterialFrom: const [
            RawBuy(supplier: 'Kumar Traders', amount: 300),
            RawBuy(supplier: 'Raj', amount: 150),
          ],
          receivedAt: DateTime(2026, 12, 2),
        ),
      ],
    );
    addTearDown(repairs.dispose);
    await _pump(t, repairs: repairs);
    await t.tap(find.byKey(const Key('supplier-open-Kumar Traders')));
    await t.pumpAndSettle();
    final card = find.byKey(const Key('supplier-raw'));
    expect(
      find.descendant(
        of: card,
        matching: find.text('SO-1 · Samsung Galaxy M14'),
      ),
      findsOneWidget,
    );
    expect(find.text('Total: ₹300'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('supplier-owed')),
        matching: find.text('₹0'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('says nothing is owed when there are no purchases', (t) async {
    await _pump(t);
    expect(find.byKey(const Key('suppliers-none')), findsOneWidget);
    expect(find.text('Nothing owed to suppliers'), findsOneWidget);
  });

  testWidgets('the total owed adds every supplier; each card has its numbers', (
    t,
  ) async {
    await _pump(
      t,
      seed: [
        _bought('1', 'Ritchie Mobiles', 1000, 400),
        _bought('2', 'Kumar Traders', 500, 0),
      ],
    );
    final total = find.byKey(const Key('suppliers-total'));
    expect(
      find.descendant(of: total, matching: find.textContaining('₹1,100')),
      findsOneWidget,
    );
    final ritchie = find.byKey(const Key('supplier-Ritchie Mobiles'));
    expect(
      find.descendant(of: ritchie, matching: find.text('₹600')),
      findsOneWidget,
    );
    // Its one part-paid purchase says what is left, beside its Pay.
    expect(
      find.descendant(
        of: ritchie,
        matching: find.textContaining('₹1,000 · Owed ₹600'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('purchase-pay-1')), findsOneWidget);
    expect(find.byKey(const Key('supplier-Kumar Traders')), findsOneWidget);
  });

  testWidgets('New purchase and Add supplier stand side by side over the '
      'suppliers, and stay while searching (owner, 30 Dec)', (t) async {
    await _pump(
      t,
      seed: [
        _bought('1', 'Ritchie Mobiles', 1000, 400),
        _bought('2', 'Kumar Traders', 500, 0),
      ],
    );
    final buy = find.byKey(const Key('suppliers-new'));
    final add = find.byKey(const Key('suppliers-add'));
    expect(t.getTopLeft(buy).dy, t.getTopLeft(add).dy);
    expect(
      t.getBottomLeft(add).dy,
      lessThan(
        t.getTopLeft(find.byKey(const Key('supplier-Ritchie Mobiles'))).dy,
      ),
    );
    // Typing puts the big figure away, and the box keeps its words.
    await t.enterText(find.byKey(const Key('supplier-search')), 'kumar');
    await t.pumpAndSettle();
    expect(find.byKey(const Key('suppliers-total')), findsNothing);
    expect(find.byKey(const Key('supplier-Ritchie Mobiles')), findsNothing);
    expect(find.byKey(const Key('supplier-Kumar Traders')), findsOneWidget);
    expect(find.text('kumar'), findsOneWidget);
    expect(buy, findsOneWidget);
    expect(add, findsOneWidget);
    await t.tap(find.byKey(const Key('search-clear')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('suppliers-total')), findsOneWidget);
  });

  testWidgets('Pay beside a purchase opens it, with its Pay', (t) async {
    await _pump(t, seed: [_bought('1', 'Ritchie Mobiles', 1000, 400)]);
    await t.tap(find.byKey(const Key('purchase-pay-1')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('purchase-pay')), findsOneWidget);
  });

  testWidgets('a new purchase with part paid now is owed the rest', (t) async {
    final store = await _pump(t);
    await t.tap(find.byKey(const Key('suppliers-new')));
    await t.pumpAndSettle();

    // Nothing filled: the sheet says what is missing and goes nowhere.
    await t.tap(find.byKey(const Key('purchase-next')));
    await t.pumpAndSettle();
    expect(store.purchases, isEmpty);
    expect(find.byKey(const Key('purchase-amount')), findsOneWidget);

    await t.tap(
      find.byKey(const Key('option-purchase-supplier-Kumar Traders')),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('purchase-amount')), '2000');
    await t.enterText(find.byKey(const Key('purchase-invoice')), 'KT-77');
    await t.tap(find.byKey(const Key('purchase-next')));
    await t.pumpAndSettle();
    // Step 2 (owner, 2026-12-24): what was paid is tapped, never assumed.
    await t.tap(find.byKey(const Key('purchase-save')));
    await t.pumpAndSettle();
    expect(store.purchases, isEmpty);
    expect(find.text('Pick how much was paid now'), findsOneWidget);
    await t.tap(find.byKey(const Key('purchase-paid-part')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('purchase-paid')), '500');
    await t.tap(find.byKey(const Key('purchase-save')));
    await t.pumpAndSettle();
    expect(store.purchases, isEmpty);
    expect(find.text('Pick how it was paid'), findsOneWidget);
    await t.tap(find.byKey(const Key('purchase-method-UPI')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('purchase-save')));
    await t.pumpAndSettle();

    final p = store.purchases.single;
    expect(p.supplier, 'Kumar Traders');
    expect(p.amount, 2000);
    expect(p.paid, 500);
    expect(p.due, 1500);
    expect(p.invoiceNo, 'KT-77');
    expect(p.payments.single.method, 'UPI');
    expect(find.byKey(const Key('supplier-Kumar Traders')), findsOneWidget);
  });

  testWidgets('Back on a new purchase with something typed asks first, and '
      'closes at once when nothing is (bug review 40)', (t) async {
    final store = await _pump(t);
    await t.tap(find.byKey(const Key('suppliers-new')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('purchase-amount')), '2000');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    // Asked, and keeping on keeps what was typed.
    expect(find.byKey(const Key('discard-confirm')), findsOneWidget);
    await t.tap(find.text('Keep editing'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('purchase-amount')), findsOneWidget);
    expect(find.text('2000'), findsOneWidget);

    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('discard-confirm')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('purchase-amount')), findsNothing);
    expect(store.purchases, isEmpty);

    // Nothing typed: Back just closes.
    await t.tap(find.byKey(const Key('suppliers-new')));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byKey(const Key('purchase-amount')), findsNothing);
  });

  testWidgets('paying more than was bought now is refused on the sheet', (
    t,
  ) async {
    final store = await _pump(t);
    await t.tap(find.byKey(const Key('suppliers-new')));
    await t.pumpAndSettle();
    await t.tap(
      find.byKey(const Key('option-purchase-supplier-Kumar Traders')),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('purchase-amount')), '1000');
    await t.tap(find.byKey(const Key('purchase-next')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('purchase-paid-part')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('purchase-paid')), '1500');
    await t.tap(find.byKey(const Key('purchase-method-Cash')));
    await t.tap(find.byKey(const Key('purchase-save')));
    await t.pumpAndSettle();
    expect(store.purchases, isEmpty);
    expect(find.byKey(const Key('purchase-save')), findsOneWidget);
  });

  testWidgets('paying off what is left settles the purchase', (t) async {
    final store = await _pump(
      t,
      seed: [_bought('1', 'Ritchie Mobiles', 1000, 400)],
    );
    await t.tap(find.byKey(const Key('purchase-1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('purchase-pay')));
    await t.pumpAndSettle();
    // Empty, with the whole of what is left one tap away (owner,
    // 2026-12-24).
    final field = t.widget<TextField>(find.byKey(const Key('pay-amount')));
    expect(field.controller!.text, '');
    await t.tap(find.byKey(const Key('pay-fill')));
    await t.pumpAndSettle();
    expect(field.controller!.text, '600');
    await t.tap(find.byKey(const Key('pay-method-UPI')));
    await t.tap(find.byKey(const Key('pay-save')));
    await t.pumpAndSettle();
    expect(store.byId('1')!.settled, isTrue);
    expect(store.byId('1')!.payments.last.method, 'UPI');
    expect(find.text('Nothing owed to suppliers'), findsOneWidget);
  });

  testWidgets('a payment split in cash and UPI is two payments, and the rest '
      'stays owed (change A)', (t) async {
    final store = await _pump(
      t,
      seed: [_bought('1', 'Ritchie Mobiles', 1000, 400)],
    );
    await t.tap(find.byKey(const Key('purchase-1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('purchase-pay')));
    await t.pumpAndSettle();
    final split = find.byKey(const Key('pay-method-Split'));
    await t.ensureVisible(split);
    await t.tap(split);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('pay-amount')), findsNothing);
    await t.enterText(find.byKey(const Key('pay-split-Cash')), '200');
    await t.enterText(find.byKey(const Key('pay-split-UPI')), '100');
    await t.pumpAndSettle();
    expect(find.text('₹300 is still to pay.'), findsOneWidget);
    await t.tap(find.byKey(const Key('pay-save')));
    await t.pumpAndSettle();
    final p = store.byId('1')!;
    expect(p.due, 300);
    expect(
      [for (final x in p.payments) '${x.method} ${x.amount}'],
      ['Cash 400', 'Cash 200', 'UPI 100'],
    );
  });

  testWidgets('a payment bigger than what is owed is refused', (t) async {
    final store = await _pump(
      t,
      seed: [_bought('1', 'Ritchie Mobiles', 1000, 400)],
    );
    await t.tap(find.byKey(const Key('purchase-1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('purchase-pay')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('pay-amount')), '700');
    await t.tap(find.byKey(const Key('pay-save')));
    await t.pumpAndSettle();
    expect(store.byId('1')!.due, 600);
    expect(find.byKey(const Key('pay-save')), findsOneWidget);
  });

  group('paid for what', () {
    /// Next, then "Nothing" paid now, then Save (owner, 2026-12-24).
    Future<void> nothingPaid(WidgetTester t) async {
      await t.tap(find.byKey(const Key('purchase-next')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('purchase-paid-none')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('purchase-save')));
      await t.pumpAndSettle();
    }

    Future<void> openAndPickSupplier(WidgetTester t) async {
      await t.tap(find.byKey(const Key('suppliers-new')));
      await t.pumpAndSettle();
      await t.tap(
        find.byKey(const Key('option-purchase-supplier-Kumar Traders')),
      );
      await t.pumpAndSettle();
    }

    testWidgets('an existing product: what was bought goes into its stock', (
      t,
    ) async {
      final products = InMemoryProductStore(
        seed: const [
          Product(
            id: 'p1',
            name: 'Tempered glass',
            brand: 'Gorilla',
            sellingPrice: 99,
          ),
        ],
      );
      addTearDown(products.dispose);
      final store = await _pump(t, products: products);
      await openAndPickSupplier(t);

      await t.tap(
        find.byKey(const Key('option-purchase-product-Gorilla Tempered glass')),
      );
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('purchase-quantity')), '25');
      await t.enterText(find.byKey(const Key('purchase-amount')), '1250');
      await nothingPaid(t);

      final p = store.purchases.single;
      expect(p.productName, 'Gorilla Tempered glass × 25');
      expect(p.amount, 1250);
      final glass = products.byId('p1')!;
      expect(glass.stockCount, 25);
      final move = products.history('p1').single;
      expect(move.kind, StockMoveKind.received);
      expect(move.quantity, 25);
      expect(move.reason, contains('Kumar Traders'));
    });

    testWidgets('a new product is made, priced, and stocked', (t) async {
      final products = InMemoryProductStore(seed: const []);
      addTearDown(products.dispose);
      final store = await _pump(t, products: products);
      await openAndPickSupplier(t);

      // Nothing in the row yet but "+ New".
      await t.tap(find.byKey(const Key('new-purchase-product')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('new-value')), 'Type-C cable');
      await t.tap(find.byKey(const Key('new-value-save')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('purchase-product-picked')), findsOneWidget);

      // A new product needs its quantity and its selling price.
      await t.enterText(find.byKey(const Key('purchase-amount')), '600');
      await t.tap(find.byKey(const Key('purchase-next')));
      await t.pumpAndSettle();
      expect(store.purchases, isEmpty);
      expect(find.text('Enter how many were bought (1 or more)'), findsOne);
      expect(find.text('A new product needs its selling price'), findsOne);

      await t.enterText(find.byKey(const Key('purchase-quantity')), '10');
      await t.enterText(find.byKey(const Key('purchase-selling')), '120');
      await nothingPaid(t);

      expect(store.purchases.single.productName, 'Type-C cable × 10');
      final made = products.products.single;
      expect(made.name, 'Type-C cable');
      expect(made.sellingPrice, 120);
      expect(made.costPrice, 60);
      expect(made.supplier, 'Kumar Traders');
      expect(made.stockCount, 10);
    });

    testWidgets('no product picked: the purchase is just money, no stock', (
      t,
    ) async {
      final products = InMemoryProductStore(
        seed: const [Product(id: 'p1', name: 'Charger', sellingPrice: 300)],
      );
      addTearDown(products.dispose);
      final store = await _pump(t, products: products);
      await openAndPickSupplier(t);
      await t.enterText(find.byKey(const Key('purchase-amount')), '900');
      await nothingPaid(t);
      expect(store.purchases.single.productName, '');
      expect(products.byId('p1')!.stockCount, 0);
    });
  });

  group("a supplier's own page", () {
    testWidgets(
      'the name opens it: what is owed, the numbers, every purchase',
      (t) async {
        await _pump(
          t,
          seed: [
            _bought('1', 'Ritchie Mobiles', 1000, 400),
            _bought('2', 'Ritchie Mobiles', 500, 500),
            _bought('3', 'Kumar Traders', 300, 0),
          ],
        );
        await t.tap(find.byKey(const Key('supplier-open-Ritchie Mobiles')));
        await t.pumpAndSettle();
        final summary = find.byKey(const Key('supplier-summary'));
        expect(
          find.descendant(of: summary, matching: find.text('Ritchie Mobiles')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('supplier-owed')),
            matching: find.text('₹600'),
          ),
          findsOneWidget,
        );
        final numbers = find.byKey(const Key('supplier-numbers'));
        for (final v in ['₹1,500', '₹900', '₹600']) {
          expect(
            find.descendant(of: numbers, matching: find.text(v)),
            findsOneWidget,
          );
        }
        // Only this supplier's purchases; no number saved, so no call buttons.
        expect(find.byKey(const Key('purchase-1')), findsOneWidget);
        expect(find.byKey(const Key('purchase-2')), findsOneWidget);
        expect(find.byKey(const Key('purchase-3')), findsNothing);
        expect(find.byKey(const Key('contact-call')), findsNothing);
      },
    );

    testWidgets('a purchase opens to pay, as on the list', (t) async {
      await _pump(t, seed: [_bought('1', 'Ritchie Mobiles', 1000, 400)]);
      await t.tap(find.byKey(const Key('supplier-open-Ritchie Mobiles')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('purchase-1')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('purchase-pay')), findsOneWidget);
    });

    testWidgets('a saved number gives call and WhatsApp buttons', (t) async {
      await _pump(
        t,
        seed: [_bought('1', 'Kumar Traders', 1000, 0)],
        phones: {'Kumar Traders': '9876543210'},
      );
      await t.tap(find.byKey(const Key('supplier-open-Kumar Traders')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('contact-call')), findsOneWidget);
      expect(find.byKey(const Key('contact-whatsapp')), findsOneWidget);
    });

    testWidgets('New purchase there is already for this supplier', (t) async {
      await _pump(t, seed: [_bought('1', 'Kumar Traders', 1000, 0)]);
      await t.tap(find.byKey(const Key('supplier-open-Kumar Traders')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('supplier-new-purchase')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('purchase-amount')), findsOneWidget);
      expect(find.text('Kumar Traders'), findsWidgets);
    });

    testWidgets('fits a narrow phone in Tamil and Hindi', (t) async {
      for (final lang in ['ta', 'hi']) {
        t.view.physicalSize = const Size(360, 780);
        t.view.devicePixelRatio = 1.0;
        addTearDown(t.view.reset);
        final store = InMemorySupplierStore(
          seed: [_bought('1', 'Sri Lakshmi Mobile Accessories', 125000, 400)],
        );
        final settings = InMemorySettingsStore();
        await settings.setSupplierPhone(
          'Sri Lakshmi Mobile Accessories',
          '9876543210',
        );
        addTearDown(store.dispose);
        addTearDown(settings.dispose);
        await t.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<SupplierRepository>.value(value: store),
              ChangeNotifierProvider<SettingsRepository>.value(value: settings),
            ],
            child: MaterialApp(
              key: ValueKey(lang),
              theme: AppTheme.light(),
              locale: Locale(lang),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const SupplierDetailScreen(
                name: 'Sri Lakshmi Mobile Accessories',
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: lang);
        expect(find.byKey(const Key('supplier-summary')), findsOneWidget);
      }
    });
  });

  // Flow review #28: phones bought from a supplier in Buy phone, still owed,
  // show on the supplier's page with Pay seller, and count in what is owed.
  testWidgets('phones still owed to a supplier show on their page', (t) async {
    t.view.physicalSize = const Size(480, 2400);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    final store = InMemorySupplierStore(
      seed: [_bought('1', 'Kumar Traders', 1000, 0)],
    );
    final phones = InMemorySecondHandStore(
      seed: [
        SecondHandDevice(
          id: 'from-them',
          brand: 'Vivo',
          model: 'Y21',
          supplier: 'kumar  traders',
          purchasePrice: 6000,
          sellerPayments: [
            SellerPayment(amount: 2000, method: 'Cash', at: DateTime(2026, 12)),
          ],
          purchasedAt: DateTime(2026, 12),
        ),
        const SecondHandDevice(
          id: 'someone-else',
          brand: 'Oppo',
          model: 'A17',
          supplier: 'Other Traders',
          purchasePrice: 5000,
          sellerPayments: [],
        ),
      ],
    );
    addTearDown(store.dispose);
    addTearDown(phones.dispose);
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SupplierRepository>.value(value: store),
          ChangeNotifierProvider<SecondHandRepository>.value(value: phones),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const SupplierDetailScreen(name: 'Kumar Traders'),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('supplier-phones')), findsOneWidget);
    expect(find.byKey(const Key('owed-phone-from-them')), findsOneWidget);
    expect(find.byKey(const Key('owed-pay-from-them')), findsOneWidget);
    expect(find.byKey(const Key('owed-phone-someone-else')), findsNothing);
    expect(find.byKey(const Key('supplier-phones-part')), findsOneWidget);

    // The Suppliers list says the same (R-141): both what is owed on the
    // bill and on the phone, and the one who only ever sold a phone.
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SupplierRepository>.value(value: store),
          ChangeNotifierProvider<SecondHandRepository>.value(value: phones),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const SuppliersScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
    final total = find.byKey(const Key('suppliers-total'));
    Finder within(Finder box, String words) =>
        find.descendant(of: box, matching: find.text(words));
    expect(within(total, '₹10,000'), findsOneWidget);
    expect(within(total, 'You owe suppliers · 2 to pay'), findsOneWidget);
    expect(within(total, '₹9,000 of it is for phones'), findsOneWidget);
    final kumar = find.byKey(const Key('supplier-Kumar Traders'));
    expect(within(kumar, '₹5,000'), findsOneWidget);
    expect(within(kumar, '₹4,000 of it is for phones'), findsOneWidget);
    expect(find.byKey(const Key('supplier-Other Traders')), findsOneWidget);
  });
}
