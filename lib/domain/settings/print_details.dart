/// WHAT THE SHOP PRINTS ON ITS PAPER, BESIDES ITS NAME
///
/// The French Mobiles web app keeps these in its settings (business hours,
/// the terms under a bill, the warranty wording, a watermark, the footer
/// message, the technician's title); this is the same set for this app, so a
/// shop can change what is printed without anybody editing the app.
///
/// **Nothing set means the standard wording.** A shop that never opens this
/// page prints exactly what it printed before. A text left empty, and a list
/// never saved, use the standard; a list saved empty prints none (the shop
/// meant it).
///
/// The shop's logo is not here: it is a picture, kept in its own small
/// document so the settings every phone listens to stay small.
library;

/// The terms under a bill (the web app's five lines).
const kStandardInvoiceTerms = [
  'Goods once sold will not be taken back.',
  'Warranty as per manufacturer terms only.',
  'Physical and liquid damage not covered under warranty.',
  'Please check all goods before leaving the shop.',
  'The shop will not be responsible for any data loss.',
];

/// The terms on a repair job sheet (the web app's three lines).
const kStandardServiceTerms = [
  'No warranty / guarantee for aftermarket spare parts, especially display '
      'components.',
  'The shop will not take responsibility for devices not collected within 30 '
      'days.',
  'By agreeing, you allow the shop to use your name, phone number and IMEI '
      'for customer support, service improvement and surveys, while keeping '
      'your data safe under privacy laws.',
];

/// What the seller declares when the shop buys a phone (the web app's nine
/// lines). In English on paper, whatever the app's language: the print font
/// has no Tamil or Hindi letters.
const kStandardPurchaseTerms = [
  'I am the lawful owner of the device described above and I am legally '
      'entitled to sell it.',
  'The device is not stolen or lost, has not been obtained by unlawful '
      'means, and is not the subject of any police complaint, FIR, or court '
      'proceeding.',
  'The device is free from any loan, EMI, hypothecation, insurance claim, or '
      'third-party claim.',
  'I have removed all my personal data, signed out of all accounts (Google / '
      'iCloud / Mi / Samsung and any others), and removed every screen lock '
      'and activation lock.',
  'I have handed over the device voluntarily for the amount stated above, '
      'and I confirm I have received that amount in full.',
  'Ownership of the device passes to the shop on receipt of the above '
      'payment. This is a final sale - once I hand over the device, it will '
      'not be returned to me under any circumstances, and there is no '
      'buy-back option.',
  'The shop may repair, refurbish, resell or otherwise deal with the device '
      'immediately after purchase, without any further notice or consent from '
      'me, and I will have no claim over it.',
  'I will indemnify the shop against any loss, claim, or legal action arising '
      'from any prior ownership of the device, any defect in title, or any '
      'use of the device before this sale.',
  'I have produced valid government photo identification, a copy of which is '
      'attached to this form.',
];

/// The warranty wording on a repair's final bill.
const kStandardRepairWarranty =
    'Mobile handsets and chargers are warranted for the period defined by '
    'their manufacturers. Physical and liquid damage is not covered under '
    'warranty.';

const kStandardFooter = 'Thank you for your business!';
const kStandardTechnicianLabel = 'Repair Engineer';

class PrintDetails {
  const PrintDetails({
    this.hours = '',
    this.watermark = '',
    this.showWatermark = true,
    this.footer = '',
    this.technicianLabel = '',
    this.warrantyText = '',
    this.invoiceTerms,
    this.serviceTerms,
    this.purchaseTerms,
  });

  /// "10:00 AM - 9:00 PM", printed under the address. Empty: not printed.
  final String hours;

  /// The word faintly across every page. Empty: the shop's name.
  final String watermark;

  /// Off: no watermark at all.
  final bool showWatermark;

  /// The line at the foot of a bill. Empty: [kStandardFooter].
  final String footer;

