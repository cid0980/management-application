/// THE STICKER AS A SMALL CANVAS
///
/// The owner places parts anywhere on the sticker: text filled in when the
/// label prints (phone name, price, IMEI…), their own words, a barcode or QR
/// code, lines, boxes and the shop's logo. The shop has one layout for each
/// kind of sticker ([StickerUse]); every phone draws it the same way
/// (`sticker_render.dart`), so what the owner sees is what every printer
/// prints.
///
/// Everything is in millimetres on the sticker, top-left at 0,0. Items are
/// kept bottom layer first: the last one is drawn on top.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'label_design.dart';

enum StickerKind { field, text, barcode, qr, line, box, logo }

/// WHICH STICKER: each kind of record has its own design, made apart.
enum StickerUse { product, secondHand, repair }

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
  // A repair job's sticker.
  customer,
  customerPhone,
  device,
  problem,
  due,
  // More of a second-hand phone's page (see `sticker_details.dart`).
  ram,
  storage,
  memory,
  brand,
  model,
  colour,
  imei2,
  serial,
  battery,
  faults,
  repairsDone,
  warranty,
  accessories,
  features,
  notes,
  seller,
  sellerPhone,
  sellerAltPhone,
  sellerAddress,
  supplier,
  boughtOn,
  // More of a repair job's page.
  customerAddress,
  lock,
  problemNotes,
  technician,
  status,
  estimate,
  advance,
  charged,
  balance,
  cameIn,
  handedBack,
}

/// The rest of what the phone's page and the repair's page show, offered
/// under the main parts. What the shop paid and the seller's ID proof are
/// left out: those pages keep them from some staff, and a sticker cannot.
List<StickerField> stickerMoreFieldsFor(StickerUse use) => switch (use) {
  StickerUse.product => const [],
  StickerUse.secondHand => const [
    StickerField.brand,
    StickerField.model,
    StickerField.colour,
    StickerField.battery,
    StickerField.imei2,
    StickerField.serial,
    StickerField.faults,
    StickerField.repairsDone,
    StickerField.warranty,
    StickerField.accessories,
    StickerField.features,
    StickerField.notes,
    StickerField.boughtOn,
    StickerField.supplier,
    StickerField.seller,
    StickerField.sellerPhone,
    StickerField.sellerAltPhone,
    StickerField.sellerAddress,
  ],
  StickerUse.repair => const [
    StickerField.brand,
    StickerField.model,
    StickerField.imei,
    StickerField.accessories,
    StickerField.problemNotes,
    StickerField.estimate,
    StickerField.advance,
    StickerField.balance,
    StickerField.charged,
    StickerField.status,
    StickerField.technician,
    StickerField.cameIn,
    StickerField.handedBack,
    StickerField.warranty,
    StickerField.lock,
    StickerField.customerAddress,
  ],
};

/// Words a part can print before what is filled in ("RAM 8GB"), kept in
/// [StickerItem.text] like the shop phone's. The sticker's font has no Tamil
/// or Hindi letters, so these are English on every sticker.
String stickerLeadOf(StickerField f) => switch (f) {
  StickerField.ram => 'RAM ',
  StickerField.storage => 'Storage ',
  StickerField.imei => 'IMEI ',
  StickerField.imei2 => 'IMEI 2 ',
  StickerField.serial => 'S/N ',
  StickerField.battery => 'Battery ',
  StickerField.faults => 'Faults: ',
  StickerField.repairsDone => 'Repaired: ',
  StickerField.warranty => 'Warranty till ',
  StickerField.accessories => 'With: ',
  StickerField.boughtOn => 'Bought ',
  StickerField.seller => 'From ',
  StickerField.sellerPhone || StickerField.sellerAltPhone => 'Ph ',
  StickerField.lock => 'Lock: ',
  StickerField.technician => 'Tech: ',
  StickerField.estimate => 'Estimate ',
  StickerField.advance => 'Advance ',
  StickerField.charged => 'Charged ',
  StickerField.balance => 'To pay ',
  StickerField.cameIn => 'In ',
  StickerField.handedBack => 'Returned ',
  _ => '',
};

/// Private to the customer or seller: the editor says so when one is added.
bool stickerFieldIsPrivate(StickerField f) => const {
  StickerField.lock,
  StickerField.customerAddress,
  StickerField.seller,
  StickerField.sellerPhone,
  StickerField.sellerAltPhone,
  StickerField.sellerAddress,
}.contains(f);

