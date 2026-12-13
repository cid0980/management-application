import '../../widgets/rise_in.dart';
import '../../../domain/common/dates.dart';

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../l10n/value_labels.dart';

import 'package:go_router/go_router.dart';

import '../../../app/nav.dart' show openPage;

import 'package:provider/provider.dart';

import '../../../data/sales_repository.dart';
import '../../../domain/sales/due_payments.dart';
import '../../../domain/sales/sale.dart';
import 'sale_form_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shop_ui.dart';
import '../../theme/app_theme.dart';
import '../../../domain/common/money.dart';

import '../../widgets/loading.dart';
import '../../widgets/field_help.dart';
import '../../widgets/tab_header.dart';
import '../../theme/forest.dart';
import '../../../domain/dashboard/board.dart' show takingsOn, billsOn;

/// BILLS RAISED AT THE COUNTER
///
/// Drafts sit at the top of their own tab rather than mixed in, because a
/// draft is not a sale: nothing has moved, and somebody has to either finish
/// it or throw it away.
class SaleListScreen extends StatefulWidget {
  const SaleListScreen({super.key, this.initialTab});

  /// A [SaleStatus] name to open on, e.g. `draft` from the Pending Bills
  /// tile, or `all`.
  final String? initialTab;

  @override
  State<SaleListScreen> createState() => _SaleListScreenState();
}

class _SaleListScreenState extends State<SaleListScreen> {
  late SaleStatus? _tab = _tabFrom(widget.initialTab);

  static SaleStatus? _tabFrom(String? name) => name == 'all'
      ? null
      : SaleStatus.values.firstWhere(
          (t) => t.name == name,
          orElse: () => SaleStatus.completed,
        );

  @override
  void didUpdateWidget(SaleListScreen old) {
    super.didUpdateWidget(old);
    if (widget.initialTab != old.initialTab && widget.initialTab != null) {
      _tab = _tabFrom(widget.initialTab);
    }
  }

  String _query = SearchMemory.read('sales');

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SalesRepository>();
    final l10n = context.l10n;
    final c = context.shopColors;

    final all = repo.sales;
    final rows =
        [
          for (final s in all)
            if ((_tab == null || s.status == _tab) && s.matches(_query)) s,
        ]..sort((a, b) {
          final x = a.completedAt ?? a.updatedAt ?? a.createdAt;
          final y = b.completedAt ?? b.updatedAt ?? b.createdAt;
          if (x == null && y == null) return 0;
          if (x == null) return 1;
          if (y == null) return -1;
          return y.compareTo(x);
        });

    final outstanding = totalOutstanding(all);
    int countOf(SaleStatus? t) => all
        .where((s) => t == null || s.status == t)
        .where((s) => s.matches(_query))
        .length;

