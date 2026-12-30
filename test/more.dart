// Opens a details page's More sheet and taps one of its rows: how a test
// reaches anything that is not the page's one main button.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openMore(WidgetTester tester, String moreKey) async {
  final button = find.byKey(Key(moreKey));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> tapMoreRow(
  WidgetTester tester,
  String moreKey,
  String rowKey,
) async {
  await openMore(tester, moreKey);
  await tester.tap(find.byKey(Key(rowKey)));
  await tester.pumpAndSettle();
}

/// THE BUTTON BUDGET of a details page.
///
/// The foot of the page is one main button and More: two buttons at most,
/// whatever state the record is in. And the page as a whole, body included,
/// stays under [onPage] buttons: the owner asked for one button after
/// another, not a wall of them (and the same complaint had come back page
/// after page).
void expectButtonBudget(
  WidgetTester tester, {
  required String bar,
  required String more,
  // 7: the copy button by a person's number (owner, 30 Dec 2026).
  int onPage = 7,
  String? reason,
}) {
  final tag = reason ?? bar;
  expect(find.byKey(Key(bar)), findsOneWidget, reason: '$tag: no bar');
  expect(find.byKey(Key(more)), findsOneWidget, reason: '$tag: no More');
  final inBar = find.descendant(
    of: find.byKey(Key(bar)),
    matching: find.bySubtype<ButtonStyleButton>(),
  );
  expect(
    inBar.evaluate().length,
    lessThanOrEqualTo(2),
    reason: '$tag: more than the main button and More at the foot',
  );
  // An icon button is built from a ButtonStyleButton of its own: count it once.
  final page = find
      .descendant(
        of: find.byType(Scaffold).last,
        matching: find.byWidgetPredicate(
          (w) => w is ButtonStyleButton || w is IconButton,
        ),
      )
      .evaluate()
      .where(
        (e) =>
            e.widget is IconButton ||
            e.findAncestorWidgetOfExactType<IconButton>() == null,
      )
      .length;
  expect(
    page,
    lessThanOrEqualTo(onPage),
    reason: '$tag: $page buttons on the page (budget $onPage)',
  );
}
