import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/offline_write.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/common/counters.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/reports/cash_book.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/service_order.dart';

/// The card charge on every card payment, not only the one at the counter
/// (owner, 2026-12-22): a repair's advance, a balance collected later.
final _day = DateTime(2026, 12, 22, 11);
final _today = DateRange(DateTime(2026, 12, 22), DateTime(2026, 12, 23));

ServiceOrder _job({num advance = 0, List<Collection> payments = const []}) =>
    ServiceOrder(
      id: 'a',
      brand: 'Vivo',
      model: 'Y21',
      estimatedPrice: 3000,
      advancePaid: advance,
      advanceMethod: 'Card',
      payments: payments,
      receivedAt: _day,
    );

Collection _card(num amount) => Collection.taken(
  amount: amount,
  method: 'Card',
  at: _day,
  cardKind: 'Debit',
  cardChargePct: 2.5,
);

InMemoryServiceStore _store(ServiceOrder job) => InMemoryServiceStore(
  seed: [job],
  checklist: const ['Display OK'],
  counter: InMemoryCounter(),
  today: _day,
);

void main() {
  group('one payment', () {
    test('by card has the charge on top; cash and UPI have none', () {
      expect(_card(1000).amount, 1000);
      expect(_card(1000).charge, 25);
      expect(_card(1000).withCharge, 1025);
      for (final m in ['Cash', 'UPI']) {
        final p = Collection.taken(
          amount: 1000,
          method: m,
          cardKind: 'Debit',
          cardChargePct: 2.5,
        );
        expect(p.charge, 0);
        expect(p.cardKind, '');
      }
    });

    test('is saved and read back; an old one stays exactly as it was', () {
      final back = Collection.fromMap(_card(1000).toMap());
      expect(back.charge, 25);
      expect(back.cardKind, 'Debit');
      expect(back.cardChargePct, 2.5);
      final old = {'amount': 5, 'method': 'Cash', 'at': _day.toIso8601String()};
      expect(Collection.fromMap(old).toMap(), old);
      // So offline it is only added to, never written over.
      final updates = offlineUpdates(
        {
          'payments': [old],
        },
        {
          'payments': [Collection.fromMap(old).toMap(), _card(1000).toMap()],
        },
      );
      expect(updates['payments'], isNot(isA<List>()));
    });
  });

  group("a repair's advance", () {
    test('a new one is charged; the balance is not touched', () {
      final list = advanceAfterEdit(
        null,
        1000,
        'Card',
        _day,
        cardKind: 'Debit',
        cardChargePct: 2.5,
      );
      expect(list.single.charge, 25);
      final o = _job(advance: 1000, payments: list);
      expect(o.toCollect, 2000);
      expect(repairTakingsOn([o], _day), 1025);
      expect(repairCashEntries(o, _today).single.amount, 1025);
    });

    test('an edit charges only what was added, and nothing when unchanged', () {
      final o = _job(advance: 1000, payments: [_card(1000)]);
      List<Collection> edit(num to, String method) => advanceAfterEdit(
        o,
        to,
        method,
        _day,
        cardKind: 'Credit',
        cardChargePct: 1.5,
      );
      expect(edit(1000, 'Card'), hasLength(1));
      expect(edit(1400, 'Card').last.charge, 6);
      // Taken down again: at the rate it was taken at.
      expect(edit(600, 'Card').last.charge, -10);
      expect(edit(600, 'Cash').last.charge, 0);
      // None left: all of its charge goes, whatever way it went back.
      final gone = edit(0, 'Cash');
      expect(gone.fold<num>(0, (t, p) => t + p.charge), 0);
    });

    test('taken later on the job page', () async {
      final store = _store(_job());
      final o = await store.addAdvance(
        'a',
        amount: 500,
        method: 'Card',
        cardKind: 'Credit',
        cardChargePct: 1.5,
      );
      expect(o.advancePaid, 500);
      expect(o.payments.single.charge, 7.5);
      expect(repairCardCharges(o).single.amount, 7.5);
    });

    test(
      'paid on two cards, then given back: no charge is left on the bill',
      () async {
        final credit = Collection.taken(
          amount: 400,
          method: 'Card',
          at: _day,
          cardKind: 'Credit',
          cardChargePct: 1.5,
        );
        final job = _job(advance: 1400, payments: [_card(1000), credit]);
        expect(repairCardCharges(job), hasLength(2));
        final o = await _store(job).markReturned('a', reason: 'No parts');
        expect(o.payments.last.withCharge, -1431);
        expect(repairCardCharges(o), isEmpty);
        // Brought down by 400 at the credit rate: 25 of the 31 stays.
        final less = job.copyWith(
          advancePaid: 1000,
          payments: advanceAfterEdit(job, 1000, 'Card', _day),
        );
        expect(
          repairCardCharges(less).fold<num>(0, (t, l) => t + l.amount),
          25,
        );
      },
    );

    test('given back on a phone returned unrepaired, with its charge or '
        'without (Settings)', () async {
      for (final (withIt, left) in [(true, 0), (false, 25)]) {
        final store = _store(_job(advance: 1000, payments: [_card(1000)]));
        final o = await store.markReturned(
          'a',
          reason: 'No parts',
          refundMethod: 'Cash',
          refundCardCharge: withIt,
        );
        expect(o.payments.last.withCharge, withIt ? -1025 : -1000);
        expect(advanceCardCharge(o), left);
      }
    });
  });

  test('an advance in cash and by card goes back the same ways, the card '
      'part with its charge (R-104)', () async {
    final job = _job(
      advance: 1300,
      payments: [
        Collection(amount: 300, method: 'Cash', at: _day),
        _card(1000),
      ],
    );
    final o = await _store(job).markReturned('a', reason: 'No parts');
    expect(
      [for (final p in o.payments.skip(2)) (p.method, p.withCharge)],
      [('Cash', -300), ('Card', -1025)],
    );
    expect(advanceParts(o), isEmpty);
    // All of it in cash, when that is what was picked.
    final cash = await _store(job)
        .markReturned('a', reason: 'No parts', refundMethod: 'Cash');
    expect(cash.payments.last.method, 'Cash');
    expect(cash.payments.last.amount, -1300);
  });

  test('a repair balance collected later by card', () async {
    final store = _store(
      _job().copyWith(
        status: 'Completed',
        completedAt: _day,
        finalPrice: 3000,
        creditLeft: 1000,
      ),
    );
    final o = await store.collectDue(
      'a',
      amount: 400,
      method: 'Card',
      cardKind: 'Debit',
      cardChargePct: 2.5,
    );
    expect(repairBalanceDue(o), 600);
    expect(o.duePayments.single.withCharge, 410);
    expect(repairTakingsOn([o], DateTime.now()), 410);
  });

  test('a bill balance collected later: owed, paid, cash book, refund', () {
    final sale = Sale(
      id: 's',
      status: SaleStatus.completed,
      completedAt: _day,
      paymentMethod: 'Cash',
      paidBy: const {'Cash': 600},
      amountPaid: 1000,
      items: const [SaleItem(description: 'Phone', unitPrice: 1000)],
      collections: [_card(400)],
    );
    expect(sale.balanceDue, 0);
    expect(sale.allCardCharge, 10);
    expect(sale.paidWithCharge, 1010);
    expect(sale.paidAtCounterAll, 1010);
    num sum(Sale s) =>
        saleCashEntries(s, _today).fold<num>(0, (t, e) => t + e.amount);
    expect(sum(sale), 1010);
    // Cancelled, everything back the way it came: nothing left.
    final cancelled = sale.copyWith(
      status: SaleStatus.cancelled,
      refund: Collection(amount: 1010, method: 'Split', at: _day),
    );
    expect(sum(cancelled), 0);
  });
}
