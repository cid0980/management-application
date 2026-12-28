/// COLLECTING WHAT ONE PERSON OWES, OLDEST FIRST
///
/// A customer owing on two bills and a repair hands over one amount. It goes
/// against the oldest first, each bill or repair cleared before the next is
/// touched, so the one left owing is always the newest. Each part is then
/// taken through that bill's or repair's own collect step: this only says
/// how much goes where, and moves no money itself.
library;

import '../common/money.dart';
import '../customers/customer_history.dart' show billOwed, repairOwed;
import '../service/service_order.dart';
import 'sale.dart';

enum DueKind { bill, repair }

/// One bill or repair with money still owed on it.
class DueItem {
  const DueItem({
    required this.kind,
    required this.id,
    required this.owed,
    this.at,
  });

  final DueKind kind;
  final String id;
  final num owed;

  /// When it was finished (the bill completed, the phone handed back).
  final DateTime? at;
}

/// How much of the amount goes against [item].
class DuePart {
  const DuePart(this.item, this.amount);

  final DueItem item;
  final num amount;

  /// Nothing is left owed on [item] after this part.
  bool get clears => amount >= item.owed;
}

/// What one person owes on [bills] and [repairs], counted the way Due
/// payments and the customer page count it. Bills and repairs that owe
/// nothing are left out.
List<DueItem> dueItemsOf({
  Iterable<Sale> bills = const [],
  Iterable<ServiceOrder> repairs = const [],
}) => [
  for (final s in bills)
    if (billOwed(s) > 0)
      DueItem(
        kind: DueKind.bill,
        id: s.id,
        owed: billOwed(s),
        at: s.completedAt ?? s.createdAt,
      ),
  for (final o in repairs)
    if (repairOwed(o) > 0)
      DueItem(
        kind: DueKind.repair,
        id: o.id,
        owed: repairOwed(o),
        at: o.completedAt ?? o.createdAt,
      ),
];

/// Everything owed on [items].
num totalDue(Iterable<DueItem> items) =>
    roundMoney(items.fold<num>(0, (t, i) => t + i.owed));

/// [amount] split over [items], oldest first. One with no date is counted
/// as the oldest (it is the longest unknown); two on the same day keep the
/// order given. An amount above everything owed covers everything and the
/// rest is not placed; nothing at or below zero places nothing.
List<DuePart> splitOldestFirst(Iterable<DueItem> items, num amount) {
  final list = [
    for (final i in items)
      if (i.owed > 0) i,
  ];
  final order = [for (var i = 0; i < list.length; i++) i]
    ..sort((a, b) {
      final x = list[a].at;
      final y = list[b].at;
      if (x == null && y != null) return -1;
      if (x != null && y == null) return 1;
      if (x != null && y != null) {
        final byDay = x.compareTo(y);
        if (byDay != 0) return byDay;
      }
      return a.compareTo(b);
    });
  final parts = <DuePart>[];
  var left = roundMoney(amount);
  for (final i in order) {
    if (left <= 0) break;
    final item = list[i];
    final take = left < item.owed ? left : item.owed;
    parts.add(DuePart(item, take));
    left = roundMoney(left - take);
  }
  return parts;
}

/// Several payments over [items], one after the other, oldest first: the
/// cash part of a split, then its UPI part (change A, 25 Dec). Each payment
/// starts where the one before it stopped, so together they go exactly
/// where their total would go; each is still its own payment, with its own
/// way of paying. One list of parts per payment, in the order given.
List<List<DuePart>> splitEachOldestFirst(
  Iterable<DueItem> items,
  Iterable<num> amounts,
) {
  var left = [for (final i in items) i];
  final out = <List<DuePart>>[];
  for (final amount in amounts) {
    final parts = splitOldestFirst(left, amount);
    out.add(parts);
    final taken = <String, num>{
      for (final p in parts) '${p.item.kind.name}/${p.item.id}': p.amount,
    };
    left = [
      for (final i in left)
        DueItem(
          kind: i.kind,
          id: i.id,
          owed: roundMoney(i.owed - (taken['${i.kind.name}/${i.id}'] ?? 0)),
          at: i.at,
        ),
    ];
  }
  return out;
}
