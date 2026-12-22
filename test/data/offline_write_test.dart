import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/offline_write.dart';

void main() {
  group('offlineUpdates', () {
    test('a list that only grew is sent as the items to add', () {
      final out = offlineUpdates(
        {
          'payments': [
            {'amount': 100, 'at': '2026-12-19T10:00:00'},
          ],
        },
        {
          'payments': [
            {'amount': 100, 'at': '2026-12-19T10:00:00'},
            {'amount': 50, 'at': '2026-12-19T11:00:00'},
          ],
          'status': 'Ready',
        },
      );
      expect(out['payments'], isA<FieldValue>());
      expect(out['status'], 'Ready');
    });

    test('a list with an item taken out or changed is sent whole', () {
      final removed = offlineUpdates(
        {
          'partsUsed': ['a', 'b'],
        },
        {
          'partsUsed': ['b'],
        },
      );
      expect(removed['partsUsed'], ['b']);
      final changed = offlineUpdates(
        {
          'partsUsed': ['a', 'b'],
        },
        {
          'partsUsed': ['a', 'c', 'd'],
        },
      );
      expect(changed['partsUsed'], ['a', 'c', 'd']);
    });

    test('a list that was not there before is sent as items to add, so two '
        'phones both keep theirs (B-11)', () {
      final out = offlineUpdates(
        {},
        {
          'history': [
            {'what': 'x'},
          ],
        },
      );
      expect(
        out['history'],
        FieldValue.arrayUnion([
          {'what': 'x'},
        ]),
      );
    });

    test('what is owed is sent as the change, not the total (B-10)', () {
      final out = offlineUpdates(
        {'owedToSeller': 1000, 'paid': 0.1, 'balanceDue': 500},
        {'owedToSeller': 600, 'paid': 0.3, 'balanceDue': 500},
      );
      expect(out['owedToSeller'], FieldValue.increment(-400));
      expect(out['paid'], FieldValue.increment(0.2));
      expect(out.containsKey('balanceDue'), isFalse);
      // Never stored before: there is nothing to add to.
      expect(offlineUpdates({}, {'balanceDue': 500}), {'balanceDue': 500});
    });

    test('a new month is added, wherever it sorts', () {
      final out = offlineUpdates(
        {
          'moneyMonths': ['2026-03', '2026-05'],
        },
        {
          'moneyMonths': ['2026-03', '2026-04', '2026-05'],
        },
      );
      expect(out['moneyMonths'], FieldValue.arrayUnion(['2026-04']));
    });

    test('dotted keys and plain values are left as they are', () {
      final out = offlineUpdates(
        {
          'checklist': {'screen': false},
        },
        {'checklist.screen': true, 'finalPrice': 900},
      );
      expect(out, {'checklist.screen': true, 'finalPrice': 900});
    });
  });

  test('only "cannot reach the server" errors take the offline way', () {
    expect(
      isOfflineError(FirebaseException(plugin: 'x', code: 'unavailable')),
      isTrue,
    );
    expect(
      isOfflineError(
        FirebaseException(plugin: 'x', code: 'permission-denied'),
      ),
      isFalse,
    );
    expect(isOfflineError(StateError('no')), isFalse);
  });

  group('onlineOrOffline', () {
    tearDown(() => ShopOnline.offline.value = false);

    test('known offline: the offline way, the online one never tried', () async {
      ShopOnline.offline.value = true;
      var triedOnline = false;
      final out = await onlineOrOffline(
        online: () async {
          triedOnline = true;
          return 'online';
        },
        offline: () async => 'offline',
      );
      expect(out, 'offline');
      expect(triedOnline, isFalse);
    });

    test('a transaction that cannot reach the server falls back', () async {
      final out = await onlineOrOffline<String>(
        online: () async =>
            throw FirebaseException(plugin: 'x', code: 'unavailable'),
        offline: () async => 'offline',
      );
      expect(out, 'offline');
    });

    test('any other failure is not hidden', () async {
      expect(
        onlineOrOffline<String>(
          online: () async => throw 'That is not allowed',
          offline: () async => 'offline',
        ),
        throwsA('That is not allowed'),
      );
    });
  });
}
