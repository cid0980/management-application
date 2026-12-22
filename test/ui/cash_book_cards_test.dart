// The Reports cards for money in & out and what is not settled.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/domain/reports/cash_book.dart';
import 'package:fm_shop/domain/reports/export_csv.dart';
import 'package:fm_shop/domain/reports/position.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/reports/cash_book_cards.dart';

final _range = DateRange(DateTime(2026, 11, 1), DateTime(2026, 11, 30));
DateTime _d(int day) => DateTime(2026, 11, day, 11);

CashBook _book() => buildCashBook(
  range: _range,
  sales: [
    Sale(
      id: 'a',
      invoiceNumber: 'INV-1',
      customerName: 'Anand',
      status: SaleStatus.completed,
      paymentMethod: 'Split',
      amountPaid: 1000,
      paidBy: const {'Cash': 600, 'UPI': 400},
      completedAt: _d(10),
      items: const [SaleItem(description: 'x', unitPrice: 1000)],
    ),
  ],
  orders: const [],
  stock: const [],
  expenses: [Expense(id: 'e', amount: 250, kind: 'Rent', spentAt: _d(11))],
  suppliers: [
    SupplierPurchase(
      id: 'sp',
      supplier: 'Ritchie',
      amount: 5000,
      boughtAt: _d(1),
      payments: [SupplierPayment(amount: 2000, method: 'UPI', at: _d(12))],
    ),
  ],
);

