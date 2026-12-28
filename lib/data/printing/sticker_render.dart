/// DRAWING THE STICKER: ONE PAINTER FOR THE SCREEN AND THE PRINTER
///
/// Everything is drawn in printer dots (8 per millimetre, 203 dpi) with the
/// app's own font (Inter, shipped inside the app). The editor's picture and
/// the printed label come from this same code, only scaled, so the owner's
/// preview is what every phone prints, whatever the phone.
///
/// Bars of a barcode and squares of a QR code are snapped to whole dots, so
/// what comes out of the printer scans.
///
/// The head has 8 dots a millimetre and no more, so small letters are only as
/// good as the choice of dots. Words are drawn finer than the head prints and
/// each dot decided from how much ink falls on it ([kInkShare]), so a thin
/// stroke keeps its width instead of dropping to one faint dot.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:barcode/barcode.dart';
import 'package:flutter/painting.dart';

import '../../domain/printing/sticker_layout.dart';
import '../../domain/printing/tspl.dart' show kDotsPerMm;

const String kStickerFont = 'Inter';

/// Dots per millimetre, as a double.
const double kDot = kDotsPerMm * 1.0;

/// How much of a dot a letter must cover for the dot to print. Less than half:
/// paper printed by heat comes out lighter than the picture.
const double kInkShare = 0.36;

/// Text this size (points) and smaller is drawn a little heavier, so its
/// strokes are two dots wide, not one.
const double kSmallTextPt = 9;

/// Which parts to paint: all (the screen), or words and the rest apart (the
/// printer, which decides their dots differently).
enum StickerInk { all, words, shapes }

/// Paints [layout] filled with [data] onto [canvas], whose units are printer
/// dots (scale the canvas first to draw it bigger or smaller). [logo] is the
/// shop's logo already decoded ([decodeStickerLogo]); without it a logo part
/// draws nothing. [codeFit]: how much the design was shrunk to this size, so a
/// code keeps the dots it had (see [codeRects]).
void paintSticker(
  Canvas canvas,
  StickerLayout layout,
  StickerData data, {
  ui.Image? logo,
  StickerInk ink = StickerInk.all,
  double codeFit = 1,
}) {
  final words = ink != StickerInk.shapes, shapes = ink != StickerInk.words;
  final black = Paint()..color = const Color(0xFF000000);
  for (final i in layout.drawn) {
    final r = Rect.fromLTWH(i.x * kDot, i.y * kDot, i.w * kDot, i.h * kDot);
    switch (i.kind) {
      case StickerKind.field:
      case StickerKind.text:
        if (words) _text(canvas, i, data.textOf(i), r);
      case StickerKind.barcode:
        if (shapes) {
          _code(canvas, Barcode.code128(), data.codeOf(i), r, black, codeFit);
        }
      case StickerKind.qr:
        if (shapes) {
          _code(
            canvas,
            Barcode.qrCode(),
            data.codeOf(i),
            r,
            black,
            codeFit,
            square: true,
          );
        }
      case StickerKind.line:
        if (shapes) _line(canvas, i, r, black);
      case StickerKind.box:
        if (shapes) _box(canvas, i, r, black);
      case StickerKind.logo:
        if (logo == null) break;
        // Words under a logo stay hidden by it.
        shapes
            ? _logo(canvas, i, logo, r)
            : canvas.drawRect(
                _logoRect(logo, r),
                Paint()..color = const Color(0xFFFFFFFF),
              );
    }
  }
}

