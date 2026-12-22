import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/photo_queue.dart';

void main() {
  group('waiting addresses', () {
    test('made and read back', () {
      final ref = pendingPhotoRef('shop1', '123_abc');
      expect(ref, 'fs://shops/shop1/pending/123_abc.jpg');
      expect(isPendingPhoto(ref), isTrue);
      expect(pendingPhotoId(ref), '123_abc');
      expect(pendingPhotoShop(ref), 'shop1');
    });

    test('an uploaded photo is not a waiting one', () {
      expect(isPendingPhoto('fs://shops/shop1/photos/202612/4.jpg'), isFalse);
      expect(pendingPhotoId('fs://shops/shop1/photos/202612/4.jpg'), isNull);
      expect(isPendingPhoto(''), isFalse);
    });

    test('new ids sort by time and do not repeat', () {
      final r = Random(1);
      final a = newPendingPhotoId(now: DateTime.utc(2026, 12, 19), random: r);
      final b = newPendingPhotoId(now: DateTime.utc(2026, 12, 20), random: r);
      expect(a.compareTo(b), lessThan(0));
      expect(a, isNot(b));
      expect(isPendingPhoto(pendingPhotoRef('s', a)), isTrue);
    });
  });

  test('a waiting photo note survives being written and read', () {
    final photo = PendingPhoto(
      id: '1_a',
      shopId: 's',
      takenAt: DateTime.utc(2026, 12, 19, 10),
      takenBy: 'Ravi',
      camera: false,
      originalBytes: 2048,
    ).failed('no internet', uploadedTo: 'fs://shops/s/photos/202612/9.jpg');
    final back = PendingPhoto.fromMap(photo.toMap())!;
    expect(back.id, '1_a');
    expect(back.shopId, 's');
    expect(back.takenAt.toUtc(), DateTime.utc(2026, 12, 19, 10));
    expect(back.takenBy, 'Ravi');
    expect(back.camera, isFalse);
    expect(back.originalBytes, 2048);
    expect(back.tries, 1);
    expect(back.lastError, 'no internet');
    expect(back.uploadedTo, 'fs://shops/s/photos/202612/9.jpg');
    expect(PendingPhoto.fromMap({'id': ''}), isNull);
    expect(PendingPhoto.fromMap('junk'), isNull);
  });

  group('the queue', () {
    late Directory dir;
    final queue = PhotoQueue.instance;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('photo_queue_test');
      queue.folderForTest = dir;
    });

    tearDown(() {
      queue.detach();
      queue.folderForTest = null;
      dir.deleteSync(recursive: true);
    });

    PendingPhoto photo(String id) => PendingPhoto(
      id: id,
      shopId: 's',
      takenAt: DateTime.utc(2026, 12, 19),
    );

    test('a kept photo is on the phone until it is sent, then gone', () async {
      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 1, 2, 3]);
      final ref = await queue.keep(bytes, photo('1_a'));
      expect(ref, pendingPhotoRef('s', '1_a'));
      expect(await queue.keptBytes(ref), bytes);
      expect(queue.waiting.map((p) => p.id), ['1_a']);

      final sent = <String>[];
      final filed = <String, String>{};
      queue.attach(
        shopId: 's',
        send: (p, b) async {
          sent.add(p.id);
          return 'fs://shops/s/photos/202612/${sent.length}.jpg';
        },
        file: (p, to) async => filed[p.id] = to,
        sendNow: false,
      );
      await queue.nudge();
      expect(sent, ['1_a']);
      expect(filed, {'1_a': 'fs://shops/s/photos/202612/1.jpg'});
      expect(queue.waiting, isEmpty);
      expect(await queue.keptBytes(ref), isNull);
    });

    test('still offline: kept, with why, and tried again later', () async {
      await queue.keep(Uint8List.fromList([1]), photo('1_a'));
      await queue.keep(Uint8List.fromList([2]), photo('2_b'));
      var calls = 0;
      queue.attach(
        shopId: 's',
        send: (p, b) async {
          calls++;
          throw 'No internet';
        },
        file: (p, to) async {},
        sendNow: false,
      );
      await queue.nudge();
      // The first failure stops the round: the second would fail the same way.
      expect(calls, 1);
      expect(queue.waiting.map((p) => p.id), ['1_a', '2_b']);
      expect(queue.waiting.first.tries, 1);
      expect(queue.waiting.first.lastError, 'No internet');
    });

    test('uploaded but not filed: the next try only files it', () async {
      await queue.keep(Uint8List.fromList([1]), photo('1_a'));
      var uploads = 0;
      var fileFails = true;
      final filed = <String>[];
      queue.attach(
        shopId: 's',
        send: (p, b) async {
          uploads++;
          return 'fs://shops/s/photos/202612/7.jpg';
        },
        file: (p, to) async {
          if (fileFails) throw 'offline';
          filed.add(to);
        },
        sendNow: false,
      );
      await queue.nudge();
      expect(uploads, 1);
      expect(queue.waiting.single.uploadedTo,
          'fs://shops/s/photos/202612/7.jpg');
      fileFails = false;
      await queue.nudge();
      expect(uploads, 1);
      expect(filed, ['fs://shops/s/photos/202612/7.jpg']);
      expect(queue.waiting, isEmpty);
    });

    test('a photo that never goes does not hold up the others (B-22)', () async {
      await queue.keep(Uint8List.fromList([1]), photo('1_bad'));
      await queue.keep(Uint8List.fromList([2]), photo('2_b'));
      await queue.keep(Uint8List.fromList([3]), photo('3_c'));
      queue.attach(
        shopId: 's',
        send: (p, b) async {
          if (p.id == '1_bad') throw 'refused';
          return 'fs://shops/s/photos/202612/${p.id}.jpg';
        },
        file: (p, to) async {},
        sendNow: false,
      );
      await queue.nudge();
      expect(queue.waiting, hasLength(3));
      await queue.nudge();
      expect(queue.waiting.map((p) => p.id), ['1_bad']);
    });

    test('known offline: nothing is tried', () async {
      await queue.keep(Uint8List.fromList([1]), photo('1_a'));
      var calls = 0;
      queue.attach(
        shopId: 's',
        send: (p, b) async {
          calls++;
          return 'x';
        },
        file: (p, to) async {},
        offline: () => true,
        sendNow: false,
      );
      await queue.nudge();
      expect(calls, 0);
      expect(queue.waiting, hasLength(1));
    });

    test("another shop's photos wait for that shop", () async {
      await queue.keep(
        Uint8List.fromList([1]),
        PendingPhoto(id: '1_a', shopId: 'other', takenAt: DateTime(2026)),
      );
      var calls = 0;
      queue.attach(
        shopId: 's',
        send: (p, b) async {
          calls++;
          return 'x';
        },
        file: (p, to) async {},
        sendNow: false,
      );
      await queue.nudge();
      expect(calls, 0);
      expect(queue.waiting, hasLength(1));
    });
  });
}
