/// HOW A PRINTED PAPER LOOKS: FOUR DESIGNS FOR EACH KIND
///
/// Every kind of paper the shop prints (bill, job card, final bill, purchase
/// declaration, pay slip) has FOUR ready designs. The owner picks one in
/// Settings and may change it a little (colour, top of the page, margins,
/// what shows). What a person changed is kept on THAT phone only; nothing is
/// sent to the database, so another phone keeps its own choice.
///
/// A design only changes how the page LOOKS. What it says (the amounts, the
/// ID details, the seller's declaration and signature line) is not a design
/// choice, so no design can hide it.
library;

/// The papers that have designs.
enum PrintDoc { bill, jobCard, finalBill, declaration, payslip }

/// The top of the page.
enum HeaderStyle {
  /// Shop on the left, the paper's name on the right, a rule under it.
  classic,

  /// A solid band in the main colour with white writing.
  band,

  /// Everything in the middle.
  centered,

  /// Just the shop's name and a thin line.
  simple,
}

/// How much white space around the page.
enum PageMargin { tight, normal, wide }

extension PageMarginSize on PageMargin {
  double get points => switch (this) {
    PageMargin.tight => 14,
    PageMargin.normal => 24,
    PageMargin.wide => 36,
  };
}

/// The main colours to choose from (RGB). Black first for plain printers.
const List<int> kPrintColours = [
  0x102418, // deep green (the app's own)
  0x1D4ED8, // blue
  0x7C2D12, // brown
  0x6D28D9, // purple
  0xB91C1C, // red
  0x000000, // black
];

const int kTemplatesPerDoc = 4;

/// The names the owner sees for the four designs.
const List<String> kTemplateNames = [
  'Classic',
  'Modern',
  'Compact',
  'Black and white',
];

class PrintLook {
  const PrintLook({
    this.accent = 0x102418,
    this.header = HeaderStyle.classic,
    this.margin = PageMargin.normal,
    this.showLogo = true,
    this.showTerms = true,
    this.showWatermark = true,
    this.shaded = true,
  });

  /// The main colour, RGB.
  final int accent;
  final HeaderStyle header;
  final PageMargin margin;
  final bool showLogo;

  /// The shop's own terms and warranty lines on a bill or job card. A
  /// purchase declaration always keeps its terms.
  final bool showTerms;
  final bool showWatermark;

  /// Light colour behind panels and every other table row. Off: white paper
  /// with lines only (saves ink, reads well from a black and white printer).
  final bool shaded;

  PrintLook copyWith({
    int? accent,
    HeaderStyle? header,
    PageMargin? margin,
    bool? showLogo,
    bool? showTerms,
    bool? showWatermark,
    bool? shaded,
  }) => PrintLook(
    accent: accent ?? this.accent,
    header: header ?? this.header,
    margin: margin ?? this.margin,
    showLogo: showLogo ?? this.showLogo,
    showTerms: showTerms ?? this.showTerms,
    showWatermark: showWatermark ?? this.showWatermark,
    shaded: shaded ?? this.shaded,
  );

  Map<String, Object?> toMap() => {
    'accent': accent,
    'header': header.name,
    'margin': margin.name,
    'logo': showLogo,
    'terms': showTerms,
    'watermark': showWatermark,
    'shaded': shaded,
  };

  /// Reads what was kept; anything missing or odd falls back to [base], so a
  /// look saved by an older version of the app still opens.
  static PrintLook fromMap(Map<String, Object?> m, PrintLook base) {
    T pick<T extends Enum>(List<T> all, Object? v, T fallback) {
      for (final e in all) {
        if (e.name == v) return e;
      }
      return fallback;
    }

    final a = m['accent'];
    return PrintLook(
      accent: a is int ? a & 0xFFFFFF : base.accent,
      header: pick(HeaderStyle.values, m['header'], base.header),
      margin: pick(PageMargin.values, m['margin'], base.margin),
      showLogo: m['logo'] is bool ? m['logo'] as bool : base.showLogo,
      showTerms: m['terms'] is bool ? m['terms'] as bool : base.showTerms,
      showWatermark: m['watermark'] is bool
          ? m['watermark'] as bool
          : base.showWatermark,
      shaded: m['shaded'] is bool ? m['shaded'] as bool : base.shaded,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PrintLook &&
      other.accent == accent &&
      other.header == header &&
      other.margin == margin &&
      other.showLogo == showLogo &&
      other.showTerms == showTerms &&
      other.showWatermark == showWatermark &&
      other.shaded == shaded;

  @override
  int get hashCode => Object.hash(
    accent,
    header,
    margin,
    showLogo,
    showTerms,
    showWatermark,
    shaded,
  );
}

/// The four ready designs. The same four for every paper, so the shop's
/// papers match each other.
PrintLook presetLook(PrintDoc doc, int index) {
  switch (index) {
    case 1:
      return const PrintLook(
        accent: 0x1D4ED8,
        header: HeaderStyle.band,
        margin: PageMargin.normal,
      );
    case 2:
      return const PrintLook(
        accent: 0x102418,
        header: HeaderStyle.simple,
        margin: PageMargin.tight,
        showWatermark: false,
        showTerms: false,
      );
    case 3:
      return const PrintLook(
        accent: 0x000000,
        header: HeaderStyle.centered,
        showWatermark: false,
        shaded: false,
      );
    default:
      return const PrintLook();
  }
}

/// The design to use now: what the owner changed on this phone, else the
/// ready design.
PrintLook effectiveLook(PrintDoc doc, int index, PrintLook? edited) =>
    edited ?? presetLook(doc, index);
