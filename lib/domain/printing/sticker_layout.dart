/// THE STICKER AS A SMALL CANVAS
///
/// The owner places parts anywhere on the sticker: text filled in when the
/// label prints (phone name, price, IMEI…), their own words, a barcode or QR
/// code, lines and boxes. One layout for the whole shop; every phone draws it
/// the same way (`sticker_render.dart`), so what the owner sees is what every
/// printer prints.
///
/// Everything is in millimetres on the sticker, top-left at 0,0. Items are
/// kept bottom layer first: the last one is drawn on top.
library;

import 'dart:convert';

import 'label_design.dart';

enum StickerKind { field, text, barcode, qr, line, box }

/// What a [StickerKind.field] is filled with when the label prints.
enum StickerField {
  title,
  subtitle,
  price,
  number,
  imei,
  shop,
  grade,
  date,
  shopPhone,
}

enum StickerAlign { left, center, right }

/// What a barcode or QR code holds.
enum CodeHolds { number, imei }

/// Points to millimetres (1 pt = 1/72 inch).
const double kMmPerPt = 25.4 / 72;

/// The smallest a part may be dragged to, in millimetres.
const double kMinItemMm = 2;

/// Sticker sizes offered as chips, in millimetres (wide, tall).
const List<(double, double)> kStickerSizes = [
  // What the shop's PSF-20 measures on its roll (SRS20_HEIGHT:28, 48 mm head).
  (48, 28),
  (50, 25),
  (50, 30),
  (40, 30),
  (38, 25),
  (58, 40),
];

T _enum<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

double _num(Object? v, double fallback) => v is num ? v.toDouble() : fallback;

class StickerItem {
  const StickerItem({
    required this.id,
    required this.kind,
    this.field = StickerField.title,
    this.text = '',
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    this.fontPt = 10,
    this.bold = false,
    this.align = StickerAlign.left,
    this.holds = CodeHolds.number,
    this.thickMm = 0.4,
    this.dashed = false,
    this.visible = true,
  });

  final String id;
  final StickerKind kind;
  final StickerField field;

  /// The owner's own words ([StickerKind.text]).
  final String text;

  /// Position and size in millimetres. A line across has [h] as its
  /// thickness's room; a line up and down has [w]. A QR code is square.
  final double x, y, w, h;

  /// Text size in points ([StickerKind.field] and [StickerKind.text]).
  final double fontPt;
  final bool bold;
  final StickerAlign align;
  final CodeHolds holds;

  /// Lines and boxes.
  final double thickMm;
  final bool dashed;

  final bool visible;

  bool get isText => kind == StickerKind.field || kind == StickerKind.text;
  bool get isCode => kind == StickerKind.barcode || kind == StickerKind.qr;

  /// A line is "across" when it is wider than tall.
  bool get across => w >= h;

  StickerItem copyWith({
    String? id,
    StickerField? field,
    String? text,
    double? x,
    double? y,
    double? w,
    double? h,
    double? fontPt,
    bool? bold,
    StickerAlign? align,
    CodeHolds? holds,
    double? thickMm,
    bool? dashed,
    bool? visible,
    StickerKind? kind,
  }) => StickerItem(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    field: field ?? this.field,
    text: text ?? this.text,
    x: x ?? this.x,
    y: y ?? this.y,
    w: w ?? this.w,
    h: h ?? this.h,
    fontPt: fontPt ?? this.fontPt,
    bold: bold ?? this.bold,
    align: align ?? this.align,
    holds: holds ?? this.holds,
    thickMm: thickMm ?? this.thickMm,
    dashed: dashed ?? this.dashed,
    visible: visible ?? this.visible,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'kind': kind.name,
    if (kind == StickerKind.field) 'field': field.name,
    if (kind == StickerKind.text) 'text': text,
    'x': _r(x),
    'y': _r(y),
    'w': _r(w),
    'h': _r(h),
    if (isText) 'pt': _r(fontPt),
    if (isText) 'bold': bold,
    if (isText) 'align': align.name,
    if (isCode) 'holds': holds.name,
    if (!isText && !isCode) 'thick': _r(thickMm),
    if (!isText && !isCode) 'dashed': dashed,
    'visible': visible,
  };

  static double _r(double v) => (v * 100).roundToDouble() / 100;

