import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';

/// A walk-in bill: "Walk-in" picked, nobody named.
Sale _walkIn({
  List<SaleItem> items = const [
    SaleItem(description: 'Back cover', unitPrice: 150),
  ],
  String method = 'Cash',
  num paid = 150,
  num walletUsed = 0,
  bool walkIn = true,
}) => Sale(
  id: 'w',
  items: items,
  paymentMethod: method,
  amountPaid: paid,
  walletUsed: walletUsed,
  walkIn: walkIn,
);

void main() {
  group('a walk-in bill needs no customer', () {
    test('paid in full, with an accessory, it completes', () {
      final result = validateSale(_walkIn());
      expect(result.isValid, isTrue);
      expect(walkInRefusal(_walkIn()), isNull);
    });

    test('a product off the shelf with no IMEI is fine too', () {
      final sale = _walkIn(
        items: const [
          SaleItem(
            description: 'Charger',
            unitPrice: 400,
            source: LineSource.product,
            recordId: 'p-1',
          ),
        ],
        paid: 400,
      );
      expect(validateSale(sale).isValid, isTrue);
    });

    test('without Walk-in picked, a customer is still needed, as before', () {
      final result = validateSale(_walkIn(walkIn: false));
      expect(
        result.errors['customer'],
        'A customer is needed — pick one or add them',
      );
    });
  });

  group('a walk-in bill is refused when it needs somebody', () {
    test('something left owed: said on the payment step', () {
      final result = validateSale(_walkIn(paid: 100));
      expect(result.errors['amountPaid'], walkInCode(WalkInRefusal.owed));
      expect(result.errors.containsKey('customer'), isFalse);
    });

    test('nothing paid at all is owed too', () {
      expect(walkInRefusal(_walkIn(paid: 0)), WalkInRefusal.owed);
    });

    test('a second-hand phone', () {
      final sale = _walkIn(
        items: const [
          SaleItem(
            description: 'Galaxy A54',
            unitPrice: 18500,
            source: LineSource.secondHand,
            recordId: 'sh-1',
          ),
        ],
        paid: 18500,
      );
      expect(walkInRefusal(sale), WalkInRefusal.handset);
      expect(
        validateSale(sale).errors['customer'],
        walkInCode(WalkInRefusal.handset),
      );
    });

    test('any line with an IMEI', () {
      final sale = _walkIn(
        items: const [
          SaleItem(
            description: 'New phone',
            unitPrice: 9000,
            imei: '356938035643809',
          ),
        ],
        paid: 9000,
      );
      expect(walkInRefusal(sale), WalkInRefusal.handset);
    });

    test('money from a wallet', () {
      final sale = _walkIn(walletUsed: 50);
      expect(walkInRefusal(sale), WalkInRefusal.wallet);
      expect(
        validateSale(sale).errors['customer'],
        walkInCode(WalkInRefusal.wallet),
      );
    });

    test('a financed bill', () {
      final sale = _walkIn(method: 'Bajaj Finance', paid: 0);
      expect(walkInRefusal(sale), WalkInRefusal.financed);
      expect(validateSale(sale).isValid, isFalse);
    });
  });

  test('a bill with a customer keeps every old rule, Walk-in or not', () {
    const sale = Sale(
      id: 's',
      customerPhone: '9876543210',
      items: [SaleItem(description: 'Cover', unitPrice: 150)],
      amountPaid: 0,
      walkIn: true,
    );
    // Owed, but somebody is on it: a warning, not a refusal.
    expect(validateSale(sale).isValid, isTrue);
  });

  group('stored and read back', () {
    test('kept on the bill and read back', () {
      final map = _walkIn().toMap();
      expect(map['walkIn'], isTrue);
      expect(map['customerName'], '');
      expect(map['customerPhone'], '');
      expect(Sale.fromMap('w', map).walkIn, isTrue);
    });

    test('always written, so a re-saved bill can take it off', () {
      expect(const Sale(id: 's').toMap()['walkIn'], isFalse);
    });

    test('an old bill without it is not a walk-in', () {
      expect(Sale.fromMap('s', const {}).walkIn, isFalse);
    });
  });

  group('a bill with nobody on it', () {
    test('reads as having no customer, and is found by "walk"', () {
      final sale = _walkIn();
      expect(sale.noCustomer, isTrue);
      expect(sale.matches('walk'), isTrue);
    });

    test('a bill with a name or a number has a customer', () {
      const named = Sale(id: 's', customerName: 'Ravi');
      const numbered = Sale(id: 's', customerPhone: '9876543210');
      expect(named.noCustomer, isFalse);
      expect(numbered.noCustomer, isFalse);
      expect(named.matches('walk'), isFalse);
    });
  });
}
