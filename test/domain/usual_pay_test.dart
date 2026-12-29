// The usual way to pay (owner, 2026-12-29: "Build it"): the owner picks one
// in Settings and every pay box starts on it. Pick each time is the default.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/sales/usual_pay.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

void main() {
  group('the setting as a way and a card kind', () {
    test('Cash and UPI as they are, a card as Card with its kind', () {
      expect(usualPayOf('Cash'), (method: 'Cash', cardKind: null));
      expect(usualPayOf('UPI'), (method: 'UPI', cardKind: null));
      expect(usualPayOf('Debit'), (method: 'Card', cardKind: 'Debit'));
      expect(usualPayOf('Credit'), (method: 'Card', cardKind: 'Credit'));
    });

    test('pick each time, or anything else, is nothing picked', () {
      expect(usualPayOf(''), isNull);
      expect(usualPayOf('Split'), isNull);
      expect(usualPayOf('Bajaj Finance'), isNull);
    });

    test('only where the place offers that way', () {
      expect(usualPayFor('UPI', ways: const ['Cash', 'UPI']), isNotNull);
      // Change given back is Cash or UPI only: a card shop starts it on
      // nothing.
      expect(usualPayFor('Debit', ways: const ['Cash', 'UPI']), isNull);
      expect(
        usualPayFor('Credit', ways: const ['Cash', 'UPI', 'Card']),
        (method: 'Card', cardKind: 'Credit'),
      );
      expect(usualPayFor('', ways: const ['Cash', 'UPI', 'Card']), isNull);
    });
  });

  group('kept with the shop', () {
    test('a shop saved before the setting picks each time', () {
      expect(ShopSettings.fromMap(const {}).usualPay, '');
      expect(ShopSettings().usualPay, '');
    });

    test('saved and read back; an unknown value is pick each time', () {
      final s = ShopSettings().copyWith(usualPay: 'Debit');
      expect(ShopSettings.fromMap(s.toMap()).usualPay, 'Debit');
      expect(ShopSettings.fromMap(const {'usualPay': 'Split'}).usualPay, '');
      expect(ShopSettings.fromMap(const {'usualPay': 3}).usualPay, '');
    });
  });
}