  static StickerItem? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final m = raw.cast<String, Object?>();
    final id = m['id'];
    if (id is! String || id.isEmpty) return null;
    final kind = _enum(StickerKind.values, m['kind'], StickerKind.text);
    return StickerItem(
      id: id,
      kind: kind,
      field: _enum(StickerField.values, m['field'], StickerField.title),
      text: m['text'] is String ? m['text'] as String : '',
      x: _num(m['x'], 0),
      y: _num(m['y'], 0),
      w: _num(m['w'], 10).clamp(kMinItemMm / 4, 500),
      h: _num(m['h'], 5).clamp(kMinItemMm / 4, 500),
      fontPt: _num(m['pt'], 10).clamp(4, 96),
      bold: m['bold'] == true,
      align: _enum(StickerAlign.values, m['align'], StickerAlign.left),
      holds: _enum(CodeHolds.values, m['holds'], CodeHolds.number),
      thickMm: _num(m['thick'], 0.4).clamp(0.125, 5),
      dashed: m['dashed'] == true,
      visible: m['visible'] != false,
    );
  }
}

class StickerLayout {
  const StickerLayout({
    required this.widthMm,
    required this.heightMm,
    required this.items,
  });

  final double widthMm;
  final double heightMm;

  /// Bottom layer first.
  final List<StickerItem> items;

  /// The parts to draw. The label number is printed even when hidden as a
  /// part, inside its barcode or QR code; a layout with no code and no
  /// number still prints, the scanner just cannot find it.
  Iterable<StickerItem> get drawn => items.where((i) => i.visible);

  StickerItem? byId(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  StickerLayout copyWith({
    double? widthMm,
    double? heightMm,
    List<StickerItem>? items,
  }) => StickerLayout(
    widthMm: widthMm ?? this.widthMm,
    heightMm: heightMm ?? this.heightMm,
    items: items ?? this.items,
  );

  StickerLayout replaced(StickerItem item) =>
      copyWith(items: [for (final i in items) i.id == item.id ? item : i]);

  StickerLayout removed(String id) => copyWith(
    items: [
      for (final i in items)
        if (i.id != id) i,
    ],
  );

  StickerLayout added(StickerItem item) => copyWith(items: [...items, item]);

  /// A new id no item has.
  String freshId() {
    var n = items.length + 1;
    while (byId('i$n') != null) {
      n++;
    }
    return 'i$n';
  }

  /// The sticker made bigger or smaller: every part keeps its place and size
  /// relative to the sticker; text scales with the height.
  StickerLayout resized(double w, double h) {
    final sx = w / widthMm, sy = h / heightMm;
    final s = sx < sy ? sx : sy;
    return StickerLayout(
      widthMm: w,
      heightMm: h,
      items: [
        for (final i in items)
          i.copyWith(
            x: i.x * sx,
            y: i.y * sy,
            w: i.kind == StickerKind.qr ? i.w * s : i.w * sx,
            h: i.kind == StickerKind.qr ? i.h * s : i.h * sy,
            fontPt: i.fontPt * s,
          ),
      ],
    );
  }

  Map<String, Object?> toMap() => {
    'v': 1,
    'w': widthMm,
    'h': heightMm,
    'items': [for (final i in items) i.toMap()],
  };

  String encode() => jsonEncode(toMap());

  static StickerLayout? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final m = jsonDecode(raw);
      if (m is! Map) return null;
      final w = _num(m['w'], 0), h = _num(m['h'], 0);
      if (w < 10 || h < 10 || w > 120 || h > 200) return null;
      final items = <StickerItem>[];
      final raws = m['items'];
      if (raws is List) {
        for (final r in raws) {
          final i = StickerItem.fromMap(r);
          if (i != null && items.every((e) => e.id != i.id)) items.add(i);
        }
      }
      return StickerLayout(widthMm: w, heightMm: h, items: items);
    } catch (_) {
      return null;
    }
  }

  /// The layout the shop's older design (parts in a column) describes, so a
  /// shop that set one up keeps it.
  factory StickerLayout.fromDesign(LabelDesign d) {
    final (w, h) = d.millimetres;
    return stacked(w.toDouble(), h.toDouble(), [
      for (final p in d.visible)
        switch (p) {
          LabelPart.shop => StickerField.shop,
          LabelPart.title => StickerField.title,
          LabelPart.subtitle => StickerField.subtitle,
          LabelPart.barcode => null,
          LabelPart.number => StickerField.number,
          LabelPart.price => StickerField.price,
        },
    ], big: d.bigText);
  }

  /// Parts one under the other, filling the sticker. A null entry is the
  /// barcode.
  static StickerLayout stacked(
    double w,
    double h,
    List<StickerField?> parts, {
    bool big = false,
  }) {
    const margin = 1.5;
    final inner = w - margin * 2;
    // Room each part asks for, in "lines": the barcode takes three.
    double weight(StickerField? p) => switch (p) {
      null => 3.2,
      StickerField.title => big ? 1.6 : 1.3,
      StickerField.price => big ? 1.9 : 1.3,
      StickerField.number => 0.8,
      _ => 1,
    };
    final total = parts.fold<double>(0, (s, p) => s + weight(p));
    final unit = (h - margin * 2) / (total == 0 ? 1 : total);
    final items = <StickerItem>[];
    var y = margin;
    var n = 0;
    for (final p in parts) {
      n++;
      final room = unit * weight(p);
      if (p == null) {
        items.add(
          StickerItem(
            id: 'i$n',
            kind: StickerKind.barcode,
            x: margin,
            y: y + room * 0.05,
            w: inner,
            h: room * 0.9,
          ),
        );
      } else {
        // Text a little smaller than its room (line height ~1.2).
        final pt = room * 0.78 / kMmPerPt;
        items.add(
          StickerItem(
            id: 'i$n',
            kind: StickerKind.field,
            field: p,
            x: margin,
            y: y,
            w: inner,
            h: room,
            fontPt: pt,
            bold: p == StickerField.title || p == StickerField.price,
            align: p == StickerField.number
                ? StickerAlign.center
                : StickerAlign.left,
          ),
        );
      }
      y += room;
    }
    return StickerLayout(widthMm: w, heightMm: h, items: items);
  }

  /// The ready layout a shop starts with.
  static StickerLayout standard([double w = 40, double h = 30]) =>
      stacked(w, h, [
        StickerField.title,
        StickerField.subtitle,
        null,
        StickerField.number,
        StickerField.price,
      ]);
}

