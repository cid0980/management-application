// Reports must not leave money out because a live list did not hold it: the
// newest 400 expenses, the bills of the last 90 days. What the period needs
// beyond them is asked of the server, by date and by the months money moved.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/supplier_repository.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/domain/reports/shop_report.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/reports/reports_screen.dart';
import 'package:provider/provider.dart';

/// Holds only the newest expenses; older ones come from [fetchBetween].
class _ShortExpenses extends InMemoryExpenseStore {
  _ShortExpenses({super.seed, required this.older, required this.since});

  final List<Expense> older;
  final DateTime since;
  int asked = 0;

  @override
  DateTime? get completeSince => since;

  @override
  Future<List<Expense>> fetchBetween(DateTime from, DateTime to) async {
    asked++;
    return [
      for (final e in older)
        if (!e.spentAt.isBefore(from) && !e.spentAt.isAfter(to)) e,
    ];
  }
}

/// Keeps the bills of a short window; the rest are on the "server".
class _WindowedSales extends InMemorySalesStore {
  _WindowedSales({
    required super.stock,
    required super.products,
    required super.customers,
    required this.since,
    required this.server,
  });

  final DateTime since;
  final List<Sale> server;

  @override
  DateTime? get liveSince => since;

  @override
  Future<List<Sale>> fetchCompletedBetween(DateTime from, DateTime to) async =>
      [
        for (final s in server)
          if (s.completedAt != null &&
              !s.completedAt!.isBefore(from) &&
              !s.completedAt!.isAfter(to))
            s,
      ];

  @override
  Future<List<Sale>> fetchMoneyBetween(DateTime from, DateTime to) async => [
    for (final s in server)
      if (s.collections.any(
        (c) => c.at != null && !c.at!.isBefore(from) && !c.at!.isAfter(to),
      ))
        s,
  ];
}

/// Holds the newest purchases only; payments on older ones come from the
/// "server".
class _ShortSuppliers extends InMemorySupplierStore {
  _ShortSuppliers({required this.server});

  final List<SupplierPurchase> server;

  @override
  bool get holdsAll => false;

  @override
  Future<List<SupplierPurchase>> fetchMoneyBetween(
    DateTime from,
    DateTime to,
  ) async => server;
}

