import 'package:solar_icons/solar_icons.dart';

import '../../widgets/rise_in.dart';
import '../../../data/firestore_errors.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/live_window.dart' show mergedById;
import '../../../data/supplier_repository.dart';
import '../../../domain/reports/cash_book.dart';
import '../../../domain/reports/position.dart';
import '../../../domain/reports/profit.dart';
import '../../../data/product_repository.dart';
import '../../../domain/products/product.dart';
import '../../../domain/sales/sale_item.dart';
import '../../widgets/margins.dart';
import '../../../domain/suppliers/supplier_purchase.dart';
import 'cash_book_cards.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';

import '../../../data/customer_repository.dart';
import '../../../data/expense_repository.dart';
import '../../../domain/expenses/expense.dart';
import '../../../data/sales_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../data/service_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/reports/shop_report.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/shop_ui.dart';
import '../../../domain/reports/sales_breakdown.dart';
import '../../../l10n/display_labels.dart';
import '../../../data/printing/documents.dart';
import '../../printing/print_sheet.dart';
import '../../widgets/loading.dart';
import 'report_parts.dart';
import 'report_summary.dart';

import 'dart:convert';
import 'dart:typed_data';

import '../../../data/file_out.dart';

import '../../../domain/reports/export_csv.dart';
import '../../widgets/input_sheet.dart';
import '../../shell/plus_room.dart';

