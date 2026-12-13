// The months a record's money moved in: what Reports asks the server by, so
// an older month's report finds a balance collected on a bill finished
// before it.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/money_months.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';

void main() {
  test('a month is year and month, padded', () {
    expect(monthKey(DateTime(2026, 5, 31, 23, 59)), '2026-05');
    expect(monthKey(DateTime(2026, 12, 1)), '2026-12');
  });

  test('months of days: each once, oldest first, unknown days skipped', () {
    expect(
      moneyMonthsOf([
        DateTime(2026, 5, 2),
        null,
        DateTime(2026, 3, 9),
        DateTime(2026, 5, 20),
      ]),
      ['2026-03', '2026-05'],
    );
    expect(moneyMonthsOf(const []), isEmpty);
  });

  test('months between two days cross the year, either order', () {
    expect(monthsBetween(DateTime(2025, 11, 20), DateTime(2026, 2, 3)), [
      '2025-11',
      '2025-12',
      '2026-01',
      '2026-02',
    ]);
    expect(monthsBetween(DateTime(2026, 2, 3), DateTime(2025, 12, 9)), [
      '2025-12',
      '2026-01',
      '2026-02',
    ]);
    expect(monthsBetween(DateTime(2026, 7, 1), DateTime(2026, 7, 31)), [
      '2026-07',
    ]);
  });

  test('more than 30 months go in groups of 30 (one question each)', () {
    final months = monthsBetween(DateTime(2024, 1, 1), DateTime(2026, 7, 1));
    expect(months, hasLength(31));
    final groups = monthGroups(months);
    expect(groups.map((g) => g.length), [30, 1]);
    expect(groups.expand((g) => g), months);
  });

  test('has money between: any month of the record in the range', () {
    final may = DateTime(2026, 5, 1);
    final june = DateTime(2026, 6, 30);
    expect(hasMoneyBetween(['2026-03', '2026-06'], may, june), isTrue);
    expect(hasMoneyBetween(['2026-03', '2026-07'], may, june), isFalse);
    expect(hasMoneyBetween(const [], may, june), isFalse);
  });

  test('a bill: finished, a balance collected later, the refund', () {
    final sale = Sale(
      id: 's',
      status: SaleStatus.cancelled,
      amountPaid: 2000,
      completedAt: DateTime(2026, 3, 30),
      collections: [
        Collection(amount: 500, method: 'UPI', at: DateTime(2026, 5, 2)),
      ],
      refund: Collection(
        amount: 2000,
        method: 'Cash',
        at: DateTime(2026, 6, 1),
      ),
      items: const [SaleItem(description: 'x', unitPrice: 2000)],
    );
    expect(sale.moneyMonths, ['2026-03', '2026-05', '2026-06']);
    // Written with the bill, so the server can be asked by it.
    expect(sale.toMap()[kMoneyMonths], ['2026-03', '2026-05', '2026-06']);
    // A draft moved nothing.
    expect(
      const Sale(
        id: 'd',
        items: [SaleItem(description: 'x', unitPrice: 1)],
      ).moneyMonths,
      isEmpty,
    );
  });

  test('a job: the advance, its refund, the pickup and the outside work', () {
    final order = ServiceOrder(
      id: 'o',
      orderNumber: 'SO-1',
      customerName: 'Ravi',
      customerPhone: '9876543210',
      brand: 'Vivo',
      model: 'T2',
      payments: [
        Collection(amount: 500, method: 'Cash', at: DateTime(2026, 1, 28)),
        Collection(amount: -100, method: 'Cash', at: DateTime(2026, 2, 3)),
      ],
      pickupPayment: Collection(
        amount: 900,
        method: 'UPI',
        at: DateTime(2026, 3, 4),
      ),
      outsideLabourPayments: [
        Collection(amount: 300, method: 'Cash', at: DateTime(2026, 4, 9)),
      ],
    );
    expect(order.moneyMonths, ['2026-01', '2026-02', '2026-03', '2026-04']);
    expect(order.toMap()[kMoneyMonths], order.moneyMonths);
  });

  test('a phone bought: each payment to the seller', () {
    final device = SecondHandDevice(
      id: 'd',
      brand: 'Oppo',
      model: 'A5',
      purchasePrice: 8000,
      sellerPayments: [
        SellerPayment(amount: 5000, method: 'Cash', at: DateTime(2026, 8, 30)),
        SellerPayment(amount: 3000, method: 'UPI', at: DateTime(2026, 9, 2)),
      ],
    );
    expect(device.moneyMonths, ['2026-08', '2026-09']);
    expect(device.toMap()[kMoneyMonths], ['2026-08', '2026-09']);
  });

  test('a supplier purchase: each payment', () {
    final purchase = SupplierPurchase(
      id: 'p',
      supplier: 'Ritchie',
      amount: 5000,
      boughtAt: DateTime(2026, 1, 5),
      payments: [
        SupplierPayment(amount: 2000, method: 'UPI', at: DateTime(2026, 4, 1)),
      ],
    );
    expect(purchase.moneyMonths, ['2026-04']);
    expect(purchase.toMap()[kMoneyMonths], ['2026-04']);
  });
}
