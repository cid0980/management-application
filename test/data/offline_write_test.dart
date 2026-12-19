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

    test('a list that was not there before is sent whole', () {
      final out = offlineUpdates(
        {},
        {
          'history': [
            {'what': 'x'},
          ],
        },
      );
      expect(out['history'], [
        {'what': 'x'},
      ]);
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