/// REPORTS
///
/// Four figures and the activity behind them, over a period the owner picks.
///
/// **There is no total on this page, and there will not be one.** Takings and
/// second-hand margin overlap — a handset sold for ₹24,000 is both — so a
/// total would count that sale twice. Each figure carries the sentence saying
/// what it is counted from, right under it, because a number whose basis is
/// not on the page is a number that gets argued about.
///
/// **Nothing here is computed in this file.** `buildReport` decides what falls
/// in a period and what counts; this draws the answer. That is what lets the
/// rules be tested without a widget.
///
/// A period that cannot be read is not a report of zeroes: if an area failed
/// to load, the page says so above the figures rather than quietly reporting a
/// month in which the shop apparently did nothing.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, this.initialPeriod});

  /// The period to open on; this month unless said.
  final ReportPeriod? initialPeriod;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late ReportPeriod _period = widget.initialPeriod == ReportPeriod.custom
      ? ReportPeriod.thisMonth
      : widget.initialPeriod ?? ReportPeriod.thisMonth;
  DateRange? _custom;

  /// Records the live lists do not hold, fetched for a range that reaches
  /// back past them: bills and jobs finished in it or with money in it,
  /// phones bought or paid for in it, its expenses and supplier payments.
  /// Keyed by the range they were fetched for.
  List<Sale> _olderSales = const [];
  List<ServiceOrder> _olderOrders = const [];
  List<SecondHandDevice> _olderStock = const [];
  List<Expense> _olderExpenses = const [];
  List<SupplierPurchase> _olderSuppliers = const [];
  String? _olderFor;
  bool _fetchingOlder = false;

  /// "More details" is open: the cards behind the top card.
  bool _more = false;

  void _fetchOlderFor(
    DateRange range, {
    required bool records,
    required SalesRepository sales,
    required ServiceRepository orders,
    required SecondHandRepository stock,
    required ExpenseRepository? expenses,
    required SupplierRepository? suppliers,
  }) {
    // What is asked for is part of the key: a list that comes up short
    // after the first question is asked for again.
    final key =
        '${range.start}-${range.end}-$records-${expenses != null}-'
        '${suppliers != null}';
    if (_olderFor == key) return;
    _olderFor = key;
    _fetchingOlder = true;
    final from = range.start;
    final to = range.end;
    // Finished in the range, or money moved in it on a record finished
    // another month: a balance collected, an advance, a refund.
    Future<List<T>> either<T>(
      Future<List<T>> Function(DateTime, DateTime) finished,
      Future<List<T>> Function(DateTime, DateTime) money,
      String Function(T) idOf,
    ) async {
      if (!records) return <T>[];
      final r = await (finished(from, to), money(from, to)).wait;
      return mergedById([r.$1, r.$2], idOf);
    }

    (
          either(
            sales.fetchCompletedBetween,
            sales.fetchMoneyBetween,
            (b) => b.id,
          ),
          either(
            orders.fetchClosedBetween,
            orders.fetchMoneyBetween,
            (o) => o.id,
          ),
          either(
            stock.fetchActiveBetween,
            stock.fetchMoneyBetween,
            (d) => d.id,
          ),
          expenses == null
              ? Future.value(<Expense>[])
              : expenses.fetchBetween(from, to),
          suppliers == null
              ? Future.value(<SupplierPurchase>[])
              : suppliers.fetchMoneyBetween(from, to),
        ).wait
        .then((r) {
          if (!mounted || _olderFor != key) return;
          setState(() {
            _olderSales = r.$1;
            _olderOrders = r.$2;
            _olderStock = r.$3;
            _olderExpenses = r.$4;
            _olderSuppliers = r.$5;
            _fetchingOlder = false;
          });
        })
        .catchError((Object _) {
          if (mounted) setState(() => _fetchingOlder = false);
        });
  }

  @override
  Widget build(BuildContext context) {
    final sales = context.watch<SalesRepository>();
    final orders = context.watch<ServiceRepository>();
    final stock = context.watch<SecondHandRepository>();
    final customers = context.watch<CustomerRepository>();
    final expenseRepo = _expenseRepoOf(context);
    final supplierRepo = _supplierRepoOf(context);

    final theme = Theme.of(context);
    final now = DateTime.now();
    final range = rangeFor(_period, now, custom: _custom);

    // A range reaching back past the live lists asks the server for the
    // rest, once; until it answers the figures are the recent ones.
    final since = [
      sales.liveSince,
      orders.liveSince,
      stock.liveSince,
    ].whereType<DateTime>();
    final reachesBack = since.any((s) => range.start.isBefore(s));
    // The live expenses are the newest 400, the supplier purchases the
    // newest 500: a busy shop's older month needs the rest from the server.
    final expensesShort =
        expenseRepo?.completeSince != null &&
        !range.start.isAfter(expenseRepo!.completeSince!);
    final suppliersShort = supplierRepo != null && !supplierRepo.holdsAll;
    final fetches = reachesBack || expensesShort || suppliersShort;
    if (fetches) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _fetchOlderFor(
          range,
          records: reachesBack,
          sales: sales,
          orders: orders,
          stock: stock,
          expenses: expensesShort ? expenseRepo : null,
          suppliers: suppliersShort ? supplierRepo : null,
        );
      });
    }
    // The live copy last: it is the newer one of the same record.
    final allSales = reachesBack
        ? mergedById([_olderSales, sales.sales], (b) => b.id)
        : sales.sales;
    final allOrders = reachesBack
        ? mergedById([_olderOrders, orders.orders], (o) => o.id)
        : orders.orders;
    final allStock = reachesBack
        ? mergedById([_olderStock, stock.devices], (d) => d.id)
        : stock.devices;

    // Money out. Absent only in a test that never gave the screen one.
    final liveExpenses = expenseRepo?.expenses ?? const <Expense>[];
    final expenses = expensesShort
        ? newestFirst(mergedById([_olderExpenses, liveExpenses], (e) => e.id))
        : liveExpenses;
    final liveSuppliers = supplierRepo?.purchases ?? const <SupplierPurchase>[];
    final suppliers = suppliersShort
        ? mergedById([_olderSuppliers, liveSuppliers], (p) => p.id)
        : liveSuppliers;
    final book = buildCashBook(
      range: range,
      sales: allSales,
      orders: allOrders,
      stock: allStock,
      expenses: expenses,
      suppliers: suppliers,
    );
    final position = moneyPosition(
      range: range,
      sales: allSales,
      orders: allOrders,
      stock: allStock,
      // Hidden customers' wallet credit is still owed to them.
      customers: customers.withHidden,
      suppliers: suppliers,
    );
    final split = paymentSplit(allSales, range, orders: allOrders);

    final report = buildReport(
      range: range,
      sales: allSales,
      orders: allOrders,
      stock: allStock,
      customers: customers.customers,
    );

    // Profit for the period, for those who see cost and profit. A product
    // line from before cost prices were saved on bills uses the product's
    // cost price today.
    final showProfit = canSeeMargins(context);
    ProductRepository? productRepo;
    try {
      productRepo = context.read<ProductRepository>();
    } on ProviderNotFoundException {
      productRepo = null;
    }
    final costById = {
      for (final p in productRepo?.products ?? const <Product>[]) p.id: p.costPrice,
    };
    final profit = showProfit
        ? buildProfit(
            range: range,
            sales: allSales,
            orders: allOrders,
            stock: allStock,
            expenses: expenses,
            fallbackCost: (SaleItem line) => costById[line.recordId] ?? 0,
          )
        : null;
    final isToday = range.isOneDay && range.contains(now);
    final spent = summarizeExpenses(expenses, range);
    final phones = showProfit
        ? phoneProfitLines(range: range, stock: allStock)
        : const <PhoneProfitLine>[];

    // Named so the warning says which figures are short, rather than a vague
    // "some data could not be loaded".
    final unreadable = <String>[
      if (sales.error != null) context.l10n.areaSales,
      if (orders.error != null) context.l10n.areaServiceOrders,
      if (stock.error != null) context.l10n.areaSecondHandStock,
      if (customers.error != null) context.l10n.areaCustomers,
      // Money out read as nothing when its list failed (X8).
      if (expenseRepo?.error != null) context.l10n.areaExpenses,
      if (supplierRepo?.error != null) context.l10n.areaSupplierPurchases,
    ];

    return ListView(
      padding: PlusRoom.under(context, const EdgeInsets.all(16)),
      children: riseEach([
        // Older bills and jobs on their way from the server.
        if (_fetchingOlder) ...[
          const LinearProgressIndicator(),
          LoadingWords(first: context.l10n.loadingOlder, compact: true),
        ],
        ChoiceRow(
          key: const Key('report-periods'),
          values: ReportPeriod.values,
          selected: _period,
          labelOf: (period) => reportPeriodLabel(context, period),
          onPicked: (period) => period == ReportPeriod.custom
              ? _pickCustom(context, now)
              : setState(() => _period = period),
        ),
        const SizedBox(height: 8),
        // The period on its own line, the buttons under it: beside them it
        // broke into three lines (report 2 #17).
        Text(_rangeLabel(range), style: theme.textTheme.bodySmall),
        Wrap(
          spacing: 8,
          children: [
            // The closing summary, as a PDF to print or send on WhatsApp.
            TextButton.icon(
              key: const Key('share-report'),
              icon: const Icon(SolarIconsOutline.share),
              label: Text(context.l10n.shareReport),
              onPressed: () => showPrintSheet(
                context,
                title: context.l10n.shareReport,
                fileName: 'report-${_rangeLabel(range)}'.replaceAll(
                  RegExp(r'[^A-Za-z0-9-]+'),
                  '-',
                ),
                build: (shop, _) => buildShopReportPdf(
                  shop: shop,
                  rangeLabel: _rangeLabel(range),
                  report: report,
                  split: split,
                  topSellers: topSellers(allSales, range),
                  spent: summarizeExpenses(expenses, range),
                  book: book,
                  position: position,
                ),
              ),
            ),
            // The period's bills or repairs as a spreadsheet file.
            TextButton.icon(
              key: const Key('export-csv'),
              icon: const Icon(SolarIconsOutline.list),
              label: Text(context.l10n.exportCsv),
              onPressed: () => _export(
                context,
                range: range,
                sales: allSales,
                orders: allOrders,
                expenses: expenses,
                book: book,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (unreadable.isNotEmpty) ...[
          Card(
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(
                    SolarIconsOutline.dangerCircle,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.l10n.figuresAreShort(unreadable.join(', ')),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // The few numbers that matter, on one screen, each a tap from
        // where it comes from.
        ReportSummaryCard(
          book: book,
          position: position,
          spent: spent,
          profit: profit,
          phones: phones,
          today: isToday,
        ),
        _MoreDetailsToggle(
          open: _more,
          onTap: () => setState(() => _more = !_more),
        ),
        // Everything that was on the page before, as it was, folded.
        if (_more) ...[
          ReportHeadline(report: report),
          const SizedBox(height: 14),
          if (profit != null) ProfitCard(profit: profit, today: isToday),
          TakingsChart(days: dailyTakings(allSales, range)),
          CashBookCard(book: book),
          HowPaidCard(split: split),
          ActivityGrid(report: report),
          ReportCard(
            icon: SolarIconsOutline.tagPrice,
            title: context.l10n.reportWhatSold,
            help: context.l10n.helpWhatSold,
            child: Builder(
              builder: (context) {
                final rows = topSellers(allSales, range);
                if (rows.isEmpty) return Text(context.l10n.reportNoSales);
                return RankedBars(
                  rows: [
                    for (final (i, r) in rows.indexed)
                      RankedRow(
                        rank: i + 1,
                        name: r.description,
                        detail: context.l10n.reportSoldCount('${r.quantity}'),
                        amount: r.amount,
                      ),
                  ],
                );
              },
            ),
          ),
          MoneyOutCard(
            book: book,
            owedToSellers: position.owedToSellers.amount,
            spent: spent,
          ),
          NotSettledCard(position: position, financeShare: book.financeShare),
        ],

        if (report.isEmpty) ...[
          const SizedBox(height: 24),
          Center(
            child: Text(
              context.l10n.nothingHappened,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ]),
    );
  }

  /// A range of days is two taps on the same day sheet the whole app uses:
  /// from which day, then until which day (not before the first).
  Future<void> _pickCustom(BuildContext context, DateTime now) async {
    final l10n = context.l10n;
    final first = DateTime(now.year - 5);
    final today = DateTime(now.year, now.month, now.day);
    final from = await pickDateSheet(
      context,
      title: l10n.reportRangeFrom,
      initial: _custom?.start ?? today,
      first: first,
      last: today,
    );
    if (from == null || !context.mounted) return;
    final until = await pickDateSheet(
      context,
      title: l10n.reportRangeTo,
      initial: _custom != null && !_custom!.end.isBefore(from)
          ? _custom!.end
          : (from.isAfter(today) ? today : from),
      first: from,
      last: today,
    );
    if (until == null) return;
    setState(() {
      _custom = DateRange(from, until);
      _period = ReportPeriod.custom;
    });
  }

  String _rangeLabel(DateRange range) {
    String day(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
    return range.isOneDay
        ? day(range.start)
        : '${day(range.start)} – ${day(range.end)} · '
              '${context.l10n.daysCount(range.days)}';
  }
}

SupplierRepository? _supplierRepoOf(BuildContext context) {
  try {
    return context.watch<SupplierRepository>();
  } on ProviderNotFoundException {
    return null;
  }
}

ExpenseRepository? _expenseRepoOf(BuildContext context) {
  try {
    return context.watch<ExpenseRepository>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Export: pick bills or repairs; the phone's share sheet gets a CSV file.
Future<void> _export(
  BuildContext context, {
  required DateRange range,
  required Iterable<Sale> sales,
  required Iterable<ServiceOrder> orders,
  Iterable<Expense> expenses = const [],
  CashBook? book,
}) async {
  final l10n = context.l10n;
  final which = await showInputSheet<String>(
    context: context,
    builder: (sheet) => PickSheet(
      title: Text(l10n.exportCsv),
      children: [
        ListTile(
          key: const Key('export-bills'),
          leading: const Icon(SolarIconsOutline.billList),
          title: Text(l10n.exportBills),
          onTap: () => Navigator.of(sheet).pop('bills'),
        ),
        ListTile(
          key: const Key('export-repairs'),
          leading: const Icon(SolarIconsOutline.sledgehammer),
          title: Text(l10n.exportRepairs),
          onTap: () => Navigator.of(sheet).pop('repairs'),
        ),
        if (book != null)
          ListTile(
            key: const Key('export-ledger'),
            leading: const Icon(SolarIconsOutline.sortVertical),
            title: Text(l10n.exportLedger),
            onTap: () => Navigator.of(sheet).pop('ledger'),
          ),
        ListTile(
          key: const Key('export-expenses'),
          leading: const Icon(SolarIconsOutline.banknote),
          title: Text(l10n.exportExpenses),
          onTap: () => Navigator.of(sheet).pop('expenses'),
        ),
        ListTile(
          key: const Key('export-stock'),
          leading: const Icon(SolarIconsOutline.smartphone),
          title: Text(l10n.exportStock),
          onTap: () => Navigator.of(sheet).pop('stock'),
        ),
      ],
    ),
  );
  if (which == null || !context.mounted) return;
  final devices = context.read<SecondHandRepository>().devices;
  final to = range.end.add(const Duration(milliseconds: 1));
  String day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  final csv = switch (which) {
    'bills' => billsCsv(sales, range.start, to),
    'repairs' => repairsCsv(orders, range.start, to),
    'expenses' => expensesCsv(expenses, range.start, to),
    'ledger' => cashBookCsv(book!),
    _ => stockCsv(devices),
  };
  // Stock is as it is today; bills and repairs are for the period shown.
  final name = which == 'stock'
      ? 'phones-in-stock-${day(DateTime.now())}.csv'
      : '$which-${day(range.start)}-to-${day(range.end)}.csv';
  // A BOM first, so Excel reads ₹ and Tamil names right.
  final bytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(csv)]);
  if (!context.mounted) return;
  final how = await showInputSheet<String>(
    context: context,
    builder: (sheet) => PickSheet(
      title: Text(l10n.exportHow),
      children: [
        ListTile(
          key: const Key('export-save'),
          leading: const Icon(SolarIconsOutline.downloadMinimalistic),
          title: Text(l10n.exportSaveToPhone),
          subtitle: Text(l10n.exportSaveToPhoneHelp),
          onTap: () => Navigator.of(sheet).pop('save'),
        ),
        ListTile(
          key: const Key('export-send'),
          leading: const Icon(SolarIconsOutline.share),
          title: Text(l10n.printShare),
          subtitle: Text(l10n.exportSendHelp),
          onTap: () => Navigator.of(sheet).pop('send'),
        ),
      ],
    ),
  );
  if (how == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  try {
    if (how == 'save') {
      final saved = await saveFileOnPhone(name, bytes, 'text/csv');
      if (saved) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportSaved(name))));
      }
    } else {
      await sendFileToApp(name, bytes, 'text/csv');
    }
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.exportFailed(plainError(e)))),
    );
  }
}

/// The fold under the top card: the chart, the cash book, what sold, the
/// activity and the other cards, one tap away.
class _MoreDetailsToggle extends StatelessWidget {
  const _MoreDetailsToggle({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        key: const Key('report-more-details'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            children: [
              Icon(SolarIconsOutline.widget, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      open ? l10n.hideDetails : l10n.moreDetails,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (!open)
                      Text(
                        l10n.moreDetailsNote,
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Icon(
                open
                    ? SolarIconsOutline.altArrowUp
                    : SolarIconsOutline.altArrowDown,
                // Says the fold is open, for the app tour.
                key: open ? const Key('report-more-open') : null,
                color: theme.colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
