// What an outside person usually charges for a problem, and the notes kept
// with suppliers and outside people (owner, 2026-12-22).
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/domain/settings/usual_prices.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';

void main() {
  group('the problem a price is kept under', () {
    test('case, spacing and order do not count', () {
      expect(
        problemKeyOf(['Display  Change', 'battery']),
        problemKeyOf(['Battery', 'display change']),
      );
      expect(problemKeyOf(['Display change']), 'display change');
      expect(problemKeyOf(const []), '');
      expect(problemKeyOf(['  ']), '');
    });

    test('shown as typed, each once', () {
      expect(
        problemLabelOf(['Display change', 'Battery', 'display change']),
        'Display change + Battery',
      );
      expect(problemsTyped(' Display change +  Battery '), [
        'Display change',
        'Battery',
      ]);
    });
  });

  group('the usual price for a job', () {
    final prices = {
      'display change': const UsualPrice(
        problem: 'Display change',
        price: 1500,
      ),
      'battery': const UsualPrice(problem: 'Battery', price: 500),
    };

    test('one problem: its price', () {
      expect(usualPriceFor(prices, ['Display Change']), 1500);
    });

    test('nothing kept: none', () {
      expect(usualPriceFor(prices, ['Charging port']), isNull);
      expect(usualPriceFor(prices, const []), isNull);
    });

    test('two problems: their own pair first, else the sum of both', () {
      expect(usualPriceFor(prices, ['Battery', 'Display change']), 2000);
      final withPair = {
        ...prices,
        problemKeyOf(['Battery', 'Display change']): const UsualPrice(
          problem: 'Display change + Battery',
          price: 1800,
        ),
      };
      expect(usualPriceFor(withPair, ['Display change', 'Battery']), 1800);
    });

    test('two problems and only one priced: no half price', () {
      expect(usualPriceFor(prices, ['Display change', 'Speaker']), isNull);
    });

    test('a new price is offered to keep, the same one is not', () {
      expect(offerToKeepUsualPrice(prices, ['Display change'], 1500), isFalse);
      expect(offerToKeepUsualPrice(prices, ['Display change'], 1700), isTrue);
      expect(offerToKeepUsualPrice(prices, ['Speaker'], 300), isTrue);
      // No price, or no problem to keep it under: nothing to offer.
      expect(offerToKeepUsualPrice(prices, ['Speaker'], 0), isFalse);
      expect(offerToKeepUsualPrice(prices, const [], 300), isFalse);
    });

    test('the tick starts ticked only when nothing is kept yet', () {
      expect(keepUsualPriceByDefault(prices, ['Speaker']), isTrue);
      expect(keepUsualPriceByDefault(prices, ['Display change']), isFalse);
    });
  });

  group('kept in the shop settings', () {
    test('prices and notes go through a save and a load', () {
      final s = ShopSettings(
        supplierNotes: {'kumar traders': 'Sends on Mondays'},
        labourNotes: {'raju': 'Near the bus stand'},
        labourPrices: {
          'raju': {
            'display change': const UsualPrice(
              problem: 'Display change',
              price: 1500,
            ),
          },
        },
      );
      final back = ShopSettings.fromMap(s.toMap());
      expect(back.supplierNote('Kumar  Traders'), 'Sends on Mondays');
      expect(back.labourNote('RAJU'), 'Near the bus stand');
      expect(back.usualPricesOf('Raju')['display change']?.price, 1500);
      expect(
        back.usualPricesOf('Raju')['display change']?.problem,
        'Display change',
      );
    });

    test('an old settings document with none of them still opens', () {
      final s = ShopSettings.fromMap(const {'brands': <String>[]});
      expect(s.supplierNotes, isEmpty);
      expect(s.labourNotes, isEmpty);
      expect(s.labourPrices, isEmpty);
      expect(s.usualPricesOf('Raju'), isEmpty);
    });

    test('a bad stored price is left out, not shown as 0', () {
      final s = ShopSettings.fromMap(const {
        'labourPrices': {
          'raju': {
            'display change': {'problem': 'Display change', 'price': -5},
            'battery': {'problem': 'Battery', 'price': 'x'},
            'speaker': {'problem': 'Speaker', 'price': 250},
          },
        },
      });
      expect(s.usualPricesOf('Raju').keys, ['speaker']);
    });

    test('kept, changed and taken off one at a time', () async {
      final store = InMemorySettingsStore();
      addTearDown(store.dispose);
      await store.setLabourPrice('Raju', 'Display change', 1500);
      await store.setLabourPrice('Raju', 'Battery', 500);
      await store.setLabourPrice('Mani', 'Display change', 1300);
      expect(
        usualPriceFor(store.settings.usualPricesOf('raju'), ['Display change']),
        1500,
      );
      // The price can always change (owner: "It shouldn't be static").
      await store.setLabourPrice('Raju', 'display  change', 1700);
      expect(
        usualPriceFor(store.settings.usualPricesOf('Raju'), ['Display change']),
        1700,
      );
      await store.setLabourPrice('Raju', 'Battery', null);
      expect(store.settings.usualPricesOf('Raju').keys, ['display change']);
      // Someone else's prices are their own.
      expect(
        usualPriceFor(store.settings.usualPricesOf('Mani'), ['Display change']),
        1300,
      );
    });

    test('a note is kept and cleared', () async {
      final store = InMemorySettingsStore();
      addTearDown(store.dispose);
      await store.setSupplierNote('Kumar Traders', 'Sends on Mondays');
      await store.setLabourNote('Raju', 'Near the bus stand');
      expect(store.settings.supplierNote('kumar traders'), 'Sends on Mondays');
      expect(store.settings.labourNote('raju'), 'Near the bus stand');
      await store.setSupplierNote('Kumar Traders', '');
      expect(store.settings.supplierNote('Kumar Traders'), '');
    });
  });

  group('suppliers on the list with nothing bought yet', () {
    test('shown after the ones with purchases, each once', () {
      final bought = supplierBalances([
        SupplierPurchase(
          id: '1',
          supplier: 'Ritchie Mobiles',
          amount: 1000,
          boughtAt: DateTime(2026, 12, 1),
        ),
      ]);
      final all = withListedSuppliers(bought, [
        'ritchie  mobiles',
        'Zen Parts',
        'Arun Spares',
        ' ',
      ]);
      expect(all.map((b) => b.name), [
        'Ritchie Mobiles',
        'Arun Spares',
        'Zen Parts',
      ]);
      expect(all.last.due, 0);
    });
  });
}
