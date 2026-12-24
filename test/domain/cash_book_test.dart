// The cash book: every rupee that moved, on the day it moved, and sums that
// must agree with each other and with the how-paid split.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/domain/inventory/purchase_costing.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/reports/cash_book.dart';
import 'package:fm_shop/domain/reports/position.dart';
import 'package:fm_shop/domain/reports/sales_breakdown.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';

final _range = DateRange(DateTime(2026, 11, 1), DateTime(2026, 11, 30));
DateTime _d(int day, [int h = 11]) => DateTime(2026, 11, day, h);

Sale _bill(
  String id,
  String method,
  num price, {
  num? paid,
  Map<String, num>? paidBy,
  num wallet = 0,
  int day = 10,
  List<Collection> collections = const [],
}) => Sale(
  id: id,
  invoiceNumber: 'INV-$id',
  status: SaleStatus.completed,
  paymentMethod: method,
  amountPaid: paid ?? price - wallet,
  walletUsed: wallet,
  paidBy: paidBy,
  collections: collections,
  completedAt: _d(day),
  items: [SaleItem(description: 'x', unitPrice: price)],
);

void main() {
  test('every kind of payment lands as an entry on its own day', () {
    final sales = [
      _bill('a', 'Cash', 1000, paidBy: {'Cash': 1000}),
      // Split: 600 cash + 400 UPI.
      _bill('b', 'Split', 1000, paidBy: {'Cash': 600, 'UPI': 400}),
      // Part-paid, the balance collected on the 20th by UPI.
      _bill(
        'c',
        'Cash',
        2000,
        paid: 2000,
        paidBy: {'Cash': 500},
        collections: [Collection(amount: 1500, method: 'UPI', at: _d(20))],
      ),
      // Finance: 3000 down, the company pays 17000.
      _bill('d', 'Bajaj Finance', 20000, paid: 3000, paidBy: {'Cash': 3000}),
    ];
    final book = buildCashBook(
      range: _range,
      sales: sales,
      orders: const [],
      stock: const [],
    );
    // The finance company's 17000 has not come yet: not money in until
    // Received (flow review #3).
    expect(book.moneyIn, 1000 + 1000 + 2000 + 3000);
    expect(book.moneyOut, 0);
    expect(book.flowOf('Cash').moneyIn, 1000 + 600 + 500 + 3000);
    expect(book.flowOf('UPI').moneyIn, 400 + 1500);
    expect(book.flowOf('Bajaj Finance').moneyIn, 0);
    expect(book.financeShare, 0);
    // The collection is the 20th's money, not the 10th's.
    final twentieth = book.byDay.firstWhere((d) => d.day.day == 20);
    expect(twentieth.moneyIn, 1500);
  });

  test('the finance share counts on the day Received was pressed, by the way '
      'it came (flow review #3)', () {
    final sale = _bill(
      'f',
      'Bajaj Finance',
      20000,
      paid: 3000,
      paidBy: {'Cash': 3000},
    ).copyWith(financeReceivedAt: _d(25), financeReceivedMethod: 'UPI');
    final book = buildCashBook(
      range: _range,
      sales: [sale],
      orders: const [],
      stock: const [],
    );
    expect(book.moneyIn, 20000);
    expect(book.flowOf('UPI').moneyIn, 17000);
    expect(book.byDay.firstWhere((d) => d.day.day == 25).moneyIn, 17000);
    expect(book.byDay.firstWhere((d) => d.day.day == 10).moneyIn, 3000);
    expect(sale.financeToReceive, 0);
  });

  test('a split refund goes back the ways it all came in, the balance '
      'collected later included', () {
    // ₹10,000 bill: ₹3,000 cash + ₹2,000 UPI at the counter, the ₹5,000
    // left paid in cash on the 12th. Cancelled on the 15th, all of it back
    // "the same ways": ₹8,000 cash and ₹2,000 UPI went back. Split over the
    // counter payment only, it read ₹6,000 cash and ₹4,000 UPI.
    final sale = Sale(
      id: 'x',
      invoiceNumber: 'INV-x',
      status: SaleStatus.cancelled,
      paymentMethod: 'Split',
      amountPaid: 10000,
      paidBy: const {'Cash': 3000, 'UPI': 2000},
      collections: [Collection(amount: 5000, method: 'Cash', at: _d(12))],
      completedAt: _d(10),
      refund: Collection(amount: 10000, method: 'Split', at: _d(15)),
      items: const [SaleItem(description: 'x', unitPrice: 10000)],
    );
    final book = buildCashBook(
      range: _range,
      sales: [sale],
      orders: const [],
      stock: const [],
    );
    expect(book.flowOf('Cash').moneyOut, 8000);
    expect(book.flowOf('UPI').moneyOut, 2000);
    expect(book.net, 0);

    // Half given back: half of each way.
    final half = buildCashBook(
      range: _range,
      sales: [
        Sale.fromMap('y', {
          ...sale.toMap(),
          'refund': Collection(
            amount: 5000,
            method: 'Split',
            at: _d(15),
          ).toMap(),
        }),
      ],
      orders: const [],
      stock: const [],
    );
    expect(half.flowOf('Cash').moneyOut, 4000);
    expect(half.flowOf('UPI').moneyOut, 1000);
  });

  test('wallet credit used on a bill is no money', () {
    final book = buildCashBook(
      range: _range,
      sales: [
        _bill('a', 'Cash', 1000, wallet: 200, paidBy: {'Cash': 800}),
      ],
      orders: const [],
      stock: const [],
    );
    expect(book.moneyIn, 800);
  });

  test('an old bill with no split on it, cancelled: what came in at the '
      'counter is still counted in (R-17)', () {
    num netOf(Sale bill, Collection refund, {String? method}) {
      final entries = saleCashEntries(
        bill.copyWith(status: SaleStatus.cancelled, refund: refund),
        _range,
      );
      return entries
          .where((e) => method == null || e.method == method)
          .fold<num>(0, (t, e) => t + e.amount);
    }

    Collection back(num amount, String method) =>
        Collection(amount: amount, method: method, at: _d(12));

    // Part paid in cash, all of it given back.
    final part = _bill('o1', 'Cash', 9500, paid: 6000);
    expect(netOf(part, back(6000, 'Cash')), 0);
    // Half kept by the shop.
    expect(netOf(part, back(3000, 'Cash')), 3000);
    // The balance came in later by UPI: each on its own row.
    final later = _bill(
      'o2',
      'Cash',
      9500,
      collections: [Collection(amount: 3500, method: 'UPI', at: _d(11))],
    );
    expect(netOf(later, back(9500, 'Split'), method: 'Cash'), 0);
    expect(netOf(later, back(9500, 'Split'), method: 'UPI'), 0);
    // The wallet's part was never in the drawer.
    final wallet = _bill('o3', 'UPI', 1000, paid: 1000, wallet: 200);
    expect(netOf(wallet, back(800, 'UPI')), 0);
    // Financed: only the down payment came in, taken as cash.
    final loan = _bill('o4', 'Bajaj Finance', 20000, paid: 3000);
    expect(netOf(loan, back(3000, 'Cash'), method: 'Cash'), 0);
    // Nothing was paid: nothing in.
    expect(netOf(_bill('o5', 'Cash', 500, paid: 0), back(0, 'Cash')), 0);
  });

  test('a refund is money out on the day it went back, by its method', () {
    final cancelled = Sale(
      id: 'r',
      invoiceNumber: 'INV-r',
      status: SaleStatus.cancelled,
      paymentMethod: 'Cash',
      amountPaid: 1000,
      paidBy: const {'Cash': 1000},
      completedAt: _d(3),
      refund: Collection(amount: 900, method: 'UPI', at: _d(12)),
      items: const [SaleItem(description: 'x', unitPrice: 1000)],
    );
    final book = buildCashBook(
      range: _range,
      sales: [cancelled],
      orders: const [],
      stock: const [],
    );
    expect(book.flowOf('Cash').moneyIn, 1000);
    expect(book.flowOf('UPI').moneyOut, 900);
    expect(book.net, 100);
    // Refunded to the wallet: nothing left the shop.
    final toWallet = Sale(
      id: 'w',
      status: SaleStatus.cancelled,
      paymentMethod: 'Cash',
      amountPaid: 500,
      paidBy: const {'Cash': 500},
      completedAt: _d(3),
      refund: Collection(amount: 500, method: 'Wallet', at: _d(4)),
      items: const [SaleItem(description: 'x', unitPrice: 500)],
    );
    expect(
      buildCashBook(
        range: _range,
        sales: [toWallet],
        orders: const [],
        stock: const [],
      ).moneyOut,
      0,
    );
  });

  test('repairs: advance in, pickup in, change given back out', () {
    final job = ServiceOrder(
      id: 'j',
      customerName: 'Anand',
      brand: 'Samsung',
      model: 'A54',
      status: 'Completed',
      estimatedPrice: 1000,
      finalPrice: 1000,
      payments: [
        Collection(amount: 1500, method: 'Cash', at: _d(5)),
        Collection(amount: -500, method: 'Cash', at: _d(9)),
      ],
      completedAt: _d(9),
    );
    final book = buildCashBook(
      range: _range,
      sales: const [],
      orders: [job],
      stock: const [],
    );
    expect(book.moneyIn, 1500);
    expect(book.moneyOut, 500);
    expect(book.cashNet, 1000);
  });

  test('expenses, seller payments and supplier payments are money out', () {
    final phone = SecondHandDevice(
      id: 'sh',
      brand: 'Honor',
      model: 'Hot 30',
      purchasePrice: 6000,
      sellerName: 'Ramesh',
      purchasedAt: _d(2),
      sellerPayments: [
        SellerPayment(amount: 4000, method: 'Cash', at: _d(2)),
        SellerPayment(amount: 1000, method: 'UPI', at: _d(8)),
      ],
    );
    final book = buildCashBook(
      range: _range,
      sales: const [],
      orders: const [],
      stock: [phone],
      expenses: [
        Expense(id: 'e', amount: 300, kind: 'Rent', spentAt: _d(1)),
        Expense(
          id: 'e2',
          amount: 14000,
          kind: 'Salary',
          spentAt: _d(30),
          method: 'UPI',
        ),
      ],
      suppliers: [
        SupplierPurchase(
          id: 'sp',
          supplier: 'Ritchie',
          amount: 5000,
          boughtAt: _d(1),
          payments: [SupplierPayment(amount: 2000, method: 'Card', at: _d(15))],
        ),
      ],
    );
    expect(book.moneyIn, 0);
    expect(book.moneyOut, 300 + 14000 + 5000 + 2000);
    expect(book.bySource[CashSource.expense], 14300);
    expect(book.bySource[CashSource.phonePurchase], 5000);
    expect(book.bySource[CashSource.supplier], 2000);
    expect(book.flowOf('Card').moneyOut, 2000);
  });

  test('what a repair paid its outside person is money out, on the day and '
      'by the method it was paid', () {
    final job = ServiceOrder(
      id: 'j',
      customerName: 'Mani',
      brand: 'Vivo',
      model: 'Y21',
      customerPhone: '9000000000',
      outsideLabourCost: 700,
      outsideLabourBy: 'Raju',
      outsideLabourPayments: [
        Collection(amount: 400, method: 'Cash', at: _d(8)),
        Collection(amount: 300, method: 'UPI', at: _d(22)),
        // Another month: not in this one.
        Collection(amount: 100, method: 'Cash', at: DateTime(2026, 10, 30)),
      ],
    );
    final book = buildCashBook(
      range: _range,
      sales: const [],
      orders: [job],
      stock: const [],
    );
    expect(book.moneyIn, 0);
    expect(book.moneyOut, 700);
    expect(book.outOf(CashSource.outsideLabour), 700);
    expect(book.flowOf('Cash').moneyOut, 400);
    expect(book.flowOf('UPI').moneyOut, 300);
    expect(book.entries.first.title, contains('Raju'));
    expect(book.entries.first.kindName, 'Outside labour paid');
    // The books agree with themselves, as for every other source.
    expect(book.net, -700);
  });

  test('other months are left out', () {
    final book = buildCashBook(
      range: _range,
      sales: [
        _bill('a', 'Cash', 100, day: 10, paidBy: {'Cash': 100}),
      ],
      orders: const [],
      stock: const [],
      expenses: [
        Expense(
          id: 'e',
          amount: 5,
          kind: 'Rent',
          spentAt: DateTime(2026, 10, 31),
        ),
      ],
    );
    expect(book.count, 1);
  });

  test('the sums agree: entries, methods, days, sources, and the split', () {
    final sales = [
      _bill('a', 'Cash', 1000, paidBy: {'Cash': 1000}),
      _bill('b', 'Split', 1000, paidBy: {'Cash': 600, 'UPI': 400}),
      _bill(
        'c',
        'Cash',
        2000,
        paid: 2000,
        paidBy: {'Cash': 500},
        collections: [Collection(amount: 1500, method: 'UPI', at: _d(20))],
      ),
      _bill('d', 'Bajaj Finance', 20000, paid: 3000, paidBy: {'Cash': 3000}),
      // An older bill, written before paidBy.
      _bill('old', 'UPI', 700, day: 14),
      Sale(
        id: 'x',
        status: SaleStatus.cancelled,
        paymentMethod: 'Cash',
        amountPaid: 1000,
        paidBy: const {'Cash': 600, 'UPI': 400},
        completedAt: _d(3),
        refund: Collection(amount: 500, method: 'Split', at: _d(7)),
        items: const [SaleItem(description: 'x', unitPrice: 1000)],
      ),
    ];
    final orders = [
      ServiceOrder(
        id: 'j',
        customerName: 'A',
        brand: 'B',
        model: 'C',
        status: 'Received',
        estimatedPrice: 900,
        payments: [
          Collection(amount: 300, method: 'UPI', at: _d(6)),
          Collection(amount: -50, method: 'Cash', at: _d(7)),
        ],
      ),
    ];
    final expenses = [
      Expense(id: 'e', amount: 250, kind: 'Tea & food', spentAt: _d(6)),
    ];
    final book = buildCashBook(
      range: _range,
      sales: sales,
      orders: orders,
      stock: const [],
      expenses: expenses,
    );

    num sum(Iterable<num> xs) => xs.fold<num>(0, (a, b) => a + b);

    // In minus out is the net; every entry is counted once.
    expect(book.net, book.moneyIn - book.moneyOut);
    expect(book.net, sum(book.entries.map((e) => e.amount)));
    // The method rows add to the net.
    expect(sum(book.byMethod.map((m) => m.net)), book.net);
    // The day rows add to the net.
    expect(sum(book.byDay.map((d) => d.net)), book.net);
    // The sources add to what moved.
    expect(sum(book.bySource.values), book.moneyIn + book.moneyOut);

    // The how-paid split is the bill and repair entries, nothing else.
    final split = paymentSplit(sales, _range, orders: orders);
    final withoutExpenses = buildCashBook(
      range: _range,
      sales: sales,
      orders: orders,
      stock: const [],
    );
    for (final m in split.methods) {
      expect(
        withoutExpenses.flowOf(m.method).net,
        m.collected,
        reason: '${m.method} in the split and in the book',
      );
    }
    expect(sum(split.methods.map((m) => m.collected)), withoutExpenses.net);
  });

  group('what is not settled yet', () {
    test('who owes whom, and what is only held', () {
      final owing = SecondHandDevice(
        id: 'sh',
        brand: 'Honor',
        model: 'Hot 30',
        purchasePrice: 6000,
        sellerPayments: [
          SellerPayment(amount: 4000, method: 'Cash', at: _d(2)),
        ],
      );
      final open = ServiceOrder(
        id: 'o',
        customerName: 'A',
        brand: 'B',
        model: 'C',
        status: 'In Progress',
        estimatedPrice: 900,
        payments: [Collection(amount: 300, method: 'UPI', at: _d(6))],
      );
      final p = moneyPosition(
        range: _range,
        sales: [
          _bill('a', 'Cash', 1000, paid: 400, paidBy: {'Cash': 400}),
        ],
        orders: [open],
        stock: [owing],
        customers: const [Customer(id: 'c', name: 'N', walletBalance: 150)],
        suppliers: [
          SupplierPurchase(
            id: 'sp',
            supplier: 'R',
            amount: 5000,
            boughtAt: _d(1),
          ),
        ],
      );
      expect(p.customersOwe.amount, 600);
      expect(p.owedToSellers.amount, 2000);
      expect(p.owedToSuppliers.amount, 5000);
      expect(p.repairAdvancesHeld.amount, 300);
      expect(p.walletCredit.amount, 150);
      expect(p.shopOwes, 2000 + 5000 + 150);
    });

    test('customers owe what is left on repairs too, as Home says', () {
      // A phone handed back with ₹400 of ₹1,000 left on their account, ₹100
      // of it paid since. Home and Due payments count the ₹300 with the
      // bills; Reports' "Customers owe you" left it out.
      final credit = ServiceOrder(
        id: 'r',
        customerId: 'c',
        customerName: 'A',
        brand: 'B',
        model: 'C',
        status: 'Completed',
        estimatedPrice: 1000,
        finalPrice: 1000,
        creditLeft: 400,
        pickupPayment: Collection(amount: 600, method: 'Cash', at: _d(4)),
        duePayments: [Collection(amount: 100, method: 'UPI', at: _d(6))],
        completedAt: _d(4),
      );
      final p = moneyPosition(
        range: _range,
        sales: [
          _bill('a', 'Cash', 1000, paid: 400, paidBy: {'Cash': 400}),
        ],
        orders: [credit],
        stock: const [],
        customers: const [],
      );
      expect(p.customersOwe.amount, 600 + 300);
      expect(p.customersOwe.count, 2);
    });

    test('outside labour paid through the job is not "no payment record"', () {
      // ₹500 agreed with the outside person, ₹300 paid from the job (that is
      // in Money out). Only ₹200 has no payment behind it; listing all ₹500
      // invited adding the ₹300 again as an expense.
      final done = ServiceOrder(
        id: 'o',
        customerName: 'A',
        brand: 'B',
        model: 'C',
        status: 'Completed',
        estimatedPrice: 900,
        finalPrice: 900,
        outsideLabourCost: 500,
        outsideLabourPayments: [
          Collection(amount: 300, method: 'Cash', at: _d(8)),
        ],
        completedAt: _d(9),
      );
      final p = moneyPosition(
        range: _range,
        sales: const [],
        orders: [done],
        stock: const [],
        customers: const [],
      );
      expect(p.repairOutsideLabour.amount, 200);

      final paidInFull = moneyPosition(
        range: _range,
        sales: const [],
        orders: [
          done.copyWith(
            outsideLabourPayments: [
              Collection(amount: 500, method: 'Cash', at: _d(8)),
            ],
          ),
        ],
        stock: const [],
        customers: const [],
      );
      expect(paidInFull.repairOutsideLabour.amount, 0);
      expect(paidInFull.hasCostsWithoutPayment, isFalse);
    });

    test('costs with no payment behind them are listed, not added to out', () {
      final done = ServiceOrder(
        id: 'o',
        customerName: 'A',
        brand: 'B',
        model: 'C',
        status: 'Completed',
        estimatedPrice: 900,
        finalPrice: 900,
        rawMaterialCost: 200,
        outsideLabourCost: 100,
        completedAt: _d(9),
      );
      final phone = SecondHandDevice(
        id: 'sh',
        brand: 'Honor',
        model: 'Hot 30',
        purchasePrice: 6000,
        otherCost: 50,
        repairs: const [RepairCost(description: 'screen', amount: 700)],
        purchasedAt: _d(2),
        sellerPayments: [
          SellerPayment(amount: 6000, method: 'Cash', at: _d(2)),
        ],
      );
      final p = moneyPosition(
        range: _range,
        sales: const [],
        orders: [done],
        stock: [phone],
        customers: const [],
      );
      expect(p.repairRawMaterial.amount, 200);
      expect(p.repairOutsideLabour.amount, 100);
      expect(p.phoneCosts.amount, 750);
      expect(p.hasCostsWithoutPayment, isTrue);
      // Money out is only what was paid: the phone, not its repair estimate.
      final book = buildCashBook(
        range: _range,
        sales: const [],
        orders: [done],
        stock: [phone],
      );
      expect(book.moneyOut, 6000);
    });
  });

  test('a phone sold without a bill is money in; one sold on a bill is not '
      'counted twice', () {
    final elsewhere = SecondHandDevice(
      id: 'p1',
      brand: 'Redmi',
      model: 'Note 13',
      status: 'sold',
      soldPrice: 9500,
      soldMethod: 'UPI',
      soldAt: _d(14),
    );
    // Sold on a bill: the bill carries the money; no method on the phone.
    final onBill = SecondHandDevice(
      id: 'p2',
      brand: 'Vivo',
      model: 'T2',
      status: 'sold',
      soldPrice: 12000,
      soldAt: _d(14),
    );
    final book = buildCashBook(
      range: _range,
      sales: const [],
      orders: const [],
      stock: [elsewhere, onBill],
    );
    expect(elsewhere.soldWithoutBill, isTrue);
    expect(onBill.soldWithoutBill, isFalse);
    expect(book.inOf(CashSource.phoneSold), 9500);
    expect(book.moneyIn, 9500);
    expect(book.flowOf('UPI').moneyIn, 9500);
    expect(book.entries.single.kindName, 'Phone sold, no bill');
    // Outside the period: not counted.
    final later = buildCashBook(
      range: DateRange(DateTime(2026, 12, 1), DateTime(2026, 12, 31)),
      sales: const [],
      orders: const [],
      stock: [elsewhere],
    );
    expect(later.isEmpty, isTrue);
  });
}
