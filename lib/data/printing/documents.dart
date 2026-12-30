/// THE PAPER
///
/// Ported from the French Mobiles Flutter port (`features/printing/
/// documents.dart`), which ported the web app's HTML bills to real PDFs, and
/// rewired to this app's records: one shop's `ServiceOrder`, `Sale` and
/// `SecondHandDevice`, with that shop's name at the top.
///
/// The documents go to the phone's own print dialog, which reaches a
/// Bluetooth thermal printer, a networked A4 printer, or the share sheet for
/// WhatsApp — what a shop actually has.
///
/// **English on paper, whatever the app's language.** The bundled print font
/// carries Latin letters and the rupee sign, not Tamil or Devanagari, so a
/// Tamil word would print as boxes. Customers' names and the shop's details
/// print as they were typed.
///
/// Building a document is plain Dart with no Flutter widgets, so every one of
/// them has a test that builds it.
library;

import 'dart:typed_data';

import 'package:barcode/barcode.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/common/dates.dart' show formatTime12;
import '../../domain/common/money.dart';
import '../../domain/attendance/attendance_rules.dart';
import '../../domain/attendance/salary.dart';
import '../../domain/customers/customer.dart' show kIdTypes;
import '../../domain/customers/id_proof.dart' show splitIdProof;
import '../../domain/inventory/second_hand_device.dart';
import '../../domain/expenses/expense.dart';
import '../../domain/reports/cash_book.dart';
import '../../domain/reports/position.dart';
import '../../domain/reports/sales_breakdown.dart';
import '../../domain/reports/shop_report.dart';
import '../../domain/sales/gst.dart';
import '../../domain/sales/card_charge.dart';
import '../../domain/sales/exchange.dart';
import '../../domain/sales/sale.dart';
import '../../domain/service/intake_condition.dart';
import '../../domain/service/service_order.dart';
import '../../domain/printing/label_design.dart';
import '../../domain/printing/print_look.dart';
import '../../domain/settings/print_details.dart';
import '../../domain/shops/shop.dart';
import '../signatures.dart';

pw.Font? _baseFont;
pw.Font? _boldFont;

/// Install the fonts the documents are drawn in. Called once at start-up.
void usePrintFonts({required pw.Font base, required pw.Font bold}) {
  _baseFont = base;
  _boldFont = bold;
}

/// Falls back to the PDF library's own font when none was installed (a test),
/// so a document never fails to build merely because a font is missing.
pw.ThemeData get _theme {
  if (_baseFont == null) return pw.ThemeData.base();
  return pw.ThemeData.withFont(
    base: _baseFont,
    bold: _boldFont ?? _baseFont,
    italic: _baseFont,
    boldItalic: _boldFont ?? _baseFont,
  );
}

/// What prints at the top of every page: the shop that is printing it, with
/// its logo and the wording it chose in Settings › Bill and print details.
class ShopHeader {
  const ShopHeader({
    required this.name,
    this.address = '',
    this.phone = '',
    this.gstin = '',
    this.gstRate = 0,
    this.details = const PrintDetails(),
    this.logo,
    this.look = const PrintLook(),
  });

  factory ShopHeader.fromShop(
    Shop shop, {
    PrintDetails details = const PrintDetails(),
    Uint8List? logo,
    PrintLook look = const PrintLook(),
  }) => ShopHeader(
    name: shop.name,
    address: shop.address,
    phone: shop.phone,
    gstin: shop.gstin,
    gstRate: shop.gstRate,
    details: details,
    logo: logo,
    look: look,
  );

  final String name;
  final String address;
  final String phone;
  final String gstin;

  /// See [Shop.gstRate]. A tax split prints only with a GSTIN as well.
  final num gstRate;

  /// Hours, terms, warranty wording, watermark, footer.
  final PrintDetails details;

  /// The shop's logo picture (JPEG), or null.
  final Uint8List? logo;

  /// The design this paper prints with (chosen on this phone).
  final PrintLook look;

  /// The line at the foot of a bill.
  String get footer => details.footerText;

  bool get chargesGst => gstin.isNotEmpty && gstRate > 0;

  ShopHeader copyWith({
    PrintDetails? details,
    Uint8List? logo,
    PrintLook? look,
  }) => ShopHeader(
    name: name,
    address: address,
    phone: phone,
    gstin: gstin,
    gstRate: gstRate,
    details: details ?? this.details,
    logo: logo ?? this.logo,
    look: look ?? this.look,
  );
}

String _date(DateTime? d) {
  if (d == null) return '-';
  final l = d.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  return '${two(l.day)}/${two(l.month)}/${l.year} '
      '${two(h)}:${two(l.minute)} ${l.hour < 12 ? 'AM' : 'PM'}';
}

String _dayOf(DateTime? d) {
  if (d == null) return '-';
  final l = d.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(l.day)}/${two(l.month)}/${l.year}';
}

String _timeOf(DateTime? d) {
  if (d == null) return '-';
  final l = d.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  return '${two(h)}:${two(l.minute)} ${l.hour < 12 ? 'AM' : 'PM'}';
}

const _small = pw.TextStyle(fontSize: 8);
final _bold8 = pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold);

// THE LOOK — the web app's printed layout (shop-name header with a rule
// under it, bordered panels, a blue table head, a "warranty terms" block, a
// signature line with a seal, and the copy marked in the corner), drawn here
// so a bill printed from the phone looks like the shop's paper bills.
// The colours are the app's own (AppTheme): the deep green as the brand, its
// soft green-greys for borders and bands, so paper and screen match.
/// The design being drawn. Set at the start of each document (see
/// [ShopHeader.look]); documents are drawn one at a time.
PrintLook _look = const PrintLook();

PdfColor _mix(int rgb, double white) {
  int c(int shift) {
    final v = (rgb >> shift) & 0xFF;
    return (v + (255 - v) * white).round();
  }

  return PdfColor.fromInt(0xFF000000 | (c(16) << 16) | (c(8) << 8) | c(0));
}

PdfColor get _brand => PdfColor.fromInt(0xFF000000 | _look.accent);
PdfColor get _hair => _look.accent == 0x000000
    ? const PdfColor.fromInt(0xFF9A9A9A)
    : const PdfColor.fromInt(0xFFD8DFD2); // AppTheme.borderSubtle
PdfColor get _soft => !_look.shaded
    ? PdfColors.white
    : _look.accent == 0x102418
    ? const PdfColor.fromInt(0xFFF3F6EF) // a light tint of AppTheme.page
    : _mix(_look.accent, 0.95);
PdfColor get _tint => !_look.shaded
    ? PdfColors.white
    : _look.accent == 0x102418
    ? const PdfColor.fromInt(0xFFE9F3DF) // a light tint of AppTheme.lime
    : _mix(_look.accent, 0.88);
const _muted = PdfColor.fromInt(0xFF566159); // AppTheme.textSecondary
const _paid = PdfColor.fromInt(0xFF065F46); // good
const _owed = PdfColor.fromInt(0xFFC62828); // AppTheme.danger

/// The page's own settings, with the shop's name faintly across it, as on
/// the web app's bills.
pw.PageTheme _pageTheme(
  ShopHeader shop, {
  PdfPageFormat format = PdfPageFormat.a4,
  double? margin,
}) => pw.PageTheme(
  pageFormat: format,
  margin: pw.EdgeInsets.all(margin ?? _look.margin.points),
  theme: _theme,
  buildBackground: !(shop.details.showWatermark && _look.showWatermark)
      ? null
      : (_) => pw.FullPage(
          ignoreMargins: true,
          child: pw.Center(
            child: pw.Transform.rotate(
              angle: -0.785,
              child: pw.Opacity(
                opacity: 0.06,
                child: pw.SizedBox(
                  width: 360,
                  child: pw.FittedBox(
                    child: pw.Text(
                      shop.details.watermarkFor(shop.name).toUpperCase(),
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        color: _brand,
                        fontSize: 60,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
);

/// What prints at the top of every page: the shop's name in the brand colour, its
/// address and phone, the document's title on the right ([meta] under it),
/// and a thick rule.
pw.Widget _header(
  ShopHeader shop,
  String title, {
  List<String> meta = const [],
}) {
  final contact = [
    if (shop.phone.isNotEmpty) 'Ph: ${shop.phone}',
    if (shop.gstin.isNotEmpty) 'GSTIN: ${shop.gstin}',
  ].join('  |  ');
  final style = _look.header;
  final onBand = style == HeaderStyle.band;
  final ink = onBand ? PdfColors.white : _brand;
  final sub = onBand ? PdfColors.white : _muted;
  final logo = shop.logo != null && _look.showLogo
      ? pw.SizedBox(
          width: style == HeaderStyle.simple ? 36 : 52,
          height: style == HeaderStyle.simple ? 36 : 52,
          child: pw.Image(pw.MemoryImage(shop.logo!), fit: pw.BoxFit.contain),
        )
      : null;
  final centered = style == HeaderStyle.centered;
  final simple = style == HeaderStyle.simple;

  pw.Widget lines() => pw.Column(
    crossAxisAlignment: centered
        ? pw.CrossAxisAlignment.center
        : pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        shop.name.toUpperCase(),
        textAlign: centered ? pw.TextAlign.center : pw.TextAlign.left,
        style: pw.TextStyle(
          fontSize: simple ? 14 : 17,
          fontWeight: pw.FontWeight.bold,
          color: ink,
        ),
      ),
      if (shop.address.isNotEmpty)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 2),
          child: pw.Text(
            shop.address,
            textAlign: centered ? pw.TextAlign.center : pw.TextAlign.left,
            style: pw.TextStyle(fontSize: 7.5, color: sub),
          ),
        ),
      if (contact.isNotEmpty)
        pw.Text(contact, style: pw.TextStyle(fontSize: 7.5, color: sub)),
      if (!simple && shop.details.hours.trim().isNotEmpty)
        pw.Text(
          'Hours: ${shop.details.hours.trim()}',
          style: pw.TextStyle(fontSize: 7.5, color: sub),
        ),
    ],
  );

  pw.Widget titleBlock({required bool right}) => pw.Column(
    crossAxisAlignment: right
        ? pw.CrossAxisAlignment.end
        : pw.CrossAxisAlignment.center,
    children: [
      pw.Text(
        title,
        textAlign: right ? pw.TextAlign.right : pw.TextAlign.center,
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: pw.FontWeight.bold,
          color: ink,
        ),
      ),
      for (final line in meta)
        pw.Text(
          line,
          textAlign: right ? pw.TextAlign.right : pw.TextAlign.center,
          style: pw.TextStyle(fontSize: 7.5, color: sub),
        ),
    ],
  );

  if (centered) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        if (logo != null) pw.Center(child: logo),
        if (logo != null) pw.SizedBox(height: 4),
        lines(),
        pw.SizedBox(height: 6),
        pw.Container(height: 1, color: _brand),
        pw.SizedBox(height: 4),
        titleBlock(right: false),
        pw.SizedBox(height: 8),
      ],
    );
  }

  final row = pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      if (logo != null) ...[logo, pw.SizedBox(width: 10)],
      pw.Expanded(child: lines()),
      pw.SizedBox(width: 12),
      pw.ConstrainedBox(
        constraints: const pw.BoxConstraints(maxWidth: 200),
        child: titleBlock(right: true),
      ),
    ],
  );

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      if (onBand)
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          color: _brand,
          child: row,
        )
      else
        row,
      pw.SizedBox(height: 6),
      if (!onBand) pw.Container(height: simple ? 0.8 : 2.5, color: _brand),
      pw.SizedBox(height: onBand ? 4 : 8),
    ],
  );
}