/// What a [StickerUse]'s sticker can be filled with, in the order "+ Add"
/// offers them. The shop's own name, phone and the date fit every sticker.
List<StickerField> stickerFieldsFor(StickerUse use) => switch (use) {
  StickerUse.product => const [
    StickerField.title,
    StickerField.subtitle,
    StickerField.price,
    StickerField.number,
    StickerField.shop,
    StickerField.shopPhone,
    StickerField.date,
  ],
  StickerUse.secondHand => const [
    StickerField.title,
    StickerField.ram,
    StickerField.storage,
    StickerField.memory,
    StickerField.subtitle,
    StickerField.price,
    StickerField.number,
    StickerField.imei,
    StickerField.grade,
    StickerField.shop,
    StickerField.shopPhone,
    StickerField.date,
  ],
  StickerUse.repair => const [
    StickerField.number,
    StickerField.customer,
    StickerField.customerPhone,
    StickerField.device,
    StickerField.problem,
    StickerField.due,
    StickerField.shop,
    StickerField.shopPhone,
    StickerField.date,
  ],
};

enum StickerAlign { left, center, right }

/// What a barcode or QR code holds.
enum CodeHolds { number, imei }

/// What may go before the shop's phone number on a sticker.
const List<String> kShopPhoneLeads = ['', 'Ph ', 'Call '];

/// Points to millimetres (1 pt = 1/72 inch).
const double kMmPerPt = 25.4 / 72;

/// From one line of writing to the next, as a share of its size.
const double kStickerLineHeight = 1.15;

/// The most lines of writing a part can have.
const int kStickerMaxLines = 4;

/// How many lines of its own size [i]'s box has room for, 1 to
/// [kStickerMaxLines].
int stickerLinesOf(StickerItem i) =>
    (i.h / (i.fontPt * kMmPerPt * kStickerLineHeight) + 0.02).floor().clamp(
      1,
      kStickerMaxLines,
    );

/// The height a box needs for [lines] lines of [pt] writing, with a little air.
double stickerLinesMm(double pt, int lines) =>
    pt * kMmPerPt * (kStickerLineHeight * lines + 0.2);

/// Details people write in sentences: they start with room for two lines.
bool stickerFieldIsLong(StickerField f) => switch (f) {
  StickerField.problem ||
  StickerField.problemNotes ||
  StickerField.faults ||
  StickerField.repairsDone ||
  StickerField.accessories ||
  StickerField.features ||
  StickerField.notes ||
  StickerField.sellerAddress ||
  StickerField.customerAddress => true,
  _ => false,
};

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
    this.shade = 0,
    this.invert = false,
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

  /// The logo ([StickerKind.logo]): -1 lighter, 0 as it is, 1 darker; and
  /// white on black instead of black on white.
  final int shade;
  final bool invert;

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
    int? shade,
    bool? invert,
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
    shade: shade ?? this.shade,
    invert: invert ?? this.invert,
  );

  bool get isLogo => kind == StickerKind.logo;

  Map<String, Object?> toMap() => {
    'id': id,
    'kind': kind.name,
    if (kind == StickerKind.field) 'field': field.name,
    if (kind == StickerKind.text || text.isNotEmpty) 'text': text,
    'x': _r(x),
    'y': _r(y),
    'w': _r(w),
    'h': _r(h),
    if (isText) 'pt': _r(fontPt),
    if (isText) 'bold': bold,
    if (isText) 'align': align.name,
    if (isCode) 'holds': holds.name,
    if (!isText && !isCode && !isLogo) 'thick': _r(thickMm),
    if (!isText && !isCode && !isLogo) 'dashed': dashed,
    if (isLogo) 'shade': shade,
    if (isLogo) 'invert': invert,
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
      shade: m['shade'] is num ? (m['shade'] as num).toInt().clamp(-1, 1) : 0,
      invert: m['invert'] == true,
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

  /// The ready layout for a repair job's sticker: the job number big, who
  /// it belongs to, the phone and fault, the barcode, and when it is due.
  static StickerLayout standardRepair([double w = 48, double h = 28]) {
    final sx = w / 48, sy = h / 28, s = sx < sy ? sx : sy;
    StickerItem text(
      String id,
      StickerField f,
      double y,
      double tall,
      double pt, {
      bool bold = false,
    }) => StickerItem(
      id: id,
      kind: StickerKind.field,
      field: f,
      x: 1.5 * sx,
      y: y * sy,
      w: 45 * sx,
      h: tall * sy,
      fontPt: pt * s,
      bold: bold,
    );
    return StickerLayout(
      widthMm: w,
      heightMm: h,
      items: [
        text('i1', StickerField.number, 0.8, 6, 14, bold: true),
        text('i2', StickerField.customer, 6.8, 4, 9, bold: true),
        text('i3', StickerField.device, 10.8, 3.6, 8),
        StickerItem(
          id: 'i4',
          kind: StickerKind.barcode,
          x: 1.5 * sx,
          y: 14.8 * sy,
          w: 45 * sx,
          h: 8 * sy,
        ),
        text('i5', StickerField.due, 23.4, 3.8, 8),
      ],
    );
  }
}

