/// THE PRODUCTS LIST'S OWN RULES
///
/// Four tabs: everything, the ones to order, the ones that have run out, and
/// everything grouped by category. The middle two are the reason anyone opens
/// this page.
///
/// **All is newest first**, like every list in the app (owner, 2026-12-22).
/// The other tabs keep what has run out above what is low.
library;

import '../common/search.dart';
import 'compatible_models.dart';
import 'product.dart';
import 'stock_level.dart';

enum ProductTab { all, toOrder, outOfStock }

const Map<ProductTab, String> kProductTabLabels = {
  ProductTab.all: 'All',
  ProductTab.toOrder: 'To order',
  ProductTab.outOfStock: 'Out of stock',
};

bool inProductTab(Product product, ProductTab tab) => switch (tab) {
  ProductTab.all => true,
  // Out of stock is included: it is the most urgent version of the same
  // problem, and a tab that excluded it would be empty on the morning the
  // shop ran out.
  ProductTab.toOrder => product.needsOrdering,
  ProductTab.outOfStock => product.level == StockLevel.outOfStock,
};

/// The rows for a tab and a search box.
///
/// All: the newest on top. To order and Out of stock: what has run out, then
/// what is low, the newest first within each. One with no date goes last.
List<Product> productRows(
  Iterable<Product> all, {
  ProductTab tab = ProductTab.all,
  String? query,
}) {
  final rows = [
    for (final p in all)
      if (inProductTab(p, tab) && p.matches(query)) p,
  ];
  return _bestFirst(rows, query, (a, b) {
    if (tab != ProductTab.all) {
      final byLevel = _levelRank(a.level).compareTo(_levelRank(b.level));
      if (byLevel != 0) return byLevel;
    }
    return _byNewest(a, b);
  });
}

/// [rows] by [order], what a search asked for by name before what only has
/// its words somewhere (owner, 30 December 2026: make it easier to search).
List<Product> _bestFirst(
  List<Product> rows,
  String? query,
  int Function(Product a, Product b) order,
) {
  if ((query ?? '').trim().isEmpty) return rows..sort(order);
  final rank = {for (final p in rows) p.id: searchRank(p, query)};
  return rows..sort((a, b) {
    final by = rank[a.id]!.compareTo(rank[b.id]!);
    return by != 0 ? by : order(a, b);
  });
}

/// 0 when the row's own words say it all, else how well a phone it fits does.
int searchRank(Product p, String? query) =>
    matchesQuery(query, [p.title, p.category, p.sku]) ||
        matchesQuery(fullMakeNames(query), [p.title, p.category, p.sku])
    ? 0
    : p.foundRank(query);

/// What a search finds among [all], the best first, newest first after that.
List<Product> productsFound(Iterable<Product> all, String? query) => _bestFirst(
  [
    for (final p in all)
      if (p.matches(query)) p,
  ],
  query,
  _byNewest,
);

int _byNewest(Product a, Product b) {
  final byDate = (b.createdAt ?? DateTime(0)).compareTo(
    a.createdAt ?? DateTime(0),
  );
  if (byDate != 0) return byDate;
  return a.title.toLowerCase().compareTo(b.title.toLowerCase());
}

/// The newest product on top, for every list a product is picked from
/// (owner, 2026-12-23).
List<Product> productsNewestFirst(Iterable<Product> all) =>
    [...all]..sort(_byNewest);

int _levelRank(StockLevel level) => switch (level) {
  StockLevel.outOfStock => 0,
  StockLevel.low => 1,
  StockLevel.inStock => 2,
};

/// How many rows each tab holds for the current search.
///
/// Against the same query the list is showing. A badge of forty over an empty
/// tab is how staff conclude the app is broken.
Map<ProductTab, int> productTabCounts(Iterable<Product> all, {String? query}) {
  final counts = {for (final t in ProductTab.values) t: 0};
  for (final p in all) {
    if (!p.matches(query)) continue;
    for (final t in ProductTab.values) {
      if (inProductTab(p, t)) counts[t] = counts[t]! + 1;
    }
  }
  return counts;
}

/// What the sale picker is allowed to offer.
///
/// Only products with something on the shelf. The rest are still LOADED, not
/// dropped — the same rule as second-hand: a product that simply does not
/// appear is one somebody adds a second record for.
List<Product> sellableProducts(Iterable<Product> all) => [
  for (final p in all)
    if (p.isSellable) p,
];

/// Money tied up in new goods, and what it would bring in.
class ProductStockValue {
  const ProductStockValue({
    required this.lines,
    required this.units,
    required this.cost,
    required this.retail,
  });

