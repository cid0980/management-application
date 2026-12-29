// B-6, B-7: an edit writes only what was changed in it, over the record as
// it is by then.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/common/phone.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/sales/sale.dart' show Collection;
import 'package:fm_shop/domain/service/service_order.dart';

void main() {
  test('a record keeps its customer only while the number is theirs (B-8)', () {
    expect(keepsCustomerLink('9000000001', '90000 00001'), isTrue);
    expect(keepsCustomerLink('9000000001', '9000000002'), isFalse);
    expect(keepsCustomerLink('9000000001', ''), isFalse);
    expect(keepsCustomerLink('', ''), isTrue);
  });

  final day = DateTime(2026, 3, 1);

  group('a phone', () {
    final opened = SecondHandDevice(
      id: 'sh-1',
      brand: 'Vivo',
      model: 'Y21',
      status: 'Available',
      purchasePrice: 5000,
      askingPrice: 7000,
      notes: 'Scratched',
      photos: const ['a.jpg'],
      sellerPayments: [SellerPayment(amount: 1000, method: 'Cash', at: day)],
      batchId: 'b-1',
      addedByName: 'Asen',
    );

    test('sold and paid for on another phone while the form was open: both '
        'stay, and the edit lands', () async {
      final store = InMemorySecondHandStore(seed: [opened]);
      addTearDown(store.dispose);
      await store.addSellerPayment(
        'sh-1',
        SellerPayment(amount: 500, method: 'UPI', at: day),
      );
      await store.save(
        opened.copyWith(photos: const ['a.jpg', 'theirs.jpg']),
        opened: opened,
      );
      await store.markSold('sh-1', soldPrice: 6500, saleId: 's-1');

      final after = await store.save(
        opened.copyWith(notes: '', photos: const ['a.jpg', 'mine.jpg']),
        opened: opened,
      );
      expect(after.isSold, isTrue);
      expect(after.soldPrice, 6500);
      expect(after.saleId, 's-1');
      expect(after.sellerPayments, hasLength(2));
      expect(after.owedToSeller, 3500);
      expect(after.notes, isEmpty);
      expect(after.photos, ['a.jpg', 'theirs.jpg', 'mine.jpg']);
      expect(after.addedByName, 'Asen');
      expect(after.batchId, 'b-1');
    });

    test('a new price changes what the seller is owed', () async {
      final store = InMemorySecondHandStore(seed: [opened]);
      addTearDown(store.dispose);
      final after = await store.save(
        opened.copyWith(purchasePrice: 4500),
        opened: opened,
      );
      expect(after.owedToSeller, 3500);
    });
  });

  group('photos in their places', () {
    test('two phones each add one: both are kept', () {
      const opened = ['a', '', ''];
      expect(
        photosAfterEdit(
          opened,
          withPhotoAdded(opened, 'mine'),
          withPhotoAdded(opened, 'theirs'),
        ),
        ['a', 'theirs', 'mine'],
      );
    });

    test('the form fills up the empty places; that is no change', () {
      expect(photosAfterEdit(['a'], ['a', '', '', ''], ['a', 'b']), isNull);
    });

    test('one changed, one taken off', () {
      expect(photosAfterEdit(['a', 'b'], ['x', ''], ['a', 'b', 'c']), [
        'x',
        '',
        'c',
      ]);
    });
  });

  group('a repair', () {
    final opened = ServiceOrder(
      id: 'so-1',
      orderNumber: 'SO-1',
      customerName: 'Anand',
      customerPhone: '9876543210',
      brand: 'Vivo',
      model: 'Y21',
      estimatedPrice: 1000,
      outsideLabourBy: 'Kumar',
      advancePaid: 200,
      payments: [Collection(amount: 200, method: 'Cash', at: day)],
      status: 'In Progress',
      receivedAt: day,
    );
    final now = opened.copyWith(
      status: 'Completed',
      finalPrice: 1200,
      advancePaid: 300,
      payments: [
        Collection(amount: 200, method: 'Cash', at: day),
        Collection(amount: 100, method: 'UPI', at: day),
      ],
      checklist: const {'screen': true},
    );

    ServiceOrder saved(ServiceOrder edited) {
      final edit = repairEdit(opened: opened, edited: edited, current: now);
      return ServiceOrder.fromMap('so-1', edit.on(now.toMap()));
    }

    test('closed on another phone stays closed, with its price, ticks and '
        'newer advance', () {
      final after = saved(
        opened.copyWith(complaintNotes: 'Also the speaker', status: 'Ready'),
      );
      expect(after.complaintNotes, 'Also the speaker');
      expect(after.status, 'Completed');
      expect(after.finalPrice, 1200);
      expect(after.checklist, {'screen': true});
      expect(after.advancePaid, 300);
      expect(after.payments, hasLength(2));
    });

    test('an advance changed in the form adds its difference', () {
      final open = now.copyWith(status: 'Ready');
      final edit = repairEdit(
        opened: opened,
        edited: opened.copyWith(
          advancePaid: 250,
          payments: advanceAfterEdit(opened, 250, 'Card', day),
        ),
        current: open,
      );
      final after = ServiceOrder.fromMap('so-1', edit.on(open.toMap()));
      expect(after.advancePaid, 350);
      expect(after.payments.map((p) => p.amount), [200, 100, 50]);
      expect(after.payments.last.method, 'Card');
    });

    test('an advance is not added to a job closed since', () {
      expect(
        () => saved(
          opened.copyWith(
            advancePaid: 250,
            payments: advanceAfterEdit(opened, 250, 'Cash', day),
          ),
        ),
        throwsA(isA<String>()),
      );
    });

    test('a charge or estimate typed in the form does not re-price a job '
        'closed since (R-105)', () {
      final after = saved(
        opened.copyWith(finalPrice: 900, estimatedPrice: 800),
      );
      expect(after.finalPrice, 1200);
      expect(after.estimatedPrice, 1000);
    });

    test('a name emptied in the form comes off', () {
      expect(saved(opened.copyWith(outsideLabourBy: '')).outsideLabourBy, '');
    });

    test('nothing changed writes nothing', () {
      final edit = repairEdit(opened: opened, edited: opened, current: now);
      expect(edit.set, isEmpty);
      expect(edit.cleared, isEmpty);
    });

    test('a new status on an open job is taken', () async {
      final store = InMemoryServiceStore(seed: [opened]);
      addTearDown(store.dispose);
      final after = await store.save(
        opened.copyWith(status: 'Awaiting Customer Approval'),
        opened: opened,
      );
      expect(after.status, 'Awaiting Customer Approval');
    });
  });
}
