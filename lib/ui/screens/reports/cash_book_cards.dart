import 'package:solar_icons/solar_icons.dart';

import '../../widgets/field_help.dart' show HelpTitle;

import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/reports/cash_book.dart';
import '../../../domain/reports/position.dart';
import '../../../domain/sales/payment_methods.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/value_labels.dart';
import '../../theme/app_theme.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/shop_ui.dart';
import 'report_charts.dart';
import 'report_parts.dart';

/// WHAT EACH KIND OF ENTRY IS CALLED
String cashSourceLabel(AppLocalizations l10n, CashEntry e) =>
    switch (e.source) {
      CashSource.billPaid => l10n.cashSourceBillPaid,
      CashSource.billBalance => l10n.cashSourceBillBalance,
      CashSource.financed => l10n.cashSourceFinanced,
      CashSource.repair =>
        e.isOut ? l10n.cashSourceRepairBack : l10n.cashSourceRepair,
      CashSource.billRefund => l10n.cashSourceBillRefund,
      CashSource.expense => l10n.cashSourceExpense,
      CashSource.phonePurchase => l10n.cashSourcePhone,
      CashSource.phoneSold => l10n.cashSourcePhoneSold,
      CashSource.supplier => l10n.cashSourceSupplier,
      CashSource.outsideLabour => l10n.cashSourceOutsideLabour,
      CashSource.walletIn => l10n.cashSourceWalletIn,
    };

String _signed(num v) => v < 0 ? '− ${rupees(-v)}' : rupees(v);

/// MONEY IN AND OUT, ON ONE CARD
///
/// What came in, what went out, what is left: by how it moved (the drawer is
/// the Cash row), day by day, and entry by entry. The line under the figures
/// shows the sum so it can be checked against the entries.
class CashBookCard extends StatelessWidget {
  const CashBookCard({super.key, required this.book});

  final CashBook book;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final anyFinance = book.byMethod.any((m) => isFinanceMethod(m.method));
    return Column(
      key: const Key('report-cash-book'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportNight(
          key: const Key('cashbook-net'),
          title: l10n.cashBookNet,
          amount: book.net,
          // Not the bills made: only money that moved (flow review 22).
          note: l10n.cashBookCounts,
          noteKey: const Key('cashbook-counts'),
          child: NightPair(
            NightFigure(
              key: const Key('cashbook-in'),
              label: l10n.cashBookIn,
              amount: book.moneyIn,
              dot: GreenWhite.green,
            ),
            NightFigure(
              key: const Key('cashbook-out'),
              label: l10n.cashBookOut,
              amount: book.moneyOut,
              dot: GreenWhite.onNight,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _moves(context, l10n, anyFinance),
      ],
    );
  }

  Widget _moves(BuildContext context, AppLocalizations l10n, bool anyFinance) =>
      ReportCard(
        icon: SolarIconsOutline.sortVertical,
        title: l10n.reportCashBookTitle,
        help: l10n.helpCashBook,
        child: book.isEmpty
            ? Text(l10n.cashBookNone, key: const Key('cashbook-none'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ChartKey([
                    (chartIn, l10n.cashBookIn),
                    (chartOut, l10n.cashBookOut),
                  ]),
                  const SizedBox(height: 10),
                  InOutChart(book: book),
                  const SizedBox(height: 16),
                  _SectionTitle(
                    l10n.cashBookByMethod,
                    help: anyFinance ? l10n.cashBookFinanceHint : null,
                  ),
                  _Row(
                    cells: [
                      '',
                      l10n.cashBookColIn,
                      l10n.cashBookColOut,
                      l10n.cashBookColNet,
                    ],
                    header: true,
                  ),
                  for (final m in book.byMethod)
                    _Row(
                      key: Key('cashbook-method-${m.method}'),
                      swatch: methodColour(m.method),
                      cells: [
                        shopValue(context, m.method),
                        m.moneyIn == 0 ? '–' : rupees(m.moneyIn),
                        m.moneyOut == 0 ? '–' : rupees(m.moneyOut),
                        _signed(m.net),
                      ],
                    ),

                  const SizedBox(height: 16),
                  ReportOpenRow(
                    key: const Key('cashbook-days-open'),
                    icon: SolarIconsOutline.calendar,
                    label: l10n.cashBookByDay,
                    count: book.byDay.length,
                    onTap: () => showCashDays(context, book),
                  ),
                  const SizedBox(height: 8),
                  ReportOpenRow(
                    key: const Key('cashbook-entries-open'),
                    icon: SolarIconsOutline.billList,
                    label: l10n.cashBookEveryEntry,
                    count: book.count,
                    onTap: () => showCashEntries(context, book),
                  ),
                ],
              ),
      );
}

/// Money in, out and what was left, one line a day.
Future<void> showCashDays(BuildContext context, CashBook book) =>
    showInputSheet<void>(
      context: context,
      builder: (sheet) {
        final l10n = sheet.l10n;
        return InputSheet(
          key: const Key('cashbook-days'),
          title: Text(l10n.cashBookByDay),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Row(
                cells: [
                  '',
                  l10n.cashBookColIn,
                  l10n.cashBookColOut,
                  l10n.cashBookColNet,
                ],
                header: true,
              ),
              for (final d in book.byDay)
                _Row(
                  key: Key('cashbook-day-${d.day.day}-${d.day.month}'),
                  cells: [
                    formatDay(d.day),
                    d.moneyIn == 0 ? '–' : rupees(d.moneyIn),
                    d.moneyOut == 0 ? '–' : rupees(d.moneyOut),
                    _signed(d.net),
                  ],
                ),
            ],
          ),
        );
      },
    );

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.help, this.helpKey});

  final String text;

  /// Longer words, behind an (i) after the title.
  final String? help;
  final Key? helpKey;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall
        ?.copyWith(fontWeight: FontWeight.w700);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: help == null
          ? Text(text, style: style)
          : HelpTitle(
              key: helpKey,
              text: text,
              help: help!,
              style: style,
              size: 20,
              beside: true,
            ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.cells,
    this.header = false,
    this.swatch,
  });

  final List<String> cells;
  final bool header;
  final Color? swatch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = header
        ? theme.textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary)
        : theme.textTheme.bodyMedium;
    Widget figure(String t, {bool last = false}) => Expanded(
      flex: 3,
      child: Text(
        t,
        textAlign: TextAlign.end,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style?.copyWith(
          fontWeight: last && !header ? FontWeight.w800 : null,
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          if (swatch != null) ...[
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: swatch, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Expanded(flex: 4, child: Text(cells[0], maxLines: 2, style: style)),
          figure(cells[1]),
          figure(cells[2]),
          figure(cells[3], last: true),
        ],
      ),
    );
  }
}

