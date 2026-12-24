// Money is tapped, never assumed (owner, 2026-12-24): the sums behind the
// questions the forms now ask.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/inventory/purchase_validation.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/ui/screens/products/missing_cost.dart';
import 'package:fm_shop/ui/screens/sales/finance_to_receive.dart';
import 'package:fm_shop/ui/widgets/card_charge_picker.dart';

SecondHandDevice _phone({
  num price = 10000,
  List<SellerPayment>? paid,
}) => SecondHandDevice(
  id: 'sh-1',
  brand: 'Samsung',
  model: 'A14',
  purchasePrice: price,
  sellerPayments: paid,
);

Sale _bill({
  String id = 'bill-1',
  String method = 'Bajaj Finance',
  num price = 30000,
  num down = 5000,
  SaleStatus status = SaleStatus.completed,
  DateTime? received,
}) => Sale(
  id: id,
  items: [SaleItem(description: 'Phone', unitPrice: price)],
  amountPaid: down,
  paymentMethod: method,
  status: status,
  financeReceivedAt: received,
  completedAt: DateTime(2026, 12, 20),
);

void main() {
  group('Buy phone: a price raised on an edit', () {
    test('the rise is what is now owed, to ask about', () {
      final before = _phone(
        paid: const [SellerPayment(amount: 10000, method: 'Cash')],
      );
      expect(extraOwedAfterEdit(before, _phone(price: 12000)), 2000);
    });

    test('a rise inside what was still owed is only the new part', () {
      // ₹10,000 phone, ₹4,000 paid: ₹6,000 owed already. Raised to ₹11,000:
      // ₹1,000 more is owed, and that is what is asked about.
      final before = _phone(
        paid: const [SellerPayment(amount: 4000, method: 'UPI')],
      );
      expect(extraOwedAfterEdit(before, _phone(price: 11000)), 1000);
    });

    test('a price kept or lowered asks nothing', () {
      final before = _phone(
        paid: const [SellerPayment(amount: 10000, method: 'Cash')],
      );
      expect(extraOwedAfterEdit(before, _phone()), 0);
      expect(extraOwedAfterEdit(before, _phone(price: 9000)), 0);
    });

    test('a record from before payments were kept asks nothing', () {
      expect(extraOwedAfterEdit(_phone(), _phone(price: 15000)), 0);
    });
  });

  group('Seller has no ID', () {
    test('is kept on the phone and read back', () {
      final p = _phone().copyWith(sellerHadNoId: true);
      final back = SecondHandDevice.fromMap(p.id, p.toMap());
      expect(back.sellerHadNoId, isTrue);
      expect(back.hasIdProof, isFalse);
    });

    test('an older record reads as not ticked', () {
      final map = _phone().toMap()..remove('sellerHadNoId');
      expect(SecondHandDevice.fromMap('sh-1', map).sellerHadNoId, isFalse);
    });
  });

  group('Finance to receive', () {
    test('a finished financed bill: the total less the down payment', () {
      expect(_bill().financeToReceive, 25000);
    });

    test('received, a draft, a cancelled or a cash bill: nothing', () {
      expect(_bill(received: DateTime(2026, 12, 23)).financeToReceive, 0);
      expect(_bill(status: SaleStatus.draft).financeToReceive, 0);
      expect(_bill(status: SaleStatus.cancelled).financeToReceive, 0);
      expect(_bill(method: 'Cash', down: 0).financeToReceive, 0);
    });

    test('the list holds only bills still to receive, oldest first', () {
      final older = Sale(
        id: 'bill-0',
        items: const [SaleItem(description: 'Phone', unitPrice: 20000)],
        amountPaid: 2000,
        paymentMethod: 'Bajaj Finance',
        status: SaleStatus.completed,
        completedAt: DateTime(2026, 12, 1),
      );
      final list = financeToReceive([
        _bill(),
        _bill(id: 'bill-2', received: DateTime(2026, 12, 22)),
        older,
      ]);
      expect(list.map((s) => s.id), ['bill-0', 'bill-1']);
    });

    test('Received marks it, and a saved bill never clears it', () {
      final done = _bill();
      expect(done.toMap().containsKey('financeReceivedAt'), isFalse);
      final when = DateTime(2026, 12, 24, 10);
      final marked = done.copyWith(financeReceivedAt: when);
      expect(marked.financeToReceive, 0);
      expect(
        Sale.fromMap(marked.id, {
          ...marked.toMap(),
          'financeReceivedAt': when.toIso8601String(),
        }).financeReceivedAt,
        when,
      );
    });
  });

  group('A line made cheaper says why', () {
    test('the reason is kept on the line and read back', () {
      const line = SaleItem(
        description: 'Cover',
        unitPrice: 300,
        discount: 50,
        discountReason: 'Regular customer',
      );
      final back = SaleItem.fromMap(line.toMap());
      expect(back.discountReason, 'Regular customer');
      expect(back.withCostPrice(100).discountReason, 'Regular customer');
      expect(back.copyWith(unitPrice: 250).discountReason, 'Regular customer');
    });

    test('a line with no reason writes none', () {
      const line = SaleItem(description: 'Cover', unitPrice: 300);
      expect(line.toMap().containsKey('discountReason'), isFalse);
      expect(SaleItem.fromMap(line.toMap()).discountReason, '');
    });
  });

  group('Products with no cost price', () {
    test('listed until a cost is set; hidden and deleted ones left out', () {
      final products = [
        const Product(id: 'a', name: 'Cover', sellingPrice: 300),
        const Product(
          id: 'b',
          name: 'Glass',
          sellingPrice: 200,
          costPrice: 80,
        ),
        const Product(id: 'c', name: 'Old', sellingPrice: 100, hidden: true),
        const Product(id: 'd', name: 'Gone', sellingPrice: 100, deleted: true),
      ];
      expect(productsMissingCost(products).map((p) => p.id), ['a']);
    });
  });

  group('A card picked, never assumed', () {
    test('no card picked: no rate is used', () {
      final settings = ShopSettings(cardDebitPct: 1, cardCreditPct: 2);
      final taken = moneyTaken(1000, 'Card', null, settings);
      expect(taken.cardChargePct, 0);
      expect(taken.cardKind, '');
    });

    test('a card picked: its own rate', () {
      final settings = ShopSettings(cardDebitPct: 1, cardCreditPct: 2);
      final taken = moneyTaken(1000, 'Card', 'Credit', settings);
      expect(taken.cardChargePct, 2);
      expect(taken.cardKind, 'Credit');
    });
  });
}
