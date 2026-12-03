// A BUTTON THAT IS WORKING SAYS SO.
//
// The owner has asked for this more than once: a button that goes grey while
// it works says nothing (the Punch in button sat grey for up to 20 seconds
// while the phone looked for a location). One shared button; a guard so no
// screen goes back to a bare `onPressed: _busy ? null`.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/busy_button.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('idle: its label, and a tap runs it', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        BusyButton(
          key: const Key('b'),
          label: 'Punch in',
          busyLabel: 'Finding your location…',
          onPressed: () => taps++,
        ),
      ),
    );
    expect(find.text('Punch in'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.tap(find.byKey(const Key('b')));
    expect(taps, 1);
  });

  testWidgets('busy: a spinner and what it is doing; taps are ignored; it '
      'is not drawn as a disabled button', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        BusyButton(
          key: const Key('b'),
          busy: true,
          label: 'Punch in',
          busyLabel: 'Finding your location…',
          onPressed: () => taps++,
        ),
      ),
    );
    expect(find.text('Finding your location…'), findsOneWidget);
    expect(find.text('Punch in'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byKey(const Key('b')));
    expect(taps, 0);
    // Still enabled for the theme (so not the grey of "cannot be used").
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
      true,
    );
  });

  test('no screen disables a button while it works without saying so', () {
    final bad = RegExp(
      r'onPressed:\s*(_busy|_saving|_working|_sending|_loading)\b[^?\n]*\?\s*null',
    );
    final found = <String>[];
    for (final e in Directory('lib/ui').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      final lines = e.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        // `onPressed: _busy ? null : ...` on one line, or split over two.
        final two = lines[i] + (i + 1 < lines.length ? lines[i + 1] : '');
        if (bad.hasMatch(lines[i]) || bad.hasMatch(two)) {
          found.add('${e.path}:${i + 1}');
        }
      }
    }
    // The few that are inside a busy-aware button of their own.
    found.removeWhere(
      (f) =>
          f.contains('print_sheet.dart') ||
          // The doc comment that quotes the bad pattern.
          f.contains('busy_button.dart') ||
          // The login's "switch to sign up" link is plain text, not a work
          // button.
          f.contains('login_screen.dart'),
    );
    expect(found, isEmpty, reason: 'use BusyButton: $found');
  });
}
