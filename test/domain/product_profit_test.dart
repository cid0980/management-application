import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/sales/product_profit.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';

const _cable = SaleItem(
  description: 'Type-C cable',
  unitPrice: 300,
  quantity: 2,
  source: LineSource.product,
  recordId: 'p-1',
  costPrice: 120,
);

const _phone = SaleItem(
  description: 'Galaxy A54',
  unitPrice: 12000,
  source: LineSource.secondHand,
  recordId: 'h-1',
);

const _fitting = SaleItem(description: 'Fitting', unitPrice: 100);

Sale _bill(
  List<SaleItem> items, {
  num billDiscount = 0,
  SaleStatus status = SaleStatus.completed,
}) => Sale(id: 's', items: items, billDiscount: billDiscount, status: status);

void main() {
  test('a product line: what it went out at less its saved cost', () {
    final p = productProfitOf(_bill(const [_cable]));
    // 2 × 300 − 2 × 120
    expect(p.profit, 360);
    expect(p.takings, 600);
    expect(p.cost, 240);
    expect(p.lines, 1);
    expect(p.estimated, isFalse);
  });

  test('the line discount comes off the takings', () {
    final p = productProfitOf(_bill([_cable.copyWith(discount: 100)]));
    expect(p.profit, 260);
  });

  test('second-hand and manual lines are left out', () {
    final p = productProfitOf(_bill(const [_cable, _phone, _fitting]));
    expect(p.lines, 1);
    expect(p.profit, 360);
  });

  test('a discount on the whole bill is shared over the lines', () {
    // 600 of cable on a 600 bill carries all of the 100 off.
    final p = productProfitOf(_bill(const [_cable], billDiscount: 100));
    expect(p.takings, 500);
    expect(p.profit, 260);
  });

  test('an old line with no cost uses the fallback and says so', () {
    const old = SaleItem(
      description: 'Cover',
      unitPrice: 200,
      quantity: 3,
      source: LineSource.product,
      recordId: 'p-2',
    );
    final p = productProfitOf(_bill(const [old]), fallbackCost: (_) => 50);
    expect(p.profit, 450);
    expect(p.estimated, isTrue);

    final none = productProfitOf(_bill(const [old]));
    expect(none.profit, 600);
    expect(none.estimated, isTrue);
  });

  test('only completed bills count across many', () {
    final p = productProfitOfSales([
      _bill(const [_cable]),
      _bill(const [_cable], status: SaleStatus.draft),
      _bill(const [_cable], status: SaleStatus.cancelled),
    ]);
    expect(p.profit, 360);
    expect(p.lines, 1);
  });

  test('the cost price is kept on the line and read back', () {
    final back = SaleItem.fromMap(_cable.toMap());
    expect(back.costPrice, 120);
    expect(back.copyWith(quantity: 5).costPrice, 120);
    // A line saved before it was kept reads as 0.
    final old = _cable.toMap()..remove('costPrice');
    expect(SaleItem.fromMap(old).costPrice, 0);
  });
}
