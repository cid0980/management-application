/// PRINTING A LABEL
///
/// Where a label goes — a Bluetooth printer or the phone's print menu — is
/// `printing/system_print_server.dart`. Two things shape this interface.
///
/// **Printing saves first.** Always, everywhere in this app. A document
/// printed from unsaved state is a document for a record that does not exist,
/// and a label is the worst case of it: it goes onto a phone and into a
/// customer's hands.
///
/// **A failed print is not a failed save.** The counter PC is off, the printer
/// is out of labels, the Wi-Fi dropped — none of that should undo the work. So
/// printing returns an outcome the screen can report, and never throws into a
/// save path.
library;

import '../domain/printing/label_design.dart';
import '../domain/printing/sticker_layout.dart';

class PrintResult {
  const PrintResult.sent() : error = null;
  const PrintResult.failed(this.error);

  /// Null when it went. Shown as itself — "could not print" with no reason is
  /// how someone spends ten minutes on a printer that is simply switched off.
  final String? error;

  bool get sent => error == null;
}

/// What goes on a label: the number, a barcode of that number, and enough text
/// for a human to read the sticker without scanning it.
class LabelPrintJob {
  const LabelPrintJob({
    required this.number,
    required this.title,
    this.subtitle = '',
    this.price,
    this.copies = 1,
    this.design,
    this.shopName = '',
    this.imei = '',
    this.grade = '',
    this.shopPhone = '',
    this.sticker,
  });

  final int number;
  final String title;
  final String subtitle;
  final num? price;
  final int copies;

  /// How the shop wants the sticker laid out (null: the standard layout).
  final LabelDesign? design;
  final String shopName;

  /// Filled into the sticker's IMEI, grade and shop-phone parts, when it has
  /// them.
  final String imei;
  final String grade;
  final String shopPhone;

  /// The shop's canvas layout (null: [design], or the standard one).
  final StickerLayout? sticker;

  /// The layout this label prints with.
  StickerLayout get layout =>
      sticker ??
      (design == null
          ? StickerLayout.standard()
          : StickerLayout.fromDesign(design!));

  /// What the sticker's parts are filled with.
  StickerData data({DateTime? today}) => StickerData(
    number: number,
    title: title,
    subtitle: subtitle,
    price: price,
    imei: imei,
    shop: shopName,
    grade: grade,
    date: today ?? DateTime.now(),
    shopPhone: shopPhone,
  );

  LabelPrintJob _with({
    LabelDesign? design,
    String? shopName,
    StickerLayout? sticker,
    String? shopPhone,
  }) => LabelPrintJob(
    number: number,
    title: title,
    subtitle: subtitle,
    price: price,
    copies: copies,
    design: design ?? this.design,
    shopName: shopName ?? this.shopName,
    imei: imei,
    grade: grade,
    shopPhone: shopPhone ?? this.shopPhone,
    sticker: sticker ?? this.sticker,
  );

  LabelPrintJob withDesign(LabelDesign design, String shopName) =>
      _with(design: design, shopName: shopName);

  /// The shop's canvas layout and details, for printing.
  LabelPrintJob withSticker(
    StickerLayout sticker, {
    String shopName = '',
    String shopPhone = '',
  }) => _with(
    sticker: sticker,
    shopName: this.shopName.isEmpty ? shopName : this.shopName,
    shopPhone: this.shopPhone.isEmpty ? shopPhone : this.shopPhone,
  );

  Map<String, Object?> toJson() => {
    'number': number,
    // The barcode encodes the number alone. Anything else on it and the
    // scanner's length rule — 14 to 16 digits is an IMEI — stops working.
    'barcode': number.toString(),
    'title': title,
    'subtitle': subtitle,
    'price': price,
    'copies': copies < 1 ? 1 : copies,
  };
}

abstract class PrintServer {
  Future<PrintResult> printLabel(LabelPrintJob job);
}

/// Records what would have been printed, so a flow can be walked end to end
/// in tests and in the offline walk-through.
class RecordingPrintServer implements PrintServer {
  final List<LabelPrintJob> jobs = [];

  /// Set in a test to prove a failed print does not undo the save.
  String? failWith;

  @override
  Future<PrintResult> printLabel(LabelPrintJob job) async {
    if (failWith != null) return PrintResult.failed(failWith!);
    jobs.add(job);
    return const PrintResult.sent();
  }
}