/// A bordered box with a small capital label: Billed To, Payment Details,
/// Issues Reported …
pw.Widget _panel(
  String label,
  List<pw.Widget> children, {
  PdfColor? fill,
  PdfColor? border,
}) => pw.Container(
  padding: const pw.EdgeInsets.all(7),
  decoration: pw.BoxDecoration(
    color: fill,
    border: pw.Border.all(color: border ?? _hair, width: 0.7),
  ),
  child: pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text(
        label.toUpperCase(),
        style: pw.TextStyle(
          fontSize: 6.5,
          fontWeight: pw.FontWeight.bold,
          color: _muted,
          letterSpacing: 0.8,
        ),
      ),
      pw.Container(
        height: 0.5,
        color: _hair,
        margin: const pw.EdgeInsets.only(top: 3, bottom: 4),
      ),
      ...children,
    ],
  ),
);

/// Two panels side by side, the way "Billed To" and "Payment Details" sit.
pw.Widget _twoPanels(pw.Widget left, pw.Widget right) => pw.Row(
  crossAxisAlignment: pw.CrossAxisAlignment.start,
  children: [
    pw.Expanded(child: left),
    pw.SizedBox(width: 6),
    pw.Expanded(child: right),
  ],
);

/// The grey band under the header: the number on the left, the date on the
/// right.
pw.Widget _metaBand(List<String> left, List<String> right) => pw.Container(
  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
  decoration: pw.BoxDecoration(
    color: _soft,
    border: pw.Border.all(color: _hair, width: 0.7),
  ),
  child: pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [for (final l in left) pw.Text(l, style: _small)],
      ),
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [for (final l in right) pw.Text(l, style: _small)],
      ),
    ],
  ),
);

/// A table with the coloured head the web bills have.
pw.Widget _brandTable({
  required List<String> headers,
  required List<List<String>> rows,
  Map<int, pw.TableColumnWidth>? widths,
  Set<int> rightAligned = const {},
}) => pw.TableHelper.fromTextArray(
  headers: headers,
  data: rows,
  headerStyle: pw.TextStyle(
    fontSize: 8,
    fontWeight: pw.FontWeight.bold,
    color: PdfColors.white,
  ),
  headerDecoration: pw.BoxDecoration(color: _brand),
  cellStyle: _small,
  cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
  border: pw.TableBorder.all(color: _hair, width: 0.6),
  oddRowDecoration: pw.BoxDecoration(color: _soft),
  columnWidths: widths,
  headerAlignments: {
    for (var i = 0; i < headers.length; i++)
      i: rightAligned.contains(i)
          ? pw.Alignment.centerRight
          : pw.Alignment.centerLeft,
  },
  cellAlignments: {for (final i in rightAligned) i: pw.Alignment.centerRight},
);

/// The big line at the foot of the totals: white on the brand colour.
pw.Widget _netTotal(String label, String value) => pw.Container(
  padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 5),
  color: _brand,
  child: pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [
      pw.Text(
        label,
        style: pw.TextStyle(
          fontSize: 10.5,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
      ),
      pw.Text(
        value,
        style: pw.TextStyle(
          fontSize: 10.5,
          fontWeight: pw.FontWeight.bold,
          color: PdfColors.white,
        ),
      ),
    ],
  ),
);

/// "WARRANTY TERMS & CONDITIONS" and the lines under it.
pw.Widget _termsBlock(String title, List<String> lines) => !_look.showTerms
    ? pw.SizedBox()
    : pw.Container(
        padding: const pw.EdgeInsets.all(7),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _hair, width: 0.7),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(
                fontSize: 8,
                fontWeight: pw.FontWeight.bold,
                color: _brand,
              ),
            ),
            pw.Container(
              height: 0.5,
              color: _hair,
              margin: const pw.EdgeInsets.only(top: 3, bottom: 4),
            ),
            for (final line in lines)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 2),
                child: pw.Text(
                  '•  $line',
                  style: const pw.TextStyle(fontSize: 7, color: _muted),
                ),
              ),
          ],
        ),
      );

/// The signature at the foot: the customer's line on the left, the shop's
/// seal and authorised signature on the right, the copy marked beneath.
pw.Widget _signatures({
  required String customerLabel,
  required String customerNote,
  required ShopHeader shop,
  String rightLabel = 'Authorised Signature',
  String rightName = '',
  bool seal = true,
  String copy = 'Original Copy',
}) => pw.Column(
  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
  children: [
    pw.Container(height: 1.5, color: _brand),
    pw.SizedBox(height: 6),
    pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(customerLabel, style: _bold8),
            pw.SizedBox(height: 26),
            pw.Container(width: 150, height: 0.7, color: PdfColors.black),
            pw.SizedBox(height: 2),
            pw.Text(
              customerNote,
              style: const pw.TextStyle(fontSize: 6.5, color: _muted),
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Text(rightName.isEmpty ? shop.name : rightName, style: _bold8),
            pw.SizedBox(height: 3),
            if (seal)
              pw.Container(
                width: 52,
                height: 52,
                alignment: pw.Alignment.center,
                decoration: pw.BoxDecoration(
                  shape: pw.BoxShape.circle,
                  border: pw.Border.all(color: _hair, width: 0.7),
                ),
                child: pw.Text(
                  'SEAL',
                  style: pw.TextStyle(fontSize: 6, color: _hair),
                ),
              )
            else
              pw.SizedBox(height: 26),
            pw.SizedBox(height: 3),
            pw.Text(
              rightLabel,
              style: const pw.TextStyle(fontSize: 6.5, color: _muted),
            ),
          ],
        ),
      ],
    ),
    pw.SizedBox(height: 6),
    pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        copy,
        style: pw.TextStyle(
          fontSize: 7,
          fontStyle: pw.FontStyle.italic,
          color: PdfColors.grey600,
        ),
      ),
    ),
  ],
);

pw.Widget _row(String label, String value, {double labelWidth = 92}) =>
    pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 3),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: labelWidth,
            child: pw.Text(label, style: _small),
          ),
          pw.Expanded(
            child: pw.Text(value.trim().isEmpty ? '-' : value, style: _bold8),
          ),
        ],
      ),
    );

/// Fields two to a line, each "label ........ value" with a dotted line under
/// the value, as the shop's paper declaration always was. A blank value stays
/// a ruled blank to fill in by hand.
pw.Widget _grid(List<(String, String)> cells) {
  pw.Widget cell((String, String) c) => pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 3),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Text('${c.$1}  ', style: _small),
        pw.Expanded(
          child: pw.Container(
            height: 11,
            alignment: pw.Alignment.bottomLeft,
            decoration: const pw.BoxDecoration(
              border: pw.Border(
                bottom: pw.BorderSide(color: PdfColors.grey500, width: 0.5),
              ),
            ),
            child: pw.Text(c.$2.trim(), style: _bold8, maxLines: 1),
          ),
        ),
      ],
    ),
  );
  return pw.Column(
    children: [
      for (var i = 0; i < cells.length; i += 2)
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Expanded(child: cell(cells[i])),
            pw.SizedBox(width: 14),
            pw.Expanded(
              child: i + 1 < cells.length ? cell(cells[i + 1]) : pw.SizedBox(),
            ),
          ],
        ),
    ],
  );
}

/// One field across the whole width (an address is long).
pw.Widget _gridFull(String label, String value) => pw.Padding(
  padding: const pw.EdgeInsets.only(bottom: 3),
  child: pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.end,
    children: [
      pw.Text('$label  ', style: _small),
      pw.Expanded(
        child: pw.Container(
          constraints: const pw.BoxConstraints(minHeight: 11),
          alignment: pw.Alignment.bottomLeft,
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(color: PdfColors.grey500, width: 0.5),
            ),
          ),
          child: pw.Text(value.trim(), style: _bold8),
        ),
      ),
    ],
  ),
);

pw.Widget _totalRow(String label, String value, {bool bold = false}) {
  final style = pw.TextStyle(
    fontSize: 9,
    fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
  );
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 2),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // A long name takes a second line; it ran off the paper and took
        // the amount with it (R-153).
        pw.Expanded(child: pw.Text(label, style: style)),
        pw.SizedBox(width: 8),
        pw.Text(value, style: style),
      ],
    ),
  );
}

pw.Widget _section(String title) => pw.Padding(
  padding: const pw.EdgeInsets.only(top: 8, bottom: 3),
  child: pw.Text(
    title,
    style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
  ),
);

