// The numbers a phone keeps for first prints (label_reserve.dart). Owner,
// 28 Dec 2026, on build 374: a sticker for an item with no number still
// spun, and printed only sometimes; one with a number always printed.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/firestore_label_repository.dart'
    show mintLabelNumber;
import 'package:fm_shop/data/label_reserve.dart';

const _wait = Duration(milliseconds: 60);
const _retry = Duration(milliseconds: 120);

class _Phone {
  List<int> kept = [];
  int asked = 0;

  /// What the shop's counter does on each ask: null hangs (the slow line).
  final answers = <int?>[];

  Future<int> block(int count) {
    final answer = answers.isEmpty ? 26001 : answers.removeAt(0);
    asked++;
    if (answer == null) return Completer<int>().future;
    return Future.value(answer);
  }

  LabelReserve reserve() => LabelReserve(
    block: block,
    read: () async => [...kept],
    write: (n) async => kept = [...n],
    blockWait: _wait,
    retryEvery: _retry,
  );
}

Future<void> _pause(Duration d) => Future<void>.delayed(d);

void main() {
  test('a top-up that hangs does not stop the next one: the phone still '
      'fills up, and the first print takes a kept number', () async {
    final phone = _Phone()..answers.addAll([null, 26101]);
    final reserve = phone.reserve();

    // The app opened on a slow line: the counter never answers.
    unawaited(reserve.topUp());
    await _pause(_wait * 2);
    expect(phone.kept, isEmpty);

    // Nobody presses anything: it is tried again by itself.
    await _pause(_retry * 2);
    expect(phone.asked, 2);
    expect(phone.kept, hasLength(20));
    expect(phone.kept.first, 26101);

    // The first print of an item with no number asks no counter at all.
    var counterAsked = false;
    final number = await mintLabelNumber(
      kept: reserve.take,
      counter: () {
        counterAsked = true;
        return Completer<int>().future;
      },
    );
    expect(number, 26101);
    expect(counterAsked, isFalse);
    reserve.close();
  });

  test('taking a kept number never waits for a top-up that hangs', () async {
    final phone = _Phone()
      ..kept = [26050, 26051]
      ..answers.add(null);
    final reserve = phone.reserve();
    unawaited(reserve.topUp()); // fewer than half kept: asks, and hangs
    final number = await reserve.take().timeout(const Duration(seconds: 1));
    expect(number, 26050);
    reserve.close();
  });

  test('a phone with enough numbers does not ask the counter', () async {
    final phone = _Phone()..kept = [for (var i = 0; i < 15; i++) 26200 + i];
    final reserve = phone.reserve();
    await reserve.topUp();
    expect(phone.asked, 0);
    reserve.close();
  });

  test('a top-up never throws, ends by itself, and stops once closed', () async {
    final phone = _Phone()..answers.addAll([null, null, null, null]);
    final reserve = phone.reserve();
    await reserve.topUp().timeout(const Duration(seconds: 1));
    reserve.close();
    await _pause(_retry * 3);
    expect(phone.asked, 1);
  });
}
