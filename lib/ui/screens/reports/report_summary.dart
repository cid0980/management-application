import 'package:solar_icons/solar_icons.dart';

import '../../widgets/field_help.dart' show HelpTitle;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/nav.dart';
import '../../../domain/common/money.dart';
import '../../../domain/expenses/expense.dart';
import '../../../domain/reports/cash_book.dart';
import '../../../domain/reports/position.dart';
import '../../../domain/reports/profit.dart';
import '../../../domain/sales/payment_methods.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/value_labels.dart';
import '../../theme/app_theme.dart';
import '../../theme/green_white.dart';
import '../../widgets/input_sheet.dart';
import 'cash_book_cards.dart';
import 'report_parts.dart';
import '../../widgets/page_buttons.dart';

/// THE REPORTS PAGE'S SUMMARY: THE SHOP AT A GLANCE
///
/// Three numbers for the dates picked (money customers paid, money paid out,
/// profit) and what customers owe right now, each with a plain name and one
/// line saying what it is. A tap on a number opens where it comes from, with
/// how it is worked out and an example. The rest is on the other tabs.
///
/// **Nothing is worked out here.** Every figure is read off the same cash
/// book, money position and profit summary the cards below draw, so the top
/// card and the cards always say the same number.
class ReportSummaryCard extends StatelessWidget {
  const ReportSummaryCard({
    super.key,
    required this.book,
    required this.position,
    required this.spent,
    this.profit,
    this.phones = const [],
    this.today = false,
  });

  final CashBook book;
  final MoneyPosition position;
  final ExpenseSummary spent;

  /// Null for someone who does not see cost and profit: the card shows
  /// the money left instead.
  final ProfitSummary? profit;

  /// The phones behind the profit's second-hand part.
  final List<PhoneProfitLine> phones;

  /// The dates are today: the sentences say "today".
  final bool today;