  /// What the person doing the repair is called on the job sheet
  /// ("Repair Engineer", "Technician"). Empty: [kStandardTechnicianLabel].
  final String technicianLabel;

  /// The warranty wording on a repair's final bill. Empty: standard.
  final String warrantyText;

  /// Null: the standard lines. An empty list: none.
  final List<String>? invoiceTerms;
  final List<String>? serviceTerms;
  final List<String>? purchaseTerms;

  String watermarkFor(String shopName) =>
      watermark.trim().isEmpty ? shopName : watermark.trim();
  String get footerText => footer.trim().isEmpty ? kStandardFooter : footer;
  String get technicianTitle => technicianLabel.trim().isEmpty
      ? kStandardTechnicianLabel
      : technicianLabel.trim();
  String get warranty =>
      warrantyText.trim().isEmpty ? kStandardRepairWarranty : warrantyText;
  List<String> get invoiceLines => invoiceTerms ?? kStandardInvoiceTerms;
  List<String> get serviceLines => serviceTerms ?? kStandardServiceTerms;
  List<String> get purchaseLines => purchaseTerms ?? kStandardPurchaseTerms;

  PrintDetails copyWith({
    String? hours,
    String? watermark,
    bool? showWatermark,
    String? footer,
    String? technicianLabel,
    String? warrantyText,
    List<String>? invoiceTerms,
    List<String>? serviceTerms,
    List<String>? purchaseTerms,
    bool resetInvoiceTerms = false,
    bool resetServiceTerms = false,
    bool resetPurchaseTerms = false,
  }) => PrintDetails(
    hours: hours ?? this.hours,
    watermark: watermark ?? this.watermark,
    showWatermark: showWatermark ?? this.showWatermark,
    footer: footer ?? this.footer,
    technicianLabel: technicianLabel ?? this.technicianLabel,
    warrantyText: warrantyText ?? this.warrantyText,
    invoiceTerms: resetInvoiceTerms
        ? null
        : (invoiceTerms ?? this.invoiceTerms),
    serviceTerms: resetServiceTerms
        ? null
        : (serviceTerms ?? this.serviceTerms),
    purchaseTerms: resetPurchaseTerms
        ? null
        : (purchaseTerms ?? this.purchaseTerms),
  );

  static PrintDetails fromMap(Object? raw) {
    if (raw is! Map) return const PrintDetails();
    String text(String key) => (raw[key] ?? '').toString().trim();
    List<String>? lines(String key) {
      final v = raw[key];
      if (v is! List) return null; // never saved: the standard
      return [
        for (final line in v)
          if (line.toString().trim().isNotEmpty) line.toString().trim(),
      ];
    }

    return PrintDetails(
      hours: text('hours'),
      watermark: text('watermark'),
      showWatermark: raw['showWatermark'] != false,
      footer: text('footer'),
      technicianLabel: text('technicianLabel'),
      warrantyText: text('warrantyText'),
      invoiceTerms: lines('invoiceTerms'),
      serviceTerms: lines('serviceTerms'),
      purchaseTerms: lines('purchaseTerms'),
    );
  }

  /// What is stored. A list never saved stays out of the map, so "standard"
  /// and "none" are different on disk too.
  Map<String, Object?> toMap() => {
    'hours': hours.trim(),
    'watermark': watermark.trim(),
    'showWatermark': showWatermark,
    'footer': footer.trim(),
    'technicianLabel': technicianLabel.trim(),
    'warrantyText': warrantyText.trim(),
    if (invoiceTerms != null) 'invoiceTerms': invoiceTerms,
    if (serviceTerms != null) 'serviceTerms': serviceTerms,
    if (purchaseTerms != null) 'purchaseTerms': purchaseTerms,
  };

  /// One line of a text box → the list it stands for: blank lines go, each
  /// line is trimmed.
  static List<String> linesOf(String text) => [
    for (final line in text.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
}
