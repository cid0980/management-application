import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/repair_parts.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/common/counters.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/products/stock_movement.dart';
import 'package:fm_shop/domain/service/service_order.dart';

const _battery = Product(
  id: 'p-1',
  name: 'Battery',
  brand: 'Samsung',
  category: 'Parts',
  costPrice: 600,
  sellingPrice: 1200,
  stockCount: 3,
  reorderLevel: 1,
);

ServiceOrder _job(String id) => ServiceOrder(
  id: id,
  orderNumber: 'SO-1',
  customerId: 'c-1',
  customerPhone: '9876543210',
  brand: 'Samsung',
  model: 'Galaxy M14',
  complaints: const ['Battery drains'],
  status: 'In Progress',
  receivedAt: DateTime(2026, 3, 1),
);

void main() {
  test('a part fitted from stock: off the shelf and on the job', () async {
    final products = InMemoryProductStore(seed: const [_battery]);
    final repairs = InMemoryServiceStore(
      seed: [_job('a')],
      checklist: const [],
      counter: InMemoryCounter(),
    );
    addTearDown(products.dispose);
    addTearDown(repairs.dispose);

    final moved = await fitPartFromStock(
      products: products,
      repairs: repairs,
      order: repairs.byId('a')!,
      part: _battery,
    );

    expect(moved.allowed, isTrue);
    expect(products.byId('p-1')!.stockCount, 2);
    expect(products.history('p-1').first.kind, StockMoveKind.usedOnRepair);
    expect(repairs.byId('a')!.partsUsed.single.unitCost, 600);
  });

  test(
    'when the part cannot go on the job, it goes back on the shelf',
    () async {
      // The shelf was taken down first and the job written second. When the
      // second write failed (the job deleted on another phone, no internet for
      // the transaction), the part was gone from stock and on no job.
      final products = InMemoryProductStore(seed: const [_battery]);
      final repairs = InMemoryServiceStore(
        seed: const [],
        checklist: const [],
        counter: InMemoryCounter(),
      );
      addTearDown(products.dispose);
      addTearDown(repairs.dispose);

      await expectLater(
        fitPartFromStock(
          products: products,
          repairs: repairs,
          order: _job('gone'),
          part: _battery,
        ),
        throwsA(isA<NoSuchOrder>()),
      );
      expect(products.byId('p-1')!.stockCount, 3);
    },
  );

  test('an empty shelf leaves the job as it was', () async {
    final products = InMemoryProductStore(
      seed: [_battery.copyWith(stockCount: 0)],
    );
    final repairs = InMemoryServiceStore(
      seed: [_job('a')],
      checklist: const [],
      counter: InMemoryCounter(),
    );
    addTearDown(products.dispose);
    addTearDown(repairs.dispose);

    final moved = await fitPartFromStock(
      products: products,
      repairs: repairs,
      order: repairs.byId('a')!,
      part: _battery,
    );
    expect(moved.allowed, isFalse);
    expect(repairs.byId('a')!.partsUsed, isEmpty);
  });
}
