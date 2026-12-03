// The look of every details page: facts as icon + small label + value, never
// side by side where a long value could run into its label, and one even gap
// between cards (the IMEI "overlap" and cards touching, after the screenshots).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';

Widget _app(Widget child, {double scale = 1}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
    child: Scaffold(body: child),
  ),
);

const _imei = '354879104523682';

FactBlock _device() => const FactBlock('Device', {
  'Brand': 'Samsung',
  'Model': 'Galaxy M14',
  'IMEI': _imei,
  'IMEI 2': '354879104523699',
  'Colour': '',
  'Serial': 'R58N1234ABC',
  'Left with it': 'Charger, back cover and a very long list of other things',
});

void main() {
  for (final width in [320.0, 360.0, 412.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('a device card at $width wide, text x$scale: no overflow, '
          'every label shown, a blank value left out', (tester) async {
        tester.view.physicalSize = Size(width, 1600);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _app(DetailList(children: [_device()]), scale: scale),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final label in ['Brand', 'Model', 'IMEI', 'IMEI 2', 'Serial']) {
          expect(find.text(label), findsOneWidget, reason: label);
        }
        // A colour nobody typed is not a row.
        expect(find.text('Colour'), findsNothing);
        // An IMEI is never squeezed into half a line: it sits on one line.
        final box = tester.getSize(find.text(_imei));
        expect(box.height, lessThan(32 * scale), reason: 'IMEI wrapped');
      });
    }
  }

  testWidgets('an IMEI sits under its label, not beside it', (tester) async {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(DetailList(children: [_device()])));
    final label = tester.getTopLeft(find.text('IMEI'));
    final number = tester.getTopLeft(find.text(_imei));
    expect(number.dy, greaterThan(label.dy));
    expect(number.dx, label.dx);
  });

  testWidgets('cards are one gap apart, hand-made spacers are ignored, a '
      'last spacer stays as room for the bottom bar', (tester) async {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        DetailList(
          children: const [
            SizedBox(key: Key('a'), height: 40, child: Card()),
            SizedBox(height: 99),
            SizedBox(key: Key('b'), height: 40, child: Card()),
            SizedBox(key: Key('c'), height: 40, child: Card()),
            SizedBox(height: 80),
          ],
        ),
      ),
    );
    double gap(String upper, String lower) =>
        tester.getTopLeft(find.byKey(Key(lower))).dy -
        tester.getBottomLeft(find.byKey(Key(upper))).dy;
    expect(gap('a', 'b'), 12);
    expect(gap('b', 'c'), 12);
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(scroll.position.maxScrollExtent, 0, reason: 'fits on the screen');
  });
}
