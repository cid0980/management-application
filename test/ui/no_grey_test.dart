import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';

/// Red, green and blue close together, and neither near black nor near white.
bool isGrey(int argb) {
  final parts = [(argb >> 16) & 0xFF, (argb >> 8) & 0xFF, argb & 0xFF];
  final hi = parts.reduce((a, b) => a > b ? a : b);
  final lo = parts.reduce((a, b) => a < b ? a : b);
  return hi - lo <= 12 && hi > 0x24 && hi < 0xFC;
}

/// No grey anywhere in the app (owner, 30 Dec 2026): black, or a green from
/// `GreenWhite`. Shadows and the dim behind a sheet are see-through black.
void main() {
  test('no page names a grey', () {
    final colour = RegExp(r'0xFF([0-9A-Fa-f]{6})\b');
    final named = RegExp(
      r'\bColors\.(grey|blueGrey|white(12|24|30|38|54|60|70))\b',
    );
    final found = <String>[];
    for (final e in Directory('lib/ui').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      for (final (i, line) in e.readAsLinesSync().indexed) {
        final at = line.trimLeft();
        // The dot showing a silver or a grey phone's own colour.
        if (at.startsWith('//') ||
            RegExp("^'(silver|gr[ea]y)':").hasMatch(at)) {
          continue;
        }
        if (named.hasMatch(line) ||
            colour
                .allMatches(line)
                .any((m) => isGrey(int.parse(m[1]!, radix: 16)))) {
          found.add('${e.path}:${i + 1} $at');
        }
      }
    }
    expect(found, isEmpty);
  });

  // Owner, 30 Dec 2026: white with a green line, never a pale green box.
  test('no page names a pale green', () {
    final colour = RegExp(r'0xFF([0-9A-Fa-f]{6})\b');
    bool pale(int v) {
      final r = (v >> 16) & 0xFF, g = (v >> 8) & 0xFF, b = v & 0xFF;
      return g - r >= 6 && g - b >= 6 && r >= 0xCE && b >= 0xCE;
    }

    final found = <String>[];
    for (final e in Directory('lib/ui').listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      for (final (i, line) in e.readAsLinesSync().indexed) {
        if (line.trimLeft().startsWith('//')) continue;
        if (colour
            .allMatches(line)
            .any((m) => pale(int.parse(m[1]!, radix: 16)))) {
          found.add('${e.path}:${i + 1} ${line.trim()}');
        }
      }
    }
    expect(found, isEmpty);
  });

  test("the theme's own shades are not grey", () {
    final t = AppTheme.light();
    final s = t.colorScheme;
    final all = {
      'surfaceDim': s.surfaceDim,
      'surfaceBright': s.surfaceBright,
      'surfaceContainerLowest': s.surfaceContainerLowest,
      'surfaceContainerLow': s.surfaceContainerLow,
      'surfaceContainer': s.surfaceContainer,
      'surfaceContainerHigh': s.surfaceContainerHigh,
      'surfaceContainerHighest': s.surfaceContainerHighest,
      'onSurfaceVariant': s.onSurfaceVariant,
      'outline': s.outline,
      'outlineVariant': s.outlineVariant,
      'disabled': t.disabledColor,
      'hint': t.hintColor,
    };
    for (final MapEntry(:key, :value) in all.entries) {
      expect(isGrey(value.toARGB32()), isFalse, reason: '$key $value');
    }
  });
}
