import 'package:solar_icons/solar_icons.dart';

import '../../../l10n/app_localizations.dart';
import '../../../domain/printing/print_look.dart';
import '../../../l10n/value_labels.dart';

import 'package:flutter/material.dart';

import '../../../l10n/rule_messages.dart';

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
import '../../../data/printing/documents.dart';
import '../../printing/print_sheet.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/shop_ui.dart';
import '../../theme/app_theme.dart';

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
    // Pay that could not be read is said, not shown as "no pay set yet": the
    // owner could set a second rate over the real one (backend hunt, after
    // fix prompt 113).
    if (repo.error != null) {
      return Card(
        key: const Key('salary-error'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.payCouldNotLoad, style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                ruleTextIn(
                  Localizations.localeOf(context).languageCode,
                  repo.error!,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const Key('salary-error-retry'),
                  onPressed: repo.reload,
                  icon: const Icon(SolarIconsOutline.refresh),
                  label: Text(l10n.tryAgain),
                ),
              ),
            ],
          ),
        ),
      );
    }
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
    // A month wholly before the person joined or after they left has no
    // pay (fix prompt 113, A1). One already closed still shows what it was.
    final outside = widget.summary.noPay && saved?.paid != true;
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
            // Which month, so another month is never read as this one
            // (fix prompt 108, A7).
            Text(
              l10n.salTitleFor(_monthName(widget.year, widget.month)),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    // A closed month shows the pay it was closed with, not
                    // the rate set since (A5.5).
                    saved != null && saved.paid
                        ? l10n.salRateIs(
                            _basisName(context, saved.basis),
                            rupees(saved.rate),
                          )
                        : rate == null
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
            if (outside)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _outsideText(l10n),
                  key: const Key('salary-outside'),
                  style: theme.textTheme.bodyMedium,
                ),
              )
            else if (shown != null) ...[
              const Divider(),
              // Named by how this person is paid, so a monthly salary on day 1
              // is not read as "days worked" (owner decision, build 113).
              _row(switch (shown.basis) {
                PayBasis.monthly =>
                  widget.summary.absent > 0 || widget.summary.halfDays > 0
                      ? l10n.salGrossMonthlyLess
                      : l10n.salGrossMonthly,
                PayBasis.daily => l10n.salGrossDaily,
                PayBasis.hourly => l10n.salGrossHourly,
              }, shown.gross),
              // The days that are nobody's pay: before they joined, after
              // they left (shown as days, not as "Absent").
              if (widget.summary.daysBefore > 0)
                _noteRow(l10n.salBeforeJoining(widget.summary.daysBefore)),
              if (widget.summary.daysAfter > 0)
                _noteRow(l10n.salAfterLeaving(widget.summary.daysAfter)),
              if (shown.lateDeduction > 0)
                _row(l10n.salLate(shown.lateMarks), -shown.lateDeduction),
              if (shown.overtimePay > 0)
                _row(l10n.salOvertime, shown.overtimePay),
              if (shown.advances > 0) _row(l10n.salAdvances, -shown.advances),
              // Carried from a month that ended owing: its own line, not an
              // advance (A5.3).
              if (shown.carriedIn > 0)
                _row(l10n.salCarriedLine, -shown.carriedIn),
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
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const Key('salary-print'),
                  onPressed: () => showPrintSheet(
                    context,
                    paper: PrintDoc.payslip,
                    title: l10n.salPrintSlip,
                    fileName:
                        'payslip-${widget.name}-${widget.year}-${widget.month}',
                    build: (shop, _) => buildPayslipsPdf(
                      shop: shop,
                      slips: [Payslip(name: widget.name, month: shown)],
                    ),
                  ),
                  icon: const Icon(SolarIconsOutline.printer),
                  label: Text(l10n.salPrintSlip),
                ),
              ),
              if (shown.paid)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    shown.method == kCarried
                        ? l10n.salCarriedOn(
                            shown.paidAt == null
                                ? ''
                                : formatDay(shown.paidAt!),
                            rupees(-shown.net),
                          )
                        : l10n.salPaidOn(
                            shown.paidAt == null
                                ? ''
                                : formatDay(shown.paidAt!),
                            shopValue(context, shown.method),
                          ),
                    key: const Key('salary-paid'),
                  ),
                ),
              // A paid month can be opened again; what closing it wrote
              // goes with it (A4).
              if (shown.paid && isAdmin && saved != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const Key('salary-reopen'),
                    onPressed: () => _reopen(repo, saved),
                    icon: const Icon(SolarIconsOutline.lockUnlocked),
                    label: Text(l10n.salReopen),
                  ),
                ),
            ] else if (!isAdmin)
              Text(l10n.salNotYet),
            if (isAdmin && !outside) ...[
              const SizedBox(height: 10),
              // Each advance can be taken back here, with its expense
              // (one payment, two views — A2).
              for (final a in monthAdvances)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        a.carried
                            ? '${l10n.salCarriedLine}: ${rupees(a.amount)}'
                            : '${l10n.salAdvance}: ${rupees(a.amount)} · '
                                  '${shopValue(context, a.method)} · '
                                  '${formatDay(a.at)}',
                      ),
                    ),
                    if (saved?.paid != true && !a.carried)
                      IconButton(
                        key: Key('salary-advance-remove-${a.id}'),
                        // Says what the button does, not the question of
                        // the dialog it opens (A5.6).
                        tooltip: l10n.salRemoveAdvanceOf(rupees(a.amount)),
                        icon: const Icon(
                          SolarIconsOutline.trashBinMinimalistic,
                        ),
                        onPressed: () => _removeAdvance(repo, a),
                      ),
                  ],
                ),
              if (saved?.paid != true) ...[
                Container(
                  key: const Key('salary-steps'),
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.salStepsTitle,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(l10n.salSteps, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton.icon(
                      key: const Key('salary-advance'),
                      onPressed: rate == null ? null : () => _advance(repo),
                      icon: const Icon(SolarIconsOutline.banknote),
                      label: Text(l10n.salGiveAdvance),
                    ),
                    TextButton.icon(
                      key: const Key('salary-line'),
                      onPressed: rate == null ? null : _addLine,
                      icon: const Icon(SolarIconsOutline.addCircle),
                      label: Text(l10n.salAddLine),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (live != null)
                  ActionTileRow(
                    tiles: [
                      ActionTile(
                        icon: SolarIconsOutline.diskette,
                        label: l10n.salSave,
                        onTap: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final said = l10n.salSaved;
                          await repo.saveMonth(live);
                          messenger.showSnackBar(SnackBar(content: Text(said)));
                        },
                      ),
                      ActionTile(
                        icon: SolarIconsOutline.checkCircle,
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

  Widget _noteRow(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Text(text, style: Theme.of(context).textTheme.bodySmall),
  );

  /// Why this month has no pay: before they joined, or after they left.
  String _outsideText(AppLocalizations l10n) {
    final s = widget.summary;
    final first = DateTime(widget.year, widget.month);
    if (s.end != null && s.end!.isBefore(first)) {
      return l10n.salLeftOn(formatDay(s.end!));
    }
    return s.start == null
        ? l10n.salNoServiceMonth
        : l10n.salJoinedOn(formatDay(s.start!));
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
    final overtime = TextEditingController(
      text: current?.overtimePerHour == null
          ? ''
          : formatIndianNumber(current!.overtimePerHour!),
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
              const SizedBox(height: 4),
              Text(
                switch (basis) {
                  PayBasis.monthly => sheet.l10n.salBasisMonthlyHelp,
                  PayBasis.daily => sheet.l10n.salBasisDailyHelp,
                  PayBasis.hourly => sheet.l10n.salBasisHourlyHelp,
                },
                key: const Key('salary-basis-help'),
                style: Theme.of(sheet).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                sheet.l10n.salBasisHint,
                style: Theme.of(sheet).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('salary-rate'),
                controller: amount,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                decoration: InputDecoration(
                  label: FieldLabel(sheet.l10n.salRate, required: true),
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                  errorText: err,
                ),
                onChanged: (_) => set(() => err = null),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('salary-overtime'),
                controller: overtime,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                decoration: InputDecoration(
                  labelText: sheet.l10n.salOvertimeRate,
                  helperText: sheet.l10n.salOvertimeHelp,
                  helperMaxLines: 3,
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                ),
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
        // Empty: the shop's rate. Typed (even 0): this person's own.
        overtimePerHour: overtime.text.trim().isEmpty
            ? null
            : asAmount(overtime.text),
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
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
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
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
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

  /// Closing a month says what it closes, warns when the month is not over,
  /// and never "pays" a month that ends owing: that is carried (A4).
  Future<void> _markPaid(SalaryRepository repo, SalaryMonth month) async {
    var method = 'Cash';
    final expenses = context.read<ExpenseRepository>();
    final actor = _actor();
    final monthName = _monthName(month.year, month.month);
    final now = DateTime.now();
    final notOver = !now.isAfter(
      DateTime(month.year, month.month + 1, 0, 23, 59),
    );
    final owes = month.net < 0;
    final ok = await showInputSheet<bool>(
      context: context,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) {
          final l10n = sheet.l10n;
          final warn = TextStyle(color: Theme.of(sheet).colorScheme.error);
          return InputSheet(
            title: Text(
              owes
                  ? l10n.salOwesTitle(widget.name, rupees(-month.net))
                  : l10n.salPayTitle(rupees(month.net)),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (owes) Text(l10n.salOwesBody(rupees(-month.net))),
                if (month.carriedIn > 0)
                  Text(l10n.salCarriedFromLast(rupees(month.carriedIn))),
                Text(l10n.salCloses(monthName, widget.name)),
                if (notOver) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.salNotOver(monthName),
                    key: const Key('salary-not-over'),
                    style: warn,
                  ),
                ],
                if (!owes) ...[
                  const SizedBox(height: 10),
                  ChoiceRow<String>(
                    values: kExpenseMethods,
                    selected: method,
                    labelOf: (m) => shopValue(context, m),
                    onPicked: (m) => set(() => method = m),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(sheet).pop(false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                key: const Key('salary-pay-confirm'),
                onPressed: () => Navigator.of(sheet).pop(true),
                child: Text(owes ? l10n.salCarry : l10n.salMarkPaid),
              ),
            ],
          );
        },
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

  Future<void> _reopen(SalaryRepository repo, SalaryMonth month) async {
    final expenses = context.read<ExpenseRepository>();
    final actor = _actor();
    final sure = await confirmSheet(
      context,
      title: context.l10n.salReopenTitle(_monthName(month.year, month.month)),
      body: context.l10n.salReopenBody,
      yes: context.l10n.salReopen,
      no: context.l10n.cancel,
      yesKey: const Key('salary-reopen-confirm'),
      destructive: false,
    );
    if (!sure) return;
    await repo.reopenMonth(month, expenses: expenses, actor: actor);
  }

  Future<void> _removeAdvance(SalaryRepository repo, SalaryAdvance a) async {
    final expenses = context.read<ExpenseRepository>();
    final actor = _actor();
    final sure = await confirmSheet(
      context,
      title: context.l10n.salRemoveAdvance,
      body: context.l10n.salRemoveAdvanceBody(
        rupees(a.amount),
        formatDay(a.at),
      ),
      yes: context.l10n.remove,
      no: context.l10n.cancel,
      yesKey: const Key('salary-advance-remove-confirm'),
    );
    if (!sure) return;
    await repo.removeAdvance(a, expenses: expenses, actor: actor);
  }

  static String _monthName(int year, int month) =>
      '${month.toString().padLeft(2, '0')}/$year';
}
