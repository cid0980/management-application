import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/reports/cash_book.dart';
import 'package:fm_shop/domain/sales/due_payments.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/service/repair_dues.dart';
import 'package:fm_shop/domain/service/service_order.dart';

DateTime _d(int day) => DateTime(2026, 12, day, 11);

ServiceOrder _job(
  String id, {
  num price = 1000,
  num advance = 0,
  String status = 'Ready',
  String phone = '9444400001',
  String? customerId,
  num creditLeft = 0,
  List<Collection> duePayments = const [],
  Collection? pickup,
}) => ServiceOrder(
  id: id,
  orderNumber: 'RO-$id',
  customerName: 'Ravi',
  customerPhone: phone,
  customerId: customerId,
  brand: 'Honor',
  model: 'X9b',
  estimatedPrice: price,
  finalPrice: price,
  advancePaid: advance,
  status: status,
  completedAt: status == 'Completed' ? _d(5) : null,
  creditLeft: creditLeft,
  duePayments: duePayments,
  pickupPayment: pickup,
);

void main() {
  group('how a hand-over divides the balance', () {
    test('no amount typed means the whole balance, nothing left due', () {
      final s = handOverSplit(_job('a', advance: 200), null);
      expect(s.paidNow, 800);
      expect(s.creditLeft, 0);
    });

    test('part now leaves the rest due; nothing now leaves all of it', () {
      final part = handOverSplit(_job('a', advance: 200), 300);
      expect(part.paidNow, 300);
      expect(part.creditLeft, 500);
      final none = handOverSplit(_job('a', advance: 200), 0);
      expect(none.paidNow, 0);
      expect(none.creditLeft, 800);
    });

    test('the wallet part comes off first, and the rest is split', () {
      final s = handOverSplit(_job('a', advance: 200), null, wallet: 300);
      expect(s.paidNow, 500);
      expect(s.creditLeft, 0);
      final part = handOverSplit(_job('a', advance: 200), 100, wallet: 300);
      expect(part.creditLeft, 400);
      expect(
        () => handOverSplit(_job('a', advance: 200), null, wallet: 801),
        throwsA(isA<String>()),
      );
    });

    test('discount and wallet are kept with the job, and an older job reads '
        'as none', () {
      final o = _job('a').copyWith(
        discount: 50,
        discountReason: 'Round off',
        discountBy: 'Owner',
        walletUsed: 200,
      );
      final back = ServiceOrder.fromMap('a', o.toMap());
      expect(back.discount, 50);
      expect(back.discountReason, 'Round off');
      expect(back.discountBy, 'Owner');
      expect(back.walletUsed, 200);
      final plain = _job('b').toMap();
      expect(plain.containsKey('discount'), isFalse);
      expect(plain.containsKey('walletUsed'), isFalse);
      expect(ServiceOrder.fromMap('b', plain).discount, 0);
    });

    test('more than is owed, or a negative, is refused with words', () {
      expect(
        () => handOverSplit(_job('a', advance: 200), 801),
        throwsA(contains('between ₹0 and what is owed (₹800)')),
      );
      expect(() => handOverSplit(_job('a'), -1), throwsA(isA<String>()));
    });
  });

  group('what is still owed on a handed-back job', () {
    test(
      'a job handed back in full, or older than this feature, owes nothing',
      () {
        expect(repairBalanceDue(_job('a', status: 'Completed')), 0);
      },
    );

    test('credit less what was collected since, never below zero', () {
      final j = _job(
        'a',
        status: 'Completed',
        creditLeft: 500,
        duePayments: [
          Collection(amount: 200, method: 'Cash', at: _d(8)),
          Collection(amount: 100, method: 'UPI', at: _d(9)),
        ],
      );
      expect(repairBalanceDue(j), 200);
      expect(
        repairBalanceDue(
          j.copyWith(
            duePayments: [
              ...j.duePayments,
              Collection(amount: 200, method: 'Cash', at: _d(10)),
            ],
          ),
        ),
        0,
      );
    });

    test('collecting is checked against what is owed', () {
      final j = _job('a', status: 'Completed', creditLeft: 500);
      expect(dueCollectionProblem(j, 500), isNull);
      expect(dueCollectionProblem(j, 0), contains('above zero'));
      expect(dueCollectionProblem(j, 501), contains('more than is owed'));
      expect(
        dueCollectionProblem(_job('b', status: 'Completed'), 10),
        contains('Nothing is owed'),
      );
    });

    test('credit and collections survive the database round trip; an old '
        'record has neither', () {
      final j = _job(
        'a',
        status: 'Completed',
        creditLeft: 500,
        duePayments: [Collection(amount: 100, method: 'UPI', at: _d(9))],
      );
      final back = ServiceOrder.fromMap('a', j.toMap());
      expect(back.creditLeft, 500);
      expect(back.duePayments.single.amount, 100);
      expect(repairBalanceDue(back), 400);
      final old = _job('b', status: 'Completed').toMap();
      expect(old.containsKey('creditLeft'), isFalse);
      expect(ServiceOrder.fromMap('b', old).creditLeft, 0);
    });
  });

  group('what the final bill says is due', () {
    test('₹1,000 job, ₹250 paid at pickup: ₹750 is due, not ₹1,000', () {
      final j = _job(
        'a',
        status: 'Completed',
        creditLeft: 750,
        pickup: Collection(amount: 250, method: 'Cash', at: _d(7)),
      );
      expect(j.toCollect, 1000, reason: 'the old number the bill printed');
      expect(billBalanceDue(j), 750);
      expect(paidAtPickup(j), 250);
      expect(paidAfterPickup(j), 0);
    });

    test('money collected later comes off the bill too', () {
      final j = _job(
        'a',
        status: 'Completed',
        creditLeft: 750,
        pickup: Collection(amount: 250, method: 'Cash', at: _d(7)),
        duePayments: [Collection(amount: 100, method: 'UPI', at: _d(9))],
      );
      expect(billBalanceDue(j), 650);
      expect(paidAfterPickup(j), 100);
    });

    test('handed back in full: nothing due, even with an advance', () {
      final j = _job('a', status: 'Completed', advance: 400);
      expect(billBalanceDue(j), 0);
    });

    test('still open: the charge less the advance', () {
      expect(billBalanceDue(_job('a', advance: 300)), 700);
    });
  });

  group('the repository', () {
    Future<InMemoryServiceStore> store(ServiceOrder o) async {
      final s = InMemoryServiceStore(
        seed: [o],
        checklist: const [],
        today: DateTime(2026, 12, 4),
      );
      addTearDown(s.dispose);
      return s;
    }

    test('hand-over with part paid records that part and the credit', () async {
      final s = await store(_job('a', advance: 200));
      final check = await s.complete('a', paidNow: 300, method: 'UPI');
      expect(check.allowed, isTrue);
      final o = s.byId('a')!;
      expect(o.status, 'Completed');
      expect(o.pickupPayment!.amount, 300);
      expect(o.pickupPayment!.method, 'UPI');
      expect(o.creditLeft, 500);
      expect(repairBalanceDue(o), 500);
    });

    test('part from the wallet: recorded once, not as counter money, and '
        'the rest split as usual', () async {
      final s = await store(_job('a', advance: 200));
      await s.complete('a', walletUsed: 300, paidNow: 400);
      final o = s.byId('a')!;
      expect(o.walletUsed, 300);
      expect(o.pickupPayment!.amount, 400);
      expect(o.creditLeft, 100);
      expect(repairPayments(o).fold<num>(0, (t, p) => t + p.amount), 600);
    });

    test('a discount is kept with why and who', () async {
      final s = await store(_job('a', price: 900));
      await s.complete(
        'a',
        discount: 100,
        discountReason: 'Regular',
        discountBy: 'Owner',
      );
      final o = s.byId('a')!;
      expect((o.discount, o.discountReason, o.discountBy), (
        100,
        'Regular',
        'Owner',
      ));
      expect(o.chargeBeforeDiscount, 1000);
      expect(o.pickupPayment!.amount, 900);
    });

    test('nothing paid now records no pickup money, only the credit', () async {
      final s = await store(_job('a'));
      await s.complete('a', paidNow: 0);
      final o = s.byId('a')!;
      expect(o.pickupPayment, isNull);
      expect(o.creditLeft, 1000);
    });

    test(
      'the usual hand-over is unchanged: all collected, nothing due',
      () async {
        final s = await store(_job('a', advance: 200));
        await s.complete('a');
        final o = s.byId('a')!;
        expect(o.pickupPayment!.amount, 800);
        expect(o.creditLeft, 0);
        expect(repairBalanceDue(o), 0);
      },
    );

    test('more than owed is refused and nothing is written', () async {
      final s = await store(_job('a'));
      await expectLater(s.complete('a', paidNow: 1500), throwsA(isA<String>()));
      expect(s.byId('a')!.status, 'Ready');
    });

    test('collecting later clears the balance, a day at a time', () async {
      final s = await store(_job('a'));
      await s.complete('a', paidNow: 400);
      await s.collectDue('a', amount: 250, method: 'UPI');
      expect(repairBalanceDue(s.byId('a')!), 350);
      await s.collectDue('a', amount: 350);
      expect(repairBalanceDue(s.byId('a')!), 0);
      expect(s.byId('a')!.duePayments.map((p) => p.amount), [250, 350]);
      await expectLater(s.collectDue('a', amount: 1), throwsA(isA<String>()));
    });

    test(
      'the money collected later is in the cash book on its own day',
      () async {
        final s = await store(_job('a'));
        await s.complete('a', paidNow: 400);
        await s.collectDue('a', amount: 600, method: 'UPI');
        final o = s.byId('a')!;
        final today = DateTime.now();
        final book = buildCashBook(
          range: DateRange.day(today),
          sales: const [],
          orders: [o],
          stock: const [],
        );
        // The 400 at hand-over and the 600 later both came in today.
        expect(book.moneyIn, 1000);
        expect(book.flowOf('UPI').moneyIn, 600);
      },
    );
  });

  group('who owes, bills and repairs together', () {
    final due = [
      _job('a', status: 'Completed', creditLeft: 300, customerId: 'c1'),
      _job('b', status: 'Completed', creditLeft: 500, customerId: 'c1'),
      _job(
        'c',
        status: 'Completed',
        creditLeft: 900,
        phone: '9444400002',
        customerId: 'c2',
      ),
      // Not owing: handed back in full, still on the bench, fully collected.
      _job('d', status: 'Completed', customerId: 'c3'),
      _job('e', customerId: 'c4'),
      _job(
        'f',
        status: 'Completed',
        creditLeft: 100,
        customerId: 'c5',
        duePayments: [Collection(amount: 100, method: 'Cash', at: _d(9))],
      ),
    ];

    test('grouped by customer, most owed first, only what is owed', () {
      final accounts = repairDueAccounts(due);
      expect(accounts.map((a) => a.key), ['c2', 'c1']);
      expect(accounts.last.outstanding, 800);
      expect(accounts.last.orders.map((o) => o.id).toSet(), {'a', 'b'});
    });

    test('a customer owing on a bill and a repair is one customer', () {
      final bills = [
        DueAccount(
          customerId: 'c1',
          customerName: 'Ravi',
          customerPhone: '9444400001',
          sales: const [],
        ),
      ];
      final total = combinedDues(bills, repairDueAccounts(due));
      expect(total.customers, 2);
      expect(total.total, 800 + 900);
    });
  });
}
