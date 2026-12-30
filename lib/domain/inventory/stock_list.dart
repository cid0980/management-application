/// THE STOCK LIST'S OWN RULES
///
/// Which tab a device belongs in, what the tab counts say, and what order the
/// rows come in. Pulled out of the widget because these are the rules people
/// argue about, and a rule in a widget cannot be tested.
///
/// The tabs are the three states plus All, and they are not a filter on a
/// dropdown value: `stockStateOf` decides, so a device carrying a status this
/// build has never seen still lands somewhere a human can find it.
library;

import 'second_hand_device.dart';
import 'stock_state.dart';

/// No "Repairing" tab: a phone sent to the Repairs page is still the shop's
/// stock, so it stays under In stock (its badge says it is being repaired).
///
/// [StockTab.keptLong] is the part of In stock that has sat [kStaleStockDays]
/// or more (owner's look Q1, 2026-12-30).
enum StockTab { available, sold, keptLong, all }

const Map<StockTab, String> kStockTabLabels = {
  StockTab.available: 'In stock',
  StockTab.sold: 'Sold',
  StockTab.keptLong: 'Kept long',
  StockTab.all: 'All',
};

bool inTab(SecondHandDevice d, StockTab tab, {DateTime? now}) => switch (tab) {
  // A phone waiting for its selling price is not in stock yet: it moves
  // here once an admin sets one (owner, 2026-12-21). All still shows it.
  StockTab.available =>
    (d.stockState == kAvailable || d.stockState == kRepairing) && !d.needsPrice,
  StockTab.sold => d.stockState == kSold,
  StockTab.keptLong => !d.needsPrice && isStale(d, now ?? DateTime.now()),
  StockTab.all => true,
};

/// The rows for a tab and a search box.
///
/// Newest purchase first, because the row someone is looking for is almost
/// always the one just taken in. A record with no purchase date sorts last
/// rather than first: an undated row is incomplete, not urgent.
List<SecondHandDevice> stockRows(
  Iterable<SecondHandDevice> all, {
  StockTab tab = StockTab.available,
  String? query,
  DateTime? now,
}) {
  return phonesNewestFirst(
    all.where((d) => inTab(d, tab, now: now) && d.matches(query)),
  );
}

/// The newest phone on top, the same everywhere phones are listed (owner,
/// 2026-12-23): Mobiles, the sale form, a customer's page, search. The
/// server sends them in no useful order, so every list goes through here.
///
/// By when it was added, so a phone just entered is on top even if its
/// purchase date is earlier or has no time (owner, 2026-12-12). One with no
/// date at all goes last.
List<SecondHandDevice> phonesNewestFirst(Iterable<SecondHandDevice> all) =>
    [...all]..sort((a, b) {
      final x = a.createdAt ?? a.purchasedAt;
      final y = b.createdAt ?? b.purchasedAt;
      if (x == null && y == null) return a.title.compareTo(b.title);
      if (x == null) return 1;
      if (y == null) return -1;
      return y.compareTo(x);
    });

/// How many rows each tab holds for the current search.
///
/// Counted against the SAME query the list is showing. A badge of 40 over an
/// empty tab is how staff conclude the app is broken.
Map<StockTab, int> stockTabCounts(
  Iterable<SecondHandDevice> all, {
  String? query,
  DateTime? now,
}) {
  final counts = {for (final t in StockTab.values) t: 0};
  for (final d in all) {
    if (!d.matches(query)) continue;
    for (final t in StockTab.values) {
      if (inTab(d, t, now: now)) counts[t] = counts[t]! + 1;
    }
  }
  return counts;
}

/// What the sale picker is allowed to offer.
///
/// Only sellable stock. The rest is still LOADED, not dropped — a scan of a
/// repairing or sold handset has to be able to explain itself instead of
/// saying "no such device", which is how staff end up re-entering a phone the
/// shop already owns.
List<SecondHandDevice> sellableStock(Iterable<SecondHandDevice> all) => [
  for (final d in all)
    if (d.isSellable) d,
];

