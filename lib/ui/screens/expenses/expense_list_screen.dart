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
import '../../widgets/total_box.dart';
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
    final theme = Theme.of(context);

    if (repo.error != null) {
      return ErrorState(
        title: l10n.expensesCouldNotLoad,
        detail: repo.error!,
        onRetry: repo.load,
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

    return Scaffold(
      body: repo.loading && all.isEmpty
          ? LoadingWords(first: l10n.loadingExpenses)
          : all.isEmpty
          ? EmptyState(
              icon: SolarIconsOutline.banknote,
              title: l10n.expensesEmpty,
              detail: l10n.expensesEmptyDetail,
            )
          : Column(
              children: [
                NavySearchBlock(
                  fieldKey: const Key('expense-search'),
                  memoryKey: 'expenses',
                  hint: l10n.searchEverythingHint,
                  onChanged: (v) => setState(() => _query = v),
                ),
                Expanded(
                  child: FadeIn(
                    child: ListView(
                      padding: PlusRoom.under(context, const EdgeInsets.fromLTRB(16, 4, 16, 96)),
                      children: riseEach([
                        TotalBox(
                          key: const Key('expenses-totals'),
                          parts: [
                            TotalPart(
                              l10n.today,
                              value: rupees(today.total),
                              note: today.cash > 0
                                  ? l10n.expenseCashPart(rupees(today.cash))
                                  : '',
                            ),
                            TotalPart(
                              l10n.expenseThisMonth,
                              value: rupees(month.total),
                            ),
                          ],
                        ),
                        if (days.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              l10n.noMatchFor(_query),
                              key: const Key('expense-no-match'),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        for (final entry in days.entries) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    isSameDay(entry.key, now)
                                        ? l10n.today
                                        : formatDay(entry.key),
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                Text(
                                  rupees(
                                    entry.value.fold<num>(
                                      0,
                                      (s, e) => s + e.amount,
                                    ),
                                  ),
                                  style: theme.textTheme.titleSmall,
                                ),
                              ],
                            ),
                          ),
                          // The whole day is one card, a row for each payment.
                          LinedCard(
                            children: [
                              for (final (i, e) in entry.value.indexed) ...[
                                if (i > 0) LinedCard.line,
                                ListTile(
                                  key: Key('expense-${e.id}'),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  leading: SoftIcon(expenseKindIcon(e.kind)),
                                  title: Text(
                                    e.note.trim().isEmpty
                                        ? expenseKindLabel(l10n, e.kind)
                                        : e.note.trim(),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    [
                                      if (e.note.trim().isNotEmpty)
                                        expenseKindLabel(l10n, e.kind),
                                      expenseMethodLabel(l10n, e.method),
                                      if (e.paidByName.isNotEmpty) e.paidByName,
                                    ].join(' · '),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        rupees(e.amount),
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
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
                                  onTap: () =>
                                      openExpenseSheet(context, editing: e),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ]),
                    ),
                  ),
                ),
              ],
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
