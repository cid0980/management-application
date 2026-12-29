import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/sales/sale.dart' show Collection;
import 'package:fm_shop/domain/service/outside_labour.dart';
import 'package:fm_shop/domain/service/service_order.dart';

ServiceOrder _job(
  String id, {
  String by = '',
  num cost = 0,
  List<num> paid = const [],
  int day = 1,
}) => ServiceOrder(
  id: id,
  orderNumber: 'SO-$id',
  customerName: 'Ramesh K',
  customerPhone: '9876543210',
  brand: 'Samsung',
  model: 'Galaxy M14',
  complaints: const ['Not charging'],
  estimatedPrice: 1400,
  outsideLabourCost: cost,
  outsideLabourBy: by,
  outsideLabourPayments: [
    for (final p in paid)
      Collection(amount: p, method: 'Cash', at: DateTime(2026, 3, day)),
  ],
  receivedAt: DateTime(2026, 3, day),
);

void main() {
  test('adds up each person: agreed, paid and still owed', () {
    final balances = outsideLabourBalances([
      _job('a', by: 'Raju', cost: 500, paid: [200], day: 2),
      _job('b', by: 'Raju', cost: 300, day: 1),
      _job('c', by: 'Mani', cost: 100, paid: [100]),
      _job('d', cost: 0),
    ]);
    expect(balances.map((b) => b.name), ['Raju', 'Mani']);
    final raju = balances.first;
    expect(raju.agreed, 800);
    expect(raju.paid, 200);
    expect(raju.owed, 600);
    // The page shows the newest on top; a payment settles the oldest first.
    expect(raju.jobs.map((o) => o.id), ['a', 'b']);
    expect(raju.owedJobs.map((o) => o.id), ['b', 'a']);
    expect(balances.last.owed, 0);
    expect(totalOwedOutside(balances), 600);
  });

  test('a job with no person picked is its own group, listed last', () {
    final balances = outsideLabourBalances([
      _job('a', cost: 400),
      _job('b', by: 'Raju', cost: 100),
    ]);
    expect(balances.map((b) => b.name), ['Raju', '']);
    expect(balances.last.owed, 400);
  });

  test('the same job given twice counts once', () {
    final job = _job('a', by: 'Raju', cost: 500);
    expect(outsideLabourBalances([job, job]).single.owed, 500);
  });

  test('a person picked with no amount yet still shows, as not costed', () {
    final balances = outsideLabourBalances([
      _job('a', by: 'Raju'),
      _job('b', by: 'Raju', cost: 300),
      _job('c'),
    ]);
    expect(balances.map((b) => b.name), ['Raju']);
    expect(balances.single.jobs.length, 2);
    expect(balances.single.notCosted.map((o) => o.id), ['a']);
    expect(balances.single.owed, 300);
  });

  test('No cost on purpose is not "no amount yet" (flow review 16)', () {
    final balances = outsideLabourBalances([
      _job('a', by: 'Raju').copyWith(outsideCostNone: true),
      _job('b', by: 'Raju'),
    ]);
    expect(balances.single.jobs.length, 2);
    expect(balances.single.notCosted.map((o) => o.id), ['b']);
    expect(balances.single.owed, 0);
  });

  test('outside person alone is who does the job', () {
    final outside = _job('a', by: 'Raju');
    expect(outside.outsideOnly, isTrue);
    expect(outside.workedBy, 'Raju');
    expect(outside.matches('raju'), isTrue);
    final staff = outside.copyWith(technician: 'Suresh');
    expect(staff.outsideOnly, isFalse);
    expect(staff.workedBy, 'Suresh');
    expect(_job('b').workedBy, '');
  });

  group('the outside person of a job already paid stays (R-106)', () {
    final paid = _job('a', by: 'Raju', cost: 500, paid: [200]);

    test('another name is refused, the same or a first one is not', () {
      expect(
        outsidePersonChangeProblem(paid, 'Mani'),
        'Already paid Raju on this job, so the outside person cannot be '
        'changed',
      );
      expect(outsidePersonChangeProblem(paid, ''), isNotNull);
      expect(outsidePersonChangeProblem(paid, ' Raju '), isNull);
      expect(outsidePersonChangeProblem(paid, null), isNull);
      // Nothing paid yet: free to change.
      expect(outsidePersonChangeProblem(_job('b', by: 'Raju'), 'Mani'), isNull);
      // Paid with nobody named: a first name may go on.
      expect(
        outsidePersonChangeProblem(_job('c', cost: 300, paid: [100]), 'Mani'),
        isNull,
      );
    });

    test('the costs write keeps the money with Raju', () async {
      final store = InMemoryServiceStore(seed: [paid]);
      addTearDown(store.dispose);
      await expectLater(
        store.setCosts('a', outsideBy: 'Mani'),
        throwsA(isA<String>()),
      );
      expect(store.byId('a')!.outsideLabourBy, 'Raju');
      // The cost alone still changes.
      final after = await store.setCosts('a', outsideLabour: 600);
      expect(after.outsideLabourCost, 600);
      expect(after.outsideLabourBy, 'Raju');
    });

    test('nor does an edit of the repair form move it', () async {
      final store = InMemoryServiceStore(seed: [paid]);
      addTearDown(store.dispose);
      await expectLater(
        store.save(paid.copyWith(outsideLabourBy: 'Mani'), opened: paid),
        throwsA(isA<String>()),
      );
      expect(store.byId('a')!.outsideLabourBy, 'Raju');
    });
  });
}