/// The text laid out for item [i]: one line when it fits. Words longer than
/// the box go onto as many lines as the box has room for at the size asked
/// ([stickerLinesOf]), shrinking only when they still do not fit. A box with
/// room for one line keeps one. Nothing is ever cut off.
TextPainter stickerText(StickerItem i, String text) {
  final size = i.fontPt * kMmPerPt * kDot;
  final room = i.w * kDot;
  // A line break typed in the record is only a space here.
  final words = text.replaceAll(RegExp(r'\s*[\r\n]+\s*'), ' ');
  TextPainter make(double s, {bool wrap = false, String? only}) => TextPainter(
    text: TextSpan(
      text: only ?? words,
      style: TextStyle(
        fontFamily: kStickerFont,
        fontSize: s,
        // Lines whole dots apart, so each one's letters print alike.
        height: wrap
            ? (s * kStickerLineHeight).roundToDouble() / s
            : kStickerLineHeight,
        fontWeight: i.bold
            ? FontWeight.w700
            : i.fontPt <= kSmallTextPt
            ? FontWeight.w500
            : FontWeight.w400,
        color: const Color(0xFF000000),
      ),
    ),
    textAlign: !wrap
        ? TextAlign.left
        : switch (i.align) {
            StickerAlign.left => TextAlign.left,
            StickerAlign.center => TextAlign.center,
            StickerAlign.right => TextAlign.right,
          },
    textDirection: TextDirection.ltr,
    maxLines: wrap ? null : 1,
  )..layout(minWidth: wrap ? room : 0, maxWidth: wrap ? room : double.infinity);
  final tp = make(size);
  if (tp.width <= room || tp.width == 0) return tp;
  final one = size * room / tp.width * 0.99;
  final lines = stickerLinesOf(i);
  if (lines == 1) return make(one);
  // Half a dot over is rounding, not a line too many.
  final tall = i.h * kDot + 0.5;
  TextPainter? wrapped(double s) {
    final t = make(s, wrap: true);
    final fits = t.height <= tall && t.computeLineMetrics().length <= lines;
    return fits ? t : null;
  }

  // The longest word fits across the box, so none is broken in the middle.
  final longest = words
      .split(' ')
      .fold<double>(0, (w, word) => math.max(w, make(size, only: word).width));
  final most = longest <= room ? size : size * room / longest * 0.99;
  var best = wrapped(most);
  if (best != null && most > one) return best;
  best = null;
  var low = one, high = most;
  for (var n = 0; n < 8; n++) {
    final mid = (low + high) / 2;
    final t = wrapped(mid);
    if (t == null) {
      high = mid;
    } else {
      best = t;
      low = mid;
    }
  }
  return best ?? make(one);
}

void _text(Canvas c, StickerItem i, String text, Rect r) {
  if (text.isEmpty) return;
  final tp = stickerText(i, text);
  // Words on several lines are as wide as the box, so these are all the same
  // place and each line keeps its own side.
  final dx = switch (i.align) {
    StickerAlign.left => r.left,
    StickerAlign.center => r.left + (r.width - tp.width) / 2,
    StickerAlign.right => r.right - tp.width,
  };
  // The foot of the letters on a whole dot: flat strokes print clean.
  final foot = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
  final dy = (r.top + (r.height - tp.height) / 2 + foot).roundToDouble() - foot;
  tp.paint(c, Offset(dx, dy));
}

/// The bars or squares of a code, each on whole dots, centred in [r].
///
/// [fit]: [r] is the design's box shrunk this much for the printer's sticker.
/// Whole dots a bar are kept when that is within a tenth of the shrunk size (a
/// 30 mm design on a 28 mm sticker), so every bar is as wide as it should be;
/// the code is then a hair wider than its box. Shrunk more than that, the bars
/// take their nearest dots.
List<Rect> codeRects(
  Barcode bc,
  String data,
  Rect r, {
  required bool square,
  double fit = 1,
}) {
  if (data.isEmpty) return const [];
  const big = 10000.0;
  final List<BarcodeElement> els;
  try {
    els = bc
        .make(data, width: big, height: square ? big : 1)
        .where((e) => e is BarcodeBar && e.black)
        .toList();
  } catch (_) {
    return const [];
  }
  if (els.isEmpty) return const [];
  var unit = big;
  for (final e in els) {
    if (e.width > 0 && e.width < unit) unit = e.width;
  }
  final modules = (big / unit).round();
  final rowsUnit = square ? unit : big;
  final rows = square ? (big / rowsUnit).round() : 1;
  final avail = square ? (r.width < r.height ? r.width : r.height) : r.width;
  // A part's size in dots has rounding dust in it: 8.0 must not floor to 7.
  final designed = (avail / fit / modules + 1e-6).floorToDouble().clamp(
    1.0,
    64.0,
  );
  final shrunk = designed * fit;
  final whole = shrunk.roundToDouble().clamp(1.0, 64.0);
  final dot = (whole - shrunk).abs() <= shrunk * 0.1 ? whole : shrunk;
  final w = modules * dot;
  final left = (r.left + (r.width - w) / 2).roundToDouble();
  final top = square
      ? (r.top + (r.height - rows * dot) / 2).roundToDouble()
      : r.top.roundToDouble();
  final height = square ? 0.0 : r.height.roundToDouble();
  double at(double from, double size, double unit) =>
      (from + (size / unit).round() * dot).roundToDouble();
  return [
    for (final e in els)
      Rect.fromLTRB(
        at(left, e.left, unit),
        square ? at(top, e.top, rowsUnit) : top,
        at(left, e.left + e.width, unit),
        square ? at(top, e.top + e.height, rowsUnit) : top + height,
      ),
  ];
}

void _code(
  Canvas c,
  Barcode bc,
  String data,
  Rect r,
  Paint p,
  double fit, {
  bool square = false,
}) {
  for (final rect in codeRects(bc, data, r, square: square, fit: fit)) {
    c.drawRect(rect, p);
  }
}

