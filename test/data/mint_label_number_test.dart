import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/firestore_label_repository.dart';
import 'package:fm_shop/data/offline_write.dart';
import 'package:fm_shop/domain/labels/label_target.dart';

/// The first print of a record with no sticker number (owner, 28 Dec 2026:
/// it spun while a reprint printed at once). A number this phone keeps is
/// used first, with no server asked; the shop's counter only when none is
/// kept, and never waited for without end.
void main() {
  test('a kept number is used and the counter is not asked', () async {
    var asked = 0;
    final n = await mintLabelNumber(
      kept: () async => 26101,
      counter: () {
        asked++;
        return Completer<int>().future;
      },
    );
    expect(n, 26101);
    expect(asked, 0);
  });

  test('none kept: the counter gives the number', () async {
    final n = await mintLabelNumber(
      kept: () async => null,
      counter: () async => 26200,
    );
    expect(n, 26200);
  });

  test('none kept and the counter never answers: needs internet, soon', () {
    expect(
      mintLabelNumber(
        kept: () async => null,
        counter: () => Completer<int>().future,
        wait: const Duration(milliseconds: 50),
      ),
      throwsA(
        isA<NeedsInternet>().having(
          (e) => e.message,
          'message',
          kNeedsInternetLabel,
        ),
      ),
    );
  });

  test('records that keep their own number are phones and products', () {
    expect(kRecordKeepsItsNumber, {
      LabelTargetKind.secondHand,
      LabelTargetKind.product,
    });
  });
}