    final Widget body;
    if (repo.error != null) {
      body = ErrorState(
        title: l10n.salesCouldNotBeLoaded,
        detail: repo.error!,
        onRetry: repo.load,
      );
    } else if (repo.loading && all.isEmpty) {
      body = LoadingWords(first: context.l10n.loadingBills);
    } else {
      body = FadeIn(
        child: ListView(
          // The page runs on under the floating dock.
          padding: EdgeInsets.fromLTRB(
            16,
            14,
            16,
            MediaQuery.paddingOf(context).bottom + 120,
          ),
          children: riseEach([
            ChipsWithHelp(
              help: HelpButton(
                title: l10n.helpSaleTabsTitle,
                body: l10n.helpSaleTabs,
                icon: SolarIconsOutline.infoCircle,
              ),
              chips: ChipRow(
                key: const Key('sales-tabs'),
                children: [
                  for (final (label, tab, colour)
                      in <(String, SaleStatus?, Color?)>[
                        // All first in every filter bar (owner, 2026-12-12).
                        (l10n.all, null, null),
                        (l10n.completedStatus, SaleStatus.completed, c.good),
                        (l10n.drafts, SaleStatus.draft, c.wait),
                        (l10n.cancelledStatus, SaleStatus.cancelled, c.done),
                      ])
                    CountChip(
                      label: label,
                      count: countOf(tab),
                      color: colour,
                      selected: _tab == tab,
                      onTap: () => setState(() => _tab = tab),
                    ),
                ],
              ),
            ),
            if (outstanding > 0) ...[
              const SizedBox(height: 12),
              // Customers only. A financed sale is never counted here: the
              // customer owes nothing.
              Material(
                key: const Key('sales-owed'),
                color: c.stopSoft,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  // On top of Sales, so Back comes here again.
                  onTap: () => openPage(context, '/due-payments'),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                    child: Row(
                      children: [
                        Icon(SolarIconsOutline.wallet, size: 20, color: c.stop),
                        const SizedBox(width: 10),
                        // One line (owner, 2026-12-09): shrinks a little
                        // before it would wrap.
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              l10n.owedByCustomersShort(
                                formatIndianNumber(outstanding),
                              ),
                              maxLines: 1,
                              style: TextStyle(
                                color: c.stop,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.navDuePayments,
                          style: TextStyle(
                            color: c.stop,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Icon(
                          SolarIconsOutline.altArrowRight,
                          size: 20,
                          color: c.stop,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (rows.isEmpty)
              EmptyState(
                icon: _query.isEmpty
                    ? SolarIconsOutline.billList
                    : SolarIconsOutline.magnifier,
                title: _query.isEmpty
                    ? l10n.noBillsHereYet
                    : l10n.noMatchFor(_query),
              )
            else
              for (final (i, sale) in rows.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                _SaleRow(sale: sale),
              ],
          ]),
        ),
      );
    }

    final now = DateTime.now();
    final today = takingsOn(all, now);
    return Scaffold(
      backgroundColor: Forest.canvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabHeader(
            title: l10n.navSales,
            location: '/sales',
            fieldKey: const Key('sale-search'),
            memoryKey: 'sales',
            hint: l10n.searchSales,
            onChanged: (v) => setState(() => _query = v),
            summary: Text.rich(
              TextSpan(
                children: [
                  headerFigure(l10n.tabHeaderToday(formatIndianNumber(today))),
                  TextSpan(text: ' · ${l10n.billsCount(billsOn(all, now))}'),
                  if (outstanding > 0) ...[
                    const TextSpan(text: ' · '),
                    headerFigure(
                      l10n.tabHeaderOwed(formatIndianNumber(outstanding)),
                      color: const Color(0xFFFCA5A5),
                    ),
                  ],
                ],
              ),
            ),
            actionKey: const Key('sales-new'),
            actionLabel: l10n.newSale,
            onAction: () => openSaleSheet(context),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// One bill as a card: its number and state, what was sold, who to, how it
/// was paid; on the right the total and the day.
class _SaleRow extends StatelessWidget {
  const _SaleRow({required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final c = context.shopColors;
    final (String status, Color fg, Color soft) = switch (sale.status) {
      SaleStatus.draft => (l10n.draftStatus, c.wait, c.waitSoft),
      SaleStatus.completed => (l10n.doneStatus, c.good, c.goodSoft),
      SaleStatus.cancelled => (l10n.cancelledStatus, c.done, c.doneSoft),
    };
    final when = sale.completedAt ?? sale.updatedAt ?? sale.createdAt;
    // Board Sales-A: lines under the title at 12.
    final secondary = theme.textTheme.bodySmall?.copyWith(
      color: AppTheme.textSecondary,
      fontSize: 12,
    );
    final today = DateTime.now();
    // A bill from today shows its time; an older one its day.
    final isToday =
        when != null &&
        when.year == today.year &&
        when.month == today.month &&
        when.day == today.day;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/sales/${sale.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (sale.invoiceNumber.isNotEmpty)
                          Text(
                            sale.invoiceNumber,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        StatusPill(status, color: fg, soft: soft),
                        if (sale.pendingCompletion)
                          StatusPill(
                            l10n.pendingInternet,
                            color: c.wait,
                            soft: c.waitSoft,
                            icon: SolarIconsOutline.cloudCross,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sale.headline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      [
                        if (sale.customerName.isNotEmpty) sale.customerName,
                        context.l10n.itemsCount(sale.totals.lineCount),
                        shopValue(context, sale.paymentLabel),
                      ].join(' · '),
                      style: secondary,
                    ),
                    Text(
                      sale.status == SaleStatus.draft
                          // Nothing has been paid on a draft.
                          ? l10n.draftTotal(formatIndianNumber(sale.total))
                          : sale.cancelled
                          // Nothing is due on a cancelled bill.
                          ? l10n.cancelledTotal(formatIndianNumber(sale.total))
                          : sale.isFinanced
                          // Fully paid as far as the customer is concerned.
                          ? l10n.financedOwesNothing(
                              formatIndianNumber(sale.total),
                            )
                          : sale.balanceDue > 0
                          ? l10n.totalStillOwed(
                              formatIndianNumber(sale.total),
                              formatIndianNumber(sale.balanceDue),
                            )
                          : l10n.totalPaid(formatIndianNumber(sale.total)),
                      style: secondary?.copyWith(
                        color: sale.balanceDue > 0 && sale.completed
                            ? c.stop
                            : null,
                        fontWeight: sale.balanceDue > 0 && sale.completed
                            ? FontWeight.w700
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    rupees(sale.total),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (when != null)
                    Text(
                      isToday ? formatTime12(when) : formatDay(when),
                      style: secondary,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
