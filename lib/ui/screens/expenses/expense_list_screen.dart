import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/rise_in.dart';
import '../../../data/expense_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/common/search.dart';
import '../../../domain/expenses/expense.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/page_top.dart';
import '../../theme/green_white.dart';
import 'expense_form_sheet.dart';
import 'expense_labels.dart';
import '../../shell/shell_plus_scope.dart';
import '../../shell/plus_room.dart';

/// MONEY OUT — `/expenses`
///
/// Today's and this month's spending at the top, then every payment, a day
/// at a time with the day's total. A row opens it; the button adds one.
class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  String _query = SearchMemory.read('expenses');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repo = context.watch<ExpenseRepository>();

    if (repo.error != null) {
      return UnderPageTop(
        child: ErrorState(
          title: l10n.expensesCouldNotLoad,
          detail: repo.error!,
          onRetry: repo.load,
        ),
      );
    }
    final now = DateTime.now();
    final all = repo.expenses;
    final today = summarizeExpenses(all, DateRange.day(now));
    final month = summarizeExpenses(all, DateRange.month(now));

    // A day at a time, newest first. The search box narrows the rows; the
    // totals above stay the whole day's and month's.
    final shown = all.where(
      (e) => matchesQuery(_query, [
        e.note,
        expenseKindLabel(l10n, e.kind),
        expenseMethodLabel(l10n, e.method),
        e.paidByName,
        e.amount.toString(),
      ]),
    );
    final days = <DateTime, List<Expense>>{};
    for (final e in shown) {
      final d = DateTime(e.spentAt.year, e.spentAt.month, e.spentAt.day);
      (days[d] ??= []).add(e);
    }

    final searching = _query.trim().isNotEmpty;
    // One row for each payment, a heading over each day.
    final items = <Widget>[
      for (final entry in days.entries) ...[
        ListPartHead(
          isSameDay(entry.key, now) ? l10n.today : formatDay(entry.key),
          figure: rupees(entry.value.fold<num>(0, (s, e) => s + e.amount)),
        ),
        for (final (i, e) in entry.value.indexed)
          _ExpenseRow(expense: e, green: i.isOdd),
      ],
    ];

    return Scaffold(
      body: repo.loading && all.isEmpty
          ? UnderPageTop(child: LoadingWords(first: l10n.loadingExpenses))
          : all.isEmpty
          ? UnderPageTop(
              child: EmptyState(
                icon: SolarIconsOutline.banknote,
                title: l10n.expensesEmpty,
                detail: l10n.expensesEmptyDetail,
              ),
            )
          : FadeIn(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      key: const Key('expenses-totals'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PageTop(
                          line: [
                            '${l10n.today} ${rupees(today.total)}',
                            if (today.cash > 0)
                              l10n.expenseCashPart(rupees(today.cash)),
                            if (searching)
                              '${l10n.expenseThisMonth} ${rupees(month.total)}',
                          ].join(' · '),
                        ),
                        // While searching the month is on the short line, so the
                        // keyboard leaves room for what is found.
                        if (!searching) _MonthOut(month: month),
                      ],
                    ),
                  ),
                  PinnedHeaderSliver(
                    key: const ValueKey('expenses-search'),
                    child: NavySearchBlock(
                      fieldKey: const Key('expense-search'),
                      memoryKey: 'expenses',
                      hint: l10n.searchEverythingHint,
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  SliverPadding(
                    key: const ValueKey('expenses-list'),
                    padding: PlusRoom.under(
                      context,
                      const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    ),
                    sliver: days.isEmpty
                        ? SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                l10n.noMatchFor(_query),
                                key: const Key('expense-no-match'),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : SliverList.builder(
                            itemCount: items.length,
                            itemBuilder: (_, i) => rise(items[i]),
                          ),
                  ),
                ],
              ),
            ),
      // In the frame the + above the bar is this page's Add (ShellPlusScope).
      floatingActionButton: ShellPlusScope.covers(context)
          ? null
          : FloatingActionButton.extended(
              key: const Key('expenses-new'),
              heroTag: 'expense-new',
              onPressed: () => openExpenseSheet(context),
              icon: const Icon(SolarIconsOutline.addCircle),
              label: Text(l10n.expenseNew),
            ),
    );
  }
}

/// What went out this month, and on what: a bar and its biggest kinds.
class _MonthOut extends StatelessWidget {
  const _MonthOut({required this.month});

  final ExpenseSummary month;

  static const _colors = [
    GreenWhite.green,
    GreenWhite.night,
    GreenWhite.greenInk,
    GreenWhite.nightGreen,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // At most four: the three biggest, and everything else as Other.
    final kinds = [...month.byKind];
    if (kinds.length > _colors.length) {
      final top = kinds.where((k) => k.$1 != 'Other').take(3).toList();
      final rest = kinds
          .where((k) => !top.contains(k))
          .fold<num>(0, (t, k) => t + k.$2);
      kinds
        ..clear()
        ..addAll(top)
        ..add(('Other', rest));
    }
    Widget key(int i) => Row(
      key: Key('expense-share-${kinds[i].$1}'),
      children: [
        BarKey(_colors[i]),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            expenseKindLabel(l10n, kinds[i].$1),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13.5, color: GreenWhite.ink),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          rupees(kinds[i].$2),
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: GreenWhite.ink,
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.expenseThisMonth, style: kRowSmall),
          BigFigure(rupees(month.total)),
          if (kinds.isNotEmpty) ...[
            const SizedBox(height: 10),
            SplitBar([
              for (final (i, k) in kinds.indexed) (k.$2, _colors[i]),
            ], height: 14),
            const SizedBox(height: 10),
            for (var i = 0; i < kinds.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  children: [
                    Expanded(child: key(i)),
                    const SizedBox(width: 20),
                    Expanded(
                      child: i + 1 < kinds.length
                          ? key(i + 1)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.expense, required this.green});

  final Expense expense;
  final bool green;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final e = expense;
    final note = e.note.trim();
    return DecoratedBox(
      decoration: kRowLine,
      child: ListTile(
        key: Key('expense-${e.id}'),
        contentPadding: EdgeInsets.zero,
        minTileHeight: 62,
        horizontalTitleGap: 12,
        leading: LetterDot('', icon: expenseKindIcon(e.kind), green: green),
        title: Text(
          note.isEmpty ? expenseKindLabel(l10n, e.kind) : note,
          style: kRowName,
        ),
        subtitle: Text(
          [
            if (note.isNotEmpty) expenseKindLabel(l10n, e.kind),
            expenseMethodLabel(l10n, e.method),
            if (e.paidByName.isNotEmpty) e.paidByName,
          ].join(' · '),
          style: kRowSmall,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              rupees(e.amount),
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: GreenWhite.ink,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              SolarIconsOutline.altArrowRight,
              size: 18,
              color: GreenWhite.inkMuted,
            ),
          ],
        ),
        onTap: () => openExpenseSheet(context, editing: e),
      ),
    );
  }
}