  static const _inInk = Color(0xFF1F7A4C);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final p = profit;
    return Card(
      key: const Key('report-summary'),
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SummaryRow(
              id: 'summary-money-in',
              icon: SolarIconsOutline.inboxIn,
              label: l10n.summaryMoneyIn,
              note: l10n.summaryMoneyInNote,
              amount: book.moneyIn,
              colour: _inInk,
              onTap: () => _moneyInSheet(context),
            ),
            _SummaryRow(
              id: 'summary-money-out',
              icon: SolarIconsOutline.inboxOut,
              label: l10n.summaryMoneyOut,
              note: l10n.summaryMoneyOutNote,
              amount: book.moneyOut,
              colour: theme.colorScheme.error,
              onTap: () => _moneyOutSheet(context),
            ),
            const SizedBox(height: 4),
            if (p != null)
              _SummaryRow(
                id: 'summary-profit',
                icon: SolarIconsOutline.graphUp,
                label: l10n.summaryProfit,
                note: l10n.summaryProfitNote,
                amount: p.total,
                colour: p.total < 0 ? GreenWhite.lossInk : GreenWhite.greenInk,
                big: true,
                onTap: () => _profitSheet(context, p),
              )
            else
              _SummaryRow(
                id: 'summary-left',
                icon: SolarIconsOutline.wallet,
                label: l10n.summaryLeft,
                note: l10n.summaryLeftNote,
                amount: book.net,
                colour: book.net < 0 ? GreenWhite.lossInk : GreenWhite.greenInk,
                big: true,
                onTap: () => _moneyInSheet(context),
              ),
            const Divider(height: 20),
            _SummaryRow(
              id: 'summary-customers-owe',
              icon: SolarIconsOutline.hourglass,
              label: l10n.notSettledOwedToYou,
              note: l10n.summaryCustomersOweNote,
              amount: position.customersOwe.amount,
              colour: position.customersOwe.amount > 0
                  ? GreenWhite.waitInk
                  : null,
              onTap: () => showCustomersOwe(context, position),
            ),
          ],
        ),
      ),
    );
  }

  /// Money in: by how it was paid, then by what it was for, then how it is
  /// worked out.
  void _moneyInSheet(BuildContext context) {
    final l10n = context.l10n;
    final methods = [
      for (final m in book.byMethod)
        if (m.moneyIn > 0) m,
    ];
    final anyFinance = methods.any((m) => isFinanceMethod(m.method));
    final sources = [
      for (final s in CashSource.values)
        if (book.inOf(s) > 0) s,
    ];
    _sheet(
      context,
      key: const Key('sheet-money-in'),
      title: l10n.summaryMoneyIn,
      total: book.moneyIn,
      children: (sheet) => [
        if (methods.isNotEmpty) ...[
          _Heading(
            l10n.summaryByHowPaid,
            help: anyFinance ? l10n.cashBookFinanceHint : null,
          ),
          for (final m in methods)
            _Line(
              key: Key('in-method-${m.method}'),
              swatch: methodColour(m.method),
              label: shopValue(sheet, m.method),
              amount: m.moneyIn,
            ),

          const SizedBox(height: 14),
        ],
        if (sources.isNotEmpty) ...[
          _Heading(l10n.summaryByWhat),
          for (final s in sources)
            _Line(
              key: Key('in-source-${s.name}'),
              label: cashSourceLabel(
                l10n,
                book.entries.firstWhere((e) => e.source == s && e.isIn),
              ),
              amount: book.inOf(s),
            ),
          const SizedBox(height: 14),
        ],
        _Line(
          key: const Key('in-net'),
          label: l10n.summaryInMinusOut,
          amount: book.net,
          bold: true,
        ),
        _Line(
          key: const Key('in-cash-left'),
          label: l10n.reportCashLeft,
          amount: book.cashNet,
        ),
        _How(l10n.summaryMoneyInHow),
        if (!book.isEmpty) _EntriesButton(book: book),
      ],
    );
  }

  /// Money out: by what it went on (the Money out card's rows), by how it
  /// was paid, then how it is worked out.
  void _moneyOutSheet(BuildContext context) {
    final l10n = context.l10n;
    final rows = moneyOutRows(l10n, book, spent);
    final methods = [
      for (final m in book.byMethod)
        if (m.moneyOut > 0) m,
    ];
    _sheet(
      context,
      key: const Key('sheet-money-out'),
      title: l10n.summaryMoneyOut,
      total: book.moneyOut,
      children: (sheet) => [
        if (rows.isNotEmpty) ...[
          _Heading(l10n.summaryByWhat),
          RankedBars(rows: rows),
          const SizedBox(height: 14),
        ],
        if (methods.isNotEmpty) ...[
          _Heading(l10n.summaryByHowPaid),
          for (final m in methods)
            _Line(
              key: Key('out-method-${m.method}'),
              swatch: methodColour(m.method),
              label: shopValue(sheet, m.method),
              amount: m.moneyOut,
            ),
          const SizedBox(height: 14),
        ],
        _Line(label: l10n.summaryInMinusOut, amount: book.net, bold: true),
        _How(l10n.summaryMoneyOutHow),
        if (!book.isEmpty) _EntriesButton(book: book),
      ],
    );
  }

  /// Profit, part by part as on the profit card, then each phone sold.
  void _profitSheet(BuildContext context, ProfitSummary p) {
    final l10n = context.l10n;
    _sheet(
      context,
      key: const Key('sheet-profit'),
      title: l10n.summaryProfit,
      total: p.total,
      negativeIsBad: true,
      children: (sheet) => [
        _Line(
          key: const Key('profit-repairs'),
          label: l10n.reportProfitRepairs('${p.jobs}'),
          amount: p.repairs,
        ),
        _Line(
          key: const Key('profit-phones'),
          label: l10n.reportProfitPhones('${p.handsetsSold}'),
          amount: p.handsets,
        ),
        _Line(
          key: const Key('profit-products'),
          label: l10n.reportProfitProducts,
          amount: p.products.profit,
        ),
        if (p.kept > 0)
          _Line(
            key: const Key('profit-kept'),
            label: l10n.figKept,
            amount: p.kept,
          ),
        _Line(
          key: const Key('profit-expenses'),
          label: l10n.reportProfitExpenses,
          amount: p.expenses,
          minus: true,
        ),
        const Divider(height: 16),
        _Line(
          key: const Key('profit-total'),
          label: l10n.summaryProfit,
          amount: p.total,
          bold: true,
        ),
        if (p.estimated) _Small(l10n.reportProfitEstimate),
        const SizedBox(height: 16),
        _Heading(l10n.summaryEachPhone),
        if (phones.isEmpty)
          _Small(l10n.summaryNoPhones)
        else
          for (final ph in phones)
            PhoneLine(key: Key('profit-phone-${ph.id}'), line: ph),
        _How(l10n.summaryProfitHow, extra: l10n.summaryProfitWhy),
      ],
    );
  }
}

