import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// THE REPAIR AND SALE FORMS ARE IN STEPS
///
/// Their fields are spread over steps (repair: whose phone, lock and
/// issues, money and dates; sale: bill, payment), so a box a test wants may
/// be on a step not on screen.
/// [reveal] goes through the steps, from the first, until [target] is
/// there; when it already is, nothing moves.
Future<void> reveal(WidgetTester tester, Finder target) async {
  if (target.evaluate().isNotEmpty) return;
  for (var i = 0; i < 3; i++) {
    final step = find.byWidgetPredicate((w) {
      final k = w.key;
      return k == Key('repair-step-title-$i') || k == Key('sale-step-title-$i');
    });
    final button = find.byKey(Key('step-$i'));
    if (button.evaluate().isEmpty) return;
    if (step.evaluate().isEmpty) {
      await tester.tap(button.first);
      await tester.pumpAndSettle();
    }
    if (target.evaluate().isNotEmpty) return;
  }
}
