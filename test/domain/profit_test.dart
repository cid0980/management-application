import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/domain/reports/profit.dart';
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
}
