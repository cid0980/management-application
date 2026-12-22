/// EXAMPLE PAPERS FOR CHOOSING A DESIGN
///
/// Settings shows each design with example details (a made-up customer, phone
/// and amounts), so an owner sees what a paper will look like before using it.
/// Nothing here is saved or sent anywhere.
library;

import 'dart:typed_data';

import '../../domain/attendance/attendance_rules.dart';
import '../../domain/attendance/day_sheet.dart';
import '../../domain/attendance/punch.dart';
import '../../domain/attendance/salary.dart';
import '../../domain/inventory/second_hand_device.dart';
import '../../domain/printing/print_look.dart';
import '../../domain/sales/sale.dart';
import '../../domain/sales/sale_item.dart';
import '../../domain/service/service_order.dart';
import 'documents.dart';

/// The example paper of kind [doc], drawn with [shop] (which carries the
/// design to show in [ShopHeader.look]).
Future<Uint8List> samplePaperPdf(PrintDoc doc, ShopHeader shop) {
  switch (doc) {
    case PrintDoc.bill:
      return buildInvoicePdf(
        shop: shop,
        sale: Sale(
          id: 'sample',
          invoiceNumber: 'INV-SAMPLE-001',
          customerName: 'Sample Customer',
          customerPhone: '9876543210',
          paymentMethod: 'Cash',
          amountPaid: 12500,
          status: SaleStatus.completed,
          completedAt: DateTime.now(),
          items: const [
            SaleItem(description: 'Sample phone 6/128', unitPrice: 12000),
            SaleItem(
              description: 'Tempered glass',
              unitPrice: 250,
              quantity: 2,
            ),
          ],
        ),
      );
    case PrintDoc.jobCard:
      return buildJobCardPdf(
        shop: shop,
        order: _order(),
        checklist: const ['Switches on', 'Screen cracked', 'Charges'],
        // Empty: the title the shop chose in Bill and print details, so its
        // card there shows the shop's own word.
      );
    case PrintDoc.finalBill:
      return buildFinalBillPdf(
        shop: shop,
        order: _order().copyWith(
          status: 'Completed',
          finalPrice: 4200,
          completedAt: DateTime.now(),
        ),
      );
    case PrintDoc.declaration:
      return buildPurchaseDeclarationPdf(
        shop: shop,
        staffName: 'Staff name',
        device: SecondHandDevice(
          id: 'sample',
          brand: 'Apple',
          model: 'iPhone 11',
          ram: '4GB',
          rom: '128GB',
          imei: '356789012345678',
          purchasePrice: 15000,
          sellerName: 'Sample Seller',
          sellerPhone: '9000011111',
          sellerAddress: '12 Gandhi Road, Erode - 638001',
          sellerIdProof: 'Aadhaar 123456789012',
          sellerIdVerified: true,
          agreementAcceptedAt: DateTime.now(),
          purchasedAt: DateTime.now(),
        ),
      );
    case PrintDoc.payslip:
      const rules = AttendanceRules(
        opensAt: '10:00',
        closesAt: '18:00',
        halfDayHours: 4,
        overtimePerHour: 60,
      );
      final today = DateTime.now();
      final first = DateTime(today.year, today.month - 1);
      final punches = [
        for (var d = 1; d <= 24; d++) ...[
          Punch(
            id: 'i$d',
            uid: 'sample',
            kind: PunchKind.pin,
            at: DateTime(first.year, first.month, d, 10),
          ),
          Punch(
            id: 'o$d',
            uid: 'sample',
            kind: PunchKind.pout,
            at: DateTime(first.year, first.month, d, d % 5 == 0 ? 20 : 18),
          ),
        ],
      ];
      return buildPayslipsPdf(
        shop: shop,
        slips: [
          Payslip(
            name: 'Sample Staff',
            role: 'Staff',
            month: calculateSalary(
              uid: 'sample',
              year: first.year,
              month: first.month,
              rate: const PayRate(
                uid: 'sample',
                basis: PayBasis.monthly,
                rate: 15000,
              ),
              rules: rules,
              summary: monthSummary(
                punches,
                rules,
                year: first.year,
                month: first.month,
                now: today,
              ),
              advances: const [],
              lines: const [],
            ),
          ),
        ],
      );
  }
}

ServiceOrder _order() => ServiceOrder(
  id: 'sample',
  orderNumber: 'SRV-SAMPLE-001',
  customerName: 'Sample Customer',
  customerPhone: '9876543210',
  brand: 'Samsung',
  model: 'Galaxy A54',
  imei: '490154203237518',
  lockType: 'Pattern',
  lockValue: '1-2-3-6-9',
  accessories: const ['Charger', 'Back cover'],
  complaints: const ['Display broken', 'Battery drains'],
  complaintNotes: 'Dropped last week',
  estimatedPrice: 4500,
  technician: 'Mani',
  status: 'Received',
  receivedAt: DateTime.now(),
  expectedCompletionAt: DateTime.now().add(const Duration(days: 2)),
);
