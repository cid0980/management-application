import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/shop_photos.dart';
import 'package:fm_shop/l10n/rule_messages.dart';

void main() {
  test('the month a photo counts in is UTC, as the rules see it', () {
    // 31 Dec, 11:30 PM in India is still December in UTC... and 1 Jan,
    // 2:00 AM in India is still 31 Dec in UTC.
    expect(photoMonthKey(DateTime.utc(2026, 11, 26, 6)), '202611');
    expect(
      photoMonthKey(DateTime.parse('2027-01-01T02:00:00+05:30')),
      '202612',
    );
    expect(photoMonthKey(DateTime.utc(2027, 1, 5)), '202701');
  });

  group('a photo waiting for its number (R-130)', () {
    test('a number that comes after giving up is given back, and the photo '
        'is not sent as well as kept', () async {
      final number = Completer<int>();
      final sent = <int>[];
      final given = <int>[];
      var stopped = 0;
      await expectLater(
        sendUnderSlot(
          slot: number.future,
          wait: const Duration(milliseconds: 20),
          send: (n) async {
            sent.add(n);
            return 'fs://$n';
          },
          giveBack: given.add,
          stop: () async {
            stopped++;
          },
        ),
        throwsA(isA<TimeoutException>()),
      );
      expect(stopped, 1);
      number.complete(7);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(sent, isEmpty);
      expect(given, [7]);
    });

    test('in time, it is sent under its number', () async {
      final given = <int>[];
      final to = await sendUnderSlot(
        slot: Future.value(3),
        wait: const Duration(seconds: 5),
        send: (n) async => 'fs://$n',
        giveBack: given.add,
        stop: () async {},
      );
      expect(to, 'fs://3');
      expect(given, isEmpty);
    });

    test('a send that fails gives its number back', () async {
      final given = <int>[];
      await expectLater(
        sendUnderSlot(
          slot: Future.value(4),
          wait: const Duration(seconds: 5),
          send: (n) async => throw StateError('no'),
          giveBack: given.add,
          stop: () async {},
        ),
        throwsA(isA<StateError>()),
      );
      expect(given, [4]);
    });
  });

  test('the next number, and none past the limit', () {
    expect(nextPhotoSlot(0, 500), 1);
    expect(nextPhotoSlot(41, 500), 42);
    expect(nextPhotoSlot(499, 500), 500);
    expect(nextPhotoSlot(500, 500), isNull);
    expect(nextPhotoSlot(900, 500), isNull);
  });

  test('a photo is shrunk towards the target size', () async {
    final big = Uint8List(500 * 1024);
    final calls = <(int, int)>[];
    final fitted = await shrinkToFit(
      big,
      compress: (b, q, w) async {
        calls.add((q, w));
        // Reaches the target at the third try.
        return Uint8List(calls.length < 3 ? 200 * 1024 : 110 * 1024);
      },
    );
    expect(fitted!.length, 110 * 1024);
    expect(calls, [(70, 1024), (60, 1024), (55, 900)]);
  });

  test('a photo already at the target is kept as it is', () async {
    final small = Uint8List(kTargetPhotoBytes);
    expect(
      await shrinkToFit(small, compress: (_, _, _) => throw 'not called'),
      same(small),
    );
  });

  test('a small JPEG is kept as it is when only JPEGs go up', () async {
    final jpeg = Uint8List(50 * 1024)
      ..[0] = 0xFF
      ..[1] = 0xD8
      ..[2] = 0xFF;
    expect(looksLikeJpeg(jpeg), isTrue);
    expect(
      await shrinkToFit(
        jpeg,
        jpegOnly: true,
        compress: (_, _, _) => throw 'not called',
      ),
      same(jpeg),
    );
  });

  test('a small photo that is not a JPEG is made into one', () async {
    // A PNG screenshot from the gallery starts 89 50 4E 47.
    final png = Uint8List(20 * 1024)
      ..[0] = 0x89
      ..[1] = 0x50
      ..[2] = 0x4E
      ..[3] = 0x47;
    expect(looksLikeJpeg(png), isFalse);
    final calls = <(int, int)>[];
    final made = Uint8List(30 * 1024);
    final fitted = await shrinkToFit(
      png,
      jpegOnly: true,
      compress: (b, q, w) async {
        calls.add((q, w));
        return made;
      },
    );
    expect(fitted, same(made));
    expect(calls, [(70, 1024)]);
  });

  test(
    'missing the target, the smallest try under the limit is used',
    () async {
      final sizes = [260, 240, 180, 150, 170];
      var i = 0;
      final fitted = await shrinkToFit(
        Uint8List(500 * 1024),
        compress: (_, _, _) async => Uint8List(sizes[i++] * 1024),
      );
      expect(fitted!.length, 150 * 1024);
    },
  );

  test('a photo that cannot get under the limit is refused', () async {
    expect(
      await shrinkToFit(
        Uint8List(500 * 1024),
        compress: (_, _, _) async => Uint8List(kMaxPhotoBytes + 1),
      ),
      isNull,
    );
  });

  test('only shop photos show; links and placeholders do not', () {
    expect(isShopPhoto('https://example.com/a.jpg'), isFalse);
    expect(isShopPhoto('fs://shops/s1/photos/202611/3.jpg'), isTrue);
    expect(isShopPhoto('photo://taken'), isFalse);
    expect(isShopPhoto(''), isFalse);
  });

  test('the limit message is in Tamil and Hindi', () {
    expect(ruleTextIn('ta', kErrPhotoLimit), isNot(kErrPhotoLimit));
    expect(ruleTextIn('hi', kErrPhotoLimit), isNot(kErrPhotoLimit));
  });
}
