import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/sales/scan_to_bill.dart';

void main() {
  const shelf = SecondHandDevice(
    id: 'a',
    brand: 'Vivo',
    model: 'Y21',
    imei: '354879104523681',
    imei2: '354879104523699',
    labelNumber: 26001,
    askingPrice: 9500,
  );
  const gone = SecondHandDevice(
    id: 'b',
    brand: 'Redmi',
    model: '13C',
    imei: '861234509876543',
    status: 'sold',
  );
  const glass = Product(id: 'p', name: 'Tempered glass', sku: 'TG-01');
  const cover = Product(id: 'q', name: 'Back cover', labelNumber: 26044);

  BillScan scan(String code) => findForBill(
    code,
    devices: const [shelf, gone],
    products: const [glass, cover],
  );

  test('a phone on the shelf, by either IMEI or its label', () {
    expect((scan('354879104523681') as BillScanHandset).device.id, 'a');
    expect((scan('3548 7910 4523 699') as BillScanHandset).device.id, 'a');
    expect((scan('26001') as BillScanHandset).device.id, 'a');
  });

  test('a phone already sold is not put on a bill, and says why', () {
    // It is in the shop's books: "nothing has this code" had it entered
    // again as a new phone.
    final found = scan('861234509876543');
    expect(found, isA<BillScanNotSellable>());
    expect((found as BillScanNotSellable).device.id, 'b');
  });

  test('a phone on the bench is said to be not ready, by its label too', () {
    const bench = SecondHandDevice(
      id: 'c',
      brand: 'Oppo',
      model: 'A17',
      imei: '359876543210987',
      labelNumber: 26077,
      status: 'repairing',
      askingPrice: 7000,
    );
    final found = findForBill(
      '26077',
      devices: const [bench],
      products: const [],
    );
    expect((found as BillScanNotSellable).device.id, 'c');
  });

  test('a product with the same label as a sold phone is still found', () {
    const soldLabel = SecondHandDevice(
      id: 'd',
      brand: 'Redmi',
      model: '12',
      imei: '861234509870000',
      labelNumber: 26044,
      status: 'sold',
    );
    final found = findForBill(
      '26044',
      devices: const [soldLabel],
      products: const [cover],
    );
    expect((found as BillScanProduct).product.id, 'q');
  });

  test('a product by its SKU, any case, or its label', () {
    expect((scan('tg-01') as BillScanProduct).product.id, 'p');
    expect((scan('26044') as BillScanProduct).product.id, 'q');
  });

  test('anything else is said to be nothing in the shop', () {
    expect(scan('8901234567890'), isA<BillScanNothing>());
    expect(scan('  '), isA<BillScanNothing>());
  });

  test('a 14-digit or 16-digit IMEI finds the same phone (#26)', () {
    // The Scanner said "in your shop" for these; the bill said "nothing".
    expect((scan('35487910452368') as BillScanHandset).device.id, 'a');
    expect((scan('3548791045236801') as BillScanHandset).device.id, 'a');
  });
}