/// THE JOB CARD — what goes onto the bench with the phone: what is wrong,
/// how to open it, and what must be checked before it goes back.
///
/// The PIN or pattern prints only when [includeLock] is true: a job card can
/// be left lying on the counter, and the customer may not want their PIN on
/// it.
Future<Uint8List> buildJobCardPdf({
  required ServiceOrder order,
  required ShopHeader shop,
  List<String> checklist = const [],
  bool includeLock = true,
  String technicianLabel = '',
  List<ServiceOrder> visit = const [],
  List<String> terms = const [],
}) {
  _look = shop.look;
  final doc = pw.Document(
    theme: _theme,
    title: 'Job card ${order.orderNumber}',
  );
  // Several phones from one customer: one card per phone, in one print.
  final jobs = visit.length > 1 ? visit : [order];
  for (final (n, job) in jobs.indexed) {
    _addJobCardPage(
      doc,
      job,
      shop: shop,
      checklist: checklist,
      includeLock: includeLock,
      technicianLabel: technicianLabel.isEmpty
          ? shop.details.technicianTitle
          : technicianLabel,
      terms: terms.isNotEmpty ? terms : shop.details.serviceLines,
      visitNote: jobs.length > 1
          ? 'Phone ${n + 1} of ${jobs.length} in this visit: '
                '${[for (final o in jobs) o.orderNumber].join(', ')}'
          : null,
    );
  }
  return doc.save();
}

