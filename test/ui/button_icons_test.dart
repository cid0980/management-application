import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:solar_icons/solar_icons.dart';

/// Owner, 2026-12-30: "don't leave buttons without icons".
void main() {
  for (final (lang, change) in [('en', 'Change'), ('ta', null), ('hi', null)]) {
    testWidgets('$lang: a button of words alone gets its icon', (t) async {
      late AppLocalizations l;
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l = AppLocalizations.of(context);
              return Column(
                children: [
                  OutlinedButton(onPressed: () {}, child: Text(l.change)),
                  FilledButton(
                    onPressed: () {},
                    child: Text(l.outsideLabourPayOne('₹1,250')),
                  ),
                  // Its own icon stays the only one.
                  FilledButton.icon(
                    onPressed: () {},
                    icon: const Icon(SolarIconsOutline.phone),
                    label: Text(l.save),
                  ),
                  // An answer to pick, not a word of ours.
                  TextButton(onPressed: () {}, child: const Text('Zz')),
                ],
              );
            },
          ),
        ),
      );
      if (change != null) expect(l.change, change);
      expect(find.byIcon(SolarIconsOutline.pen), findsOneWidget);
      expect(find.byIcon(SolarIconsOutline.handMoney), findsOneWidget);
      expect(find.byType(Icon), findsNWidgets(3));
    });
  }

  test('every word a button of words alone says is in the icon table', () {
    final table = File('lib/ui/theme/button_icons.dart').readAsStringSync();
    // Not buttons of words: the keys' own faces, and what is said while busy.
    const not = {'billsKeysNumbers', 'billsKeysLetters', 'cannotReachTrying'};
    final button = RegExp(
      r'(?<![\w.])(FilledButton|OutlinedButton|TextButton)\(',
    );
    final missing = <String>[];
    for (final f in Directory('lib/ui').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final s = f.readAsStringSync();
      for (final m in button.allMatches(s)) {
        var i = m.end;
        for (var deep = 1; deep > 0 && i < s.length; i++) {
          if (s[i] == '(') deep++;
          if (s[i] == ')') deep--;
        }
        final body = s.substring(m.start, i);
        final at = body.lastIndexOf('child: Text(');
        if (at < 0) continue;
        for (final k in RegExp(
          r'l10n\s*\.(\w+)',
        ).allMatches(body.substring(at))) {
          final key = k.group(1)!;
          if (not.contains(key) || key.startsWith('busy')) continue;
          if (!RegExp('l\\.$key\\b').hasMatch(table)) {
            missing.add('$key (${f.path})');
          }
        }
      }
    }
    expect(missing, isEmpty);
  });
}