/// Every entry of the period, newest first, with In / Out to narrow it.
Future<void> showCashEntries(BuildContext context, CashBook book) =>
    showInputSheet<void>(
      context: context,
      builder: (_) => _EntriesSheet(book: book),
    );

enum _Filter { all, moneyIn, moneyOut }

class _EntriesSheet extends StatefulWidget {
  const _EntriesSheet({required this.book});

  final CashBook book;

  @override
  State<_EntriesSheet> createState() => _EntriesSheetState();
}

class _EntriesSheetState extends State<_EntriesSheet> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final entries = [
      for (final e in widget.book.entries)
        if (_filter == _Filter.all ||
            (_filter == _Filter.moneyIn && e.isIn) ||
            (_filter == _Filter.moneyOut && e.isOut))
          e,
    ];
    final total = entries.fold<num>(0, (t, e) => t + e.amount);
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              l10n.reportCashBookTitle,
              style: theme.textTheme.titleLarge,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ChoiceRow<_Filter>(
              key: const Key('cashbook-filter'),
              values: _Filter.values,
              selected: _filter,
              keyOf: (f) => Key('cashbook-filter-${f.name}'),
              labelOf: (f) => switch (f) {
                _Filter.all => l10n.cashBookFilterAll,
                _Filter.moneyIn => l10n.cashBookIn,
                _Filter.moneyOut => l10n.cashBookOut,
              },
              onPicked: (f) => setState(() => _filter = f),
            ),
          ),
          Expanded(
            child: ListView.builder(
              key: const Key('cashbook-entries'),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: entries.length,
              itemBuilder: (context, i) {
                final e = entries[i];
                return ListTile(
                  key: Key('cashbook-entry-$i'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    e.title.isEmpty
                        ? cashSourceLabel(l10n, e)
                        : '${cashSourceLabel(l10n, e)} · ${e.title}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${formatDay(e.at)} · ${shopValue(context, e.method)}',
                  ),
                  trailing: Text(
                    _signed(e.amount),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: e.isOut
                          ? theme.colorScheme.error
                          : const Color(0xFF1F7A4C),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.cashBookCheck(
                      rupees(
                        entries
                            .where((e) => e.isIn)
                            .fold<num>(0, (t, e) => t + e.amount),
                      ),
                      rupees(
                        entries
                            .where((e) => e.isOut)
                            .fold<num>(0, (t, e) => t + e.size),
                      ),
                      _signed(roundMoney(total)),
                      entries.length,
                    ),
                    key: const Key('cashbook-entries-check'),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// WHAT IS NOT SETTLED YET
///
/// Who owes the shop, who the shop owes, what is only being held, and the
/// costs written down with nothing to say they were paid — so no money field
/// in the app is missing from the report.
class NotSettledCard extends StatelessWidget {
  const NotSettledCard({
    super.key,
    required this.position,
    required this.financeShare,
    this.onCustomers,
    this.onSellers,
    this.onSuppliers,
  });

  /// A tap on a line: how the amount is worked out, and the page listing it.
  final VoidCallback? onCustomers;
  final VoidCallback? onSellers;
  final VoidCallback? onSuppliers;

  final MoneyPosition position;

  /// The finance companies' share of bills in the period (from the cash book).
  final num financeShare;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = position;

    // The longest bar: each line is measured against it.
    final most = [
      p.customersOwe.amount,
      financeShare,
      p.owedToSellers.amount,
      p.owedToSuppliers.amount,
      p.walletCredit.amount,
      p.repairAdvancesHeld.amount,
    ].fold<num>(1, (m, v) => v > m ? v : m);
    final toYou = p.customersOwe.amount + financeShare;

    Widget line(
      String key,
      String label,
      PositionLine v, {
      bool bad = false,
      bool records = true,
      Color? bar,
      VoidCallback? onTap,
    }) => InkWell(
      key: Key(key),
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: onTap == null ? 5 : 9),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label),
                      if (records && v.count > 0)
                        Text(
                          l10n.notSettledRecords(v.count),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  rupees(v.amount),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: bad && v.amount > 0 ? theme.colorScheme.error : null,
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    SolarIconsOutline.altArrowRight,
                    size: 18,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ],
            ),
            if (bar != null) ...[
              const SizedBox(height: 5),
              ShareBar(share: v.amount / most, color: bar),
            ],
          ],
        ),
      ),
    );

    final owedToYou = [
      if (p.customersOwe.amount > 0)
        line(
          'settle-customers',
          l10n.notSettledOwedToYou,
          p.customersOwe,
          onTap: onCustomers,
          bar: chartIn,
        ),
      if (financeShare > 0)
        line(
          'settle-finance',
          l10n.notSettledFinance,
          PositionLine(financeShare, 0),
          bar: chartIn,
        ),
    ];
    final youOwe = [
      if (p.owedToSellers.amount > 0)
        line(
          'settle-sellers',
          l10n.notSettledSellers,
          p.owedToSellers,
          onTap: onSellers,
          bar: chartOut,
          bad: true,
        ),
      if (p.owedToSuppliers.amount > 0)
        line(
          'settle-suppliers',
          l10n.notSettledSuppliers,
          p.owedToSuppliers,
          onTap: onSuppliers,
          bar: chartOut,
          bad: true,
        ),
      if (p.walletCredit.amount > 0)
        line(
          'settle-wallet',
          l10n.notSettledWallet,
          p.walletCredit,
          bar: chartOut,
        ),
    ];
    final held = [
      if (p.repairAdvancesHeld.amount > 0)
        line(
          'settle-advances',
          l10n.notSettledAdvances,
          p.repairAdvancesHeld,
          bar: chartOut,
        ),
    ];
    final nothing = owedToYou.isEmpty && youOwe.isEmpty && held.isEmpty;

    final owes = toYou + p.shopOwes > 0;
    return Column(
      key: const Key('report-not-settled'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportNight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NightPair(
                NightFigure(
                  key: const Key('settle-to-you'),
                  label: l10n.reportOwedToYou,
                  amount: toYou,
                  dot: GreenWhite.green,
                ),
                NightFigure(
                  key: const Key('settle-you-owe'),
                  label: l10n.reportYouOwe,
                  amount: p.shopOwes,
                  dot: GreenWhite.onNight,
                ),
              ),
              if (owes) ...[
                const SizedBox(height: 14),
                SizedBox(
                  key: const Key('settle-balance'),
                  height: 12,
                  child: Row(
                    children: [
                      for (final (i, (amount, color)) in [
                        if (toYou > 0) (toYou, GreenWhite.green),
                        if (p.shopOwes > 0) (p.shopOwes, GreenWhite.onNight),
                      ].indexed) ...[
                        if (i > 0) const SizedBox(width: 2),
                        Expanded(
                          flex: (amount / (toYou + p.shopOwes) * 1000)
                              .round()
                              .clamp(1, 1000),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        ReportCard(
          icon: SolarIconsOutline.hourglass,
          title: l10n.notSettledTitle,
          help: l10n.helpNotSettled,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (nothing)
                Text(l10n.notSettledNothing, key: const Key('settle-nothing')),
              ...owedToYou,
              ...youOwe,
              ...held,
              if (p.hasCostsWithoutPayment) ...[
                const Divider(height: 24),
                _SectionTitle(
                  l10n.costsNoPaymentTitle,
                  help: l10n.costsNoPaymentHelp,
                  helpKey: const Key('cost-help'),
                ),
                if (p.repairRawMaterial.amount > 0)
                  line('cost-raw', l10n.costRepairRaw, p.repairRawMaterial),
                if (p.repairOutsideLabour.amount > 0)
                  line(
                    'cost-outside',
                    l10n.costRepairOutside,
                    p.repairOutsideLabour,
                  ),
                if (p.phoneCosts.amount > 0)
                  line('cost-phones', l10n.costPhoneRepairs, p.phoneCosts),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
