import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/service/order_validation.dart';
import 'package:fm_shop/domain/service/service_order.dart';

void main() {
  group('an advance taken at intake', () {
    test('comes off what is collected at pickup', () {
      const o = ServiceOrder(id: 'o', estimatedPrice: 2500, advancePaid: 500);
      expect(o.toCollect, 2000);
      expect(o.copyWith(finalPrice: 3000).toCollect, 2500);
    });

    test('never asks for a negative amount, and says there is change', () {
      const o = ServiceOrder(id: 'o', estimatedPrice: 400, advancePaid: 500);
      expect(o.toCollect, 0);
      expect(o.advanceExceedsCharge, isTrue);
      expect(validateOrder(o).warnings['advancePaid'], isNotNull);
    });

    test('round-trips through the document; old records read as none', () {
      const o = ServiceOrder(id: 'o', advancePaid: 750);
      expect(ServiceOrder.fromMap('o', o.toMap()).advancePaid, 750);
      expect(ServiceOrder.fromMap('o', const {}).advancePaid, 0);
    });

    test('a negative advance is refused', () {
      const o = ServiceOrder(id: 'o', advancePaid: -1);
      expect(validateOrder(o).errors['advancePaid'], isNotNull);
    });
  });

  group('what the final bill charges', () {
    test('a repaired phone: the charge, or the estimate until it is set', () {
      const o = ServiceOrder(
        id: 'o',
        status: 'Completed',
        estimatedPrice: 1500,
      );
      expect(billCharge(o), 1500);
      expect(billCharge(o.copyWith(finalPrice: 1800)), 1800);
    });

    test('a phone returned unrepaired: only the advance the shop kept', () {
      // The bill printed the ₹1,500 estimate as the service charge and then
      // "FULLY PAID" for a phone given back unrepaired with its advance
      // refunded: no work, no money kept.
      const refunded = ServiceOrder(
        id: 'o',
        status: 'Returned',
        estimatedPrice: 1500,
        advancePaid: 500,
      );
      expect(billCharge(refunded), 0);
      // The advance kept as the fee is what it charged.
      expect(billCharge(refunded.copyWith(finalPrice: 500)), 500);
    });
  });
}
