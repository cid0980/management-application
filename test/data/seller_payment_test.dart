// Backend hunt (after fix prompt 113): a payment to a seller is added to the
// record as it stands, never to a stale copy, and never more than is owed.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';

SecondHandDevice _owing() => SecondHandDevice(
  id: 'sh-1',
  brand: 'Honor',
  model: 'Hot 30',
  purchasePrice: 6000,
  sellerName: 'Ramesh',
  sellerPayments: const [SellerPayment(amount: 1000, method: 'Cash')],
);

void main() {
  test(
    'two phones each pay: both payments stay, the balance is right',
    () async {
      final store = InMemorySecondHandStore(seed: [_owing()]);
      addTearDown(store.dispose);
      // Both phones opened the page when ₹5,000 was owed. Each pays ₹1,000.
      final stale = store.byId('sh-1')!;
      expect(stale.owedToSeller, 5000);
      await store.addSellerPayment(
        'sh-1',
        const SellerPayment(amount: 1000, method: 'Cash'),
      );
      await store.addSellerPayment(
        'sh-1',
        const SellerPayment(amount: 1000, method: 'UPI'),
      );
      final now = store.byId('sh-1')!;
      expect(now.paidToSeller, 3000);
      expect(now.owedToSeller, 3000);
      expect(now.paymentsToSeller.length, 3);
    },
  );

  test('more than is owed is refused, with the figure', () async {
    final store = InMemorySecondHandStore(seed: [_owing()]);
    addTearDown(store.dispose);
    await expectLater(
      store.addSellerPayment(
        'sh-1',
        const SellerPayment(amount: 5001, method: 'Cash'),
      ),
      throwsA(
        isA<SellerPaymentRefused>().having(
          (e) => e.message,
          'message',
          contains('₹5,000'),
        ),
      ),
    );
    expect(store.byId('sh-1')!.paidToSeller, 1000);
  });

  test('a payment on a phone already paid for is refused', () async {
    final store = InMemorySecondHandStore(
      seed: [
        _owing().copyWith(
          sellerPayments: const [SellerPayment(amount: 6000, method: 'Cash')],
        ),
      ],
    );
    addTearDown(store.dispose);
    await expectLater(
      store.addSellerPayment(
        'sh-1',
        const SellerPayment(amount: 1, method: 'Cash'),
      ),
      throwsA(isA<SellerPaymentRefused>()),
    );
  });

  test('nothing, or a negative amount, is refused', () {
    final d = _owing();
    expect(sellerPaymentProblem(d, 0), isNotNull);
    expect(sellerPaymentProblem(d, -5), isNotNull);
    expect(sellerPaymentProblem(d, 5000), isNull);
  });

  test('a phone that does not exist is said so', () async {
    final store = InMemorySecondHandStore(seed: const []);
    addTearDown(store.dispose);
    await expectLater(
      store.addSellerPayment(
        'nope',
        const SellerPayment(amount: 1, method: 'Cash'),
      ),
      throwsA(isA<NoSuchDevice>()),
    );
  });
}
