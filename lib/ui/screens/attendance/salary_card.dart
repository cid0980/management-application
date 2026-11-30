import '../../../l10n/value_labels.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/attendance/salary_repository.dart';
import '../../../data/expense_repository.dart';
import '../../../domain/attendance/attendance_rules.dart';
import '../../../domain/attendance/day_sheet.dart';
import '../../../domain/attendance/salary.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/expenses/expense.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../l10n/l10n.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/shop_ui.dart';

/// THE MONTH'S PAY, under a person's month sheet.
///
/// Owner: the rate, advances, bonus/deduction lines, the sum worked out live,
/// save, mark paid (money out as a "Salary" expense). Staff: their own month
/// as the owner saved it, read only.
class SalaryCard extends StatefulWidget {
  const SalaryCard({
    super.key,
    required this.uid,
    required this.name,
    required this.year,
    required this.month,
    required this.summary,
    required this.rules,
  });

  final String uid;
  final String name;
  final int year;
  final int month;
  final MonthSummary summary;
  final AttendanceRules rules;

  @override
  State<SalaryCard> createState() => _SalaryCardState();
}

class _SalaryCardState extends State<SalaryCard> {
  final _lines = <SalaryLine>[];
  String _linesFor = '';

  @override
  void initState() {
    super.initState();
    context.read<SalaryRepository>().load();
  }

