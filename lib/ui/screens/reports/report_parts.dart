import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import '../../../domain/reports/cash_book.dart';
import '../../../domain/reports/profit.dart';
import '../../../domain/common/money.dart';
import '../../../domain/expenses/expense.dart';
import '../../../domain/reports/sales_breakdown.dart';
import '../../../domain/reports/shop_report.dart';
import '../../../domain/sales/payment_methods.dart';
import '../../../l10n/display_labels.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../theme/forest.dart';
import '../../widgets/fact_icons.dart';
import '../../widgets/input_sheet.dart';
import '../expenses/expense_labels.dart';
import 'report_charts.dart';

/// THE REPORTS PAGE, READ AT A GLANCE
///
/// The period's takings first and big (the dark card, as on Home), the
/// other money figures as tiles under it, then the shape of the period as a
/// column chart, how customers paid as one split bar, the activity as icon
/// tiles, what sold best and the money out as ranked bars. Words only where
/// a figure needs naming; what each figure measures is one tap away (the
/// info button), not printed under every number.

/// The colours of the ways of paying, by method — never by rank, so UPI is
/// the same green in every period. Checked with the palette validator on
/// white (light-band, chroma, colour-blind separation; every segment is
/// named beside it, so no colour stands alone).
Color methodColour(String method) => switch (method.toLowerCase()) {
  'upi' => const Color(0xFF1F7A12),
  'cash' => const Color(0xFFEBA524),
  'card' => const Color(0xFF5B8DEF),
  _ => const Color(0xFF8E3A80),
};

/// A white card with an icon and a title, the same for every section.
class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.trailing,
    this.help,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final Widget? trailing;

  /// What the card shows, in plain words: a ? at the title's end opens it.
  final String? help;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                FactIcon(icon, meaning: title, size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ?trailing,
                if (help != null) HelpButton(title: title, text: help!),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

/// The black box at the top of a tab: a name, the number big, what it
/// counts, and a small chart or two figures under it.
class ReportNight extends StatelessWidget {
  const ReportNight({
    super.key,
    this.title,
    this.amount,
    this.trailing,
    this.note,
    this.help,
    this.helpKey,
    this.child,
  });

  final String? title;

  /// The big number; null when [child] carries the figures.
  final Widget? child;
  final num? amount;
  final Widget? trailing;

  /// A fact under the number ("from 12 records"), never an explanation.
  final String? note;

  /// What the number counts, behind the (?) (owner, 30 Dec 2026).
  final String? help;
  final Key? helpKey;

  @override
  Widget build(BuildContext context) {
    final a = amount;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      decoration: BoxDecoration(
        color: GreenWhite.night,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: const TextStyle(
                      color: GreenWhite.onNight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ?trailing,
                if (help != null)
                  HelpButton(
                    key: helpKey,
                    title: title!,
                    text: help!,
                    colour: GreenWhite.onNight,
                  ),
              ],
            ),
          if (a != null)
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                a < 0 ? '− ${rupees(-a)}' : rupees(a),
                style: const TextStyle(
                  color: GreenWhite.onNight,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
            ),
          if (note != null) ...[
            const SizedBox(height: 4),
            Text(
              note!,
              style: const TextStyle(
                color: GreenWhite.onNightMuted,
                fontSize: 13,
              ),
            ),
          ],
          if (child != null) ...[
            if (title != null) const SizedBox(height: 12),
            child!,
          ],
        ],
      ),
    );
  }
}

/// One figure inside the black box, on a lighter ground.
class NightFigure extends StatelessWidget {
  const NightFigure({
    super.key,
    required this.label,
    required this.amount,
    required this.dot,
  });

  final String label;
  final num amount;

  /// Its colour in the bar or chart it belongs to.
  final Color dot;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: GreenWhite.onNightMuted,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            rupees(amount),
            style: const TextStyle(
              color: GreenWhite.onNight,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Two [NightFigure]s side by side, one height.
class NightPair extends StatelessWidget {
  const NightPair(this.first, this.second, {super.key});

  final NightFigure first;
  final NightFigure second;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: first),
        const SizedBox(width: 10),
        Expanded(child: second),
      ],
    ),
  );
}