Future<void> _pump(
  WidgetTester t,
  Widget child, {
  Locale? locale,
  double width = 600,
}) async {
  t.view.physicalSize = Size(width, 3200);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('the card shows in, out, net and the sum behind them', (t) async {
    final book = _book();
    await _pump(t, CashBookCard(book: book));
    expect(book.moneyIn, 1000);
    expect(book.moneyOut, 2250);
    expect(
      find.descendant(
        of: find.byKey(const Key('cashbook-in')),
        matching: find.text('₹1,000'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('cashbook-out')),
        matching: find.text('₹2,250'),
      ),
      findsOneWidget,
    );
    // Out is more than in: the net says so with a minus.
    expect(
      find.descendant(
        of: find.byKey(const Key('cashbook-net')),
        matching: find.text('− ₹1,250'),
      ),
      findsOneWidget,
    );
    expect(
      find.text('₹1,000 in − ₹2,250 out = − ₹1,250 · 4 entries'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('cashbook-chart')), findsOneWidget);
    expect(find.byKey(const Key('cashbook-method-Cash')), findsOneWidget);
    expect(find.byKey(const Key('cashbook-method-UPI')), findsOneWidget);
  });

  testWidgets('every entry can be seen, and narrowed to in or out', (t) async {
    await _pump(t, CashBookCard(book: _book()));
    await t.tap(find.byKey(const Key('cashbook-entries-open')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cashbook-entry-3')), findsOneWidget);
    expect(find.byKey(const Key('cashbook-entry-4')), findsNothing);
    expect(find.textContaining('Supplier payment · Ritchie'), findsOneWidget);
    expect(find.textContaining('Bill paid · INV-1 · Anand'), findsNWidgets(2));

    await t.tap(find.byKey(const Key('cashbook-filter-moneyOut')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cashbook-entry-1')), findsOneWidget);
    expect(find.byKey(const Key('cashbook-entry-2')), findsNothing);
    expect(
      find.text('₹0 in − ₹2,250 out = − ₹2,250 · 2 entries'),
      findsOneWidget,
    );

    await t.tap(find.byKey(const Key('cashbook-filter-moneyIn')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cashbook-entry-1')), findsOneWidget);
    expect(find.byKey(const Key('cashbook-entry-2')), findsNothing);
    expect(
      find.text('₹1,000 in − ₹0 out = ₹1,000 · 2 entries'),
      findsOneWidget,
    );
  });

  testWidgets('nothing moved says so', (t) async {
    await _pump(
      t,
      CashBookCard(
        book: buildCashBook(
          range: _range,
          sales: const [],
          orders: const [],
          stock: const [],
        ),
      ),
    );
    expect(find.byKey(const Key('cashbook-none')), findsOneWidget);
  });

  testWidgets('a long month shows seven days and can show them all', (t) async {
    final book = buildCashBook(
      range: _range,
      sales: const [],
      orders: const [],
      stock: const [],
      expenses: [
        for (var day = 1; day <= 12; day++)
          Expense(id: 'e$day', amount: 10, kind: 'Tea', spentAt: _d(day)),
      ],
    );
    await _pump(t, CashBookCard(book: book));
    expect(find.byKey(const Key('cashbook-day-12-11')), findsOneWidget);
    expect(find.byKey(const Key('cashbook-day-1-11')), findsNothing);
    await t.tap(find.byKey(const Key('cashbook-days-more')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cashbook-day-1-11')), findsOneWidget);
  });

  testWidgets('not settled lists who owes whom, and costs with no payment', (
    t,
  ) async {
    const p = MoneyPosition(
      customersOwe: PositionLine(600, 2),
      owedToSellers: PositionLine(2000, 1),
      owedToSuppliers: PositionLine(3000, 1),
      repairAdvancesHeld: PositionLine(300, 1),
      walletCredit: PositionLine(150, 1),
      repairRawMaterial: PositionLine(200, 1),
      repairOutsideLabour: PositionLine(0, 0),
      phoneCosts: PositionLine(750, 1),
    );
    await _pump(t, const NotSettledCard(position: p, financeShare: 17000));
    for (final k in [
      'settle-customers',
      'settle-finance',
      'settle-sellers',
      'settle-suppliers',
      'settle-wallet',
      'settle-advances',
      'cost-raw',
      'cost-phones',
      'cost-help',
    ]) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
    // Nothing for a cost that is zero.
    expect(find.byKey(const Key('cost-outside')), findsNothing);
    expect(find.byKey(const Key('settle-nothing')), findsNothing);
    expect(find.byKey(const Key('settle-balance')), findsOneWidget);
  });

  testWidgets('nothing owed and nothing held says everything is settled', (
    t,
  ) async {
    await _pump(
      t,
      const NotSettledCard(
        position: MoneyPosition(
          customersOwe: PositionLine.none,
          owedToSellers: PositionLine.none,
          owedToSuppliers: PositionLine.none,
          repairAdvancesHeld: PositionLine.none,
          walletCredit: PositionLine.none,
          repairRawMaterial: PositionLine.none,
          repairOutsideLabour: PositionLine.none,
          phoneCosts: PositionLine.none,
        ),
        financeShare: 0,
      ),
    );
    expect(find.byKey(const Key('settle-nothing')), findsOneWidget);
    expect(find.byKey(const Key('settle-balance')), findsNothing);
    expect(find.byKey(const Key('cost-help')), findsNothing);
  });

  for (final lang in ['ta', 'hi']) {
    testWidgets('big amounts in $lang fit a 360-wide phone', (t) async {
      final big = buildCashBook(
        range: _range,
        sales: [
          Sale(
            id: 'a',
            invoiceNumber: 'INV-12345678',
            customerName: 'A very long customer name indeed',
            status: SaleStatus.completed,
            paymentMethod: 'Bajaj Finance',
            amountPaid: 100000,
            paidBy: const {'Cash': 100000},
            completedAt: _d(10),
            items: const [SaleItem(description: 'x', unitPrice: 12345678)],
          ),
        ],
        orders: const [],
        stock: const [],
        expenses: [
          Expense(id: 'e', amount: 9876543, kind: 'Rent', spentAt: _d(11)),
        ],
      );
      await _pump(
        t,
        Column(
          children: [
            CashBookCard(book: big),
            const NotSettledCard(
              position: MoneyPosition(
                customersOwe: PositionLine(1234567, 12),
                owedToSellers: PositionLine(2345678, 3),
                owedToSuppliers: PositionLine(3456789, 4),
                repairAdvancesHeld: PositionLine(456789, 5),
                walletCredit: PositionLine(56789, 6),
                repairRawMaterial: PositionLine(67890, 7),
                repairOutsideLabour: PositionLine(78901, 8),
                phoneCosts: PositionLine(89012, 9),
              ),
              financeShare: 12245678,
            ),
          ],
        ),
        locale: Locale(lang),
        width: 360,
      );
      expect(t.takeException(), isNull);
      await t.tap(find.byKey(const Key('cashbook-entries-open')));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }

  test('the spreadsheet has every entry and totals that match the page', () {
    final book = _book();
    final csv = cashBookCsv(book);
    final lines = csv.split('\r\n');
    // Header, four entries, three totals.
    expect(lines, hasLength(1 + 4 + 3));
    expect(lines.first, 'Date,In / out,Kind,Detail,How,Amount');
    expect(csv, contains('Out,Supplier payment,Ritchie,UPI,-2000'));
    expect(csv, contains('Out,Expense,Rent,Cash,-250'));
    expect(lines[lines.length - 3], ',,,,Money in,1000');
    expect(lines[lines.length - 2], ',,,,Money out,-2250');
    expect(lines.last, ',,,,Left over,-1250');
  });
}