  /// Distinct products, which is a different number from [units] and the one
  /// people mean by "how many products do we stock".
  final int lines;

  final int units;
  final num cost;
  final num retail;

  num get expectedProfit => retail - cost;
}

ProductStockValue productStockValue(Iterable<Product> all) {
  var lines = 0;
  var units = 0;
  num cost = 0;
  num retail = 0;
  for (final p in all) {
    lines++;
    units += p.stockCount;
    cost += p.stockCost;
    retail += p.stockValue;
  }
  return ProductStockValue(
    lines: lines,
    units: units,
    cost: cost,
    retail: retail,
  );
}

/// The products the dashboard's Low Stock tile counts, worst first.
List<Product> lowStockAlerts(Iterable<Product> all) =>
    productRows(all, tab: ProductTab.toOrder);

/// Products grouped by the shop's own categories, for a list of four hundred.
///
/// Categories in the order they first appear rather than alphabetically, so a
/// shop that has ordered its settings list sensibly sees that order here.
Map<String, List<Product>> byCategory(Iterable<Product> all) {
  final groups = <String, List<Product>>{};
  for (final p in productRows(all)) {
    final key = p.category.trim().isEmpty ? 'Uncategorised' : p.category.trim();
    (groups[key] ??= []).add(p);
  }
  return groups;
}

/// THE ORDER LIST, AS A MESSAGE
///
/// The "To order" tab answered "what is running low" but the next step — the
/// message to the supplier — was typed by hand. This writes it: everything
/// that needs ordering, grouped by supplier (a product with none goes under
/// "Other"), each with how many to order and how many are left.
String orderListMessage(Iterable<Product> all, {String shopName = ''}) {
  final low = all.where((p) => p.needsOrdering).toList();
  if (low.isEmpty) return '';
  final bySupplier = <String, List<Product>>{};
  for (final p in low) {
    final key = p.supplier.trim().isEmpty ? 'Other' : p.supplier.trim();
    (bySupplier[key] ??= []).add(p);
  }
  final b = StringBuffer(
    shopName.isEmpty ? 'Order list' : 'Order list — $shopName',
  );
  for (final e in bySupplier.entries) {
    b.write('\n\n${e.key}:');
    for (final p in e.value) {
      final qty = p.orderQuantity;
      b.write('\n• ${p.title}');
      b.write(' — order $qty');
      b.write(' (have ${p.stockCount})');
    }
  }
  return b.toString();
}

/// One supplier and what to ask them for.
class SupplierOrder {
  const SupplierOrder(this.supplier, this.products);

  /// As the products spell it; empty for products with no supplier.
  final String supplier;
  final List<Product> products;
}

/// Everything that needs ordering, one entry per supplier (case and spacing
/// ignored, the first spelling kept), the ones with no supplier last. The
/// most urgent product leads inside each.
List<SupplierOrder> ordersBySupplier(Iterable<Product> all) {
  final groups = <String, SupplierOrder>{};
  final order = <String>[];
  for (final p in all) {
    if (!p.needsOrdering) continue;
    final name = p.supplier.trim();
    final key = name.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final g = groups.putIfAbsent(key, () {
      order.add(key);
      return SupplierOrder(name, []);
    });
    g.products.add(p);
  }
  for (final g in groups.values) {
    g.products.sort((a, b) {
      final out = (a.stockCount > 0 ? 1 : 0) - (b.stockCount > 0 ? 1 : 0);
      return out != 0 ? out : a.title.compareTo(b.title);
    });
  }
  final named = [
    for (final k in order)
      if (k.isNotEmpty) groups[k]!,
  ];
  return [...named, if (groups.containsKey('')) groups['']!];
}

/// The WhatsApp message to ONE supplier: who is asking, and each product with
/// how many are wanted and how many are left. Plain English, short, ready to
/// send as it is.
String supplierOrderMessage({
  required String supplier,
  required Iterable<Product> products,
  String shopName = '',
}) {
  final b = StringBuffer(supplier.isEmpty ? 'Hello,' : 'Hello $supplier,');
  b.write(
    shopName.isEmpty
        ? '\nwe are running low. Please send:'
        : '\nthis is $shopName. We are running low. Please send:',
  );
  for (final p in products) {
    b.write('\n• ${p.title} — ${p.orderQuantity} pcs');
    b.write(p.stockCount > 0 ? ' (we have ${p.stockCount})' : ' (we are out)');
  }
  b.write('\nThank you.');
  return b.toString();
}