/// What customers owe, what the shop owes sellers and suppliers: opened from
/// the Summary and the Owed tab.
void showCustomersOwe(BuildContext context, MoneyPosition position) =>
    _oweSheet(
      context,
      title: context.l10n.notSettledOwedToYou,
      line: position.customersOwe,
      how: context.l10n.summaryCustomersOweHow,
      route: '/due-payments',
    );

void showSellersOwed(BuildContext context, MoneyPosition position) => _oweSheet(
  context,
  title: context.l10n.notSettledSellers,
  line: position.owedToSellers,
  how: context.l10n.summarySellersHow,
  route: '/owed-to-sellers',
);

void showSuppliersOwed(BuildContext context, MoneyPosition position) =>
    _oweSheet(
      context,
      title: context.l10n.notSettledSuppliers,
      line: position.owedToSuppliers,
      how: context.l10n.summarySuppliersHow,
      route: '/suppliers',
    );

/// Owed right now: the amount, how many records, how it is worked out,
/// and the page that lists them.
void _oweSheet(
  BuildContext context, {
  required String title,
  required PositionLine line,
  required String how,
  required String route,
}) {
  final l10n = context.l10n;
  _sheet(
    context,
    key: Key('sheet-owe-$route'),
    title: title,
    total: line.amount,
    children: (sheet) => [
      if (line.count > 0) _Small(l10n.notSettledRecords(line.count)),
      _How(how),
      if (GoRouter.maybeOf(context) != null) ...[
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: Key('open-list-$route'),
          icon: const Icon(SolarIconsOutline.list),
          label: Text(l10n.summaryOpenList),
          onPressed: () {
            Navigator.of(sheet).pop();
            openPage(context, route);
          },
        ),
      ],
    ],
  );
}

/// One bottom sheet for every number: its name, the number big, then
/// what is behind it.
void _sheet(
  BuildContext context, {
  required Key key,
  required String title,
  required num total,
  required List<Widget> Function(BuildContext sheet) children,
  bool negativeIsBad = false,
}) {
  showInputSheet<void>(
    context: context,
    builder: (sheet) => InputSheet(
      key: key,
      title: Text(title),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rupees(total),
            key: const Key('sheet-total'),
            style: Theme.of(sheet).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: negativeIsBad && total < 0 ? GreenWhite.lossInk : null,
            ),
          ),
          const SizedBox(height: 12),
          ...children(sheet),
        ],
      ),
    ),
  );
}

