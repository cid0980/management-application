import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/products/product_list.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

Product _p(
  String id,
  String name, {
  String supplier = '',
  int stock = 0,
  int level = 3,
  int qty = 0,
}) => Product(
  id: id,
  name: name,
  supplier: supplier,
  stockCount: stock,
  reorderLevel: level,
  reorderQuantity: qty,
);

void main() {
  group('how many to ask for', () {
    test('the shop\'s own number wins ("five at a time")', () {
      expect(_p('a', 'Guard', stock: 1, qty: 5).orderQuantity, 5);
    });
    test('none chosen: enough to get back above the level', () {
      // level 3, have 1: target 4, so 3.
      expect(_p('a', 'Guard', stock: 1).orderQuantity, 3);
    });
    test('no level set and out: one, never zero', () {
      expect(_p('a', 'Guard', level: 0).orderQuantity, 1);
    });
    test('it round-trips and an old record reads as none chosen', () {
      final p = _p('a', 'Guard', qty: 5);
      expect(Product.fromMap('a', p.toMap()).reorderQuantity, 5);
      expect(Product.fromMap('a', const {'name': 'x'}).reorderQuantity, 0);
    });
  });

  group('one message per supplier', () {
    final all = [
      _p('1', 'Tempered glass', supplier: 'Chennai Traders', stock: 1),
      _p('2', 'Type-C cable', supplier: ' chennai  traders', stock: 0, qty: 10),
      _p('3', 'Back cover', supplier: 'Salem Supplies', stock: 0),
      _p('4', 'Plenty', supplier: 'Salem Supplies', stock: 50),
      _p('5', 'No supplier', stock: 0),
    ];

    test(
      'grouped by supplier (case and spacing ignored); only what is low',
      () {
        final orders = ordersBySupplier(all);
        expect(orders.map((o) => o.supplier), [
          'Chennai Traders',
          'Salem Supplies',
          '',
        ]);
        expect(orders[0].products.map((p) => p.name), [
          'Type-C cable', // out of stock leads
          'Tempered glass',
        ]);
        expect(orders[1].products.map((p) => p.name), ['Back cover']);
      },
    );

    test('the message says who, what, how many, and what is left', () {
      final o = ordersBySupplier(all).first;
      final text = supplierOrderMessage(
        supplier: o.supplier,
        products: o.products,
        shopName: 'Test Shop',
      );
      expect(text, contains('Hello Chennai Traders,'));
      expect(text, contains('this is Test Shop'));
      expect(text, contains('• Type-C cable — 10 pcs (we are out)'));
      expect(text, contains('• Tempered glass — 3 pcs (we have 1)'));
    });
  });

  group('a supplier\'s number', () {
    test('kept by name, case and spacing ignored, and it round-trips', () {
      final s = ShopSettings.initial().copyWith(
        supplierPhones: {'chennai traders': '9876543210'},
      );
      expect(s.supplierPhone('  Chennai Traders '), '9876543210');
      expect(s.supplierPhone('Nobody'), '');
      final back = ShopSettings.fromMap(s.toMap());
      expect(back.supplierPhone('Chennai Traders'), '9876543210');
    });
  });
}
