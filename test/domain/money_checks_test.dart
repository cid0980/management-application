// MONEY CHECKS
//
// Every money figure the shop reads is worked out more than once: the profit
// card, the second-hand margin, the cash book, what is owed. These tests put
// the same real day through all of them and check they say the same thing,
// so a wrong number fails the build before it reaches a phone.
//
// The first case is the owner's own day (20 Dec 2026): a phone bought for
// 25,000, 15,000 paid to the seller, sold for 30,000, and the last 10,000
// paid to the seller after the sale. The profit is 5,000 on every card, and
// paying the seller later does not move it.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/customers/wallet.dart';
import 'package:fm_shop/domain/inventory/cost_check.dart';
import 'package:fm_shop/domain/inventory/purchase_costing.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/reports/cash_book.dart';
import 'package:fm_shop/domain/reports/position.dart';
import 'package:fm_shop/domain/reports/profit.dart';
import 'package:fm_shop/domain/reports/shop_report.dart';
import 'package:fm_shop/domain/sales/payment_methods.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/service_order.dart';

final _day = DateTime(2026, 12, 20);
final _today = DateRange.day(_day);
DateTime _at(int h) => DateTime(2026, 12, 20, h);

SecondHandDevice _phone({
  required List<SellerPayment> paid,
  bool sold = true,
  List<RepairCost> repairs = const [],
  num otherCost = 0,
}) => SecondHandDevice(
  id: 'a14',
  brand: 'Samsung',
  model: 'Galaxy A14',
  status: sold ? kSold : kAvailable,
  purchasePrice: 25000,
  askingPrice: 30000,
  repairs: repairs,
  otherCost: otherCost,
  soldPrice: sold ? 30000 : null,
  purchasedAt: _at(10),
  soldAt: sold ? _at(12) : null,
  sellerPayments: paid,
);

final _bill = Sale(
  id: 'inv1',
  invoiceNumber: 'INV-20261220-001',
  status: SaleStatus.completed,
  paymentMethod: 'Cash',
  amountPaid: 30000,
  paidBy: const {'Cash': 30000},
  completedAt: _at(12),
  items: const [
    SaleItem(
      description: 'Samsung Galaxy A14',
      unitPrice: 30000,
      source: LineSource.secondHand,
      recordId: 'a14',
    ),
  ],
);

final _first = SellerPayment(amount: 15000, method: 'Cash', at: _at(10));
final _rest = SellerPayment(amount: 10000, method: 'Cash', at: _at(13));

ProfitSummary _profit(List<SecondHandDevice> stock, {DateRange? range}) =>
    buildProfit(
      range: range ?? _today,
      sales: [_bill],
      orders: const [],
      stock: stock,
      expenses: const [],
    );

ShopReport _report(List<SecondHandDevice> stock, {DateRange? range}) =>
    buildReport(
      range: range ?? _today,
      sales: [_bill],
      orders: const [],
      stock: stock,
      customers: const [],
    );