/// HOW MANY DESIGNS EACH STICKER HAS (owner, 2026-12-24: "four design that
/// can be used inside each one. And default is primary one and we can choose
/// the other three"). Design 1 is what each sticker always had, so a shop's
/// saved sticker stays as it was; whichever is marked primary prints unless
/// another is picked when printing.
const int kStickerDesigns = 4;

/// Design [design] (1 to 3) of [use]'s sticker before the owner changes it:
/// a different arrangement of the same parts, [w] x [h] mm like design 1 so
/// it fits the roll already in the printer. Every one keeps the label
/// number in a barcode or QR code, so a printed sticker always scans.
StickerLayout readyStickerDesign(
  StickerUse use,
  int design,
  double w,
  double h,
) {
  if (use == StickerUse.repair) {
    return switch (design) {
      1 => StickerLayout.stacked(w, h, [
        StickerField.number,
        StickerField.customer,
        StickerField.customerPhone,
        null,
      ]),
      2 => StickerLayout.stacked(w, h, [
        StickerField.device,
        StickerField.problem,
        null,
        StickerField.due,
      ]),
      _ => _textBesideQr(w, h, [
        (StickerField.number, 1.4, true),
        (StickerField.customer, 1, true),
        (StickerField.device, 1, false),
        (StickerField.due, 0.9, false),
      ]),
    };
  }
  return switch (design) {
    1 => StickerLayout.stacked(w, h, [
      StickerField.title,
      StickerField.price,
      null,
    ], big: true),
    2 => StickerLayout.stacked(w, h, [
      null,
      StickerField.number,
      StickerField.title,
      StickerField.price,
    ]),
    _ => _textBesideQr(w, h, [
      (StickerField.title, 1.3, true),
      (StickerField.subtitle, 0.9, false),
      (StickerField.price, 1.5, true),
      (StickerField.number, 0.8, false),
    ]),
  };
}

