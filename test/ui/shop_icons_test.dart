import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Our own icons (assets/fonts/ShopIcons.ttf) must stand in the middle of
/// their square. The scan icon stood to the left on every button because the
/// margin written in the font was not the drawing's own (owner, 30 Dec 2026).
void main() {
  test('every icon of ours is centred', () {
    final d = ByteData.sublistView(
      File('assets/fonts/ShopIcons.ttf').readAsBytesSync(),
    );
    final at = <String, int>{
      for (var i = 0; i < d.getUint16(4); i++)
        String.fromCharCodes([
          for (var b = 0; b < 4; b++) d.getUint8(12 + i * 16 + b),
        ]): d.getUint32(
          12 + i * 16 + 8,
        ),
    };
    final long = d.getInt16(at['head']! + 50) == 1;
    final wide = d.getUint16(at['hhea']! + 34);
    int place(int g) => long
        ? d.getUint32(at['loca']! + g * 4)
        : d.getUint16(at['loca']! + g * 2) * 2;
    final all = d.getUint16(at['maxp']! + 4);
    var seen = 0;
    for (var g = 0; g < all; g++) {
      if (place(g) == place(g + 1)) continue; // Nothing drawn.
      final glyph = at['glyf']! + place(g);
      final xMin = d.getInt16(glyph + 2), xMax = d.getInt16(glyph + 6);
      // The last width stands for every icon after it.
      final hmtx = at['hmtx']!;
      final advance = d.getUint16(hmtx + (g < wide ? g : wide - 1) * 4);
      final margin = d.getInt16(
        g < wide ? hmtx + g * 4 + 2 : hmtx + wide * 4 + (g - wide) * 2,
      );
      expect(margin, xMin, reason: 'icon $g is drawn off its place');
      expect((xMin + xMax) / 2, closeTo(advance / 2, 5), reason: 'icon $g');
      seen++;
    }
    expect(seen, greaterThanOrEqualTo(2));
  });
}
