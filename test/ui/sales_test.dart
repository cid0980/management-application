import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/widgets/contact_buttons.dart';
import 'package:fm_shop/ui/screens/sales/sale_list_screen.dart';
import 'package:fm_shop/ui/widgets/input_sheet.dart';
import 'package:fm_shop/ui/widgets/scan_many.dart';

import '../folds.dart';
import '../form_steps.dart';
import '../sale_steps.dart';

import '../customer_pick.dart';

import '../more.dart';

import 'package:provider/provider.dart';

import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/label_repository.dart';
import 'package:fm_shop/data/offline_write.dart' show ShopOnline;
import 'package:fm_shop/domain/labels/label_entry.dart';
import 'package:fm_shop/domain/labels/label_target.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/sales/payment_methods.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/common/counters.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/ui/screens/customers/customer_form_sheet.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/sales/exchange.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/ui/screens/sales/due_payments_screen.dart';
import 'package:fm_shop/ui/screens/sales/sale_detail_screen.dart';
import 'package:fm_shop/ui/screens/sales/sale_form_sheet.dart';
import 'package:fm_shop/ui/screens/second_hand/second_hand_form_sheet.dart';
import 'package:fm_shop/ui/screens/service/hand_over_page.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:fm_shop/ui/widgets/pay_tiles.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';

import 'customer_line_test.dart' show loadInter;

import 'package:fm_shop/domain/settings/after_saving.dart';

SecondHandDevice _device(String id, {String status = kAvailable}) =>
    SecondHandDevice(
      id: id,
      brand: 'Samsung',
      model: 'Galaxy A54',
      imei: '354879104523681',
      status: status,
      purchasePrice: 14500,
      askingPrice: 18500,
      grade: 'A',
    );

class Harness {
  Harness(this.stock, this.customers, this.sales, this.products);
  final InMemorySecondHandStore stock;
  final InMemoryCustomerStore customers;
  final InMemorySalesStore sales;
  final InMemoryProductStore products;
}

Future<Harness> pumpSales(
  WidgetTester tester,
  Widget screen, {
  List<SecondHandDevice>? devices,
  List<Sale>? seed,
  List<Product>? productSeed,
  bool isAdmin = false,
  InMemorySettingsStore? settings,
  List<ServiceOrder>? repairs,
  LabelRepository? labels,
  bool openAll = true,
}) async {
  tester.view.physicalSize = const Size(520, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final stock = InMemorySecondHandStore(
    seed: devices ?? [_device('sh-1'), _device('sh-2', status: kRepairing)],
  );
  final customers = InMemoryCustomerStore(
    seed: [const Customer(id: 'c-1', name: 'Ramesh K', phone: '9876543210')],
  );
  final products = InMemoryProductStore(seed: productSeed);
  final sales = InMemorySalesStore(
    stock: stock,
    products: products,
    customers: customers,
    seed: seed,
    counter: InMemoryCounter(),
    today: DateTime(2026, 3, 4),
  );
  final service = InMemoryServiceStore(
    seed: repairs ?? const [],
    checklist: const [],
    counter: InMemoryCounter(),
    today: DateTime(2026, 3, 4),
  );
  final auth = AuthState();
  await auth.signInLocally(
    email: 'a@b.c',
    role: isAdmin ? Role.admin : Role.staff,
  );

  addTearDown(service.dispose);
  addTearDown(stock.dispose);
  addTearDown(products.dispose);
  addTearDown(customers.dispose);
  addTearDown(sales.dispose);
  addTearDown(auth.dispose);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<SecondHandRepository>.value(value: stock),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<ProductRepository>.value(value: products),
        ChangeNotifierProvider<SalesRepository>.value(value: sales),
        ChangeNotifierProvider<ServiceRepository>.value(value: service),
        Provider<DraftStore>.value(value: InMemoryDraftStore()),
        if (settings != null)
          ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        if (labels != null)
          ChangeNotifierProvider<LabelRepository>.value(value: labels),
      ],
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pumpAndSettle();
  // The bill page's sections start folded (layout B); these tests reach
  // into them, so they open them all first.
  if (screen is SaleDetailScreen && openAll) await openFolds(tester);
  return Harness(stock, customers, sales, products);
}

Sale _completed({
  String id = 's-1',
  num total = 1000,
  num paid = 0,
  String method = 'Cash',
}) => Sale(
  id: id,
  invoiceNumber: 'INV-20260304-001',
  customerId: 'c-1',
  customerName: 'Ramesh K',
  customerPhone: '9876543210',
  items: [SaleItem(description: 'Screen guard', unitPrice: total)],
  paymentMethod: method,
  amountPaid: paid,
  status: SaleStatus.completed,
  completedAt: DateTime(2026, 3, 1),
);

/// A phone that keeps none of the stickers: only the server knows them.
class _FarLabels extends InMemoryLabelStore {
  _FarLabels({super.seed, this.offline = false}) : super(targets: const {});
  final bool offline;

  @override
  LabelEntry? byNumber(int number) => null;

  @override
  Future<LabelEntry?> fetch(int number) async => offline
      ? throw StateError('no internet')
      : entries.where((e) => e.number == number).firstOrNull;
}

