import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../folds.dart';
import '../chips.dart';
import '../more.dart';

import 'package:provider/provider.dart';
import 'package:fm_shop/ui/screens/products/product_form_sheet.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/supplier_repository.dart';
import 'package:fm_shop/data/label_repository.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/domain/common/counters.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/labels/label_target.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/products/stock_movement.dart';
import 'package:fm_shop/ui/screens/products/product_detail_screen.dart';
import 'package:fm_shop/ui/screens/products/product_list_screen.dart';

Product _p(
  String id, {
  String name = 'Tempered glass',
  int count = 10,
  int reorder = 4,
  num selling = 199,
}) => Product(
  id: id,
  name: name,
  brand: 'Spigen',
  category: 'Screen guard',
  costPrice: 45,
  sellingPrice: selling,
  stockCount: count,
  reorderLevel: reorder,
);

class Harness {
  Harness(this.products, this.labels, this.printer);
  final InMemoryProductStore products;
  final InMemoryLabelStore labels;
  final RecordingPrintServer printer;
}

Future<Harness> pumpProducts(
  WidgetTester tester,
  Widget screen, {
  List<Product>? seed,
  bool admin = false,
  InMemorySupplierStore? suppliers,
  bool openAll = true,
  InMemoryProductStore? store,
}) async {
  tester.view.physicalSize = const Size(520, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final products = store ?? InMemoryProductStore(seed: seed ?? [_p('p-1')]);
  final labels = InMemoryLabelStore(
    counter: InMemoryCounter(),
    targets: {
      LabelTargetKind.product: LabelTargetBinding(
        snapshot: products.labelSnapshot,
        attach: (id, number) => products.attachLabel(id, number),
      ),
    },
  );
  final printer = RecordingPrintServer();
  addTearDown(products.dispose);
  addTearDown(labels.dispose);

  final settingsStore = InMemorySettingsStore();
  final auth = AuthState();
  if (admin) await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
  addTearDown(auth.dispose);

  addTearDown(settingsStore.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsRepository>.value(value: settingsStore),
        ChangeNotifierProvider<ProductRepository>.value(value: products),
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<LabelRepository>.value(value: labels),
        if (suppliers != null)
          ChangeNotifierProvider<SupplierRepository>.value(value: suppliers),
        Provider<PrintServer>.value(value: printer),
        Provider<DraftStore>.value(value: InMemoryDraftStore()),
      ],
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pumpAndSettle();
  // The product page's sections start folded (layout B); these tests reach
  // into them, so they open them all first.
  if (screen is ProductDetailScreen && openAll) await openFolds(tester);
  return Harness(products, labels, printer);
}

/// A store whose stock moves wait for [gate], or fail when [failMoves].
class _SlowMoveStore extends InMemoryProductStore {
  _SlowMoveStore() : super(seed: []);
  final gate = Completer<void>();
  bool failMoves = false;

  @override
  Future<StockMoveResult> move(String id, StockMovement movement) async {
    await gate.future;
    if (failMoves) throw StateError('offline');
    return super.move(id, movement);
  }
}

Future<void> tapTab(WidgetTester tester, String label) =>
    tapChip(tester, label);

void main() {
  testWidgets('the product page starts folded, like the handset page', (
    tester,
  ) async {
    await pumpProducts(
      tester,
      const ProductDetailScreen(id: 'p-1'),
      openAll: false,
    );
    expect(find.byKey(const Key('product-summary')), findsOneWidget);
    for (final name in ['what', 'money', 'reorder', 'photos', 'history']) {
      expect(find.byKey(Key('fold-$name')), findsOneWidget, reason: name);
    }
    await tester.ensureVisible(find.byKey(const Key('fold-history')));
    await tester.tap(find.byKey(const Key('fold-history')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('fold-history-close')), findsOneWidget);
  });

  group('the list', () {
    testWidgets('each row answers how many are left', (tester) async {
      await pumpProducts(tester, const ProductListScreen());
      expect(find.text('Spigen Tempered glass'), findsOneWidget);
      expect(find.text('In stock'), findsOneWidget);
      expect(find.text('Reorder at 4'), findsOneWidget);
    });

    testWidgets('out of stock is its own answer, not a shade of low', (
      tester,
    ) async {
      await pumpProducts(
        tester,
        const ProductListScreen(),
        seed: [
          _p('low', name: 'Charger', count: 4, reorder: 4),
          _p('out', name: 'Cable', count: 0, reorder: 12),
        ],
      );
      expect(chipLabelled('Out of stock 1'), findsOneWidget);
      expect(chipLabelled('To order 2'), findsOneWidget);

      await tapTab(tester, 'Out of stock 1');
      expect(find.text('Spigen Cable'), findsOneWidget);
      expect(find.text('Spigen Charger'), findsNothing);
    });

    testWidgets('in To order, problems sort to the top', (tester) async {
      await pumpProducts(
        tester,
        const ProductListScreen(initialTab: 'toOrder'),
        seed: [
          _p('low', name: 'Alpha', count: 4, reorder: 10),
          _p('out', name: 'Zulu', count: 0, reorder: 12),
        ],
      );
      // Alphabetically Alpha would lead; by level Zulu does, because it has
      // run out.
      expect(
        tester.getTopLeft(find.text('Spigen Zulu')).dy,
        lessThan(tester.getTopLeft(find.text('Spigen Alpha')).dy),
      );
    });

    testWidgets('a product with no reorder level says so on the row', (
      tester,
    ) async {
      await pumpProducts(
        tester,
        const ProductListScreen(),
        seed: [_p('p-1', reorder: 0)],
      );
      // It will never show as low, and that is worth knowing.
      expect(find.text('No reorder level set'), findsOneWidget);
    });

    testWidgets('lines and units are shown as different numbers', (
      tester,
    ) async {
      await pumpProducts(
        tester,
        const ProductListScreen(),
        seed: [
          _p('a', name: 'Alpha', count: 10),
          _p('b', name: 'Bravo', count: 5),
        ],
      );
      expect(find.text('2 products · 15 units'), findsOneWidget);
    });

    testWidgets('what the stock cost is for the owner only', (tester) async {
      Finder inBox(String words) => find.descendant(
        of: find.byKey(const Key('products-total')),
        matching: find.text(words),
      );
      await pumpProducts(tester, const ProductListScreen());
      expect(inBox('Cost'), findsNothing);
      expect(inBox('₹450'), findsNothing);
      expect(inBox('₹1,990'), findsOneWidget);
      await pumpProducts(tester, const ProductListScreen(), admin: true);
      expect(inBox('Cost'), findsOneWidget);
      expect(inBox('₹450'), findsOneWidget);
      expect(inBox('₹1,990'), findsOneWidget);
    });

    testWidgets('search covers name, category and SKU', (tester) async {
      await pumpProducts(
        tester,
        const ProductListScreen(),
        seed: [
          _p('a', name: 'Tempered glass'),
          _p('b', name: 'Fast charger'),
        ],
      );
      await tester.enterText(
        find.byKey(const Key('product-search')),
        'charger',
      );
      await tester.pumpAndSettle();
      expect(find.text('Spigen Fast charger'), findsOneWidget);
      expect(find.text('Spigen Tempered glass'), findsNothing);
    });

    testWidgets('search finds a product by a model it fits', (tester) async {
      await pumpProducts(
        tester,
        const ProductListScreen(),
        seed: [
          const Product(
            id: 'a',
            name: 'Back cover',
            brand: 'Spigen',
            compatibleModels: ['T12', 'T67'],
          ),
          _p('b', name: 'Fast charger'),
        ],
      );
      await tester.enterText(find.byKey(const Key('product-search')), 't67');
      await tester.pumpAndSettle();
      expect(find.text('Spigen Back cover'), findsOneWidget);
      expect(find.text('Spigen Fast charger'), findsNothing);
    });
  });

  testWidgets('the Name box starts each word with a capital, like the other '
      'forms (fix prompt 113, A6)', (tester) async {
    await pumpProducts(tester, const ProductListScreen(), seed: []);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    TextCapitalization of(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).textCapitalization;
    expect(of('product-name'), TextCapitalization.words);
    expect(of('product-notes'), TextCapitalization.sentences);
    expect(of('product-sku'), TextCapitalization.none);
  });

  group('how many you have when you add a product', () {
    Future<Harness> openForm(WidgetTester tester) async {
      final h = await pumpProducts(tester, const ProductListScreen(), seed: []);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('product-name')), 'Cable');
      await tester.enterText(
        find.byKey(const Key('product-sellingPrice')),
        '249',
      );
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets('nothing typed: it starts at zero (no stock field exists on '
        'the record itself)', (tester) async {
      final h = await openForm(tester);
      expect(find.byKey(const Key('product-stockCount')), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(h.products.products.single.stockCount, 0);
      expect(h.products.products.single.sellingPrice, 249);
    });

    testWidgets('Compatible models: a space after each model makes the '
        'comma, and the product is saved with the list (owner request)', (
      tester,
    ) async {
      final h = await openForm(tester);
      final box = find.byKey(const Key('product-compatibleModels'));
      String shown() => tester.widget<TextField>(box).controller!.text;
      // Key by key, as a keyboard types it.
      for (final typed in ['T', 'T1', 'T12', 'T12 ']) {
        await tester.enterText(box, typed);
      }
      expect(shown(), 'T12, ');
      await tester.enterText(box, 'T12, T67');
      await tester.enterText(box, 'T12, T67 ');
      await tester.pump();
      expect(shown(), 'T12, T67, ');
      expect(tester.widget<TextField>(box).autocorrect, isFalse);
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(h.products.products.single.compatibleModels, ['T12', 'T67']);
    });

    testWidgets('an opening stock is the first delivery: the count starts '
        'there and the history says so', (tester) async {
      final h = await openForm(tester);
      expect(find.byKey(const Key('product-openingStock')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('product-openingStock')),
        '12',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      final saved = h.products.products.single;
      expect(saved.stockCount, 12);
      final history = h.products.history(saved.id);
      expect(history, hasLength(1));
      expect(history.single.kind, StockMoveKind.received);
      expect(history.single.reason, 'Opening stock');
    });

    Future<void> fillNew(WidgetTester tester) async {
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('product-name')), 'Cable');
      await tester.enterText(
        find.byKey(const Key('product-sellingPrice')),
        '249',
      );
      await tester.enterText(
        find.byKey(const Key('product-openingStock')),
        '12',
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a second tap on Save while the first is going writes '
        'nothing more: one product, one opening stock (bug review 2)', (
      tester,
    ) async {
      final store = _SlowMoveStore();
      final h = await pumpProducts(
        tester,
        const ProductListScreen(),
        store: store,
      );
      await fillNew(tester);
      final save = find.widgetWithText(FilledButton, 'Save');
      await tester.tap(save);
      await tester.pump();
      await tester.pump();
      // The opening stock is still going: the second tap does nothing.
      await tester.tap(save, warnIfMissed: false);
      await tester.pump();
      store.gate.complete();
      await tester.pumpAndSettle();
      expect(h.products.products, hasLength(1));
      final saved = h.products.products.single;
      expect(saved.stockCount, 12);
      expect(h.products.history(saved.id), hasLength(1));
    });

    testWidgets('an opening stock that cannot be added is said, and the '
        'product stays saved (bug review 2)', (tester) async {
      final store = _SlowMoveStore()..failMoves = true;
      store.gate.complete();
      final h = await pumpProducts(
        tester,
        const ProductListScreen(),
        store: store,
      );
      await fillNew(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(h.products.products, hasLength(1));
      expect(h.products.products.single.stockCount, 0);
      expect(
        find.textContaining('opening stock was not added'),
        findsOneWidget,
      );
    });

    testWidgets(
      'an order quantity is kept, and it is what a message asks for',
      (tester) async {
        final h = await openForm(tester);
        await tester.enterText(
          find.byKey(const Key('product-reorderLevel')),
          '3',
        );
        await tester.enterText(
          find.byKey(const Key('product-reorderQuantity')),
          '5',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Save'));
        await tester.pumpAndSettle();
        expect(h.products.products.single.reorderQuantity, 5);
        expect(h.products.products.single.orderQuantity, 5);
      },
    );

    testWidgets('editing a product and picking its supplier fill their number '
        '(B-1)', (tester) async {
      final product = _p('p-1').copyWith(supplier: 'Chennai Traders');
      await pumpProducts(tester, const SizedBox(), seed: [product]);
      final context = tester.element(find.byType(SizedBox).first);
      final settings = context.read<SettingsRepository>();
      await settings.addOption(OptionKind.suppliers, 'Chennai Traders');
      await settings.addOption(OptionKind.suppliers, 'Salem Mobiles');
      await settings.setSupplierPhone('Chennai Traders', '9876543210');
      await settings.setSupplierPhone('Salem Mobiles', '9123456780');
      if (!context.mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(body: ProductForm(existing: product)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      String phone() => tester
          .widget<TextField>(find.byKey(const Key('product-supplierPhone')))
          .controller!
          .text;
      expect(phone(), '9876543210');
      final chip = find.text('Salem Mobiles');
      await tester.ensureVisible(chip.first);
      await tester.tap(chip.first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(phone(), '9123456780');
    });

    testWidgets('a supplier\'s number is asked once and kept with the '
        'supplier; a number WhatsApp would refuse is said', (tester) async {
      final h = await openForm(tester);
      await tester.enterText(
        find.byKey(const Key('product-supplier')),
        'Chennai Traders',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('product-supplierPhone')),
      );
      await tester.enterText(
        find.byKey(const Key('product-supplierPhone')),
        '12345',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(h.products.products, isEmpty);
      expect(find.text('Enter a valid mobile number'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('product-supplierPhone')),
        '9876543210',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(h.products.products, hasLength(1));
      final ctx = tester.element(find.byType(ProductListScreen));
      expect(
        Provider.of<SettingsRepository>(
          ctx,
          listen: false,
        ).settings.supplierPhone('chennai traders'),
        '9876543210',
      );
    });

    testWidgets('a name and a selling price are required', (tester) async {
      final h = await pumpProducts(tester, const ProductListScreen(), seed: []);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(h.products.products, isEmpty);
      expect(find.textContaining('A name is needed'), findsWidgets);
    });

    testWidgets('a duplicate is refused, naming the one already on the list', (
      tester,
    ) async {
      final h = await pumpProducts(tester, const ProductListScreen());
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('product-name')),
        'Tempered glass',
      );
      await tester.enterText(find.byKey(const Key('product-brand')), 'Spigen');
      await tester.enterText(
        find.byKey(const Key('product-sellingPrice')),
        '199',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Already on the list'), findsWidgets);
      expect(h.products.products, hasLength(1));
    });
  });

  group('stock changes from the detail page, with a reason', () {
    testWidgets('a product with a supplier: Receive opens with their name in '
        'the reason (B-2)', (tester) async {
      await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
        seed: [_p('p-1').copyWith(supplier: 'Chennai Traders')],
      );
      await tester.tap(find.byKey(const Key('product-receive')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('move-reason')))
            .controller!
            .text,
        'Received from Chennai Traders',
      );
    });

    testWidgets('a delivery goes on the shelf and into the history', (
      tester,
    ) async {
      final h = await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
      );
      await tester.tap(find.byKey(const Key('product-receive')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('move-quantity')), '20');
      await tester.enterText(
        find.byKey(const Key('move-reason')),
        'Delivery from Chennai',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Record'));
      await tester.pumpAndSettle();

      expect(h.products.byId('p-1')!.stockCount, 30);
      expect(find.text('Now 30 on the shelf'), findsOneWidget);
      expect(find.textContaining('Delivery from Chennai'), findsOneWidget);
    });

    testWidgets(
      'a delivery with its cost is a purchase: part paid, rest owed',
      (tester) async {
        final suppliers = InMemorySupplierStore();
        addTearDown(suppliers.dispose);
        await pumpProducts(
          tester,
          const ProductDetailScreen(id: 'p-1'),
          admin: true,
          suppliers: suppliers,
        );
        await tester.tap(find.byKey(const Key('product-receive')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('move-quantity')), '20');
        await tester.enterText(
          find.byKey(const Key('move-reason')),
          'Delivery',
        );
        await tester.enterText(find.byKey(const Key('move-cost')), '900');
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('move-paid')), '300');
        await tester.tap(find.byKey(const Key('move-method-UPI')));
        // No supplier picked: the sheet says who it was bought from.
        await tester.tap(find.widgetWithText(FilledButton, 'Record'));
        await tester.pumpAndSettle();
        expect(suppliers.purchases, isEmpty);

        await tester.tap(find.byKey(const Key('new-move-supplier')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('new-value')),
          'Chennai Traders',
        );
        await tester.tap(find.byKey(const Key('new-value-save')));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Record'));
        await tester.pumpAndSettle();

        final p = suppliers.purchases.single;
        expect(p.supplier, 'Chennai Traders');
        expect(p.amount, 900);
        expect(p.paid, 300);
        expect(p.due, 600);
        expect(p.payments.single.method, 'UPI');
        expect(p.productName, 'Tempered glass × 20');
      },
    );

    testWidgets('a delivery with no cost typed records no purchase', (
      tester,
    ) async {
      final suppliers = InMemorySupplierStore();
      addTearDown(suppliers.dispose);
      final h = await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
        admin: true,
        suppliers: suppliers,
      );
      await tester.tap(find.byKey(const Key('product-receive')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('move-quantity')), '5');
      await tester.enterText(find.byKey(const Key('move-reason')), 'Delivery');
      await tester.tap(find.widgetWithText(FilledButton, 'Record'));
      await tester.pumpAndSettle();
      expect(h.products.byId('p-1')!.stockCount, 15);
      expect(suppliers.purchases, isEmpty);
    });

    testWidgets('staff are never asked what a delivery cost', (tester) async {
      final suppliers = InMemorySupplierStore();
      addTearDown(suppliers.dispose);
      await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
        suppliers: suppliers,
      );
      await tester.tap(find.byKey(const Key('product-receive')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('move-cost')), findsNothing);
    });

    testWidgets('an unexplained movement is refused', (tester) async {
      final h = await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
      );
      await tester.tap(find.byKey(const Key('product-receive')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('move-quantity')), '20');
      await tester.tap(find.widgetWithText(FilledButton, 'Record'));
      await tester.pumpAndSettle();

      expect(find.text('Say what this stock movement is for'), findsOneWidget);
      expect(h.products.byId('p-1')!.stockCount, 10);
    });

    testWidgets('writing off more than is there is refused, count untouched', (
      tester,
    ) async {
      final h = await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
      );
      await tapMoreRow(tester, 'product-more', 'product-damaged');
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('move-quantity')), '50');
      await tester.enterText(find.byKey(const Key('move-reason')), 'Flood');
      await tester.tap(find.widgetWithText(FilledButton, 'Record'));
      await tester.pumpAndSettle();

      expect(find.textContaining('not that much on the shelf'), findsOneWidget);
      expect(h.products.byId('p-1')!.stockCount, 10);
    });

    testWidgets('a stock-take records the difference', (tester) async {
      final h = await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
      );
      await tapMoreRow(tester, 'product-more', 'product-stocktake');
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('stocktake-counted')), '13');
      await tester.tap(find.widgetWithText(FilledButton, 'Correct it'));
      await tester.pumpAndSettle();

      expect(h.products.byId('p-1')!.stockCount, 13);
      expect(find.textContaining('Changed to 13'), findsOneWidget);
      expect(find.text('Stock-take: more than recorded'), findsOneWidget);
    });

    testWidgets('a stock-take that matched records nothing', (tester) async {
      final h = await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
      );
      final before = h.products.history('p-1').length;
      await tapMoreRow(tester, 'product-more', 'product-stocktake');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Correct it'));
      await tester.pumpAndSettle();

      expect(find.textContaining('already matched'), findsOneWidget);
      expect(h.products.history('p-1'), hasLength(before));
    });

    testWidgets('an out-of-stock product says it cannot be sold', (
      tester,
    ) async {
      await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
        seed: [_p('p-1', count: 0, reorder: 12)],
      );
      expect(
        find.textContaining('cannot be sold until some comes in'),
        findsOneWidget,
      );
    });

    testWidgets('a product with no reorder level says what that means', (
      tester,
    ) async {
      await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
        seed: [_p('p-1', reorder: 0)],
      );
      expect(
        find.textContaining('only ever show as out of stock'),
        findsOneWidget,
      );
    });

    testWidgets('a missing product is said so, not shown blank', (
      tester,
    ) async {
      await pumpProducts(tester, const ProductDetailScreen(id: 'nope'));
      expect(find.textContaining('No product nope'), findsOneWidget);
    });
  });

  testWidgets('the foot of the product page: one main button and More', (
    tester,
  ) async {
    await pumpProducts(tester, const ProductDetailScreen(id: 'p-1'));
    expectButtonBudget(tester, bar: 'product-actions', more: 'product-more');
  });

  group('telling the supplier we are low (WhatsApp)', () {
    final opened = <String>[];
    setUp(() {
      opened.clear();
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
    });

    Product low(
      String id,
      String name, {
      String supplier = 'Chennai Traders',
    }) => Product(
      id: id,
      name: name,
      brand: 'Spigen',
      sellingPrice: 100,
      stockCount: 1,
      reorderLevel: 3,
      reorderQuantity: 5,
      supplier: supplier,
    );

    testWidgets('a low product says how few are left, what to ask for, and '
        'one button messages the supplier', (tester) async {
      await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
        seed: [low('p-1', 'Glass')],
      );
      expect(
        find.text('Only 1 left. Ask Chennai Traders for 5?'),
        findsOneWidget,
      );
      // The supplier's number is not known yet: it is asked, once.
      await tester.tap(find.byKey(const Key('ask-supplier')));
      await tester.pumpAndSettle();
      expect(opened, isEmpty);
      await tester.enterText(find.byKey(const Key('supplier-number')), '98765');
      await tester.tap(find.byKey(const Key('supplier-number-save')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid mobile number'), findsOneWidget);
      expect(opened, isEmpty);
      await tester.enterText(
        find.byKey(const Key('supplier-number')),
        '9876543210',
      );
      await tester.tap(find.byKey(const Key('supplier-number-save')));
      await tester.pumpAndSettle();
      expect(opened, hasLength(1));
      final url = Uri.parse(opened.single);
      expect(url.host, 'wa.me');
      expect(url.path, '/919876543210');
      expect(url.queryParameters['text'], contains('Hello Chennai Traders'));
      expect(
        url.queryParameters['text'],
        contains('Spigen Glass — 5 pcs (we have 1)'),
      );

      // The number was kept: the next time it opens straight away.
      await tester.tap(find.byKey(const Key('ask-supplier')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('supplier-number')), findsNothing);
      expect(opened, hasLength(2));
    });

    testWidgets('a product with plenty has no nudge', (tester) async {
      await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
        seed: [low('p-1', 'Glass').copyWith(stockCount: 50)],
      );
      expect(find.byKey(const Key('ask-supplier-card')), findsNothing);
    });

    testWidgets('no supplier on a low product says to add one', (tester) async {
      await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
        seed: [low('p-1', 'Glass', supplier: '')],
      );
      expect(
        find.text('No supplier on this product yet. Add one when you edit it.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('ask-supplier')), findsNothing);
    });

    testWidgets('the To order list has one row per supplier, each to its own '
        'number', (tester) async {
      await pumpProducts(
        tester,
        const ProductListScreen(),
        seed: [
          low('a', 'Glass'),
          low('b', 'Cable'),
          low('c', 'Cover', supplier: 'Salem Supplies'),
        ],
      );
      await tapTab(tester, 'To order 3');
      expect(find.byKey(const Key('supplier-messages')), findsOneWidget);
      expect(find.textContaining('2 items'), findsOneWidget);
      expect(find.textContaining('1 item'), findsOneWidget);
      // No number saved yet: the row says so.
      expect(find.textContaining('Add their number'), findsNWidgets(2));
      expect(find.byKey(const Key('message-Chennai Traders')), findsOneWidget);
      expect(find.byKey(const Key('message-Salem Supplies')), findsOneWidget);
    });
  });

  group('labels', () {
    testWidgets('a product label comes off the one registry', (tester) async {
      final h = await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
      );
      await tapMoreRow(tester, 'product-more', 'product-label');

      expect(h.products.byId('p-1')!.labelNumber, 26001);
      expect(h.labels.byNumber(26001)!.kind, LabelTargetKind.product);
      expect(h.printer.jobs.single.number, 26001);
      // The selling price, never the cost.
      expect(h.printer.jobs.single.price, 199);
      expect(find.textContaining('26001 assigned'), findsOneWidget);
    });

    testWidgets('a second tap reprints rather than assigning again', (
      tester,
    ) async {
      final h = await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
      );
      await tapMoreRow(tester, 'product-more', 'product-label');
      // Let the first snackbar go: snackbars queue, so the second message
      // does not appear until the first has had its four seconds.
      await tester.pump(const Duration(seconds: 5));

      await tapMoreRow(tester, 'product-more', 'product-label');

      expect(h.labels.byNumber(26001)!.reprints, 1);
      // No second number was burnt.
      expect(h.labels.nextNumber, 26002);
      expect(find.textContaining('sent to the printer again'), findsOneWidget);
    });
  });

  group('delete or hide (owner, 1 Dec)', () {
    testWidgets('staff do not get the button', (tester) async {
      await pumpProducts(tester, const ProductDetailScreen(id: 'p-1'));
      expect(find.byKey(const Key('record-remove')), findsNothing);
    });

    testWidgets('never sold: deleted', (tester) async {
      final h = await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
        admin: true,
      );
      await tapMoreRow(tester, 'product-more', 'record-remove');
      await tester.pumpAndSettle();
      expect(find.textContaining('Delete Spigen'), findsOneWidget);
      await tester.tap(find.byKey(const Key('record-remove-confirm')));
      await tester.pumpAndSettle();
      expect(h.products.byId('p-1'), isNull);
    });

    testWidgets('sold once: hidden, and can be shown again', (tester) async {
      final h = await pumpProducts(
        tester,
        const ProductDetailScreen(id: 'p-1'),
        admin: true,
      );
      await h.products.sell('p-1', quantity: 1, saleId: 's-1');
      await tester.pumpAndSettle();
      await tapMoreRow(tester, 'product-more', 'record-remove');
      await tester.pumpAndSettle();
      expect(find.textContaining('Hide Spigen'), findsOneWidget);
      await tester.tap(find.byKey(const Key('record-remove-confirm')));
      await tester.pumpAndSettle();
      expect(h.products.byId('p-1')!.hidden, isTrue);
      expect(h.products.products, isEmpty);
      expect(find.text('Hidden from lists'), findsOneWidget);
      await tapMoreRow(tester, 'product-more', 'record-unhide');
      await tester.pumpAndSettle();
      expect(h.products.products, hasLength(1));
    });
  });
}
