// The Reports page's top card (22 Dec 2026): five plain numbers on one
// screen, each a tap from where it comes from, with the old cards folded
// under "More details". The top numbers must be the same numbers the cards
// below show, and the sheets must add up to them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/supplier_repository.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/reports/shop_report.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/domain/reports/profit.dart';
import 'package:fm_shop/domain/sales/product_profit.dart';
import 'package:fm_shop/ui/screens/reports/report_summary.dart';
import 'package:fm_shop/ui/screens/reports/reports_screen.dart';
import 'package:provider/provider.dart';

Future<void> _pump(WidgetTester t) async {
  t.view.physicalSize = const Size(800, 4000);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  final now = DateTime.now();
  DateTime at(int h) => DateTime(now.year, now.month, now.day, h);
  final stock = InMemorySecondHandStore(
    seed: [
      // Bought 25,000, sold 30,000 today: 5,000 profit (the owner's case).
      SecondHandDevice(
        id: 'a14',
        brand: 'Samsung',
        model: 'Galaxy A14',
        status: kSold,
        purchasePrice: 25000,
        askingPrice: 30000,
        soldPrice: 30000,
        // Sold without a bill, paid in cash: money in.
        soldMethod: 'Cash',
        purchasedAt: at(0),
        soldAt: at(0),
      ),
    ],
  );
  final customers = InMemoryCustomerStore(seed: const []);
  final sales = InMemorySalesStore(
    stock: stock,
    products: InMemoryProductStore(seed: const []),
    customers: customers,
    seed: [
      Sale(
        id: 'b1',
        invoiceNumber: 'INV-1',
        status: SaleStatus.completed,
        paymentMethod: 'Cash',
        amountPaid: 1500,
        paidBy: const {'Cash': 1000, 'UPI': 500},
        completedAt: at(0),
        items: const [SaleItem(description: 'Cover', unitPrice: 1500)],
      ),
    ],
  );
  await t.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SalesRepository>.value(value: sales),
        ChangeNotifierProvider<ServiceRepository>.value(
          value: InMemoryServiceStore(seed: const []),
        ),
        ChangeNotifierProvider<SecondHandRepository>.value(value: stock),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<ExpenseRepository>.value(
          value: InMemoryExpenseStore(
            seed: [Expense(id: 'tea', amount: 100, kind: 'Tea', spentAt: now)],
          ),
        ),
        ChangeNotifierProvider<SupplierRepository>.value(
          value: InMemorySupplierStore(),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: ReportsScreen(initialPeriod: ReportPeriod.thirtyDays),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

String _text(WidgetTester t, String key) =>
    t.widget<Text>(find.byKey(Key(key))).data!;

Future<void> _openMore(WidgetTester t) async {
  await t.ensureVisible(find.byKey(const Key('report-more-details')));
  await t.tap(find.byKey(const Key('report-more-details')));
  await t.pumpAndSettle();
}

Future<void> _closeSheet(WidgetTester t) async {
  Navigator.of(t.element(find.byKey(const Key('sheet-total')))).pop();
  await t.pumpAndSettle();
}

void main() {
  testWidgets('the top card shows the five numbers, the other cards folded', (
    t,
  ) async {
    await _pump(t);
    expect(find.byKey(const Key('report-summary')), findsOneWidget);
    for (final k in [
      'summary-money-in',
      'summary-money-out',
      'summary-profit',
      'summary-customers-owe',
      'summary-sellers',
    ]) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
    // Folded: the cards are not on the page until More details is tapped.
    expect(find.byKey(const Key('report-cash-book')), findsNothing);
    expect(find.byKey(const Key('report-profit')), findsNothing);
    await _openMore(t);
    expect(find.byKey(const Key('report-cash-book')), findsOneWidget);
    expect(find.byKey(const Key('report-more-open')), findsOneWidget);
  });

  testWidgets('the top numbers are the numbers the cards below show', (
    t,
  ) async {
    await _pump(t);
    // Sale 1,500 + phone 30,000 in; the phone's 25,000 to its seller and
    // tea 100 out.
    expect(_text(t, 'summary-money-in-amount'), '₹31,500');
    expect(_text(t, 'summary-money-out-amount'), '₹25,100');
    // Phone 5,000 + cover (no cost saved: 1,500) - tea 100.
    final profit = _text(t, 'summary-profit-amount');
    await _openMore(t);
    final inTile = find.descendant(
      of: find.byKey(const Key('cashbook-in')),
      matching: find.text('₹31,500'),
    );
    expect(inTile, findsOneWidget);
    final outTile = find.descendant(
      of: find.byKey(const Key('cashbook-out')),
      matching: find.text('₹25,100'),
    );
    expect(outTile, findsOneWidget);
    expect(_text(t, 'report-profit-total'), profit);
  });

  testWidgets('a tap on money in shows how it was paid and what for', (
    t,
  ) async {
    await _pump(t);
    await t.tap(find.byKey(const Key('summary-money-in')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('sheet-money-in')), findsOneWidget);
    expect(_text(t, 'sheet-total'), '₹31,500');
    expect(find.byKey(const Key('in-method-Cash')), findsOneWidget);
    expect(find.byKey(const Key('in-method-UPI')), findsOneWidget);
    expect(find.text('How it is worked out'), findsOneWidget);
    await _closeSheet(t);
  });

  testWidgets('a tap on profit shows each phone sold', (t) async {
    await _pump(t);
    final profit = _text(t, 'summary-profit-amount');
    await t.tap(find.byKey(const Key('summary-profit')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('sheet-profit')), findsOneWidget);
    expect(_text(t, 'sheet-total'), profit);
    final phone = find.byKey(const Key('profit-phone-a14'));
    expect(phone, findsOneWidget);
    expect(
      find.descendant(of: phone, matching: find.text('₹5,000')),
      findsOneWidget,
    );
    await _closeSheet(t);
  });

  testWidgets('the ? on the top card says what the numbers mean', (t) async {
    await _pump(t);
    final help = find.descendant(
      of: find.byKey(const Key('report-summary')),
      matching: find.byTooltip('What does this mean?'),
    );
    await t.tap(help);
    await t.pumpAndSettle();
    expect(find.textContaining('profit is not money in minus'), findsOneWidget);
  });

  testWidgets('the card talks: sentences made from the same numbers', (
    t,
  ) async {
    await _pump(t);
    final profit = _text(t, 'summary-profit-amount');
    expect(_text(t, 'talk-profit'), 'You made $profit profit in these dates.');
    // The A14's 5,000 is more than half the profit: it is named.
    expect(
      find.text('Most of it came from Samsung Galaxy A14.'),
      findsOneWidget,
    );
    expect(
      _text(t, 'talk-money'),
      'Customers paid you ₹31,500, and you paid out ₹25,100.',
    );
  });

  test('"most of it" is said only when one part made more than half', () {
    ProfitSummary p({num repairs = 0, num handsets = 0, num products = 0}) =>
        ProfitSummary(
          repairs: repairs,
          handsets: handsets,
          products: ProductProfit(profit: products),
          expenses: 0,
        );
    const a = PhoneProfitLine(
      id: 'a',
      title: 'A14',
      soldFor: 30000,
      cost: 25000,
      profit: 5000,
    );
    const b = PhoneProfitLine(
      id: 'b',
      title: 'M31',
      soldFor: 18000,
      cost: 15000,
      profit: 3000,
    );
    String? say(ProfitSummary s, List<PhoneProfitLine> phones) => mostlyFrom(
      s,
      phones,
      repairs: 'repairs',
      secondHand: 'phones',
      products: 'products',
    )?.thing;
    // One phone, 5,000 of 6,000: named.
    expect(say(p(handsets: 5000, repairs: 1000), [a]), 'A14');
    // Two phones, neither more than half of 12,000, but phones are: the kind.
    expect(say(p(handsets: 12000), [a, b]), 'phones');
    // Repairs 4,000 of 6,000.
    expect(say(p(repairs: 4000, products: 2000), const []), 'repairs');
    // Nothing more than half: nothing said.
    expect(say(p(repairs: 3000, products: 3000), const []), isNull);
    // A loss: nothing said.
    expect(say(p(repairs: -100), const []), isNull);
  });
}