void main() {
  group('Exchange a phone (owner, 2026-12-29)', () {
    const old = SecondHandDevice(
      id: 'old',
      brand: 'Redmi',
      model: 'Note 12',
      imei: '490154203237518',
      purchasePrice: 8000,
      sellerName: 'Ramesh K',
      sellerPhone: '9876543210',
      sellerCustomerId: 'c-1',
      sellerPayments: [],
    );

    Future<Harness> withPhone(
      WidgetTester tester, {
      SecondHandDevice given = old,
    }) async {
      final h = await pumpSales(
        tester,
        const SaleForm(),
        devices: [_device('sh-1'), given],
        isAdmin: true,
      );
      await pickCustomer(tester, 'sale', '9876543210', 'c-1');
      expect(find.byKey(const Key('sale-add-exchange')), findsNothing);
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      return h;
    }

    Future<void> tapKey(WidgetTester tester, String key) async {
      final f = find.byKey(Key(key));
      await reveal(tester, f);
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('its price comes off what the customer pays, and the bill '
        'pays for it', (tester) async {
      final h = await withPhone(tester);
      // Beside Add discount, above the add buttons (owner, 2026-12-30).
      final exchange = find.byKey(const Key('sale-add-exchange'));
      expect(
        tester.getTopLeft(exchange).dy,
        tester.getTopLeft(find.byKey(const Key('sale-bill-discount'))).dy,
      );
      expect(
        tester.getTopLeft(exchange).dy,
        lessThan(
          tester.getTopLeft(find.byKey(const Key('sale-add-product'))).dy,
        ),
      );
      await tapKey(tester, 'sale-add-exchange');
      await tapKey(tester, 'exchange-pick-old');
      expect(find.byKey(const Key('sale-exchange-line')), findsOneWidget);
      // One on a bill.
      expect(find.byKey(const Key('sale-add-exchange')), findsNothing);
      expect(
        tester.widget<Text>(find.byKey(const Key('sale-bar-total'))).data,
        '₹10,500',
      );
      await tapKey(tester, 'sale-method-Cash');
      await tapKey(tester, 'sale-fill-exact');
      expect(find.byKey(const Key('sale-exchange-pays')), findsOneWidget);
      await completeSale(tester);
      final bill = h.sales.sales.single;
      expect(bill.completed, isTrue);
      expect(bill.total, 18500);
      expect(bill.counterPaid, 10500);
      expect(bill.paidBy, {'Cash': 10500});
      expect(bill.balanceDue, 0);
      expect(h.stock.byId('old')!.owedToSeller, 0);
      expect(h.stock.byId('old')!.exchangeSaleId, bill.id);
    });

    testWidgets('taken off with its ✕, it stays in Mobiles, not paid for', (
      tester,
    ) async {
      final h = await withPhone(tester);
      await tapKey(tester, 'sale-add-exchange');
      await tapKey(tester, 'exchange-pick-old');
      await tapKey(tester, 'sale-exchange-remove');
      expect(find.byKey(const Key('sale-exchange-line')), findsNothing);
      expect(find.byKey(const Key('sale-add-exchange')), findsOneWidget);
      expect(h.stock.byId('old')!.owedToSeller, 8000);
    });

    testWidgets('worth more than the bill: how the rest is given is asked', (
      tester,
    ) async {
      final h = await withPhone(
        tester,
        given: old.copyWith(purchasePrice: 20000),
      );
      await tapKey(tester, 'sale-add-exchange');
      await tapKey(tester, 'exchange-pick-old');
      await reveal(tester, find.text('Complete sale'));
      await tester.tap(find.text('Complete sale'));
      await tester.pumpAndSettle();
      expect(h.sales.sales.where((s) => s.completed), isEmpty);
      await tapKey(tester, 'sale-exchange-way-Cash');
      await tester.tap(find.text('Complete sale'));
      await tester.pumpAndSettle();
      final bill = h.sales.sales.single;
      expect(bill.completed, isTrue);
      expect(bill.exchangeExtra, 1500);
      expect(bill.paidBy, isEmpty);
      expect(bill.exchange!.extraWay, 'Cash');
      expect(h.stock.byId('old')!.owedToSeller, 0);
    });

    testWidgets('the Buy phone form opens with the customer in it and asks '
        'for no payment', (tester) async {
      await pumpSales(
        tester,
        const PurchaseForm(
          exchange: ExchangeSeller(name: 'Ramesh K', phone: '9876543210'),
        ),
        isAdmin: true,
        settings: InMemorySettingsStore(),
      );
      expect(find.textContaining('Ramesh K'), findsWidgets);
      final money = find.byKey(const Key('step-3'));
      await tester.tap(money);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('purchase-off-bill')), findsOneWidget);
      expect(find.byKey(const Key('purchase-paidNow')), findsNothing);
      expect(find.byKey(const Key('purchase-pay-method')), findsNothing);
    });

    testWidgets('cancelling asks what happens to the old phone', (
      tester,
    ) async {
      final sold = Sale(
        id: 's-1',
        customerId: 'c-1',
        customerName: 'Ramesh K',
        customerPhone: '9876543210',
        items: const [SaleItem(description: 'Galaxy A54', unitPrice: 18500)],
        amountPaid: 18500,
        status: SaleStatus.completed,
        completedAt: DateTime(2026, 3, 1),
        exchange: const ExchangePhone(
          phoneId: 'old',
          title: 'Redmi Note 12',
          value: 8000,
        ),
      );
      final h = await pumpSales(
        tester,
        const SaleDetailScreen(id: 's-1'),
        devices: [old],
        seed: [sold],
        isAdmin: true,
      );
      expect(find.byKey(const Key('bill-open-exchange')), findsOneWidget);
      expect(find.text('Old phone given in exchange'), findsOneWidget);
      await tapMoreRow(tester, 'bill-more', 'more-cancel-bill');
      await tester.enterText(find.byKey(const Key('cancel-reason')), 'wrong');
      await tapKey(tester, 'cancel-refund-all');
      await tapKey(tester, 'cancel-confirm');
      expect(h.sales.byId('s-1')!.cancelled, isFalse);
      await tapKey(tester, 'cancel-exchange-returned');
      await tapKey(tester, 'cancel-confirm');
      expect(h.sales.byId('s-1')!.cancelled, isTrue);
      expect(h.sales.byId('s-1')!.refund!.amount, 10500);
      expect(h.stock.byId('old')!.givenBack, isTrue);
    });
  });

  testWidgets('a cancelled bill with no known way of paying: how the money '
      'went back is tapped (owner, 30 December)', (tester) async {
    Future<void> tapIt(String key) async {
      final it = find.byKey(Key(key));
      await tester.ensureVisible(it);
      await tester.pumpAndSettle();
      await tester.tap(it);
      await tester.pumpAndSettle();
    }

    final h = await pumpSales(
      tester,
      const SaleDetailScreen(id: 's-1'),
      seed: [
        Sale(
          id: 's-1',
          customerName: 'Ramesh K',
          customerPhone: '9876543210',
          items: const [SaleItem(description: 'Cable', unitPrice: 500)],
          amountPaid: 500,
          paymentMethod: 'Cheque',
          status: SaleStatus.completed,
          completedAt: DateTime(2026, 3, 1),
        ),
      ],
      isAdmin: true,
    );
    await tapMoreRow(tester, 'bill-more', 'more-cancel-bill');
    await tester.enterText(find.byKey(const Key('cancel-reason')), 'wrong');
    await tapIt('cancel-refund-all');
    await tapIt('cancel-confirm');
    expect(find.text('Pick how the money went back'), findsOneWidget);
    expect(h.sales.byId('s-1')!.cancelled, isFalse);
    await tapIt('refund-UPI');
    await tapIt('cancel-confirm');
    expect(h.sales.byId('s-1')!.refund!.method, 'UPI');
  });

  testWidgets('a bill in the list says Paid, or what is still owed; a financed '
      'one, a draft and a cancelled one keep their own words', (tester) async {
    Sale other(String id, SaleStatus status) => Sale(
      id: id,
      items: [SaleItem(description: 'Cable', unitPrice: 300)],
      status: status,
      createdAt: DateTime(2026, 3, 1),
    );
    await pumpSales(
      tester,
      const SaleListScreen(initialTab: 'all'),
      seed: [
        _completed(id: 's-paid', total: 1000, paid: 1000),
        _completed(id: 's-owed', total: 900, paid: 400),
        _completed(id: 's-fin', total: 800, method: 'Bajaj Finance'),
        other('s-draft', SaleStatus.draft),
        other('s-gone', SaleStatus.cancelled),
      ],
    );
    // One Paid tag: not on the financed bill, the draft or the cancelled one.
    expect(find.widgetWithText(StatusPill, 'Paid'), findsOneWidget);
    expect(find.widgetWithText(StatusPill, '₹500 owed'), findsOneWidget);
    expect(find.textContaining('customer owes nothing'), findsOneWidget);
    expect(find.textContaining('nothing paid yet'), findsOneWidget);
    expect(find.text('₹300 · cancelled'), findsOneWidget);
    // The day comes after the payment method.
    expect(find.textContaining('Cash · 01/03/2026'), findsWidgets);
  });

  testWidgets('the bill page starts folded, like the handset page', (
    tester,
  ) async {
    await pumpSales(
      tester,
      const SaleDetailScreen(id: 's-1'),
      seed: [_completed(total: 18500, paid: 2000, method: 'Cash')],
      openAll: false,
    );
    expect(find.byKey(const Key('sale-summary')), findsOneWidget);
    // The balance is the answer on the folded line, in red while owed.
    expect(find.byKey(const Key('fold-bill')), findsOneWidget);
    expect(find.textContaining('16,500'), findsWidgets);
  });

  group('a whole-bill discount and the Family / Friends / Regular one', () {
    testWidgets('the whole-bill discount can be typed as a percent of the '
        'bill', (tester) async {
      await pumpSales(tester, const SaleForm());
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      final open = find.byKey(const Key('sale-bill-discount'));
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('bill-discount-percent')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('bill-discount-amount')),
        '10',
      );
      await tester.pumpAndSettle();
      // 10% of 18,500, and what the bill comes to after it.
      expect(find.text('₹1,850 off · new total ₹16,650'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('bill-discount-why')),
        'Regular buyer',
      );
      await tester.tap(find.byKey(const Key('bill-discount-save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sale-bill-discount-line')), findsOneWidget);
      expect(find.textContaining('₹1,850'), findsWidgets);
    });

    Future<void> press(WidgetTester tester, String key) async {
      final f = find.byKey(Key(key));
      await reveal(tester, f);
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> write(WidgetTester tester, String key, String v) async {
      await tester.enterText(find.byKey(Key(key)), v);
      await tester.pumpAndSettle();
    }

    String barTotal(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('sale-bar-total'))).data!;

    Future<Harness> withPhone(
      WidgetTester tester, {
      bool isAdmin = false,
      Sale? existing,
    }) async {
      final settings = InMemorySettingsStore();
      addTearDown(settings.dispose);
      final h = await pumpSales(
        tester,
        SaleForm(existing: existing),
        settings: settings,
        isAdmin: isAdmin,
      );
      if (existing == null) {
        await press(tester, 'sale-add-stock');
        await press(tester, 'pick-sh-1');
      }
      return h;
    }

    testWidgets('an empty bill offers no discount', (tester) async {
      await pumpSales(tester, const SaleForm());
      expect(find.byKey(const Key('sale-bill-discount')), findsNothing);
    });

    testWidgets('one kind at a time, whichever is picked last: a group, an '
        'own amount, a group again; ✕ takes it off', (tester) async {
      await withPhone(tester);
      await press(tester, 'sale-bill-discount');
      // What the group takes off and what is left, before it is picked.
      final family = find.byKey(const Key('discount-type-Family'));
      expect(
        find.descendant(of: family, matching: find.text('− ₹1,850')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: family, matching: find.text('₹16,650')),
        findsOneWidget,
      );
      await press(tester, 'discount-type-Family');
      expect(find.text('Family 10%'), findsOneWidget);
      expect(barTotal(tester), '₹16,650');

      await press(tester, 'sale-group-discount-line');
      await press(tester, 'bill-discount-own');
      await write(tester, 'bill-discount-amount', '500');
      await write(tester, 'bill-discount-why', 'Regular buyer');
      await press(tester, 'bill-discount-save');
      expect(find.byKey(const Key('sale-bill-discount-line')), findsOneWidget);
      expect(find.byKey(const Key('sale-group-discount-line')), findsNothing);
      expect(barTotal(tester), '₹18,000');

      // Opened again it holds the amount; Back leads to the groups.
      await press(tester, 'sale-bill-discount-line');
      expect(find.widgetWithText(TextField, '500'), findsOneWidget);
      await press(tester, 'bill-discount-back');
      await press(tester, 'discount-type-Friends');
      expect(find.byKey(const Key('sale-bill-discount-line')), findsNothing);
      expect(barTotal(tester), '₹17,575');

      await press(tester, 'sale-group-discount-remove');
      expect(find.byKey(const Key('sale-bill-discount')), findsOneWidget);
      expect(barTotal(tester), '₹18,500');
    });

    testWidgets('the box closed without a pick changes nothing', (
      tester,
    ) async {
      await withPhone(tester);
      await press(tester, 'sale-bill-discount');
      await press(tester, 'discount-type-Family');
      await press(tester, 'sale-group-discount-line');
      await press(tester, 'bill-discount-own');
      await write(tester, 'bill-discount-amount', '500');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bill-discount-amount')), findsNothing);
      expect(find.text('Family 10%'), findsOneWidget);
      expect(barTotal(tester), '₹16,650');
    });

    testWidgets('the price agreed is typed and the discount worked out; an '
        'empty box or a price not below the bill is refused', (tester) async {
      await withPhone(tester);
      await press(tester, 'sale-bill-discount');
      await press(tester, 'bill-discount-own');
      await press(tester, 'bill-discount-finalPrice');
      await write(tester, 'bill-discount-why', 'Bargained');
      await press(tester, 'bill-discount-save');
      expect(find.text('Type a price below ₹18,500'), findsOneWidget);
      await write(tester, 'bill-discount-amount', '19000');
      await press(tester, 'bill-discount-save');
      expect(find.text('Type a price below ₹18,500'), findsOneWidget);
      await write(tester, 'bill-discount-amount', '18000');
      expect(find.text('₹500 off · new total ₹18,000'), findsOneWidget);
      // Staff are never told what the shop makes.
      expect(find.byKey(const Key('bill-discount-profit')), findsNothing);
      await press(tester, 'bill-discount-save');
      expect(barTotal(tester), '₹18,000');
      expect(find.text('Bargained'), findsOneWidget);
    });

    testWidgets('the owner sees the profit left; not when a typed item has '
        'no known cost', (tester) async {
      final h = await withPhone(tester, isAdmin: true);
      final cost = h.stock.byId('sh-1')!.costing.totalCost;
      expect(cost, greaterThan(0));
      await press(tester, 'sale-bill-discount');
      await press(tester, 'bill-discount-own');
      await press(tester, 'bill-discount-finalPrice');
      await write(tester, 'bill-discount-amount', '${cost + 700}');
      expect(find.text('₹700 profit left'), findsOneWidget);
      await write(tester, 'bill-discount-amount', '${cost - 300}');
      expect(find.text('₹300 below cost'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await press(tester, 'sale-add-line');
      await write(tester, 'line-description', 'Case');
      await write(tester, 'line-price', '100');
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      await press(tester, 'sale-bill-discount');
      await press(tester, 'bill-discount-own');
      await write(tester, 'bill-discount-amount', '50');
      expect(find.byKey(const Key('bill-discount-profit')), findsNothing);
    });

    testWidgets('staff selling under cost are told to ask the owner, with no '
        'amount; the owner sees the amount (flow review 23)', (tester) async {
      await withPhone(tester);
      await tester.tap(find.byTooltip('Change price or discount'));
      await tester.pumpAndSettle();
      await write(tester, 'line-edit-price', '10000');
      await write(tester, 'line-edit-why', 'Bargained');
      await press(tester, 'line-edit-save');
      // A warning only: no cost, no amount under it.
      expect(find.byKey(const Key('line-too-low')), findsOneWidget);
      expect(find.byKey(const Key('line-below-cost')), findsNothing);
      expect(find.textContaining('below cost'), findsNothing);
      // The whole bill after its discount, in the same spot as the owner's
      // line.
      await press(tester, 'sale-bill-discount');
      await press(tester, 'bill-discount-own');
      await press(tester, 'bill-discount-finalPrice');
      await write(tester, 'bill-discount-amount', '5000');
      expect(find.byKey(const Key('bill-discount-too-low')), findsOneWidget);
      expect(find.byKey(const Key('bill-discount-profit')), findsNothing);
      // It does not stop the discount.
      await write(tester, 'bill-discount-why', 'Bargained');
      await press(tester, 'bill-discount-save');
      expect(barTotal(tester), '₹5,000');
    });

    testWidgets('the owner keeps the amount under cost on the line, and no '
        '"ask the owner" (flow review 23)', (tester) async {
      await withPhone(tester, isAdmin: true);
      await tester.tap(find.byTooltip('Change price or discount'));
      await tester.pumpAndSettle();
      await write(tester, 'line-edit-price', '10000');
      await write(tester, 'line-edit-why', 'Bargained');
      await press(tester, 'line-edit-save');
      expect(find.byKey(const Key('line-below-cost')), findsOneWidget);
      expect(find.byKey(const Key('line-too-low')), findsNothing);
      await press(tester, 'sale-bill-discount');
      await press(tester, 'bill-discount-own');
      await press(tester, 'bill-discount-finalPrice');
      await write(tester, 'bill-discount-amount', '5000');
      expect(find.byKey(const Key('bill-discount-profit')), findsOneWidget);
      expect(find.byKey(const Key('bill-discount-too-low')), findsNothing);
    });

    testWidgets('an old bill with both kinds shows both, and its total stays', (
      tester,
    ) async {
      await withPhone(
        tester,
        existing: Sale(
          id: 's-9',
          customerId: 'c-1',
          customerName: 'Ramesh K',
          customerPhone: '9876543210',
          items: [
            SaleItem(description: 'Case', unitPrice: 1000, discount: 100),
          ],
          discountGroup: 'Family',
          billDiscount: 50,
          billDiscountReason: 'Bargained',
          status: SaleStatus.draft,
        ),
      );
      expect(find.byKey(const Key('sale-group-discount-line')), findsOneWidget);
      expect(find.byKey(const Key('sale-bill-discount-line')), findsOneWidget);
      expect(barTotal(tester), '₹850');
    });

    testWidgets('a kept draft gives the money back when its group comes off; '
        'one typed by hand stays (R-41)', (tester) async {
      await withPhone(
        tester,
        existing: Sale(
          id: 's-9',
          items: [
            SaleItem(description: 'Case', unitPrice: 1000, discount: 100),
            SaleItem(description: 'Cable', unitPrice: 1000, discount: 150),
          ],
          discountGroup: 'Family',
          status: SaleStatus.draft,
        ),
      );
      expect(barTotal(tester), '₹1,750');
      await press(tester, 'sale-group-discount-remove');
      expect(barTotal(tester), '₹1,850');
    });

    testWidgets('a price changed with a group on: the percent follows it, and '
        'comes off with the group (R-41)', (tester) async {
      await withPhone(tester);
      await press(tester, 'sale-bill-discount');
      await press(tester, 'discount-type-Family');
      await tester.tap(find.byTooltip('Change price or discount'));
      await tester.pumpAndSettle();
      await write(tester, 'line-edit-price', '10000');
      // A price brought down says why (owner, 2026-12-24).
      await write(tester, 'line-edit-why', 'Bargained');
      await press(tester, 'line-edit-save');
      expect(barTotal(tester), '₹9,000');
      await press(tester, 'sale-group-discount-remove');
      expect(barTotal(tester), '₹10,000');
    });

    group('on a small phone', () {
      setUpAll(loadInter);
      for (final lang in ['en', 'ta', 'hi']) {
        testWidgets('the bill step fits a small phone, $lang', (tester) async {
          final settings = InMemorySettingsStore();
          addTearDown(settings.dispose);
          final stock = InMemorySecondHandStore(seed: [_device('sh-1')]);
          final customers = InMemoryCustomerStore(
            seed: [
              const Customer(id: 'c-1', name: 'Ramesh K', phone: '9876543210'),
            ],
          );
          addTearDown(stock.dispose);
          addTearDown(customers.dispose);
          tester.view.physicalSize = const Size(360, 740);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider<SettingsRepository>.value(
                  value: settings,
                ),
                ChangeNotifierProvider<SecondHandRepository>.value(
                  value: stock,
                ),
                ChangeNotifierProvider<CustomerRepository>.value(
                  value: customers,
                ),
                Provider<DraftStore>.value(value: InMemoryDraftStore()),
              ],
              child: MaterialApp(
                theme: AppTheme.light(),
                locale: Locale(lang),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: RepaintBoundary(
                  key: const Key('shot'),
                  child: SaleForm(
                    existing: Sale(
                      id: 's-9',
                      customerId: 'c-1',
                      customerName: 'Ramesh K',
                      customerPhone: '9876543210',
                      items: [
                        SaleItem(
                          description: 'Apple iPhone 11 3GB/64GB',
                          unitPrice: 124000,
                          discount: 12400,
                          imei: '350000000000000',
                        ),
                        SaleItem(description: 'Case', unitPrice: 1000),
                      ],
                      discountGroup: 'Family',
                      status: SaleStatus.draft,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.dragUntilVisible(
            find.byKey(const Key('sale-group-discount-line')),
            find.byType(ListView).first,
            const Offset(0, -80),
          );
          await tester.pumpAndSettle();
          await press(tester, 'sale-group-discount-line');
          expect(tester.takeException(), isNull);
          await press(tester, 'bill-discount-own');
          await press(tester, 'bill-discount-finalPrice');
          await write(tester, 'bill-discount-amount', '100000');
          expect(tester.takeException(), isNull);
        });
      }
    });
  });

  group('the stock picker', () {
    testWidgets(
      'offers only sellable handsets, and says why the rest are not',
      (tester) async {
        await pumpSales(tester, const SaleForm());
        await reveal(tester, find.byKey(const Key('sale-add-stock')));
        await tester.tap(find.byKey(const Key('sale-add-stock')));
        await tester.pumpAndSettle();

        // Pickable.
        expect(find.byKey(const Key('pick-sh-1')), findsOneWidget);
        // Shown, not absent: a device that simply does not appear is one staff
        // re-enter as a new purchase.
        expect(find.byKey(const Key('pick-sh-2')), findsNothing);
        expect(find.text('On the bench — not ready to sell'), findsOneWidget);
      },
    );

    testWidgets('the newest phone is on top, as on the Mobiles page', (
      tester,
    ) async {
      SecondHandDevice phone(
        String id,
        int day, {
        String status = kAvailable,
      }) => SecondHandDevice(
        id: id,
        brand: 'Samsung',
        model: 'Model $id',
        status: status,
        purchasePrice: 14500,
        askingPrice: 18500,
        createdAt: DateTime(2026, 3, day),
      );
      await pumpSales(
        tester,
        const SaleForm(),
        devices: [
          phone('old', 1),
          phone('soldold', 2, status: kSold),
          phone('new', 9),
          phone('soldnew', 8, status: kSold),
          phone('mid', 5),
        ],
      );
      // A short name, so it fits its box.
      expect(
        find.descendant(
          of: find.byKey(const Key('sale-add-stock')),
          matching: find.text('Phone'),
        ),
        findsOneWidget,
      );
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      double y(String id) =>
          tester.getTopLeft(find.textContaining('Model $id')).dy;
      expect(y('new'), lessThan(y('mid')));
      expect(y('mid'), lessThan(y('old')));
      // Those that cannot be sold sit below, in the same order.
      expect(y('old'), lessThan(y('soldnew')));
      expect(y('soldnew'), lessThan(y('soldold')));
    });

    testWidgets('the newest product is on top too', (tester) async {
      Product product(String id, int day) => Product(
        id: id,
        name: 'Item $id',
        stockCount: 3,
        sellingPrice: 100,
        createdAt: DateTime(2026, 3, day),
      );
      await pumpSales(
        tester,
        const SaleForm(),
        productSeed: [product('old', 1), product('new', 9)],
      );
      await reveal(tester, find.byKey(const Key('sale-add-product')));
      await tester.tap(find.byKey(const Key('sale-add-product')));
      await tester.pumpAndSettle();
      double y(String id) =>
          tester.getTopLeft(find.textContaining('Item $id')).dy;
      expect(y('new'), lessThan(y('old')));
    });

    testWidgets('an already sold handset explains itself', (tester) async {
      await pumpSales(
        tester,
        const SaleForm(),
        devices: [_device('sh-1', status: kSold)],
      );
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      expect(find.text('Already sold'), findsOneWidget);
      expect(
        find.text('Nothing sellable in second-hand stock.'),
        findsOneWidget,
      );
    });

    testWidgets('sits below the status bar, not under the clock', (
      tester,
    ) async {
      await pumpSales(tester, const SaleForm());
      tester.view.padding = const FakeViewPadding(top: 48);
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('In stock')).dy, greaterThan(48));
    });

    testWidgets('rows look tappable: an Add button on what can be picked, '
        'none on what cannot', (tester) async {
      await pumpSales(tester, const SaleForm());
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('pick-sh-1')),
          matching: find.text('Add'),
        ),
        findsOneWidget,
      );
      // sh-2 is on the bench: shown greyed, with no button.
      expect(find.widgetWithText(FilledButton, 'Add'), findsOneWidget);
      await reveal(
        tester,
        find.descendant(
          of: find.byKey(const Key('pick-sh-1')),
          matching: find.text('Add'),
        ),
      );
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('pick-sh-1')),
          matching: find.text('Add'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Galaxy A54'), findsWidgets);
    });

    testWidgets('a brand row narrows the stock to one brand', (tester) async {
      await pumpSales(
        tester,
        const SaleForm(),
        devices: [
          _device('sh-1'),
          _device('sh-3').copyWith(brand: 'Oppo', model: 'A17'),
          _device('sh-4').copyWith(brand: 'Oppo', model: 'A78'),
        ],
      );
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pick-brand-all')), findsOneWidget);
      await reveal(tester, find.byKey(const Key('pick-brand-Oppo')));
      await tester.tap(find.byKey(const Key('pick-brand-Oppo')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pick-sh-1')), findsNothing);
      expect(find.byKey(const Key('pick-sh-3')), findsOneWidget);
      expect(find.byKey(const Key('pick-sh-4')), findsOneWidget);
      await reveal(tester, find.byKey(const Key('pick-brand-all')));
      await tester.tap(find.byKey(const Key('pick-brand-all')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pick-sh-1')), findsOneWidget);
    });

    testWidgets('a search box narrows a long list', (tester) async {
      await pumpSales(
        tester,
        const SaleForm(),
        devices: [
          _device('sh-1'),
          _device('sh-3').copyWith(brand: 'Oppo', model: 'A17'),
        ],
      );
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pick-sh-1')), findsOneWidget);
      expect(find.byKey(const Key('pick-sh-3')), findsOneWidget);
      await reveal(tester, find.byKey(const Key('pick-stock-search')));
      await tester.enterText(
        find.byKey(const Key('pick-stock-search')),
        'oppo',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pick-sh-1')), findsNothing);
      expect(find.byKey(const Key('pick-sh-3')), findsOneWidget);
    });
  });

  // The owner, 2026-12-14: a new bill starts at the method used last time
  // on this phone, not always at Cash.
  group('the payment method is remembered', () {
    testWidgets('a bill paid by UPI makes the next new bill start at UPI', (
      tester,
    ) async {
      final h = await pumpSales(tester, const SaleForm());
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-method-UPI')));
      await tester.ensureVisible(find.byKey(const Key('sale-method-UPI')));
      await tester.tap(find.byKey(const Key('sale-method-UPI')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('sale-paid')), '18500');
      await tester.pumpAndSettle();
      await completeSale(tester);
      await tester.pumpAndSettle();
      expect(h.sales.sales.single.paymentMethod, 'UPI');
    });

    testWidgets('Complete waits for Paid by to be tapped', (tester) async {
      final h = await pumpSales(tester, const SaleForm());
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-paid')));
      await tester.enterText(find.byKey(const Key('sale-paid')), '18500');
      await tester.pumpAndSettle();
      await reveal(tester, find.text('Complete sale'));
      await tester.tap(find.text('Complete sale'));
      await tester.pumpAndSettle();
      expect(h.sales.sales.where((s) => s.completed), isEmpty);
      expect(find.text('Pick how it was paid'), findsWidgets);
      final upi = find.byKey(const Key('sale-method-UPI'));
      await reveal(tester, upi);
      await tester.ensureVisible(upi);
      await tester.tap(upi);
      await tester.pumpAndSettle();
      await reveal(tester, find.text('Complete sale'));
      await tester.tap(find.text('Complete sale'));
      await tester.pumpAndSettle();
      expect(h.sales.sales.single.paymentMethod, 'UPI');
    });

    testWidgets('a new bill starts with nothing picked when nothing was '
        'used yet', (tester) async {
      await pumpSales(tester, const SaleForm());
      await reveal(tester, find.byKey(const Key('sale-method')));
      expect(
        tester.widget<PayTiles>(find.byKey(const Key('sale-method'))).picked,
        isNull,
      );
    });
  });

  // The usual way to pay (owner, 2026-12-29: "Build it"): Paid by and every
  // pay box start on the way the owner set in Settings; the amount still
  // starts empty, and a bill being edited keeps its own way.
  group('the usual way to pay', () {
    Future<InMemorySettingsStore> usual(
      String way, {
      bool cardCharge = false,
    }) async {
      final settings = InMemorySettingsStore();
      addTearDown(settings.dispose);
      if (cardCharge) {
        await settings.setCardCharges(
          debitPct: 2.5,
          creditPct: 1.5,
          refundOnCancel: true,
        );
      }
      await settings.setUsualPay(way);
      return settings;
    }

    String? paidBy(WidgetTester tester) =>
        tester.widget<PayTiles>(find.byKey(const Key('sale-method'))).picked;

    testWidgets('a new bill starts on UPI when the shop set it, with the '
        'amount empty', (tester) async {
      await pumpSales(tester, const SaleForm(), settings: await usual('UPI'));
      await reveal(tester, find.byKey(const Key('sale-method')));
      expect(paidBy(tester), 'UPI');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('sale-paid')))
            .controller!
            .text,
        '',
      );
    });

    testWidgets('a draft kept with no way tapped starts on the usual way, or '
        'asks when there is none (R-151)', (tester) async {
      final draft = Sale(
        id: 'd',
        status: SaleStatus.draft,
        items: const [SaleItem(description: 'Cover', unitPrice: 300)],
      );
      await pumpSales(
        tester,
        SaleForm(existing: draft),
        seed: [draft],
        settings: await usual('UPI'),
      );
      await reveal(tester, find.byKey(const Key('sale-method')));
      expect(paidBy(tester), 'UPI');
      await tester.pumpWidget(const SizedBox());
      await pumpSales(tester, SaleForm(existing: draft), seed: [draft]);
      await reveal(tester, find.byKey(const Key('sale-method')));
      expect(paidBy(tester), isNull);
    });

    testWidgets('a bill completed without tapping a way is paid the usual '
        'way', (tester) async {
      final h = await pumpSales(
        tester,
        const SaleForm(),
        settings: await usual('UPI'),
      );
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-paid')));
      await tester.enterText(find.byKey(const Key('sale-paid')), '18500');
      await tester.pumpAndSettle();
      await completeSale(tester);
      await tester.pumpAndSettle();
      expect(h.sales.sales.single.paymentMethod, 'UPI');
    });

    testWidgets('Debit card picks Card and the debit card where the shop '
        'charges for cards', (tester) async {
      await pumpSales(
        tester,
        const SaleForm(),
        settings: await usual('Debit', cardCharge: true),
      );
      await reveal(tester, find.byKey(const Key('sale-method')));
      expect(paidBy(tester), 'Card');
      await reveal(tester, find.byKey(const Key('sale-card-kind')));
      expect(
        tester
            .widget<ChoiceRow<String>>(find.byKey(const Key('sale-card-kind')))
            .selected,
        'Debit',
      );
    });

    testWidgets('a card shop with no card charge starts on Card alone', (
      tester,
    ) async {
      await pumpSales(
        tester,
        const SaleForm(),
        settings: await usual('Credit'),
      );
      await reveal(tester, find.byKey(const Key('sale-method')));
      expect(paidBy(tester), 'Card');
      expect(find.byKey(const Key('sale-card-kind')), findsNothing);
    });

    testWidgets('a bill being edited keeps its own way', (tester) async {
      final draft = Sale(
        id: 'd-9',
        customerId: 'c-1',
        customerName: 'Ramesh K',
        customerPhone: '9876543210',
        items: const [SaleItem(description: 'Cover', unitPrice: 1000)],
        paymentMethod: 'Cash',
        amountPaid: 1000,
        paidBy: const {'Cash': 1000},
      );
      await pumpSales(
        tester,
        SaleForm(existing: draft),
        settings: await usual('UPI'),
        seed: [draft],
      );
      await reveal(tester, find.byKey(const Key('sale-next')));
      await tester.tap(find.byKey(const Key('sale-next')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-method')));
      expect(paidBy(tester), 'Cash');
    });

    testWidgets('Collect on a bill starts on the usual way, the amount '
        'empty', (tester) async {
      final h = await pumpSales(
        tester,
        const Scaffold(body: SaleDetailScreen(id: 'a')),
        settings: await usual('UPI'),
        seed: [_completed(id: 'a', total: 1000, paid: 0)],
        isAdmin: true,
      );
      final collect = find.textContaining('Collect').first;
      await reveal(tester, collect);
      await tester.tap(collect);
      await tester.pumpAndSettle();
      final tiles = find.ancestor(
        of: find.byKey(const Key('collect-method-UPI')),
        matching: find.byType(PayTiles),
      );
      expect(tester.widget<PayTiles>(tiles.first).picked, 'UPI');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('collect-amount')))
            .controller!
            .text,
        '',
      );
      await tester.enterText(find.byKey(const Key('collect-amount')), '400');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('collect-confirm')));
      await tester.pumpAndSettle();
      final sale = h.sales.byId('a')!;
      expect(sale.collections.single.method, 'UPI');
      expect(sale.balanceDue, 600);
    });

    testWidgets('with nothing set, Collect starts with nothing picked', (
      tester,
    ) async {
      await pumpSales(
        tester,
        const Scaffold(body: SaleDetailScreen(id: 'a')),
        seed: [_completed(id: 'a', total: 1000, paid: 0)],
        isAdmin: true,
      );
      final collect = find.textContaining('Collect').first;
      await reveal(tester, collect);
      await tester.tap(collect);
      await tester.pumpAndSettle();
      final tiles = find.ancestor(
        of: find.byKey(const Key('collect-method-UPI')),
        matching: find.byType(PayTiles),
      );
      expect(tester.widget<PayTiles>(tiles.first).picked, isNull);
    });
  });

  group('nothing moves until Complete', () {
    testWidgets('adding a handset to the bill does not sell it', (
      tester,
    ) async {
      final h = await pumpSales(tester, const SaleForm());
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();

      expect(find.text('Samsung Galaxy A54'), findsWidgets);
      expect(h.stock.byId('sh-1')!.isSellable, isTrue);
    });

    testWidgets('keeping it as a draft leaves the shelf alone', (tester) async {
      final h = await pumpSales(tester, const SaleForm());
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('form-more')));
      await tester.tap(find.byKey(const Key('form-more')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep as draft'));
      await tester.pumpAndSettle();

      expect(h.sales.sales.single.status, SaleStatus.draft);
      expect(h.sales.sales.single.invoiceNumber, '');
      expect(h.stock.byId('sh-1')!.isSellable, isTrue);
    });

    testWidgets('completing sells it and numbers the invoice', (tester) async {
      final h = await pumpSales(tester, const SaleForm());
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-paid')));
      await tester.enterText(find.byKey(const Key('sale-paid')), '18500');
      await tester.pumpAndSettle();
      await completeSale(tester);
      await tester.pumpAndSettle();

      expect(h.stock.byId('sh-1')!.isSold, isTrue);
      expect(h.stock.byId('sh-1')!.soldPrice, 18500);
      expect(h.sales.sales.single.invoiceNumber, 'INV-20260304-001');
    });

    testWidgets('paid starts empty; completing asks before the bill is owed', (
      tester,
    ) async {
      final h = await pumpSales(tester, const SaleForm());
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-paid')));
      final box = find.byKey(const Key('sale-paid'));
      String typed() => tester.widget<TextField>(box).controller!.text;
      expect(typed(), '');
      await completeSale(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sale-owed-yes')), findsOneWidget);
      expect(h.stock.byId('sh-1')!.isSold, isFalse);
      await tester.tap(find.text('Go back'));
      await tester.pumpAndSettle();
      expect(h.stock.byId('sh-1')!.isSold, isFalse);
      await completeSale(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sale-owed-yes')));
      await tester.pumpAndSettle();
      expect(h.sales.sales.single.balanceDue, 18500);
    });

    testWidgets('"All" pays the bill in full, no question', (tester) async {
      final h = await pumpSales(tester, const SaleForm());
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-paid')));
      final box = find.byKey(const Key('sale-paid'));
      String typed() => tester.widget<TextField>(box).controller!.text;
      expect(typed(), '');
      await tester.tap(find.byKey(const Key('sale-fill-exact')));
      await tester.pumpAndSettle();
      expect(typed(), '18,500');
      await completeSale(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sale-owed-yes')), findsNothing);
      expect(h.sales.sales.single.balanceDue, 0);
    });

    testWidgets('a part payment typed over the filled amount stays', (
      tester,
    ) async {
      final h = await pumpSales(tester, const SaleForm());
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-paid')));
      final box = find.byKey(const Key('sale-paid'));
      String typed() => tester.widget<TextField>(box).controller!.text;
      expect(typed(), '');
      await tester.tap(find.byKey(const Key('sale-fill-exact')));
      await tester.pumpAndSettle();
      expect(typed(), '18,500');
      await tester.enterText(box, '9000');
      await tester.pumpAndSettle();
      expect(typed(), '9,000');
      await completeSale(tester);
      await tester.pumpAndSettle();
      // What stays owed is asked about (owner, 2026-12-24).
      expect(find.text('₹9,500 stays owed'), findsOneWidget);
      await tester.tap(find.byKey(const Key('sale-short-yes')));
      await tester.pumpAndSettle();
      expect(h.sales.sales.single.balanceDue, 9500);
    });

    testWidgets('a filled amount does not become a down payment', (
      tester,
    ) async {
      await pumpSales(tester, const SaleForm());
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-paid')));
      final box = find.byKey(const Key('sale-paid'));
      String typed() => tester.widget<TextField>(box).controller!.text;
      expect(typed(), '');
      await tester.tap(find.byKey(const Key('sale-fill-exact')));
      await tester.pumpAndSettle();
      expect(typed(), '18,500');
      Future<void> tapIt(String key) async {
        final f = find.byKey(Key(key));
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      // The small form over the bill starts with no down payment; Cancel
      // leaves the bill as it was.
      await tapIt('sale-method-Finance');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('sale-down-amount')))
            .controller!
            .text,
        '',
      );
      await tapIt('small-form-cancel');
      expect(find.byKey(const Key('sale-finance')), findsNothing);
      expect(typed(), '18,500');
      await tapIt('sale-method-Finance');
      await tapIt('finance-done');
      expect(find.byKey(const Key('sale-finance')), findsOneWidget);
      expect(box, findsNothing);
      expect(find.byKey(const Key('sale-fill-exact')), findsNothing);
      final cash = find.byKey(const Key('sale-method-Cash'));
      await tester.ensureVisible(cash);
      await tester.tap(cash);
      await tester.pumpAndSettle();
      expect(typed(), '');
    });

    testWidgets('after the sale, one "Bill done" sheet: the sale-done '
        'picture, print, send, thank you and a new bill', (tester) async {
      await pumpSales(
        tester,
        Builder(
          builder: (c) => Scaffold(
            body: TextButton(
              onPressed: () => openSaleSheet(c),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-paid')));
      await tester.enterText(find.byKey(const Key('sale-paid')), '18500');
      await tester.pumpAndSettle();
      await completeSale(tester);
      await tester.pumpAndSettle();

      // One sheet, and no message at the foot beside it (owner, 2026-12-20).
      expect(find.byType(SnackBar), findsNothing);
      final sheet = find.byKey(const Key('bill-done'));
      expect(sheet, findsOneWidget);
      expect(find.byType(InputSheet), findsOneWidget);
      expect(
        find.descendant(
          of: sheet,
          matching: find.byKey(const Key('picture-success')),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('INV-20260304-001 — '), findsOneWidget);
      for (final key in [
        'bill-done-print',
        'bill-done-share',
        'bill-done-thanks',
        'bill-done-new',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      await tester.tap(find.byKey(const Key('sheet-close')));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);
    });

    testWidgets('After saving: the thank-you opens by itself, and what is off '
        'has no button', (tester) async {
      final opened = <String>[];
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'launch') {
          opened.add((call.arguments as Map)['url'] as String);
        }
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final settings = InMemorySettingsStore();
      await settings.setAfterSaving(AfterStep.billWhatsApp, AfterDo.auto);
      await settings.setAfterSaving(AfterStep.billShare, AfterDo.off);
      // Another moment's choice does not touch a plain bill.
      await settings.setAfterSaving(AfterStep.backPrint, AfterDo.off);
      await pumpSales(
        tester,
        Builder(
          builder: (c) => Scaffold(
            body: TextButton(
              onPressed: () => openSaleSheet(c),
              child: const Text('open'),
            ),
          ),
        ),
        settings: settings,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-paid')));
      await tester.enterText(find.byKey(const Key('sale-paid')), '18500');
      await tester.pumpAndSettle();
      await completeSale(tester);
      await tester.pumpAndSettle();

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(opened.single, contains('INV-20260304-001'));
      expect(find.byKey(const Key('bill-done')), findsOneWidget);
      expect(find.byKey(const Key('bill-done-print')), findsOneWidget);
      expect(find.byKey(const Key('bill-done-share')), findsNothing);
      expect(find.byKey(const Key('bill-done-rating')), findsNothing);
    });

    testWidgets('a new customer is added from the bill with a number and no '
        'name', (tester) async {
      final h = await pumpSales(tester, const SaleForm());
      final search = find.byKey(const Key('sale-customerSearch'));
      await reveal(tester, search);
      await tester.ensureVisible(search);
      await tester.enterText(search, '9123456780');
      await tester.pumpAndSettle();
      final add = find.byKey(const Key('sale-add-customer'));
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      final save = find.byKey(const Key('sale-new-save'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sale-customer-card')), findsOneWidget);
      expect(
        h.customers.customers.any(
          (c) => c.phone == '9123456780' && c.name.isEmpty,
        ),
        isTrue,
      );
    });

    testWidgets('the customer search starts on letters; 123 switches to the '
        'number pad and ABC back', (tester) async {
      await pumpSales(tester, const SaleForm());
      final search = find.byKey(const Key('sale-customerSearch'));
      await reveal(tester, search);
      TextInputType? keys() => tester.widget<TextField>(search).keyboardType;
      expect(keys(), TextInputType.text);
      await tester.tap(find.byKey(const Key('sale-search-keys')));
      await tester.pumpAndSettle();
      expect(keys(), TextInputType.phone);
      await tester.tap(find.byKey(const Key('sale-search-keys')));
      await tester.pumpAndSettle();
      expect(keys(), TextInputType.text);
    });

    // Owner, 2026-12-23: no Walk-in button; an empty box is a walk-in.
    Future<void> addCover(WidgetTester tester) async {
      await reveal(tester, find.byKey(const Key('sale-add-product')));
      await tester.tap(find.byKey(const Key('sale-add-product')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pick-product-cover')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sale-quantity-add')));
      await tester.pumpAndSettle();
      // It has no cost price: the owner is asked once (owner, 2026-12-24).
      final unknown = find.byKey(const Key('product-cost-unknown'));
      if (unknown.evaluate().isNotEmpty) {
        await tester.tap(unknown);
        await tester.pumpAndSettle();
      }
    }

    Future<void> payAndComplete(WidgetTester tester, String amount) async {
      await reveal(tester, find.byKey(const Key('sale-paid')));
      await tester.enterText(find.byKey(const Key('sale-paid')), amount);
      await tester.pumpAndSettle();
      await completeSale(tester);
      await tester.pumpAndSettle();
    }

    const cover = Product(
      id: 'cover',
      name: 'Back cover',
      stockCount: 3,
      sellingPrice: 150,
    );

    testWidgets('the customer box left empty is a walk-in: no button, no star, '
        'and the bill completes', (tester) async {
      final h = await pumpSales(tester, const SaleForm(), productSeed: [cover]);
      expect(find.byKey(const Key('sale-walk-in')), findsNothing);
      expect(find.text('Leave empty for walk-in'), findsOneWidget);
      bool starred() => tester
          .widgetList<FieldLabel>(find.byType(FieldLabel))
          .firstWhere((l) => l.text == 'Customer')
          .required;
      expect(starred(), isFalse);
      await addCover(tester);
      await payAndComplete(tester, '150');
      final bill = h.sales.sales.singleWhere((s) => s.completed);
      expect(bill.walkIn, isTrue);
      expect(bill.noCustomer, isTrue);
    });

    testWidgets('a name typed and not picked is not a walk-in: the bill asks', (
      tester,
    ) async {
      final h = await pumpSales(tester, const SaleForm(), productSeed: [cover]);
      final search = find.byKey(const Key('sale-customerSearch'));
      await reveal(tester, search);
      await tester.enterText(search, 'Zed Newcomer');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await addCover(tester);
      await payAndComplete(tester, '150');
      expect(h.sales.sales.where((s) => s.completed), isEmpty);
      // Back on the bill, with the name still there to pick or add.
      expect(tester.widget<TextField>(search).controller!.text, 'Zed Newcomer');
      expect(
        find.text('A customer is needed — pick one or add them'),
        findsOneWidget,
      );
      // Emptied, it is a walk-in and completes.
      await tester.enterText(search, '');
      await tester.pumpAndSettle();
      await payAndComplete(tester, '150');
      expect(h.sales.sales.where((s) => s.completed), hasLength(1));
    });

    testWidgets('a second-hand phone on the bill still needs a customer, and '
        'the box says so', (tester) async {
      final h = await pumpSales(tester, const SaleForm());
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      expect(find.text('Leave empty for walk-in'), findsNothing);
      expect(
        tester
            .widgetList<FieldLabel>(find.byType(FieldLabel))
            .firstWhere((l) => l.text == 'Customer')
            .required,
        isTrue,
      );
      await payAndComplete(tester, '18500');
      expect(h.sales.sales.where((s) => s.completed), isEmpty);
      expect(
        find.text('A bill with a phone or an IMEI needs a customer.'),
        findsOneWidget,
      );
    });

    testWidgets('a picked customer can be changed for another', (tester) async {
      await pumpSales(tester, const SaleForm());
      await addCustomer(tester, 'sale', phone: '9876543210');
      final card = find.byKey(const Key('sale-customer-card'));
      expect(card, findsOneWidget);
      expect(find.text('Ramesh K'), findsOneWidget);
      // Change: the box comes back, empty, and the bill has no customer.
      await reveal(tester, find.byKey(const Key('sale-customer-change')));
      await tester.tap(find.byKey(const Key('sale-customer-change')));
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      expect(find.byKey(const Key('sale-customerSearch')), findsOneWidget);
      // A number nobody has is added as a new customer.
      await addCustomer(tester, 'sale', phone: '9123456780', name: 'Meena');
      expect(find.text('Meena'), findsOneWidget);
      expect(card, findsOneWidget);
    });

    testWidgets('Edit fixes a picked customer\'s name and number on their '
        'record, and the bill shows the new ones', (tester) async {
      final h = await pumpSales(tester, const SaleForm());
      final search = find.byKey(const Key('sale-customerSearch'));
      await reveal(tester, search);
      await tester.enterText(search, 'ramesh');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('customer-c-1')));
      await tester.tap(find.byKey(const Key('customer-c-1')));
      await tester.pumpAndSettle();

      await reveal(tester, find.byKey(const Key('sale-customer-edit')));
      await tester.tap(find.byKey(const Key('sale-customer-edit')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('customer-name')),
        'Ramesh Kumar',
      );
      await tester.enterText(
        find.byKey(const Key('customer-phone')),
        '9000044444',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(CustomerForm),
          matching: find.widgetWithText(FilledButton, 'Save'),
        ),
      );
      await tester.pumpAndSettle();

      final saved = h.customers.byId('c-1')!;
      expect(saved.name, 'Ramesh Kumar');
      expect(saved.phone, '9000044444');
      final card = find.byKey(const Key('sale-customer-card'));
      expect(
        find.descendant(of: card, matching: find.text('Ramesh Kumar')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('9000044444')),
        findsOneWidget,
      );
    });

    testWidgets('a customer just added from the bill can be edited too', (
      tester,
    ) async {
      await pumpSales(tester, const SaleForm());
      await addCustomer(tester, 'sale', phone: '9123456780', name: 'Meena');
      expect(find.byKey(const Key('sale-customer-edit')), findsOneWidget);
    });

    testWidgets('typing a name finds the customer; tapping fills the bill '
        'with them', (tester) async {
      await pumpSales(tester, const SaleForm());
      final search = find.byKey(const Key('sale-customerSearch'));
      await reveal(tester, search);
      await tester.enterText(search, 'ramesh');
      await tester.pumpAndSettle();
      // The row shows the name with the number under it.
      expect(find.byKey(const Key('customer-c-1')), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
      await reveal(tester, find.byKey(const Key('customer-c-1')));
      await tester.tap(find.byKey(const Key('customer-c-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sale-customer-card')), findsOneWidget);
      expect(find.text('Ramesh K'), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
      // Somebody is picked, so the search box steps aside; Change brings it
      // back.
      expect(search, findsNothing);
      await reveal(tester, find.byKey(const Key('sale-customer-change')));
      await tester.tap(find.byKey(const Key('sale-customer-change')));
      await tester.pumpAndSettle();
      expect(search, findsOneWidget);
    });

    testWidgets('a name nobody has says how to add them: by their number', (
      tester,
    ) async {
      await pumpSales(tester, const SaleForm());
      await reveal(tester, find.byKey(const Key('sale-customerSearch')));
      await tester.enterText(
        find.byKey(const Key('sale-customerSearch')),
        'Zed Newcomer',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sale-add-customer')), findsOneWidget);
    });

    testWidgets('an empty bill cannot be completed', (tester) async {
      final h = await pumpSales(tester, const SaleForm());
      await completeSale(tester);
      await tester.pumpAndSettle();
      expect(h.sales.sales, isEmpty);
      expect(find.text('Nothing on the bill yet'), findsWidgets);
    });
  });

  // Owner, 2026-12-22 (look A): a customer paying by card pays the shop's
  // rate on top, its own line on the bill; debit and credit each have one.
  group('the card charge', () {
    Future<(Harness, InMemorySettingsStore)> cardBill(
      WidgetTester tester, {
      Sale? existing,
    }) async {
      final settings = InMemorySettingsStore();
      addTearDown(settings.dispose);
      await settings.setCardCharges(
        debitPct: 2.5,
        creditPct: 1.5,
        refundOnCancel: true,
      );
      final h = await pumpSales(
        tester,
        SaleForm(existing: existing),
        settings: settings,
        seed: existing == null ? null : [existing],
      );
      return (h, settings);
    }

    Future<void> pickPhoneAndCard(WidgetTester tester) async {
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-sh-1')));
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      final card = find.byKey(const Key('sale-method-Card'));
      await reveal(tester, card);
      await tester.ensureVisible(card);
      await tester.tap(card);
      await tester.pumpAndSettle();
      // Which card is tapped too (owner, 2026-12-24); none in a shop that
      // charges nothing for cards.
      final debit = find.byKey(const Key('sale-card-Debit'));
      if (debit.evaluate().isNotEmpty) {
        await tester.ensureVisible(debit);
        await tester.tap(debit);
        await tester.pumpAndSettle();
      }
    }

    testWidgets('paid in full by debit card: 2.5% on top, saved on the bill', (
      tester,
    ) async {
      final (h, _) = await cardBill(tester);
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await pickPhoneAndCard(tester);
      expect(find.text('Which card?'), findsOneWidget);
      expect(find.text('Debit card · 2.5%'), findsOneWidget);
      expect(find.text('Credit card · 1.5%'), findsOneWidget);
      await reveal(tester, find.byKey(const Key('sale-fill-exact')));
      await tester.tap(find.byKey(const Key('sale-fill-exact')));
      await tester.pumpAndSettle();
      // The bill amount is typed (owner, 2026-12-22); the app adds the
      // charge and says what the card machine must take.
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('sale-paid')))
            .controller!
            .text,
        '18,500',
      );
      expect(find.text('On the card machine: ₹18,962.50'), findsOneWidget);
      // ₹18,500 × 2.5% = ₹462.50 on its own line, then what the card pays.
      expect(find.text('Card charge (Debit card 2.5%)'), findsOneWidget);
      expect(find.text('+ ₹462.50'), findsOneWidget);
      expect(find.text('₹18,962.50'), findsWidgets);
      // "Paid" in the summary counts the charge too, as "To pay" does.
      expect(
        find.descendant(
          of: find.byKey(const Key('sale-sum-paid')),
          matching: find.text('₹18,962.50'),
        ),
        findsOneWidget,
      );
      await completeSale(tester);
      await tester.pumpAndSettle();
      final sale = h.sales.sales.single;
      expect(sale.cardCharge, 462.5);
      expect(sale.cardKind, 'Debit');
      expect(sale.cardChargePct, 2.5);
      // The goods are paid; the charge is never owed.
      expect(sale.total, 18500);
      expect(sale.balanceDue, 0);
    });

    testWidgets('a waiting bill paid from the wallet keeps that when it is '
        'kept again (R-101)', (tester) async {
      final waiting = Sale(
        id: 'w',
        customerId: 'c-1',
        customerName: 'Ramesh K',
        customerPhone: '9876543210',
        items: const [SaleItem(description: 'Cover', unitPrice: 300)],
        paymentMethod: 'Cash',
        amountPaid: 300,
        walletUsed: 300,
        pendingCompletion: true,
        pendingSince: DateTime(2026, 3, 4),
      );
      final h = await pumpSales(
        tester,
        SaleForm(existing: waiting),
        seed: [waiting],
      );
      await reveal(tester, find.byKey(const Key('form-more')));
      await tester.tap(find.byKey(const Key('form-more')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sale-keep-draft')));
      await tester.pumpAndSettle();
      final kept = h.sales.byId('w')!;
      expect(kept.pendingCompletion, isTrue);
      expect(kept.amountPaid, 300);
      expect(kept.balanceDue, 0);
    });

    testWidgets('more than the bill by UPI asks if the amount is right; by '
        'cash it is change', (tester) async {
      await pumpSales(
        tester,
        const SaleForm(
          initialItems: [SaleItem(description: 'Cover', unitPrice: 200)],
        ),
        settings: InMemorySettingsStore(),
      );
      const asks = '₹1,800 more than the bill. Is the amount right?';
      for (final (way, warned) in [('UPI', true), ('Cash', false)]) {
        await reveal(tester, find.byKey(Key('sale-method-$way')));
        await tester.tap(find.byKey(Key('sale-method-$way')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('sale-paid')), '2000');
        await tester.pumpAndSettle();
        expect(find.text(asks), warned ? findsOneWidget : findsNothing);
        expect(find.text('Change to give back'), findsOneWidget);
      }
    });

    testWidgets('the thank-you says what is still owed', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      String text(Sale s) => thankYouSaleText(l10n, shop: 'Sri', sale: s);
      expect(text(_completed(paid: 400)), contains('Still to pay: ₹600'));
      expect(text(_completed(paid: 1000)), isNot(contains('Still to pay')));
    });

    testWidgets('the amount the card machine shows is typed: no change to '
        'give back', (tester) async {
      final (h, _) = await cardBill(tester);
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await pickPhoneAndCard(tester);
      await reveal(tester, find.byKey(const Key('sale-paid')));
      await tester.enterText(find.byKey(const Key('sale-paid')), '18962.50');
      await tester.pumpAndSettle();
      expect(find.text('Change to give back'), findsNothing);
      expect(find.text('+ ₹462.50'), findsOneWidget);
      await completeSale(tester);
      await tester.pumpAndSettle();
      final sale = h.sales.sales.single;
      expect(sale.amountPaid, 18500);
      expect(sale.cardCharge, 462.5);
      expect(sale.balanceDue, 0);
    });

    testWidgets('a credit card takes its own rate; cash takes none', (
      tester,
    ) async {
      final (h, _) = await cardBill(tester);
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await pickPhoneAndCard(tester);
      await tester.tap(find.byKey(const Key('sale-card-Credit')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-fill-exact')));
      await tester.tap(find.byKey(const Key('sale-fill-exact')));
      await tester.pumpAndSettle();
      expect(find.text('Card charge (Credit card 1.5%)'), findsOneWidget);
      expect(find.text('+ ₹277.50'), findsOneWidget);
      // Back to cash: no card question, no charge.
      final cash = find.byKey(const Key('sale-method-Cash'));
      await reveal(tester, cash);
      await tester.ensureVisible(cash);
      await tester.tap(cash);
      await tester.pumpAndSettle();
      expect(find.text('Which card?'), findsNothing);
      expect(find.byKey(const Key('sale-card-charge')), findsNothing);
      await completeSale(tester);
      await tester.pumpAndSettle();
      final sale = h.sales.sales.single;
      expect(sale.cardCharge, 0);
      expect(sale.cardKind, '');
    });

    testWidgets('the bottom bar names a way to pay only once it is picked '
        '(R-152)', (tester) async {
      final settings = InMemorySettingsStore();
      addTearDown(settings.dispose);
      await pumpSales(tester, const SaleForm(), settings: settings);
      await reveal(tester, find.byKey(const Key('sale-next')));
      await tester.tap(find.byKey(const Key('sale-next')));
      await tester.pumpAndSettle();
      expect(find.textContaining(' · Cash'), findsNothing);
      final cash = find.byKey(const Key('sale-method-Cash'));
      await reveal(tester, cash);
      await tester.tap(cash);
      await tester.pumpAndSettle();
      expect(find.textContaining(' · Cash'), findsOneWidget);
    });

    testWidgets('no rate set: no card question and no charge', (tester) async {
      final settings = InMemorySettingsStore();
      addTearDown(settings.dispose);
      await pumpSales(tester, const SaleForm(), settings: settings);
      await pickPhoneAndCard(tester);
      expect(find.text('Which card?'), findsNothing);
      expect(find.byKey(const Key('sale-card-charge')), findsNothing);
    });

    testWidgets('a split charges only the card part', (tester) async {
      final (h, _) = await cardBill(tester);
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await pickPhoneAndCard(tester);
      final split = find.byKey(const Key('sale-method-Split'));
      await reveal(tester, split);
      await tester.ensureVisible(split);
      await tester.tap(split);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('sale-splitCash')), '8500');
      // The card part as the machine took it: ₹10,000 of goods + ₹250.
      await tester.enterText(find.byKey(const Key('sale-splitCard')), '10250');
      await tester.tap(find.byKey(const Key('split-done')));
      await tester.pumpAndSettle();
      expect(find.text('+ ₹250'), findsOneWidget);
      expect(find.byKey(const Key('sale-card-change')), findsNothing);
      await completeSale(tester);
      await tester.pumpAndSettle();
      final sale = h.sales.sales.single;
      expect(sale.cardCharge, 250);
      expect(sale.paidBy, {'Cash': 8500, 'Card': 10000});
      expect(sale.balanceDue, 0);
    });

    testWidgets('the bill part typed in a split, or part of the bill by card: '
        'the charge is on what was typed', (tester) async {
      final (h, _) = await cardBill(tester);
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await pickPhoneAndCard(tester);
      await reveal(tester, find.byKey(const Key('sale-paid')));
      await tester.enterText(find.byKey(const Key('sale-paid')), '5000');
      await tester.pumpAndSettle();
      expect(find.text('On the card machine: ₹5,125'), findsOneWidget);
      final split = find.byKey(const Key('sale-method-Split'));
      await reveal(tester, split);
      await tester.ensureVisible(split);
      await tester.tap(split);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('sale-splitCash')), '8500');
      await tester.enterText(find.byKey(const Key('sale-splitCard')), '10000');
      await tester.tap(find.byKey(const Key('split-done')));
      await tester.pumpAndSettle();
      expect(find.text('On the card machine: ₹10,250'), findsOneWidget);
      // The bill's own summary says the card's part too, not the whole bill
      // (R-98).
      await reveal(tester, find.byKey(const Key('sale-sum-card')));
      expect(
        find.descendant(
          of: find.byKey(const Key('sale-sum-card')),
          matching: find.text('₹10,250'),
        ),
        findsOneWidget,
      );
      expect(find.text('Change to give back'), findsNothing);
      await completeSale(tester);
      await tester.pumpAndSettle();
      final sale = h.sales.sales.single;
      expect(sale.paidBy, {'Cash': 8500, 'Card': 10000});
      expect(sale.cardCharge, 250);
    });

    testWidgets("a financed bill's down payment by card is charged; by cash "
        'it is not', (tester) async {
      final (h, _) = await cardBill(tester);
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await pickPhoneAndCard(tester);
      final finance = find.byKey(const Key('sale-method-Finance'));
      await reveal(tester, finance);
      await tester.ensureVisible(finance);
      await tester.tap(finance);
      await tester.pumpAndSettle();
      // The company is tapped (flow review 24).
      for (final k in ['sale-finance-arrow', 'sale-finance-Bajaj Finance']) {
        final f = find.byKey(Key(k));
        await reveal(tester, f);
        await tester.tap(f);
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byKey(const Key('sale-down-amount')), '4000');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sale-card-charge')), findsNothing);
      final down = find.byKey(const Key('sale-down-Card'));
      await reveal(tester, down);
      await tester.ensureVisible(down);
      await tester.tap(down);
      await tester.pumpAndSettle();
      final done = find.byKey(const Key('finance-done'));
      await tester.ensureVisible(done);
      await tester.tap(done);
      await tester.pumpAndSettle();
      expect(find.text('Which card?'), findsOneWidget);
      expect(find.text('+ ₹100'), findsOneWidget);
      expect(find.text('On the card machine: ₹4,100'), findsOneWidget);
      await completeSale(tester);
      await tester.pumpAndSettle();
      final sale = h.sales.sales.single;
      expect(sale.paidBy, {'Card': 4000});
      expect(sale.amountPaid, 4000);
      expect(sale.cardCharge, 100);
      expect(sale.balanceDue, 0);
    });

    // The owner's pick C (2026-12-23): Finance is one choice, its companies
    // in a box to search in or open.
    Future<void> tapKey(WidgetTester tester, String key) async {
      final f = find.byKey(Key(key));
      await reveal(tester, f);
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<Harness> financeBill(WidgetTester tester) async {
      final (h, _) = await cardBill(tester);
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await pickPhoneAndCard(tester);
      expect(find.byKey(const Key('sale-finance-company')), findsNothing);
      await tapKey(tester, 'sale-method-Finance');
      // No company picked for them (flow review 24): tapped here.
      await tapKey(tester, 'sale-finance-arrow');
      await tapKey(tester, 'sale-finance-Bajaj Finance');
      return h;
    }

    testWidgets('Finance: the company is found by typing, and is what the '
        'bill is saved under; the line and the sum say what it pays', (
      tester,
    ) async {
      final h = await financeBill(tester);
      expect(find.byKey(const Key('sale-method-Bajaj Finance')), findsNothing);
      await tapKey(tester, 'sale-finance-search');
      await tester.enterText(
        find.byKey(const Key('sale-finance-search')),
        'sam',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sale-finance-TVS Credit')), findsNothing);
      await tapKey(tester, 'sale-finance-Samsung Finance');
      expect(
        find.byKey(const Key('sale-finance-Samsung Finance')),
        findsNothing,
      );
      expect(find.text('Samsung Finance'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('sale-down-amount')), '4000');
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Samsung Finance pays the rest: ₹14,500. The customer owes nothing.',
        ),
        findsOneWidget,
      );
      await tapKey(tester, 'finance-done');
      expect(find.text('Samsung Finance pays'), findsOneWidget);
      expect(find.text('Worth a look'), findsNothing);
      expect(find.textContaining('recorded as fully paid'), findsNothing);
      // Cash and back: the company is remembered on this form.
      await tapKey(tester, 'sale-method-Cash');
      expect(find.byKey(const Key('sale-sum-finance')), findsNothing);
      await tapKey(tester, 'sale-method-Finance');
      // How the down payment came in is tapped, never assumed.
      await tapKey(tester, 'sale-down-Cash');
      await tapKey(tester, 'finance-done');
      await completeSale(tester);
      await tester.pumpAndSettle();
      final sale = h.sales.sales.single;
      expect(sale.paymentMethod, 'Samsung Finance');
      expect(sale.paidBy, {'Cash': 4000});
      expect(sale.balanceDue, 0);
    });

    testWidgets('the arrow opens every company with no keyboard; leaving the '
        'box without a pick keeps the company', (tester) async {
      await financeBill(tester);
      await tapKey(tester, 'sale-finance-arrow');
      expect(tester.testTextInput.isVisible, isFalse);
      for (final c in kFinanceProviders) {
        expect(find.byKey(Key('sale-finance-$c')), findsOneWidget);
      }
      await tapKey(tester, 'sale-finance-arrow');
      expect(find.byKey(const Key('sale-finance-TVS Credit')), findsNothing);
      await tapKey(tester, 'sale-finance-search');
      await tester.enterText(
        find.byKey(const Key('sale-finance-search')),
        'zzz',
      );
      await tester.pumpAndSettle();
      expect(find.text('No company found'), findsOneWidget);
      await tapKey(tester, 'sale-down-amount');
      expect(find.text('No company found'), findsNothing);
      expect(find.text('Bajaj Finance'), findsOneWidget);
    });

    testWidgets('the whole bill typed as the down payment: said, and the '
        'sale still goes through', (tester) async {
      final h = await financeBill(tester);
      await tester.enterText(
        find.byKey(const Key('sale-down-amount')),
        '18500',
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Bajaj Finance pays ₹0.'), findsOneWidget);
      // How the down payment came in is tapped, never assumed.
      await tapKey(tester, 'sale-down-Cash');
      await tapKey(tester, 'finance-done');
      await completeSale(tester);
      await tester.pumpAndSettle();
      expect(h.sales.sales.single.paymentMethod, 'Bajaj Finance');
    });

    testWidgets('a down payment split in cash and UPI is kept as two parts; '
        'a down payment typed with no way picked is asked about', (
      tester,
    ) async {
      final h = await financeBill(tester);
      await tester.enterText(find.byKey(const Key('sale-down-amount')), '4000');
      await tester.pumpAndSettle();
      await tapKey(tester, 'finance-done');
      // Nothing picked for the down payment: Complete asks.
      await reveal(tester, find.text('Complete sale'));
      await tester.tap(find.text('Complete sale'));
      await tester.pumpAndSettle();
      expect(h.sales.sales, isEmpty);
      expect(find.text('Pick how it was paid'), findsWidgets);
      // Split (change A): what was typed starts as the cash part.
      await tapKey(tester, 'sale-finance');
      await tapKey(tester, 'sale-down-Split');
      expect(find.byKey(const Key('sale-down-amount')), findsNothing);
      final cash = find.byKey(const Key('sale-down-split-Cash'));
      expect(tester.widget<TextField>(cash).controller!.text, '4,000');
      await tester.enterText(cash, '3000');
      await tester.enterText(
        find.byKey(const Key('sale-down-split-UPI')),
        '1000',
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'finance-done');
      await completeSale(tester);
      await tester.pumpAndSettle();
      final sale = h.sales.sales.single;
      expect(sale.paymentMethod, 'Bajaj Finance');
      expect(sale.paidBy, {'Cash': 3000, 'UPI': 1000});
      expect(sale.amountPaid, 4000);
    });

    testWidgets('a draft on finance opens on Finance with its company, loan '
        'number and down payment', (tester) async {
      await cardBill(
        tester,
        existing: Sale(
          id: 'd-2',
          customerId: 'c-1',
          customerName: 'Ramesh K',
          customerPhone: '9876543210',
          items: const [SaleItem(description: 'Cover', unitPrice: 1000)],
          paymentMethod: 'TVS Credit',
          amountPaid: 300,
          paidBy: const {'UPI': 300},
          financeRef: 'LN-7',
        ),
      );
      await tapKey(tester, 'sale-next');
      expect(
        tester.widget<PayTiles>(find.byKey(const Key('sale-method'))).picked,
        'Finance',
      );
      String box(String key) =>
          tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
      await tapKey(tester, 'sale-finance');
      expect(box('sale-finance-search'), 'TVS Credit');
      expect(box('sale-down-amount'), '300');
      expect(box('sale-finance-ref'), 'LN-7');
    });

    testWidgets('a balance collected later by card, on the bill page', (
      tester,
    ) async {
      final settings = InMemorySettingsStore();
      addTearDown(settings.dispose);
      await settings.setCardCharges(
        debitPct: 2.5,
        creditPct: 1.5,
        refundOnCancel: true,
      );
      final h = await pumpSales(
        tester,
        const Scaffold(body: SaleDetailScreen(id: 'a')),
        settings: settings,
        seed: [_completed(id: 'a', total: 1000, paid: 0)],
        isAdmin: true,
      );
      final collect = find.textContaining('Collect').first;
      await reveal(tester, collect);
      await tester.tap(collect);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('collect-amount')), '400');
      await tester.tap(find.byKey(const Key('collect-method-Card')));
      await tester.pumpAndSettle();
      // Which card is tapped (owner, 2026-12-24): no charge until then.
      expect(find.text('+ ₹10'), findsNothing);
      await tester.tap(find.byKey(const Key('collect-card-Debit')));
      await tester.pumpAndSettle();
      expect(find.text('+ ₹10'), findsOneWidget);
      await tester.tap(find.byKey(const Key('collect-card-Credit')));
      await tester.pumpAndSettle();
      expect(find.text('+ ₹6'), findsOneWidget);
      expect(find.text('₹406'), findsOneWidget);
      await tester.tap(find.byKey(const Key('collect-confirm')));
      await tester.pumpAndSettle();
      final sale = h.sales.byId('a')!;
      expect(sale.balanceDue, 600);
      expect(sale.collections.single.charge, 6);
      expect(sale.collections.single.cardKind, 'Credit');
      expect(find.text('Card charge (Credit card 1.5%)'), findsOneWidget);
    });

    testWidgets('Collect split in cash and UPI: two collections on the bill, '
        'the rest stays due (change A)', (tester) async {
      final h = await pumpSales(
        tester,
        const Scaffold(body: SaleDetailScreen(id: 'a')),
        seed: [_completed(id: 'a', total: 1000, paid: 0)],
        isAdmin: true,
      );
      final collect = find.textContaining('Collect').first;
      await reveal(tester, collect);
      await tester.tap(collect);
      await tester.pumpAndSettle();
      final split = find.byKey(const Key('collect-method-Split'));
      await tester.ensureVisible(split);
      await tester.tap(split);
      await tester.pumpAndSettle();
      // The one amount box gives way to a Cash box and a UPI box.
      expect(find.byKey(const Key('collect-amount')), findsNothing);
      await tester.enterText(
        find.byKey(const Key('collect-split-Cash')),
        '400',
      );
      await tester.enterText(find.byKey(const Key('collect-split-UPI')), '200');
      await tester.pumpAndSettle();
      expect(find.text('₹400 stays due.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('collect-confirm')));
      await tester.pumpAndSettle();
      final sale = h.sales.byId('a')!;
      expect(sale.balanceDue, 400);
      expect(
        [for (final c in sale.collections) (c.method, c.amount)],
        [('Cash', 400), ('UPI', 200)],
      );
    });

    testWidgets('a split that clears the bill with no internet keeps neither '
        'half; one that leaves some owed is taken (R-144)', (tester) async {
      ShopOnline.offline.value = true;
      addTearDown(() => ShopOnline.offline.value = false);
      final h = await pumpSales(
        tester,
        const Scaffold(body: SaleDetailScreen(id: 'a')),
        seed: [_completed(id: 'a', total: 1000, paid: 0)],
        isAdmin: true,
      );
      Future<void> split(String cash, String upi) async {
        final collect = find.textContaining('Collect').first;
        await reveal(tester, collect);
        await tester.tap(collect);
        await tester.pumpAndSettle();
        final way = find.byKey(const Key('collect-method-Split'));
        await tester.ensureVisible(way);
        await tester.tap(way);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('collect-split-Cash')),
          cash,
        );
        await tester.enterText(find.byKey(const Key('collect-split-UPI')), upi);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('collect-confirm')));
        await tester.pumpAndSettle();
      }

      await split('400', '600');
      expect(h.sales.byId('a')!.collections, isEmpty);
      expect(h.sales.byId('a')!.balanceDue, 1000);
      expect(find.textContaining('needs internet'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await split('400', '200');
      expect(h.sales.byId('a')!.balanceDue, 400);
    });

    testWidgets('an edited bill loads its card back and keeps its rate', (
      tester,
    ) async {
      final draft = Sale(
        id: 'd-1',
        customerId: 'c-1',
        customerName: 'Ramesh K',
        customerPhone: '9876543210',
        items: const [SaleItem(description: 'Cover', unitPrice: 1000)],
        paymentMethod: 'Card',
        amountPaid: 1000,
        paidBy: const {'Card': 1000},
        cardCharge: 20,
        cardKind: 'Credit',
        cardChargePct: 2,
      );
      final (h, settings) = await cardBill(tester, existing: draft);
      await reveal(tester, find.byKey(const Key('sale-next')));
      await tester.tap(find.byKey(const Key('sale-next')));
      await tester.pumpAndSettle();
      // The rate in Settings moved since; the bill keeps its own 2%.
      expect(find.text('Credit card · 2%'), findsOneWidget);
      expect(find.text('Card charge (Credit card 2%)'), findsOneWidget);
      expect(find.text('+ ₹20'), findsOneWidget);
      // The paid box shows the bill's part; the machine took ₹20 more.
      expect(find.text('On the card machine: ₹1,020'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('sale-paid')))
            .controller!
            .text,
        '1,000',
      );
      // Debit: today's rate.
      await reveal(tester, find.byKey(const Key('sale-card-Debit')));
      await tester.tap(find.byKey(const Key('sale-card-Debit')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-fill-exact')));
      await tester.tap(find.byKey(const Key('sale-fill-exact')));
      await tester.pumpAndSettle();
      expect(find.text('+ ₹25'), findsOneWidget);
      expect(settings.settings.cardDebitPct, 2.5);
      // Changed to cash and saved: the charge comes off the bill.
      final cash = find.byKey(const Key('sale-method-Cash'));
      await reveal(tester, cash);
      await tester.ensureVisible(cash);
      await tester.tap(cash);
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-fill-exact')));
      await tester.tap(find.byKey(const Key('sale-fill-exact')));
      await tester.pumpAndSettle();
      await completeSale(tester);
      await tester.pumpAndSettle();
      final saved = h.sales.sales.single;
      expect(saved.paymentMethod, 'Cash');
      expect(saved.cardCharge, 0);
      expect(saved.cardKind, '');
      expect(saved.cardChargePct, 0);
    });
  });

  group('a typed line', () {
    testWidgets('goes on the bill and touches no stock', (tester) async {
      final h = await pumpSales(tester, const SaleForm());
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-line')));
      await tester.tap(find.byKey(const Key('sale-add-line')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('line-description')));
      await tester.enterText(
        find.byKey(const Key('line-description')),
        'Fitting charge',
      );
      await reveal(tester, find.byKey(const Key('line-price')));
      await tester.enterText(find.byKey(const Key('line-price')), '200');
      await reveal(tester, find.widgetWithText(FilledButton, 'Add'));
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-paid')));
      await tester.enterText(find.byKey(const Key('sale-paid')), '200');
      await tester.pumpAndSettle();
      await completeSale(tester);
      await tester.pumpAndSettle();

      expect(h.sales.sales.single.completed, isTrue);
      expect(h.stock.byId('sh-1')!.isSellable, isTrue);
    });
  });

  // Owner, 2026-12-24: the camera stays open, every scan goes onto the bill,
  // Done closes it; the scan button sits in the stock and product search.
  group('scanning onto the bill', () {
    tearDown(() => debugScanManyCodes = null);

    const glass = Product(
      id: 'p-g',
      name: 'Tempered glass',
      sku: 'TG-01',
      costPrice: 45,
      sellingPrice: 199,
      stockCount: 2,
    );

    Future<Sale> keepDraft(WidgetTester tester, Harness h) async {
      await reveal(tester, find.byKey(const Key('form-more')));
      await tester.tap(find.byKey(const Key('form-more')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep as draft'));
      await tester.pumpAndSettle();
      return h.sales.sales.single;
    }

    testWidgets('several phones and products in one go; the same product '
        'again is one more piece', (tester) async {
      final h = await pumpSales(
        tester,
        const SaleForm(),
        devices: [
          _device('sh-1'),
          _device('sh-3').copyWith(imei: '356938035643809'),
        ],
        productSeed: const [glass],
      );
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      debugScanManyCodes = [
        '354879104523681',
        'TG-01',
        '356938035643809',
        'TG-01',
      ];
      await reveal(tester, find.byKey(const Key('sale-scan')));
      await tester.tap(find.byKey(const Key('sale-scan')));
      await tester.pumpAndSettle();

      final bill = await keepDraft(tester, h);
      final phones = bill.items.where((i) => i.source == LineSource.secondHand);
      expect(phones.map((i) => i.recordId), unorderedEquals(['sh-1', 'sh-3']));
      final products = bill.items.where((i) => i.source == LineSource.product);
      expect(products.single.recordId, 'p-g');
      expect(products.single.quantity, 2);
    });

    testWidgets('a phone scanned twice goes on once; a product never past '
        'its shelf; an unknown code adds nothing', (tester) async {
      final h = await pumpSales(
        tester,
        const SaleForm(),
        devices: [_device('sh-1')],
        productSeed: const [glass],
      );
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      debugScanManyCodes = [
        '354879104523681',
        '354879104523681',
        'TG-01',
        'TG-01',
        'TG-01',
        'NOPE-123',
      ];
      await reveal(tester, find.byKey(const Key('sale-scan')));
      await tester.tap(find.byKey(const Key('sale-scan')));
      await tester.pumpAndSettle();

      final bill = await keepDraft(tester, h);
      expect(
        bill.items.where((i) => i.source == LineSource.secondHand),
        hasLength(1),
      );
      final glassLine = bill.items.singleWhere(
        (i) => i.source == LineSource.product,
      );
      expect(glassLine.quantity, 2);
      expect(bill.items, hasLength(2));
    });

    testWidgets('the stock search has a scan button that opens the camera', (
      tester,
    ) async {
      final h = await pumpSales(
        tester,
        const SaleForm(),
        devices: [_device('sh-1')],
      );
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-stock')));
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pick-stock-scan')), findsOneWidget);
      debugScanManyCodes = ['354879104523681'];
      await tester.tap(find.byKey(const Key('pick-stock-scan')));
      await tester.pumpAndSettle();
      // The list closed; the phone is on the bill.
      expect(find.byKey(const Key('pick-stock-search')), findsNothing);
      final bill = await keepDraft(tester, h);
      expect(bill.items.single.recordId, 'sh-1');
    });

    testWidgets('the product search has one too', (tester) async {
      final h = await pumpSales(
        tester,
        const SaleForm(),
        productSeed: const [glass],
      );
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-product')));
      await tester.tap(find.byKey(const Key('sale-add-product')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pick-product-scan')), findsOneWidget);
      debugScanManyCodes = ['TG-01'];
      await tester.tap(find.byKey(const Key('pick-product-scan')));
      await tester.pumpAndSettle();
      final bill = await keepDraft(tester, h);
      expect(bill.items.single.recordId, 'p-g');
      expect(bill.items.single.quantity, 1);
    });
  });

  group('the product picker', () {
    Product prod({
      String id = 'p-1',
      String name = 'Tempered glass',
      int count = 10,
    }) => Product(
      id: id,
      name: name,
      brand: 'Spigen',
      category: 'Screen guard',
      costPrice: 45,
      sellingPrice: 199,
      stockCount: count,
      reorderLevel: 4,
    );

    testWidgets('offers only what is on the shelf, and says why the rest is '
        'not', (tester) async {
      await pumpSales(
        tester,
        const SaleForm(),
        productSeed: [
          prod(),
          prod(id: 'p-2', name: 'Cable', count: 0),
        ],
      );
      await reveal(tester, find.byKey(const Key('sale-add-product')));
      await tester.tap(find.byKey(const Key('sale-add-product')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pick-product-p-1')), findsOneWidget);
      // Shown, not absent: a product that does not appear is one somebody
      // adds a second record for.
      expect(find.byKey(const Key('pick-product-p-2')), findsNothing);
      expect(find.text('None on the shelf'), findsOneWidget);
    });

    testWidgets('a category row narrows the products', (tester) async {
      await pumpSales(
        tester,
        const SaleForm(),
        productSeed: [
          prod(),
          prod(id: 'p-3', name: 'Probe Cable').copyWith(category: 'Cable'),
        ],
      );
      await reveal(tester, find.byKey(const Key('sale-add-product')));
      await tester.tap(find.byKey(const Key('sale-add-product')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-category-Cable')));
      await tester.tap(find.byKey(const Key('pick-category-Cable')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pick-product-p-1')), findsNothing);
      expect(find.byKey(const Key('pick-product-p-3')), findsOneWidget);
    });

    testWidgets('the product picker searches too', (tester) async {
      await pumpSales(
        tester,
        const SaleForm(),
        productSeed: [
          prod(),
          prod(id: 'p-3', name: 'Probe Cable'),
        ],
      );
      await reveal(tester, find.byKey(const Key('sale-add-product')));
      await tester.tap(find.byKey(const Key('sale-add-product')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-product-search')));
      await tester.enterText(
        find.byKey(const Key('pick-product-search')),
        'probe',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pick-product-p-1')), findsNothing);
      expect(find.byKey(const Key('pick-product-p-3')), findsOneWidget);
    });

    testWidgets('a product line goes on the bill and moves nothing yet', (
      tester,
    ) async {
      final h = await pumpSales(
        tester,
        const SaleForm(),
        productSeed: [prod()],
      );
      await reveal(tester, find.byKey(const Key('sale-add-product')));
      await tester.tap(find.byKey(const Key('sale-add-product')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-product-p-1')));
      await tester.tap(find.byKey(const Key('pick-product-p-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-product-quantity')));
      await tester.enterText(
        find.byKey(const Key('sale-product-quantity')),
        '3',
      );
      await reveal(tester, find.byKey(const Key('sale-quantity-add')));
      await tester.tap(find.byKey(const Key('sale-quantity-add')));
      await tester.pumpAndSettle();

      expect(find.textContaining('₹199 × 3'), findsOneWidget);
      // Nothing moves until Complete.
      expect(h.products.byId('p-1')!.stockCount, 10);
    });

    testWidgets('more than the shelf holds is said, not quietly cut down', (
      tester,
    ) async {
      // Finding out after the customer has been told a total is the wrong
      // moment.
      final h = await pumpSales(
        tester,
        const SaleForm(),
        productSeed: [prod(count: 2)],
      );
      await reveal(tester, find.byKey(const Key('sale-add-product')));
      await tester.tap(find.byKey(const Key('sale-add-product')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-product-p-1')));
      await tester.tap(find.byKey(const Key('pick-product-p-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-product-quantity')));
      await tester.enterText(
        find.byKey(const Key('sale-product-quantity')),
        '99',
      );
      await reveal(tester, find.byKey(const Key('sale-quantity-add')));
      await tester.tap(find.byKey(const Key('sale-quantity-add')));
      await tester.pumpAndSettle();
      expect(find.text('Only 2 left — that is all there is'), findsOneWidget);
      expect(find.textContaining('₹199 ×'), findsNothing);

      await reveal(tester, find.byKey(const Key('sale-product-quantity')));
      await tester.enterText(
        find.byKey(const Key('sale-product-quantity')),
        '2',
      );
      await reveal(tester, find.byKey(const Key('sale-quantity-add')));
      await tester.tap(find.byKey(const Key('sale-quantity-add')));
      await tester.pumpAndSettle();
      expect(find.textContaining('₹199 × 2'), findsOneWidget);
      expect(h.products.byId('p-1')!.stockCount, 2);

      // Added again, the picker counts what the bill already takes.
      await reveal(tester, find.byKey(const Key('sale-add-product')));
      await tester.tap(find.byKey(const Key('sale-add-product')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pick-product-p-1')), findsNothing);
      expect(find.text('All of it is already on this bill'), findsOneWidget);
    });

    testWidgets('completing takes the quantity off the shelf', (tester) async {
      final h = await pumpSales(
        tester,
        const SaleForm(),
        productSeed: [prod()],
      );
      await addCustomer(tester, 'sale', phone: '9876543210');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-add-product')));
      await tester.tap(find.byKey(const Key('sale-add-product')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('pick-product-p-1')));
      await tester.tap(find.byKey(const Key('pick-product-p-1')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-product-quantity')));
      await tester.enterText(
        find.byKey(const Key('sale-product-quantity')),
        '3',
      );
      await reveal(tester, find.byKey(const Key('sale-quantity-add')));
      await tester.tap(find.byKey(const Key('sale-quantity-add')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('sale-paid')));
      await tester.enterText(find.byKey(const Key('sale-paid')), '597');
      await tester.pumpAndSettle();
      await completeSale(tester);
      await tester.pumpAndSettle();

      expect(h.products.byId('p-1')!.stockCount, 7);
      expect(h.sales.sales.single.completed, isTrue);
      expect(h.products.history('p-1').first.kind.name, 'sold');
    });
  });

  group('the bill detail', () {
    testWidgets(
      'a financed bill shows no balance — the customer owes nothing',
      (tester) async {
        await pumpSales(
          tester,
          const SaleDetailScreen(id: 's-1'),
          seed: [_completed(total: 18500, paid: 2000, method: 'Bajaj Finance')],
        );
        expect(
          find.text('nothing — financed through Bajaj Finance'),
          findsOneWidget,
        );
        expect(find.textContaining('Collect'), findsNothing);
      },
    );

    testWidgets('the foot of the bill page: one main button and More, in '
        'every state a bill can be in', (tester) async {
      final states = <String, Sale>{
        'draft': Sale(
          id: 's-1',
          customerName: 'Ramesh K',
          customerPhone: '9876543210',
          items: const [SaleItem(description: 'Guard', unitPrice: 390)],
          paymentMethod: 'UPI',
          status: SaleStatus.draft,
        ),
        'owing': _completed(total: 1000, paid: 400),
        'paid': _completed(total: 1000, paid: 1000),
        'cancelled': _completed(
          total: 1000,
          paid: 1000,
        ).copyWith(status: SaleStatus.cancelled),
      };
      for (final e in states.entries) {
        await pumpSales(
          tester,
          const SaleDetailScreen(id: 's-1'),
          seed: [e.value],
          isAdmin: true,
        );
        if (e.key == 'cancelled') {
          // Nothing is next for a cancelled bill, and nothing is offered.
          expect(find.byKey(const Key('bill-more')), findsNothing);
          expect(
            find.descendant(
              of: find.byKey(const Key('bill-actions')),
              matching: find.bySubtype<ButtonStyleButton>(),
            ),
            findsNothing,
          );
        } else {
          expectButtonBudget(
            tester,
            bar: 'bill-actions',
            more: 'bill-more',
            reason: e.key,
          );
        }
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('the payments are listed one by one: each way it was split, '
        'later collections with their day, what is still owed', (tester) async {
      await pumpSales(
        tester,
        const SaleDetailScreen(id: 's-1'),
        seed: [
          _completed(total: 1000, paid: 700).copyWith(
            paidBy: {'Cash': 300, 'UPI': 200},
            collections: [
              Collection(amount: 200, method: 'Cash', at: DateTime(2026, 3, 3)),
            ],
          ),
        ],
      );
      final card = find.byKey(const Key('bill-payments'));
      expect(card, findsOneWidget);
      for (final text in [
        'Paid at the counter',
        'Collected later',
        'Cash · 03/03/2026',
        '₹300',
        '₹200',
        'Paid in total',
        '₹700',
        'Still to collect',
        '₹300',
      ]) {
        expect(
          find.descendant(of: card, matching: find.text(text)),
          findsWidgets,
          reason: text,
        );
      }
    });

    testWidgets('a card charge is in the payments list, so it adds up to what '
        'the card machine took', (tester) async {
      await pumpSales(
        tester,
        const SaleDetailScreen(id: 's-1'),
        seed: [
          _completed(
            total: 1000,
            paid: 1000,
            method: 'Card',
          ).copyWith(cardCharge: 25, cardKind: 'Debit', cardChargePct: 2.5),
        ],
      );
      final card = find.byKey(const Key('bill-payments'));
      for (final text in ['Card charge (Debit card 2.5%)', '₹25', '₹1,025']) {
        expect(
          find.descendant(of: card, matching: find.text(text)),
          findsWidgets,
          reason: text,
        );
      }
      expect(find.text('Still to collect'), findsNothing);
    });

    testWidgets('a bill paid in one go shows the method and the day', (
      tester,
    ) async {
      await pumpSales(
        tester,
        const SaleDetailScreen(id: 's-1'),
        seed: [_completed(total: 1000, paid: 1000, method: 'UPI')],
      );
      final card = find.byKey(const Key('bill-payments'));
      expect(
        find.descendant(of: card, matching: find.text('UPI · 01/03/2026')),
        findsOneWidget,
      );
      expect(find.text('Still to collect'), findsNothing);
    });

    testWidgets('a financed bill shows its loan number, as the printed bill '
        'does (fix prompt 113, A6)', (tester) async {
      await pumpSales(
        tester,
        const SaleDetailScreen(id: 's-1'),
        seed: [
          _completed(
            total: 18500,
            paid: 2000,
            method: 'Bajaj Finance',
          ).copyWith(financeRef: 'BFL12345'),
        ],
      );
      expect(find.text('Loan / App No'), findsOneWidget);
      expect(find.text('BFL12345'), findsOneWidget);
    });

    testWidgets('a bill that is not financed has no such row', (tester) async {
      await pumpSales(
        tester,
        const SaleDetailScreen(id: 's-1'),
        seed: [_completed(total: 1000, paid: 1000)],
      );
      expect(find.text('Loan / App No'), findsNothing);
    });

    testWidgets('staff are not shown Collect, which only the owner may do', (
      tester,
    ) async {
      final h = await pumpSales(
        tester,
        const SaleDetailScreen(id: 's-1'),
        seed: [_completed(total: 1000, paid: 400)],
      );
      // As on the repair page (flow review 46): no button that only says
      // no. The bill's own step is printing it.
      expect(find.text('Collect ₹600'), findsNothing);
      expect(find.byKey(const Key('bill-collect')), findsNothing);
      expect(h.sales.byId('s-1')!.amountPaid, 400);
    });

    testWidgets('an admin collects, and part payments are fine', (
      tester,
    ) async {
      final h = await pumpSales(
        tester,
        const SaleDetailScreen(id: 's-1'),
        seed: [_completed(total: 1000, paid: 400)],
        isAdmin: true,
      );
      await reveal(tester, find.text('Collect ₹600'));
      await tester.tap(find.text('Collect ₹600'));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('collect-amount')));
      await tester.enterText(find.byKey(const Key('collect-amount')), '200');
      // How it came in is tapped (owner, 2026-12-24).
      await tester.tap(find.byKey(const Key('collect-method-Cash')));
      await tester.pumpAndSettle();
      await reveal(tester, find.widgetWithText(FilledButton, 'Collect'));
      await tester.tap(find.widgetWithText(FilledButton, 'Collect'));
      await tester.pumpAndSettle();

      expect(h.sales.byId('s-1')!.balanceDue, 400);
      expect(find.textContaining('₹400 still owed'), findsOneWidget);
    });

    testWidgets('collecting more than is owed is refused', (tester) async {
      final h = await pumpSales(
        tester,
        const SaleDetailScreen(id: 's-1'),
        seed: [_completed(total: 1000, paid: 400)],
        isAdmin: true,
      );
      await reveal(tester, find.text('Collect ₹600'));
      await tester.tap(find.text('Collect ₹600'));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('collect-amount')));
      await tester.enterText(find.byKey(const Key('collect-amount')), '5000');
      await reveal(tester, find.widgetWithText(FilledButton, 'Collect'));
      await tester.tap(find.widgetWithText(FilledButton, 'Collect'));
      await tester.pumpAndSettle();

      expect(find.textContaining('more than is owed'), findsOneWidget);
      expect(h.sales.byId('s-1')!.amountPaid, 400);
    });

    testWidgets('a missing sale is said so', (tester) async {
      await pumpSales(tester, const SaleDetailScreen(id: 'nope'));
      expect(find.text('No sale nope'), findsOneWidget);
    });
  });

  group('due payments', () {
    testWidgets('a financed sale is never on the list', (tester) async {
      await pumpSales(
        tester,
        const DuePaymentsScreen(),
        seed: [_completed(total: 18500, paid: 0, method: 'Bajaj Finance')],
      );
      // No customer card: the customer owes nothing. What the finance
      // company owes is its own card (owner, 2026-12-24).
      expect(
        find.byWidgetPredicate((w) => '${w.key}'.contains('due-person-')),
        findsNothing,
      );
      expect(find.byKey(const Key('finance-to-receive')), findsOneWidget);
      expect(find.textContaining('Finance to receive'), findsOneWidget);
    });

    testWidgets('one customer with two bills is one row', (tester) async {
      await pumpSales(
        tester,
        const DuePaymentsScreen(),
        seed: [
          _completed(id: 'a', total: 1000, paid: 0),
          _completed(id: 'b', total: 500, paid: 100),
        ],
      );
      expect(find.text('Owed by 1 customer'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('due-total')),
          matching: find.text('₹1,400'),
        ),
        findsOneWidget,
      );
      expect(find.text('Ramesh K'), findsOneWidget);
      expect(find.textContaining('2 bills'), findsOneWidget);
    });

    ServiceOrder repairOwing(
      String id, {
      num credit = 600,
      String phone = '9876543210',
      String? customerId = 'c-1',
      String status = 'Completed',
    }) => ServiceOrder(
      id: id,
      orderNumber: 'RO-$id',
      customerId: customerId,
      customerName: 'Ramesh K',
      customerPhone: phone,
      brand: 'Honor',
      model: 'X9b',
      estimatedPrice: 1000,
      finalPrice: 1000,
      status: status,
      completedAt: DateTime(2026, 3, 1),
      creditLeft: credit,
    );

    testWidgets('a repair handed back with part unpaid is owed too, under '
        'its own heading on the person\'s card', (tester) async {
      await pumpSales(
        tester,
        const DuePaymentsScreen(),
        repairs: [repairOwing('r1')],
      );
      expect(find.text('Nothing is owed'), findsNothing);
      expect(find.text('Owed by 1 customer'), findsOneWidget);
      expect(find.byKey(const Key('repair-due-row-r1')), findsOneWidget);
      expect(find.text('RO-r1'), findsOneWidget);
    });

    testWidgets('one customer owing on a bill and a repair is one customer '
        'with one total, on one card with a way to their page', (tester) async {
      await pumpSales(
        tester,
        const DuePaymentsScreen(),
        seed: [_completed(id: 'a', total: 1000, paid: 0)],
        repairs: [repairOwing('r1')],
      );
      expect(find.text('Owed by 1 customer'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('due-total')),
          matching: find.text('₹1,600'),
        ),
        findsOneWidget,
      );
      final card = find.byKey(const Key('due-person-c-1'));
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('INV-20260304-001')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('RO-r1')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('₹1,600')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('due-open-c-1')), findsOneWidget);
    });

    testWidgets('the note about financed sales is behind the ? in the black '
        'box', (tester) async {
      await pumpSales(
        tester,
        const DuePaymentsScreen(),
        repairs: [repairOwing('r1')],
      );
      final note = find.textContaining('Financed sales are not here');
      expect(note, findsNothing);
      await tester.tap(find.byKey(const Key('due-help')));
      await tester.pumpAndSettle();
      expect(note, findsOneWidget);
    });

    testWidgets('slide right to call, left for one WhatsApp reminder naming '
        'the bill, the repair and the total', (tester) async {
      final opened = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async {
          if (call.method == 'launch') {
            opened.add((call.arguments as Map)['url'] as String);
          }
          return true;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          null,
        ),
      );
      await pumpSales(
        tester,
        const Scaffold(body: DuePaymentsScreen()),
        seed: [_completed(id: 'a', total: 1000, paid: 0)],
        repairs: [repairOwing('r1')],
      );
      // Only the person's part slides: not their bills, nor the buttons.
      for (final still in ['INV-20260304-001', 'RO-r1']) {
        await tester.drag(find.text(still), const Offset(200, 0));
        await tester.pumpAndSettle();
      }
      expect(opened, isEmpty);
      final name = find.text('Ramesh K');
      await tester.drag(name, const Offset(200, 0));
      await tester.pumpAndSettle();
      expect(opened.single, 'tel:9876543210');
      await tester.drag(name, const Offset(-200, 0));
      await tester.pumpAndSettle();
      final said = Uri.decodeFull(opened.last);
      for (final part in ['1,600', 'INV-20260304-001', 'RO-r1']) {
        expect(said, contains(part));
      }
    });

    testWidgets('Collect on a person\'s card pays the oldest first, through '
        'each bill and repair', (tester) async {
      final h = await pumpSales(
        tester,
        // A message at the foot needs a Scaffold, as in the app.
        const Scaffold(body: DuePaymentsScreen()),
        seed: [_completed(id: 'a', total: 1000, paid: 0)],
        repairs: [repairOwing('r1')],
        isAdmin: true,
      );
      await reveal(tester, find.byKey(const Key('due-collect-c-1')));
      await tester.tap(find.byKey(const Key('due-collect-c-1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('collect-all-amount')),
        '1200',
      );
      await tester.tap(find.byKey(const Key('collect-all-method-Cash')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('collect-all-confirm')));
      await tester.pumpAndSettle();
      // The bill and the repair are from the same day: the bill first.
      expect(h.sales.byId('a')!.balanceDue, 0);
      expect(find.textContaining('₹400 still owed'), findsOneWidget);
    });

    testWidgets('Collect all split in cash and UPI: the cash part goes on '
        'first, the UPI part from where it stopped (change A)', (tester) async {
      final h = await pumpSales(
        tester,
        const Scaffold(body: DuePaymentsScreen()),
        seed: [
          _completed(id: 'a', total: 1000, paid: 0),
          _completed(id: 'b', total: 1000, paid: 0),
        ],
        isAdmin: true,
      );
      await reveal(tester, find.byKey(const Key('due-collect-c-1')));
      await tester.tap(find.byKey(const Key('due-collect-c-1')));
      await tester.pumpAndSettle();
      final split = find.byKey(const Key('collect-all-method-Split'));
      await tester.ensureVisible(split);
      await tester.tap(split);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('collect-all-split-Cash')),
        '600',
      );
      await tester.enterText(
        find.byKey(const Key('collect-all-split-UPI')),
        '800',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('collect-all-confirm')));
      await tester.pumpAndSettle();
      final bills = [h.sales.byId('a')!, h.sales.byId('b')!];
      // Each part is its own collection: the first bill takes the cash and
      // the start of the UPI, the second the rest of the UPI.
      final taken = [
        for (final s in bills)
          [for (final c in s.collections) '${c.method} ${c.amount}'].join(', '),
      ]..sort();
      expect(taken, ['Cash 600, UPI 400', 'UPI 400']);
      expect(bills[0].balanceDue + bills[1].balanceDue, 600);
    });

    testWidgets('Collect by card: the charge shown is the one saved on the '
        'bills', (tester) async {
      final settings = InMemorySettingsStore();
      addTearDown(settings.dispose);
      await settings.setCardCharges(
        debitPct: 2.5,
        creditPct: 1.5,
        refundOnCancel: true,
      );
      final h = await pumpSales(
        tester,
        const Scaffold(body: DuePaymentsScreen()),
        settings: settings,
        seed: [
          _completed(id: 'a', total: 1000, paid: 0),
          _completed(id: 'b', total: 1000, paid: 0),
        ],
        isAdmin: true,
      );
      await reveal(tester, find.byKey(const Key('due-collect-c-1')));
      await tester.tap(find.byKey(const Key('due-collect-c-1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('collect-all-amount')),
        '1200',
      );
      await tester.tap(find.byKey(const Key('collect-all-method-Card')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('collect-all-card-Debit')));
      await tester.pumpAndSettle();
      expect(find.text('+ ₹30'), findsOneWidget);
      expect(find.text('₹1,230'), findsOneWidget);
      await tester.tap(find.byKey(const Key('collect-all-confirm')));
      await tester.pumpAndSettle();
      final a = h.sales.byId('a')!, b = h.sales.byId('b')!;
      expect(a.allCardCharge + b.allCardCharge, 30);
      expect(a.balanceDue + b.balanceDue, 800);
    });

    testWidgets('staff who may not collect are not offered Collect (R-143)', (
      tester,
    ) async {
      await pumpSales(
        tester,
        const Scaffold(body: DuePaymentsScreen()),
        seed: [_completed(id: 'a', total: 1000, paid: 0)],
      );
      await reveal(tester, find.byKey(const Key('due-open-c-1')));
      expect(find.byKey(const Key('due-collect-c-1')), findsNothing);
    });

    testWidgets('more than the person owes is refused in the sheet', (
      tester,
    ) async {
      final h = await pumpSales(
        tester,
        // A message at the foot needs a Scaffold, as in the app.
        const Scaffold(body: DuePaymentsScreen()),
        seed: [_completed(id: 'a', total: 1000, paid: 0)],
        isAdmin: true,
      );
      await reveal(tester, find.byKey(const Key('due-collect-c-1')));
      await tester.tap(find.byKey(const Key('due-collect-c-1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('collect-all-amount')),
        '5000',
      );
      await tester.tap(find.byKey(const Key('collect-all-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('collect-all-amount')), findsOneWidget);
      expect(h.sales.byId('a')!.balanceDue, 1000);
    });

    testWidgets('a repair that is not owing is not listed: handed back in '
        'full, or still on the bench', (tester) async {
      await pumpSales(
        tester,
        const DuePaymentsScreen(),
        repairs: [
          repairOwing('full', credit: 0),
          repairOwing('open', status: 'Ready'),
        ],
      );
      expect(find.text('Nothing is owed'), findsOneWidget);
    });

    testWidgets('a draft is not a debt', (tester) async {
      await pumpSales(
        tester,
        const DuePaymentsScreen(),
        seed: [
          Sale(
            id: 'd',
            customerId: 'c-1',
            customerPhone: '9876543210',
            items: const [SaleItem(description: 'Guard', unitPrice: 1000)],
          ),
        ],
      );
      expect(find.text('Nothing is owed'), findsOneWidget);
    });
  });

  testWidgets('a draft finished in place: the buttons are reported where they '
      'are drawn (report 3 #8)', (tester) async {
    final handle = tester.ensureSemantics();
    final draft = Sale(
      id: 's-1',
      customerName: 'Ramesh K',
      customerPhone: '9876543210',
      items: const [SaleItem(description: 'Guard', unitPrice: 390)],
      paymentMethod: 'UPI',
      status: SaleStatus.draft,
    );
    final h = await pumpSales(
      tester,
      const SaleDetailScreen(id: 's-1'),
      seed: [draft],
    );
    await h.sales.completeSale(h.sales.byId('s-1')!.copyWith(amountPaid: 390));
    await tester.pumpAndSettle();

    final button = find.ancestor(
      of: find.text('Print bill'),
      matching: find.bySubtype<ButtonStyleButton>(),
    );
    expect(button, findsOneWidget);
    final node = tester.getSemantics(button);
    var rect = node.rect;
    for (var n = node; n.parent != null; n = n.parent!) {
      if (n.transform != null) {
        rect = MatrixUtils.transformRect(n.transform!, rect);
      }
    }
    expect(rect.top, closeTo(tester.getRect(button).top, 2));
    handle.dispose();
  });

  testWidgets('a finished bill slides right to print; a draft and a cancelled '
      'bill stay still', (tester) async {
    Sale other(String id, SaleStatus status) => Sale(
      id: id,
      items: [SaleItem(description: 'Cable', unitPrice: 300)],
      status: status,
      createdAt: DateTime(2026, 3, 1),
    );
    await pumpSales(
      tester,
      const SaleListScreen(initialTab: 'all'),
      seed: [
        _completed(id: 's-paid', total: 1000, paid: 1000),
        other('s-draft', SaleStatus.draft),
        other('s-gone', SaleStatus.cancelled),
      ],
    );
    expect(find.byKey(const ValueKey('swipe-s-draft')), findsNothing);
    expect(find.byKey(const ValueKey('swipe-s-gone')), findsNothing);
    final card = tester.widget<SwipeCard>(
      find.ancestor(
        of: find.byKey(const ValueKey('swipe-s-paid')),
        matching: find.byType(SwipeCard),
      ),
    );
    expect(card.left?.label, 'Send');
    expect(find.byKey(const Key('print-share')), findsNothing);
    await tester.drag(
      find.byKey(const ValueKey('swipe-s-paid')),
      const Offset(300, 0),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('print-share')), findsOneWidget);
  });

  group('a repair on a new sale (owner, 2026-12-24)', () {
    ServiceOrder job(String id, String status) => ServiceOrder(
      id: id,
      orderNumber: 'SO-$id',
      customerName: 'Asen',
      customerPhone: '9952703183',
      brand: 'Xiaomi',
      model: '9 Power',
      complaints: const ['Display broken'],
      estimatedPrice: 200,
      finalPrice: status == 'Ready' ? 200 : null,
      status: status,
      receivedAt: DateTime(2026, 3, 1),
      createdAt: DateTime(2026, 3, 1),
      expectedCompletionAt: DateTime(2026, 3, 9),
    );

    Future<void> tapKey(WidgetTester tester, String key) async {
      final f = find.byKey(Key(key));
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('the small add buttons keep their own icons', (tester) async {
      await pumpSales(
        tester,
        const SaleForm(
          initialItems: [SaleItem(description: 'Cover', unitPrice: 200)],
        ),
      );
      for (final key in const [
        'sale-add-stock',
        'sale-add-product',
        'sale-add-repair',
        'sale-add-line',
      ]) {
        expect(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byIcon(Icons.add),
          ),
          findsNothing,
          reason: key,
        );
      }
      expect(
        find.descendant(
          of: find.byKey(const Key('sale-add-stock')),
          matching: find.byIcon(SolarIconsOutline.smartphone),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a Ready repair goes through the checks and costs, then onto '
        'the same sale with its customer', (tester) async {
      await pumpSales(tester, const SaleForm(), repairs: [job('r1', 'Ready')]);
      await tapKey(tester, 'sale-add-repair');
      expect(find.byKey(const Key('pick-repair-r1')), findsOneWidget);
      expect(find.text('Hand over'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pick-repair-r1')));
      await tester.pumpAndSettle();
      // The hand-over steps, not straight onto the bill.
      expect(find.byType(HandOverPage), findsOneWidget);
      await tapKey(tester, 'handover-confirm');
      await tapKey(tester, 'handover-raw-none');
      await tapKey(tester, 'handover-outside-none');
      expect(find.text('Add to the bill'), findsOneWidget);
      await tapKey(tester, 'handover-confirm');
      expect(find.byType(HandOverPage), findsNothing);
      expect(find.byType(SaleForm), findsOneWidget);
      expect(find.textContaining('Repair SO-r1'), findsOneWidget);
      expect(find.text('Asen'), findsWidgets);
      // On the bill once: listed greyed, with the reason, not offered again.
      await tapKey(tester, 'sale-add-repair');
      expect(find.textContaining('Already on this bill'), findsOneWidget);
      expect(find.text('Hand over'), findsNothing);
    });

    testWidgets('the bill\'s own scan finds a repair by its job number and '
        'puts it through the same checks (flow review #27)', (tester) async {
      await pumpSales(tester, const SaleForm(), repairs: [job('r1', 'Ready')]);
      debugScanManyCodes = ['SO-r1'];
      addTearDown(() => debugScanManyCodes = null);
      await tapKey(tester, 'sale-scan');
      expect(find.byType(HandOverPage), findsOneWidget);
      await tapKey(tester, 'handover-confirm');
      await tapKey(tester, 'handover-raw-none');
      await tapKey(tester, 'handover-outside-none');
      await tapKey(tester, 'handover-confirm');
      expect(find.byType(HandOverPage), findsNothing);
      expect(find.textContaining('Repair SO-r1'), findsOneWidget);
    });

    testWidgets('the bill\'s own scan finds an old repair sticker this phone '
        'no longer keeps (R-142)', (tester) async {
      const old = LabelEntry(
        number: 26001,
        kind: LabelTargetKind.service,
        recordId: 'r1',
      );
      debugScanManyCodes = ['26001'];
      addTearDown(() => debugScanManyCodes = null);
      final labels = _FarLabels(seed: [old]);
      addTearDown(labels.dispose);
      await pumpSales(
        tester,
        const SaleForm(),
        repairs: [job('r1', 'Ready')],
        labels: labels,
      );
      await tapKey(tester, 'sale-scan');
      expect(find.byType(HandOverPage), findsOneWidget);

      // Without internet nothing breaks, and nothing goes on.
      await tester.pumpWidget(const SizedBox());
      final offline = _FarLabels(seed: [old], offline: true);
      addTearDown(offline.dispose);
      await pumpSales(
        tester,
        const SaleForm(),
        repairs: [job('r1', 'Ready')],
        labels: offline,
      );
      await tapKey(tester, 'sale-scan');
      expect(find.byType(HandOverPage), findsNothing);
      expect(find.byType(SaleForm), findsOneWidget);
    });

    testWidgets('a closed repair scanned on the bill is said, not added', (
      tester,
    ) async {
      await pumpSales(
        tester,
        const SaleForm(),
        repairs: [job('r3', 'Completed')],
      );
      debugScanManyCodes = ['SO-r3'];
      addTearDown(() => debugScanManyCodes = null);
      await tapKey(tester, 'sale-scan');
      expect(find.byType(HandOverPage), findsNothing);
      expect(find.textContaining('Repair SO-r3'), findsNothing);
    });

    testWidgets('a repair not ready opens its page over the sale, and the '
        'sale keeps what was filled', (tester) async {
      await pumpSales(
        tester,
        const SaleForm(
          initialItems: [SaleItem(description: 'Cover', unitPrice: 200)],
        ),
        repairs: [job('r2', 'In Progress')],
      );
      await tapKey(tester, 'sale-add-repair');
      expect(find.text('Make ready'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pick-repair-r2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('repair-for-bill-note')), findsOneWidget);
      await tester.tap(find.byKey(const Key('repair-for-bill-back')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('repair-for-bill-note')), findsNothing);
      expect(find.byType(SaleForm), findsOneWidget);
      expect(find.text('Cover'), findsOneWidget);
      expect(find.textContaining('Repair SO-r2'), findsNothing);
    });
  });

  group('the bill step\'s Next checks it first (owner, 2026-12-25)', () {
    testWidgets('an empty bill: Next stays on the bill and says what is '
        'missing', (tester) async {
      await pumpSales(tester, const SaleForm());
      expect(find.textContaining('Step 1 of 2'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('sale-next')));
      await tester.tap(find.byKey(const Key('sale-next')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Step 1 of 2'), findsOneWidget);
      expect(find.text('Nothing on the bill yet'), findsOneWidget);
      expect(find.byKey(const Key('sale-paid')), findsNothing);
    });

    testWidgets('no customer: Next puts the cursor in the customer box', (
      tester,
    ) async {
      await pumpSales(tester, const SaleForm());
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('sale-next')));
      await tester.tap(find.byKey(const Key('sale-next')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Step 1 of 2'), findsOneWidget);
      final box = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('sale-customerSearch')),
          matching: find.byType(EditableText),
        ),
      );
      expect(box.focusNode.hasFocus, isTrue);
    });

    testWidgets('with a customer and a phone on it, Next goes to the payment', (
      tester,
    ) async {
      await pumpSales(tester, const SaleForm());
      await tester.tap(find.byKey(const Key('sale-add-stock')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pick-sh-1')));
      await tester.pumpAndSettle();
      await pickCustomer(tester, 'sale', '98765', 'c-1');
      await tester.ensureVisible(find.byKey(const Key('sale-next')));
      await tester.tap(find.byKey(const Key('sale-next')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Step 2 of 2'), findsOneWidget);
    });
  });
}
