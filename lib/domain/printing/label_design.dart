/// THE STICKER LABEL: FOUR DESIGNS, AND WHAT SHOWS WHERE
///
/// A label has up to six parts. The owner chooses which show and in what
/// order (move up, move down), and the size of the sticker. Four ready
/// designs start the choice; changes stay on this phone only.
///
/// The number is the one part that can never be hidden: it is how a scanned
/// label finds its phone, so a label without it is a label that cannot work.
library;

enum LabelPart { shop, title, subtitle, barcode, number, price }

const int kLabelTemplates = 4;

const List<String> kLabelTemplateNames = [
  'Standard',
  'Big price',
  'Barcode only',
  'Name and price',
];

/// The stickers a shop commonly has, in millimetres (wide, tall).
const List<(int, int)> kLabelSizes = [(50, 30), (40, 30), (58, 40), (38, 25)];

class LabelDesign {
  const LabelDesign({
    required this.order,
    required this.shown,
    this.size = 0,
    this.bigText = false,
  });

  /// Top to bottom.
  final List<LabelPart> order;
  final Set<LabelPart> shown;

  /// An index into [kLabelSizes].
  final int size;

  /// Larger writing (for a sticker read from a distance).
  final bool bigText;

  (int, int) get millimetres => kLabelSizes[size];

  /// The parts to draw, in order. The number is always among them.
  List<LabelPart> get visible => [
    for (final p in order)
      if (p == LabelPart.number || shown.contains(p)) p,
  ];

  LabelDesign copyWith({
    List<LabelPart>? order,
    Set<LabelPart>? shown,
    int? size,
    bool? bigText,
  }) => LabelDesign(
    order: order ?? this.order,
    shown: shown ?? this.shown,
    size: size ?? this.size,
    bigText: bigText ?? this.bigText,
  );

  /// Moves a part one place up (-1) or down (+1).
  LabelDesign moved(LabelPart part, int by) {
    final i = order.indexOf(part);
    final j = i + by;
    if (i < 0 || j < 0 || j >= order.length) return this;
    final next = [...order];
    next
      ..removeAt(i)
      ..insert(j, part);
    return copyWith(order: next);
  }

  LabelDesign toggled(LabelPart part) {
    if (part == LabelPart.number) return this;
    final next = {...shown};
    if (!next.remove(part)) next.add(part);
    return copyWith(shown: next);
  }

  Map<String, Object?> toMap() => {
    'order': [for (final p in order) p.name],
    'shown': [for (final p in shown) p.name],
    'size': size,
    'big': bigText,
  };

  /// What was kept, with anything missing or odd taken from [base]. Parts a
  /// newer version added are put at the end, so nothing disappears.
  static LabelDesign fromMap(Map<String, Object?> m, LabelDesign base) {
    LabelPart? part(Object? v) {
      for (final p in LabelPart.values) {
        if (p.name == v) return p;
      }
      return null;
    }

    final rawOrder = m['order'];
    final order = <LabelPart>[];
    if (rawOrder is List) {
      for (final v in rawOrder) {
        final p = part(v);
        if (p != null && !order.contains(p)) order.add(p);
      }
    }
    for (final p in LabelPart.values) {
      if (!order.contains(p)) order.add(p);
    }
    final rawShown = m['shown'];
    final shown = rawShown is List
        ? {
            for (final v in rawShown)
              if (part(v) != null) part(v)!,
          }
        : {...base.shown};
    final size = m['size'];
    return LabelDesign(
      order: rawOrder is List ? order : base.order,
      shown: shown,
      size: size is int && size >= 0 && size < kLabelSizes.length
          ? size
          : base.size,
      bigText: m['big'] is bool ? m['big'] as bool : base.bigText,
    );
  }
}

LabelDesign presetLabel(int index) {
  switch (index) {
    case 1:
      return const LabelDesign(
        order: [
          LabelPart.title,
          LabelPart.price,
          LabelPart.barcode,
          LabelPart.number,
          LabelPart.subtitle,
          LabelPart.shop,
        ],
        shown: {LabelPart.title, LabelPart.price, LabelPart.barcode},
        bigText: true,
      );
    case 2:
      return const LabelDesign(
        order: [
          LabelPart.barcode,
          LabelPart.number,
          LabelPart.title,
          LabelPart.subtitle,
          LabelPart.price,
          LabelPart.shop,
        ],
        shown: {LabelPart.barcode},
        size: 3,
      );
    case 3:
      return const LabelDesign(
        order: [
          LabelPart.shop,
          LabelPart.title,
          LabelPart.subtitle,
          LabelPart.price,
          LabelPart.barcode,
          LabelPart.number,
        ],
        shown: {
          LabelPart.shop,
          LabelPart.title,
          LabelPart.subtitle,
          LabelPart.price,
          LabelPart.barcode,
        },
        size: 2,
      );
    default:
      return const LabelDesign(
        order: [
          LabelPart.shop,
          LabelPart.title,
          LabelPart.subtitle,
          LabelPart.barcode,
          LabelPart.number,
          LabelPart.price,
        ],
        shown: {
          LabelPart.title,
          LabelPart.subtitle,
          LabelPart.barcode,
          LabelPart.price,
        },
      );
  }
}
