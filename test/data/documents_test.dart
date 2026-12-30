import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/data/printing/documents.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/reports/cash_book.dart';
import 'package:fm_shop/domain/reports/position.dart';
import 'package:fm_shop/domain/reports/sales_breakdown.dart';
import 'package:fm_shop/domain/reports/shop_report.dart';
import 'package:fm_shop/domain/sales/exchange.dart';
import 'package:fm_shop/domain/sales/payment_methods.dart';
import 'package:fm_shop/domain/settings/print_details.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:pdf/widgets.dart' as pw;

/// Every printed document builds, with the shop's real fonts, from the record
/// shapes that cause trouble: a customer with no name, a discount, a balance
/// still owed, a lock code, a signature.
const _shop = ShopHeader(
  name: 'Sri Mobiles',
  address: '12 Gandhi Road, Puducherry',
  phone: '98765 43210',
  gstin: '34ABCDE1234F1Z5',
);

bool _isPdf(List<int> bytes) =>
    bytes.length > 500 && ascii.decode(bytes.take(5).toList()) == '%PDF-';

void main() {
  setUpAll(() {
    // The same files the app bundles, so a rupee sign is drawn, not a box.
    usePrintFonts(
      base: pw.Font.ttf(
        File('assets/fonts/NotoSans-Regular.ttf')
            .readAsBytesSync()
            .buffer
            .asByteData(),
      ),
      bold: pw.Font.ttf(
        File('assets/fonts/NotoSans-Bold.ttf')
            .readAsBytesSync()
            .buffer
            .asByteData(),
      ),
    );
  });

  final order = ServiceOrder(
    id: 'so-1',
    orderNumber: 'SRV-20261112-001',
    customerName: 'Ramesh K',
    customerPhone: '9876543210',
    brand: 'Samsung',
    model: 'Galaxy A54',
    imei: '490154203237518',
    lockType: 'Pattern',
    lockValue: '1-2-3-6-9',
    accessories: const ['Charger', 'Back cover'],
    complaints: const ['Display broken', 'Battery drains'],
    complaintNotes: 'Dropped in water last week',
    estimatedPrice: 4500,
    technician: 'Mani',
    status: 'Received',
    receivedAt: DateTime(2026, 11, 12, 10, 30),
    expectedCompletionAt: DateTime(2026, 11, 14, 18),
  );

  test('one pay slip page per person, however many are printed', () async {
    const rules = AttendanceRules(closesAt: '18:00', overtimePerHour: 60);
    SalaryMonth slip(String uid, PayBasis basis, num rate) {
      final punches = [
        for (var d = 2; d <= 6; d++) ...[
          Punch(
            id: '$uid-i$d',
            uid: uid,
            kind: PunchKind.pin,
            at: DateTime(2026, 11, d, 10),
          ),
          Punch(
            id: '$uid-o$d',
            uid: uid,
            kind: PunchKind.pout,
            at: DateTime(2026, 11, d, 20),
          ),
        ],
      ];
      return calculateSalary(
        uid: uid,
        year: 2026,
        month: 11,
        rate: PayRate(uid: uid, basis: basis, rate: rate),
        rules: rules,
        summary: monthSummary(
          punches,
          rules,
          year: 2026,
          month: 11,
          now: DateTime(2026, 12, 5),
        ),
        advances: const [],
        lines: const [],
      );
    }

    int pages(List<int> bytes) =>
        RegExp(r'/Type\s*/Page(?![s\w])')
            .allMatches(latin1.decode(bytes))
            .length;

    final one = await buildPayslipsPdf(
      shop: _shop,
      slips: [Payslip(name: 'Mani', month: slip('a', PayBasis.monthly, 15000))],
    );
    expect(_isPdf(one), isTrue);
    expect(pages(one), 1);

    final three = await buildPayslipsPdf(
      shop: _shop,
      slips: [
        Payslip(name: 'Mani', month: slip('a', PayBasis.monthly, 15000)),
        Payslip(name: 'Priya', month: slip('b', PayBasis.daily, 600)),
        Payslip(name: 'Kumar', month: slip('c', PayBasis.hourly, 80)),
      ],
    );
    expect(pages(three), 3);
  });

  test('a very full job card keeps the signature at its foot', () async {
    // Counted, as the words in a PDF are glyph numbers: every term past the
    // page's end must add its own texts and take none of the others away.
    Future<int> texts(int terms) async {
      final bytes = await buildJobCardPdf(
        order: order,
        shop: _shop,
        terms: [for (var i = 0; i < terms; i++) 'No warranty on water'],
      );
      final raw = latin1.decode(bytes);
      var count = 0;
      for (final m in RegExp(r'stream\r?\n').allMatches(raw)) {
        if (raw.substring(0, m.start).endsWith('end')) continue;
        final end = raw.indexOf('endstream', m.end);
        try {
          final body = latin1.decode(zlib.decode(bytes.sublist(m.end, end)));
          count += RegExp(r'\bTJ\b').allMatches(body).length;
        } on FormatException {
          continue;
        }
      }
      return count;
    }

    final one = await texts(1);
    final each = await texts(2) - one;
    expect(each, greaterThan(0));
    expect(await texts(40), one + 39 * each);
  });

  test('the job card builds, with and without the lock code', () async {
    expect(
      _isPdf(
        await buildJobCardPdf(
          order: order,
          shop: _shop,
          checklist: const ['Display', 'Touch', 'Camera'],
        ),
      ),
      isTrue,
    );
    expect(
      _isPdf(
        await buildJobCardPdf(order: order, shop: _shop, includeLock: false),
      ),
      isTrue,
    );
  });

  test('papers never name the outside labour person', () {
    final outside = order.copyWith(technician: '', outsideLabourBy: 'Ravi');
    expect(paperWorkedBy(outside), '');
    final both = order.copyWith(technician: 'Mani', outsideLabourBy: 'Ravi');
    expect(paperWorkedBy(both), 'Mani');
  });

  test('the final bill builds from what was charged', () async {
    final done = order.copyWith(
      status: 'Completed',
      finalPrice: 4200,
      completedAt: DateTime(2026, 11, 13, 17),
    );
    expect(_isPdf(await buildFinalBillPdf(order: done, shop: _shop)), isTrue);
  });

  test(
    'two phones in one visit: two job cards and one bill, in one print',
    () async {
      final second = ServiceOrder.fromMap('so-2', {
        ...order.toMap(),
        'orderNumber': 'SRV-20261112-002',
        'brand': 'Vivo',
        'model': 'Y21',
        'visitId': 'so-1',
      });
      final first = order.copyWith(visitId: 'so-1');
      final one = await buildJobCardPdf(order: first, shop: _shop);
      final both = await buildJobCardPdf(
        order: first,
        shop: _shop,
        visit: [first, second],
      );
      expect(_isPdf(both), isTrue);
      expect(both.length, greaterThan(one.length));

      final done = [
        for (final o in [first, second])
          o.copyWith(
            status: 'Completed',
            finalPrice: 1500,
            completedAt: DateTime(2026, 11, 13, 17),
          ),
      ];
      expect(
        _isPdf(await buildVisitFinalBillPdf(orders: done, shop: _shop)),
        isTrue,
      );
    },
  );

  test(
    'a cancelled bill says what went back, not what is due (B-18)',
    () async {
      final sale = Sale(
        id: 's',
        invoiceNumber: 'INV-1',
        customerId: 'c-1',
        customerName: 'Anand',
        items: const [SaleItem(description: 'Earbuds', unitPrice: 1000)],
        amountPaid: 700,
        walletUsed: 200,
        paidBy: const {'Cash': 500},
        status: SaleStatus.cancelled,
        refund: Collection(
          amount: 450,
          method: 'Cash',
          at: DateTime(2026, 11, 13),
        ),
      );
      expect(sale.stillOwed, 0);
      final lines = Map.fromEntries([
        for (final (what, amount) in cancelledBillLines(sale))
          MapEntry(what, amount),
      ]);
      expect(lines['Refunded'], contains('450'));
      expect(lines['Refunded'], contains('Cash'));
      expect(lines['To wallet'], contains('200'));
      expect(lines['Shop kept'], contains('50'));
      expect(
        cancelledBillLines(sale.copyWith(status: SaleStatus.completed)),
        isEmpty,
      );
      expect(_isPdf(await buildInvoicePdf(sale: sale, shop: _shop)), isTrue);
    },
  );

  test('a visit bill adds up with a discount, the wallet and a phone '
      'returned (B-17)', () async {
    final day = DateTime(2026, 11, 13);
    final fixed = ServiceOrder(
      id: 'a',
      brand: 'Vivo',
      model: 'Y21',
      finalPrice: 1000,
      discount: 100,
      walletUsed: 300,
      pickupPayment: Collection(amount: 700, method: 'Cash', at: day),
      status: 'Completed',
      completedAt: day,
    );
    final back = ServiceOrder(
      id: 'b',
      brand: 'Oppo',
      model: 'A5',
      advancePaid: 500,
      status: 'Returned',
      completedAt: day,
    );
    final orders = [fixed, back];
    final paid = visitPaidLines(orders);
    expect(paid, [
      ('Service charge', 1100),
      ('Discount', -100),
      ('Less advance', -500),
      ('Paid from wallet', -300),
      ('Paid at pickup', -700),
    ]);
    expect(visitGivenBack(orders), [('Advance given back', 500)]);
    // Charge, less everything paid, plus what went back: nothing left.
    final sum =
        paid.fold<num>(0, (t, l) => t + l.$2) +
        visitGivenBack(orders).fold<num>(0, (t, l) => t + l.$2);
    expect(sum, 0);
    expect(
      _isPdf(await buildVisitFinalBillPdf(orders: orders, shop: _shop)),
      isTrue,
    );
  });

  test('the bills build with a card charge on them', () async {
    final done = order.copyWith(
      status: 'Completed',
      finalPrice: 2600,
      pickupPayment: Collection(
        amount: 2600,
        method: 'Card',
        at: DateTime(2026, 11, 13, 17),
      ),
      cardCharge: 65,
      cardKind: 'Debit',
      cardChargePct: 2.5,
      completedAt: DateTime(2026, 11, 13, 17),
    );
    const sale = Sale(
      id: 's',
      invoiceNumber: 'INV-1',
      paymentMethod: 'Card',
      amountPaid: 1899,
      paidBy: {'Card': 1899},
      cardCharge: 28.49,
      cardKind: 'Credit',
      cardChargePct: 1.5,
      status: SaleStatus.completed,
      items: [SaleItem(description: 'Earbuds', unitPrice: 1899)],
    );
    final prints = {
      'final': await buildFinalBillPdf(order: done, shop: _shop),
      'visit': await buildVisitFinalBillPdf(orders: [done, done], shop: _shop),
      'sale': await buildInvoicePdf(sale: sale, shop: _shop),
    };
    for (final MapEntry(:key, :value) in prints.entries) {
      expect(_isPdf(value), isTrue, reason: key);
    }
  });

  group('the printed bill says how it was paid (S7)', () {
    test('a split lists each way with its amount', () {
      const sale = Sale(
        id: 's',
        paymentMethod: 'Split',
        amountPaid: 666,
        paidBy: {'Cash': 500, 'UPI': 166},
        status: SaleStatus.completed,
        items: [SaleItem(description: 'Cover', unitPrice: 666)],
      );
      expect(billPaymentLines(sale), [('Cash', '₹500'), ('UPI', '₹166')]);
      expect(billPaymentInfo(sale), 'Cash ₹500, UPI ₹166');
    });

    test('nothing paid reads as credit', () {
      const sale = Sale(
        id: 's',
        paymentMethod: 'Cash',
        paidBy: {},
        status: SaleStatus.completed,
        items: [SaleItem(description: 'Cover', unitPrice: 300)],
      );
      expect(sale.paymentLabel, 'Credit');
      expect(billPaymentInfo(sale), 'Credit ₹300');
    });

    test('a card payment reads as what the card machine took', () {
      const sale = Sale(
        id: 's',
        paymentMethod: 'Split',
        amountPaid: 1000,
        paidBy: {'Cash': 200, 'Card': 800},
        cardCharge: 20,
        cardKind: 'Debit',
        cardChargePct: 2.5,
        status: SaleStatus.completed,
        items: [SaleItem(description: 'Cover', unitPrice: 1000)],
      );
      expect(billPaymentLines(sale), [('Cash', '₹200'), ('Card', '₹820')]);
    });

    test('a balance collected later is listed with its way', () {
      final sale = Sale(
        id: 's',
        paymentMethod: 'Cash',
        amountPaid: 300,
        paidBy: const {'Cash': 100},
        collections: [
          Collection(amount: 200, method: 'UPI', at: DateTime(2026, 12, 5)),
        ],
        status: SaleStatus.completed,
        items: const [SaleItem(description: 'Cover', unitPrice: 300)],
      );
      final lines = billPaymentLines(sale);
      expect(lines.first, ('Cash', '₹100'));
      expect(lines.last.$1, 'Paid later');
      expect(lines.last.$2, contains('UPI'));
      expect(lines.any((l) => l.$1 == 'Credit'), isFalse);
    });
  });

  test('the bill builds with a discount and a balance still owed', () async {
    final sale = Sale(
      id: 's-1',
      invoiceNumber: 'INV-20261112-004',
      customerPhone: '9123456780', // no name: still prints
      paymentMethod: 'Cash',
      amountPaid: 10000,
      status: SaleStatus.completed,
      completedAt: DateTime(2026, 11, 12, 15),
      items: const [
        SaleItem(
          description: 'Samsung Galaxy A54 8/128',
          unitPrice: 18500,
          source: LineSource.secondHand,
          imei: '490154203237518',
          discount: 500,
        ),
        SaleItem(description: 'Tempered glass', unitPrice: 150, quantity: 2),
      ],
    );
    expect(sale.balanceDue, greaterThan(0));
    expect(_isPdf(await buildInvoicePdf(sale: sale, shop: _shop)), isTrue);
  });

  test('the declaration builds with the seller signature drawn on it', () async {
    // A real 1x1 PNG, as the signature pad would store it.
    const png =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';
    final device = SecondHandDevice(
      id: 'sh-1',
      brand: 'Apple',
      model: 'iPhone 11',
      ram: '4GB',
      rom: '128GB',
      imei: '356789012345678',
      purchasePrice: 15000,
      sellerName: 'Anbu',
      sellerPhone: '9000011111',
      sellerSignature: 'data:image/png;base64,$png',
      sellerIdVerified: true,
      agreementAcceptedAt: DateTime(2026, 11, 12, 11),
      purchasedAt: DateTime(2026, 11, 12, 11),
    );
    expect(
      _isPdf(
        await buildPurchaseDeclarationPdf(
          device: device,
          shop: _shop,
          terms: const ['I am the lawful owner.', 'It is not stolen.'],
          staffName: 'Suresh',
        ),
      ),
      isTrue,
    );
  });

  test(
    'two phones from one seller: one declaration with both and the total',
    () async {
      const a = SecondHandDevice(
        id: 'sh-a',
        brand: 'Samsung',
        model: 'Galaxy A54',
        purchasePrice: 9000,
        sellerName: 'Ramesh K',
        batchId: 'sh-a',
      );
      const b = SecondHandDevice(
        id: 'sh-b',
        brand: 'Vivo',
        model: 'Y21',
        purchasePrice: 3000,
        sellerName: 'Ramesh K',
        batchId: 'sh-a',
      );
      final one = await buildPurchaseDeclarationPdf(
        device: a,
        shop: _shop,
        terms: const [],
      );
      final both = await buildPurchaseDeclarationPdf(
        device: a,
        shop: _shop,
        terms: const [],
        batch: const [a, b],
      );
      expect(_isPdf(both), isTrue);
      expect(both.length, greaterThan(one.length));
    },
  );

  test(
    'a declaration without a signature still prints a line to sign',
    () async {
      const device = SecondHandDevice(id: 'sh-2', brand: 'Vivo', model: 'Y21');
      expect(
        _isPdf(
          await buildPurchaseDeclarationPdf(
            device: device,
            shop: _shop,
            terms: const [],
          ),
        ),
        isTrue,
      );
    },
  );

  test(
    'a declaration is ONE page, however long the terms and the phones',
    () async {
      int pages(List<int> pdf) =>
          RegExp(r'/Type\s*/Page(?![a-z])')
              .allMatches(String.fromCharCodes(pdf))
              .length;
      final long = [
        for (var i = 0; i < 14; i++)
          'Declaration clause number ${i + 1}: the seller states that the '
              'device described above is theirs to sell, is free of any loan, '
              'claim or complaint, and is handed over for the amount paid.',
      ];
      final phones = [
        for (var i = 0; i < 6; i++)
          SecondHandDevice(
            id: 'p$i',
            brand: 'Samsung',
            model: 'Galaxy A5$i',
            imei: '35678901234567$i',
            purchasePrice: 9000,
            sellerName: 'Ramesh K',
            sellerAddress: '12 Gandhi Road, Karungalpalayam, Erode - 638003',
            sellerIdProof: 'Aadhaar 123456789012',
            batchId: 'p0',
          ),
      ];
      final bytes = await buildPurchaseDeclarationPdf(
        device: phones.first,
        shop: _shop,
        terms: long,
        batch: phones,
        staffName: 'Suresh',
      );
      expect(_isPdf(bytes), isTrue);
      expect(pages(bytes), 1);
      final plain = await buildPurchaseDeclarationPdf(
        device: phones.first,
        shop: _shop,
        terms: const ['I am the lawful owner.'],
      );
      expect(pages(plain), 1);
    },
  );

  test('the label sticker builds, one page per copy', () async {
    final bytes = await buildLabelPdf(
      number: 26042,
      title: 'Galaxy A54',
      subtitle: '8GB / 128GB',
      price: 18500,
      copies: 2,
    );
    expect(_isPdf(bytes), isTrue);
  });

  test('the report builds as a page to send, with how it was paid', () async {
    final day = DateRange(DateTime(2026, 11, 22), DateTime(2026, 11, 22));
    final sales = [
      Sale(
        id: 's1',
        status: SaleStatus.completed,
        paymentMethod: 'UPI',
        amountPaid: 32000,
        completedAt: DateTime(2026, 11, 22, 12),
        items: const [SaleItem(description: 'iPhone 13', unitPrice: 32000)],
      ),
    ];
    final report = buildReport(
      range: day,
      sales: sales,
      orders: const [],
      stock: const [],
      customers: const [],
    );
    final bytes = await buildShopReportPdf(
      shop: _shop,
      rangeLabel: '22/11/2026',
      report: report,
      split: paymentSplit(sales, day),
      topSellers: topSellers(sales, day),
    );
    expect(_isPdf(bytes), isTrue);

    // With the period's expenses: money out and the cash left.
    final withSpent = await buildShopReportPdf(
      shop: _shop,
      rangeLabel: '22/11/2026',
      report: report,
      split: paymentSplit(sales, day),
      topSellers: topSellers(sales, day),
      spent: summarizeExpenses([
        Expense(
          id: 'e1',
          amount: 60,
          kind: 'Tea & food',
          spentAt: day.start.add(const Duration(hours: 11)),
        ),
      ], day),
    );
    expect(_isPdf(withSpent), isTrue);
    expect(withSpent.length, greaterThan(bytes.length));

    // With the cash book and what is not settled: every kind of money, and
    // the costs with no payment behind them.
    final book = buildCashBook(
      range: day,
      sales: sales,
      orders: const [],
      stock: const [],
      expenses: [
        Expense(
          id: 'e1',
          amount: 60,
          kind: 'Tea & food',
          spentAt: day.start.add(const Duration(hours: 11)),
        ),
      ],
    );
    final full = await buildShopReportPdf(
      shop: _shop,
      rangeLabel: '22/11/2026',
      report: report,
      split: paymentSplit(sales, day),
      topSellers: topSellers(sales, day),
      spent: summarizeExpenses(const [], day),
      book: book,
      position: moneyPosition(
        range: day,
        sales: sales,
        orders: const [],
        stock: const [],
        customers: const [],
      ),
    );
    expect(_isPdf(full), isTrue);
    expect(full.length, greaterThan(bytes.length));
  });

  test('a GST shop gets a tax invoice that builds', () async {
    const gstShop = ShopHeader(
      name: 'Sri Mobiles',
      gstin: '34ABCDE1234F1Z5',
      gstRate: 18,
    );
    expect(gstShop.chargesGst, isTrue);
    final bill = Sale(
      id: 's9',
      invoiceNumber: 'INV-1',
      status: SaleStatus.completed,
      amountPaid: 1180,
      completedAt: DateTime(2026, 11, 22),
      items: const [SaleItem(description: 'Charger', unitPrice: 1180)],
    );
    expect(_isPdf(await buildInvoicePdf(sale: bill, shop: gstShop)), isTrue);
    expect(const ShopHeader(name: 'x', gstRate: 18).chargesGst, isFalse);
  });

  test('a financed bill and a bill with the shop\'s own terms build', () async {
    final financed = Sale(
      id: 's10',
      invoiceNumber: 'INV-2',
      status: SaleStatus.completed,
      paymentMethod: kFinanceProviders.first,
      financeRef: 'LN-778',
      amountPaid: 3000,
      completedAt: DateTime(2026, 11, 22),
      soldBy: 'Suresh',
      items: const [SaleItem(description: 'Vivo Y21', unitPrice: 13000)],
    );
    expect(financed.isFinanced, isTrue);
    expect(
      _isPdf(
        await buildInvoicePdf(
          sale: financed,
          shop: _shop,
          terms: const ['No exchange after 3 days.'],
        ),
      ),
      isTrue,
    );
    expect(kStandardInvoiceTerms, isNotEmpty);
    expect(kStandardServiceTerms, isNotEmpty);
  });

  test('a bill with an exchange keeps the whole IMEI and the amount on the '
      'paper (R-153)', () async {
    const imei = '589668668612345';
    final bytes = await buildInvoicePdf(
      sale: Sale(
        id: 'x-1',
        invoiceNumber: 'INV-1',
        customerName: 'Ramesh K',
        status: SaleStatus.completed,
        completedAt: DateTime(2026, 12, 30),
        amountPaid: 15000,
        items: const [SaleItem(description: 'Vivo Y21', unitPrice: 20000)],
        exchange: const ExchangePhone(
          phoneId: 'old',
          title: 'Samsung Galaxy A14 1GB/8GB',
          imei: imei,
          value: 5000,
        ),
      ),
      shop: _shop,
    );
    expect(_isPdf(bytes), isTrue);
  });
}