void _line(Canvas c, StickerItem i, Rect r, Paint p) {
  final t = (i.thickMm * kDot).clamp(1.0, 40.0);
  final across = i.across;
  final from = across
      ? Offset(r.left, r.center.dy)
      : Offset(r.center.dx, r.top);
  final to = across
      ? Offset(r.right, r.center.dy)
      : Offset(r.center.dx, r.bottom);
  final len = across ? r.width : r.height;
  if (!i.dashed) {
    c.drawRect(
      across
          ? Rect.fromLTWH(r.left, r.center.dy - t / 2, len, t)
          : Rect.fromLTWH(r.center.dx - t / 2, r.top, t, len),
      p,
    );
    return;
  }
  final dash = 2 * kDot, gap = 1.2 * kDot;
  for (var d = 0.0; d < len; d += dash + gap) {
    final e = (d + dash).clamp(0.0, len);
    final a = Offset.lerp(from, to, d / len)!;
    final b = Offset.lerp(from, to, e / len)!;
    c.drawRect(
      across
          ? Rect.fromLTRB(a.dx, a.dy - t / 2, b.dx, a.dy + t / 2)
          : Rect.fromLTRB(a.dx - t / 2, a.dy, a.dx + t / 2, b.dy),
      p,
    );
  }
}

void _box(Canvas c, StickerItem i, Rect r, Paint p) {
  final t = (i.thickMm * kDot).clamp(1.0, 40.0);
  final s = Paint()
    ..color = p.color
    ..style = PaintingStyle.stroke
    ..strokeWidth = t;
  c.drawRRect(RRect.fromRectAndRadius(r.deflate(t / 2), Radius.circular(t)), s);
}

/// The shop's logo as a picture the sticker can draw; null when there is
/// none or it cannot be read.
Future<ui.Image?> decodeStickerLogo(Uint8List? bytes) async {
  if (bytes == null || bytes.isEmpty) return null;
  try {
    final codec = await ui.instantiateImageCodec(bytes);
    return (await codec.getNextFrame()).image;
  } catch (_) {
    return null;
  }
}

Rect _logoRect(ui.Image img, Rect r) {
  final s = math.min(r.width / img.width, r.height / img.height);
  return Rect.fromCenter(
    center: r.center,
    width: img.width * s,
    height: img.height * s,
  );
}

/// The logo fitted inside its box (never stretched), in greys the printer
/// turns into black and white dots: lighter or darker as chosen, and white
/// on black when [StickerItem.invert].
void _logo(Canvas c, StickerItem i, ui.Image img, Rect r) {
  final iw = img.width.toDouble(), ih = img.height.toDouble();
  if (iw <= 0 || ih <= 0) return;
  final dst = _logoRect(img, r);
  // A see-through logo sits on white, so its clear parts print as paper.
  c.drawRect(dst, Paint()..color = const Color(0xFFFFFFFF));
  final shift = i.shade * 60.0;
  final sign = i.invert ? -1.0 : 1.0;
  final base = i.invert ? 255.0 : 0.0;
  // Grey = weighted mix of red, green and blue, moved lighter or darker,
  // turned over for white on black.
  final m = <double>[
    for (var row = 0; row < 3; row++) ...[
      0.299 * sign,
      0.587 * sign,
      0.114 * sign,
      0,
      base - shift * sign,
    ],
    0,
    0,
    0,
    1,
    0,
  ];
  if (i.invert) c.drawRect(dst, Paint()..color = const Color(0xFF000000));
  c.saveLayer(dst, Paint()..colorFilter = ColorFilter.matrix(m));
  if (i.invert) c.drawRect(dst, Paint()..color = const Color(0xFFFFFFFF));
  c.drawImageRect(
    img,
    Rect.fromLTWH(0, 0, iw, ih),
    dst,
    Paint()..filterQuality = FilterQuality.medium,
  );
  c.restore();
}

/// The sticker as printer dots, one bit each, rows top to bottom; a row is
/// [widthBytes] bytes, most significant bit leftmost, 1 = black.
class StickerBitmap {
  const StickerBitmap(this.widthDots, this.heightDots, this.bits);

  final int widthDots;
  final int heightDots;
  final Uint8List bits;

  int get widthBytes => (widthDots + 7) ~/ 8;

  bool isBlack(int x, int y) =>
      bits[y * widthBytes + (x >> 3)] & (0x80 >> (x & 7)) != 0;
}

