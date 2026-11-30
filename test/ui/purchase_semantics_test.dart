import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'purchase_form_test.dart' as pf;

void main() {
  testWidgets('a screen reader finds "Another phone number" where it is drawn '
      '(report 2 #14)', (tester) async {
    final handle = tester.ensureSemantics();
    await pf.pumpForm(tester);
    await pf.pickSeller(tester, 'rames', 'c-ramesh');
    final box = find.byKey(const Key('purchase-sellerAltPhone'));
    final editable = find.descendant(
      of: box,
      matching: find.byType(EditableText),
    );

    // The node's rectangle on screen.
    final node = tester.getSemantics(editable);
    var rect = node.rect;
    for (var n = node; n.parent != null; n = n.parent!) {
      if (n.transform != null) {
        rect = MatrixUtils.transformRect(n.transform!, rect);
      }
    }
    // It used to be merged with the seller card above and start ~105 px
    // higher than the box.
    expect(rect.top, closeTo(tester.getRect(box).top, 1));
    expect(node.label, isNot(contains('RK')));
    handle.dispose();
  });
}