  ExpenseActor _actor() {
    final a = context.read<AuthState>();
    return ExpenseActor(
      uid: a.user?.uid ?? '',
      isAdmin: a.isAdmin,
      name: a.user?.label ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SalaryRepository>();
    final isAdmin = context.watch<AuthState>().isAdmin;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final id = SalaryMonth.monthId(widget.uid, widget.year, widget.month);
    final saved = repo.months.where((m) => m.id == id).firstOrNull;
    // The owner's lines start from the saved month, once per month shown.
    if (_linesFor != id) {
      _linesFor = id;
      _lines
        ..clear()
        ..addAll(saved?.lines ?? const []);
    }
    final rate = repo.rates[widget.uid];
    final monthAdvances = repo.advances
        .where(
          (a) =>
              a.uid == widget.uid &&
              a.at.year == widget.year &&
              a.at.month == widget.month,
        )
        .toList();
    final live = rate == null
        ? null
        : calculateSalary(
            uid: widget.uid,
            year: widget.year,
            month: widget.month,
            rate: rate,
            rules: widget.rules,
            summary: widget.summary,
            advances: monthAdvances,
            lines: List.of(_lines),
          );
    // Paid is frozen; a draft (or nothing saved) shows the live sum.
    final shown = saved != null && saved.paid
        ? saved
        : (isAdmin ? live : saved);

    return Card(
      key: const Key('salary-card'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.salTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    rate == null
                        ? l10n.salNoRate
                        : l10n.salRateIs(
                            _basisName(context, rate.basis),
                            rupees(rate.rate),
                          ),
                  ),
                ),
                if (isAdmin)
                  TextButton(
                    key: const Key('salary-set-rate'),
                    onPressed: () => _setRate(repo, rate),
                    child: Text(rate == null ? l10n.salSetRate : l10n.change),
                  ),
              ],
            ),
            if (shown != null) ...[
              const Divider(),
              _row(l10n.salGross, shown.gross),
              if (shown.lateDeduction > 0)
                _row(l10n.salLate(shown.lateMarks), -shown.lateDeduction),
              if (shown.overtimePay > 0)
                _row(l10n.salOvertime, shown.overtimePay),
              if (shown.advances > 0) _row(l10n.salAdvances, -shown.advances),
              for (final l in shown.lines) _row(l.label, l.amount),
              const Divider(),
              _row(l10n.salNet, shown.net, bold: true),
              if (shown.net < 0)
                Text(
                  l10n.salNegative,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              if (widget.summary.openDays > 0 && !shown.paid)
                Text(
                  l10n.salOpenDays(widget.summary.openDays),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              if (shown.paid)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l10n.salPaidOn(
                      shown.paidAt == null ? '' : formatDay(shown.paidAt!),
                      shopValue(context, shown.method),
                    ),
                    key: const Key('salary-paid'),
                  ),
                ),
            ] else if (!isAdmin)
              Text(l10n.salNotYet),
            if (isAdmin) ...[
              const SizedBox(height: 10),
              for (final a in monthAdvances)
                Text(
                  '${l10n.salAdvance}: ${rupees(a.amount)} · '
                  '${shopValue(context, a.method)} · '
                  '${formatDay(a.at)}',
                ),
              if (saved?.paid != true) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      key: const Key('salary-advance'),
                      onPressed: rate == null ? null : () => _advance(repo),
                      icon: const Icon(Icons.payments_outlined),
                      label: Text(l10n.salGiveAdvance),
                    ),
                    TextButton.icon(
                      key: const Key('salary-line'),
                      onPressed: rate == null ? null : _addLine,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.salAddLine),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (live != null)
                  ActionTileRow(
                    tiles: [
                      ActionTile(
                        icon: Icons.save_outlined,
                        label: l10n.salSave,
                        onTap: () => repo.saveMonth(live),
                      ),
                      ActionTile(
                        icon: Icons.check_circle_outline,
                        label: l10n.salMarkPaid,
                        onTap: () => _markPaid(repo, live),
                      ),
                    ],
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(String label, num amount, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          amount < 0 ? '− ${rupees(-amount)}' : rupees(amount),
          style: TextStyle(fontWeight: bold ? FontWeight.w800 : null),
        ),
      ],
    ),
  );

  static String _basisName(BuildContext context, PayBasis b) => switch (b) {
    PayBasis.monthly => context.l10n.salMonthly,
    PayBasis.daily => context.l10n.salDaily,
    PayBasis.hourly => context.l10n.salHourly,
  };

  Future<void> _setRate(SalaryRepository repo, PayRate? current) async {
    var basis = current?.basis ?? PayBasis.monthly;
    final amount = TextEditingController(
      text: current == null ? '' : formatIndianNumber(current.rate),
    );
    String? err;
    final ok = await showInputSheet<bool>(
      context: context,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => InputSheet(
          title: Text(sheet.l10n.salSetRate),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChoiceRow<PayBasis>(
                key: const Key('salary-basis'),
                values: PayBasis.values,
                selected: basis,
                labelOf: (b) => _basisName(sheet, b),
                onPicked: (b) => set(() => basis = b),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('salary-rate'),
                controller: amount,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                decoration: InputDecoration(
                  label: FieldLabel(sheet.l10n.salRate, required: true),
                  prefixText: '₹ ',
                  errorText: err,
                ),
                onChanged: (_) => set(() => err = null),
              ),
            ],
          ),
          actions: [
            FilledButton(
              key: const Key('salary-rate-save'),
              onPressed: () {
                // Said, not refused in silence (sweep after report 2).
                if (asAmount(amount.text) <= 0) {
                  set(() => err = sheet.l10n.amountNeeded);
                  return;
                }
                Navigator.of(sheet).pop(true);
              },
              child: Text(sheet.l10n.save),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await repo.setRate(
      PayRate(
        uid: widget.uid,
        basis: basis,
        rate: asAmount(amount.text),
        from: DateTime.now(),
      ),
    );
  }

  Future<void> _advance(SalaryRepository repo) async {
    final amount = TextEditingController();
    String? err;
    var method = 'Cash';
    final expenses = context.read<ExpenseRepository>();
    final actor = _actor();
    final ok = await showInputSheet<bool>(
      context: context,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => InputSheet(
          title: Text(sheet.l10n.salGiveAdvance),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('advance-amount'),
                controller: amount,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                decoration: InputDecoration(
                  label: FieldLabel(sheet.l10n.amount, required: true),
                  prefixText: '₹ ',
                  errorText: err,
                ),
                onChanged: (_) => set(() => err = null),
              ),
              const SizedBox(height: 12),
              ChoiceRow<String>(
                values: kExpenseMethods,
                selected: method,
                labelOf: (m) => shopValue(context, m),
                onPicked: (m) => set(() => method = m),
              ),
            ],
          ),
          actions: [
            FilledButton(
              key: const Key('advance-save'),
              onPressed: () {
                // Said, not refused in silence (sweep after report 2).
                if (asAmount(amount.text) <= 0) {
                  set(() => err = sheet.l10n.amountNeeded);
                  return;
                }
                Navigator.of(sheet).pop(true);
              },
              child: Text(sheet.l10n.salGiveAdvance),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final now = DateTime.now();
    // Kept against the month shown (today if it is this month).
    final inMonth = now.year == widget.year && now.month == widget.month
        ? now
        : DateTime(widget.year, widget.month + 1, 0, 12);
    await repo.addAdvance(
      SalaryAdvance(
        id: '',
        uid: widget.uid,
        amount: asAmount(amount.text),
        at: inMonth,
        method: method,
        by: actor.uid,
      ),
      name: widget.name,
      expenses: expenses,
      actor: actor,
    );
  }

  Future<void> _addLine() async {
    final label = TextEditingController();
    final amount = TextEditingController();
    var plus = true;
    final ok = await showInputSheet<bool>(
      context: context,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => InputSheet(
          title: Text(sheet.l10n.salAddLine),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChoiceRow<bool>(
                values: const [true, false],
                selected: plus,
                labelOf: (p) =>
                    p ? sheet.l10n.salBonus : sheet.l10n.salDeduction,
                onPicked: (p) => set(() => plus = p),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('line-label'),
                controller: label,
                decoration: InputDecoration(
                  label: FieldLabel(sheet.l10n.salLineWhat, required: true),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('line-amount'),
                controller: amount,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                decoration: InputDecoration(
                  label: FieldLabel(sheet.l10n.amount, required: true),
                  prefixText: '₹ ',
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              key: const Key('line-save'),
              onPressed: () {
                if (label.text.trim().isEmpty || asAmount(amount.text) <= 0) {
                  return;
                }
                Navigator.of(sheet).pop(true);
              },
              child: Text(sheet.l10n.save),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final v = asAmount(amount.text);
    setState(() => _lines.add(SalaryLine(label.text.trim(), plus ? v : -v)));
  }

  Future<void> _markPaid(SalaryRepository repo, SalaryMonth month) async {
    var method = 'Cash';
    final expenses = context.read<ExpenseRepository>();
    final actor = _actor();
    final ok = await showInputSheet<bool>(
      context: context,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => InputSheet(
          title: Text(sheet.l10n.salPayTitle(rupees(month.net))),
          content: ChoiceRow<String>(
            values: kExpenseMethods,
            selected: method,
            labelOf: (m) => shopValue(context, m),
            onPicked: (m) => set(() => method = m),
          ),
          actions: [
            FilledButton(
              key: const Key('salary-pay-confirm'),
              onPressed: () => Navigator.of(sheet).pop(true),
              child: Text(sheet.l10n.salMarkPaid),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await repo.markPaid(
      month,
      method: method,
      name: widget.name,
      expenses: expenses,
      actor: actor,
    );
  }
}