/// Writing in a column on the left, one under the other by its share of
/// the room, and a QR code of the label number on the right.
StickerLayout _textBesideQr(
  double w,
  double h,
  List<(StickerField, double, bool)> parts,
) {
  const margin = 1.5;
  var qr = h - margin * 2;
  if (qr > w * 0.42) qr = w * 0.42;
  final textW = w - qr - margin * 3;
  final total = parts.fold<double>(0, (s, p) => s + p.$2);
  final unit = (h - margin * 2) / (total == 0 ? 1 : total);
  final items = <StickerItem>[];
  var y = margin;
  var n = 0;
  for (final (field, share, bold) in parts) {
    n++;
    final room = unit * share;
    items.add(
      StickerItem(
        id: 'i$n',
        kind: StickerKind.field,
        field: field,
        x: margin,
        y: y,
        w: textW,
        h: room,
        fontPt: room * 0.78 / kMmPerPt,
        bold: bold,
      ),
    );
    y += room;
  }
  items.add(
    StickerItem(
      id: 'i${n + 1}',
      kind: StickerKind.qr,
      x: w - margin - qr,
      y: (h - qr) / 2,
      w: qr,
      h: qr,
    ),
  );
  return StickerLayout(widthMm: w, heightMm: h, items: items);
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
    this.customer = '',
    this.customerPhone = '',
    this.device = '',
    this.problem = '',
    this.due,
    this.logo,
    this.jobNumber = '',
    this.more = const {},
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

  /// A repair job: its own number (shown in place of the label number; the
  /// code still holds the label number), whose phone, which phone, what is
  /// wrong, when it is due.
  final String jobNumber;
  final String customer;
  final String customerPhone;
  final String device;
  final String problem;
  final DateTime? due;

  /// Everything else from the record's page, ready to print; what the record
  /// does not have is left out (see `sticker_details.dart`).
  final Map<StickerField, String> more;

  /// The shop's logo picture (PNG or JPEG), drawn by a logo part.
  final Uint8List? logo;

  /// This example with the shop's own name, phone and today's date.
  StickerData forShop({
    required String shop,
    required DateTime date,
    String shopPhone = '',
  }) => StickerData(
    number: number,
    title: title,
    subtitle: subtitle,
    price: price,
    imei: imei,
    shop: shop,
    grade: grade,
    date: date,
    shopPhone: shopPhone.isEmpty ? this.shopPhone : shopPhone,
    customer: customer,
    customerPhone: customerPhone,
    device: device,
    problem: problem,
    due: due,
    logo: logo,
    jobNumber: jobNumber,
    more: more,
  );

  StickerData withLogo(Uint8List? logo) => StickerData(
    number: number,
    title: title,
    subtitle: subtitle,
    price: price,
    imei: imei,
    shop: shop,
    grade: grade,
    date: date,
    shopPhone: shopPhone,
    customer: customer,
    customerPhone: customerPhone,
    device: device,
    problem: problem,
    due: due,
    logo: logo,
    jobNumber: jobNumber,
    more: more,
  );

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
    more: const {
      StickerField.ram: '6GB',
      StickerField.storage: '128GB',
      StickerField.memory: '6GB/128GB',
      StickerField.brand: 'Samsung',
      StickerField.model: 'A54',
      StickerField.colour: 'Black',
      StickerField.imei2: '352345678901242',
      StickerField.serial: 'R58T30ABCDE',
      StickerField.battery: '87%',
      StickerField.faults: 'Scratch on back',
      StickerField.repairsDone: 'New battery',
      StickerField.warranty: '09/03/2027',
      StickerField.accessories: 'Charger, box',
      StickerField.features: '5G, dual SIM',
      StickerField.notes: 'One owner',
      StickerField.seller: 'Kumar S',
      StickerField.sellerPhone: '98410 11223',
      StickerField.sellerAltPhone: '98410 44556',
      StickerField.sellerAddress: '12 Main Road',
      StickerField.supplier: 'City Mobiles',
      StickerField.boughtOn: '01/12/2026',
    },
  );

  /// An example for each kind of sticker, for the editor and its test print.
  static StickerData sampleFor(StickerUse use) => switch (use) {
    StickerUse.secondHand => sample,
    StickerUse.product => StickerData(
      number: 100311,
      title: 'Wireless earbuds',
      subtitle: 'Black',
      price: 1299,
      shop: sample.shop,
      date: sample.date,
      shopPhone: sample.shopPhone,
    ),
    StickerUse.repair => StickerData(
      number: 4521,
      shop: sample.shop,
      date: sample.date,
      shopPhone: sample.shopPhone,
      customer: 'Ravi K',
      customerPhone: '98400 12345',
      device: 'Redmi Note 12',
      problem: 'Screen broken, not charging, speaker low',
      due: DateTime(2026, 12, 17),
      imei: '861234567890123',
      more: const {
        StickerField.brand: 'Redmi',
        StickerField.model: 'Note 12',
        StickerField.accessories: 'SIM, cover',
        StickerField.problemNotes: 'Fell in water',
        StickerField.estimate: '₹2,500',
        StickerField.advance: '₹500',
        StickerField.balance: '₹2,000',
        StickerField.charged: '₹2,500',
        StickerField.status: 'In Progress',
        StickerField.technician: 'Arun',
        StickerField.cameIn: '15/12/2026',
        StickerField.handedBack: '17/12/2026',
        StickerField.warranty: '17/01/2027',
        StickerField.lock: '1234',
        StickerField.customerAddress: '4 Temple Street',
      },
    ),
  };

  String textOf(StickerItem i) {
    if (i.kind == StickerKind.text) return i.text;
    return switch (i.field) {
      StickerField.title => title,
      StickerField.subtitle => subtitle,
      StickerField.price =>
        price == null || price! <= 0 ? '' : '₹${amount(price!)}',
      StickerField.number => jobNumber.isEmpty ? '$number' : jobNumber,
      StickerField.imei => imei.isEmpty ? '' : '${i.text}$imei',
      StickerField.shop => shop,
      StickerField.grade => grade.isEmpty ? '' : 'Grade $grade',
      StickerField.date => stickerDay(date),
      StickerField.shopPhone => shopPhone.isEmpty ? '' : '${i.text}$shopPhone',
      StickerField.customer => customer,
      StickerField.customerPhone => customerPhone,
      StickerField.device => device,
      StickerField.problem => problem,
      StickerField.due => stickerDay(due),
      _ => switch (more[i.field]) {
        null || '' => '',
        final v => '${i.text}$v',
      },
    };
  }

  /// What a code holds; empty when there is nothing to put in it.
  String codeOf(StickerItem i) => i.holds == CodeHolds.imei ? imei : '$number';

  static String _two(int v) => v.toString().padLeft(2, '0');

  /// A day as stickers print it, 09/12/2026; empty when there is none.
  static String stickerDay(DateTime? d) =>
      d == null ? '' : '${_two(d.day)}/${_two(d.month)}/${d.year}';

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
