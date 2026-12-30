import 'package:solar_icons/solar_icons.dart';

import 'missing_cost.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/barcode_scan.dart';
import '../../widgets/rise_in.dart';
import '../../../data/settings_repository.dart';
import '../../widgets/supplier_message.dart';

import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/product_repository.dart';
import '../../../domain/products/product.dart';
import '../../../domain/products/product_list.dart';
import '../../../domain/products/stock_level.dart';
import 'product_form_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/display_labels.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/total_box.dart';
import '../../theme/app_theme.dart';
import '../../../domain/common/money.dart';
import '../../widgets/margins.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/loading.dart';
import '../../shell/shell_plus_scope.dart';
import '../../shell/plus_room.dart';
import '../../theme/shop_icons.dart';

/// NEW GOODS
///
/// The page answers one question per row: **how many are left**. That is the
/// whole difference from the second-hand list, which answers "can I sell
/// this".
///
/// All is newest first, like every list (owner, 2026-12-22). In To order, what
/// has run out sorts above what is low.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, this.initialTab});

  /// A [ProductTab] name to open on, e.g. `toOrder` from the Low Stock tile.
  final String? initialTab;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late ProductTab _tab = _tabFrom(
    widget.initialTab ?? SearchMemory.filterName('products'),
  );

  static ProductTab _tabFrom(String? name) => ProductTab.values.firstWhere(
    (t) => t.name == name,
    orElse: () => ProductTab.all,
  );

  @override
  void didUpdateWidget(ProductListScreen old) {
    super.didUpdateWidget(old);
    if (widget.initialTab != old.initialTab && widget.initialTab != null) {
      _tab = _tabFrom(widget.initialTab);
    }
  }

  String _query = SearchMemory.read('products');

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ProductRepository>();

    // A failed load says so. An empty shelf and a broken query look identical
    // otherwise, and staff read both as "we stock nothing".
    if (repo.error != null) {
      return ErrorState(
        title: context.l10n.productsCouldNotBeLoaded,
        detail: repo.error!,
        onRetry: repo.load,
      );
    }

    final all = repo.products;
    final counts = productTabCounts(all, query: _query);
    final rows = productRows(all, tab: _tab, query: _query);
    // The line above the list describes what is listed (report 2 #21).
    final value = productStockValue(rows);

    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChipRow(
          greenWhite: true,
          children: [
            for (final tab in ProductTab.values)
              CountChip(
                key: Key('products-tab-${tab.name}'),
                greenWhite: true,
                label: productTabLabel(context, tab),
                count: counts[tab],
                selected: _tab == tab,
                onTap: () => setState(() {
                  SearchMemory.keepFilter('products', tab.name);
                  _tab = tab;
                }),
              ),
          ],
        ),
        // The messages to the suppliers, written from the list: one per
        // supplier, each with what to ask for, to that supplier's number.
        if (_tab == ProductTab.toOrder && rows.isNotEmpty)
          _SupplierMessages(all: all),
        const SizedBox(height: 12),
        // Lines and units are different numbers, and people mean the first by
        // "how many products do we stock". What it cost is for those who may
        // see what the shop earns.
        TotalBox(
          key: const Key('products-total'),
          top: context.l10n.productsAndUnits(value.lines, value.units),
          parts: [
            if (canSeeMargins(context))
              TotalPart(context.l10n.cost, value: rupees(value.cost)),
            TotalPart(context.l10n.retailWord, value: rupees(value.retail)),
          ],
        ),
        // Products with no cost price, for the owner to fill in (owner,
        // 2026-12-24): their profit is not known until then.
        if (canSeeMargins(context) && _query.trim().isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: MissingCostCard(products: productsMissingCost(all)),
          ),
      ],
    );

    return Scaffold(
      body: Column(
        children: [
          NavySearchBlock(
            fieldKey: const Key('product-search'),
            memoryKey: 'products',
            hint: context.l10n.searchProducts,
            onChanged: (v) => setState(() => _query = v),
            onScan: () => scanAndLookUp(context),
          ),
          Expanded(
            child: repo.loading && all.isEmpty
                ? LoadingWords(first: context.l10n.loadingProducts)
                : ListView.separated(
                    padding: PlusRoom.under(
                      context,
                      const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    ),
                    // The tabs and the black box scroll away with the list,
                    // so a small phone keeps its room for the products.
                    itemCount: 1 + (rows.isEmpty ? 1 : rows.length),
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => i == 0
                        ? head
                        : rows.isEmpty
                        ? EmptyState(
                            icon: _query.isEmpty
                                ? SolarIconsOutline.boxMinimalistic
                                : SolarIconsOutline.magnifier,
                            title: _query.isEmpty
                                ? _tab == ProductTab.all
                                      ? context.l10n.nothingOnTheListYet
                                      : context.l10n.nothingInTab(
                                          productTabLabel(context, _tab),
                                        )
                                : context.l10n.noMatchFor(_query),
                          )
                        : rise(_ProductRow(product: rows[i - 1])),
                  ),
          ),
        ],
      ),
      // In the frame the + above the bar is this page's Add (ShellPlusScope).
      floatingActionButton: ShellPlusScope.covers(context)
          ? null
          : FloatingActionButton.extended(
              key: const Key('products-new'),
              heroTag: 'product-new',
              onPressed: () => openProductSheet(context),
              icon: const Icon(SolarIconsOutline.addCircle),
              label: Text(context.l10n.add),
            ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final suggested = product.suggestedOrder;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        visualDensity: VisualDensity.compact,
        onTap: () => context.go('/products/${product.id}'),
        leading: SoftNumber('${product.stockCount}'),
        title: Text(
          product.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                if (product.category.isNotEmpty) product.category,
                rupees(product.sellingPrice),
                if (product.labelNumber != null)
                  context.l10n.labelNamed('${product.labelNumber}'),
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            Text(
              product.reorderLevel > 0
                  ? '${context.l10n.reorderAt('${product.reorderLevel}')}'
                        '${suggested != null && suggested > 0 ? ' · ${context.l10n.suggestedOrder} $suggested' : ''}'
                  // Said rather than left blank: this product will never show as
                  // low, and that is worth knowing on the row.
                  : context.l10n.noReorderLevel,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        trailing: _LevelChip(level: product.level),
        titleAlignment: ListTileTitleAlignment.center,
      ),
    );
  }
}