/// Money tied up in stock on the shelf and on the bench, and what the shop
/// stands to make on it. Sold devices are not stock and are not counted.
///
/// [cost] is every phone's. The profit is only over the phones that have a
/// selling price: a phone still waiting for one counted its cost and no
/// price, and showed as a loss it is not (R-116).
class StockValue {
  const StockValue({
    required this.count,
    required this.cost,
    required this.asking,
    required this.pricedCost,
  });

  final int count;
  final num cost;
  final num asking;

  /// What the phones with a selling price cost.
  final num pricedCost;

  num get expectedProfit => asking - pricedCost;
}

StockValue stockValue(Iterable<SecondHandDevice> all) {
  var count = 0;
  num cost = 0;
  num pricedCost = 0;
  num asking = 0;
  for (final d in all) {
    if (d.isSold) continue;
    count++;
    cost += d.costing.totalCost;
    if (d.needsPrice) continue;
    pricedCost += d.costing.totalCost;
    asking += d.costing.askingPrice;
  }
  return StockValue(
    count: count,
    cost: cost,
    asking: asking,
    pricedCost: pricedCost,
  );
}

/// WHAT THIS MODEL WENT FOR BEFORE
///
/// Buying a used phone is a price said out loud at the counter, usually from
/// memory. This is the shop's own memory instead: what it paid for the same
/// brand and model before (lowest to highest) and, of those sold, what they
/// sold for on average. Case and spacing are ignored, as everywhere a brand
/// or model is compared. Null when the shop has never bought one.
class ModelPriceHistory {
  const ModelPriceHistory({
    required this.bought,
    required this.paidLow,
    required this.paidHigh,
    required this.sold,
    this.soldAverage,
  });

  final int bought;
  final num paidLow;
  final num paidHigh;
  final int sold;
  final num? soldAverage;
}

ModelPriceHistory? priceHistoryFor(
  Iterable<SecondHandDevice> all, {
  required String brand,
  required String model,
  String? excludeId,
}) {
  String k(String v) => v.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  if (k(brand).isEmpty || k(model).isEmpty) return null;
  final same = all
      .where(
        (d) =>
            d.id != excludeId &&
            k(d.brand) == k(brand) &&
            k(d.model) == k(model) &&
            d.purchasePrice > 0,
      )
      .toList();
  if (same.isEmpty) return null;
  final paid = same.map((d) => d.purchasePrice).toList()..sort();
  final soldPrices = [
    for (final d in same)
      if (d.isSold && (d.soldPrice ?? 0) > 0) d.soldPrice!,
  ];
  return ModelPriceHistory(
    bought: same.length,
    paidLow: paid.first,
    paidHigh: paid.last,
    sold: soldPrices.length,
    soldAverage: soldPrices.isEmpty
        ? null
        : (soldPrices.fold<num>(0, (a, b) => a + b) / soldPrices.length)
              .round(),
  );
}

/// After this many days unsold, a phone on the shelf is flagged: its price
/// probably wants a look.
const int kStaleStockDays = 30;

/// Whole days a phone has been in the shop, from when it was bought (or, on
/// an old record, created). Null when neither date is known.
int? daysInStock(SecondHandDevice d, DateTime now) {
  final from = d.purchasedAt ?? d.createdAt;
  if (from == null) return null;
  final a = DateTime(from.year, from.month, from.day);
  final b = DateTime(now.year, now.month, now.day);
  final days = b.difference(a).inHours ~/ 24;
  return days < 0 ? 0 : days;
}

/// Whether a phone has sat on the shelf long enough to be flagged. Only stock
/// that can still be sold: a phone on the bench is waiting for its repair.
bool isStale(SecondHandDevice d, DateTime now) =>
    d.isSellable && (daysInStock(d, now) ?? 0) >= kStaleStockDays;
