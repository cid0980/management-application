// Bug review 23 Dec 2026, repair form items 1, 16, 19 and 23: a save sent
// twice, the way the advance was paid changed on an Edit, money given back
// on an Edit, and a warranty return at 0.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/sales/sale.dart' show Collection;
import 'package:fm_shop/domain/service/order_validation.dart';
import 'package:fm_shop/domain/service/service_order.dart';

final _day = DateTime(2026, 3, 1, 10);

ServiceOrder _job({
  String id = 'so-1',
  num advance = 500,
  String method = 'Cash',
  List<Collection>? payments,
}) => ServiceOrder(
  id: id,
  orderNumber: 'SO-1',
  customerId: 'c-1',
  customerPhone: '9876543210',
  brand: 'Vivo',
  model: 'Y21',
  imei: '354879104523681',
  complaints: const ['Not charging'],
  estimatedPrice: 2000,
  technician: 'Suresh',
  advancePaid: advance,
  advanceMethod: method,
  payments:
      payments ??
      [
        if (advance > 0) Collection(amount: advance, method: method, at: _day),
      ],
  status: 'In Progress',
  receivedAt: _day,
  expectedCompletionAt: _day.add(const Duration(days: 3)),
);

/// What the form sends for [opened] edited to [advance] by [method], with
/// its lines dated [at] (the form's first press of Save).
ServiceOrder _edited(
  ServiceOrder opened,
  num advance,
  String method,
  DateTime at, {
  String refundMethod = '',
}) => opened.copyWith(
  advancePaid: advance,
  advanceMethod: method,
  payments: advanceAfterEdit(
    opened,
    advance,
    method,
    at,
    refundMethod: refundMethod,
  ),
);

/// [edited] saved over [current], as both stores do.
ServiceOrder _save(ServiceOrder opened, ServiceOrder edited, ServiceOrder now) {
  final edit = repairEdit(opened: opened, edited: edited, current: now);
  return ServiceOrder.fromMap(now.id, edit.on(now.toMap()));
}

/// The advance by way of paying, from its lines.
Map<String, num> _byMethod(ServiceOrder o) {
  final out = <String, num>{};
  for (final p in advanceLedger(o)) {
    out[p.method] = (out[p.method] ?? 0) + p.amount;
  }
  out.removeWhere((_, v) => v == 0);
  return out;
}

