import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/domain/customers/wallet.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/suppliers/supplier_purchase.dart';

/// The payment note (owner, 2026-12-29): kept with its own payment.
void main() {
  final day = DateTime(2026, 12, 29, 10);

  ServiceOrder job({num advance = 0, List<Collection> payments = const []}) =>
      ServiceOrder(
        id: 'a',
        orderNumber: 'SO-1',
        customerPhone: '9876543210',
        brand: 'Samsung',
        model: 'M14',
        estimatedPrice: 2000,
        advancePaid: advance,
        payments: payments,
        status: 'In Progress',
        receivedAt: day,
      );

  test(
    'it is read back, and an old payment without one is written as it was',
    () {
      final c = Collection.taken(
        amount: 100,
        method: 'UPI',
        at: day,
        note: "Brother's GPay",
      );
      expect(Collection.fromMap(c.toMap()).note, "Brother's GPay");
      expect(
        Collection(amount: 100, method: 'UPI', at: day).toMap(),
        isNot(contains('note')),
      );
      final s = SellerPayment(amount: 5, method: 'Cash', at: day, note: 'x');
      expect(SellerPayment.fromMap(s.toMap()).note, 'x');
      final p = SupplierPayment(amount: 5, method: 'Cash', at: day, note: 'y');
      expect(SupplierPayment.fromMap(p.toMap()).note, 'y');
      const w = WalletMove(
        kind: WalletMoveKind.credit,
        amount: 5,
        reason: 'r',
        note: 'z',
      );
      expect(WalletMove.fromMap(w.toMap()).note, 'z');
    },
  );

  test('a bill keeps its note, clears it, and an old bill opens without', () {
    const bill = Sale(id: 's', paymentNote: 'Father paid');
    expect(Sale.fromMap('s', bill.toMap()).paymentNote, 'Father paid');
    expect(const Sale(id: 's').toMap()['paymentNote'], '');
    expect(Sale.fromMap('s', const {}).paymentNote, '');
  });

  test('collected later: the note is on that payment', () async {
    final store = InMemorySalesStore(
      stock: InMemorySecondHandStore(seed: const []),
      products: InMemoryProductStore(seed: const []),
      customers: InMemoryCustomerStore(seed: const []),
      seed: [
        const Sale(
          id: 's',
          status: SaleStatus.completed,
          items: [SaleItem(description: 'Case', unitPrice: 500)],
        ),
      ],
    );
    await store.collect('s', 200, isAdmin: true, note: 'Son came');
    expect(store.byId('s')!.collections.single.note, 'Son came');
  });

  group('the advance on a repair', () {
    final first = Collection(
      amount: 500,
      method: 'Cash',
      at: day,
      note: 'Wife paid',
    );
    final opened = job(advance: 500, payments: [first]);
    final later = day.add(const Duration(days: 1));

    test('a new one takes the note', () {
      expect(
        advanceAfterEdit(null, 500, 'Cash', day, note: 'n').single.note,
        'n',
      );
    });

    test('an edit loads it back, changes it and clears it', () {
      expect(lastAdvanceNote(opened), 'Wife paid');
      for (final typed in ['Sister paid', '']) {
        final edited = opened.copyWith(
          payments: advanceAfterEdit(opened, 500, 'Cash', later, note: typed),
        );
        final edit = repairEdit(
          opened: opened,
          edited: edited,
          current: opened,
        );
        final saved = (edit.set['payments']! as List).single as Map;
        expect(saved['note'] ?? '', typed);
        expect(saved['amount'], 500);
        expect(edit.set, isNot(contains('advancePaid')));
      }
    });

    test('nothing touched writes no payments', () {
      final edited = opened.copyWith(
        payments: advanceAfterEdit(
          opened,
          500,
          'Cash',
          later,
          note: 'Wife paid',
        ),
      );
      final edit = repairEdit(opened: opened, edited: edited, current: opened);
      expect(edit.set, isNot(contains('payments')));
    });

    test('more taken: the new note is on the new payment only', () {
      final all = advanceAfterEdit(opened, 700, 'UPI', later, note: 'Son');
      expect([for (final p in all) p.note], ['Wife paid', 'Son']);
      final same = advanceAfterEdit(
        opened,
        700,
        'UPI',
        later,
        note: 'Wife paid',
      );
      expect([for (final p in same) p.note], ['Wife paid', '']);
    });

    test('a payment taken on another phone meanwhile is kept', () {
      final current = opened.copyWith(
        advancePaid: 800,
        payments: [
          first,
          Collection(amount: 300, method: 'UPI', at: later, note: 'other'),
        ],
      );
      final edited = opened.copyWith(
        payments: advanceAfterEdit(opened, 500, 'Cash', later, note: 'new'),
      );
      final edit = repairEdit(opened: opened, edited: edited, current: current);
      expect(
        [for (final p in edit.set['payments']! as List) (p as Map)['note']],
        ['new', 'other'],
      );
    });
  });
}