/// What one label is filled with.
class StickerData {
  const StickerData({
    required this.number,
    this.title = '',
    this.subtitle = '',
    this.price,
    this.imei = '',
    this.shop = '',
    this.grade = '',
    this.date,
    this.shopPhone = '',
  });

  final int number;
  final String title;
  final String subtitle;
  final num? price;
  final String imei;
  final String shop;
  final String grade;
  final DateTime? date;
  final String shopPhone;

  /// An example, for the editor and the test sticker.
  static final sample = StickerData(
    number: 100245,
    title: 'Samsung A54 6/128',
    subtitle: 'Good condition',
    price: 18500,
    imei: '352345678901234',
    shop: 'Your Shop',
    grade: 'A',
    date: DateTime(2026, 12, 9),
    shopPhone: '98765 43210',
  );

  String textOf(StickerItem i) {
    if (i.kind == StickerKind.text) return i.text;
    return switch (i.field) {
      StickerField.title => title,
      StickerField.subtitle => subtitle,
      StickerField.price =>
        price == null || price! <= 0 ? '' : '₹${amount(price!)}',
      StickerField.number => '$number',
      StickerField.imei => imei,
      StickerField.shop => shop,
      StickerField.grade => grade.isEmpty ? '' : 'Grade $grade',
      StickerField.date =>
        date == null
            ? ''
            : '${_two(date!.day)}/${_two(date!.month)}/${date!.year}',
      StickerField.shopPhone => shopPhone,
    };
  }

  /// What a code holds; empty when there is nothing to put in it.
  String codeOf(StickerItem i) => i.holds == CodeHolds.imei ? imei : '$number';

  static String _two(int v) => v.toString().padLeft(2, '0');

  /// 18500 -> 18,500 (Indian grouping: 1,85,000).
  static String amount(num v) {
    final whole = v.round().abs();
    final s = whole.toString();
    if (s.length <= 3) return '${v < 0 ? '-' : ''}$s';
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return '${v < 0 ? '-' : ''}${parts.join(',')},$last3';
  }
}
