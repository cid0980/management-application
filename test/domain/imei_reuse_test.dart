// Fix prompt 108, B7: a phone the shop sold can be bought again with the same
// IMEI; a number still on a phone in the shop is refused. Both IMEIs count.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/inventory/imei_reuse.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart' as stock;

SecondHandDevice _d(
  String id, {
  String imei = '',
  String imei2 = '',
  String status = stock.kAvailable,
  DateTime? at,
}) => SecondHandDevice(
  id: id,
  brand: 'Samsung',
  model: 'A14',
  imei: imei,
  imei2: imei2,
  status: status,
  purchasedAt: at,
);

void main() {
  const n = '490154203237518';
  final newOne = _d('new', imei: n, at: DateTime(2026, 12, 1));

  test('a phone stored as "Sold" (another spelling) does not block it', () {
    final old = _d('old', imei: n, status: 'Sold', at: DateTime(2026, 6, 1));
    expect(old.isSold, isTrue);
    expect(imeiStillInShop(newOne, [old]), isNull);
    expect(soldBefore(newOne, [old])?.id, 'old');
  });

  test('every earlier record sold: accepted, and the old one is linked', () {
    final old = _d(
      'old',
      imei: n,
      status: stock.kSold,
      at: DateTime(2026, 10, 1),
    );
    expect(imeiStillInShop(newOne, [old]), isNull);
    expect(soldBefore(newOne, [old])?.id, 'old');
  });

  test('a phone still in the shop with it: refused, either IMEI box', () {
    final inStock = _d('s', imei: n, at: DateTime(2026, 11, 1));
    expect(imeiStillInShop(newOne, [inStock]), 'imei');
    final second = _d('x', imei: '111', imei2: n, status: stock.kRepairing);
    expect(imeiStillInShop(newOne, [second]), 'imei');
    final asSecond = _d('n2', imei2: n);
    expect(imeiStillInShop(asSecond, [inStock]), 'imei2');
  });

  test('newest first', () {
    final a = _d('a', imei: n, status: stock.kSold, at: DateTime(2026, 1, 1));
    final b = _d('b', imei: n, status: stock.kSold, at: DateTime(2026, 6, 1));
    expect(sameImeiAs(newOne, [a, b]).map((d) => d.id), ['b', 'a']);
  });
}