/// How many are left, as one word. Out of stock is its own answer, not a
/// shade of low.
class _LevelChip extends StatelessWidget {
  const _LevelChip({required this.level});

  final StockLevel level;

  @override
  Widget build(BuildContext context) {
    final c = context.shopColors;
    final (Color bg, Color fg) = switch (level) {
      StockLevel.outOfStock => (c.stopSoft, c.stop),
      StockLevel.low => (c.waitSoft, c.wait),
      StockLevel.inStock => (c.goodSoft, c.good),
    };
    return StatusPill(stockLevelLabel(context, level), color: fg, soft: bg);
  }
}

/// "Message your suppliers": one row per supplier that has something low.
class _SupplierMessages extends StatelessWidget {
  const _SupplierMessages({required this.all});

  final List<Product> all;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final orders = ordersBySupplier(all);
    if (orders.isEmpty) return const SizedBox.shrink();
    final settings = context.watch<SettingsRepository>().settings;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        key: const Key('supplier-messages'),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.messageYourSuppliers,
                style: theme.textTheme.titleSmall,
              ),
              for (final o in orders)
                ListTile(
                  key: Key('supplier-row-${o.supplier}'),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: const Icon(SolarIconsOutline.delivery),
                  title: Text(
                    o.supplier.isEmpty ? l10n.noSupplierGroup : o.supplier,
                  ),
                  subtitle: Text(
                    [
                      l10n.supplierItemsCount(o.products.length),
                      if (o.supplier.isNotEmpty &&
                          settings.supplierPhone(o.supplier).isEmpty)
                        l10n.supplierAddNumber,
                    ].join(' · '),
                  ),
                  trailing: o.supplier.isEmpty
                      // No supplier: the list goes to any chat to pick.
                      ? IconButton(
                          key: const Key('send-order-list'),
                          style: softIconLook(context),
                          tooltip: l10n.sendOrderList,
                          icon: const Icon(ShopIcons.whatsapp),
                          onPressed: () => openContactLink(
                            context,
                            Uri.https('wa.me', '/', {
                              'text': orderListMessage(
                                o.products,
                                shopName: shopNameOf(context),
                              ),
                            }),
                          ),
                        )
                      : IconButton(
                          key: Key('message-${o.supplier}'),
                          style: softIconLook(context),
                          tooltip: l10n.messageSupplierName(o.supplier),
                          icon: const Icon(ShopIcons.whatsapp),
                          onPressed: () => messageSupplier(
                            context,
                            supplier: o.supplier,
                            products: o.products,
                          ),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
