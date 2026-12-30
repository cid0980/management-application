import '../../../domain/shops/permissions.dart';

import 'package:solar_icons/solar_icons.dart';

import '../../../l10n/app_localizations.dart';
import '../../../domain/printing/print_look.dart';
import '../../../l10n/value_labels.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../../l10n/rule_messages.dart';

import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/attendance/salary_repository.dart';
import '../../../data/expense_repository.dart';
import '../../../data/rating_repository.dart';
import '../../../domain/attendance/attendance_rules.dart';
import '../../../domain/attendance/day_sheet.dart';
import '../../../domain/attendance/salary.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/expenses/expense.dart';
import '../../../domain/ratings/rating_rewards.dart' show rewardPaidIn;
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../l10n/l10n.dart';
import '../../../data/printing/documents.dart';
import '../../printing/print_sheet.dart';
import '../../widgets/pay_fields.dart';
import '../../widgets/pay_note.dart';
import '../../widgets/card_charge_picker.dart' show howPaidError;
import '../../widgets/pay_row.dart' show usualPayHere;
import '../../widgets/busy_button.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/more_sheet.dart';
import 'pay_terms_fields.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/save_guard.dart';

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
    this.role = '',
  });

  final String uid;
  final String name;

  /// What they are in the shop ("Staff"), printed on the payslip.
  final String role;
  final int year;
  final int month;

  /// The month read with this person's own hours (see [rules]).
  final MonthSummary summary;

  /// The SHOP's rules. The person's own punch-in, punch-out and half day
  /// come from their pay ([PayRate.rulesFor]); the sheet that sets them
  /// shows the shop's beside each box.
  final AttendanceRules rules;

  @override
  State<SalaryCard> createState() => _SalaryCardState();
}

class _SalaryCardState extends State<SalaryCard> {
  final _lines = <SalaryLine>[];
  String _linesFor = '';

  /// True while money is being written (an advance, a month paid, either
  /// taken back): a second tap does nothing, so one tap is one expense
  /// (bug review 2).
  bool _busy = false;

  /// The month as worked out at the last build, with the lines shown.
  SalaryMonth? _live;

  /// [op] once at a time, with a failure said in plain words. True when it
  /// went through.
  Future<bool> _write(Future<void> Function() op) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      return await guardRun(context, op);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void initState() {
    super.initState();
    context.read<SalaryRepository>().load();
    // The rating reward paid this month, for its line under the pay: the
    // owner reads every payment, a person only their own.
    final ratings = _ratingsOrNull(context, listen: false);
    if (ratings != null) {
      final auth = context.read<AuthState>();
      if (auth.can(Perm.salary)) {
        ratings.loadPayouts();
      } else if (auth.user?.uid == widget.uid) {
        ratings.loadMyPayouts(widget.uid);
      }
    }
  }