Future<void> _pump(
  WidgetTester t, {
  required ExpenseRepository expenses,
  SalesRepository? sales,
  SupplierRepository? suppliers,
  CustomerRepository? people,
}) async {
  t.view.physicalSize = const Size(800, 4000);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  final stock = InMemorySecondHandStore(seed: const []);
  final customers = people ?? InMemoryCustomerStore(seed: const []);
  await t.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SalesRepository>.value(
          value:
              sales ??
              InMemorySalesStore(
                stock: stock,
                products: InMemoryProductStore(seed: const []),
                customers: customers,
              ),
        ),
        ChangeNotifierProvider<ServiceRepository>.value(
          value: InMemoryServiceStore(seed: const []),
        ),
        ChangeNotifierProvider<SecondHandRepository>.value(value: stock),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<ExpenseRepository>.value(value: expenses),
        ChangeNotifierProvider<SupplierRepository>.value(
          value: suppliers ?? InMemorySupplierStore(),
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

Future<void> _tab(WidgetTester t, String name) async {
  final chip = find.byKey(Key('report-tab-$name'));
  await t.ensureVisible(chip);
  await t.pumpAndSettle();
  await t.tap(chip);
  await t.pumpAndSettle();
}

Finder _inCard(String key, String text) => find.descendant(
  of: find.byKey(Key(key)),
  matching: find.textContaining(text),
);

void main() {
  final now = DateTime.now();
  DateTime daysAgo(int d) => DateTime(now.year, now.month, now.day - d, 11);

  testWidgets('an expense older than the live list is still money out', (
    t,
  ) async {
    final expenses = _ShortExpenses(
      seed: [Expense(id: 'new', amount: 100, kind: 'Tea', spentAt: now)],
      // The live list only reaches back 5 days; rent was 20 days ago.
      since: daysAgo(5),
      older: [
        Expense(id: 'rent', amount: 7700, kind: 'Rent', spentAt: daysAgo(20)),
        // Outside the 30 days: not asked for, not counted.
        Expense(id: 'old', amount: 999, kind: 'Rent', spentAt: daysAgo(45)),
      ],
    );
    await _pump(t, expenses: expenses);
    expect(expenses.asked, 1);
    await _tab(t, 'money');
    // ₹100 tea + ₹7,700 rent, nothing from 45 days ago.
    expect(_inCard('cashbook-out', '7,800'), findsOneWidget);
  });

  testWidgets('a list that holds everything asks the server nothing', (
    t,
  ) async {
    final expenses = InMemoryExpenseStore(
      seed: [Expense(id: 'new', amount: 100, kind: 'Tea', spentAt: now)],
    );
    await _pump(t, expenses: expenses);
    await _tab(t, 'money');
    expect(_inCard('cashbook-out', '100'), findsOneWidget);
  });

  testWidgets(
    'a balance collected in the period on a bill finished before it is '
    'money in',
    (t) async {
      final stock = InMemorySecondHandStore(seed: const []);
      final customers = InMemoryCustomerStore(seed: const []);
      final sales = _WindowedSales(
        stock: stock,
        products: InMemoryProductStore(seed: const []),
        customers: customers,
        // The live bills reach back 10 days.
        since: daysAgo(10),
        server: [
          Sale(
            id: 'b',
            invoiceNumber: 'INV-9',
            status: SaleStatus.completed,
            paymentMethod: 'Cash',
            amountPaid: 5000,
            paidBy: const {'Cash': 1000},
            // Finished 50 days ago, outside the 30 days...
            completedAt: daysAgo(50),
            // ...and the balance came in 15 days ago, inside them.
            collections: [
              Collection(amount: 4000, method: 'UPI', at: daysAgo(15)),
            ],
            items: const [SaleItem(description: 'Phone', unitPrice: 5000)],
          ),
        ],
      );
      await _pump(
        t,
        expenses: InMemoryExpenseStore(seed: const []),
        sales: sales,
      );
      await _tab(t, 'money');
      expect(_inCard('cashbook-in', '4,000'), findsOneWidget);
    },
  );

  testWidgets('a hidden customer\'s wallet credit is still owed to them', (
    t,
  ) async {
    // Hiding a customer takes them off the lists, not off the shop's
    // books: their ₹500 of credit can still be spent on a bill.
    await _pump(
      t,
      expenses: InMemoryExpenseStore(seed: const []),
      people: InMemoryCustomerStore(
        seed: const [
          Customer(
            id: 'h',
            name: 'Hidden',
            phone: '9876543210',
            walletBalance: 500,
            hidden: true,
          ),
          Customer(
            id: 's',
            name: 'Shown',
            phone: '9876543211',
            walletBalance: 200,
          ),
          // Deleted is gone everywhere.
          Customer(
            id: 'd',
            name: 'Deleted',
            phone: '9876543212',
            walletBalance: 50,
            deleted: true,
          ),
        ],
      ),
    );
    await _tab(t, 'owed');
    expect(_inCard('settle-wallet', '700'), findsOneWidget);
  });

  testWidgets('a payment on an older supplier purchase is money out', (
    t,
  ) async {
    final suppliers = _ShortSuppliers(
      server: [
        SupplierPurchase(
          id: 'sp',
          supplier: 'Ritchie',
          amount: 9000,
          boughtAt: daysAgo(200),
          payments: [
            SupplierPayment(amount: 2500, method: 'UPI', at: daysAgo(3)),
          ],
        ),
      ],
    );
    await _pump(
      t,
      expenses: InMemoryExpenseStore(seed: const []),
      suppliers: suppliers,
    );
    await _tab(t, 'money');
    expect(_inCard('cashbook-out', '2,500'), findsOneWidget);
  });
}
