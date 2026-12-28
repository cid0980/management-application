import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'form_steps.dart';

/// Complete sale, as these tests always meant it (owner, 2026-12-24: the
/// bill no longer picks anything for the counter). Where nothing was tapped
/// the test meant Cash, a debit card, or a financed bill with no loan
/// number yet and its down payment in cash (flow review 40: tapped too);
/// each is tapped only when the bill asks for it.
Future<void> completeSale(WidgetTester tester) async {
  Future<void> press() async {
    await reveal(tester, find.text('Complete sale'));
    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();
  }

  Future<bool> answer(String asked, String key) async {
    if (find.text(asked).evaluate().isEmpty) return false;
    final f = find.byKey(Key(key));
    if (f.evaluate().isEmpty) await reveal(tester, f);
    if (f.evaluate().isEmpty) return false;
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    await tester.tap(f.first);
    await tester.pumpAndSettle();
    return true;
  }

  await press();
  for (var i = 0; i < 3; i++) {
    final asked =
        // A financed bill's down payment first: its row is there only on
        // finance, and Cash there keeps the bill on finance.
        await answer('Pick how it was paid', 'sale-down-Cash') ||
        await answer('Pick how it was paid', 'sale-method-Cash') ||
        await answer('Pick which card', 'sale-card-Debit') ||
        await answer(
          'Type the loan number, or tick No number yet',
          'sale-finance-no-ref',
        );
    if (!asked) return;
    await press();
  }
}
