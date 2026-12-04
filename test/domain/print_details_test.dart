// What the shop prints besides its name: nothing set means the standard
// wording; a list saved empty means none.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/settings/print_details.dart';

void main() {
  test('nothing set prints the standard wording', () {
    const d = PrintDetails();
    expect(d.footerText, kStandardFooter);
    expect(d.technicianTitle, kStandardTechnicianLabel);
    expect(d.warranty, kStandardRepairWarranty);
    expect(d.invoiceLines, kStandardInvoiceTerms);
    expect(d.serviceLines, kStandardServiceTerms);
    expect(d.purchaseLines, kStandardPurchaseTerms);
    expect(d.watermarkFor('Sri Mobiles'), 'Sri Mobiles');
    expect(d.showWatermark, isTrue);
    expect(d.hours, isEmpty);
  });

  test('what the shop wrote replaces the standard, and "none" is not '
      '"never set"', () {
    final d = PrintDetails.fromMap({
      'footer': ' See you soon ',
      'technicianLabel': 'Technician',
      'watermark': 'SRI',
      'showWatermark': false,
      'invoiceTerms': ['No exchange.', '  ', 'Keep the bill.'],
      'serviceTerms': <String>[],
    });
    expect(d.footerText, 'See you soon');
    expect(d.technicianTitle, 'Technician');
    expect(d.watermarkFor('Sri Mobiles'), 'SRI');
    expect(d.showWatermark, isFalse);
    expect(d.invoiceLines, ['No exchange.', 'Keep the bill.']);
    expect(d.serviceLines, isEmpty); // saved empty: none
    expect(d.purchaseLines, kStandardPurchaseTerms); // never saved: standard
  });

  test('it round-trips, and a list never saved stays out of the map', () {
    const d = PrintDetails(hours: '10 - 9', invoiceTerms: ['One']);
    final map = d.toMap();
    expect(map.containsKey('serviceTerms'), isFalse);
    expect(map['invoiceTerms'], ['One']);
    final back = PrintDetails.fromMap(map);
    expect(back.hours, '10 - 9');
    expect(back.invoiceTerms, ['One']);
    expect(back.serviceTerms, isNull);
  });

  test('a text box becomes its lines: blanks go, each is trimmed', () {
    expect(PrintDetails.linesOf(' a \n\n b\n   \nc '), ['a', 'b', 'c']);
    expect(PrintDetails.fromMap('not a map').hours, isEmpty);
  });
}