/// A row that opens the rest: its name, how many, an arrow.
class ReportOpenRow extends StatelessWidget {
  const ReportOpenRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
  });

  final IconData icon;
  final String label;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: GreenWhite.soft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: GreenWhite.edge),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: GreenWhite.greenInk),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: GreenWhite.greenInk,
                  ),
                ),
              ),
              if (count != null)
                Text(
                  '$count',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              const SizedBox(width: 4),
              const Icon(
                SolarIconsOutline.altArrowRight,
                size: 18,
                color: GreenWhite.greenInk,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A small ? that opens a sheet saying what a card or a number means.
class HelpButton extends StatelessWidget {
  const HelpButton({
    super.key,
    required this.title,
    required this.text,
    this.extra,
    this.colour,
  });

  final String title;
  final String text;

  /// A second paragraph, under the first.
  final String? extra;
  final Color? colour;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.helpTooltip,
    visualDensity: VisualDensity.compact,
    icon: Icon(
      SolarIconsOutline.questionCircle,
      size: 22,
      color: colour ?? AppTheme.textSecondary,
    ),
    onPressed: () =>
        showHelpSheet(context, title: title, text: text, extra: extra),
  );
}

/// The help sheet itself: the card's name, then what it means.
Future<void> showHelpSheet(
  BuildContext context, {
  required String title,
  required String text,
  String? extra,
}) => showInputSheet<void>(
  context: context,
  builder: (sheet) => InputSheet(
    title: Text(title),
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, style: Theme.of(sheet).textTheme.bodyLarge),
        if (extra != null) ...[
          const SizedBox(height: 12),
          Text(extra, style: Theme.of(sheet).textTheme.bodyLarge),
        ],
      ],
    ),
  ),
);

/// The takings, big, on the dark card; the other money figures as tiles.
class ReportHeadline extends StatelessWidget {
  const ReportHeadline({super.key, required this.report, this.days = const []});

  final ShopReport report;

  /// Each day's takings, for the small line under the amount.
  final List<DayTakings> days;

