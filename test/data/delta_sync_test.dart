// The phone's own copy, and only what changed: when it is trusted and where
// it is caught up from.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/delta_sync.dart';

void main() {
  final now = DateTime(2026, 12, 13, 10);

  test('a copy is trusted for a week after a full download', () {
    expect(copyIsFresh(null, now), isFalse);
    expect(copyIsFresh(now.subtract(const Duration(days: 6)), now), isTrue);
    expect(copyIsFresh(now.subtract(const Duration(days: 7)), now), isFalse);
    // A download "in the future" (a phone clock put back): not trusted.
    expect(copyIsFresh(now.add(const Duration(hours: 1)), now), isFalse);
  });

  test('caught up from the newest change held, less a day', () {
    final downloaded = DateTime(2026, 12, 10);
    expect(
      catchUpFrom([
        DateTime(2026, 12, 9),
        null,
        DateTime(2026, 12, 12, 18),
      ], downloaded),
      DateTime(2026, 12, 11, 18),
    );
    // Nothing newer than the download: from the download, less a day.
    expect(catchUpFrom(const [], downloaded), DateTime(2026, 12, 9));
  });
}
