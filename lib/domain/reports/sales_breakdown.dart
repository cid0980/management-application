/// TAKINGS DAY BY DAY, AND WHAT SOLD
///
/// Ported from the French Mobiles Flutter port's Reports screen, where these
/// were worked out inside the widget; here they are rules with tests.
///
/// Counted the same way as the takings on the report: completed bills only,
/// dated on the day they were settled. A draft is a bill somebody is still
/// building, and a cancelled one never happened as far as the till goes.
library;

import '../common/dates.dart';
import '../common/money.dart';
import '../sales/sale.dart';
import '../sales/sale_item.dart';
import '../service/service_order.dart';
import 'cash_book.dart';

/// One day's takings.
class DayTakings {
  const DayTakings(this.day, this.amount, this.bills);

  final DateTime day;
  final num amount;
  final int bills;
}

/// Every day in [range], oldest first — including the days with nothing, so a
/// quiet Tuesday shows up as a gap instead of disappearing from the chart.
///
/// A range longer than [maxDays] gives its last [maxDays] days: a bar per day
/// for a year is a smudge, not a chart.
///
/// The Reports page asks for [kReportMaxDays], so its line and its headline
/// cover the same days as the totals beside them (the chart groups them by
/// week past 45).
const int kReportMaxDays = 366;

List<DayTakings> dailyTakings(
  Iterable<Sale> sales,
  DateRange range, {
  int maxDays = 31,
}) {
  final totals = <DateTime, (num, int)>{};
  for (final sale in sales) {
    final at = sale.completedAt;
    if (!sale.completed || !range.contains(at)) continue;
    final day = DateTime(at!.year, at.month, at.day);
    final (amount, bills) = totals[day] ?? (0, 0);
    // Repair lines count with repairs, as on the report's totals.
    totals[day] = (amount + sale.goodsTotal, bills + 1);
  }
  final days = <DayTakings>[];
  var day = DateTime(range.end.year, range.end.month, range.end.day);
  final first = DateTime(range.start.year, range.start.month, range.start.day);
  while (!day.isBefore(first) && days.length < maxDays) {
    final (amount, bills) = totals[day] ?? (0, 0);
    days.add(DayTakings(day, amount, bills));
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return days.reversed.toList();
}

/// What sold, by line description, biggest earner first.
class ItemSales {
  const ItemSales(this.description, this.amount, this.quantity);

  final String description;
  final num amount;
  final int quantity;
}

/// The [limit] best sellers in [range]. Lines are matched by what they are
/// called, ignoring case and spacing, so "Tempered glass" typed twice two
/// ways is one row. Each line counts what it was paid, after its share of a
/// discount on the whole bill, so the rows add up to the bills' totals.
/// [only] keeps one kind of line (the products).
List<ItemSales> topSellers(
  Iterable<Sale> sales,
  DateRange range, {
  int limit = 10,
  bool Function(SaleItem line)? only,
}) {
  final rows = <String, (String, num, int)>{};
  for (final sale in sales) {
    if (!sale.completed || !range.contains(sale.completedAt)) continue;
    for (final item in sale.items) {
      // A repair is not a thing sold: it counts with repairs.
      if (item.isRepair) continue;
      if (only != null && !only(item)) continue;
      final name = item.description.trim();
      if (name.isEmpty) continue;
      final key = name.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
      final (shown, amount, qty) = rows[key] ?? (name, 0, 0);
      rows[key] = (
        shown,
        amount + lineNetOfBillDiscount(sale, item),
        qty + item.effectiveQuantity,
      );
    }
  }
  final list = [
    for (final (shown, amount, qty) in rows.values)
      ItemSales(shown, amount, qty),
  ]..sort((a, b) => b.amount.compareTo(a.amount));
  return list.take(limit).toList();
}

/// HOW IT WAS PAID
///
/// What closing up needs: the drawer is counted against Cash, the bank app
/// against UPI and Card. The report only ever had the total, so a drawer ₹500
/// short could not be told apart from a bill paid by UPI.
///
/// Completed bills in [range], by the method on the bill:
///
/// - **collected** is what came in by that method — what was paid at the
///   counter. A **financed** bill counts its total (less wallet) under the
///   finance company: the customer owes nothing, the financier pays the shop,
///   and none of it is in the drawer, which the screen says.
/// - **wallet** is store credit used on bills, which is no new money at all.
/// - **owed** is what customers still owe on these bills.
class MethodTotal {
  const MethodTotal(
    this.method,
    this.collected,
    this.bills, [
    this.refunds = 0,
  ]);

  final String method;
  final num collected;

  /// Money that came in: a refund is not a payment (report 2 #20).
  final int bills;

  /// Money that went back out by this method.
  final int refunds;
}

class PaymentSplit {
  const PaymentSplit({
    required this.methods,
    required this.wallet,
    required this.owed,
    this.exchange = 0,
  });

  /// Most money first.
  final List<MethodTotal> methods;
  final num wallet;
  final num owed;

  /// Paid with old phones given in exchange: no new money (exchange.dart).
  final num exchange;

  bool get isEmpty =>
      methods.isEmpty && wallet == 0 && owed == 0 && exchange == 0;
}

PaymentSplit paymentSplit(
  Iterable<Sale> sales,
  DateRange range, {
  Iterable<ServiceOrder> orders = const [],
}) {
  final totals = <String, (num, int, int)>{};
  num wallet = 0;
  num owed = 0;
  num exchange = 0;
  void add(String method, num amount, {bool bill = false}) {
    if (amount == 0) return;
    final (sum, bills, refunds) = totals[method] ?? (0, 0, 0);
    // Negative amounts are money handed back (a refund, change on an
    // advance) and come off the method they went out by. They are counted
    // as refunds, not payments (report 2 #20).
    final out = amount < 0;
    totals[method] = (
      roundMoney(sum + amount),
      bills + (bill && !out ? 1 : 0),
      refunds + (bill && out ? 1 : 0),
    );
  }

  // Every rupee a bill or a repair moved comes from the cash book's own
  // rules, so this split and the money in/out page cannot disagree.
  for (final sale in sales) {
    for (final e in saleCashEntries(sale, range)) {
      add(e.method, e.amount, bill: e.countsAsBill);
    }
    if (sale.completed && range.contains(sale.completedAt)) {
      wallet += sale.walletUsed;
      owed += sale.balanceDue;
      exchange += sale.exchangePays;
    }
  }
  // Repairs: each payment on its own day, by its own method.
  for (final o in orders) {
    for (final e in repairCashEntries(o, range)) {
      add(e.method, e.amount, bill: e.countsAsBill);
    }
  }
  final methods = [
    for (final e in totals.entries)
      MethodTotal(e.key, e.value.$1, e.value.$2, e.value.$3),
  ]..sort((a, b) => b.collected.compareTo(a.collected));
  return PaymentSplit(
    methods: methods,
    wallet: wallet,
    owed: owed,
    exchange: exchange,
  );
}
