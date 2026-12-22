// What the shop still owes sellers for phones bought with an advance.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/seller_dues.dart';

SecondHandDevice _phone(
  String id, {
  required num price,
  required num paid,
  String seller = 'Ramesh',
  String phone = '9876543210',
  String? customerId,
  String status = 'available',
  DateTime? at,
}) => SecondHandDevice(
  id: id,
  brand: 'Honor',
  model: 'Hot $id',
  purchasePrice: price,
  sellerName: seller,
  sellerPhone: phone,
  sellerCustomerId: customerId,
  status: status,
  purchasedAt: at ?? DateTime(2026, 11, 20),
  sellerPayments: [SellerPayment(amount: paid, method: 'Cash')],
);

void main() {
  test('a fully paid phone owes nothing and is not listed', () {
    expect(sellerDues([_phone('a', price: 6000, paid: 6000)]), isEmpty);
  });

  test('one seller, two phones: one entry, the balances added', () {
    final dues = sellerDues([
      _phone('a', price: 6000, paid: 4000),
      _phone('b', price: 9000, paid: 5000),
    ]);
    expect(dues, hasLength(1));
    expect(dues.single.owed, 6000);
    expect(dues.single.phones.map((d) => d.id), ['a', 'b']);
    expect(totalOwedToSellers(dues), 6000);
  });

  test('a phone already sold still counts: the money is owed either way', () {
    final dues = sellerDues([
      _phone('a', price: 6000, paid: 1000, status: 'sold'),
    ]);
    expect(dues.single.owed, 5000);
  });

  test('different sellers are separate; the most owed comes first', () {
    final dues = sellerDues([
      _phone(
        'a',
        price: 3000,
        paid: 1000,
        seller: 'Small',
        phone: '9000000001',
      ),
      _phone('b', price: 9000, paid: 1000, seller: 'Big', phone: '9000000002'),
    ]);
    expect(dues.map((d) => d.name), ['Big', 'Small']);
  });

  test('the same customer record is one seller even if the number changed', () {
    final dues = sellerDues([
      _phone('a', price: 3000, paid: 0, customerId: 'c1', phone: '9000000001'),
      _phone('b', price: 3000, paid: 0, customerId: 'c1', phone: '9000000009'),
    ]);
    expect(dues, hasLength(1));
    expect(dues.single.owed, 6000);
  });

  test('the newest purchase is first, and the oldest sets "since"', () {
    final dues = sellerDues([
      _phone('new', price: 3000, paid: 0, at: DateTime(2026, 12, 1)),
      _phone('old', price: 3000, paid: 0, at: DateTime(2026, 10, 1)),
    ]);
    expect(dues.single.phones.first.id, 'new');
    expect(dues.single.since, DateTime(2026, 10, 1));
  });

  test('the balance is stored on the record, so it can be queried', () {
    final d = _phone('a', price: 6000, paid: 4000);
    expect(d.toMap()['owedToSeller'], 2000);
    expect(_phone('b', price: 6000, paid: 6000).toMap()['owedToSeller'], 0);
  });
}
