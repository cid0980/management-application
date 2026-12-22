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
/// - Expenses: everything written down as spent in the period.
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

class ProfitSummary {
  const ProfitSummary({
    required this.repairs,
    required this.handsets,
    required this.products,
    required this.expenses,
    this.jobs = 0,
    this.handsetsSold = 0,
  });

  /// Repairs handed back in the period: charged less costs.
  final num repairs;

  /// Second-hand phones sold in the period: sale price less total cost.
  final num handsets;

  /// Product lines on completed bills.
  final ProductProfit products;

  /// Spent in the period.
  final num expenses;

  final int jobs;
  final int handsetsSold;

  /// Some product lines had no saved cost price.
  bool get estimated => products.estimated;

  /// Repairs + second-hand + products − expenses.
  num get total =>
      roundMoney(repairs + handsets + products.profit - expenses);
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
    expenses: roundMoney(summarizeExpenses(expenses, range).total),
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
