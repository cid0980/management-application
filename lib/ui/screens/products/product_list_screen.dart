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
import '../../widgets/page_top.dart';
import '../../theme/green_white.dart';
import '../../../domain/common/money.dart';
import '../../widgets/margins.dart';
import '../../widgets/marked_text.dart';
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
      return UnderPageTop(
        child: ErrorState(
          title: context.l10n.productsCouldNotBeLoaded,
          detail: repo.error!,
          onRetry: repo.load,
        ),
      );
    }

    final all = repo.products;
    final counts = productTabCounts(all, query: _query);
    final rows = productRows(all, tab: _tab, query: _query);
    // The line above the list describes what is listed (report 2 #21).
    final value = productStockValue(rows);

    Widget figure(String words, num amount) => Flexible(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(words, style: kRowSmall),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              rupees(amount),
              style: const TextStyle(
                fontSize: 25,
                height: 1.2,
                letterSpacing: -.5,
                fontWeight: FontWeight.w700,
                color: GreenWhite.ink,
              ),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              key: const Key('products-total'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Lines and units are different numbers, and people mean the
                // first by "how many products do we stock".
                PageTop(
                  line: context.l10n.productsAndUnits(value.lines, value.units),
                ),
                // What it cost is for those who may see what the shop earns.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    children: [
                      if (canSeeMargins(context)) ...[
                        figure(context.l10n.cost, value.cost),
                        const SizedBox(width: 26),
                      ],
                      figure(context.l10n.retailWord, value.retail),
                    ],
                  ),
                ),
              ],
            ),
          ),
          PinnedHeaderSliver(
            child: Material(
              color: GreenWhite.surface,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NavySearchBlock(
                    fieldKey: const Key('product-search'),
                    memoryKey: 'products',
                    hint: context.l10n.searchProducts,
                    onChanged: (v) => setState(() => _query = v),
                    onScan: () => scanAndLookUp(context),
                  ),
                  LineTabs(
                    tabs: [
                      for (final tab in ProductTab.values)
                        (
                          key: Key('products-tab-${tab.name}'),
                          label: productTabLabel(context, tab),
                          count: counts[tab],
                          on: _tab == tab,
                          tap: () => setState(() {
                            SearchMemory.keepFilter('products', tab.name);
                            _tab = tab;
                          }),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (repo.loading && all.isEmpty)
            SliverFillRemaining(
              child: LoadingWords(first: context.l10n.loadingProducts),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.list(
                children: [
                  // The messages to the suppliers, written from the list: one
                  // per supplier, each with what to ask for, to that
                  // supplier's number.
                  if (_tab == ProductTab.toOrder && rows.isNotEmpty)
                    _SupplierMessages(all: all),
                  // Products with no cost price, for the owner to fill in
                  // (owner, 2026-12-24): their profit is not known until then.
                  if (canSeeMargins(context) && _query.trim().isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: MissingCostCard(
                        products: productsMissingCost(all),
                      ),
                    ),
                  if (rows.isEmpty)
                    EmptyState(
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
                    ),
                ],
              ),
            ),
            SliverPadding(
              padding: PlusRoom.under(
                context,
                const EdgeInsets.fromLTRB(16, 0, 16, 96),
              ),
              sliver: SliverList.builder(
                itemCount: rows.length,
                itemBuilder: (_, i) =>
                    rise(_ProductRow(product: rows[i], query: _query)),
              ),
            ),
          ],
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
  const _ProductRow({required this.product, required this.query});

  final Product product;
  final String query;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final suggested = product.suggestedOrder;
    final color = switch (product.level) {
      StockLevel.outOfStock => GreenWhite.lossInk,
      StockLevel.low => GreenWhite.waitInk,
      StockLevel.inStock => GreenWhite.greenInk,
    };
    final reorder = product.reorderLevel > 0
        ? '${l10n.reorderAt('${product.reorderLevel}')}'
              '${suggested != null && suggested > 0 ? ' · ${l10n.suggestedOrder} $suggested' : ''}'
        // Said rather than left blank: this product will never show as low,
        // and that is worth knowing.
        : l10n.noReorderLevel;
    final fits = FitsLine.of(product, query);
    final about = [
      if (product.category.isNotEmpty) product.category,
      if (product.labelNumber != null)
        l10n.labelNamed('${product.labelNumber}'),
      if (fits != null) reorder,
    ];
    return DecoratedBox(
      decoration: kRowLine,
      child: InkWell(
        onTap: () => context.go('/products/${product.id}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            children: [
              _Left(product: product, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.title, style: kRowName),
                    if (about.isNotEmpty)
                      Text(
                        about.join(' · '),
                        maxLines: fits == null ? null : 1,
                        overflow: TextOverflow.ellipsis,
                        style: kRowSmall,
                      ),
                    // With phones to say, the reorder level moves up a line:
                    // the row stays three lines.
                    fits ?? Text(reorder, style: kRowSmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(rupees(product.sellingPrice), style: kRowPrice),
                  Text(
                    stockLevelLabel(context, product.level),
                    style: kRowSmall.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 6),
              const Icon(
                SolarIconsOutline.altArrowRight,
                size: 18,
                color: GreenWhite.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How many are left, with a small bar against its reorder level: half full
/// at the level, full at twice it. No level set, no bar.
class _Left extends StatelessWidget {
  const _Left({required this.product, required this.color});

  final Product product;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final level = product.reorderLevel;
    return SizedBox(
      width: 42,
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${product.stockCount}',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
          if (level > 0)
            Container(
              height: 6,
              decoration: BoxDecoration(
                border: Border.all(color: GreenWhite.edge),
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: (product.stockCount / (level * 2)).clamp(0.0, 1.0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
        ],
      ),
    );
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
