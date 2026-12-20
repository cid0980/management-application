import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/enquiries/enquiry.dart';
import 'package:fm_shop/domain/enquiries/enquiry_handoff.dart';
import 'package:fm_shop/domain/labels/intake_prefill.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';

const _asked = Enquiry(
  id: 'e1',
  customerName: 'Priya',
  customerPhone: '9123456780',
  question: 'Screen cracked, how much?',
  brand: 'Samsung',
  model: 'Galaxy A54',
  quotedPrice: 4500,
);

void main() {
  group('Make a bill from an enquiry', () {
    test('one typed-in line: the phone asked about at the quoted price', () {
      final lines = enquiryBillLines(_asked);
      expect(lines, hasLength(1));
      final line = lines.single;
      expect(line.description, 'Samsung Galaxy A54');
      expect(line.unitPrice, 4500);
      expect(line.quantity, 1);
      expect(line.discount, 0);
      // Touches no stock.
      expect(line.source, LineSource.manual);
      expect(line.recordId, isNull);
      expect(line.total, 4500);
    });

    test('no quoted price, no line (never a ₹0 line)', () {
      const noQuote = Enquiry(id: 'e2', brand: 'Vivo', model: 'Y21');
      expect(enquiryBillLines(noQuote), isEmpty);
    });

    test('no phone named: the line says what they asked', () {
      const charger = Enquiry(
        id: 'e3',
        question: '65W charger',
        quotedPrice: 900,
      );
      expect(enquiryBillLines(charger).single.description, '65W charger');
    });
  });

  group('Start a repair from an enquiry', () {
    test('carries the phone, the customer, the question and the estimate', () {
      final p = enquiryRepairPrefill(_asked);
      expect(p.brand, 'Samsung');
      expect(p.model, 'Galaxy A54');
      expect(p.customerPhone, '9123456780');
      expect(p.customerName, 'Priya');
      expect(p.notes, 'Screen cracked, how much?');
      expect(p.estimate, 4500);
      expect(p.isEmpty, isFalse);
    });

    test('no quoted price, no estimate', () {
      const noQuote = Enquiry(id: 'e2', brand: 'Vivo', model: 'Y21');
      expect(enquiryRepairPrefill(noQuote).estimate, 0);
    });
  });

  group('the estimate on a prefill', () {
    test('defaults to none, so every other caller is unchanged', () {
      const scan = IntakePrefill(imei: '354879104523681');
      expect(scan.estimate, 0);
      expect(const IntakePrefill().isEmpty, isTrue);
    });

    test('an estimate alone is something to fill in', () {
      expect(const IntakePrefill(estimate: 1200).isEmpty, isFalse);
    });
  });
}