void _addJobCardPage(
  pw.Document doc,
  ServiceOrder order, {
  required ShopHeader shop,
  required List<String> checklist,
  required bool includeLock,
  required String technicianLabel,
  required List<String> terms,
  String? visitNote,
}) {
  final hasLock = order.lockType.isNotEmpty && order.lockType != 'None';
  final problem = [
    if (order.complaints.isNotEmpty) order.complaints.join(', '),
    if (order.complaintNotes.isNotEmpty) order.complaintNotes,
  ].join('\n').ifEmpty('-');
  final untested = untestedNote(order);
  doc.addPage(
    pw.Page(
      pageTheme: _pageTheme(
        shop,
        format: PdfPageFormat.a5,
        margin: _look.margin.points - 6,
      ),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          // A very full card (long notes, many checks, the shop's own terms)
          // is drawn a little smaller: one page that ran over used to lose
          // the customer's signature off its foot.
          pw.Expanded(
            child: pw.LayoutBuilder(
              builder: (_, room) => pw.FittedBox(
                fit: pw.BoxFit.scaleDown,
                alignment: pw.Alignment.topCenter,
                child: pw.SizedBox(
                  width: room!.maxWidth,
                  child: pw.Column(
                    mainAxisSize: pw.MainAxisSize.min,
                    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                    children: [
                      _header(
                        shop,
                        'Receipt / Job Sheet',
                        meta: [
                          'Order: ${order.orderNumber}',
                          _date(order.receivedAt),
                        ],
                      ),
                      if (visitNote != null)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(bottom: 4),
                          child: pw.Text(visitNote, style: _bold8),
                        ),
                      _twoPanels(
                        _panel('Customer', [
                          pw.Text(
                            order.customerName.isEmpty
                                ? '-'
                                : order.customerName,
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          if (order.customerPhone.isNotEmpty)
                            pw.Text(
                              'Ph: ${order.customerPhone}',
                              style: _small,
                            ),
                          if (order.customerAddress.isNotEmpty)
                            pw.Text(order.customerAddress, style: _small),
                        ]),
                        _panel('Product', [
                          pw.Text(
                            order.device.isEmpty ? '-' : order.device,
                            style: pw.TextStyle(
                              fontSize: 9,
                              fontWeight: pw.FontWeight.bold,
                            ),
                          ),
                          if (order.model.isEmpty && order.modelNotSure)
                            pw.Text('Model: not sure', style: _small),
                          if (order.imei.isNotEmpty)
                            pw.Text('IMEI: ${order.imei}', style: _small)
                          else if (untested != null)
                            pw.Text('IMEI: not read yet', style: _small),
                          if (_laptopSpec(order).isNotEmpty)
                            pw.Text(_laptopSpec(order), style: _small),
                          if (hasLock)
                            pw.Text(
                              includeLock && order.lockValue.isNotEmpty
                                  ? 'Lock: ${order.lockType} — ${order.lockValue}'
                                  : 'Lock: ${order.lockType}',
                              style: _small,
                            ),
                          if (order.accessories.isNotEmpty)
                            pw.Text(
                              'With the device: ${order.accessories.join(', ')}',
                              style: _small,
                            ),
                        ]),
                      ),
                      pw.SizedBox(height: 6),
                      _panel('Nature of Complaint', [
                        pw.Text(problem, style: _small),
                      ]),
                      if (untested != null) ...[
                        pw.SizedBox(height: 6),
                        pw.Container(
                          padding: const pw.EdgeInsets.all(6),
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(
                              color: PdfColors.black,
                              width: 1,
                            ),
                          ),
                          child: pw.RichText(
                            text: pw.TextSpan(
                              text: '${untested.$1} ',
                              style: _bold8,
                              children: [
                                pw.TextSpan(
                                  text: untested.$2,
                                  style: _small.copyWith(
                                    fontWeight: pw.FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      pw.SizedBox(height: 6),
                      _twoPanels(
                        _panel('Promised', [
                          pw.Text(
                            _date(order.expectedCompletionAt),
                            style: _bold8,
                          ),
                        ]),
                        _panel(technicianLabel, [
                          pw.Text(
                            _workedBy(order).isEmpty ? '-' : _workedBy(order),
                            style: _bold8,
                          ),
                        ]),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Container(
                        padding: const pw.EdgeInsets.all(7),
                        decoration: pw.BoxDecoration(
                          color: _soft,
                          border: pw.Border.all(color: _brand, width: 1),
                        ),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Estimated Amount', style: _bold8),
                            pw.Text(
                              order.advancePaid > 0
                                  ? '${rupees(order.estimatedPrice)}   (Advance '
                                        '${rupees(order.advancePaid)}'
                                        '${advanceCardCharge(order) > 0 ? ' + card charge ${rupees(advanceCardCharge(order))}' : ''}'
                                        ' · Balance '
                                        '${rupees(order.toCollect)})'
                                  : rupees(order.estimatedPrice),
                              style: pw.TextStyle(
                                fontSize: 10,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (checklist.isNotEmpty) ...[
                        pw.SizedBox(height: 6),
                        _panel('Before handing back', [
                          pw.Wrap(
                            spacing: 10,
                            runSpacing: 2,
                            children: [
                              for (final item in checklist)
                                pw.Text(
                                  '[  ] $item',
                                  style: const pw.TextStyle(fontSize: 7),
                                ),
                            ],
                          ),
                        ]),
                      ],
                      pw.SizedBox(height: 6),
                      if (terms.isNotEmpty)
                        _termsBlock(
                          'Terms, Conditions & Privacy Policy',
                          terms,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _signatures(
            customerLabel: 'Customer Signature:',
            customerNote: 'I agree to the above terms and conditions',
            shop: shop,
            rightName: _workedBy(order).isEmpty
                ? technicianLabel
                : '$technicianLabel: ${_workedBy(order)}',
            rightLabel: 'For ${shop.name}',
            seal: false,
            copy: 'Customer Copy',
          ),
        ],
      ),
    ),
  );
}

/// What the customer is told, in print, about a phone that came in dead or
/// with nothing on its display. Null for every other phone.
(String, String)? untestedNote(ServiceOrder order) => switch (order.condition) {
  kIntakeDead => (
    'Dead when received.',
    'Screen, camera, sound and other parts could not be tested. Other faults '
        'may show after it turns on. We will ask you before any extra cost.',
  ),
  kIntakeNoDisplay => (
    'No display when received.',
    'Touch, camera and other parts could not be tested. Other faults may '
        'show once the display works. We will ask you before any extra cost.',
  ),
  _ => null,
};

/// What the seller's declaration says about a phone bought dead or with
/// nothing on its display: why its IMEI is not there. Null for every other.
String? boughtUntested(SecondHandDevice d, {bool short = false}) {
  final what = switch (d.cameIn) {
    kIntakeDead => 'Dead',
    kIntakeNoDisplay => 'No display',
    _ => null,
  };
  if (what == null || short) return what;
  return d.imei.isEmpty
      ? '$what. The IMEI could not be read from the phone.'
      : '$what. Its parts could not be tested.';
}

/// HOW A BILL WAS PAID, LINE BY LINE, FOR THE PRINTED BILL (S7)
///
/// Each way the counter money came in (each part of a split), the wallet,
/// each balance collected later with its day, and what is still on credit.
/// Not for a financed bill, which prints its own box.
List<(String, String)> billPaymentLines(Sale sale) {
  final out = <(String, String)>[];
  final split = sale.paidBy ?? const <String, num>{};
  if (split.isNotEmpty) {
    for (final e in split.entries) {
      // What the card paid, its charge with it (owner, 2026-12-22).
      final paid = e.key == 'Card' ? e.value + sale.cardCharge : e.value;
      if (paid > 0) out.add((e.key, rupees(paid)));
    }
  } else {
    // A bill written before the split was kept: the counter money less
    // what was collected later, under the bill's method.
    final atCounter = sale.counterPaid - sale.collectedLater;
    if (atCounter > 0) out.add((sale.paymentMethod, rupees(atCounter)));
  }
  if (sale.walletUsed > 0) out.add(('Wallet', rupees(sale.walletUsed)));
  if (sale.exchangePays > 0) {
    out.add(('Exchange: ${sale.exchange!.title}', rupees(sale.exchangePays)));
  }
  // Paid on a repair on this bill before it was handed back.
  if (sale.repairAdvance > 0) {
    out.add(('Advance paid on the repair', rupees(sale.repairAdvance)));
  }
  for (final c in sale.collections) {
    out.add((
      'Paid later',
      '${rupees(c.withCharge)} ${c.method}'
          '${c.at == null ? '' : ' on ${_dayOf(c.at)}'}',
    ));
  }
  if (sale.balanceDue > 0) out.add(('Credit', rupees(sale.balanceDue)));
  return out;
}

/// The card charge under a bill's total: a line for each card and rate,
/// then the total with it. Nothing when no card charge was taken.
List<pw.Widget> _cardChargeRows(List<CardChargeLine> lines, num total) => [
  if (lines.isNotEmpty) ...[
    pw.SizedBox(height: 2),
    for (final l in lines)
      _totalRow(
        'Card charge (${l.kind} card ${pctText(l.pct)}%)',
        rupees(l.amount),
      ),
    _netTotal(
      'Total + Card Charge',
      rupees(roundMoney(lines.fold<num>(total, (t, l) => t + l.amount))),
    ),
  ],
];

/// What a cancelled bill's paper says went back: how much, how and when,
/// the wallet part, and what the shop kept. Empty for a bill that stands.
List<(String, String)> cancelledBillLines(Sale sale) {
  if (!sale.cancelled) return const [];
  final back = sale.refund;
  final kept = sale.keptOnReturn ?? 0;
  final toWallet = sale.customerId != null ? sale.walletUsed : 0;
  return [
    if (back != null)
      (
        'Refunded',
        [
          rupees(back.amount),
          if (back.amount > 0)
            back.method == 'Wallet' ? 'to wallet' : back.method,
          if (back.at != null) _dayOf(back.at),
        ].join(' · '),
      ),
    if (toWallet > 0) ('To wallet', rupees(toWallet)),
    if (kept > 0) ('Shop kept', rupees(kept)),
    if (sale.exchange case final old?)
      if (sale.completedAt != null)
        (
          'Old phone',
          old.onCancel == kExchangeReturned
              ? '${old.title} given back'
              : '${old.title} kept by the shop',
        ),
  ];
}

/// The money rows of one bill for a visit, above its total: the discount,
/// then each way it was paid. With [visitGivenBack] they add up to what is
/// left to pay (B-17).
List<(String, num)> visitPaidLines(List<ServiceOrder> orders) {
  num sum(num Function(ServiceOrder o) of) =>
      roundMoney(orders.fold<num>(0, (t, o) => t + of(o)));
  final total = sum(billCharge);
  final discount = sum((o) => o.discount);
  return [
    if (discount > 0) ...[
      ('Service charge', roundMoney(total + discount)),
      ('Discount', -discount),
    ],
    for (final (what, amount) in [
      ('Less advance', sum((o) => o.advancePaid)),
      ('Paid from wallet', sum((o) => o.walletUsed)),
      ('Paid at pickup', sum(paidAtPickup)),
      ('Paid since pickup', sum(paidAfterPickup)),
    ])
      if (amount > 0) (what, -amount),
  ];
}

/// What went back to the customer on a visit's bill, phone by phone: the
/// advance of one returned unrepaired is not hidden by the other's charge.
List<(String, num)> visitGivenBack(List<ServiceOrder> orders) {
  num sum(bool returned) => roundMoney(
    orders
        .where((o) => (o.status == 'Returned') == returned)
        .map((o) => o.advancePaid - billCharge(o))
        .where((over) => over > 0)
        .fold<num>(0, (t, over) => t + over),
  );
  return [
    if (sum(true) > 0) ('Advance given back', sum(true)),
    if (sum(false) > 0) ('Change given back', sum(false)),
  ];
}

/// [billPaymentLines] without the credit line.
List<(String, String)> _paidParts(Sale sale) => [
  for (final line in billPaymentLines(sale))
    if (line.$1 != 'Credit') line,
];

/// The one line under the amount in words: how the bill was paid.
String billPaymentInfo(Sale sale) {
  if (sale.isFinanced) return '${sale.paymentMethod} ${rupees(sale.total)}';
  // Cancelled: nothing is still owed on credit.
  final lines = sale.cancelled ? _paidParts(sale) : billPaymentLines(sale);
  if (sale.cancelled && lines.isEmpty) return 'Nothing paid';
  if (lines.isEmpty) return '${sale.paymentLabel} ${rupees(sale.total)}';
  return [for (final (what, amount) in lines) '$what $amount'].join(', ');
}

/// THE BILL — a sale, with its lines, its discount, what was paid, and the
/// amount in words.
Future<Uint8List> buildInvoicePdf({
  required Sale sale,
  required ShopHeader shop,
  List<String> terms = const [],
}) {
  _look = shop.look;
  final doc = pw.Document(theme: _theme, title: 'Bill ${sale.invoiceNumber}');
  final totals = sale.totals;
  final when = sale.completedAt ?? sale.createdAt;
  doc.addPage(
    pw.MultiPage(
      pageTheme: _pageTheme(shop),
      build: (_) => [
        _header(
          shop,
          sale.cancelled
              ? 'BILL — CANCELLED'
              : (shop.chargesGst ? 'TAX INVOICE' : 'BILL'),
        ),
        _metaBand(
          [
            'Invoice No: ${sale.invoiceNumber}',
            'Invoice Time: ${_timeOf(when)}',
          ],
          [
            'Invoice Date: ${_dayOf(when)}',
            if (sale.soldBy.isNotEmpty) 'Salesperson: ${sale.soldBy}',
          ],
        ),
        pw.SizedBox(height: 6),
        _twoPanels(
          _panel('Billed To', [
            pw.Text(
              // A walk-in sale: nobody named (the paper is in English).
              sale.noCustomer
                  ? 'Walk-in'
                  : sale.customerName.isEmpty
                  ? '-'
                  : sale.customerName,
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
            if (sale.customerAddress.isNotEmpty)
              pw.Text(sale.customerAddress, style: _small),
            if (sale.customerPhone.isNotEmpty)
              pw.Text('Ph: ${sale.customerPhone}', style: _small),
          ]),
          _panel('Payment Details', [
            // "Credit" when nothing was paid, "Split" with each part below.
            _row('Method', sale.paymentLabel, labelWidth: 70),
            if (sale.isFinanced) ...[
              if (sale.financeRef.isNotEmpty)
                _row('Loan / App No', sale.financeRef, labelWidth: 70),
              _row('Down Payment', rupees(sale.amountPaid), labelWidth: 70),
              _row(
                'Financed',
                rupees(sale.total - sale.amountPaid),
                labelWidth: 70,
              ),
              if (!sale.cancelled)
                pw.Text(
                  'PAID VIA FINANCE',
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                    color: _paid,
                  ),
                ),
            ] else ...[
              // With any card charge: what the customer handed over.
              _row('Amount Paid', rupees(sale.paidWithCharge), labelWidth: 70),
              // Each way it came in, collected later included (S7), when
              // there is more than one. The credit left is said just below.
              if (_paidParts(sale).length > 1)
                for (final (what, amount) in _paidParts(sale))
                  _row(what, amount, labelWidth: 70),
              // Cancelled: nothing is owed or "fully paid"; what went back is
              // said below (B-18).
              if (sale.cancelled)
                pw.SizedBox()
              else if (sale.balanceDue > 0)
                pw.Text(
                  'Balance Due: ${rupees(sale.balanceDue)}',
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                    color: _owed,
                  ),
                )
              else
                pw.Text(
                  'FULLY PAID',
                  style: pw.TextStyle(
                    fontSize: 8,
                    fontWeight: pw.FontWeight.bold,
                    color: _paid,
                  ),
                ),
            ],
            for (final (what, amount) in cancelledBillLines(sale))
              _row(what, amount, labelWidth: 70),
          ]),
        ),
        pw.SizedBox(height: 8),
        _brandTable(
          headers: const [
            'S.No',
            'Particulars',
            'Qty',
            'Rate',
            'Discount',
            'Amount',
          ],
          rightAligned: const {2, 3, 4, 5},
          widths: {
            0: const pw.FixedColumnWidth(30),
            1: const pw.FlexColumnWidth(),
            2: const pw.FixedColumnWidth(32),
            3: const pw.FixedColumnWidth(62),
            4: const pw.FixedColumnWidth(56),
            5: const pw.FixedColumnWidth(68),
          },
          rows: [
            for (final (n, item) in sale.items.indexed)
              [
                '${n + 1}',
                [
                  item.description,
                  if ((item.imei ?? '').isNotEmpty) 'IMEI No: ${item.imei}',
                ].join('\n'),
                '${item.effectiveQuantity}',
                formatIndianNumber(item.unitPrice),
                item.discount > 0 ? formatIndianNumber(item.discount) : '-',
                formatIndianNumber(item.total),
              ],
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.SizedBox(
            width: 230,
            child: pw.Column(
              children: [
                if (totals.discount > 0) ...[
                  _totalRow('Before discount', rupees(totals.gross)),
                  _totalRow('Discount', '- ${rupees(totals.discount)}'),
                  // Of which on the whole bill, with why (B8).
                  if (sale.billDiscount > 0)
                    _totalRow(
                      sale.billDiscountReason.isEmpty
                          ? 'of which on the bill'
                          : 'of which on the bill (${sale.billDiscountReason})',
                      '- ${rupees(sale.billDiscount)}',
                    ),
                ],
                if (sale.walletUsed > 0)
                  _totalRow('From wallet', rupees(sale.walletUsed)),
                if (sale.repairAdvance > 0)
                  _totalRow(
                    'Advance paid on the repair',
                    '- ${rupees(sale.repairAdvance)}',
                  ),
                ..._gstRows(
                  shop.chargesGst
                      ? gstInclusive(
                          taxableAmountOf(sale),
                          shop.gstRate,
                          interState: sale.interState,
                        )
                      : null,
                ),
                pw.SizedBox(height: 2),
                _netTotal('Net Total', rupees(totals.total)),
                // The old phone they gave, and what was left to pay.
                if (sale.exchange case final old?) ...[
                  _totalRow(
                    'Exchange: ${old.title}'
                        '${old.imei.isEmpty ? '' : '\nIMEI ${old.imei}'}',
                    '- ${rupees(old.value)}',
                  ),
                  sale.exchangeExtra > 0
                      ? _totalRow(
                          'Given to the customer'
                          '${old.extraWay.isEmpty ? '' : ' (${old.extraWay})'}',
                          rupees(sale.exchangeExtra),
                        )
                      : _totalRow(
                          'Customer pays',
                          rupees(
                            roundMoney(
                              totals.total -
                                  sale.repairAdvance -
                                  sale.exchangePays,
                            ),
                          ),
                        ),
                ],
                // Paid by card (owner, 2026-12-22): the charge on its own
                // line, no GST on it, and what the customer paid with it.
                ..._cardChargeRows(sale.cardChargeLines, totals.total),
              ],
            ),
          ),
        ),
        // Financed (B10): who lent it, the loan number, what was put down,
        // and what the finance company pays.
        if (sale.isFinanced) ...[
          pw.SizedBox(height: 8),
          pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              color: _tint,
              border: pw.Border.all(color: _brand, width: 1.2),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'FINANCED BY',
                      style: pw.TextStyle(
                        fontSize: 6.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _muted,
                        letterSpacing: 0.8,
                      ),
                    ),
                    pw.Text(
                      sale.paymentMethod.toUpperCase(),
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                        color: _brand,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    if (sale.financeRef.isNotEmpty)
                      pw.Text(
                        'Loan / App No: ${sale.financeRef}',
                        style: _bold8,
                      ),
                    pw.Text(
                      'Down Payment ${rupees(sale.amountPaid)}'
                      '${sale.cardCharge > 0 ? ' + card charge ${rupees(sale.cardCharge)}' : ''}  ·  '
                      'Financed ${rupees(sale.total - sale.amountPaid)}',
                      style: _small,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        pw.SizedBox(height: 8),
        pw.Container(
          padding: const pw.EdgeInsets.all(7),
          decoration: pw.BoxDecoration(
            color: _soft,
            border: pw.Border.all(color: _hair, width: 0.7),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Amount in Words: ${amountInWords(totals.total)}',
                style: _bold8,
              ),
              pw.Text('Payment Info: ${billPaymentInfo(sale)}', style: _small),
              if (totals.discount > 0)
                pw.Text(
                  'Discount Applied: ${rupees(totals.discount)}',
                  style: _small,
                ),
            ],
          ),
        ),
        if (shop.chargesGst && hasMarginSchemeLines(sale))
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 3),
            child: pw.Text(
              'Used handsets: GST under the margin scheme, not shown as tax on '
              'this bill.',
              style: const pw.TextStyle(fontSize: 6.5),
            ),
          ),
        pw.SizedBox(height: 8),
        if ((terms.isNotEmpty ? terms : shop.details.invoiceLines).isNotEmpty)
          _termsBlock(
            'WARRANTY TERMS & CONDITIONS',
            terms.isNotEmpty ? terms : shop.details.invoiceLines,
          ),
        pw.SizedBox(height: 14),
        _signatures(
          customerLabel: "Customer's Signature:",
          customerNote: 'Goods received in good condition',
          shop: shop,
        ),
        pw.SizedBox(height: 4),
        pw.Text(shop.footer, style: const pw.TextStyle(fontSize: 7)),
      ],
    ),
  );
  return doc.save();
}

/// THE FINAL BILL — what the customer is handed with their repaired phone,
/// and signs to say they have it back.
Future<Uint8List> buildFinalBillPdf({
  required ServiceOrder order,
  required ShopHeader shop,
}) {
  _look = shop.look;
  final doc = pw.Document(
    theme: _theme,
    title: 'Final bill ${order.orderNumber}',
  );
  // What was actually charged, once it is known; the estimate until then.
  // A phone returned unrepaired: only what was kept of the advance.
  final total = billCharge(order);
  final returned = order.status == 'Returned';
  final warranty = order.warrantyUntil == null
      ? shop.details.warranty
      : 'Repair warranty: ${order.warrantyDays} days, until '
            '${_dayOf(order.warrantyUntil)}. It covers the work done on this '
            'bill. ${shop.details.warranty}';
  doc.addPage(
    pw.MultiPage(
      pageTheme: _pageTheme(shop),
      build: (_) => [
        _header(
          shop,
          shop.chargesGst ? 'SERVICE TAX INVOICE' : 'FINAL SERVICE BILL',
          meta: ['Order: ${order.orderNumber}', _date(order.receivedAt)],
        ),
        _twoPanels(
          _panel('Customer', [
            pw.Text(
              order.customerName.isEmpty ? '-' : order.customerName,
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
            if (order.customerPhone.isNotEmpty)
              pw.Text('Ph: ${order.customerPhone}', style: _small),
            if (order.customerAddress.isNotEmpty)
              pw.Text(order.customerAddress, style: _small),
          ]),
          _panel('Product', [
            pw.Text(
              order.device.isEmpty ? '-' : order.device,
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
            ),
            if (order.imei.isNotEmpty)
              pw.Text('IMEI: ${order.imei}', style: _small),
            if (_laptopSpec(order).isNotEmpty)
              pw.Text(_laptopSpec(order), style: _small),
            if (_workedBy(order).isNotEmpty)
              pw.Text('Technician: ${_workedBy(order)}', style: _small),
            pw.Text(
              'Completion Date: ${_date(order.completedAt)}',
              style: _small,
            ),
          ]),
        ),
        pw.SizedBox(height: 8),
        // What the customer came in with is the complaint, not the work
        // (report 2 #23); the parts fitted follow it.
        _twoPanels(
          _panel('Issues Reported', [
            for (final complaint in order.complaints)
              pw.Text('•  $complaint', style: _small),
            if (order.complaintNotes.isNotEmpty)
              pw.Text('•  ${order.complaintNotes}', style: _small),
            if (order.complaints.isEmpty && order.complaintNotes.isEmpty)
              pw.Text('-', style: _small),
          ]),
          _panel('Work Done / Solution', [
            if (returned)
              pw.Text('Returned unrepaired.', style: _small)
            else if (order.partsUsed.isEmpty)
              pw.Text('Service completed successfully.', style: _small)
            else
              for (final part in order.partsUsed)
                pw.Text(
                  '•  ${part.name} × ${part.quantity} fitted',
                  style: _small,
                ),
          ]),
        ),
        pw.SizedBox(height: 8),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.SizedBox(
            width: 250,
            child: _panel('Payment Summary', [
              // A discount at hand-over: the charge before it, then the
              // discount, so the bill shows what came off.
              if (order.discount > 0) ...[
                _totalRow(
                  'Service charge',
                  rupees(roundMoney(total + order.discount)),
                ),
                _totalRow(
                  order.discountReason.isEmpty
                      ? 'Discount'
                      : 'Discount (${order.discountReason})',
                  '- ${rupees(order.discount)}',
                ),
              ] else
                _totalRow('Service charge', rupees(total)),
              if (order.advancePaid > 0)
                _totalRow('Advance paid', '- ${rupees(order.advancePaid)}'),
              if (order.walletUsed > 0)
                _totalRow('Paid from wallet', '- ${rupees(order.walletUsed)}'),
              // Paid at the counter that day, and since: both are out of the
              // balance, so both are on the bill (else it asks for them twice).
              // Paid in two ways at pickup (owner, 2026-12-22): one line
              // per way, same total.
              if (order.pickupParts.isNotEmpty)
                for (final part in order.pickupParts)
                  _totalRow(
                    'Paid at pickup (${part.method})',
                    '- ${rupees(part.amount)}',
                  )
              else if (paidAtPickup(order) > 0)
                _totalRow('Paid at pickup', '- ${rupees(paidAtPickup(order))}'),
              if (paidAfterPickup(order) > 0)
                _totalRow(
                  'Paid since pickup',
                  '- ${rupees(paidAfterPickup(order))}',
                ),
              ..._gstRows(
                shop.chargesGst ? gstInclusive(total, shop.gstRate) : null,
              ),
              pw.SizedBox(height: 2),
              _netTotal('Total Amount', rupees(total)),
              // Paid by card (owner, 2026-12-22): the charge on
              // top, on its own line, no GST on it.
              ..._cardChargeRows(repairCardCharges(order), total),
              pw.SizedBox(height: 4),
              // More was paid in advance than the charge: the bill says the
              // difference went back, so it adds up. On a phone returned
              // unrepaired that is the advance refunded.
              if (order.advancePaid > total)
                _totalRow(
                  returned ? 'Advance given back' : 'Change given back',
                  rupees(order.advancePaid - total),
                  bold: true,
                )
              else if (billBalanceDue(order) > 0)
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Balance Due', style: _bold8),
                    pw.Text(
                      rupees(billBalanceDue(order)),
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: _owed,
                      ),
                    ),
                  ],
                )
              else
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Status', style: _bold8),
                    pw.Text(
                      'FULLY PAID',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: _paid,
                      ),
                    ),
                  ],
                ),
            ]),
          ),
        ),
        pw.SizedBox(height: 6),
        pw.Text(amountInWords(total), style: _bold8),
        pw.SizedBox(height: 8),
        _termsBlock('WARRANTY TERMS & CONDITIONS', [warranty]),
        pw.SizedBox(height: 14),
        _signatures(
          customerLabel: 'Customer Signature:',
          customerNote: 'Phone received in good condition',
          shop: shop,
          rightName: _workedBy(order).isEmpty
              ? 'Technician'
              : 'Technician: ${_workedBy(order)}',
          rightLabel: 'For ${shop.name}',
          seal: false,
          copy: 'Customer Copy',
        ),
        pw.SizedBox(height: 4),
        pw.Text(shop.footer, style: const pw.TextStyle(fontSize: 7)),
      ],
    ),
  );
  return doc.save();
}

/// ONE BILL FOR A VISIT — every phone the customer brought, handed back,
/// on one bill: a line per phone with its work and charge, the total, the
/// advances, and what is left to pay.
Future<Uint8List> buildVisitFinalBillPdf({
  required List<ServiceOrder> orders,
  required ShopHeader shop,
}) {
  _look = shop.look;
  final first = orders.first;
  final doc = pw.Document(
    theme: _theme,
    title: 'Final bill ${[for (final o in orders) o.orderNumber].join(' ')}',
  );
  num charge(ServiceOrder o) => billCharge(o);
  final total = orders.fold<num>(0, (t, o) => t + charge(o));
  final givenBack = visitGivenBack(orders);
  final cardCharges = addUpCardCharges([
    for (final o in orders) ...repairCardCharges(o),
  ]);
  final balance = orders.fold<num>(0, (t, o) => t + billBalanceDue(o));
  doc.addPage(
    pw.MultiPage(
      pageTheme: _pageTheme(shop),
      build: (_) => [
        _header(
          shop,
          shop.chargesGst ? 'SERVICE TAX INVOICE' : 'FINAL SERVICE BILL',
          meta: [
            'Orders: ${[for (final o in orders) o.orderNumber].join(', ')}',
          ],
        ),
        _panel('Customer', [
          pw.Text(
            first.customerName.isEmpty ? '-' : first.customerName,
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          ),
          if (first.customerPhone.isNotEmpty)
            pw.Text('Ph: ${first.customerPhone}', style: _small),
          if (first.customerAddress.isNotEmpty)
            pw.Text(first.customerAddress, style: _small),
        ]),
        pw.SizedBox(height: 8),
        _brandTable(
          headers: const ['S.No', 'Phone and work done', 'Amount'],
          rightAligned: const {2},
          widths: {
            0: const pw.FixedColumnWidth(30),
            1: const pw.FlexColumnWidth(),
            2: const pw.FixedColumnWidth(80),
          },
          rows: [
            for (final (n, o) in orders.indexed)
              [
                '${n + 1}',
                [
                  '${o.orderNumber}  ${o.device}',
                  if (o.status == 'Returned') 'Returned unrepaired',
                  if (o.imei.isNotEmpty) 'IMEI ${o.imei}',
                  // Named as what it is: the complaint, then the parts
                  // fitted (report 2 #23, the same on the one-phone bill).
                  'Complaint: ${[if (o.complaints.isNotEmpty) o.complaints.join(', '), if (o.complaintNotes.isNotEmpty) o.complaintNotes].join(' · ').ifEmpty('-')}',
                  if (o.partsUsed.isNotEmpty)
                    'Parts fitted: ${[for (final p in o.partsUsed) '${p.name} × ${p.quantity}'].join(', ')}',
                  if (o.warrantyUntil != null)
                    'Warranty ${o.warrantyDays} days, until '
                        '${_dayOf(o.warrantyUntil)}',
                ].join('\n'),
                formatIndianNumber(charge(o)),
              ],
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.SizedBox(
            width: 230,
            child: pw.Column(
              children: [
                for (final (what, amount) in visitPaidLines(orders))
                  _totalRow(
                    what,
                    amount < 0 ? '- ${rupees(-amount)}' : rupees(amount),
                  ),
                ..._gstRows(
                  shop.chargesGst ? gstInclusive(total, shop.gstRate) : null,
                ),
                pw.SizedBox(height: 2),
                _netTotal('Total Amount', rupees(total)),
                // Paid by card: the charge on top (no GST).
                ..._cardChargeRows(cardCharges, total),
                pw.SizedBox(height: 4),
                for (final (what, amount) in givenBack)
                  _totalRow(what, rupees(amount), bold: true),
                if (balance > 0)
                  _totalRow('Balance to pay', rupees(balance), bold: true)
                else if (givenBack.isEmpty || total > 0)
                  _totalRow('Status', 'FULLY PAID', bold: true),
              ],
            ),
          ),
        ),
        pw.SizedBox(height: 6),
        pw.Text(amountInWords(total), style: _bold8),
        pw.SizedBox(height: 8),
        _termsBlock('WARRANTY TERMS & CONDITIONS', [shop.details.warranty]),
        pw.SizedBox(height: 14),
        _signatures(
          customerLabel: 'Customer Signature:',
          customerNote: 'Phones received in good condition',
          shop: shop,
          rightLabel: 'For ${shop.name}',
          seal: false,
          copy: 'Customer Copy',
        ),
        pw.SizedBox(height: 4),
        pw.Text(shop.footer, style: const pw.TextStyle(fontSize: 7)),
      ],
    ),
  );
  return doc.save();
}

/// THE PURCHASE DECLARATION — the paper signed when the shop BUYS a used
/// phone. It is the shop's evidence that the seller owned it and that the
/// sale was final, which is what protects the shop if the phone turns out to
/// be stolen or on a loan.
///
/// The seller's signature prints from the pad they signed on; a record saved
/// without one prints a blank line to sign, rather than refusing while the
/// seller is standing there.
Future<Uint8List> buildPurchaseDeclarationPdf({
  required SecondHandDevice device,
  required ShopHeader shop,
  List<String> terms = const [],
  String staffName = '',
  List<SecondHandDevice> batch = const [],
}) async {
  _look = shop.look;
  // Several phones from this seller: each one's details, and the total.
  final phones = batch.length > 1 ? batch : [device];
  final paid = phones.fold<num>(0, (t, d) => t + d.paidToSeller);
  final stillOwed = phones.fold<num>(0, (t, d) => t + d.owedToSeller);
  final lines = terms.isNotEmpty ? terms : shop.details.purchaseLines;
  final doc = pw.Document(theme: _theme, title: 'Declaration ${device.title}');

  final signed = await loadSignature(device.sellerSignature);
  final signature = signed == null ? null : pw.MemoryImage(signed);

  // ONE PAGE, ALWAYS: fields in a grid (two to a line, as on the old paper
  // form), and the whole sheet is scaled down a little if a long list of
  // terms or many phones would run past the bottom. A signed declaration on
  // two sheets is easily lost one of them.
  const pageWidth = 595.28 - 2 * 24;
  final idKind = splitIdProof(device.sellerIdProof, kIdTypes);
  doc.addPage(
    pw.Page(
      pageTheme: _pageTheme(shop),
      build: (_) => pw.FittedBox(
        fit: pw.BoxFit.scaleDown,
        alignment: pw.Alignment.topCenter,
        child: pw.SizedBox(
          width: pageWidth,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _header(
                shop,
                'Mobile Purchase & Seller Declaration',
                meta: [
                  'FINAL SALE — NO RETURN',
                  'Date: ${_dayOf(device.purchasedAt ?? device.createdAt)}',
                ],
              ),
              _panel('Seller Details (person handing over the device)', [
                _grid([
                  ('Name', device.sellerName),
                  ('Mobile No.', device.sellerPhone),
                  ('Alternate No.', device.sellerAltPhone),
                  (
                    'ID Type',
                    idKind.type.isNotEmpty
                        ? idKind.type
                        : device.hasIdProof && device.sellerIdProof.isEmpty
                        ? 'ID card photographed'
                        : '',
                  ),
                  ('ID Number', idKind.number),
                  (
                    'More ID checked',
                    device.extraIds
                        .map((e) => e.type)
                        .where((t) => t.isNotEmpty)
                        .join(', '),
                  ),
                ]),
                // For the police and the shop's own record.
                _gridFull('Address', device.sellerAddress),
              ]),
              pw.SizedBox(height: 5),
              if (phones.length == 1)
                _panel('Device Details', [
                  // Bought dead: why there is no IMEI on this paper.
                  if (boughtUntested(phones.first) case final said?)
                    _gridFull('When bought', said),
                  _grid([
                    ('Brand', phones.first.brand),
                    ('Model', phones.first.model),
                    ('IMEI 1', phones.first.imei),
                    ('IMEI 2', phones.first.imei2),
                    ('Serial No.', phones.first.serial),
                    ('Colour', phones.first.colour),
                    ('RAM / Storage', phones.first.memory),
                    (
                      'Condition Grade',
                      phones.first.grade == null
                          ? ''
                          : 'Grade ${phones.first.grade}',
                    ),
                  ]),
                ])
              else
                // Several phones from one seller: a line each, not a panel each.
                _panel('Device Details — ${phones.length} phones', [
                  for (final (n, d) in phones.indexed)
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 2),
                      child: pw.Row(
                        children: [
                          pw.SizedBox(
                            width: 14,
                            child: pw.Text('${n + 1}.', style: _small),
                          ),
                          pw.Expanded(
                            flex: 5,
                            child: pw.Text(
                              [
                                [d.brand, d.model].join(' ').trim(),
                                ?boughtUntested(d, short: true),
                              ].join(' · '),
                              style: _bold8,
                            ),
                          ),
                          pw.Expanded(
                            flex: 5,
                            child: pw.Text(
                              'IMEI ${d.imei.isEmpty ? '-' : d.imei}'
                              '${d.imei2.isEmpty ? '' : ' / ${d.imei2}'}',
                              style: _small,
                            ),
                          ),
                          pw.Expanded(
                            flex: 3,
                            child: pw.Text(
                              d.serial.isEmpty ? '' : 'S/N ${d.serial}',
                              style: _small,
                            ),
                          ),
                          pw.SizedBox(
                            width: 62,
                            child: pw.Text(
                              rupees(d.purchasePrice),
                              style: _bold8,
                              textAlign: pw.TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    ),
                ]),
              pw.SizedBox(height: 5),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  color: _tint,
                  border: pw.Border.all(color: _brand, width: 1.2),
                  borderRadius: const pw.BorderRadius.all(
                    pw.Radius.circular(3),
                  ),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Amount paid to seller', style: _bold8),
                        // Part-paid purchases say what is still owed, so the
                        // paper never claims the seller was paid in full.
                        if (stillOwed > 0)
                          pw.Text(
                            'Balance still to be paid to seller: '
                            '${rupees(stillOwed)}',
                            style: pw.TextStyle(
                              fontSize: 7,
                              fontWeight: pw.FontWeight.bold,
                              color: _owed,
                            ),
                          ),
                        pw.Text(
                          amountInWords(paid),
                          style: const pw.TextStyle(
                            fontSize: 6.5,
                            color: _muted,
                          ),
                        ),
                      ],
                    ),
                    pw.Text(
                      rupees(paid),
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                        color: _brand,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 5),
              _panel('Final sale — no return, no buy-back', [
                pw.Text(
                  'Once the seller hands over the device and receives the payment '
                  'stated above, the sale is final and irrevocable. The device '
                  'will not be returned to the seller under any circumstances. '
                  'The shop is free to repair, refurbish, resell or otherwise deal '
                  'with the device immediately, without any further notice or '
                  "consent from the seller.",
                  style: const pw.TextStyle(fontSize: 7.5),
                ),
              ], border: _owed),
              pw.SizedBox(height: 5),
              _panel("Seller's Declaration", [
                for (var i = 0; i < lines.length; i++)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 3),
                    child: pw.Text(
                      '${i + 1}. ${lines[i]}',
                      style: const pw.TextStyle(fontSize: 7.5),
                    ),
                  ),
              ]),
              pw.SizedBox(height: 5),
              _panel(
                'Important notice',
                [
                  pw.Text(
                    'Selling a stolen or lost mobile phone, or any device that does '
                    'not belong to you, is a criminal offence. Altering, removing or '
                    'misrepresenting an IMEI number is also an offence under '
                    "applicable law. This shop records the seller's identity and the "
                    'device IMEI for every purchase and will co-operate fully with '
                    'the police and other authorities in any investigation. Giving '
                    'false information on this form may result in criminal '
                    'proceedings.',
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                ],
                fill: const PdfColor.fromInt(0xFFFFF7ED),
                border: const PdfColor.fromInt(0xFFF59E0B),
              ),
              pw.SizedBox(height: 8),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Expanded(
                    flex: 5,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        // Three times the old height, kept in proportion (fix
                        // prompt 108, B4: it printed too small to read).
                        if (signature != null)
                          pw.SizedBox(
                            height: 64,
                            child: pw.Image(signature, fit: pw.BoxFit.contain),
                          )
                        else
                          pw.SizedBox(height: 64),
                        pw.Container(height: 0.6, color: PdfColors.grey600),
                        pw.SizedBox(height: 2),
                        pw.Text("Seller's Signature", style: _bold8),
                        pw.Text(
                          'I have read and understood the above and I agree to it.',
                          style: const pw.TextStyle(
                            fontSize: 6.5,
                            color: _muted,
                          ),
                        ),
                        if (device.sellerName.isNotEmpty)
                          pw.Text(
                            'Name: ${device.sellerName}',
                            style: const pw.TextStyle(
                              fontSize: 6.5,
                              color: _muted,
                            ),
                          ),
                        if (device.agreementAcceptedAt != null)
                          pw.Text(
                            'Read to the seller and agreed on '
                            '${_date(device.agreementAcceptedAt)}',
                            style: const pw.TextStyle(
                              fontSize: 6.5,
                              color: _muted,
                            ),
                          ),
                        if (device.idWasChecked)
                          pw.Text(
                            'Original photo ID checked by shop staff',
                            style: pw.TextStyle(
                              fontSize: 6.5,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.green800,
                            ),
                          ),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 14),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Container(
                        width: 70,
                        height: 70,
                        alignment: pw.Alignment.center,
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: _hair, width: 0.8),
                        ),
                        child: pw.Text(
                          'Left thumb',
                          style: pw.TextStyle(fontSize: 6.5, color: _hair),
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text('Thumb Impression', style: _bold8),
                    ],
                  ),
                  pw.SizedBox(width: 14),
                  pw.Expanded(
                    flex: 4,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.SizedBox(height: 34),
                        pw.Container(height: 0.6, color: PdfColors.grey600),
                        pw.SizedBox(height: 2),
                        pw.Text('For ${shop.name}', style: _bold8),
                        if (staffName.isNotEmpty)
                          pw.Text(
                            staffName,
                            style: const pw.TextStyle(
                              fontSize: 6.5,
                              color: _muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Container(height: 1.5, color: _brand),
              pw.SizedBox(height: 3),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Two copies to be signed — one kept by the shop, one given to '
                    'the seller.',
                    style: const pw.TextStyle(fontSize: 6.5, color: _muted),
                  ),
                  pw.Text(
                    'Shop Copy / Seller Copy',
                    style: const pw.TextStyle(fontSize: 6.5, color: _muted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return doc.save();
}

/// One person's payslip: [name] and their month as worked out.
class Payslip {
  const Payslip({required this.name, required this.month, this.role = ''});
  final String name;
  final String role;
  final SalaryMonth month;
}

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// PAYSLIPS — one A5 page for each person: what they earned, what came off,
/// and what they are handed. One person or the whole team goes through here,
/// so printing "all staff" is the same page repeated, not another layout.
Future<Uint8List> buildPayslipsPdf({
  required ShopHeader shop,
  required List<Payslip> slips,
}) async {
  _look = shop.look;
  final doc = pw.Document(theme: _theme, title: 'Payslips');
  for (final slip in slips) {
    final m = slip.month;
    final basisWord = switch (m.basis) {
      PayBasis.monthly => 'Monthly salary',
      PayBasis.daily => 'Daily pay',
      PayBasis.hourly => 'Hourly pay',
    };
    final rateWord = switch (m.basis) {
      PayBasis.monthly => '${rupees(m.rate)} a month',
      PayBasis.daily => '${rupees(m.rate)} a day',
      PayBasis.hourly => '${rupees(m.rate)} an hour',
    };
    // The hours this month was worked out with (the person's own, where
    // they have them: SalaryMonth keeps the rules it used).
    final used = AttendanceRules.fromMap(m.rules);
    String? clock(int? minute) => minute == null
        ? null
        : formatTime12(DateTime(2026, 1, 1, minute ~/ 60, minute % 60));
    final starts = clock(used.opensMinute), ends = clock(used.closesMinute);
    final hoursWord = starts != null && ends != null
        ? '$starts to $ends'
        : 'Not set';
    final halfDayWord = used.halfDayHours > 0
        ? 'Under ${_plain(used.halfDayHours)} h'
        : 'Not counted';
    pw.Widget money(String label, num amount, {bool bold = false}) => _totalRow(
      label,
      amount < 0 ? '- ${rupees(-amount)}' : rupees(amount),
      bold: bold,
    );
    doc.addPage(
      pw.Page(
        pageTheme: _pageTheme(
          shop,
          format: PdfPageFormat.a5,
          margin: _look.margin.points - 2,
        ),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _header(
              shop,
              'PAYSLIP',
              meta: ['${_monthNames[m.month - 1]} ${m.year}'],
            ),
            pw.SizedBox(height: 8),
            _panel('Employee', [
              _grid([
                ('Name', slip.name),
                ('Role', slip.role),
                ('Pay type', basisWord),
                ('Rate', rateWord),
                ('Work hours', hoursWord),
                ('Half day', halfDayWord),
              ]),
            ]),
            pw.SizedBox(height: 6),
            _panel('Attendance', [
              _grid([
                ('Days worked', _plain(m.daysWorked)),
                ('Hours worked', _plain(m.hours)),
                ('Late marks', '${m.lateMarks}'),
                if (m.earlyMarks > 0) ('Left early', '${m.earlyMarks}'),
                ('Overtime hours', _plain(m.overtimeHours)),
              ]),
            ]),
            pw.SizedBox(height: 6),
            _panel('Earnings', [
              money(basisWord, m.gross),
              if (m.overtimePay > 0)
                money('Overtime (${_plain(m.overtimeHours)} h)', m.overtimePay),
              for (final l in m.lines)
                if (l.amount > 0) money(l.label, l.amount),
            ]),
            pw.SizedBox(height: 6),
            _panel('Deductions', [
              if (m.lateDeduction > 0 && m.minuteCuts.isNotEmpty)
                money(
                  'Late and left early '
                  '(${m.lateMinutes + m.earlyMinutes} min '
                  'at ${rupees(m.minuteRate)} a minute)',
                  -m.lateDeduction,
                )
              else if (m.lateDeduction > 0)
                money('Late marks (${m.lateMarks})', -m.lateDeduction),
              if (m.advances > 0) money('Advances taken', -m.advances),
              if (m.carriedIn > 0)
                money('Carried from last month', -m.carriedIn),
              for (final l in m.lines)
                if (l.amount < 0) money(l.label, l.amount),
              if (m.lateDeduction <= 0 &&
                  m.advances <= 0 &&
                  m.carriedIn <= 0 &&
                  !m.lines.any((l) => l.amount < 0))
                pw.Text('None', style: _small),
            ]),
            // Each day cut by the minute, so the person sees why (owner,
            // 22 Dec 2026). One wrapped line: a long list must not push the
            // net pay off the page.
            if (m.minuteCuts.isNotEmpty) ...[
              pw.SizedBox(height: 6),
              _panel('Late and left early, by day', [
                pw.Text(
                  [for (final c in m.minuteCuts) _payslipCutText(c)]
                      .join('  ·  '),
                  style: _small,
                ),
              ]),
            ],
            pw.SizedBox(height: 8),
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: _tint,
                border: pw.Border.all(color: _brand, width: 1.2),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(3)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Net pay', style: _bold8),
                      pw.Text(
                        m.net > 0 ? amountInWords(m.net) : '',
                        style: const pw.TextStyle(fontSize: 6.5, color: _muted),
                      ),
                    ],
                  ),
                  pw.Text(
                    m.net < 0 ? '- ${rupees(-m.net)}' : rupees(m.net),
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: _brand,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              // A month that ended owing is closed, not paid: what is owed
              // comes off the next month. It used to print "Paid on ... by
              // Carried".
              m.paid && m.method == kCarried
                  ? 'Closed on ${_dayOf(m.paidAt)}: ${rupees(-m.net)} owed, '
                        "taken off next month's pay"
                  : m.paid
                  ? 'Paid on ${_dayOf(m.paidAt)}'
                        '${m.method.isEmpty ? '' : ' by ${m.method}'}'
                  : 'Not paid yet',
              style: const pw.TextStyle(fontSize: 7.5, color: _muted),
            ),
            pw.Spacer(),
            pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Container(height: 0.6, color: PdfColors.grey600),
                      pw.SizedBox(height: 2),
                      pw.Text("Employee's signature", style: _bold8),
                    ],
                  ),
                ),
                pw.SizedBox(width: 24),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Container(height: 0.6, color: PdfColors.grey600),
                      pw.SizedBox(height: 2),
                      pw.Text('For ${shop.name}', style: _bold8),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

/// 8 for a whole number, 7.5 for a half: no trailing ".0".
String _plain(num n) =>
    n == n.roundToDouble() ? n.round().toString() : n.toStringAsFixed(1);

/// THE LABEL — one sticker (50 × 30 mm unless the shop chose another size):
/// the parts the shop chose, in the order it chose. The number is always on
/// it, and the barcode encodes the number alone.
Future<Uint8List> buildLabelPdf({
  required int number,
  required String title,
  String subtitle = '',
  num? price,
  int copies = 1,
  LabelDesign? design,
  String shopName = '',
}) {
  final d = design ?? presetLabel(0);
  final (wMm, hMm) = d.millimetres;
  final k = d.bigText ? 1.35 : 1.0;
  const margin = 3.0;
  final pageH = hMm * PdfPageFormat.mm;
  // Rough height of one line of writing, so the barcode gets what is left.
  double line(double size) => size * 1.25;

  final parts = <LabelPart, bool>{
    LabelPart.shop: shopName.trim().isNotEmpty,
    LabelPart.title: title.trim().isNotEmpty,
    LabelPart.subtitle: subtitle.trim().isNotEmpty,
    LabelPart.barcode: true,
    LabelPart.number: true,
    LabelPart.price: price != null && price > 0,
  };
  final show = [
    for (final p in d.visible)
      if (parts[p] == true) p,
  ];
  double used = 0;
  for (final p in show) {
    used += switch (p) {
      LabelPart.shop => line(6.5 * k),
      LabelPart.title => line(8 * k),
      LabelPart.subtitle => line(6.5 * k),
      LabelPart.number => line(7 * k),
      LabelPart.price => line(9 * k),
      LabelPart.barcode => 0,
    };
  }
  final barcodeH = (pageH - margin * 2 - used - 4).clamp(12.0, 60.0);

  pw.Widget build(LabelPart p) => switch (p) {
    LabelPart.shop => pw.Text(
      shopName.trim().toUpperCase(),
      maxLines: 1,
      style: pw.TextStyle(fontSize: 6.5 * k, color: _muted),
    ),
    LabelPart.title => pw.Text(
      title,
      maxLines: 1,
      style: pw.TextStyle(fontSize: 8 * k, fontWeight: pw.FontWeight.bold),
    ),
    LabelPart.subtitle => pw.Text(
      subtitle,
      maxLines: 1,
      style: pw.TextStyle(fontSize: 6.5 * k),
    ),
    LabelPart.barcode => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1),
      child: pw.BarcodeWidget(
        barcode: Barcode.code128(),
        data: '$number',
        height: barcodeH,
        drawText: false,
      ),
    ),
    LabelPart.number => pw.Text(
      '$number',
      style: pw.TextStyle(fontSize: 7 * k),
    ),
    LabelPart.price => pw.Text(
      rupees(price ?? 0),
      style: pw.TextStyle(fontSize: 9 * k, fontWeight: pw.FontWeight.bold),
    ),
  };

  final doc = pw.Document(theme: _theme, title: 'Label $number');
  for (var i = 0; i < (copies < 1 ? 1 : copies); i++) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          wMm * PdfPageFormat.mm,
          hMm * PdfPageFormat.mm,
        ),
        margin: const pw.EdgeInsets.all(margin),
        build: (_) => pw.Column(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [for (final p in show) build(p)],
        ),
      ),
    );
  }
  return doc.save();
}

extension on String {
  String ifEmpty(String fallback) => trim().isEmpty ? fallback : this;
}

/// THE REPORT, AS A PAGE TO SEND
///
/// What an owner WhatsApps to a partner or an accountant at closing: the
/// figures for the dates on screen, how the money came in, and what sold.
/// The same numbers as the Reports screen, built from the same functions.
Future<Uint8List> buildShopReportPdf({
  required ShopHeader shop,
  required String rangeLabel,
  required ShopReport report,
  required PaymentSplit split,
  required List<ItemSales> topSellers,
  ExpenseSummary? spent,
  CashBook? book,
  MoneyPosition? position,
}) {
  _look = shop.look;
  final doc = pw.Document(theme: _theme, title: 'Report $rangeLabel');
  num collected(bool Function(String) which) => split.methods
      .where((m) => which(m.method))
      .fold<num>(0, (t, m) => t + m.collected);
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(24),
      build: (_) => [
        _header(shop, 'REPORT — $rangeLabel'),
        _section('Figures'),
        for (final f in report.figures)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 6),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _totalRow(f.label, rupees(f.amount), bold: true),
                pw.Text(f.note, style: const pw.TextStyle(fontSize: 7)),
              ],
            ),
          ),
        _section('How it was paid'),
        if (split.isEmpty) pw.Text('No completed bills.', style: _small),
        for (final m in split.methods)
          _totalRow(
            m.refunds > 0
                ? '${m.method} (${m.bills} in, ${m.refunds} back)'
                : '${m.method} (${m.bills} in)',
            rupees(m.collected),
          ),
        if (split.wallet > 0)
          _totalRow('Customer wallet used', rupees(split.wallet)),
        if (split.exchange > 0)
          _totalRow('Paid with old phones', rupees(split.exchange)),
        if (split.owed > 0)
          _totalRow('Still owed by customers', rupees(split.owed)),
        if (book != null) ...[
          _section('Money in and out'),
          _totalRow('Money in', rupees(book.moneyIn)),
          _totalRow('Money out', rupees(book.moneyOut)),
          _totalRow('Left over', rupees(book.net), bold: true),
          pw.Text(
            '${rupees(book.moneyIn)} in - ${rupees(book.moneyOut)} out = '
            '${rupees(book.net)} (${book.count} entries)',
            style: const pw.TextStyle(fontSize: 7),
          ),
          pw.SizedBox(height: 4),
          for (final m in book.byMethod)
            _totalRow(
              m.method,
              'in ${rupees(m.moneyIn)}   out ${rupees(m.moneyOut)}   '
              'net ${rupees(m.net)}',
            ),
          _totalRow(
            'Cash left in the drawer',
            rupees(book.cashNet),
            bold: true,
          ),
          if (spent != null)
            for (final (kind, amount) in spent.byKind)
              _totalRow('Spent: $kind', rupees(amount)),
          if (book.outOf(CashSource.phonePurchase) > 0)
            _totalRow(
              'Phones bought (paid to sellers)',
              rupees(book.outOf(CashSource.phonePurchase)),
            ),
          if (book.outOf(CashSource.supplier) > 0)
            _totalRow(
              'Paid to suppliers',
              rupees(book.outOf(CashSource.supplier)),
            ),
          if (book.outOf(CashSource.outsideLabour) > 0)
            _totalRow(
              'Outside labour paid',
              rupees(book.outOf(CashSource.outsideLabour)),
            ),
          if (book.outOf(CashSource.billRefund) > 0)
            _totalRow(
              'Refunds on bills',
              rupees(book.outOf(CashSource.billRefund)),
            ),
          if (book.outOf(CashSource.repair) > 0)
            _totalRow(
              'Change given back on repairs',
              rupees(book.outOf(CashSource.repair)),
            ),
          if (book.financeShare > 0)
            pw.Text(
              'Finance companies owe ${rupees(book.financeShare)} of the '
              'money in (not in the drawer or bank yet).',
              style: const pw.TextStyle(fontSize: 7),
            ),
        ] else if (spent != null) ...[
          _section('Money out'),
          if (spent.isEmpty) pw.Text('No expenses.', style: _small),
          for (final (kind, amount) in spent.byKind)
            _totalRow(kind, rupees(amount)),
          _totalRow('Total spent', rupees(spent.total), bold: true),
          _totalRow(
            'After expenses',
            rupees(collected((_) => true) - spent.total),
          ),
          _totalRow(
            'Cash left in the drawer',
            rupees(collected((m) => m == 'Cash') - spent.cash),
            bold: true,
          ),
        ],
        if (position != null) ...[
          _section('Not settled yet'),
          _totalRow('Customers owe you', rupees(position.customersOwe.amount)),
          _totalRow(
            'You owe phone sellers',
            rupees(position.owedToSellers.amount),
          ),
          _totalRow(
            'You owe suppliers',
            rupees(position.owedToSuppliers.amount),
          ),
          _totalRow(
            'Advances held on repairs in the shop',
            rupees(position.repairAdvancesHeld.amount),
          ),
          _totalRow(
            'Wallet credit owed to customers',
            rupees(position.walletCredit.amount),
          ),
          if (position.hasCostsWithoutPayment) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              'Costs written down with no payment record '
              '(not in money out):',
              style: const pw.TextStyle(fontSize: 7),
            ),
            _totalRow(
              'Repair raw material',
              rupees(position.repairRawMaterial.amount),
            ),
            _totalRow(
              'Repair outside labour',
              rupees(position.repairOutsideLabour.amount),
            ),
            _totalRow(
              'Phone repairs and other costs',
              rupees(position.phoneCosts.amount),
            ),
          ],
        ],
        _section('Activity'),
        _row('Bills completed', '${report.billsCompleted}'),
        _row('Bills cancelled', '${report.billsCancelled}'),
        _row('Repairs taken in', '${report.jobsTakenIn}'),
        _row('Repairs handed back', '${report.jobsCompleted}'),
        _row('Handsets bought', '${report.handsetsBought}'),
        _row('Handsets sold', '${report.handsetsSold}'),
        _row('Customers added', '${report.customersAdded}'),
        if (topSellers.isNotEmpty) ...[
          _section('What sold'),
          for (final t in topSellers)
            _totalRow('${t.description} × ${t.quantity}', rupees(t.amount)),
        ],
      ],
    ),
  );
  return doc.save();
}

