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

import 'dart:typed_data';

import '../domain/printing/label_design.dart';
import '../domain/inventory/second_hand_device.dart';
import '../domain/printing/sticker_details.dart';
import '../domain/printing/sticker_layout.dart';
import '../domain/service/service_order.dart';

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
    this.use = StickerUse.product,
    this.customer = '',
    this.customerPhone = '',
    this.device = '',
    this.problem = '',
    this.due,
    this.logo,
    this.jobNumber = '',
    this.more = const {},
    this.stickerDesign,
  });

  /// A second-hand phone's label, with everything its page shows. [title],
  /// [subtitle] and [price] are the label's own when it has them.
  LabelPrintJob.phone(
    SecondHandDevice d, {
    required int number,
    String? title,
    String subtitle = '',
    num? price,
  }) : this(
         number: number,
         title: title ?? d.title,
         subtitle: subtitle,
         price: price ?? d.askingPrice,
         imei: d.imei,
         grade: d.grade ?? '',
         use: StickerUse.secondHand,
         more: phoneStickerDetails(d),
       );

  /// A repair job's label, with everything its page shows.
  LabelPrintJob.repair(ServiceOrder o, {required int number})
    : this(
        number: number,
        title: o.device,
        imei: o.imei,
        use: StickerUse.repair,
        jobNumber: o.orderNumber,
        customer: o.customerName,
        customerPhone: o.customerPhone,
        device: o.device,
        problem: o.complaints.join(', '),
        due: o.expectedCompletionAt,
        more: repairStickerDetails(o),
      );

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

  /// Which of the shop's stickers this label prints with.
  final StickerUse use;

  /// A repair job's sticker parts.
  final String jobNumber;
  final String customer;
  final String customerPhone;
  final String device;
  final String problem;
  final DateTime? due;

  /// Every other detail of the phone or the job, ready to print.
  final Map<StickerField, String> more;

  /// Which of the sticker's four designs to print (0 to 3), picked when
  /// printing; null: the one the owner marked primary.
  final int? stickerDesign;

  /// The shop's logo, for a sticker with a logo part.
  final Uint8List? logo;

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
    customer: customer,
    customerPhone: customerPhone,
    device: device,
    problem: problem,
    due: due,
    logo: logo,
    jobNumber: jobNumber,
    more: more,
  );

  LabelPrintJob _with({
    LabelDesign? design,
    String? shopName,
    StickerLayout? sticker,
    String? shopPhone,
    Uint8List? logo,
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
    use: use,
    customer: customer,
    customerPhone: customerPhone,
    device: device,
    problem: problem,
    due: due,
    logo: logo ?? this.logo,
    jobNumber: jobNumber,
    more: more,
    stickerDesign: stickerDesign,
  );

  /// The design and number of copies picked when printing.
  LabelPrintJob withChoice(LabelPrintChoice choice) => LabelPrintJob(
    number: number,
    title: title,
    subtitle: subtitle,
    price: price,
    copies: choice.safeCopies,
    design: design,
    shopName: shopName,
    imei: imei,
    grade: grade,
    shopPhone: shopPhone,
    sticker: sticker,
    use: use,
    customer: customer,
    customerPhone: customerPhone,
    device: device,
    problem: problem,
    due: due,
    logo: logo,
    jobNumber: jobNumber,
    more: more,
    stickerDesign: choice.design,
  );

  LabelPrintJob withDesign(LabelDesign design, String shopName) =>
      _with(design: design, shopName: shopName);

  /// The shop's canvas layout and details, for printing. A layout the job
  /// already carries (the editor's test print of a design not yet saved)
  /// is the one printed.
  LabelPrintJob withSticker(
    StickerLayout sticker, {
    String shopName = '',
    String shopPhone = '',
    Uint8List? logo,
  }) => _with(
    sticker: this.sticker ?? sticker,
    shopName: this.shopName.isEmpty ? shopName : this.shopName,
    shopPhone: this.shopPhone.isEmpty ? shopPhone : this.shopPhone,
    logo: this.logo ?? logo,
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

/// What is picked when a sticker is printed from a record (owner,
/// 2026-12-24): which of the sticker's four designs, and how many copies.
/// Every copy carries the same label number.
class LabelPrintChoice {
  const LabelPrintChoice({this.design, this.copies = 1});

  /// 0 to 3; null: the primary design.
  final int? design;
  final int copies;

  /// The most copies one print sends: a long run would outlast the
  /// printer's wait (see `kBluetoothPrintTimeout`).
  static const int maxCopies = 10;

  int get safeCopies => copies.clamp(1, maxCopies);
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
