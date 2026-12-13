// Opens every folded section of a details page (layout B: the handset
// page's design, on every details page since 2026-12-13), so a test reaches
// the cards inside as it did before they folded.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

final Finder _folded = find.byWidgetPredicate((w) {
  final k = w.key;
  return k is ValueKey<String> &&
      k.value.startsWith('fold-') &&
      !k.value.endsWith('-close');
}, skipOffstage: false);

Future<void> openFolds(WidgetTester tester) async {
  // Each tap opens one; the row is gone once it is open.
  for (var i = 0; i < 40 && _folded.evaluate().isNotEmpty; i++) {
    await tester.ensureVisible(_folded.first);
    await tester.pumpAndSettle();
    await tester.tap(_folded.first);
    await tester.pumpAndSettle();
  }
}
