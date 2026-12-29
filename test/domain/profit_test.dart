import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/domain/reports/profit.dart';
import 'package:fm_shop/domain/reports/shop_report.dart';
import 'package:fm_shop/domain/sales/product_profit.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/service/service_order.dart';

ServiceOrder _job(
  String id, {
  required num charged,
  num raw = 0,
  num outside = 0,
  String status = 'Completed',
  DateTime? completedAt,
}) => ServiceOrder(
  id: id,
  orderNumber: 'SO-$id',
  customerName: 'Ramesh K',
  customerPhone: '9876543210',
  brand: 'Samsung',
  model: 'Galaxy M14',
  complaints: const ['Not charging'],
  estimatedPrice: charged,
  finalPrice: charged,
  rawMaterialCost: raw,
  outsideLabourCost: outside,
  status: status,
  completedAt: completedAt ?? DateTime(2026, 12, 19, 11),
);

void main() {
  final today = DateRange.day(DateTime(2026, 12, 19));

  test('repairs handed back today: charged less costs, less expenses', () {
    final p = buildProfit(
      range: today,
      sales: const [],
      orders: [
        _job('a', charged: 1500, raw: 400, outside: 300),
        _job('b', charged: 800, raw: 200),
        // Handed back yesterday: not today's.
        _job('c', charged: 999, completedAt: DateTime(2026, 12, 18, 11)),
        // Still on the bench: a quote, not profit.
        _job('d', charged: 700, status: 'Received'),
      ],
      stock: const [],
      expenses: [
        Expense(
          id: 'e1',
          amount: 100,
          kind: 'Tea',
          spentAt: DateTime(2026, 12, 19, 10),
        ),
        Expense(
          id: 'e2',
          amount: 50,
          kind: 'Tea',
          spentAt: DateTime(2026, 12, 18, 10),
        ),
      ],
    );
    expect(p.repairs, 1400);
    expect(p.jobs, 2);
    expect(p.expenses, 100);
    expect(p.handsets, 0);
    expect(p.products.profit, 0);
    expect(p.estimated, isFalse);
    expect(p.total, 1300);
  });

  test('the same job given twice counts once', () {
    final job = _job('a', charged: 1000, raw: 100);
    final p = buildProfit(
      range: today,
      sales: const [],
      orders: [job, job],
      stock: const [],
      expenses: const [],
    );
    expect(p.repairs, 900);
    expect(p.total, 900);
  });

  test('a phone given back unrepaired still cost what was spent (B-14)', () {
    ServiceOrder returned(String id, {num spent = 0, String stock = ''}) =>
        ServiceOrder(
          id: id,
          outsideLabourCost: spent,
          stockDeviceId: stock,
          status: 'Returned',
          completedAt: DateTime(2026, 12, 19, 11),
        );
    final p = buildProfit(
      range: today,
      sales: const [],
      orders: [
        returned('a', spent: 500),
        // Nothing spent, nothing made.
        returned('b'),
        // The shop's own phone: its cost is on the phone.
        returned('c', spent: 300, stock: 'sh-1'),
      ],
      stock: const [],
      expenses: const [],
    );
    expect(p.repairs, -500);
    expect(p.jobs, 1);
  });

  // A phone bill of 10,000 taken back with 9,500 given back: 500 kept.
  Sale takenBack(String id, {required DateTime backAt, DateTime? updatedAt}) =>
      Sale(
        id: id,
        status: SaleStatus.cancelled,
        amountPaid: 10000,
        refund: Collection(amount: 9500, method: 'Cash', at: backAt),
        updatedAt: updatedAt ?? backAt,
      );

  test('money kept on a returned bill is profit, on the day it went back '
      '(R-120)', () {
    final sales = [
      // Given back today, the record touched again tomorrow: today's.
      takenBack(
        'r1',
        backAt: DateTime(2026, 12, 19, 15),
        updatedAt: DateTime(2026, 12, 20, 9),
      ),
      // Given back yesterday: not today's.
      takenBack('r2', backAt: DateTime(2026, 12, 18, 15)),
    ];
    final p = buildProfit(
      range: today,
      sales: sales,
      orders: [_job('a', charged: 1000, raw: 100)],
      stock: const [],
      expenses: const [],
    );
    expect(p.kept, 500);
    expect(p.total, 900 + 500);
    // The report's own figure is the same number.
    final report = buildReport(
      range: today,
      sales: sales,
      orders: const [],
      stock: const [],
      customers: const [],
    );
    expect(report.keptOnReturns, p.kept);
    expect(keptOnReturnsIn(sales, today), 500);
  });

  test('a wallet refund is not taken off the profit (R-121)', () {
    final p = buildProfit(
      range: today,
      sales: const [],
      orders: [_job('a', charged: 1000)],
      stock: const [],
      expenses: [
        Expense(
          id: 'w1',
          amount: 300,
          kind: kWalletRefundKind,
          spentAt: DateTime(2026, 12, 19, 10),
        ),
        Expense(
          id: 'e1',
          amount: 100,
          kind: 'Tea',
          spentAt: DateTime(2026, 12, 19, 10),
        ),
      ],
    );
    expect(p.expenses, 100);
    expect(p.total, 900);
  });

  group('what most of it came from (R-122)', () {
    ProfitSummary sum({
      num repairs = 0,
      num handsets = 0,
      num products = 0,
      num kept = 0,
      num expenses = 0,
    }) => ProfitSummary(
      repairs: repairs,
      handsets: handsets,
      products: ProductProfit(profit: products),
      kept: kept,
      expenses: expenses,
    );
    const a = PhoneProfitLine(
      id: 'a',
      title: 'A14',
      soldFor: 30000,
      cost: 27000,
      profit: 3000,
    );

    test('the biggest part, not a phone that beat half of what is left', () {
      // Repairs 4,000 and one phone 3,000, then 2,000 spent: the phone is
      // more than half of the 5,000 left, but repairs made most.
      final m = profitMostly(
        sum(repairs: 4000, handsets: 3000, expenses: 2000),
        [a],
      );
      expect(m!.part, ProfitPart.repairs);
      expect(m.phone, isNull);
    });

    test('phones made most: the one phone when it made more than half', () {
      final m = profitMostly(sum(handsets: 3000, repairs: 1000), [a]);
      expect(m!.part, ProfitPart.phones);
      expect(m.phone!.id, 'a');
    });

    test('a loss on one part does not make another part "most"', () {
      // 3,000 of the 6,000 that made money is not more than half.
      expect(
        profitMostly(sum(repairs: 3000, products: 3000, handsets: -500), []),
        isNull,
      );
    });

    test('kept on returns counts in the sum but is never named', () {
      expect(profitMostly(sum(repairs: 1000, kept: 1500), []), isNull);
      expect(profitMostly(sum(kept: 1500), []), isNull);
    });

    test('no profit: nothing', () {
      expect(profitMostly(sum(repairs: 1000, expenses: 1500), []), isNull);
    });
  });
}
