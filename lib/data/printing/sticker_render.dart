/// DRAWING THE STICKER: ONE PAINTER FOR THE SCREEN AND THE PRINTER
///
/// Everything is drawn in printer dots (8 per millimetre, 203 dpi) with the
/// app's own font (Inter, shipped inside the app). The editor's picture and
/// the printed label come from this same code, only scaled, so the owner's
/// preview is what every phone prints, whatever the phone.
///
/// Bars of a barcode and squares of a QR code are snapped to whole dots, so
/// what comes out of the printer scans.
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

/// Paints [layout] filled with [data] onto [canvas], whose units are printer
/// dots (scale the canvas first to draw it bigger or smaller). [logo] is the
/// shop's logo already decoded ([decodeStickerLogo]); without it a logo part
/// draws nothing.
void paintSticker(
  Canvas canvas,
  StickerLayout layout,
  StickerData data, {
  ui.Image? logo,
}) {
  final black = Paint()..color = const Color(0xFF000000);
  for (final i in layout.drawn) {
    final r = Rect.fromLTWH(i.x * kDot, i.y * kDot, i.w * kDot, i.h * kDot);
    switch (i.kind) {
      case StickerKind.field:
      case StickerKind.text:
        _text(canvas, i, data.textOf(i), r);
      case StickerKind.barcode:
        _code(canvas, Barcode.code128(), data.codeOf(i), r, black, false);
      case StickerKind.qr:
        _code(canvas, Barcode.qrCode(), data.codeOf(i), r, black, true);
      case StickerKind.line:
        _line(canvas, i, r, black);
      case StickerKind.box:
        _box(canvas, i, r, black);
      case StickerKind.logo:
        if (logo != null) _logo(canvas, i, logo, r);
    }
  }
}

/// The text laid out for item [i]: one line, shrunk to fit its box when the
/// words are longer than the box (a long phone name never runs off).
TextPainter stickerText(StickerItem i, String text) {
  final size = i.fontPt * kMmPerPt * kDot;
  TextPainter make(double s) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: kStickerFont,
        fontSize: s,
        height: 1.15,
        fontWeight: i.bold ? FontWeight.w700 : FontWeight.w400,
        color: const Color(0xFF000000),
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final tp = make(size);
  final room = i.w * kDot;
  if (tp.width <= room || tp.width == 0) return tp;
  return make(size * room / tp.width * 0.99);
}

void _text(Canvas c, StickerItem i, String text, Rect r) {
  if (text.isEmpty) return;
  final tp = stickerText(i, text);
  final dx = switch (i.align) {
    StickerAlign.left => r.left,
    StickerAlign.center => r.left + (r.width - tp.width) / 2,
    StickerAlign.right => r.right - tp.width,
  };
  final dy = r.top + (r.height - tp.height) / 2;
  tp.paint(c, Offset(dx, dy));
}

/// The bars or squares of a code, each on whole dots, centred in [r].
List<Rect> codeRects(Barcode bc, String data, Rect r, {required bool square}) {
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
  final dot = (avail / modules).floorToDouble().clamp(1.0, 64.0);
  final w = modules * dot;
  final left = (r.left + (r.width - w) / 2).roundToDouble();
  final top = square
      ? (r.top + (r.height - rows * dot) / 2).roundToDouble()
      : r.top.roundToDouble();
  final height = square ? 0.0 : r.height.roundToDouble();
  return [
    for (final e in els)
      Rect.fromLTWH(
        left + (e.left / unit).round() * dot,
        square ? top + (e.top / rowsUnit).round() * dot : top,
        (e.width / unit).round() * dot,
        square ? (e.height / rowsUnit).round() * dot : height,
      ),
  ];
}

void _code(Canvas c, Barcode bc, String data, Rect r, Paint p, bool square) {
  for (final rect in codeRects(bc, data, r, square: square)) {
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

/// The logo fitted inside its box (never stretched), in greys the printer
/// turns into black and white dots: lighter or darker as chosen, and white
/// on black when [StickerItem.invert].
void _logo(Canvas c, StickerItem i, ui.Image img, Rect r) {
  final iw = img.width.toDouble(), ih = img.height.toDouble();
  if (iw <= 0 || ih <= 0) return;
  final s = math.min(r.width / iw, r.height / ih);
  final dst = Rect.fromCenter(center: r.center, width: iw * s, height: ih * s);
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
Future<StickerBitmap> renderSticker(
  StickerLayout layout,
  StickerData data, {
  double? fitHeightMm,
  double? fitWidthMm,
}) async {
  final w = (layout.widthMm * kDot).round();
  var fit = 1.0;
  if (fitHeightMm != null && fitHeightMm > 0 && fitHeightMm < layout.heightMm) {
    fit = fitHeightMm / layout.heightMm;
  }
  if (fitWidthMm != null &&
      fitWidthMm > 0 &&
      fitWidthMm / layout.widthMm < fit) {
    fit = fitWidthMm / layout.widthMm;
  }
  final h = (layout.heightMm * fit * kDot).round();
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    Paint()..color = const Color(0xFFFFFFFF),
  );
  canvas.clipRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));
  if (fit < 1) {
    canvas.translate(w * (1 - fit) / 2, 0);
    canvas.scale(fit);
  }
  final logo = layout.drawn.any((i) => i.isLogo)
      ? await decodeStickerLogo(data.logo)
      : null;
  paintSticker(canvas, layout, data, logo: logo);
  logo?.dispose();
  final image = await rec.endRecording().toImage(w, h);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  final rgba = bytes!.buffer.asUint8List();
  final wb = (w + 7) ~/ 8;
  final bits = Uint8List(wb * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final o = (y * w + x) * 4;
      // Luminance, weighted; anything darker than mid-grey prints.
      final lum = rgba[o] * 299 + rgba[o + 1] * 587 + rgba[o + 2] * 114;
      if (lum < 128000) bits[y * wb + (x >> 3)] |= 0x80 >> (x & 7);
    }
  }
  return StickerBitmap(w, h, bits);
}
