import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/nav.dart';
import '../../../domain/common/money.dart';
import '../../../domain/expenses/expense.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/reports/profit.dart';
import '../../../domain/reports/sales_breakdown.dart';
import '../../../domain/reports/shop_report.dart';
import '../../../domain/sales/product_profit.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../theme/green_white.dart';
import '../expenses/expense_labels.dart';
import 'report_charts.dart';
import 'report_parts.dart';
import 'report_summary.dart';

/// REPORTS, ONE KIND AT A TIME (owner, 2026-12-30)
///
/// The Mobiles, Repairs, Products and Expenses tabs. Nothing is worked out
/// here: each figure is the one the other tabs count, so they always agree.

/// How many lines a tab lists, biggest first.
const _kLines = 10;

/// Second-hand phones sold: what they went for, what they cost, what they
/// made, each phone by name.
class MobilesReport extends StatelessWidget {
  const MobilesReport({
    super.key,
    required this.report,
    required this.sold,
    required this.paidToSellers,
    this.lines,
  });

  final ShopReport report;
  final List<SecondHandDevice> sold;
  final num paidToSellers;

  /// Each phone with its cost and profit; null for someone who does not see
  /// them, who gets the selling prices.
  final List<PhoneProfitLine>? lines;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lines = this.lines;
    return Column(
      key: const Key('report-mobiles'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportNight(
          title: l10n.reportPhonesSoldTitle,
          amount: report.handsetRevenue,
          child: NightPair(
            NightFigure(
              label: l10n.figMargin,
              amount: report.handsetMargin,
              dot: GreenWhite.green,
            ),
            NightFigure(
              label: l10n.reportPhonesBought,
              amount: paidToSellers,
              dot: GreenWhite.onNight,
            ),
          ),
        ),
        const SizedBox(height: 14),
        ReportCard(
          icon: SolarIconsOutline.smartphone,
          title: l10n.reportProfitPhones('${sold.length}'),
          child: sold.isEmpty
              ? Text(l10n.summaryNoPhones)
              : lines != null
              ? Column(
                  children: [
                    for (final p in lines)
                      PhoneLine(key: Key('report-phone-${p.id}'), line: p),
                  ],
                )
              : RankedBars(
                  rows: [
                    for (final d in sold)
                      RankedRow(
                        name: d.title,
                        amount: d.costing.soldPrice ?? 0,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Repairs handed back: what was charged, what they made, the biggest jobs.
class RepairsReport extends StatelessWidget {
  const RepairsReport({
    super.key,
    required this.report,
    required this.done,
    this.profit,
  });

  final ShopReport report;
  final List<ServiceOrder> done;

  /// Null for someone who does not see cost and profit.
  final num? profit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = profit;
    final biggest = [...done]
      ..sort((a, b) => b.finalPrice!.compareTo(a.finalPrice!));
    return Column(
      key: const Key('report-repairs'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportNight(
          title: l10n.figService,
          amount: report.serviceRevenue,
          help: l10n.figServiceNote,
          child: p == null
              ? null
              : NightPair(
                  NightFigure(
                    label: l10n.reportStepProfit,
                    amount: p,
                    dot: GreenWhite.green,
                  ),
                  NightFigure(
                    label: l10n.reportCostLabel,
                    amount: roundMoney(report.serviceRevenue - p),
                    dot: GreenWhite.onNight,
                  ),
                ),
        ),
        const SizedBox(height: 14),
        ReportCard(
          icon: SolarIconsOutline.sledgehammer,
          title: l10n.reportProfitRepairs('${done.length}'),
          child: done.isEmpty
              ? Text(l10n.nothingHappened)
              : RankedBars(
                  rows: [
                    for (final o in biggest.take(_kLines))
                      RankedRow(
                        name: o.device,
                        detail: [
                          o.orderNumber,
                          o.customerName,
                        ].where((w) => w.isNotEmpty).join(' · '),
                        amount: o.finalPrice!,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Goods off the shelf: what they sold for, what they made, the best sellers.
class ProductsReport extends StatelessWidget {
  const ProductsReport({
    super.key,
    required this.sold,
    required this.showProfit,
    required this.best,
    required this.paidToSuppliers,
  });

  final ProductProfit sold;
  final bool showProfit;
  final List<ItemSales> best;
  final num paidToSuppliers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final paid = NightFigure(
      label: l10n.cashSourceSupplier,
      amount: paidToSuppliers,
      dot: GreenWhite.onNight,
    );
    return Column(
      key: const Key('report-products'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportNight(
          title: l10n.reportProfitProducts,
          amount: sold.takings,
          child: showProfit
              ? NightPair(
                  NightFigure(
                    label: l10n.reportStepProfit,
                    amount: sold.profit,
                    dot: GreenWhite.green,
                  ),
                  paid,
                )
              : paid,
        ),
        const SizedBox(height: 14),
        if (showProfit && sold.estimated)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(
              l10n.reportProfitEstimate,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ReportCard(
          icon: SolarIconsOutline.tagPrice,
          title: l10n.reportWhatSold,
          help: l10n.helpWhatSold,
          child: best.isEmpty
              ? Text(l10n.reportNoSales)
              : RankedBars(
                  rows: [
                    for (final (i, r) in best.indexed)
                      RankedRow(
                        rank: i + 1,
                        name: r.description,
                        detail: l10n.reportSoldCount('${r.quantity}'),
                        amount: r.amount,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// Expenses written down in the period, by what they were for.
class ExpensesReport extends StatelessWidget {
  const ExpensesReport({super.key, required this.spent});

  final ExpenseSummary spent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      key: const Key('report-expenses'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportNight(
          title: l10n.navExpenses,
          amount: spent.total,
          note: spent.count > 0 ? l10n.fromRecords(spent.count) : null,
        ),
        const SizedBox(height: 14),
        ReportCard(
          icon: SolarIconsOutline.inboxOut,
          title: l10n.summaryByWhat,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (spent.isEmpty)
                Text(l10n.reportMoneyOutNone)
              else
                RankedBars(
                  color: chartOut,
                  rows: [
                    for (final (kind, amount) in spent.byKind)
                      RankedRow(
                        name: expenseKindLabel(l10n, kind),
                        amount: amount,
                        icon: expenseKindIcon(kind),
                      ),
                  ],
                ),
              if (GoRouter.maybeOf(context) != null) ...[
                const SizedBox(height: 12),
                ReportOpenRow(
                  key: const Key('report-open-expenses'),
                  icon: SolarIconsOutline.list,
                  label: l10n.reportOpenExpenses,
                  onTap: () => openPage(context, '/expenses'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
