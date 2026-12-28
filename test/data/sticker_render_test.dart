import 'package:fm_shop/data/printing/bluetooth_label_printer.dart';

import 'dart:io';

import 'package:barcode/barcode.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/printing/sticker_render.dart';
import 'package:fm_shop/domain/printing/sticker_commands.dart';
import 'package:fm_shop/domain/printing/sticker_layout.dart';

Future<void> _loadInter() async {
  final loader = FontLoader(kStickerFont);
  for (final w in ['Regular', 'Medium', 'Bold']) {
    final bytes = File('assets/fonts/Inter-$w.otf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the sticker is drawn at printer size, in black and white', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await _loadInter();
      final layout = StickerLayout.standard(40, 30).added(
        const StickerItem(
          id: 'qr',
          kind: StickerKind.qr,
          x: 28,
          y: 9,
          w: 10,
          h: 10,
        ),
      );
      final bmp = await renderSticker(layout, StickerData.sample);
      expect(bmp.widthDots, 320);
      expect(bmp.heightDots, 240);
      final black = bmp.bits.fold<int>(
        0,
        (n, b) => n + b.toRadixString(2).replaceAll('0', '').length,
      );
      expect(black, greaterThan(2000));
      expect(black, lessThan(320 * 240 ~/ 2));

      // A roll narrower than the design (NIIMBOT says 30 mm): shrunk evenly,
      // so the height comes down with it; the width stays for centring.
      final fitted = await renderSticker(
        layout,
        StickerData.sample,
        fitWidthMm: 30,
      );
      expect(fitted.widthDots, 320);
      expect(fitted.heightDots, 180);

      final out = Platform.environment['STICKER_PBM'];
      if (out != null) {
        // A picture to look at: plain PBM (1 = black, like ours).
        final rows = StringBuffer('P1\n${bmp.widthDots} ${bmp.heightDots}\n');
        for (var y = 0; y < bmp.heightDots; y++) {
          for (var x = 0; x < bmp.widthDots; x++) {
            rows.write(bmp.isBlack(x, y) ? '1' : '0');
          }
          rows.write('\n');
        }
        File(out).writeAsStringSync(rows.toString());
      }
    });
  });

  testWidgets('a 50 mm design is shrunk to the 48 mm head, nothing cut', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await _loadInter();
      // A box around the whole sticker: its right side must be printed.
      final layout = StickerLayout(
        widthMm: 50,
        heightMm: 30,
        items: const [
          StickerItem(
            id: 'box',
            kind: StickerKind.box,
            x: 0,
            y: 0,
            w: 50,
            h: 30,
          ),
        ],
      );
      // The Seznik keeps the design's full height: it finds the next
      // sticker by it.
      final josh = await renderSticker(
        layout,
        StickerData.sample,
        headMm: 48,
        keepHeight: true,
      );
      expect(josh.widthDots, 384);
      expect(josh.heightDots, 240);
      bool anyBlackIn(StickerBitmap b, int from, int to) {
        for (var x = from; x <= to; x++) {
          for (var y = 0; y < b.heightDots; y++) {
            if (b.isBlack(x, y)) return true;
          }
        }
        return false;
      }

      // The box's left and right sides are both on the picture.
      expect(anyBlackIn(josh, 0, 5), isTrue);
      expect(anyBlackIn(josh, 378, 383), isTrue);

      // The PSF-20 measures its stickers: shrunk evenly, height too.
      final psf = await renderSticker(layout, StickerData.sample, headMm: 48);
      expect(psf.widthDots, 384);
      expect(psf.heightDots, 230);
      expect(anyBlackIn(psf, 378, 383), isTrue);

      // A design that fits the head is left as it is.
      final small = await renderSticker(
        StickerLayout.standard(40, 30),
        StickerData.sample,
        headMm: 48,
        keepHeight: true,
      );
      expect(small.widthDots, 320);
      expect(small.heightDots, 240);
    });
  });

  test('the barcode is on whole dots and fills its box', () {
    final rects = codeRects(
      Barcode.code128(),
      '100245',
      const Rect.fromLTWH(12, 80, 296, 90),
      square: false,
    );
    expect(rects, isNotEmpty);
    for (final r in rects) {
      expect(r.left, r.left.roundToDouble());
      expect(r.width, r.width.roundToDouble());
      expect(r.width, greaterThanOrEqualTo(1));
    }
    expect(rects.last.right, lessThanOrEqualTo(308));
  });

  test('ESC/POS: full-width rows in bands of 24, then the gap is fed', () {
    final bits = Uint8List(40 * 30)..fillRange(0, 40 * 30, 0xFF);
    final b = escposSticker(
      bits: bits,
      widthBytes: 40,
      heightDots: 30,
      feedDots: 16,
    );
    expect(b.sublist(0, 2), [0x1B, 0x40]);
    expect(b.sublist(2, 10), [0x1D, 0x76, 0x30, 0, 48, 0, 24, 0]);
    // 40 mm centred on the 48 mm head: 4 blank bytes each side.
    expect(b.sublist(10, 14), [0, 0, 0, 0]);
    expect(b[14], 0xFF);
    expect(b.sublist(54, 58), [0, 0, 0, 0]);
    final second = 2 + 8 + 48 * 24;
    expect(b.sublist(second, second + 8), [0x1D, 0x76, 0x30, 0, 48, 0, 6, 0]);
    expect(b.sublist(b.length - 3), [0x1B, 0x4A, 16]);
    expect(b.length, 2 + 8 + 48 * 24 + 8 + 48 * 6 + 3);
  });

  test('ESC/POS PSF20: the maker app\'s stream, byte for byte', () {
    final b = escposSticker(
      bits: Uint8List(40 * 224),
      widthBytes: 40,
      heightDots: 224,
      psf: true,
    );
    expect(b.sublist(0, 12), kPsfHeader);
    expect(b.sublist(12, 20), [0x1D, 0x76, 0x30, 0, 48, 0, 224, 0]);
    expect(b.length, 12 + 8 + 224 * 48 + 2);
    expect(b.sublist(b.length - 2), [0x1B, 0x69]);
    expect(isPsfLabelPrinter('PSF-20-951c35'), isTrue);
    expect(isPsfLabelPrinter('MPT-II'), isFalse);
  });

  test('Seznik Josh: messages are byte for byte its own app\'s', () {
    expect(seznikMessage(0x28), [0x1F, 0x28, 0x00, 0xD7]);
    expect(seznikMessage(0x43, [0x0E]), [0x1F, 0x43, 1, 0x0E, 0xAD]);
    expect(seznikMessage(0x44, [1]), [0x1F, 0x44, 1, 1, 0xB9]);
    expect(seznikMessage(0x42, [2]), [0x1F, 0x42, 1, 2, 0xBA]);
    expect(seznikMessage(0x27, [48]), [0x1F, 0x27, 1, 0x30, 0xA7]);
    expect(seznikMessage(0x26, [120]), [0x1F, 0x26, 1, 0x78, 0x60]);
    // Seznik's own 30 mm label: its height does not fit in one small byte.
    expect(seznikMessage(0x26, seznikNumber(240)), [
      0x1F, 0x26, 2, 0xC0, 0xF0, 0x27, //
    ]);
    expect(seznikMessage(0x45, seznikNumber(300)), [
      0x1F, 0x45, 2, 0xC1, 0x2C, 0xCB, //
    ]);
    expect(seznikNumber(191), [191]);
    expect(seznikNumber(192), [0xC0, 192]);
  });

  test('Seznik Josh: every sticker has its settings, picture and end', () {
    final b = escposSticker(
      bits: Uint8List(48),
      widthBytes: 48,
      heightDots: 1,
      copies: 2,
      seznik: true,
    );
    const one = 2 + 31 + 8 + 48 + 4;
    expect(b.length, one * 2);
    expect(b.sublist(2, 33), seznikStart(1));
    expect(b.sublist(one - 4, one), seznikEnd());
    expect(b.sublist(one * 2 - 4), seznikEnd());
    expect(isSeznikPrinter('LD0801-Y607526831'), isTrue);
    expect(isSeznikPrinter('PSF-20-951c35'), isFalse);
  });

  test('Seznik Josh: a narrow design prints 2 mm right of the middle', () {
    final bits = Uint8List.fromList([for (var i = 0; i < 40; i++) i + 1]);
    final b = escposSticker(
      bits: bits,
      widthBytes: 40,
      heightDots: 1,
      seznik: true,
      leftDots: kSeznikLeftDots,
    );
    // 4 bytes either side in the middle, then 2 mm right.
    const row = 2 + 31 + 8;
    expect(b.sublist(row, row + 48), [
      ...List.filled(6, 0),
      for (var i = 0; i < 40; i++) i + 1,
      0,
      0,
    ]);
  });

  // The shop (28 Dec): a 50 x 30 sticker lost its right side, with room to
  // spare on the left. A picture as wide as the head is never moved off it.
  test('Seznik Josh: a picture as wide as the head is not moved off it', () {
    final bits = Uint8List.fromList([for (var i = 0; i < 48; i++) i + 1]);
    final b = escposSticker(
      bits: bits,
      widthBytes: 48,
      heightDots: 1,
      seznik: true,
      leftDots: kSeznikLeftDots,
    );
    const row = 2 + 31 + 8;
    expect(b.sublist(row, row + 48), [for (var i = 0; i < 48; i++) i + 1]);
  });

  test('Seznik Josh: the picture prints 1 mm up, at its full height', () {
    final bits = Uint8List.fromList([
      for (var y = 1; y <= 10; y++) ...List.filled(48, y),
    ]);
    final b = escposSticker(
      bits: bits,
      widthBytes: 48,
      heightDots: 10,
      seznik: true,
      upDots: kSeznikUpDots,
    );
    const at = 2 + 31 + 8;
    expect(
      [for (var y = 0; y < 10; y++) b[at + y * 48]],
      [
        9, 10, 0, 0, 0, 0, 0, 0, 0, 0, //
      ],
    );
    expect(b.length, at + 10 * 48 + 4);
  });

  test('ESC/POS: gap 0 sends nothing after the picture (no GS FF)', () {
    final b = escposSticker(bits: Uint8List(40), widthBytes: 40, heightDots: 1);
    expect(b.length, 2 + 8 + 48);
  });

  test('ESC/POS: a sticker wider than the head keeps its middle', () {
    final bits = Uint8List(58);
    for (var i = 0; i < 58; i++) {
      bits[i] = i;
    }
    final b = escposSticker(bits: bits, widthBytes: 58, heightDots: 1);
    expect(b.sublist(2, 10), [0x1D, 0x76, 0x30, 0, 48, 0, 1, 0]);
    // 5 bytes cut off each side.
    expect(b.sublist(10, 12), [5, 6]);
    expect(b[10 + 47], 52);
  });

  test('TSPL: size, picture with black as 0, print', () {
    final bits = Uint8List.fromList([0xFF, 0x00]);
    final b = tsplSticker(
      bits: bits,
      widthBytes: 1,
      heightDots: 2,
      widthMm: 40,
      heightMm: 30,
      copies: 2,
    );
    final text = String.fromCharCodes(b);
    expect(text, startsWith('SIZE 40 mm,30 mm\r\n'));
    expect(text, contains('BITMAP 0,0,1,2,0,'));
    expect(text, endsWith('PRINT 1,2\r\n'));
    final at = text.indexOf('BITMAP 0,0,1,2,0,') + 'BITMAP 0,0,1,2,0,'.length;
    expect(b.sublist(at, at + 2), [0x00, 0xFF]);
  });

  test('a layout survives saving and reading back', () {
    final l = StickerLayout.standard().added(
      const StickerItem(
        id: 'x',
        kind: StickerKind.line,
        x: 1,
        y: 20,
        w: 38,
        h: 1,
        dashed: true,
      ),
    );
    final back = StickerLayout.decode(l.encode())!;
    expect(back.encode(), l.encode());
    expect(back.byId('x')!.dashed, isTrue);
    expect(StickerLayout.decode('nonsense'), isNull);
  });

  test('prices use Indian grouping', () {
    expect(StickerData.amount(18500), '18,500');
    expect(StickerData.amount(185000), '1,85,000');
    expect(StickerData.amount(999), '999');
  });

  test('PSF-20: picture as tall as the printer measured, else 2 mm less', () {
    expect(printableHeightMm('PSF-20-951c35', 30, 28), 28);
    expect(printableHeightMm('PSF-20-951c35', 30, null), 28);
    expect(printableHeightMm('MPT-II', 30, 28), 30);
  });

  test('a code on a slightly shorter sticker keeps even, whole-dot bars', () {
    // A 30 mm design on the PSF-20's 28 mm.
    const fit = 28 / 30;
    for (final square in [false, true]) {
      final rects = codeRects(
        square ? Barcode.qrCode() : Barcode.code128(),
        '100245',
        const Rect.fromLTWH(20, 20, 80 * fit * 3, 80 * fit),
        square: square,
        fit: fit,
      );
      final unit = rects.map((r) => r.width).reduce((a, b) => a < b ? a : b);
      for (final r in rects) {
        expect(r.left, r.left.roundToDouble());
        expect(r.width % unit, 0, reason: 'bars are whole multiples');
      }
    }
  });

  testWidgets('small writing prints in strokes of two dots, not one', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await _loadInter();
      // Capital I's: nothing but upright strokes, at different places
      // between the printer's dots.
      for (final x in [2.0, 2.03, 2.06, 2.09]) {
        final bmp = await renderSticker(
          StickerLayout(
            widthMm: 40,
            heightMm: 10,
            items: [
              StickerItem(
                id: 'a',
                kind: StickerKind.text,
                text: 'I I I I',
                x: x,
                y: 2,
                w: 36,
                h: 5,
                fontPt: 7,
              ),
            ],
          ),
          StickerData.sample,
        );
        // The row through the middle of the letters.
        final rows = [
          for (var y = 0; y < bmp.heightDots; y++)
            if ([for (var x = 0; x < bmp.widthDots; x++) bmp.isBlack(x, y)]
                .contains(true))
              y,
        ];
        final mid = rows[rows.length ~/ 2];
        final runs = <int>[];
        var run = 0;
        for (var x = 0; x < bmp.widthDots; x++) {
          if (bmp.isBlack(x, mid)) {
            run++;
          } else if (run > 0) {
            runs.add(run);
            run = 0;
          }
        }
        expect(runs, hasLength(4));
        expect(runs.every((r) => r >= 2), isTrue, reason: '$x: $runs');
      }
    });
  });

  testWidgets('long writing goes onto more lines when its box has room', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await _loadInter();
      const long =
          'Screen broken, not charging, battery drains fast, speaker low';
      // How many rows of letters print, and how tall the first one is.
      Future<(int, int)> rows(double h, String text, {double? fit}) async {
        final bmp = await renderSticker(
          StickerLayout(
            widthMm: 48,
            heightMm: 28,
            items: [
              StickerItem(
                id: 'a',
                kind: StickerKind.field,
                field: StickerField.problem,
                x: 1.5,
                y: 2,
                w: 45,
                h: h,
                fontPt: 8,
              ),
            ],
          ),
          StickerData(number: 1, problem: text),
          fitHeightMm: fit,
        );
        bool ink(int y) =>
            [for (var x = 0; x < bmp.widthDots; x++) bmp.isBlack(x, y)]
                .contains(true);
        // Nothing outside its box.
        final f = (fit ?? 28) / 28;
        for (var y = 0; y < bmp.heightDots; y++) {
          if (y < 2 * f * 8 - 1 || y > (2 + h) * f * 8 + 1) {
            expect(ink(y), isFalse, reason: 'row $y');
          }
        }
        final sizes = <int>[];
        var run = 0;
        for (var y = 0; y < bmp.heightDots; y++) {
          if (ink(y)) {
            run++;
          } else if (run > 0) {
            sizes.add(run);
            run = 0;
          }
        }
        // The dot of an i is never a row of its own here: capitals and tall
        // letters are beside it.
        return (sizes.length, sizes.first);
      }

      final short = await rows(7, 'Screen broken');
      expect(short.$1, 1);
      final two = await rows(7, long);
      expect(two.$1, 2);
      // As big as a short one, not shrunk to squeeze on one line.
      expect(two.$2, greaterThanOrEqualTo(short.$2));
      expect((await rows(7, long, fit: 26)).$1, 2);
      // No room for another line: still one, as before.
      expect((await rows(3.6, long)).$1, 1);
      // One long word is never cut in the middle.
      expect((await rows(7, 'W' * 60)).$1, 1);
      // A line break typed in the record does not lose what follows it.
      expect((await rows(7, 'Screen\nbroken')).$2, short.$2);
    });
  });
}
