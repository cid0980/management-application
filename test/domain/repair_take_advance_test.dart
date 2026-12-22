import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/common/counters.dart';
import 'package:fm_shop/domain/sales/sale.dart' show Collection;
import 'package:fm_shop/domain/service/service_order.dart';

ServiceOrder _job({
  String status = 'In Progress',
  num advance = 0,
  List<Collection> payments = const [],
}) => ServiceOrder(
  id: 'a',
  orderNumber: 'SO-20260304-001',
  customerPhone: '9876543210',
  brand: 'Samsung',
  model: 'Galaxy M14',
  complaints: const ['Not charging'],
  estimatedPrice: 2000,
  advancePaid: advance,
  payments: payments,
  status: status,
  receivedAt: DateTime(2026, 3, 1),
  expectedCompletionAt: DateTime(2026, 3, 4),
);

InMemoryServiceStore _store(ServiceOrder job) => InMemoryServiceStore(
  seed: [job],
  checklist: const ['Display OK'],
  counter: InMemoryCounter(),
  today: DateTime(2026, 3, 4),
);

void main() {
  group('one more advance on a job', () {
    test('an open job takes any amount above zero', () {
      expect(advanceProblem(_job(), 500), isNull);
      expect(advanceProblem(_job(), 0), 'Enter an amount above zero');
      expect(advanceProblem(_job(), -100), 'Enter an amount above zero');
    });

    test('a job that has gone back takes none', () {
      expect(advanceProblem(_job(status: 'Completed'), 500), isNotNull);
      expect(advanceProblem(_job(status: 'Returned'), 500), isNotNull);
    });

    test('it is added to the advance and kept as its own entry', () {
      final first = Collection(
        amount: 300,
        method: 'Cash',
        at: DateTime(2026, 3, 1),
      );
      final at = DateTime(2026, 3, 3);
      final taken = withAdvance(
        _job(advance: 300, payments: [first]),
        200,
        'UPI',
        at,
      );
      expect(taken.advancePaid, 500);
      expect(taken.payments, hasLength(2));
      expect(taken.payments.first.amount, 300);
      expect(taken.payments.last.amount, 200);
      expect(taken.payments.last.method, 'UPI');
      expect(taken.payments.last.at, at);
    });

    test('a job from before payments were kept keeps its first advance', () {
      // Its advance has no entry yet: it is kept, on the day the phone came
      // in, before the new one.
      final taken = withAdvance(
        _job(advance: 300),
        200,
        'Cash',
        DateTime(2026, 3, 3),
      );
      expect(taken.advancePaid, 500);
      expect([for (final p in taken.payments) p.amount], [300, 200]);
      expect(taken.payments.first.at, DateTime(2026, 3, 1));
    });
  });

  group('a hand-over that clears what is owed needs internet', () {
    test('paying all of it clears it; part now leaves some due', () {
      final job = _job(advance: 500);
      expect(handOverClears(job, null), isTrue);
      expect(handOverClears(job, 1500), isTrue);
      expect(handOverClears(job, 1000), isFalse);
      expect(handOverClears(job, 0), isFalse);
    });

    test('nothing to pay, or a phone already handed back, clears nothing', () {
      expect(handOverClears(_job(advance: 2000), null), isFalse);
      final back = _job(status: 'Completed')
          .copyWith(completedAt: DateTime(2026, 3, 3));
      expect(handOverClears(back, null), isFalse);
    });

    test('the wallet part comes off first', () {
      // ₹2,000 owed, ₹500 from the wallet: ₹1,500 now clears it.
      expect(handOverClears(_job(), 1500, wallet: 500), isTrue);
      expect(handOverClears(_job(), 1000, wallet: 500), isFalse);
    });
  });

  group('the store takes it', () {
    test('what is left to collect goes down by it', () async {
      final store = _store(_job(advance: 300));
      final after = await store.addAdvance('a', amount: 700, method: 'UPI');
      expect(after.advancePaid, 1000);
      expect(after.toCollect, 1000);
      expect(store.byId('a')!.payments.last.method, 'UPI');
      // Reports count both advances.
      expect(repairPayments(after).fold<num>(0, (t, p) => t + p.amount), 1000);
    });

    test('the first advance says how it was paid; one added later leaves '
        'that as it is (R-16)', () async {
      final store = _store(_job());
      final first = await store.addAdvance('a', amount: 500, method: 'Card');
      expect(first.advanceMethod, 'Card');
      final more = await store.addAdvance('a', amount: 200, method: 'UPI');
      expect(more.advanceMethod, 'Card');
      expect([for (final p in more.payments) p.method], ['Card', 'UPI']);
    });

    test('nothing is written for a closed job or a zero amount', () async {
      final closed = _store(_job(status: 'Completed', advance: 300));
      await expectLater(
        closed.addAdvance('a', amount: 100),
        throwsA(isA<String>()),
      );
      expect(closed.byId('a')!.advancePaid, 300);
      final open = _store(_job(advance: 300));
      await expectLater(
        open.addAdvance('a', amount: 0),
        throwsA(isA<String>()),
      );
      expect(open.byId('a')!.advancePaid, 300);
    });
  });
}
