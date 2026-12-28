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
import '../../theme/forest.dart';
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
class CashBookCard extends StatefulWidget {
  const CashBookCard({super.key, required this.book});

  final CashBook book;

  @override
  State<CashBookCard> createState() => _CashBookCardState();
}

class _CashBookCardState extends State<CashBookCard> {
  bool _allDays = false;

  static const _daysShown = 7;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final book = widget.book;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: AppTheme.textSecondary,
    );
    final days = book.byDay;
    final shownDays = _allDays ? days : days.take(_daysShown).toList();
    final anyFinance = book.byMethod.any((m) => isFinanceMethod(m.method));
    return ReportCard(
      key: const Key('report-cash-book'),
      icon: SolarIconsOutline.sortVertical,
      title: l10n.reportCashBookTitle,
      help: l10n.helpCashBook,
      child: book.isEmpty
          ? Text(l10n.cashBookNone, key: const Key('cashbook-none'))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Tile(
                        key: const Key('cashbook-in'),
                        label: l10n.cashBookIn,
                        amount: book.moneyIn,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Tile(
                        key: const Key('cashbook-out'),
                        label: l10n.cashBookOut,
                        amount: book.moneyOut,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Tile(
                        key: const Key('cashbook-net'),
                        label: l10n.cashBookNet,
                        amount: book.net,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.cashBookCheck(
                    rupees(book.moneyIn),
                    rupees(book.moneyOut),
                    _signed(book.net),
                    book.count,
                  ),
                  key: const Key('cashbook-check'),
                  style: muted,
                ),
                // Not the bills made: only money that moved (flow review 22).
                Text(
                  l10n.cashBookCounts,
                  key: const Key('cashbook-counts'),
                  style: muted,
                ),
                const SizedBox(height: 14),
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
                _SectionTitle(l10n.cashBookByDay),
                _Row(
                  cells: [
                    '',
                    l10n.cashBookColIn,
                    l10n.cashBookColOut,
                    l10n.cashBookColNet,
                  ],
                  header: true,
                ),
                for (final d in shownDays)
                  _Row(
                    key: Key('cashbook-day-${d.day.day}-${d.day.month}'),
                    cells: [
                      formatDay(d.day),
                      d.moneyIn == 0 ? '–' : rupees(d.moneyIn),
                      d.moneyOut == 0 ? '–' : rupees(d.moneyOut),
                      _signed(d.net),
                    ],
                  ),
                if (days.length > _daysShown && !_allDays)
                  InkWell(
                    key: const Key('cashbook-days-more'),
                    onTap: () => setState(() => _allDays = true),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        l10n.cashBookAllDays(days.length),
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                InkWell(
                  key: const Key('cashbook-entries-open'),
                  onTap: () => showCashEntries(context, book),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.cashBookEveryEntry,
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          SolarIconsOutline.altArrowRight,
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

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

class _Tile extends StatelessWidget {
  const _Tile({super.key, required this.label, required this.amount});

  final String label;
  final num amount;

  @override
  Widget build(BuildContext context) {
    final negative = amount < 0;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: GreenWhite.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _signed(amount),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: negative ? GreenWhite.lossInk : Forest.ink900,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// A line of a small table: a name and three figures.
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
  });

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
    }) => Padding(
      key: Key(key),
      padding: const EdgeInsets.symmetric(vertical: 5),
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
            ],
          ),
          if (bar != null) ...[
            const SizedBox(height: 5),
            ShareBar(share: v.amount / most, color: bar),
          ],
        ],
      ),
    );

    final owedToYou = [
      if (p.customersOwe.amount > 0)
        line(
          'settle-customers',
          l10n.notSettledOwedToYou,
          p.customersOwe,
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
          bar: chartOut,
          bad: true,
        ),
      if (p.owedToSuppliers.amount > 0)
        line(
          'settle-suppliers',
          l10n.notSettledSuppliers,
          p.owedToSuppliers,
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

    return ReportCard(
      key: const Key('report-not-settled'),
      icon: SolarIconsOutline.hourglass,
      title: l10n.notSettledTitle,
      help: l10n.helpNotSettled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (nothing)
            Text(l10n.notSettledNothing, key: const Key('settle-nothing')),
          if (toYou + p.shopOwes > 0) ...[
            ChartKey([
              (chartIn, l10n.settleToYou(rupees(toYou))),
              (chartOut, l10n.settleYouOwe(rupees(p.shopOwes))),
            ]),
            const SizedBox(height: 8),
            SizedBox(
              key: const Key('settle-balance'),
              height: 14,
              child: Row(
                children: [
                  for (final (i, (amount, color)) in [
                    if (toYou > 0) (toYou, chartIn),
                    if (p.shopOwes > 0) (p.shopOwes, chartOut),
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
            const SizedBox(height: 8),
          ],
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
    );
  }
}
