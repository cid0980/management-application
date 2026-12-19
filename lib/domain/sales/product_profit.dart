/// WHAT THE PRODUCTS ON A BILL MADE
///
/// New goods off the shelf (cables, covers, chargers): each product line's
/// takings less what the pieces cost the shop. The cost is the one saved on
/// the line when it went on the bill ([SaleItem.costPrice]), so a cost price
/// changed later does not rewrite last month's profit.
///
/// Second-hand handsets are left out on purpose: their profit is counted on
/// the handset record (bought for, repairs, sold for), and counting them here
/// too would count them twice. Manual lines have no cost to take off and are
/// left out as well.
///
/// Lines saved before the cost was kept carry none. For those the caller may
/// pass [fallbackCost] (the product's cost price today, say); either way the
/// answer says it is an estimate.
library;

import '../common/money.dart';
import 'sale.dart';
import 'sale_item.dart';

class ProductProfit {
  const ProductProfit({
    this.profit = 0,
    this.takings = 0,
    this.cost = 0,
    this.lines = 0,
    this.estimated = false,
  });

  /// [takings] less [cost].
  final num profit;

  /// What the product lines went out at, after their own discount and their
  /// share of any discount on the whole bill.
  final num takings;

  /// What those pieces cost the shop.
  final num cost;

  /// How many product lines were counted.
  final int lines;

  /// At least one line had no cost saved on it: its cost came from
  /// the fallback, or was taken as 0 when there was none.
  final bool estimated;

  ProductProfit operator +(ProductProfit other) => ProductProfit(
    profit: roundMoney(profit + other.profit),
    takings: roundMoney(takings + other.takings),
    cost: roundMoney(cost + other.cost),
    lines: lines + other.lines,
    estimated: estimated || other.estimated,
  );
}

/// The product profit on one bill, whatever its status (the caller chooses
/// which bills count; [productProfitOfSales] counts completed ones).
///
/// Each product line: (what it went out at) − (cost per piece × pieces).
/// "Went out at" is the line after its own discount, less its share of a
/// discount on the whole bill ([lineNetOfBillDiscount]); with no bill
/// discount that is simply price × pieces − line discount.
///
/// [fallbackCost] gives the cost of ONE piece for a line that has no cost
/// saved on it (costPrice 0).
ProductProfit productProfitOf(
  Sale sale, {
  num Function(SaleItem line)? fallbackCost,
}) {
  var out = const ProductProfit();
  for (final line in sale.items) {
    if (line.source != LineSource.product) continue;
    final pieces = line.effectiveQuantity;
    var unitCost = line.costPrice;
    var estimated = false;
    if (unitCost <= 0) {
      estimated = true;
      final guess = fallbackCost?.call(line) ?? 0;
      unitCost = guess > 0 ? guess : 0;
    }
    final takings = lineNetOfBillDiscount(sale, line);
    final cost = roundMoney(unitCost * pieces);
    out =
        out +
        ProductProfit(
          profit: roundMoney(takings - cost),
          takings: takings,
          cost: cost,
          lines: 1,
          estimated: estimated,
        );
  }
  return out;
}

/// The product profit on every COMPLETED bill in [sales]; drafts moved
/// nothing and cancelled bills were given back.
ProductProfit productProfitOfSales(
  Iterable<Sale> sales, {
  num Function(SaleItem line)? fallbackCost,
}) {
  var out = const ProductProfit();
  for (final sale in sales) {
    if (!sale.completed) continue;
    out = out + productProfitOf(sale, fallbackCost: fallbackCost);
  }
  return out;
}