/// Draws the sticker at printer size and turns it into black and white dots.
///
/// [fitHeightMm]: the height the printer can really print (a PSF-20 measures
/// its stickers, e.g. 28 mm on a 30 mm roll). A taller design is shrunk evenly
/// to that height and centred across, as the printer maker's app does, so
/// nothing runs over the gap onto the next sticker.
///
/// [fitWidthMm]: the width of the sticker on the roll (a NIIMBOT B1 reads it
/// off the roll's chip). A wider design is shrunk evenly to it, the same way.
///
/// [headMm]: the print head's width (a 58 mm ESC/POS printer prints 48 mm).
/// A wider design is shrunk evenly to it and the picture is made that wide,
/// so nothing past the head's edge is lost (owner, 28 Dec 2026: a 50 x 30
/// sticker lost its right side with room to spare on the left).
/// [keepHeight]: the picture keeps the design's full height, the shrunk
/// design in its middle, for a printer that goes by the picture's height to
/// find the next sticker (the Seznik Josh).
Future<StickerBitmap> renderSticker(
  StickerLayout layout,
  StickerData data, {
  double? fitHeightMm,
  double? fitWidthMm,
  double? headMm,
  bool keepHeight = false,
}) async {
  final narrow = headMm != null && headMm > 0 && headMm < layout.widthMm;
  final double canvasMm = narrow ? headMm! : layout.widthMm;
  final w = (canvasMm * kDot).round();
  var fit = 1.0;
  if (fitHeightMm != null && fitHeightMm > 0 && fitHeightMm < layout.heightMm) {
    fit = fitHeightMm / layout.heightMm;
  }
  if (fitWidthMm != null &&
      fitWidthMm > 0 &&
      fitWidthMm / layout.widthMm < fit) {
    fit = fitWidthMm / layout.widthMm;
  }
  if (narrow && canvasMm / layout.widthMm < fit) {
    fit = canvasMm / layout.widthMm;
  }
  final fullH = (layout.heightMm * kDot).round();
  final h = keepHeight ? fullH : (layout.heightMm * fit * kDot).round();
  final topMm = keepHeight ? layout.heightMm * (1 - fit) / 2 : 0.0;
  // The design at the size it prints, centred across; the parts are worked
  // out in whole dots from there, never drawn big and then shrunk.
  final shown = fit < 1 || narrow
      ? _shrunk(layout, fit, widthMm: canvasMm, topMm: topMm)
      : layout;
  final logo = layout.drawn.any((i) => i.isLogo)
      ? await decodeStickerLogo(data.logo)
      : null;
  Future<Uint8List> draw(StickerInk ink, int fine) async {
    final size = Rect.fromLTWH(0, 0, w * fine * 1.0, h * fine * 1.0);
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec)
      ..drawRect(size, Paint()..color = const Color(0xFFFFFFFF))
      ..clipRect(size)
      ..scale(fine * 1.0);
    paintSticker(canvas, shown, data, logo: logo, ink: ink, codeFit: fit);
    final picture = rec.endRecording();
    final image = await picture.toImage(w * fine, h * fine);
    picture.dispose();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  final wb = (w + 7) ~/ 8;
  final bits = Uint8List(wb * h);
  try {
    final shapes = await draw(StickerInk.shapes, 1);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final o = (y * w + x) * 4;
        // Luminance, weighted; anything darker than mid-grey prints.
        final lum = shapes[o] * 299 + shapes[o + 1] * 587 + shapes[o + 2] * 114;
        if (lum < 128000) bits[y * wb + (x >> 3)] |= 0x80 >> (x & 7);
      }
    }
    // Words are black on white, so one colour tells how much ink there is. A
    // very big sticker is drawn less fine, to spare the phone's memory.
    final fine = w * h <= 400000 ? 4 : 2;
    final words = await draw(StickerInk.words, fine);
    final row = w * fine * 4;
    final enough = kInkShare * 255 * fine * fine;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        var ink = 0;
        for (var v = 0; v < fine; v++) {
          var o = (y * fine + v) * row + x * fine * 4;
          for (var u = 0; u < fine; u++, o += 4) {
            ink += 255 - words[o];
          }
        }
        if (ink >= enough) bits[y * wb + (x >> 3)] |= 0x80 >> (x & 7);
      }
    }
  } finally {
    logo?.dispose();
  }
  return StickerBitmap(w, h, bits);
}

/// [layout] with every part shrunk evenly by [fit], centred across the same
/// width; the height is the printer's.
StickerLayout _shrunk(
  StickerLayout layout,
  double fit, {
  double? widthMm,
  double topMm = 0,
}) {
  final across = widthMm ?? layout.widthMm;
  final left = (across - layout.widthMm * fit) / 2;
  return layout.copyWith(
    widthMm: across,
    heightMm: layout.heightMm * fit + topMm * 2,
    items: [
      for (final i in layout.items)
        i.copyWith(
          x: left + i.x * fit,
          y: topMm + i.y * fit,
          w: i.w * fit,
          h: i.h * fit,
          fontPt: i.fontPt * fit,
          thickMm: i.thickMm * fit,
        ),
    ],
  );
}
