import 'package:flutter_test/flutter_test.dart';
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
}