  static IconData _iconFor(String label) => switch (label) {
    'Takings' => SolarIconsOutline.billList,
    'Service revenue' => SolarIconsOutline.sledgehammer,
    'Second-hand margin' => SolarIconsOutline.smartphone,
    'Outstanding' => SolarIconsOutline.hourglass,
    'Kept on returns' => SolarIconsOutline.undoLeftRoundSquare,
    _ => Icons.currency_rupee,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final figures = report.figures;
    final lead = figures.first;
    final sofar = daysSoFar(days);
    final (leadTitle, _) = reportFigureText(context, lead.label, lead.note);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportNight(
          key: const Key('report-headline'),
          title: leadTitle,
          amount: lead.amount,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (lead.count > 0)
                Text(
                  l10n.fromRecords(lead.count),
                  style: const TextStyle(
                    color: GreenWhite.onNightMuted,
                    fontSize: 13,
                  ),
                ),
              IconButton(
                key: const Key('report-explain'),
                tooltip: l10n.reportWhatTheyMean,
                icon: const Icon(
                  SolarIconsOutline.questionCircle,
                  color: GreenWhite.onNight,
                ),
                onPressed: () => _explain(context, figures),
              ),
            ],
          ),
          child: sofar.length > 1 && sofar.any((d) => d.amount > 0)
              ? CustomPaint(
                  key: const Key('report-headline-line'),
                  size: const Size(double.infinity, 44),
                  painter: TrendPainter(
                    values: [for (final d in sofar) d.amount.toDouble()],
                    slots: sofar.length,
                    color: GreenWhite.green,
                    surface: GreenWhite.night,
                  ),
                )
              : null,
        ),
      ],
    );
  }

  static void _explain(BuildContext context, List<ReportFigure> figures) {
    showInputSheet<void>(
      context: context,
      builder: (sheet) => InputSheet(
        title: Text(sheet.l10n.reportWhatTheyMean),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final f in figures)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FactIcon(_iconFor(f.label), meaning: f.label, size: 30),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reportFigureText(sheet, f.label, f.note).$1,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(reportFigureText(sheet, f.label, f.note).$2),
                          // What Takings counts, so it is not taken for
                          // Home's sales or the money in (flow review 22).
                          if (f.label == 'Takings')
                            Text(
                              sheet.l10n.reportTakingsCounts,
                              key: const Key('report-takings-counts'),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The figures beside Takings: service revenue, second-hand margin, still
/// owed, kept on returns.
class ReportFigureTiles extends StatelessWidget {
  const ReportFigureTiles({super.key, required this.report});

  final ShopReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rest = report.figures.skip(1).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Boxes side by side are one height, however long the words.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, f) in rest.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(
                  child: _FigureTile(
                    figure: f,
                    icon: ReportHeadline._iconFor(f.label),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (report.handsetsSold > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4, right: 4),
            child: Row(
              children: [
                const Icon(
                  SolarIconsOutline.smartphone,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.reportPhonesSoldFor(
                      rupees(report.handsetRevenue),
                      rupees(report.handsetCost),
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FigureTile extends StatelessWidget {
  const _FigureTile({required this.figure, required this.icon});

  final ReportFigure figure;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (title, _) = reportFigureText(context, figure.label, figure.note);
    final bad =
        figure.amount < 0 ||
        (figure.label == 'Outstanding' && figure.amount > 0);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FactIcon(icon, meaning: title, size: 30),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                rupees(figure.amount),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: bad ? theme.colorScheme.error : null,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

/// The days up to today. A line down to zero for the days still to come would
/// read as no sales; a period that is all ahead is given back whole.
List<DayTakings> daysSoFar(List<DayTakings> days) {
  final now = DateTime.now();
  final past = days.where((d) => !d.day.isAfter(now)).toList();
  return past.isEmpty ? days : past;
}

/// Takings by day as a line; a long period by week. One tap names a day and
/// its amount above the chart; the best day is picked to start with.
class TakingsChart extends StatefulWidget {
  const TakingsChart({super.key, required this.days});

  final List<DayTakings> days;

  @override
  State<TakingsChart> createState() => _TakingsChartState();
}

class _TakingsChartState extends State<TakingsChart> {
  int? _picked;

  @override
  void didUpdateWidget(TakingsChart old) {
    super.didUpdateWidget(old);
    // Another period: the column picked was a day of the old one (B-4).
    final was = old.days;
    final now = widget.days;
    if (was.length != now.length ||
        (now.isNotEmpty && was.first.day != now.first.day)) {
      _picked = null;
    }
  }

  /// Days, or weeks once there are too many days for a column each.
  List<DayTakings> get _bars {
    final days = widget.days;
    if (days.length <= 45) return days;
    final weeks = <DayTakings>[];
    for (var i = 0; i < days.length; i += 7) {
      final chunk = days.skip(i).take(7);
      weeks.add(
        DayTakings(
          chunk.first.day,
          chunk.fold<num>(0, (t, d) => t + d.amount),
          chunk.fold<int>(0, (t, d) => t + d.bills),
        ),
      );
    }
    return weeks;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bars = _bars;
    final weekly = bars.length != widget.days.length;
    final top = bars.fold<num>(0, (m, d) => d.amount > m ? d.amount : m);
    if (top == 0) {
      return ReportCard(
        icon: SolarIconsOutline.chart,
        title: l10n.reportDayByDay,
        help: l10n.helpDayByDay,
        child: Text(l10n.reportNoSales),
      );
    }
    final best = bars.indexWhere((d) => d.amount == top);
    final picked = _picked ?? best;
    String label(DateTime d) => '${d.day}/${d.month}';
    String name(DayTakings d) =>
        weekly ? l10n.reportWeekOf(label(d.day)) : label(d.day);
    final drawn = daysSoFar(bars);
    final p = bars[picked];
    return ReportCard(
      icon: SolarIconsOutline.chart,
      title: l10n.reportDayByDay,
      help: l10n.helpDayByDay,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The column picked, said in words.
          Text(
            l10n.reportDayLine(
              name(p),
              rupees(p.amount),
              l10n.homeBillsCount(p.bills),
            ),
            key: const Key('report-day-picked'),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            picked == best
                ? l10n.reportBestDay(name(p), rupees(top))
                : l10n.reportTapDay,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 150,
            child: LayoutBuilder(
              builder: (context, box) {
                final slot = box.maxWidth / bars.length;
                return GestureDetector(
                  key: const Key('report-day-bars'),
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => setState(
                    // Only a day already drawn: a day still to come has
                    // nothing to say yet.
                    () => _picked = (d.localPosition.dx / slot).floor().clamp(
                      0,
                      drawn.length - 1,
                    ),
                  ),
                  child: CustomPaint(
                    size: Size(box.maxWidth, 150),
                    painter: TrendPainter(
                      values: [for (final d in drawn) d.amount.toDouble()],
                      slots: bars.length,
                      picked: picked,
                      axis: true,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          // First, middle and last dates under the columns.
          ChartDays([for (final d in bars) d.day]),
        ],
      ),
    );
  }
}

/// How customers paid: a ring split by method, each named with its amount
/// beside it; what is still owed and wallet credit after.
class HowPaidCard extends StatelessWidget {
  const HowPaidCard({super.key, required this.split});

  final PaymentSplit split;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final total = split.methods.fold<num>(0, (t, m) => t + m.collected);
    // The ring is drawn from the money that came in; a method that gave more
    // back than it took is said under the total, so the ring and the number
    // in its middle never seem to disagree.
    final givenBack = split.methods.fold<num>(
      0,
      (t, m) => m.collected < 0 ? t - m.collected : t,
    );
    final anyFinance = split.methods.any((m) => isFinanceMethod(m.method));
    return ReportCard(
      key: const Key('report-how-paid'),
      icon: SolarIconsOutline.banknote,
      title: l10n.reportHowPaid,
      help: anyFinance
          ? '${l10n.helpHowPaid}\n\n${l10n.reportFinanceNote}'
          : l10n.helpHowPaid,
      child: split.isEmpty
          ? Text(l10n.reportNoSales)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (total > 0) ...[
                      SizedBox.square(
                        key: const Key('report-paid-ring'),
                        dimension: 124,
                        child: CustomPaint(
                          painter: RingPainter([
                            for (final m in split.methods)
                              (m.collected, methodColour(m.method)),
                          ]),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                children: [
                                  Text(
                                    rupees(total),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    l10n.reportCollected,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  if (givenBack > 0)
                                    Text(
                                      '${l10n.givenBackLabel} '
                                      '${rupees(givenBack)}',
                                      key: const Key('report-ring-given-back'),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                    ],
                    Expanded(
                      child: Column(
                        children: [
                          for (final m in split.methods)
                            _LegendRow(
                              swatch: methodColour(m.method),
                              name: m.method,
                              detail: [
                                if (m.bills > 0) l10n.reportBillsCount(m.bills),
                                if (m.refunds > 0)
                                  l10n.reportRefundsCount(m.refunds),
                              ].join(', '),
                              under: true,
                              amount: rupees(m.collected),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (split.wallet > 0)
                  _LegendRow(
                    icon: SolarIconsOutline.wallet,
                    name: l10n.reportWalletUsed,
                    amount: rupees(split.wallet),
                  ),
                if (split.exchange > 0)
                  _LegendRow(
                    icon: SolarIconsOutline.smartphoneUpdate,
                    name: l10n.exchangeReport,
                    amount: rupees(split.exchange),
                  ),
                if (split.owed > 0)
                  _LegendRow(
                    icon: SolarIconsOutline.hourglass,
                    name: l10n.reportStillOwed,
                    amount: rupees(split.owed),
                    bad: true,
                  ),
              ],
            ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    this.swatch,
    this.icon,
    required this.name,
    this.detail,
    required this.amount,
    this.bad = false,
    this.under = false,
  });

  /// The detail on its own line, where the row is narrow.
  final bool under;

  final Color? swatch;
  final IconData? icon;
  final String name;
  final String? detail;
  final String amount;
  final bool bad;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: swatch != null
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: swatch,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  )
                : Icon(icon, size: 18, color: AppTheme.textSecondary),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: name,
                style: const TextStyle(fontWeight: FontWeight.w600),
                children: [
                  if (detail != null && detail!.isNotEmpty)
                    TextSpan(
                      text: under ? '\n$detail' : '  $detail',
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
          Text(
            amount,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: bad ? theme.colorScheme.error : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// The period's counts as icon tiles, three to a row.
class ActivityGrid extends StatelessWidget {
  const ActivityGrid({super.key, required this.report, required this.part});

  final ShopReport report;
  final ActivityPart part;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = switch (part) {
      ActivityPart.bills => <(IconData, String, int)>[
        (
          SolarIconsOutline.billList,
          l10n.billsCompleted,
          report.billsCompleted,
        ),
        (SolarIconsOutline.bill, l10n.billsCancelled, report.billsCancelled),
        (
          SolarIconsOutline.userPlus,
          l10n.customersAdded,
          report.customersAdded,
        ),
      ],
      ActivityPart.repairs => [
        (SolarIconsOutline.inboxIn, l10n.jobsTakenIn, report.jobsTakenIn),
        (SolarIconsOutline.inboxOut, l10n.jobsCompleted, report.jobsCompleted),
      ],
      ActivityPart.mobiles => [
        (
          SolarIconsOutline.cartPlus,
          l10n.handsetsBought,
          report.handsetsBought,
        ),
        (SolarIconsOutline.tagPrice, l10n.handsetsSold, report.handsetsSold),
      ],
    };
    return ReportCard(
      icon: SolarIconsOutline.graphNewUp,
      title: l10n.activity,
      help: l10n.helpActivity,
      child: LayoutBuilder(
        builder: (context, box) {
          const gap = 8.0;
          final w = ((box.maxWidth - gap) / 2).floorToDouble();
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final (icon, label, n) in items)
                SizedBox(
                  width: w,
                  child: _ActivityTile(icon: icon, label: label, value: n),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = value == 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
      decoration: BoxDecoration(
        color: GreenWhite.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: quiet ? AppTheme.border : theme.colorScheme.primary,
              ),
              const Spacer(),
              Text(
                '$value',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: quiet ? AppTheme.textSecondary : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.2),
          ),
        ],
      ),
    );
  }
}

/// Which counts an [ActivityGrid] shows: each on its own tab.
enum ActivityPart { bills, repairs, mobiles }

/// A name and amount on one line, a thin bar under it showing its share of
/// the largest: what sold best, what the money went on.
class RankedBars extends StatelessWidget {
  const RankedBars({super.key, required this.rows, this.color = chartIn});

  /// Green for what came in, black for what went out.
  final Color color;

  final List<RankedRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final top = rows.fold<num>(0, (m, r) => r.amount > m ? r.amount : m);
    return Column(
      children: [
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                if (r.icon != null) ...[
                  Icon(r.icon, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 10),
                ] else if (r.rank != null) ...[
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: r.rank == 1
                          ? GreenWhite.onGreen
                          : GreenWhite.surfaceMuted,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.fromBorderSide(
                        BorderSide(color: GreenWhite.edge),
                      ),
                    ),
                    child: Text(
                      '${r.rank}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: Forest.ink900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                text: r.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                                children: [
                                  if (r.detail != null)
                                    TextSpan(
                                      text: '  ${r.detail}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            rupees(r.amount),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ShareBar(
                        share: top <= 0 ? 0 : r.amount / top,
                        color: color,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class RankedRow {
  const RankedRow({
    required this.name,
    required this.amount,
    this.detail,
    this.icon,
    this.rank,
  });

  final String name;
  final num amount;
  final String? detail;
  final IconData? icon;
  final int? rank;
}

/// What the money out went on, one row each, from the cash book: phones
/// bought, suppliers, outside work, each kind of expense, refunds and change
/// given back. The Money out card and the top card's sheet both show these.
List<RankedRow> moneyOutRows(
  AppLocalizations l10n,
  CashBook book,
  ExpenseSummary spent,
) {
  final phones = book.outOf(CashSource.phonePurchase);
  final suppliers = book.outOf(CashSource.supplier);
  final outside = book.outOf(CashSource.outsideLabour);
  final refunds = book.outOf(CashSource.billRefund);
  final changeBack = book.outOf(CashSource.repair);
  return [
    if (phones > 0)
      RankedRow(
        name: l10n.reportPhonesBought,
        amount: phones,
        icon: SolarIconsOutline.smartphone,
      ),
    if (suppliers > 0)
      RankedRow(
        name: l10n.cashSourceSupplier,
        amount: suppliers,
        icon: SolarIconsOutline.delivery,
      ),
    if (outside > 0)
      RankedRow(
        name: l10n.cashSourceOutsideLabour,
        amount: outside,
        icon: SolarIconsOutline.handShake,
      ),
    for (final (kind, amount) in spent.byKind)
      RankedRow(
        name: expenseKindLabel(l10n, kind),
        amount: amount,
        icon: expenseKindIcon(kind),
      ),
    if (refunds > 0)
      RankedRow(
        name: l10n.cashSourceBillRefund,
        amount: refunds,
        icon: SolarIconsOutline.undoLeftRoundSquare,
      ),
    if (changeBack > 0)
      RankedRow(
        name: l10n.cashSourceRepairBack,
        amount: changeBack,
        icon: Icons.currency_rupee,
      ),
  ];
}

/// Money out by what it was for, then what is left: two tiles, the cash that
/// should be in the drawer the one to check at closing.
///
/// Every row and both tiles come from the cash book, so a payment to a
/// supplier, a refund or change given back lowers what is left, and the tiles
/// agree with the Money in & out card above.
class MoneyOutCard extends StatelessWidget {
  const MoneyOutCard({
    super.key,
    required this.spent,
    required this.book,
    this.owedToSellers = 0,
  });

  /// Expenses, by kind: the detail behind the book's expense rows.
  final ExpenseSummary spent;
  final CashBook book;

  /// Still owed to sellers right now, across every phone.
  final num owedToSellers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final out = book.moneyOut;
    return ReportCard(
      key: const Key('report-money-out'),
      icon: SolarIconsOutline.inboxOut,
      title: l10n.reportMoneyOut,
      help: l10n.helpMoneyOut,
      trailing: Text(
        rupees(out),
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (out == 0)
            Text(l10n.reportMoneyOutNone)
          else
            RankedBars(color: chartOut, rows: moneyOutRows(l10n, book, spent)),
          if (owedToSellers > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${l10n.reportOwedToSellers}: ${rupees(owedToSellers)}',
                key: const Key('report-owed-sellers'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 12),
          // What is left of everything is the black box above; this is the
          // cash part of it.
          _LeftTile(
            key: const Key('report-cash-left'),
            icon: SolarIconsOutline.bag4,
            label: l10n.reportCashLeft,
            help: l10n.reportCashLeftHint,
            amount: book.cashNet,
          ),
        ],
      ),
    );
  }
}

class _LeftTile extends StatelessWidget {
  const _LeftTile({
    super.key,
    required this.icon,
    required this.label,
    required this.amount,
    this.help,
  });

  final IconData icon;
  final String label;
  final String? help;
  final num amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final negative = amount < 0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GreenWhite.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const Spacer(),
              if (help != null) HelpButton(title: label, text: help!),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              rupees(amount),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: negative ? theme.colorScheme.error : Forest.ink900,
              ),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// PROFIT: what the shop made in the period, part by part, expenses taken
/// off (lib/domain/reports/profit.dart). Shown to those who see cost and
/// profit only.
class ProfitCard extends StatelessWidget {
  const ProfitCard({super.key, required this.profit, required this.today});

  final ProfitSummary profit;

  /// The period is today: titled "Today's profit".
  final bool today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    Widget row(String label, num amount, {Key? key, bool minus = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              ChartSwatch(minus || amount < 0 ? chartOut : chartIn),
              const SizedBox(width: 8),
              Expanded(child: Text(label)),
              Text(
                minus && amount != 0 ? '- ${rupees(amount)}' : rupees(amount),
                key: key,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        );
    final total = profit.total;
    final parts = <(String, num)>[
      (l10n.reportStepRepairs, profit.repairs),
      (l10n.reportStepPhones, profit.handsets),
      (l10n.reportStepProducts, profit.products.profit),
      // Kept on bills taken back: part of the total (R-120).
      if (profit.kept > 0) (l10n.figKept, profit.kept),
      (l10n.reportStepExpenses, -profit.expenses),
    ];
    return ReportCard(
      key: const Key('report-profit'),
      icon: SolarIconsOutline.graphUp,
      title: today ? l10n.reportProfitToday : l10n.reportProfitTitle,
      help: '${l10n.helpProfitCard}\n\n${l10n.reportProfitNote}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            rupees(total),
            key: const Key('report-profit-total'),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: total < 0 ? theme.colorScheme.error : null,
            ),
          ),
          const SizedBox(height: 8),
          if (parts.any((p) => p.$2 != 0)) ...[
            ProfitSteps(
              key: const Key('report-profit-steps'),
              parts: parts,
              totalLabel: l10n.reportStepProfit,
            ),
            const SizedBox(height: 10),
          ],
          row(
            l10n.reportProfitRepairs('${profit.jobs}'),
            profit.repairs,
            key: const Key('report-profit-repairs'),
          ),
          row(
            l10n.reportProfitPhones('${profit.handsetsSold}'),
            profit.handsets,
            key: const Key('report-profit-phones'),
          ),
          row(
            l10n.reportProfitProducts,
            profit.products.profit,
            key: const Key('report-profit-products'),
          ),
          if (profit.kept > 0)
            row(
              l10n.figKept,
              profit.kept,
              key: const Key('report-profit-kept'),
            ),
          row(
            l10n.reportProfitExpenses,
            profit.expenses,
            key: const Key('report-profit-expenses'),
            minus: true,
          ),

          if (profit.estimated)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.reportProfitEstimate,
                key: const Key('report-profit-estimate'),
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