/// A row of the top card: an icon, the plain name with its one-line note,
/// the amount, and an arrow saying a tap opens more.
class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.id,
    required this.icon,
    required this.label,
    required this.note,
    required this.amount,
    required this.onTap,
    this.colour,
    this.big = false,
  });

  /// Names the row and its amount for tests: `<id>` and `<id>-amount`.
  final String id;
  final IconData icon;
  final String label;
  final String note;
  final num amount;
  final VoidCallback onTap;
  final Color? colour;

  /// The main figure: larger, on a soft green band.
  final bool big;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = colour ?? GreenWhite.ink;
    final row = Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: big ? GreenWhite.surface : GreenWhite.surfaceMuted,
            borderRadius: BorderRadius.circular(10),
            border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
          ),
          child: Icon(icon, size: 20, color: colour ?? GreenWhite.inkMuted),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                note,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 118),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              rupees(amount),
              key: Key('$id-amount'),
              style: TextStyle(
                fontSize: big ? 24 : 18,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
          ),
        ),
        const Icon(
          SolarIconsOutline.altArrowRight,
          size: 18,
          color: AppTheme.textSecondary,
        ),
      ],
    );
    return Padding(
      key: Key(id),
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: big ? GreenWhite.soft : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: big
              ? const BorderSide(color: GreenWhite.edge)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: big ? 10 : 4,
              vertical: big ? 12 : 8,
            ),
            child: row,
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.help});

  final String text;

  /// Longer words, behind an (i) after the heading.
  final String? help;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall
        ?.copyWith(fontWeight: FontWeight.w700);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: help == null
          ? Text(text, style: style)
          : HelpTitle(
              text: text,
              help: help!,
              style: style,
              size: 20,
              beside: true,
            ),
    );
  }
}

class _Small extends StatelessWidget {
  const _Small(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: AppTheme.textSecondary),
    ),
  );
}

/// A name and an amount on one line, in a sheet.
class _Line extends StatelessWidget {
  const _Line({
    super.key,
    required this.label,
    required this.amount,
    this.swatch,
    this.minus = false,
    this.bold = false,
  });

  final String label;
  final num amount;
  final Color? swatch;

  /// Taken off: shown with a minus in front.
  final bool minus;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final weight = bold ? FontWeight.w800 : FontWeight.w600;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          if (swatch != null) ...[
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: swatch,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(label, style: TextStyle(fontWeight: weight)),
          ),
          const SizedBox(width: 8),
          Text(
            minus && amount != 0 ? '- ${rupees(amount)}' : rupees(amount),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: amount < 0 ? GreenWhite.lossInk : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// One phone sold: its name, what it sold for and cost, and what it made.
class PhoneLine extends StatelessWidget {
  const PhoneLine({super.key, required this.line});

  final PhoneProfitLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  l10n.summaryPhoneLine(
                    rupees(line.soldFor),
                    rupees(line.cost),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            rupees(line.profit),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: line.profit < 0 ? GreenWhite.lossInk : GreenWhite.greenInk,
            ),
          ),
        ],
      ),
    );
  }
}

/// "How it is worked out", on a soft panel.
class _How extends StatelessWidget {
  const _How(this.text, {this.extra});

  final String text;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: GreenWhite.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                SolarIconsOutline.questionCircle,
                size: 18,
                color: GreenWhite.greenInk,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.summaryHowWorked,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(text),
          if (extra != null) ...[const SizedBox(height: 8), Text(extra!)],
        ],
      ),
    );
  }
}

/// Every entry behind the number, on the cash book's own list.
class _EntriesButton extends StatelessWidget {
  const _EntriesButton({required this.book});

  final CashBook book;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: OutlinedButton.icon(
      icon: const Icon(SolarIconsOutline.list),
      label: Text(context.l10n.cashBookEveryEntry),
      onPressed: () => showCashEntries(context, book),
    ),
  );
}

/// What most of the profit came from, in the page's words, by the one rule
/// the assistant uses too ([profitMostly], R-122): the biggest part when it
/// made more than half of what made money, and inside phones the one phone
/// that made more than half of them. Null when nothing did, or there is no
/// profit.
({String thing, String? phoneId})? mostlyFrom(
  ProfitSummary p,
  List<PhoneProfitLine> phones, {
  required String repairs,
  required String secondHand,
  required String products,
}) {
  final m = profitMostly(p, phones);
  if (m == null) return null;
  final phone = m.phone;
  if (phone != null) return (thing: phone.title, phoneId: phone.id);
  return switch (m.part) {
    ProfitPart.repairs => (thing: repairs, phoneId: null),
    ProfitPart.phones => (thing: secondHand, phoneId: null),
    ProfitPart.products => (thing: products, phoneId: null),
  };
}

