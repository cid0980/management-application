import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/theme/green_wave.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:fm_shop/ui/widgets/press_dip.dart';

/// WCAG contrast ratio between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final theme = AppTheme.light();

  test('the theme is Forest & Lime, with light top bars', () {
    expect(theme.colorScheme.primary, const Color(0xFF102418));
    expect(theme.scaffoldBackgroundColor, const Color(0xFFEFF2EC));
    expect(theme.colorScheme.onSurface, const Color(0xFF111713));
    expect(theme.appBarTheme.backgroundColor, AppTheme.page);
    expect(theme.appBarTheme.foregroundColor, AppTheme.text);
  });

  test("the phone's own font: no custom family is forced", () {
    expect(theme.textTheme.bodyMedium?.fontFamily, isNot('AnekTamil'));
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('AnekTamil')));
  });

  test('words and buttons are readable (4.5:1)', () {
    expect(contrast(Colors.white, AppTheme.primary), greaterThan(4.5));
    expect(contrast(AppTheme.primary, AppTheme.page), greaterThan(4.5));
    expect(contrast(AppTheme.text, AppTheme.page), greaterThan(4.5));
    expect(contrast(AppTheme.textSecondary, AppTheme.page), greaterThan(4.5));
    expect(
      contrast(AppTheme.textSecondary, AppTheme.surface),
      greaterThan(4.5),
    );
    expect(
      contrast(AppTheme.primary, AppTheme.surfaceSubtle),
      greaterThan(4.5),
    );
    // Lime is a background behind forest ink, never text on white.
    expect(contrast(AppTheme.primary, AppTheme.lime), greaterThan(4.5));
    // Field borders only need to be seen: 3:1.
    expect(contrast(AppTheme.border, AppTheme.surface), greaterThan(3));
  });

  // The owner, 2026-12-14: "add animations to buttons". Every kind of button,
  // from the theme, including one that sets its own colours.
  group('a pressed button dips in and springs back', () {
    double scaleOf(WidgetTester tester, String label) => tester
        .widget<AnimatedScale>(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byType(AnimatedScale),
              )
              .first,
        )
        .scale;

    for (final kind in ['filled', 'outlined', 'text', 'icon', 'own colours']) {
      testWidgets(kind, (tester) async {
        var taps = 0;
        void tap() => taps++;
        final button = switch (kind) {
          'filled' => FilledButton(onPressed: tap, child: const Text('Go')),
          'outlined' => OutlinedButton(onPressed: tap, child: const Text('Go')),
          'text' => TextButton(onPressed: tap, child: const Text('Go')),
          'icon' => IconButton(onPressed: tap, icon: const Text('Go')),
          _ => FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: tap,
            child: const Text('Go'),
          ),
        };
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(body: Center(child: button)),
          ),
        );
        expect(scaleOf(tester, 'Go'), 1);
        final press = await tester.startGesture(
          tester.getCenter(find.text('Go')),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(scaleOf(tester, 'Go'), lessThan(1));
        await press.up();
        await tester.pumpAndSettle();
        expect(scaleOf(tester, 'Go'), 1);
        // Only the look: one tap is still one press.
        expect(taps, 1);
      });
    }

    testWidgets('the dock\'s tabs and + press alike (PressDip)', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(
              child: PressDip(
                child: GestureDetector(
                  onTap: () => taps++,
                  child: const Text('Go'),
                ),
              ),
            ),
          ),
        ),
      );
      final press = await tester.startGesture(
        tester.getCenter(find.text('Go')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(scaleOf(tester, 'Go'), lessThan(1));
      await press.up();
      await tester.pumpAndSettle();
      expect(scaleOf(tester, 'Go'), 1);
      expect(taps, 1);
    });

    testWidgets('no dip when the phone asks for less motion', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Center(
                child: FilledButton(onPressed: () {}, child: const Text('Go')),
              ),
            ),
          ),
        ),
      );
      final press = await tester.startGesture(
        tester.getCenter(find.text('Go')),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        find.ancestor(
          of: find.text('Go'),
          matching: find.byType(AnimatedScale),
        ),
        findsNothing,
      );
      await press.up();
      await tester.pumpAndSettle();
    });
  });

  // The owner, 2026-12-22 ("Tap B"): no grey square, a green wave in round
  // corners, on every page.
  testWidgets('a tapped row without a shape waves green in round corners', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Center(
            child: InkWell(
              onTap: () {},
              child: const SizedBox(width: 200, height: 60, child: Text('Row')),
            ),
          ),
        ),
      ),
    );
    final press = await tester.startGesture(tester.getCenter(find.text('Row')));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 100));
    final ink = Material.of(tester.element(find.text('Row')));
    expect(ink, paints..clipRRect());
    expect(theme.splashColor, GreenWave.color);
    expect(theme.highlightColor, Colors.transparent);
    await press.up();
    await tester.pumpAndSettle();
  });
}
