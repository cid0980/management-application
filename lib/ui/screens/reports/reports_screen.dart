import 'package:solar_icons/solar_icons.dart';

import '../../widgets/field_help.dart' as tips;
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
import '../../../domain/sales/product_profit.dart';
import '../../../domain/sales/sale_item.dart';
import '../../theme/green_white.dart';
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
import '../../../domain/common/money.dart';
import '../../../domain/reports/shop_report.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/segment_bar.dart';
import '../../widgets/shop_ui.dart';
import '../../../domain/reports/sales_breakdown.dart';
import '../../../l10n/display_labels.dart';
import '../../../data/printing/documents.dart';
import '../../printing/print_sheet.dart';
import '../../widgets/loading.dart';
import 'report_by_kind.dart';
import 'report_parts.dart';
import 'report_summary.dart';

import 'dart:convert';
import 'dart:typed_data';

import '../../../data/file_out.dart';

import '../../../domain/reports/export_csv.dart';
import '../../widgets/input_sheet.dart';
import '../../shell/plus_room.dart';

/// The parts of the page, each about a screen long.
enum _Tab { summary, sales, mobiles, repairs, products, expenses, money, owed }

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
  _Tab _tab = _Tab.summary;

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
    // Worked out when first asked for: a tab reckons only its own figures,
    // Share and Export theirs on the tap (look A, owner, 2026-12-30).
    late final book = buildCashBook(
      range: range,
      sales: allSales,
      orders: allOrders,
      stock: allStock,
      expenses: expenses,
      suppliers: suppliers,
      customers: customers.withHidden,
    );
    late final position = moneyPosition(
      range: range,
      sales: allSales,
      orders: allOrders,
      stock: allStock,
      // Hidden customers' wallet credit is still owed to them.
      customers: customers.withHidden,
      suppliers: suppliers,
    );
    late final split = paymentSplit(allSales, range, orders: allOrders);

    late final report = buildReport(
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
      for (final p in productRepo?.products ?? const <Product>[])
        p.id: p.costPrice,
    };
    late final profit = showProfit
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
    late final spent = summarizeExpenses(expenses, range);
    late final phones = showProfit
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

    late final summary = ReportSummaryCard(
      book: book,
      position: position,
      spent: spent,
      profit: profit,
      phones: phones,
      today: isToday,
    );

    return ListView(
      // Each tab opens at its top.
      key: ValueKey(_tab),
      padding: PlusRoom.under(context, const EdgeInsets.all(16)),
      children: riseEach([
        // Older bills and jobs on their way from the server.
        if (_fetchingOlder) ...[
          const LinearProgressIndicator(),
          LoadingWords(first: context.l10n.loadingOlder, compact: true),
        ],
        SegmentBar<ReportPeriod>(
          key: const Key('report-periods'),
          values: ReportPeriod.values,
          selected: _period,
          keyOf: (p) => Key('report-period-${p.name}'),
          labelOf: (p) => switch (p) {
            ReportPeriod.today => context.l10n.periodToday,
            ReportPeriod.sevenDays => context.l10n.daysCount(7),
            ReportPeriod.thirtyDays => context.l10n.daysCount(30),
            ReportPeriod.thisMonth => context.l10n.periodMonthShort,
            ReportPeriod.custom => context.l10n.periodDatesShort,
          },
          meaningOf: (p) => reportPeriodLabel(context, p),
          onPicked: (period) => period == ReportPeriod.custom
              ? _pickCustom(context, now)
              : setState(() => _period = period),
        ),
        const SizedBox(height: 10),
        // The dates on one line of their own, the two buttons under them
        // (owner, 30 Dec 2026): never broken over three lines.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              SolarIconsOutline.calendar,
              size: 17,
              color: GreenWhite.greenInk,
            ),
            const SizedBox(width: 7),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _rangeLabel(range),
                  key: const Key('report-dates'),
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: GreenWhite.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            // The closing summary, as a PDF to print or send on WhatsApp.
            Expanded(
              child: WideButton(
                key: const Key('share-report'),
                compact: true,
                icon: SolarIconsOutline.share,
                label: context.l10n.reportShareShort,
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
            ),
            const SizedBox(width: 10),
            // The period's bills or repairs as a spreadsheet file.
            Expanded(
              child: WideButton(
                key: const Key('export-csv'),
                compact: true,
                icon: SolarIconsOutline.list,
                label: context.l10n.exportCsv,
                onPressed: () => _export(
                  context,
                  range: range,
                  sales: allSales,
                  orders: allOrders,
                  expenses: expenses,
                  book: book,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ChoiceRow<_Tab>(
          key: const Key('report-tabs'),
          values: _Tab.values,
          selected: _tab,
          keyOf: (t) => Key('report-tab-${t.name}'),
          labelOf: (t) => switch (t) {
            _Tab.summary => context.l10n.reportTabSummary,
            _Tab.sales => context.l10n.navSales,
            _Tab.mobiles => context.l10n.tabMobiles,
            _Tab.repairs => context.l10n.tabRepairs,
            _Tab.products => context.l10n.navProducts,
            _Tab.expenses => context.l10n.navExpenses,
            _Tab.money => context.l10n.money,
            _Tab.owed => context.l10n.reportTabOwed,
          },
          onPicked: (t) => setState(() => _tab = t),
        ),
        const SizedBox(height: 12),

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

        ...switch (_tab) {
          _Tab.summary => [
            ReportHeadline(
              report: report,
              days: dailyTakings(allSales, range, maxDays: kReportMaxDays),
            ),
            const SizedBox(height: 12),
            summary,
            ReportFigureTiles(report: report),
            const SizedBox(height: 14),
            // The talking card last (owner, 2026-12-22).
            ReportTalkCard(
              key: const Key('report-talk-card'),
              summary: summary,
            ),
          ],
          _Tab.sales => [
            if (profit != null) ProfitCard(profit: profit, today: isToday),
            TakingsChart(
              days: dailyTakings(allSales, range, maxDays: kReportMaxDays),
            ),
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
            ActivityGrid(report: report, part: ActivityPart.bills),
          ],
          _Tab.mobiles => [
            MobilesReport(
              report: report,
              sold: phonesSoldIn(allStock, range),
              paidToSellers: book.outOf(CashSource.phonePurchase),
              lines: showProfit ? phones : null,
            ),
            ActivityGrid(report: report, part: ActivityPart.mobiles),
          ],
          _Tab.repairs => [
            RepairsReport(
              report: report,
              done: repairsHandedBack(allOrders, range),
              profit: profit?.repairs,
            ),
            ActivityGrid(report: report, part: ActivityPart.repairs),
          ],
          _Tab.products => [
            ProductsReport(
              sold: productProfitOfSales([
                for (final s in allSales)
                  if (s.completed && range.contains(s.completedAt)) s,
              ], fallbackCost: (line) => costById[line.recordId] ?? 0),
              showProfit: showProfit,
              best: topSellers(
                allSales,
                range,
                only: (line) => line.source == LineSource.product,
              ),
              paidToSuppliers: book.outOf(CashSource.supplier),
            ),
          ],
          _Tab.expenses => [ExpensesReport(spent: spent)],
          _Tab.money => [
            CashBookCard(book: book),
            HowPaidCard(split: split),
            MoneyOutCard(
              book: book,
              owedToSellers: position.owedToSellers.amount,
              spent: spent,
            ),
          ],
          _Tab.owed => [
            NotSettledCard(
              position: position,
              // What finance companies still owe, of any day: counted as
              // money in only once Received (flow review #3).
              financeShare: roundMoney(
                allSales.fold<num>(0, (t, s) => t + s.financeToReceive),
              ),
              onCustomers: () => showCustomersOwe(context, position),
              onSellers: () => showSellersOwed(context, position),
              onSuppliers: () => showSuppliersOwed(context, position),
            ),
          ],
        },

        if (_tab == _Tab.summary && report.isEmpty) ...[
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
          trailing: tips.HelpButton(
            title: l10n.exportSaveToPhone,
            body: l10n.exportSaveToPhoneHelp,
            size: 18,
          ),
          onTap: () => Navigator.of(sheet).pop('save'),
        ),
        ListTile(
          key: const Key('export-send'),
          leading: const Icon(SolarIconsOutline.share),
          title: Text(l10n.printShare),
          trailing: tips.HelpButton(
            title: l10n.printShare,
            body: l10n.exportSendHelp,
            size: 18,
          ),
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
