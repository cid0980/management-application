import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/pattern_lock.dart';

void main() {
  test('the stored pattern is dots 1-9 joined with dashes, as before', () {
    expect(PatternLock.parse('1-2-3-6-9'), [0, 1, 2, 5, 8]);
    expect(PatternLock.format([0, 1, 2, 5, 8]), '1-2-3-6-9');
    // An older record written with commas or spaces still reads.
    expect(PatternLock.parse('1, 5 9'), [0, 4, 8]);
    // Nothing outside the grid is guessed at.
    expect(PatternLock.parse('0-10-x-4'), [3]);
  });

  testWidgets('drawing across the top row stores 1-2-3', (tester) async {
    String stored = '';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PatternLock(value: '', onChanged: (v) => stored = v),
          ),
        ),
      ),
    );
    final grid = tester.getTopLeft(find.byKey(const Key('pattern-lock')));
    // Cells are 80 px; the dots sit at the centre of each.
    final gesture = await tester.startGesture(grid + const Offset(40, 40));
    await gesture.moveTo(grid + const Offset(120, 40));
    await gesture.moveTo(grid + const Offset(200, 40));
    await gesture.up();
    await tester.pump();
    expect(stored, '1-2-3');
  });

  testWidgets('Undo takes back the last dot and the next stroke goes on; the '
      'pad stays where it is', (tester) async {
    String stored = '';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [PatternLock(value: '', onChanged: (v) => stored = v)],
            ),
          ),
        ),
      ),
    );
    final pad = find.byKey(const Key('pattern-lock'));
    final grid = tester.getTopLeft(pad);
    Future<void> draw(List<Offset> dots) async {
      final g = await tester.startGesture(grid + dots.first);
      for (final d in dots.skip(1)) {
        await g.moveTo(grid + d);
      }
      await g.up();
      await tester.pump();
    }

    // Nothing to take back yet: both are there, and do nothing.
    await tester.tap(find.byKey(const Key('pattern-undo')));
    await tester.tap(find.byKey(const Key('pattern-clear')));
    await tester.pump();
    expect(stored, '');

    await draw(const [Offset(40, 40), Offset(120, 40), Offset(200, 40)]);
    expect(stored, '1-2-3');
    // Its room was there all along: the pad did not move under the finger.
    expect(tester.getTopLeft(pad), grid);

    await tester.tap(find.byKey(const Key('pattern-undo')));
    await tester.pump();
    expect(stored, '1-2');
    await draw(const [Offset(120, 120), Offset(120, 200)]);
    expect(stored, '1-2-5-8');

    // Any other stroke starts again.
    await draw(const [Offset(40, 40), Offset(40, 120)]);
    expect(stored, '1-4');
  });

  testWidgets('the sheet refuses fewer than 4 dots, then gives the pattern', (
    tester,
  ) async {
    String? got;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await drawPatternSheet(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    // The points below are on a 240 pad; the sheet's pad is larger, so
    // they are scaled to it.
    Future<void> draw(List<Offset> cells) async {
      final pad = find.byKey(const Key('pattern-lock'));
      final grid = tester.getTopLeft(pad);
      final k = tester.getSize(pad).width / 240;
      final g = await tester.startGesture(grid + cells.first * k);
      for (final c in cells.skip(1)) {
        await g.moveTo(grid + c * k);
      }
      await g.up();
      await tester.pump();
    }

    await draw(const [Offset(40, 40), Offset(120, 40)]);
    await tester.tap(find.byKey(const Key('pattern-done')));
    await tester.pumpAndSettle();
    expect(find.text('A pattern joins at least 4 dots'), findsOneWidget);
    expect(got, isNull);

    await tester.tap(find.byKey(const Key('pattern-clear')));
    await tester.pumpAndSettle();
    await draw(const [
      Offset(40, 40),
      Offset(120, 40),
      Offset(200, 40),
      Offset(200, 120),
    ]);
    await tester.tap(find.byKey(const Key('pattern-done')));
    await tester.pumpAndSettle();
    expect(got, '1-2-3-6');
  });
}
