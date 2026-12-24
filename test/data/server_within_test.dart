import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/offline_write.dart';

/// A label number from the counter, or one kept on the phone when the
/// counter is slow (firestore_label_repository.dart, `_mint`).
void main() {
  const wait = Duration(milliseconds: 50);

  test('the server answering in time is used', () async {
    final n = await serverWithin<int>(
      Future.value(26042),
      wait: wait,
      instead: () async => 26100,
    );
    expect(n, 26042);
  });

  test('a slow server: what is kept is used, and its late answer dropped',
      () async {
    final slow = Completer<int>();
    final n = await serverWithin<int>(
      slow.future,
      wait: wait,
      instead: () async => 26100,
    );
    expect(n, 26100);
    // Landing late, even as an error, changes nothing and is not left
    // unhandled.
    slow.completeError(StateError('late'));
    await Future<void>.delayed(wait);
  });

  test('a slow server and nothing kept: the server is waited for', () async {
    final slow = Completer<int>();
    final asked = serverWithin<int>(
      slow.future,
      wait: wait,
      instead: () async => null,
    );
    await Future<void>.delayed(wait * 2);
    slow.complete(26043);
    expect(await asked, 26043);
  });

  test("the server's own refusal still comes through", () async {
    expect(
      serverWithin<int>(
        Future.error(StateError('refused')),
        wait: wait,
        instead: () async => 26100,
      ),
      throwsStateError,
    );
  });
}