  static RatingRepository? _ratingsOrNull(
    BuildContext context, {
    bool listen = true,
  }) {
    try {
      return Provider.of<RatingRepository>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  ExpenseActor _actor() {
    final a = context.read<AuthState>();
    return ExpenseActor(
      uid: a.user?.uid ?? '',
      isAdmin: a.can(Perm.salary),
      name: a.user?.label ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SalaryRepository>();
    final isAdmin = context.watch<AuthState>().can(Perm.salary);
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
              WideButton(
                key: const Key('salary-error-retry'),
                onPressed: repo.reload,
                icon: SolarIconsOutline.refresh,
                label: l10n.tryAgain,
              ),
            ],
          ),
        ),
      );
    }
    final id = SalaryMonth.monthId(widget.uid, widget.year, widget.month);
    final saved = repo.months.where((m) => m.id == id).firstOrNull;
    // The owner's lines start from the saved month, once per month shown,
    // and only once the saved months are read: before that "nothing saved"
    // may be "not read yet", and the lines would start empty and be saved
    // that way (R-134). Until then Save, Add line and Mark paid wait.
    final monthsReady = repo.monthsLoaded;
    if (monthsReady && _linesFor != id) {
      _linesFor = id;
      _lines
        ..clear()
        ..addAll(saved?.lines ?? const []);
    }
    final lines = _linesFor == id ? _lines : const <SalaryLine>[];
    final rate = repo.rates[widget.uid];
    final rules = rulesForPerson(widget.rules, rate);
    final monthAdvances = repo.advances
        .where(
          (a) =>
              a.uid == widget.uid &&
              a.at.year == widget.year &&
              a.at.month == widget.month,
        )
        .toList();
    final live = _live = rate == null
        ? null
        : calculateSalary(
            uid: widget.uid,
            year: widget.year,
            month: widget.month,
            rate: rate,
            rules: rules,
            summary: widget.summary,
            advances: monthAdvances,
            lines: List.of(lines),
          );
    // A month wholly before the person joined or after they left has no
    // pay (fix prompt 113, A1). One already closed still shows what it was.
    final outside = widget.summary.noPay && saved?.paid != true;
    // Paid is frozen; a draft (or nothing saved) shows the live sum.
    final shown = saved != null && saved.paid
        ? saved
        : (isAdmin ? live : saved);
    // The rating reward paid in this month, said under the pay (flow review
    // 43). Only once the payments are read, so it is never a wrong zero.
    final ratings = _ratingsOrNull(context);
    final rewardPaid = ratings == null || !ratings.payoutsRead
        ? 0
        : rewardPaidIn(
            'uid:${widget.uid}',
            ratings.payouts,
            year: widget.year,
            month: widget.month,
          );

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
                            basisName(l10n, saved.basis),
                            rupees(saved.rate),
                          )
                        : rate == null
                        ? l10n.salNoRate
                        // With their own hours, so the owner sees what the
                        // late marks and overtime below are counted from.
                        : payTermsLine(l10n, rate, widget.rules),
                    key: const Key('salary-rate-line'),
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
              // What the calendar's crosses and empty days did to the pay,
              // in words (owner, 16 Dec 2026: a cross is taken off a monthly
              // salary, a leave day is not).
              if (shown.basis == PayBasis.monthly && widget.summary.absent > 0)
                _noteRow(l10n.salAbsentCut(widget.summary.absent)),
              if (widget.summary.leaveDays > 0)
                _noteRow(
                  shown.basis == PayBasis.monthly
                      ? l10n.salLeaveNotCut(widget.summary.leaveDays)
                      : l10n.salLeaveUnpaid(widget.summary.leaveDays),
                ),
              // Cut by the minute: the total, then each day with its minutes
              // and amount, so staff can see why (owner, 22 Dec 2026).
              if (shown.lateDeduction > 0 && shown.minuteCuts.isNotEmpty) ...[
                _row(
                  l10n.salMinuteCutLine(shown.lateMinutes + shown.earlyMinutes),
                  -shown.lateDeduction,
                ),
                _noteRow(l10n.salMinuteRate(rupees(shown.minuteRate))),
                for (final c in shown.minuteCuts)
                  Padding(
                    key: Key('salary-minute-${c.day}'),
                    padding: const EdgeInsets.only(left: 12),
                    child: _row(_cutText(l10n, c), -c.amount),
                  ),
              ] else if (shown.lateDeduction > 0)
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
              if (rewardPaid > 0)
                Padding(
                  key: const Key('salary-reward-paid'),
                  padding: const EdgeInsets.only(top: 4),
                  child: _noteRow(l10n.salRewardPaidMonth(rupees(rewardPaid))),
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
                                  '${formatDay(a.at)}'
                                  '${a.note.isEmpty ? '' : '\n${a.note}'}',
                      ),
                    ),
                    if (saved?.paid != true && !a.carried)
                      IconButton(
                        key: Key('salary-advance-remove-${a.id}'),
                        // Says what the button does, not the question of
                        // the dialog it opens (A5.6).
                        tooltip: l10n.salRemoveAdvanceOf(rupees(a.amount)),
                        style: softIconLook(context, danger: true),
                        icon: const Icon(
                          SolarIconsOutline.trashBinMinimalistic,
                        ),
                        onPressed: () => _removeAdvance(repo, a),
                      ),
                  ],
                ),
              // Each bonus or cut can be taken off again, like an advance
              // (R-132).
              if (saved?.paid != true)
                for (final (i, l) in lines.indexed)
                  Row(
                    children: [
                      Expanded(child: Text('${l.label}: ${_signed(l.amount)}')),
                      IconButton(
                        key: Key('salary-line-remove-$i'),
                        style: softIconLook(context, danger: true),
                        tooltip: l10n.remove,
                        icon: const Icon(
                          SolarIconsOutline.trashBinMinimalistic,
                        ),
                        onPressed: monthsReady && !_busy
                            ? () => _removeLine(i)
                            : null,
                      ),
                    ],
                  ),
            ],
            // One clear step, Mark paid, and More beside it for the rest
            // (owner, 16 Dec 2026: too many buttons on the pay card).
            if (!outside) ...[
              const SizedBox(height: 10),
              _footer(
                repo: repo,
                isAdmin: isAdmin,
                rate: rate,
                saved: saved,
                shown: shown,
                live: live,
                monthsReady: monthsReady,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Mark paid, and More: give advance, add a line, save without paying,
  /// print, reopen (the things not done every month).
  Widget _footer({
    required SalaryRepository repo,
    required bool isAdmin,
    required PayRate? rate,
    required SalaryMonth? saved,
    required SalaryMonth? shown,
    required SalaryMonth? live,
    required bool monthsReady,
  }) {
    final l10n = context.l10n;
    final open = saved?.paid != true;
    final canPay = isAdmin && open && live != null;
    final more = <MoreAction>[
      if (isAdmin && open && rate != null) ...[
        MoreAction(
          key: 'salary-advance',
          icon: SolarIconsOutline.banknote,
          label: l10n.salGiveAdvance,
          onTap: () => _advance(repo),
        ),
        if (monthsReady)
          MoreAction(
            key: 'salary-line',
            icon: SolarIconsOutline.addCircle,
            label: l10n.salAddLine,
            onTap: _addLine,
          ),
        if (live != null && monthsReady)
          MoreAction(
            key: 'salary-save',
            icon: SolarIconsOutline.diskette,
            label: l10n.salSave,
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              final said = l10n.salSaved;
              if (!await _write(() => repo.saveMonth(live))) return;
              messenger.showSnackBar(SnackBar(content: Text(said)));
            },
          ),
      ],
      if (shown != null)
        MoreAction(
          key: 'salary-print',
          icon: SolarIconsOutline.printer,
          label: l10n.salPrintSlip,
          onTap: () => showPrintSheet(
            context,
            paper: PrintDoc.payslip,
            title: l10n.salPrintSlip,
            fileName: 'payslip-${widget.name}-${widget.year}-${widget.month}',
            build: (shop, _) => buildPayslipsPdf(
              shop: shop,
              slips: [
                Payslip(name: widget.name, role: widget.role, month: shown),
              ],
            ),
          ),
        ),
      // A paid month can be opened again; what closing it wrote goes with
      // it (A4).
      if (isAdmin && !open && saved != null)
        MoreAction(
          key: 'salary-reopen',
          icon: SolarIconsOutline.lockUnlocked,
          label: l10n.salReopen,
          onTap: () => _reopen(repo, saved),
          destructive: true,
        ),
    ];
    if (!canPay && more.isEmpty) return const SizedBox.shrink();
    void openMore() => showMoreSheet(
      context,
      title: l10n.salTitleFor(_monthName(widget.year, widget.month)),
      actions: more,
    );
    return Row(
      children: [
        if (canPay)
          Expanded(
            child: BusyButton(
              key: const Key('salary-mark-paid'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              busy: _busy,
              onPressed: monthsReady ? () => _markPaid(repo, live) : null,
              icon: SolarIconsOutline.checkCircle,
              label: l10n.salMarkPaid,
            ),
          ),
        if (canPay && more.isNotEmpty) const SizedBox(width: 10),
        if (more.isNotEmpty)
          if (canPay)
            MoreButton(key: const Key('salary-more'), onPressed: openMore)
          else
            Expanded(
              child: MoreButton(
                key: const Key('salary-more'),
                onPressed: openMore,
              ),
            ),
      ],
    );
  }

  /// "3 Dec: late 10 min, left early 5 min".
  String _cutText(AppLocalizations l10n, MinuteCut c) {
    final date = c.date;
    return [
      if (date != null) '${formatDay(date)}:',
      [
        if (c.lateMin > 0) l10n.salCutLate(c.lateMin),
        if (c.earlyMin > 0) l10n.salCutEarly(c.earlyMin),
      ].join(', '),
    ].join(' ');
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

  /// "₹500", or "− ₹200" for money taken off.
  static String _signed(num amount) =>
      amount < 0 ? '− ${rupees(-amount)}' : rupees(amount);

  Widget _row(String label, num amount, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          _signed(amount),
          style: TextStyle(fontWeight: bold ? FontWeight.w800 : null),
        ),
      ],
    ),
  );

  Future<void> _setRate(SalaryRepository repo, PayRate? current) async {
    final rate = await showPayTermsSheet(
      context,
      uid: widget.uid,
      shop: widget.rules,
      current: current,
    );
    if (rate == null) return;
    await repo.setRate(rate);
  }

  Future<void> _advance(SalaryRepository repo) async {
    if (_busy) return;
    final amount = TextEditingController();
    final note = TextEditingController();
    String? err;
    // Nothing picked until tapped (owner, 2026-12-24), unless the shop has a
    // usual way to pay (owner, 2026-12-29).
    String? method = usualPayHere(context, ways: kExpenseMethods)?.method;
    String? methodErr;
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
              BigBox(
                controller: amount,
                child: TextField(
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
              ),
              const SizedBox(height: 12),
              ChoiceRow<String>(
                values: kExpenseMethods,
                selected: method,
                labelOf: (m) => shopValue(context, m),
                keyOf: (m) => Key('advance-method-$m'),
                onPicked: (m) => set(() {
                  method = m;
                  methodErr = null;
                }),
              ),
              PickError(methodErr),
              if (method != null) PayNoteBox(name: 'advance', controller: note),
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
                final howPaid = howPaidError(sheet, method: method);
                if (howPaid != null) {
                  set(() => methodErr = howPaid);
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
    if (!mounted) return;
    await _write(
      () => repo.addAdvance(
        SalaryAdvance(
          id: '',
          uid: widget.uid,
          amount: asAmount(amount.text),
          at: inMonth,
          method: method!,
          note: note.text.trim(),
          by: actor.uid,
        ),
        name: widget.name,
        expenses: expenses,
        actor: actor,
      ),
    );
  }

  Future<void> _addLine() async {
    if (_busy) return;
    final label = TextEditingController();
    final amount = TextEditingController();
    var plus = true;
    String? err;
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
              BigBox(
                controller: label,
                child: TextField(
                  key: const Key('line-label'),
                  controller: label,
                  decoration: InputDecoration(
                    label: FieldLabel(sheet.l10n.salLineWhat, required: true),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              BigBox(
                controller: amount,
                child: TextField(
                  key: const Key('line-amount'),
                  controller: amount,
                  keyboardType: moneyKeyboard,
                  inputFormatters: moneyInput(),
                  decoration: InputDecoration(
                    label: FieldLabel(sheet.l10n.amount, required: true),
                    prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                    errorText: err,
                    errorMaxLines: 2,
                  ),
                  onChanged: (_) => set(() => err = null),
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              key: const Key('line-save'),
              onPressed: () {
                // Said, not refused in silence: the button used to do
                // nothing at all with a box left empty.
                if (label.text.trim().isEmpty || asAmount(amount.text) <= 0) {
                  set(() => err = sheet.l10n.salLineNeeded);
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
    if (!mounted) return;
    final v = asAmount(amount.text);
    final repo = context.read<SalaryRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final said = context.l10n.salSaved;
    setState(() => _lines.add(SalaryLine(label.text.trim(), plus ? v : -v)));
    // Kept at once, as a draft of the month: a bonus or a cut added and the
    // page left before Save was lost (bug review 47). The month worked out
    // with the new line is the one the next build makes.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final live = _live;
      if (!mounted || live == null) return;
      if (await _write(() => repo.saveMonth(live))) {
        messenger.showSnackBar(SnackBar(content: Text(said)));
      }
    });
  }

  /// Takes the bonus or cut at [index] off the month, after asking, and
  /// keeps the month without it at once, as adding one does (R-132).
  Future<void> _removeLine(int index) async {
    if (_busy || index >= _lines.length) return;
    final line = _lines[index];
    final repo = context.read<SalaryRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final said = l10n.salSaved;
    final sure = await confirmSheet(
      context,
      title: l10n.removeValue(line.label),
      yes: l10n.remove,
      no: l10n.cancel,
      yesKey: const Key('salary-line-remove-confirm'),
    );
    if (!sure || !mounted) return;
    final at = _lines.indexOf(line);
    if (at < 0) return;
    setState(() => _lines.removeAt(at));
    // The month worked out without the line is the one the next build
    // makes.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final live = _live;
      if (!mounted || live == null) return;
      if (await _write(() => repo.saveMonth(live))) {
        messenger.showSnackBar(SnackBar(content: Text(said)));
      }
    });
  }

  /// Closing a month says what it closes, warns when the month is not over,
  /// and never "pays" a month that ends owing: that is carried (A4).
  Future<void> _markPaid(SalaryRepository repo, SalaryMonth month) async {
    if (_busy) return;
    // Nothing picked until tapped (owner, 2026-12-24), unless the shop has a
    // usual way to pay (owner, 2026-12-29).
    String? method = usualPayHere(context, ways: kExpenseMethods)?.method;
    String? methodErr;
    final note = TextEditingController();
    // Days without a punch out are not paid, so the month is not closed
    // while any is open (owner, 2026-12-24): settle them first.
    final openDays = widget.summary.openDays;
    final expenses = context.read<ExpenseRepository>();
    final actor = _actor();
    final monthName = _monthName(month.year, month.month);
    final now = DateTime.now();
    final notOver = !monthIsOver(month.year, month.month, now);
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
                if (openDays > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.salOpenDays(openDays),
                    key: const Key('salary-open-days-block'),
                    style: warn,
                  ),
                ],
                if (!owes) ...[
                  const SizedBox(height: 10),
                  ChoiceRow<String>(
                    values: kExpenseMethods,
                    selected: method,
                    labelOf: (m) => shopValue(context, m),
                    keyOf: (m) => Key('salary-method-$m'),
                    onPicked: (m) => set(() {
                      method = m;
                      methodErr = null;
                    }),
                  ),
                  PickError(methodErr),
                  if (method != null)
                    PayNoteBox(name: 'salary', controller: note),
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
                onPressed: openDays > 0
                    ? null
                    : () {
                        if (!owes) {
                          final howPaid = howPaidError(sheet, method: method);
                          if (howPaid != null) {
                            set(() => methodErr = howPaid);
                            return;
                          }
                        }
                        Navigator.of(sheet).pop(true);
                      },
                child: Text(owes ? l10n.salCarry : l10n.salMarkPaid),
              ),
            ],
          );
        },
      ),
    );
    if (ok != true) return;
    if (!mounted) return;
    await _write(
      () => repo.markPaid(
        month,
        method: method ?? 'Cash',
        payNote: note.text.trim(),
        name: widget.name,
        expenses: expenses,
        actor: actor,
      ),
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
    if (!sure || !mounted) return;
    await _write(
      () => repo.reopenMonth(month, expenses: expenses, actor: actor),
    );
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
    if (!sure || !mounted) return;
    await _write(() => repo.removeAdvance(a, expenses: expenses, actor: actor));
  }

  static String _monthName(int year, int month) =>
      '${month.toString().padLeft(2, '0')}/$year';
}
