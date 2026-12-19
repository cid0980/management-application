// What the shop owes its suppliers: one rule for what is due, shared by Home,
// the Suppliers page and Reports.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/supplier_repository.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';

SupplierPurchase _p(
  String id,
  String supplier,
  num amount, {
  List<num> paid = const [],
  DateTime? at,
}) => SupplierPurchase(
  id: id,
  supplier: supplier,
  amount: amount,
  boughtAt: at ?? DateTime(2026, 12, 1),
  payments: [
    for (final a in paid)
      SupplierPayment(amount: a, method: 'Cash', at: DateTime(2026, 12, 2)),
  ],
);

void main() {
  test('due is the amount less the payments, never below zero', () {
    expect(_p('a', 'X', 1000, paid: [300, 200]).due, 500);
    expect(_p('a', 'X', 1000, paid: [1000]).settled, isTrue);
    expect(_p('a', 'X', 100, paid: [150]).due, 0);
  });

  test('a purchase needs a supplier, an amount, and no overpayment', () {
    expect(supplierPurchaseProblem(_p('a', '', 100)), isNotNull);
    expect(supplierPurchaseProblem(_p('a', 'X', 0)), isNotNull);
    expect(supplierPurchaseProblem(_p('a', 'X', 100, paid: [150])), isNotNull);
    expect(supplierPurchaseProblem(_p('a', 'X', 100, paid: [100])), isNull);
  });

  test('a payment cannot be more than what is still owed', () {
    final p = _p('a', 'X', 1000, paid: [400]);
    expect(supplierPaymentProblem(p, 600), isNull);
    expect(supplierPaymentProblem(p, 601), contains('₹600'));
    expect(supplierPaymentProblem(p, 0), isNotNull);
  });

  test('balances group one supplier however it was typed, most owed first', () {
    final all = [
      _p('1', 'Ritchie Mobiles', 1000, paid: [200]),
      _p('2', 'ritchie  mobiles', 500),
      _p('3', 'Kumar', 5000, paid: [5000]),
      _p('4', 'Anand', 3000),
    ];
    final b = supplierBalances(all);
    expect(b.map((e) => e.name), ['Anand', 'Ritchie Mobiles', 'Kumar']);
    final ritchie = b[1];
    expect(ritchie.purchases.length, 2);
    expect(ritchie.bought, 1500);
    expect(ritchie.paid, 200);
    expect(ritchie.due, 1300);
    expect(totalOwedToSuppliers(all), 4300 + 0);
  });

  test('payments in a period are money out on the day paid', () {
    final all = [
      _p('1', 'X', 1000, paid: [300]),
    ];
    final inRange = supplierPaymentsIn(
      all,
      DateRange.day(DateTime(2026, 12, 2)),
    );
    expect(inRange.single.$2.amount, 300);
    expect(
      supplierPaymentsIn(all, DateRange.day(DateTime(2026, 12, 5))),
      isEmpty,
    );
  });

  test('the map round-trips with payments and the stored paid / due', () {
    final p = _p('1', 'X', 1000, paid: [250]);
    final map = p.toMap();
    expect(map['paid'], 250);
    expect(map['due'], 750);
    final back = SupplierPurchase.fromMap('1', map);
    expect(back.payments.single.amount, 250);
    expect(back.due, 750);
  });

  test('the store refuses a second payment that would overpay', () async {
    final store = InMemorySupplierStore(seed: [_p('1', 'X', 1000)]);
    await store.pay(
      '1',
      SupplierPayment(amount: 700, method: 'UPI', at: DateTime(2026, 12, 3)),
    );
    expect(store.byId('1')!.due, 300);
    await expectLater(
      store.pay(
        '1',
        SupplierPayment(amount: 400, method: 'Cash', at: DateTime(2026, 12, 3)),
      ),
      throwsA(isA<String>()),
    );
    expect(store.byId('1')!.due, 300);
  });

  test('a supplier name matches as the list groups it', () {
    expect(sameSupplierName('Ritchie Mobiles', 'ritchie  mobiles '), isTrue);
    expect(sameSupplierName('Ritchie', 'Ritchie Mobiles'), isFalse);
    expect(sameSupplierName('', ''), isFalse);
    expect(sameSupplierName(null, 'Ritchie'), isFalse);
  });

  test('a purchase keeps its note and the day it was bought', () {
    final p = SupplierPurchase(
      id: 'a',
      supplier: 'R',
      amount: 100,
      boughtAt: DateTime(2026, 12, 1, 10),
      note: 'Half the box was cracked',
    );
    final back = SupplierPurchase.fromMap('a', p.toMap());
    expect(back.note, 'Half the box was cracked');
    expect(back.boughtAt, DateTime(2026, 12, 1, 10));
  });
}
