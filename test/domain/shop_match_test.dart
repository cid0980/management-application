import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/labels/shop_match.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/service/service_order.dart';

// Owner, 2026-12-24: a scanned phone is looked for in the shop first. In
// the shop: its page. Not in the shop: Buy.
void main() {
  const imei = '356938035643809';

  SecondHandDevice phone(
    String id, {
    String first = '',
    String second = '',
    String status = kAvailable,
    DateTime? soldAt,
  }) => SecondHandDevice(
    id: id,
    brand: 'Samsung',
    model: 'Galaxy A14',
    imei: first,
    imei2: second,
    status: status,
    soldAt: soldAt,
  );

  group('findInShop', () {
    test('a phone in stock is found by its first IMEI', () {
      final m = findInShop(imei, devices: [phone('a', first: imei)]);
      expect(m.inShop?.id, 'a');
      expect(m.isEmpty, isFalse);
    });

    test('and by its second IMEI', () {
      final m = findInShop(
        imei,
        devices: [phone('b', first: '354879104523682', second: imei)],
      );
      expect(m.inShop?.id, 'b');
    });

    test('14 digits (no check digit) or 16 (IMEISV) are the same phone', () {
      final devices = [phone('a', first: imei)];
      expect(findInShop(imei.substring(0, 14), devices: devices).inShop?.id,
          'a');
      expect(findInShop('${imei.substring(0, 14)}01', devices: devices)
          .inShop?.id, 'a');
    });

    test('spaces and dashes in the scan do not matter', () {
      final m = findInShop('35-693803 564380 9', devices: [phone('a', first: imei)]);
      expect(m.inShop?.id, 'a');
    });

    test('a sold phone is "had before", not in the shop', () {
      final m = findInShop(
        imei,
        devices: [
          phone('old', first: imei, status: kSold, soldAt: DateTime(2026, 1, 1)),
          phone('older', first: imei, status: kSold, soldAt: DateTime(2025, 6, 1)),
        ],
      );
      expect(m.inShop, isNull);
      expect(m.hadBefore.map((d) => d.id), ['old', 'older']);
    });

    test('a phone bought back after a sale is in the shop', () {
      final m = findInShop(
        imei,
        devices: [
          phone('old', first: imei, status: kSold, soldAt: DateTime(2026, 1, 1)),
          phone('again', first: imei),
        ],
      );
      expect(m.inShop?.id, 'again');
      expect(m.hadBefore.single.id, 'old');
    });

    test('repairs on the phone are found by IMEI', () {
      final m = findInShop(
        imei,
        repairs: [
          ServiceOrder(id: 'r1', brand: 'Samsung', model: 'A14', imei: imei),
          const ServiceOrder(id: 'r2', imei: '354879104523682'),
        ],
      );
      expect(m.repairs.single.id, 'r1');
      expect(m.inShop, isNull);
    });

    test('a record seen twice (live list and server) is counted once', () {
      final d = phone('a', first: imei, status: kSold);
      final m = findInShop(imei, devices: [d, d]);
      expect(m.hadBefore, hasLength(1));
    });

    test("a product's barcode finds the product", () {
      final m = findInShop(
        '8901234567890',
        products: const [
          Product(id: 'p1', name: 'Charger', sku: '8901234567890', stockCount: 3),
        ],
      );
      expect(m.product?.id, 'p1');
      expect(m.inShop, isNull);
    });

    test('nothing in the shop is empty, and Buy leads', () {
      final m = findInShop(imei, devices: [phone('x', first: '354879104523682')]);
      expect(m.isEmpty, isTrue);
    });

    test('an empty scan finds nothing', () {
      expect(findInShop('  ', devices: [phone('a', first: imei)]).isEmpty, isTrue);
    });
  });

  group('shopModelFor', () {
    test('the phone in the shop names the model', () {
      final m = findInShop(imei, devices: [phone('a', first: imei)]);
      final model = shopModelFor(m);
      expect(model?.brand, 'Samsung');
      expect(model?.model, 'Galaxy A14');
    });

    test('a repair names it when no phone does', () {
      final m = findInShop(
        imei,
        repairs: [
          const ServiceOrder(id: 'r1', brand: 'Vivo', model: 'Y21', imei: imei),
        ],
      );
      expect(shopModelFor(m)?.model, 'Y21');
    });

    test('nothing found: null', () {
      expect(shopModelFor(const ShopMatch()), isNull);
    });
  });
}
