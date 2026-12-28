import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/enquiries/enquiry.dart';
import 'package:fm_shop/domain/enquiries/enquiry_handoff.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/labels/intake_prefill.dart';
import 'package:fm_shop/domain/sales/sale.dart';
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

  group('the phone that came in (flow review #4)', () {
    final now = DateTime(2026, 12, 24, 18);
    final want = Enquiry(
      id: 'w1',
      customerName: 'Ravi',
      customerPhone: '9876543210',
      about: 'Second-hand handset',
      brand: 'Samsung',
      model: 'M30',
      budget: 10000,
      askedAt: DateTime(2026, 12, 20),
    );
    SecondHandDevice phone(
      String id, {
      String model = 'M31',
      num price = 10500,
      String status = kAvailable,
    }) => SecondHandDevice(
      id: id,
      brand: 'Samsung',
      model: model,
      askingPrice: price,
      status: status,
      createdAt: DateTime(2026, 12, 24, 9),
    );

    test('the phone the alert named is the one, even a "maybe"', () {
      final stock = [phone('near'), phone('far', price: 30000)];
      expect(stockPhoneFor(want, stock, now)!.id, 'near');
      expect(stockPhoneFor(want, stock, now, phoneId: 'far')!.id, 'far');
    });

    test('a named phone that is gone or on the bench is not offered', () {
      final stock = [phone('near'), phone('bench', status: kRepairing)];
      expect(stockPhoneFor(want, stock, now, phoneId: 'bench')!.id, 'near');
      expect(stockPhoneFor(want, stock, now, phoneId: 'nope')!.id, 'near');
    });

    Sale bill({
      String? customerId,
      String customerPhone = '9876543210',
      String recordId = 'p1',
      LineSource source = LineSource.secondHand,
      SaleStatus status = SaleStatus.completed,
    }) => Sale(
      id: 's1',
      invoiceNumber: 'INV-7',
      customerId: customerId,
      customerPhone: customerPhone,
      status: status,
      items: [
        SaleItem(
          description: 'Samsung M31',
          unitPrice: 10500,
          source: source,
          recordId: recordId,
        ),
      ],
    );

    final sold = {
      'p1': phone('p1', status: kSold),
      'p2': SecondHandDevice(id: 'p2', brand: 'Apple', model: 'iPhone 12'),
    };

    test('selling them the phone they asked for answers the enquiry', () {
      expect(
        enquiriesAnsweredBy(bill(), [want], (id) => sold[id]).single.id,
        'w1',
      );
      // The same person by their record, with no number on the bill.
      final byRecord = Enquiry(
        id: 'w2',
        customerId: 'c1',
        about: 'Second-hand handset',
        brand: 'Samsung',
        model: 'M30',
      );
      expect(
        enquiriesAnsweredBy(
          bill(customerId: 'c1', customerPhone: ''),
          [byRecord],
          (id) => sold[id],
        ),
        hasLength(1),
      );
    });

    test('another phone, another person, or no stock phone: still open', () {
      expect(
        enquiriesAnsweredBy(bill(recordId: 'p2'), [want], (id) => sold[id]),
        isEmpty,
      );
      expect(
        enquiriesAnsweredBy(
          bill(customerPhone: '9000000000'),
          [want],
          (id) => sold[id],
        ),
        isEmpty,
      );
      expect(
        enquiriesAnsweredBy(
          bill(source: LineSource.manual),
          [want],
          (id) => sold[id],
        ),
        isEmpty,
      );
      expect(
        enquiriesAnsweredBy(
          bill(status: SaleStatus.draft),
          [want],
          (id) => sold[id],
        ),
        isEmpty,
      );
    });

    test('a closed enquiry or a repair enquiry is left alone', () {
      final won = want.copyWith(status: 'Won', outcomeRef: 'INV-1');
      final repair = want.copyWith(about: 'Repair');
      expect(
        enquiriesAnsweredBy(bill(), [won, repair], (id) => sold[id]),
        isEmpty,
      );
    });
  });
}
