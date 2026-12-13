// A repair handed back with money still owed has to stay in the live list
// however old it is, as an unpaid bill does: Home's dues and Reports'
// "Customers owe you" are read from that list. A bill stores its balance and
// the list asks for every bill with one; a repair did not, so a job handed
// back on credit dropped out of both 90 days after it was last touched.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/firestore_service_repository.dart';
import 'package:fm_shop/domain/sales/sale.dart' show Collection;
import 'package:fm_shop/domain/service/service_order.dart';

ServiceOrder _onCredit({List<Collection> paid = const []}) => ServiceOrder(
  id: 'a',
  status: 'Completed',
  estimatedPrice: 1500,
  finalPrice: 1500,
  completedAt: DateTime(2026, 11, 2),
  creditLeft: 500,
  duePayments: paid,
);

void main() {
  test('a job is stored with what is still owed on it', () {
    expect(_onCredit().toMap()['balanceDue'], 500);
    final part = _onCredit(
      paid: [
        Collection(amount: 200, method: 'Cash', at: DateTime(2026, 12, 1)),
      ],
    );
    expect(part.toMap()['balanceDue'], 300);
    // Paid off, or never owed: zero, so the query leaves it out.
    expect(
      _onCredit(
        paid: [
          Collection(amount: 500, method: 'UPI', at: DateTime(2026, 12, 1)),
        ],
      ).toMap()['balanceDue'],
      0,
    );
    expect(const ServiceOrder(id: 'b').toMap()['balanceDue'], 0);
  });

  test('a job saved before the balance was stored gets it written once', () {
    final legacy = _onCredit().toMap()..remove('balanceDue');
    expect(missingBalanceDue('a', legacy), 500);
    // Already there: nothing to write.
    expect(missingBalanceDue('a', _onCredit().toMap()), isNull);
    // Owes nothing: nothing to write.
    final paidOff = _onCredit(
      paid: [Collection(amount: 500, method: 'UPI', at: DateTime(2026, 12, 1))],
    ).toMap()..remove('balanceDue');
    expect(missingBalanceDue('a', paidOff), isNull);
  });
}
