import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/inventory/same_seller.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';

void main() {
  // Bug review 2026-12-23, #25: "Buy another from this seller" weeks later
  // copied the old date, signature, agreement and "ID checked" tick.
  group('another phone from the same seller', () {
    final now = DateTime(2026, 12, 23, 15, 30);

    test('"Save & buy another" is the same visit, whatever its date', () {
      final backdated = SecondHandDevice(
        id: 'a',
        brand: 'Vivo',
        model: 'Y21',
        purchasedAt: DateTime(2026, 12, 20),
      );
      expect(sameSellerVisit(backdated, justBought: true, now: now), isTrue);
    });

    test('a phone bought today is the same visit', () {
      final today = SecondHandDevice(
        id: 'a',
        brand: 'Vivo',
        model: 'Y21',
        purchasedAt: DateTime(2026, 12, 23),
      );
      expect(sameSellerVisit(today, justBought: false, now: now), isTrue);
    });

    test('a phone bought on another day is a new visit', () {
      final older = SecondHandDevice(
        id: 'a',
        brand: 'Vivo',
        model: 'Y21',
        purchasedAt: DateTime(2026, 11, 2),
      );
      expect(sameSellerVisit(older, justBought: false, now: now), isFalse);
      // No date at all: when it was entered decides; none is a new visit.
      expect(
        sameSellerVisit(
          SecondHandDevice(
            id: 'b',
            brand: 'Vivo',
            model: 'Y21',
            createdAt: DateTime(2026, 12, 23, 9),
          ),
          justBought: false,
          now: now,
        ),
        isTrue,
      );
      expect(
        sameSellerVisit(
          const SecondHandDevice(id: 'c', brand: 'Vivo', model: 'Y21'),
          justBought: false,
          now: now,
        ),
        isFalse,
      );
    });
  });
}
