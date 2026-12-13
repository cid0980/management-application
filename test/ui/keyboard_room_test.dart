// With the keyboard up, a page inside the app's frame keeps the room above
// the keyboard for its list. Before: the frame made room for the keyboard
// and the page's own Scaffold made room again, so the list got squeezed to
// a sliver under the search box (owner's phone, Mobiles, 2026-12-13).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';

import '../navigation_test.dart' show pumpApp;

void main() {
  const pages = [
    '/inventory/second-hand',
    '/service',
    '/sales',
    '/customers',
    '/products',
    '/enquiries',
    '/expenses',
    '/tasks',
    '/suppliers',
    '/search',
  ];
  for (final page in pages) {
    testWidgets('$page: the list keeps the room above the keyboard', (
      tester,
    ) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth, size: const Size(400, 900));
      router.go(page);
      await tester.pumpAndSettle();
      // A phone keyboard: 340 of the 900 high screen.
      tester.view.viewInsets = const FakeViewPadding(bottom: 340);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      // The page's tallest scrolling area: its list.
      final heights = [
        for (final e in find.byType(Scrollable).evaluate())
          if ((e.widget as Scrollable).axisDirection == AxisDirection.down)
            tester.getSize(find.byWidget(e.widget)).height,
      ];
      final tallest = heights.fold<double>(0, (a, b) => b > a ? b : a);
      // The bottom of the list reaches down to the keyboard's top edge.
      final bottoms = [
        for (final e in find.byType(Scrollable).evaluate())
          if ((e.widget as Scrollable).axisDirection == AxisDirection.down)
            tester.getRect(find.byWidget(e.widget)).bottom,
      ];
      final lowest = bottoms.fold<double>(0, (a, b) => b > a ? b : a);
      expect(
        lowest,
        greaterThan(900 - 340 - 60),
        reason:
            'list ends ${900 - 340 - lowest} above the keyboard '
            '(tallest list $tallest)',
      );
    });
  }
}
