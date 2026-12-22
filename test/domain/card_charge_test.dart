// The card charge (owner, 2026-12-22): a customer paying by card pays the
// shop's rate on top, on the part paid by card. Stored on the bill or the
// repair with its rate; never owed; counted in by card in the cash book.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/reports/cash_book.dart';
import 'package:fm_shop/domain/sales/card_charge.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

void main() {
  final day = DateTime(2026, 12, 22, 11);
  final range = DateRange.day(day);

  group('the rate', () {
    test('per cent of the card part, rounded to paise', () {
      expect(cardChargeFor(18500, 2.5), 462.5);
      expect(cardChargeFor(1800, 1.5), 27);
      expect(cardChargeFor(0, 2.5), 0);
      expect(cardChargeFor(1000, 0), 0);
    });

    test('a repair is charged only when paid by card', () {
      expect(handOverCardCharge('Card', 1000, 2), 20);
      expect(handOverCardCharge('UPI', 1000, 2), 0);
      expect(handOverCardCharge('Cash', 1000, 2), 0);
    });

    test('2.5 reads as 2.5, 2 as 2', () {
      expect(pctText(2.5), '2.5');
      expect(pctText(2), '2');
      expect(pctText(2.0), '2');
    });
  });

  group('Settings', () {
    test('a shop that never set it: no charge, given back on a cancel', () {
      final s = ShopSettings.fromMap(const {});
      expect(s.cardDebitPct, 0);
      expect(s.cardCreditPct, 0);
      expect(s.cardChargeRefund, isTrue);
      expect(s.chargesForCards, isFalse);
    });

    test('kept and read back; each card its own rate', () {
      final s = ShopSettings.fromMap(
        ShopSettings(
          cardDebitPct: 2.5,
          cardCreditPct: 1.5,
          cardChargeRefund: false,
        ).toMap(),
      );
      expect(s.cardPct('Debit'), 2.5);
      expect(s.cardPct('Credit'), 1.5);
      expect(s.cardChargeRefund, isFalse);
      expect(s.chargesForCards, isTrue);
    });

    test('a rate above 20% reads as 20', () {
      expect(ShopSettings.fromMap(const {'cardDebitPct': 90}).cardDebitPct, 20);
    });
  });

  Sale cardSale({num charge = 250}) => Sale(
    id: 's',
    items: const [SaleItem(description: 'Phone', unitPrice: 10000)],
    paymentMethod: 'Card',
    amountPaid: 10000,
    paidBy: const {'Card': 10000},
    cardCharge: charge,
    cardKind: 'Debit',
    cardChargePct: 2.5,
    status: SaleStatus.completed,
    completedAt: day,
  );

  group('a bill', () {
    test('keeps its charge, card and rate; old bills read as none', () {
      final back = Sale.fromMap('s', cardSale().toMap());
      expect(back.cardCharge, 250);
      expect(back.cardKind, 'Debit');
      expect(back.cardChargePct, 2.5);
      final old = Sale.fromMap('o', const {'paymentMethod': 'Card'});
      expect(old.cardCharge, 0);
      expect(old.cardKind, '');
      expect(old.cardChargePct, 0);
    });

    test('no charge is still written, so an edit can take one off', () {
      final map = cardSale(charge: 0).copyWith(cardKind: '').toMap();
      expect(map['cardCharge'], 0);
      expect(map['cardKind'], '');
      expect(map.containsKey('cardChargePct'), isTrue);
    });

    test('the charge is never owed: the goods are the total', () {
      final s = cardSale();
      expect(s.total, 10000);
      expect(s.balanceDue, 0);
      expect(s.paidWithCharge, 10250);
      expect(s.paidAtCounterAll, 10250);
    });

    test('the cash book counts it in by card, not as another bill', () {
      final entries = saleCashEntries(cardSale(), range).toList();
      final card = entries.where((e) => e.method == 'Card');
      expect(card.fold<num>(0, (t, e) => t + e.amount), 10250);
      expect(entries.where((e) => e.countsAsBill), hasLength(1));
    });

    test('a refund of everything takes all of it back off the card', () {
      final cancelled = cardSale().copyWith(
        status: SaleStatus.cancelled,
        refund: Collection(amount: 10250, method: 'Card', at: day),
      );
      final total = saleCashEntries(
        cancelled,
        range,
      ).fold<num>(0, (t, e) => t + e.amount);
      expect(total, 0);
    });
  });

  group('a repair', () {
    test('keeps its charge; old jobs read as none', () {
      final o = ServiceOrder(
        id: 'r',
        brand: 'Samsung',
        model: 'A14',
        finalPrice: 1800,
        status: 'Completed',
        pickupPayment: Collection(amount: 1800, method: 'Card', at: day),
        cardCharge: 27,
        cardKind: 'Credit',
        cardChargePct: 1.5,
      );
      final back = ServiceOrder.fromMap('r', o.toMap());
      expect(back.cardCharge, 27);
      expect(back.cardKind, 'Credit');
      expect(back.cardChargePct, 1.5);
      expect(ServiceOrder.fromMap('x', const {}).cardCharge, 0);
      // In by card on the day it was paid, with the payment.
      final card = repairCashEntries(
        back,
        range,
      ).where((e) => e.method == 'Card');
      expect(card.fold<num>(0, (t, e) => t + e.amount), 1827);
    });
  });
}