/// The shop in a few sentences, last on the Summary tab.
class ReportTalkCard extends StatelessWidget {
  const ReportTalkCard({super.key, required this.summary});

  /// The card whose numbers it says.
  final ReportSummaryCard summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = summary.profit;
    return ReportCard(
      icon: SolarIconsOutline.shop,
      title: l10n.summaryTitle,
      help: '${l10n.summaryHelp}\n\n${l10n.summaryTapHint}',
      child: _TalkLines(
        book: summary.book,
        position: summary.position,
        profit: p,
        phones: summary.phones,
        today: summary.today,
        onProfit: p == null ? null : () => summary._profitSheet(context, p),
      ),
    );
  }
}

/// The top card talking: a few short sentences made from the same numbers
/// by fixed rules, so they are always exact. "You made ₹5,000 profit today.
/// Most of it came from Samsung Galaxy A14." A phone named is a tap from
/// its page.
class _TalkLines extends StatelessWidget {
  const _TalkLines({
    required this.book,
    required this.position,
    required this.profit,
    required this.phones,
    required this.today,
    this.onProfit,
  });

  final CashBook book;
  final MoneyPosition position;
  final ProfitSummary? profit;
  final List<PhoneProfitLine> phones;
  final bool today;
  final VoidCallback? onProfit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(height: 1.35);
    final p = profit;
    final lines = <Widget>[];
    void say(String key, String text) =>
        lines.add(Text(text, key: Key(key), style: style));
    if (p != null) {
      final nothing =
          p.total == 0 &&
          p.jobs == 0 &&
          p.handsetsSold == 0 &&
          p.products.lines == 0 &&
          p.kept == 0;
      if (nothing) {
        say(
          'talk-profit',
          today ? l10n.talkNothingToday : l10n.talkNothingRange,
        );
      } else if (p.total < 0) {
        final loss = rupees(-p.total);
        say(
          'talk-profit',
          today ? l10n.talkLossToday(loss) : l10n.talkLossRange(loss),
        );
      } else {
        final made = rupees(p.total);
        say(
          'talk-profit',
          today ? l10n.talkProfitToday(made) : l10n.talkProfitRange(made),
        );
      }
      final from = mostlyFrom(
        p,
        phones,
        repairs: l10n.talkThingRepairs,
        secondHand: l10n.talkThingPhones,
        products: l10n.talkThingProducts,
      );
      if (from != null) {
        final phoneId = from.phoneId;
        final canOpen = phoneId != null && GoRouter.maybeOf(context) != null;
        lines.add(
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: TapPill(
                key: const Key('talk-mostly'),
                onTap: canOpen
                    ? () => openPage(context, '/inventory/second-hand/$phoneId')
                    : onProfit,
                label: l10n.talkMostlyFrom(from.thing),
              ),
            ),
          ),
        );
      }
    }
    say(
      'talk-money',
      l10n.talkMoney(rupees(book.moneyIn), rupees(book.moneyOut)),
    );
    if (position.customersOwe.amount > 0) {
      say(
        'talk-owe',
        l10n.talkCustomersOwe(rupees(position.customersOwe.amount)),
      );
    }
    if (position.owedToSellers.amount > 0) {
      say(
        'talk-sellers',
        l10n.talkSellersOwed(rupees(position.owedToSellers.amount)),
      );
    }
    return Container(
      key: const Key('report-talk'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GreenWhite.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, l) in lines.indexed) ...[
            if (i > 0) const SizedBox(height: 4),
            l,
          ],
        ],
      ),
    );
  }
}
