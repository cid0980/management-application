// Backend hunt (after fix prompt 113): a bill takes its stock off ONCE, even if
// it is asked to twice (a second till, a retry after a lost answer).
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/domain/products/product.dart';

void main() {
  test('the same bill, asked twice, moves the stock once', () async {
    final store = InMemoryProductStore(
      seed: [
        const Product(
          id: 'p-1',
          name: 'Screen guard',
          sellingPrice: 150,
          stockCount: 10,
        ),
      ],
    );
    addTearDown(store.dispose);
    await store.sell('p-1', quantity: 3, saleId: 's-1');
    await store.sell('p-1', quantity: 3, saleId: 's-1');
    expect(store.byId('p-1')!.stockCount, 7);
    expect(
      store.history('p-1').where((m) => m.reference == 's-1'),
      hasLength(1),
    );
  });

  test('a different bill is a different sale', () async {
    final store = InMemoryProductStore(
      seed: [
        const Product(
          id: 'p-1',
          name: 'Screen guard',
          sellingPrice: 150,
          stockCount: 10,
        ),
      ],
    );
    addTearDown(store.dispose);
    await store.sell('p-1', quantity: 3, saleId: 's-1');
    await store.sell('p-1', quantity: 2, saleId: 's-2');
    expect(store.byId('p-1')!.stockCount, 5);
  });

  test('a return after the sale still puts the stock back', () async {
    final store = InMemoryProductStore(
      seed: [
        const Product(
          id: 'p-1',
          name: 'Screen guard',
          sellingPrice: 150,
          stockCount: 10,
        ),
      ],
    );
    addTearDown(store.dispose);
    await store.sell('p-1', quantity: 3, saleId: 's-1');
    await store.returnStock(
      'p-1',
      quantity: 3,
      reason: 'Bill cancelled',
      reference: 's-1',
    );
    expect(store.byId('p-1')!.stockCount, 10);
  });
}
