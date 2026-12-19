// Fix prompt 108, B8 and B10: a discount on the whole bill, and the loan
// number on a financed bill.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';

void main() {
  const lines = [
    SaleItem(description: 'Cover', unitPrice: 300),
    SaleItem(description: 'Charger', unitPrice: 700, discount: 50),
  ];

  group('a discount on the whole bill', () {
    test('comes off the total and is counted as discount', () {
      final t = billTotals(lines, billDiscount: 100);
      expect(t.gross, 1000);
      expect(t.discount, 150);
      expect(t.total, 850);
    });

    test('never takes the bill below zero', () {
      final t = billTotals(lines, billDiscount: 5000);
      expect(t.total, 0);
      expect(t.discount, 1000);
    });

    test('a negative amount never raises the bill', () {
      expect(billTotals(lines, billDiscount: -200).total, 950);
    });

    test('a bill keeps it, with why and who, through saving', () {
      const sale = Sale(
        id: 's',
        items: lines,
        billDiscount: 100,
        billDiscountReason: 'Regular customer',
        billDiscountBy: 'Asen',
      );
      final back = Sale.fromMap('s', sale.toMap());
      expect(back.billDiscount, 100);
      expect(back.billDiscountReason, 'Regular customer');
      expect(back.billDiscountBy, 'Asen');
      expect(back.totals.total, 850);
    });

    test('an old bill without it reads as none', () {
      final m = const Sale(id: 's', items: lines).toMap()
        ..remove('billDiscount')
        ..remove('billDiscountReason')
        ..remove('billDiscountBy');
      expect(Sale.fromMap('s', m).totals.total, 950);
    });
  });

  test('the loan number of a financed bill is kept', () {
    const sale = Sale(id: 's', items: lines, financeRef: ' BAJ-1234 ');
    expect(Sale.fromMap('s', sale.toMap()).financeRef, 'BAJ-1234');
    // Written empty when there is none, so a re-save can clear it (S2).
    expect(const Sale(id: 's', items: lines).toMap()['financeRef'], '');
  });
}