void main() {
  group('a save sent again after "Not confirmed" (item 1)', () {
    test('500 -> 700 saved twice stays 700, with one line', () {
      final opened = _job();
      final at = DateTime(2026, 3, 5, 11, 30, 12, 345, 678);
      final edited = _edited(opened, 700, 'Cash', at);
      final once = _save(opened, edited, opened);
      expect(once.advancePaid, 700);
      // The first one went through; Save is pressed again with the same
      // form.
      final twice = _save(opened, edited, once);
      expect(twice.advancePaid, 700);
      expect(twice.payments.map((p) => p.amount), [500, 200]);
    });

    test('changed between the two presses: what the form says the second '
        'time', () {
      final opened = _job();
      final at = DateTime(2026, 3, 5, 11, 30);
      final once = _save(opened, _edited(opened, 700, 'Cash', at), opened);
      final again = _save(opened, _edited(opened, 800, 'Cash', at), once);
      expect(again.advancePaid, 800);
      expect(again.payments.map((p) => p.amount), [500, 300]);
    });

    test('money taken on another phone meanwhile is kept', () {
      final opened = _job();
      final at = DateTime(2026, 3, 5, 11, 30);
      final other = opened.copyWith(
        advancePaid: 600,
        payments: [
          ...opened.payments,
          Collection(amount: 100, method: 'UPI', at: DateTime(2026, 3, 5, 9)),
        ],
      );
      final edited = _edited(opened, 700, 'Cash', at);
      final once = _save(opened, edited, other);
      expect(once.advancePaid, 800);
      expect(_save(opened, edited, once).advancePaid, 800);
    });
  });

  group('only the way it was paid changed on an Edit (item 16)', () {
    test('Cash to UPI moves the money to UPI', () {
      final opened = _job();
      final at = DateTime(2026, 3, 5, 12);
      final after = _save(opened, _edited(opened, 500, 'UPI', at), opened);
      expect(after.advancePaid, 500);
      expect(after.advanceMethod, 'UPI');
      expect(_byMethod(after), {'UPI': 500});
      // Recorded on the day it was changed, never by rewriting the first
      // line.
      expect(after.payments.first.method, 'Cash');
      expect(after.payments.skip(1).every((p) => p.at == at), isTrue);
      // Saved again: still once.
      final twice = _save(opened, _edited(opened, 500, 'UPI', at), after);
      expect(_byMethod(twice), {'UPI': 500});
    });

    test('a split advance put on one way', () {
      final opened = _job(
        payments: [
          Collection(amount: 300, method: 'Cash', at: _day),
          Collection(amount: 200, method: 'UPI', at: _day),
        ],
      );
      final moved = advanceAfterEdit(opened, 500, 'UPI', _day);
      final after = opened.copyWith(advanceMethod: 'UPI', payments: moved);
      expect(_byMethod(after), {'UPI': 500});
    });

    test('card money moved to cash takes its card charge off', () {
      final card = Collection.taken(
        amount: 1000,
        method: 'Card',
        at: _day,
        cardKind: 'Debit',
        cardChargePct: 2.5,
      );
      final opened = _job(advance: 1000, method: 'Card', payments: [card]);
      final moved = advanceAfterEdit(opened, 1000, 'Cash', _day);
      final after = opened.copyWith(advanceMethod: 'Cash', payments: moved);
      expect(_byMethod(after), {'Cash': 1000});
      expect(advanceCardCharge(after), 0);
    });

    test('the same way and the same amount writes nothing', () {
      final opened = _job();
      final edit = repairEdit(
        opened: opened,
        edited: _edited(opened, 500, 'Cash', DateTime(2026, 3, 5)),
        current: opened,
      );
      expect(edit.set, isEmpty);
    });
  });

  group('an Edit that brings the advance down (item 19)', () {
    test('the refund line goes by the way it was given back', () {
      final opened = _job();
      final at = DateTime(2026, 3, 5, 12);
      final after = _save(
        opened,
        _edited(opened, 300, 'Cash', at, refundMethod: 'UPI'),
        opened,
      );
      expect(after.advancePaid, 300);
      expect(after.payments.last.amount, -200);
      expect(after.payments.last.method, 'UPI');
    });

    test('all of it given back, by cash', () {
      final opened = _job(method: 'UPI');
      final list = advanceAfterEdit(
        opened,
        0,
        'UPI',
        _day,
        refundMethod: 'Cash',
      );
      expect(list.last.amount, -500);
      expect(list.last.method, 'Cash');
    });

    test('with no way said, as before: the advance way', () {
      final opened = _job(method: 'UPI');
      expect(advanceAfterEdit(opened, 300, 'UPI', _day).last.method, 'UPI');
    });
  });

  group('a warranty return at 0 (item 23)', () {
    final done = _job(id: 'so-0').copyWith(
      status: 'Completed',
      completedAt: DateTime(2026, 2, 20),
      warrantyDays: 30,
      finalPrice: 1500,
    );
    final back = _job(advance: 0).copyWith(estimatedPrice: 0);

    test('is allowed for a phone back under the shop warranty', () {
      expect(isWarrantyReturn(back, [done]), isTrue);
      final result = validateOrder(back, warrantyReturn: true);
      expect(result.errors, isNot(contains('estimatedPrice')));
      expect(validateJobCard(back, warrantyReturn: true).isValid, isTrue);
    });

    test('every other job still needs an estimate', () {
      expect(validateOrder(back).errors, contains('estimatedPrice'));
      // Another phone, a warranty run out, or the job itself: not one.
      expect(
        isWarrantyReturn(back.copyWith(imei: '356938035643809'), [done]),
        isFalse,
      );
      final old = done.copyWith(completedAt: DateTime(2025, 12, 1));
      expect(isWarrantyReturn(back, [old]), isFalse);
      expect(isWarrantyReturn(done, [done]), isFalse);
    });
  });
}