/// The tax inside a GST-inclusive total, as rows under it. Nothing for null.
List<pw.Widget> _gstRows(GstSplit? g) => g == null
    ? const []
    : [
        pw.SizedBox(height: 4),
        _totalRow('Taxable value', rupees(g.taxable)),
        if (g.interState)
          _totalRow('IGST ${g.rate}%', rupees(g.igst))
        else ...[
          _totalRow('CGST ${g.rate / 2}%', rupees(g.cgst)),
          _totalRow('SGST ${g.rate / 2}%', rupees(g.sgst)),
        ],
      ];

/// Who did the job, for paper: the shop's technician. A job done by outside
/// labour prints no name: the customer gets these papers and must never see
/// the outside person (owner, 29 Dec 2026). Their name stays on the shop's
/// own pages (the repair job, Outside labour).
String paperWorkedBy(ServiceOrder order) =>
    order.outsideOnly ? '' : order.technician;

String _workedBy(ServiceOrder order) => paperWorkedBy(order);

/// RAM, storage and serial from a laptop check, on one line ('' when none).
String _laptopSpec(ServiceOrder order) => [
  if (order.ram.isNotEmpty) 'RAM: ${order.ram}',
  if (order.storage.isNotEmpty) 'Storage: ${order.storage}',
  if (order.serial.isNotEmpty) 'Serial: ${order.serial}',
].join(' · ');

/// "3 Dec: late 10 min, early 5 min (₹4.17)" for the payslip.
String _payslipCutText(MinuteCut c) {
  final d = c.date;
  final day = d == null
      ? c.day
      : '${d.day} ${_monthNames[d.month - 1].substring(0, 3)}';
  final parts = [
    if (c.lateMin > 0) 'late ${c.lateMin} min',
    if (c.earlyMin > 0) 'early ${c.earlyMin} min',
  ].join(', ');
  return '$day: $parts (${rupees(c.amount)})';
}
