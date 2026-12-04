/// WHAT CUSTOMERS STILL OWE ON REPAIRS
///
/// A shop gives credit: a phone goes back with part of the money unpaid. That
/// balance stays on the repair ([ServiceOrder.creditLeft] less what was
/// collected since) and shows, with what customers owe on bills, on Home and
/// on Due payments. Grouped by customer the same way bills are, so one
/// person's bills and repairs add up to one amount owed.
library;

import '../sales/due_payments.dart';
import 'service_order.dart';

/// One customer's repairs with a balance still due.
class RepairDueAccount {
  const RepairDueAccount({
    required this.key,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.orders,
  });

  /// Same key bills are grouped by: the customer's id, else their number.
  final String key;
  final String? customerId;
  final String customerName;
  final String customerPhone;

  /// Newest first. Each carries its own balance ([repairBalanceDue]).
  final List<ServiceOrder> orders;

  num get outstanding =>
      orders.fold<num>(0, (sum, o) => sum + repairBalanceDue(o));

  DateTime? get oldestUnpaid {
    DateTime? oldest;
    for (final o in orders) {
      final at = o.completedAt ?? o.createdAt;
      if (at == null) continue;
      if (oldest == null || at.isBefore(oldest)) oldest = at;
    }
    return oldest;
  }
}

/// The key a customer is grouped under, for bills and repairs alike.
String dueKeyOf({required String? customerId, required String phone}) =>
    (customerId != null && customerId.isNotEmpty) ? customerId : 'phone:$phone';

/// Handed-back repairs with money still on them, grouped by customer, most
/// owed first. A repair still on the bench owes nothing yet (its balance is
/// asked at hand-over), and neither does one handed back in full.
List<RepairDueAccount> repairDueAccounts(Iterable<ServiceOrder> all) {
  final groups = <String, List<ServiceOrder>>{};
  for (final o in all) {
    if (o.status != 'Completed' || repairBalanceDue(o) <= 0) continue;
    final key = dueKeyOf(customerId: o.customerId, phone: o.customerPhone);
    (groups[key] ??= []).add(o);
  }
  final accounts = <RepairDueAccount>[];
  groups.forEach((key, orders) {
    orders.sort((a, b) {
      final x = a.completedAt ?? a.createdAt;
      final y = b.completedAt ?? b.createdAt;
      if (x == null && y == null) return 0;
      if (x == null) return 1;
      if (y == null) return -1;
      return y.compareTo(x);
    });
    final first = orders.first;
    accounts.add(
      RepairDueAccount(
        key: key,
        customerId: first.customerId,
        customerName: first.customerName,
        customerPhone: first.customerPhone,
        orders: orders,
      ),
    );
  });
  accounts.sort((a, b) => b.outstanding.compareTo(a.outstanding));
  return accounts;
}

/// Everything owed to the shop by customers, bills and repairs together: the
/// total, and how many different customers it is owed by (a person owing on a
/// bill and a repair is one customer).
({num total, int customers}) combinedDues(
  List<DueAccount> bills,
  List<RepairDueAccount> repairs,
) {
  final keys = <String>{
    for (final a in bills)
      dueKeyOf(customerId: a.customerId, phone: a.customerPhone),
    for (final a in repairs) a.key,
  };
  return (
    total:
        bills.fold<num>(0, (t, a) => t + a.outstanding) +
        repairs.fold<num>(0, (t, a) => t + a.outstanding),
    customers: keys.length,
  );
}