void main() {
  group('a phone sold before the seller was paid in full', () {
    test('the cost is the buy price once, whatever was paid so far', () {
      final half = _phone(paid: [_first]);
      final full = _phone(paid: [_first, _rest]);
      expect(half.costing.totalCost, 25000);
      expect(full.costing.totalCost, 25000);
      expect(half.costing.realisedProfit, 5000);
      expect(full.costing.realisedProfit, 5000);
      expect(half.owedToSeller, 10000);
      expect(full.owedToSeller, 0);
      expect(full.paidToSeller, 25000);
    });

    test('profit card and second-hand margin both say 5,000', () {
      for (final paid in [
        [_first],
        [_first, _rest],
      ]) {
        final stock = [_phone(paid: paid)];
        final profit = _profit(stock);
        final report = _report(stock);
        expect(profit.handsets, 5000);
        expect(profit.handsetsSold, 1);
        expect(profit.total, 5000);
        expect(report.handsetMargin, 5000);
        expect(report.handsetRevenue, 30000);
        expect(report.handsetCost, 25000);
      }
    });

    test('money in and out: 30,000 in, 25,000 out, 5,000 left', () {
      final book = buildCashBook(
        range: _today,
        sales: [_bill],
        orders: const [],
        stock: [
          _phone(paid: [_first, _rest]),
        ],
      );
      expect(book.moneyIn, 30000);
      expect(book.moneyOut, 25000);
      expect(book.net, 5000);
    });

    test('what is owed: 10,000 to the seller until paid, then nothing', () {
      MoneyPosition position(List<SellerPayment> paid) => moneyPosition(
        range: _today,
        sales: [_bill],
        orders: const [],
        stock: [_phone(paid: paid)],
        customers: const [],
      );
      expect(position([_first]).owedToSellers.amount, 10000);
      expect(position([_first, _rest]).owedToSellers.amount, 0);
      // The seller payments are not costs written on the phone.
      expect(position([_first, _rest]).phoneCosts.amount, 0);
    });

    test('paying the seller on a later day does not change any profit', () {
      final later = SellerPayment(
        amount: 10000,
        method: 'UPI',
        at: DateTime(2026, 12, 24, 11),
      );
      final stock = [
        _phone(paid: [_first, later]),
      ];
      expect(_profit(stock).handsets, 5000);
      final dayOfPayment = DateRange.day(DateTime(2026, 12, 24));
      expect(_profit(stock, range: dayOfPayment).handsets, 0);
      expect(_report(stock, range: dayOfPayment).handsetMargin, 0);
    });
  });

  group('every card agrees with the others', () {
    test('profit card and second-hand margin are the same sum', () {
      final cases = [
        _phone(paid: [_first]),
        _phone(
          paid: [_first, _rest],
          repairs: const [RepairCost(description: 'Display', amount: 1400)],
          otherCost: 150,
        ),
        _phone(paid: const [], sold: false),
      ];
      for (final d in cases) {
        final profit = _profit([d]);
        final report = _report([d]);
        expect(profit.handsets, report.handsetMargin, reason: d.id);
        expect(
          report.handsetRevenue - report.handsetCost,
          report.handsetMargin,
        );
      }
    });

    test('a repair on the phone comes off the profit once', () {
      final d = _phone(
        paid: [_first, _rest],
        repairs: const [RepairCost(description: 'Display', amount: 1400)],
      );
      expect(_profit([d]).handsets, 3600);
      expect(_report([d]).handsetMargin, 3600);
    });
  });

  group('bills paid in parts', () {
    test('what is owed is the total less what was paid', () {
      expect(balanceDueFor(total: 5000, paid: 2000, method: 'Cash'), 3000);
      expect(balanceDueFor(total: 5000, paid: 5000, method: 'Cash'), 0);
      // Paid more than the bill: nothing owed, never a negative.
      expect(balanceDueFor(total: 5000, paid: 6000, method: 'Cash'), 0);
    });
  });

  group('wallets', () {
    test('top up, spend, and never below zero', () {
      var balance = 0 as num;
      final topUp = applyMove(
        balance,
        const WalletMove(
          kind: WalletMoveKind.credit,
          amount: 500,
          reason: 'Top up',
        ),
      );
      expect(topUp.allowed, isTrue);
      balance = topUp.newBalance;
      expect(balance, 500);

      final spend = applyMove(
        balance,
        const WalletMove(
          kind: WalletMoveKind.debit,
          amount: 300,
          reason: 'Against bill INV-1',
        ),
      );
      expect(spend.allowed, isTrue);
      balance = spend.newBalance;
      expect(balance, 200);

      final tooMuch = applyMove(
        balance,
        const WalletMove(
          kind: WalletMoveKind.debit,
          amount: 300,
          reason: 'Against bill INV-2',
        ),
      );
      expect(tooMuch.allowed, isFalse);
      expect(tooMuch.newBalance, 200);
    });
  });

  group('repair handed back with a discount', () {
    test('profit is what was charged after the discount, less costs', () {
      final job = ServiceOrder(
        id: 'r1',
        orderNumber: 'SO-r1',
        customerName: 'Ramesh K',
        customerPhone: '9876543210',
        brand: 'Samsung',
        model: 'Galaxy M14',
        complaints: const ['Not charging'],
        estimatedPrice: 2000,
        finalPrice: 1800,
        discount: 200,
        rawMaterialCost: 500,
        status: 'Completed',
        completedAt: _at(15),
      );
      expect(job.realisedProfit, 1300);
      final profit = buildProfit(
        range: _today,
        sales: const [],
        orders: [job],
        stock: const [],
        expenses: const [],
      );
      expect(profit.repairs, 1300);
      expect(profit.total, 1300);
    });
  });

  group('repair paid in two ways at hand-over (owner, 2026-12-22)', () {
    final job = ServiceOrder(
      id: 'r2',
      orderNumber: 'SO-r2',
      customerName: 'Ramesh K',
      customerPhone: '9876543210',
      brand: 'Samsung',
      model: 'Galaxy M14',
      complaints: const ['Not charging'],
      estimatedPrice: 1200,
      finalPrice: 1200,
      status: 'Completed',
      completedAt: _at(15),
      pickupPayment: Collection(amount: 1200, method: 'Cash', at: _at(15)),
      pickupParts: [
        Collection(amount: 800, method: 'Cash', at: _at(15)),
        Collection(amount: 400, method: 'UPI', at: _at(15)),
      ],
    );

    test('the drawer gets the cash part, the bank the UPI part', () {
      final book = buildCashBook(
        range: _today,
        sales: const [],
        orders: [job],
        stock: const [],
      );
      num by(String m) => book.entries
          .where((e) => e.method == m)
          .fold<num>(0, (t, e) => t + e.amount);
      expect(by('Cash'), 800);
      expect(by('UPI'), 400);
      expect(book.moneyIn, 1200);
    });

    test('the total is counted once, not twice', () {
      expect(paidAtPickup(job), 1200);
      expect(repairTakingsOn([job], _day), 1200);
      expect(billBalanceDue(job), 0);
    });

    test('the parts are only made when both are more than 0', () {
      expect(pickupSplitParts(paidNow: 1200, cash: 0), isEmpty);
      expect(pickupSplitParts(paidNow: 1200, cash: 1200), isEmpty);
      expect(pickupSplitParts(paidNow: 1200, cash: 1500), isEmpty);
      expect(pickupSplitParts(paidNow: 0, cash: 100), isEmpty);
      final parts = pickupSplitParts(paidNow: 1200, cash: 800.5);
      expect([for (final p in parts) (p.method, p.amount)], [
        ('Cash', 800.5),
        ('UPI', 399.5),
      ]);
    });

    test('the one method kept is the bigger part, never "Split"', () {
      expect(pickupKeptMethod(job.pickupParts, 'Split'), 'Cash');
      expect(
        pickupKeptMethod(pickupSplitParts(paidNow: 1200, cash: 200), 'Split'),
        'UPI',
      );
      expect(pickupKeptMethod(const [], 'Split'), 'Cash');
      expect(pickupKeptMethod(const [], 'Card'), 'Card');
    });

    test('a job from before the split reads as one payment', () {
      final old = ServiceOrder.fromMap('r3', {
        'orderNumber': 'SO-r3',
        'status': 'Completed',
        'finalPrice': 900,
        'pickupPayment': {
          'amount': 900,
          'method': 'UPI',
          'at': _at(15).toIso8601String(),
        },
      });
      expect(old.pickupParts, isEmpty);
      expect(
        [for (final p in repairPayments(old)) (p.method, p.amount)],
        [('UPI', 900)],
      );
    });
  });

  group('a cost as big as the phone is asked about', () {
    test('the 20 Dec slip: a 25,000 repair on a 25,000 phone', () {
      expect(costNeedsCheck(25000, 25000), isTrue);
      expect(costNeedsCheck(30000, 25000), isTrue);
      // An ordinary repair goes straight in.
      expect(costNeedsCheck(1400, 25000), isFalse);
      // No buy price typed yet: nothing to compare with.
      expect(costNeedsCheck(1400, 0), isFalse);
      expect(costNeedsCheck(0, 25000), isFalse);
    });

    test('kept by mistake, it turns a 5,000 profit into a 20,000 loss', () {
      final slip = _phone(
        paid: [_first, _rest],
        repairs: const [RepairCost(description: 'Display', amount: 25000)],
      );
      expect(_profit([slip]).handsets, -20000);
      expect(_report([slip]).handsetMargin, -20000);
      expect(_report([slip]).handsetCost, 50000);
    });
  });

  group('a repair cost added to the selling price', () {
    test('ticked: the price goes up by the cost; not ticked: it stays', () {
      expect(priceWithCost(30000, 2000, add: true), 32000);
      expect(priceWithCost(30000, 2000, add: false), 30000);
      expect(priceWithCost(30000, 0, add: true), 30000);
    });

    test('sold at the raised price, the profit is what it was before', () {
      final repaired = SecondHandDevice(
        id: 'a14',
        brand: 'Samsung',
        model: 'Galaxy A14',
        status: kSold,
        purchasePrice: 25000,
        askingPrice: priceWithCost(30000, 2000, add: true),
        repairs: const [RepairCost(description: 'Display', amount: 2000)],
        soldPrice: priceWithCost(30000, 2000, add: true),
        purchasedAt: _at(10),
        soldAt: _at(12),
        sellerPayments: [_first, _rest],
      );
      expect(repaired.costing.realisedProfit, 5000);
      expect(repaired.costing.expectedProfit, 5000);
    });
  });
}
