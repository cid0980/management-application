// Pages come in row by row (owner, 2026-12-13: "animations in pages where it
// opens"). Look only: every row is still there, tappable and read out while
// it moves, and the page ends exactly as it was.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/ui/widgets/rise_in.dart';

import '../navigation_test.dart' show pumpApp;

Widget _page(List<Widget> rows, {bool still = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: still),
  child: MaterialApp(
    home: PageEntrance(
      child: Scaffold(body: ListView(children: riseEach(rows))),
    ),
  ),
);

double _opacity(WidgetTester tester, String text) {
  final fade = find
      .ancestor(of: find.text(text), matching: find.byType(FadeTransition))
      .first;
  return tester.widget<FadeTransition>(fade).opacity.value;
}

/// A row's own fade (the app's page transitions have fades of their own).
final _rising = find.descendant(
  of: find.byType(RiseIn),
  matching: find.byType(FadeTransition),
);

double _top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

void main() {
  testWidgets('rows rise in one after the other, top first, and end where '
      'they belong', (tester) async {
    await tester.pumpWidget(
      _page([
        for (var i = 0; i < 5; i++) SizedBox(height: 60, child: Text('row $i')),
      ]),
    );
    await tester.pump(const Duration(milliseconds: 120));
    // The first row is further in than the last.
    expect(_opacity(tester, 'row 0'), greaterThan(_opacity(tester, 'row 4')));
    expect(_opacity(tester, 'row 4'), lessThan(1));

    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      expect(_opacity(tester, 'row $i'), 1);
      expect(_top(tester, 'row $i'), 60.0 * i, reason: 'row $i in place');
    }
  });

  testWidgets('a row can be tapped while it rises, once', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _page([TextButton(onPressed: () => taps++, child: const Text('Open'))]),
    );
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('a screen reader reads a row while it rises', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_page([const Text('Ravi K')]));
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.bySemanticsLabel('Ravi K'), findsOneWidget);
    await tester.pumpAndSettle();
    handle.dispose();
  });

  testWidgets('a row that arrives after the page has opened is just there', (
    tester,
  ) async {
    final rows = ValueNotifier<int>(1);
    await tester.pumpWidget(
      MaterialApp(
        home: PageEntrance(
          child: Scaffold(
            body: ValueListenableBuilder<int>(
              valueListenable: rows,
              builder: (_, n, _) => ListView(
                children: riseEach([
                  for (var i = 0; i < n; i++) Text('row $i', key: Key('r$i')),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1)); // the page is open
    rows.value = 2; // saved later, or scrolled to
    await tester.pump();
    expect(_opacity(tester, 'row 1'), 1);
    expect(find.byKey(const Key('r1')), findsOneWidget);
  });

  testWidgets('outside a page (a form, a sheet) nothing moves', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ListView(children: riseEach([const Text('x')]))),
      ),
    );
    expect(_rising, findsNothing);
  });

  testWidgets('a phone set to less motion sees nothing move', (tester) async {
    await tester.pumpWidget(_page([const Text('x')], still: true));
    expect(_rising, findsNothing);
  });

  test('spacers and dividers are left alone; keys stay findable', () {
    const spacer = SizedBox(height: 8);
    final out = riseEach([
      spacer,
      const Divider(),
      const Text('a', key: Key('a')),
    ]);
    expect(out[0], same(spacer));
    expect(out[1], isA<Divider>());
    expect(out[2], isA<RiseIn>());
    expect(out[2].key, isNot(const Key('a')));
    expect(out[2].key, isNotNull);
  });

  testWidgets('every page of the app opens with its rows rising', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    for (final page in const [
      '/dashboard',
      '/service',
      '/inventory/second-hand',
      '/sales',
      '/customers',
      '/more',
      '/service/so-1',
    ]) {
      router.go(page);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.byType(PageEntrance), findsWidgets, reason: page);
      expect(find.byType(RiseIn), findsWidgets, reason: page);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: page);
    }
    expect(GoRouter.of(tester.element(find.byType(Scaffold).first)), router);
  });
}
