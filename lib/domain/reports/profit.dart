/// PROFIT OVER A PERIOD
///
/// What the shop made, not what came in: each part is what was charged less
/// what it cost, then the period's expenses are taken off.
///
/// - Repairs: jobs that went back to the customer in the period, at the
///   price charged less raw material, outside labour and parts
///   ([ServiceOrder.realisedProfit]).
/// - Second-hand: handsets sold in the period, sale price less everything
///   each one cost (the same as the report's second-hand margin).
/// - Products: completed bills in the period, each product line's price
///   less its cost price saved on the line. A line from before cost prices
///   were saved uses the product's cost price today, and the figure says it
///   is an estimate.
/// - Kept on returns: bills taken back in the period where the shop gave
///   back less than was paid ([keptOnReturnsIn], the report's own figure).
///   That money stayed in the drawer, so it is profit (R-120).
/// - Expenses: everything written down as spent in the period, except a
///   wallet refund ([kWalletRefundKind]): that is credit the customer
///   already had, handed back, not a cost of the shop. It stays money out
///   in the cash book (R-121).
///
/// Phones bought and supplier purchases are not taken off: what they cost is
/// already counted when the phone or the product is sold.
library;

import '../common/dates.dart';
import '../common/money.dart';
import '../expenses/expense.dart';
import '../inventory/second_hand_device.dart';
import '../sales/product_profit.dart';
import '../sales/sale.dart';
import '../sales/sale_item.dart';
import '../service/service_order.dart';
import 'shop_report.dart' show keptOnReturnsIn;

class ProfitSummary {
  const ProfitSummary({
    required this.repairs,
    required this.handsets,
    required this.products,
    required this.expenses,
    this.kept = 0,
    this.jobs = 0,
    this.handsetsSold = 0,
  });

  /// Repairs handed back in the period: charged less costs.
  final num repairs;

  /// Second-hand phones sold in the period: sale price less total cost.
  final num handsets;

  /// Product lines on completed bills.
  final ProductProfit products;

  /// Spent in the period (wallet refunds left out).
  final num expenses;

  /// Kept on bills taken back in the period ([keptOnReturnsIn]).
  final num kept;

  final int jobs;
  final int handsetsSold;

  /// Some product lines had no saved cost price.
  bool get estimated => products.estimated;

  /// Repairs + second-hand + products + kept on returns − expenses.
  num get total =>
      roundMoney(repairs + handsets + products.profit + kept - expenses);
}

ProfitSummary buildProfit({
  required DateRange range,
  required Iterable<Sale> sales,
  required Iterable<ServiceOrder> orders,
  required Iterable<SecondHandDevice> stock,
  required Iterable<Expense> expenses,
  num Function(SaleItem line)? fallbackCost,
}) {
  var repairs = 0 as num;
  var jobs = 0;
  final seenJobs = <String>{};
  for (final o in orders) {
    if (!o.closed || !range.contains(o.completedAt)) continue;
    final made = o.realisedProfit;
    if (made == null || !seenJobs.add(o.id)) continue;
    repairs += made;
    jobs++;
  }

  var handsets = 0 as num;
  var sold = 0;
  final seenPhones = <String>{};
  for (final d in stock) {
    if (!d.isSold || !range.contains(d.soldAt) || !seenPhones.add(d.id)) {
      continue;
    }
    final made = d.costing.realisedProfit;
    if (made == null) continue;
    handsets += made;
    sold++;
  }

  final seenBills = <String>{};
  final settled = [
    for (final s in sales)
      if (s.completed && range.contains(s.completedAt) && seenBills.add(s.id))
        s,
  ];
  final products = productProfitOfSales(settled, fallbackCost: fallbackCost);

  return ProfitSummary(
    repairs: roundMoney(repairs),
    handsets: roundMoney(handsets),
    products: products,
    expenses: roundMoney(
      summarizeExpenses(
        [
          for (final e in expenses)
            if (e.kind.trim() != kWalletRefundKind) e,
        ],
        range,
      ).total,
    ),
    kept: keptOnReturnsIn(sales, range),
    jobs: jobs,
    handsetsSold: sold,
  );
}

/// One second-hand phone sold in the period: what it was sold for, what it
/// cost in all (buy price, repairs, other costs) and what it made.
class PhoneProfitLine {
  const PhoneProfitLine({
    required this.id,
    required this.title,
    required this.soldFor,
    required this.cost,
    required this.profit,
    this.soldAt,
  });

  final String id;
  final String title;
  final num soldFor;
  final num cost;
  final num profit;
  final DateTime? soldAt;
}

/// The phones behind [ProfitSummary.handsets], one line each, newest sale
/// first. The same phones [buildProfit] counts, picked the same way, so the
/// lines add up to its second-hand figure.
List<PhoneProfitLine> phoneProfitLines({
  required DateRange range,
  required Iterable<SecondHandDevice> stock,
}) {
  final seen = <String>{};
  final lines = <PhoneProfitLine>[];
  for (final d in stock) {
    if (!d.isSold || !range.contains(d.soldAt) || !seen.add(d.id)) continue;
    final made = d.costing.realisedProfit;
    if (made == null) continue;
    lines.add(
      PhoneProfitLine(
        id: d.id,
        title: d.title,
        soldFor: roundMoney(d.costing.soldPrice ?? 0),
        cost: roundMoney(d.costing.totalCost),
        profit: roundMoney(made),
        soldAt: d.soldAt,
      ),
    );
  }
  lines.sort((a, b) {
    final x = a.soldAt, y = b.soldAt;
    if (x == null || y == null) return x == null ? 1 : -1;
    return y.compareTo(x);
  });
  return lines;
}

/// The part of the profit a sentence can name.
enum ProfitPart { repairs, phones, products }

/// What most of the profit came from, said only when it is true (R-122):
/// the biggest part above 0, when it made more than half of all the parts
/// that made money (before expenses are taken off; kept on returns counts
/// in that sum but is never named). When it is second-hand phones and one
/// phone made more than half of [ProfitSummary.handsets], that phone.
/// Null when there is no profit or no part made more than half.
///
/// Reports' "Most of it came from" and the assistant's today's profit both
/// use this, so they never name different things.
({ProfitPart part, PhoneProfitLine? phone})? profitMostly(
  ProfitSummary p,
  List<PhoneProfitLine> phones,
) {
  if (p.total <= 0) return null;
  final parts = <(ProfitPart, num)>[
    (ProfitPart.repairs, p.repairs),
    (ProfitPart.phones, p.handsets),
    (ProfitPart.products, p.products.profit),
  ];
  num made = p.kept > 0 ? p.kept : 0;
  for (final (_, amount) in parts) {
    if (amount > 0) made += amount;
  }
  final top = parts.reduce((a, b) => b.$2 > a.$2 ? b : a);
  if (top.$2 <= 0 || top.$2 * 2 <= made) return null;
  if (top.$1 != ProfitPart.phones || phones.isEmpty) {
    return (part: top.$1, phone: null);
  }
  final best = phones.reduce((a, b) => b.profit > a.profit ? b : a);
  return (
    part: ProfitPart.phones,
    phone: best.profit * 2 > p.handsets ? best : null,
  );
}
