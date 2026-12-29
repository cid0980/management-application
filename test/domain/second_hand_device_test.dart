import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';

void main() {
  group('every read normalizes, whichever build wrote the document', () {
    test(
      'an ISO date and a Timestamp-shaped object both read as a DateTime',
      () {
        final iso = SecondHandDevice.fromMap('a', {
          'purchasedAt': '2026-03-04T10:00:00.000Z',
        });
        expect(iso.purchasedAt?.toUtc(), DateTime.utc(2026, 3, 4, 10));

        final stamp = SecondHandDevice.fromMap('b', {
          'purchasedAt': _FakeTimestamp(DateTime.utc(2026, 3, 4, 10)),
        });
        expect(stamp.purchasedAt, DateTime.utc(2026, 3, 4, 10));
      },
    );

    test('an amount written as a string reads as a number', () {
      final d = SecondHandDevice.fromMap('a', {'purchasePrice': '7,500'});
      expect(d.purchasePrice, 7500);
    });

    test('an IMEI with spaces reads as digits', () {
      final d = SecondHandDevice.fromMap('a', {'imei': '354 879 104 523681'});
      expect(d.imei, '354879104523681');
    });

    test("the seller's number is stored clean", () {
      final d = SecondHandDevice.fromMap('a', {
        'sellerPhone': '+91 90000 11111',
      });
      expect(d.sellerPhone, '9000011111');
    });

    test('an unknown status reads as plain stock rather than throwing', () {
      final d = SecondHandDevice.fromMap('a', {
        'status': 'in_stock_old',
        'askingPrice': 9000,
      });
      expect(d.status, kAvailable);
      expect(d.isSellable, isTrue);
    });

    // Owner, 2026-12-21: a phone with no selling price waits for an admin;
    // an old record with no price waits too, and nothing stored changes.
    test('no selling price: it waits and cannot be sold', () {
      final old = SecondHandDevice.fromMap('a', {'status': 'available'});
      expect(old.needsPrice, isTrue);
      expect(old.isSellable, isFalse);
      expect(old.toMap()['status'], 'available');
      final priced = SecondHandDevice.fromMap('b', {'askingPrice': 9000});
      expect(priced.needsPrice, isFalse);
      expect(priced.isSellable, isTrue);
      final sold = SecondHandDevice.fromMap('c', {'status': 'sold'});
      expect(sold.needsPrice, isFalse);
    });

    test(
      'the web app wrote sellingPrice where this build writes askingPrice',
      () {
        final d = SecondHandDevice.fromMap('a', {'sellingPrice': 9500});
        expect(d.askingPrice, 9500);
      },
    );

    test('an empty document does not throw', () {
      final d = SecondHandDevice.fromMap('a', const {});
      expect(d.brand, '');
      expect(d.status, kAvailable);
      expect(d.photos, isEmpty);
      expect(d.soldPrice, isNull);
    });
  });

  group('the checklist as stored', () {
    test(
      'a key with a null value reads back as null, and grades as passed',
      () {
        final d = SecondHandDevice.fromMap('a', {
          'brand': 'Samsung',
          'conditionAnswers': {
            'wifi': null,
            'bluetooth': true,
            'flashlight': false,
          },
        });
        expect(d.conditionAnswers['wifi'], isNull);
        expect(d.conditionAnswers['bluetooth'], isTrue);
        expect(d.conditionAnswers['flashlight'], isFalse);
        expect(d.computedGrade.notWorking, ['Flashlight']);
      },
    );
  });

  group('RAM, storage and the rest of the counter app fields', () {
    test('they round-trip', () {
      final d = SecondHandDevice(
        id: 'a',
        brand: 'Samsung',
        model: 'A54',
        ram: '8GB',
        rom: '128GB',
        supplier: 'Local market',
        sellerAltPhone: '9123456780',
        sellerCustomerId: 'c-1',
        idCardPhotos: const ['id://front', ''],
        gradeDetails: const {kAccessories: 'Charger'},
      );
      final back = SecondHandDevice.fromMap('a', d.toMap());
      expect(back.ram, '8GB');
      expect(back.rom, '128GB');
      expect(back.supplier, 'Local market');
      expect(back.sellerAltPhone, '9123456780');
      expect(back.sellerCustomerId, 'c-1');
      expect(back.idCardPhotos, ['id://front', '']);
      expect(back.gradeDetails[kAccessories], 'Charger');
      expect(back.title, 'Samsung A54 8GB/128GB');
    });

    test('an old record shows its one-box variant in the title', () {
      final d = SecondHandDevice.fromMap('a', {
        'brand': 'Xiaomi',
        'model': 'Note 12',
        'variant': '6/128',
      });
      expect(d.title, 'Xiaomi Note 12 6/128');
    });

    test('an empty front slot is no front photo', () {
      final d = SecondHandDevice.fromMap('a', {
        'photos': ['', 'photo://back'],
      });
      expect(d.frontPhoto, isNull);
    });
  });

  test('a record written here is readable by anything that parses ISO', () {
    final device = SecondHandDevice(
      id: 'a',
      brand: 'Samsung',
      model: 'A54',
      purchasedAt: DateTime.utc(2026, 3, 4, 10),
    );
    final map = device.toMap();
    expect(map['purchasedAt'], '2026-03-04T10:00:00.000Z');
    expect(
      SecondHandDevice.fromMap('a', map).purchasedAt?.toUtc(),
      device.purchasedAt,
    );
  });

  test('the title skips the parts that are not filled in', () {
    expect(
      const SecondHandDevice(id: 'a', brand: 'Samsung', model: 'A54').title,
      'Samsung A54',
    );
    expect(
      const SecondHandDevice(
        id: 'a',
        brand: 'Samsung',
        model: 'A54',
        variant: '8/128',
      ).title,
      'Samsung A54 8/128',
    );
  });

  test('the front photo is the first one, and may be missing', () {
    expect(
      const SecondHandDevice(id: 'a', brand: 'b', model: 'm').frontPhoto,
      isNull,
    );
    expect(
      const SecondHandDevice(
        id: 'a',
        brand: 'b',
        model: 'm',
        photos: ['front', 'back'],
      ).frontPhoto,
      'front',
    );
  });
  group('battery health', () {
    test('reads as a whole percentage, or not at all', () {
      expect(batteryPercent(91), 91);
      expect(batteryPercent('91'), 91);
      expect(batteryPercent(' 91% '), 91);
      expect(batteryPercent(91.4), 91);
      expect(batteryPercent(''), isNull);
      expect(batteryPercent(null), isNull);
      // A typo is not a battery.
      expect(batteryPercent(0), isNull);
      expect(batteryPercent(910), isNull);
      expect(batteryPercent('abc'), isNull);
    });

    test('round-trips, and an old record has none', () {
      const d = SecondHandDevice(
        id: 'x',
        brand: 'Apple',
        model: 'iPhone 13',
        batteryHealth: 88,
      );
      expect(SecondHandDevice.fromMap('x', d.toMap()).batteryHealth, 88);
      expect(SecondHandDevice.fromMap('x', const {}).batteryHealth, isNull);
    });
  });

  group('screen lock (owner, 2026-12-28)', () {
    test('round-trips; an old record is None with no code', () {
      const d = SecondHandDevice(
        id: 'x',
        brand: 'Apple',
        model: 'iPhone 13',
        lockType: 'Pattern',
        lockValue: '1-2-3-6-9',
      );
      final back = SecondHandDevice.fromMap('x', d.toMap());
      expect(back.lockType, 'Pattern');
      expect(back.lockValue, '1-2-3-6-9');
      final old = SecondHandDevice.fromMap('x', const {});
      expect(old.lockType, kScreenLockNone);
      expect(old.lockValue, '');
    });

    test('None keeps no code, so a cleared lock is written empty', () {
      const d = SecondHandDevice(
        id: 'x',
        brand: 'Apple',
        model: 'iPhone 13',
        lockValue: '4821',
      );
      expect(d.toMap()['lockType'], 'None');
      expect(d.toMap()['lockValue'], '');
    });
  });

  group('sold on a bill, locks, photos (P1, P3, P7)', () {
    test('the bill, the buyer and the locks round-trip; old records have '
        'none', () {
      const d = SecondHandDevice(
        id: 'x',
        brand: 'Apple',
        model: 'iPhone 12',
        saleId: 'sale-1',
        buyerName: 'Meena',
        buyerPhone: '9000011111',
        buyerCustomerId: 'c-1',
        locks: ['google_account: r***@gmail.com', 'find_my'],
      );
      final back = SecondHandDevice.fromMap('x', d.toMap());
      expect(back.saleId, 'sale-1');
      expect(back.buyerName, 'Meena');
      expect(back.buyerPhone, '9000011111');
      expect(back.buyerCustomerId, 'c-1');
      expect(back.locks, ['google_account: r***@gmail.com', 'find_my']);
      final old = SecondHandDevice.fromMap('x', const {'brand': 'Apple'});
      expect(old.saleId, isEmpty);
      expect(old.buyerName, isEmpty);
      expect(old.buyerCustomerId, isEmpty);
      expect(old.locks, isEmpty);
      // Kept by copyWith, so a save from the page does not drop them.
      expect(d.copyWith(notes: 'n').saleId, 'sale-1');
      expect(d.copyWith(notes: 'n').locks, hasLength(2));
    });

    test('a photo added from the page goes into the first empty slot', () {
      expect(withPhotoAdded(['f', '', 'l'], 'new'), ['f', 'new', 'l']);
      expect(withPhotoAdded(['f'], 'new'), ['f', 'new']);
      expect(withPhotoAdded(const [], 'new'), ['new']);
      final full = List.generate(kPhotoSlots.length, (i) => 'p$i');
      expect(withPhotoAdded(full, 'new'), [...full, 'new']);
    });

    test('the photo count leaves out empty slots', () {
      const d = SecondHandDevice(
        id: 'x',
        brand: 'b',
        model: 'm',
        photos: ['f', '', '', '', '', ''],
      );
      expect(d.photoCount, 1);
    });
  });

  group('several phones from one seller', () {
    test('the batch id is kept, and old records have none', () {
      final d = SecondHandDevice.fromMap('a', const {'batchId': 'a'});
      expect(d.toMap()['batchId'], 'a');
      expect(SecondHandDevice.fromMap('x', const {}).inBatch, isFalse);
      expect(
        SecondHandDevice.fromMap('x', const {}).toMap(),
        isNot(contains('batchId')),
      );
    });

    test('batchOf: every phone from that seller visit, oldest first', () {
      SecondHandDevice d(String id, String batch, int minute) =>
          SecondHandDevice.fromMap(id, {
            'batchId': batch,
            'createdAt': DateTime(2026, 11, 23, 10, minute).toIso8601String(),
          });
      final a = d('a', 'a', 0);
      final b = d('b', 'a', 4);
      final other = d('c', 'c', 2);
      expect(batchOf(b, [b, other, a]).map((x) => x.id), ['a', 'b']);
      final alone = SecondHandDevice.fromMap('z', const {});
      expect(batchOf(alone, [a, b]).single.id, 'z');
    });

    test('R-113: batchOf leaves out a phone that joined the batch on a later '
        'day, read either way round', () {
      final first = SecondHandDevice.fromMap('a', {
        'batchId': 'a',
        'purchasedAt': DateTime(2026, 10, 2, 11).toIso8601String(),
      });
      final sameDay = SecondHandDevice.fromMap('b', {
        'batchId': 'a',
        'purchasedAt': DateTime(2026, 10, 2, 11, 20).toIso8601String(),
      });
      final weeksLater = SecondHandDevice.fromMap('c', {
        'batchId': 'a',
        'purchasedAt': DateTime(2026, 11, 20, 16).toIso8601String(),
      });
      final all = [first, sameDay, weeksLater];
      expect(batchOf(first, all).map((x) => x.id), ['a', 'b']);
      expect(batchOf(weeksLater, all).single.id, 'c');
    });
  });
}

/// Stands in for `cloud_firestore`'s `Timestamp`: the domain layer reads it
/// through `toDate()` and never imports Firestore.
class _FakeTimestamp {
  _FakeTimestamp(this._value);
  final DateTime _value;
  DateTime toDate() => _value;
}
