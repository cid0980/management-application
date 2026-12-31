import '../../widgets/card_charge_picker.dart' show howPaidError;
import '../../widgets/margins.dart';
import '../../../domain/shops/permissions.dart';

import 'dart:async';

import 'package:solar_icons/solar_icons.dart';

import '../../widgets/busy_button.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/form_draft.dart';
import '../../widgets/discard_guard.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../widgets/new_option.dart';

import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/expense_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/settings/shop_settings.dart' show OptionKind;
import '../../../domain/common/money.dart';
import '../../../domain/expenses/expense.dart';
import '../../../domain/ratings/rating_rewards.dart' show isRatingRewardLink;
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../l10n/l10n.dart';
import '../../widgets/busy.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/form_jump.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/money_calculator.dart';
import '../../widgets/pay_row.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/unseen_form.dart';
import '../../widgets/shop_ui.dart';
import 'expense_labels.dart';
import '../../widgets/bar_safe_area.dart';

/// Open the add / edit expense form over the whole screen.
/// [saveUnseen]: the kept draft is saved without the form being shown, and
/// this hears it when it was not (unseen_form.dart).
Future<void> openExpenseSheet(
  BuildContext context, {
  Expense? editing,
  FormNeeds? saveUnseen,
}) async {
  // A new expense is a role switch; a saved one opens to be read.
  if (editing == null && !mayOrSay(context, Perm.expenseAdd)) return;
  final repo = context.read<ExpenseRepository>();
  final auth = context.read<AuthState>();
  SettingsRepository? settings;
  try {
    settings = context.read<SettingsRepository>();
  } on ProviderNotFoundException {
    settings = null;
  }
  DraftStore? drafts;
  try {
    drafts = context.read<DraftStore>();
  } on ProviderNotFoundException {
    drafts = null;
  }
  await (saveUnseen != null ? runUnseenForm<Object> : showFormOverPage)(
    context,
    (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider<ExpenseRepository>.value(value: repo),
        ChangeNotifierProvider<AuthState>.value(value: auth),
        if (drafts != null) Provider<DraftStore>.value(value: drafts),
        if (settings != null)
          ChangeNotifierProvider<SettingsRepository>.value(value: settings),
      ],
      child: FractionallySizedBox(
        heightFactor: 0.95,
        child: ExpenseFormSheet(editing: editing, saveUnseen: saveUnseen),
      ),
    ),
  );
}

/// MONEY OUT, WRITTEN DOWN
///
/// How much first (the keyboard is already up), then what for — one tap in
/// a row — then how it was paid and which day; both have the usual answer
/// picked already (Cash, today), so tea is three taps and the amount.
class ExpenseFormSheet extends StatefulWidget {
  const ExpenseFormSheet({super.key, this.editing, this.saveUnseen});

  /// The form is not shown: it saves its draft and closes.
  final FormNeeds? saveUnseen;

  final Expense? editing;

  @override
  State<ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<ExpenseFormSheet>
    with DiscardGuard<ExpenseFormSheet> {
  // Only a new expense keeps a draft: an edit starts from the saved one.
  @override
  String? get draftSlot => widget.editing == null ? draftKey('expense') : null;

  @override
  Map<String, Object?> draftValues() => {
    'amount': _amount.text,
    'kind': _kind,
    'method': _pay.method,
    'note': _note.text,
    'day': _day.toIso8601String(),
  };

  @override
  void applyDraft(Map<String, Object?> v) {
    _amount.text = '${v['amount'] ?? ''}';
    _kind = v['kind'] is String && (v['kind'] as String).isNotEmpty
        ? v['kind'] as String
        : null;
    if (v['method'] case final String m when m.isNotEmpty) _method = m;
    _note.text = '${v['note'] ?? ''}';
    _day = DateTime.tryParse('${v['day'] ?? ''}') ?? _day;
    if (widget.saveUnseen case final needs?) unawaited(_saveUnseen(needs));
  }

  /// Saved at once, for the assistant's chat.
  Future<void> _saveUnseen(FormNeeds needs) async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final navigator = Navigator.of(context);
    if (await _save()) return;
    needs({
      if (_payError != null) 'method': '',
      if (_block == ExpenseBlock.noKind) 'kind': '',
      if (_block == ExpenseBlock.noAmount || _block == ExpenseBlock.tooMuch)
        'amount': '',
    });
    navigator.pop();
  }

  @override
  String formState() =>
      '${_amount.text}|$_kind|${_pay.method}|${_note.text}|${_day.year}-${_day.month}-${_day.day}';

  late final _amount = TextEditingController(
    text: widget.editing == null ? '' : '${widget.editing!.amount}',
  );
  late final _note = TextEditingController(text: widget.editing?.note ?? '');
  late String? _kind = widget.editing?.kind;

  /// How it was paid, through the one pay row (flow review 40). An edit
  /// starts on the expense's own way; a new one on the shop's usual way to
  /// pay (owner, 2026-12-29), else on nothing: it is tapped, never taken
  /// for Cash (owner, 2026-12-30). No Split: an expense keeps one way it
  /// was paid.
  late final _pay = PayChoice(
    initial:
        widget.editing?.method ??
        usualPayHere(context, ways: kExpenseMethods)?.method,
  );
  set _method(String way) => _pay.method = way;
  late DateTime _day = widget.editing?.spentAt ?? DateTime.now();
  ExpenseBlock? _block;

  /// Save was pressed with no way of paying picked.
  String? _payError;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _pay.dispose();
    super.dispose();
  }

  /// The shop's list (Settings > Expense types), plus the one being edited
  /// if it has since been taken off it.
  List<String> _kinds(BuildContext context) {
    List<String> listed;
    try {
      listed = context
          .watch<SettingsRepository>()
          .settings
          .list(OptionKind.expenseKinds)
          .values;
    } on ProviderNotFoundException {
      listed = kExpenseKinds;
    }
    final current = widget.editing?.kind;
    return [
      // Salary is paid from the salary card, which writes its own expense
      // and knows it is paid; typed here it was paid twice (flow review
      // #7). The same for staff rewards and wallet money handed back.
      for (final k in listed)
        if (!kWrittenElsewhereKinds.contains(k.trim()) || k == current) k,
      if (current != null && !listed.contains(current)) current,
    ];
  }

  /// One of the usual ones, copied in; the day stays today.
  void _fill(Expense e) => setState(() {
    _amount.text = '${e.amount}';
    _kind = e.kind;
    _method = e.method;
    _payError = null;
    _note.text = e.note;
    _block = null;
  });

  ExpenseActor _actor() {
    final auth = context.read<AuthState>();
    return ExpenseActor(
      uid: auth.user?.uid ?? '',
      isAdmin: auth.can(Perm.expenseEdit),
      name: auth.user?.label ?? '',
    );
  }

  /// Whether it was saved.
  Future<bool> _save() async {
    final repo = context.read<ExpenseRepository>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.l10n.expenseSaved;
    final now = DateTime.now();
    // How it was paid is tapped, unless the shop has a usual way. What is
    // missing above it is said first, by the store's own rules.
    final way = _pay.method;
    final amount = asAmount(_amount.text);
    if (way == null && amount > 0 && (_kind ?? '').isNotEmpty) {
      setState(() {
        _block = null;
        _payError = howPaidError(context, method: way);
      });
      await jumpToFirstError(context, const [Key('expense-pay')]);
      return false;
    }
    final expense = Expense(
      id: widget.editing?.id ?? repo.newId(),
      amount: amount,
      kind: _kind ?? '',
      method: way ?? '',
      note: _note.text,
      // The day picked, at the time it was written down (or the original
      // time when only the day is being corrected).
      spentAt: DateTime(
        _day.year,
        _day.month,
        _day.day,
        widget.editing?.spentAt.hour ?? now.hour,
        widget.editing?.spentAt.minute ?? now.minute,
      ),
      paidBy: widget.editing?.paidBy ?? '',
      paidByName: widget.editing?.paidByName ?? '',
      createdAt: widget.editing?.createdAt,
    );
    setState(() => _saving = true);
    // Wrapped, so "saved with no complaint" (a null block) is told apart
    // from "failed, and the sheet already said why" (no answer at all).
    final answer = await guardSave(
      context,
      () async => (await repo.save(expense, _actor()),),
    );
    if (!mounted) return false;
    final block = answer?.$1;
    final ok = answer != null && block == null;
    setState(() {
      _saving = false;
      _block = block;
    });
    if (ok) {
      draftSaved();
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(saved)));
    } else if (block == ExpenseBlock.noAmount ||
        block == ExpenseBlock.tooMuch) {
      await jumpToFirstError(context, const [Key('expense-amount')]);
    } else if (block == ExpenseBlock.noKind) {
      await jumpToFirstError(context, const [Key('expense-kind')]);
    } else if (block == ExpenseBlock.futureDay) {
      await jumpToFirstError(context, const [Key('expense-day')]);
    }
    return ok;
  }

  /// The calculator, starting from what is in the box; its total goes in.
  Future<void> _addUp() async {
    final total = await showMoneyCalculator(
      context,
      start: asAmount(_amount.text),
    );
    if (total == null || !mounted) return;
    setState(() {
      _amount.text = '${roundMoney(total)}';
      if (_block == ExpenseBlock.noAmount) _block = null;
    });
  }

  Future<void> _delete() async {
    final repo = context.read<ExpenseRepository>();
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    final sure = await confirmSheet(
      context,
      title: l10n.expenseDeleteConfirm,
      body: widget.editing!.headline,
      yes: l10n.taskDelete,
      no: l10n.cancel,
      yesKey: const Key('expense-delete-confirm'),
    );
    if (!sure || !mounted) return;
    final block = await whileBusy(
      context,
      repo.delete(widget.editing!.id, _actor()),
    );
    if (!mounted) return;
    if (block == null) {
      navigator.pop();
    } else {
      setState(() => _block = block);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final editing = widget.editing;
    final isAdmin = context.watch<AuthState>().can(Perm.expenseEdit);
    // A salary advance or a paid month is changed on the Salary card only,
    // so the two views of one payment never disagree (fix prompt 108, A2).
    final linked = editing?.isLinked ?? false;
    final locked = editing != null && (!isAdmin || linked);
    final today = DateTime.now();

    final wholeForm = Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('form-close'),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(SolarIconsOutline.closeCircle),
          onPressed: closeForm,
        ),
        title: Text(editing == null ? l10n.expenseNew : l10n.expenseEdit),
        actions: [
          if (editing != null && isAdmin && !linked)
            IconButton(
              key: const Key('expense-delete'),
              tooltip: l10n.taskDelete,
              icon: const Icon(SolarIconsOutline.trashBinMinimalistic),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          if (locked)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                linked
                    ? (isRatingRewardLink(editing.link)
                          ? l10n.expenseLinkedReward
                          : l10n.expenseLinked)
                    : l10n.expenseOwnerOnly,
                key: const Key('expense-locked'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          if (editing == null) _Usual(onPicked: _fill),
          BigBox(
            controller: _amount,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: const Key('expense-amount'),
              controller: _amount,
              enabled: !locked,
              autofocus: editing == null,
              keyboardType: moneyKeyboard,
              inputFormatters: moneyInput(),
              style: theme.textTheme.headlineSmall,
              decoration: InputDecoration(
                label: FieldLabel(l10n.amount, required: true),
                prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                // Several items on one bill: added up, the total goes in.
                suffixIcon: IconButton(
                  key: const Key('expense-calc'),
                  tooltip: l10n.calcOpen,
                  icon: const Icon(SolarIconsOutline.calculator),
                  onPressed: locked ? null : _addUp,
                ),
                errorText: switch (_block) {
                  ExpenseBlock.noAmount => l10n.expenseNeedAmount,
                  ExpenseBlock.tooMuch => l10n.expenseTooMuch,
                  _ => null,
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          FieldLabel(l10n.expenseWhatFor, required: true),
          const SizedBox(height: 8),
          IgnorePointer(
            ignoring: locked,
            child: ChoiceRow<String>(
              key: const Key('expense-kind'),
              values: _kinds(context),
              selected: _kind,
              labelOf: (k) => expenseKindLabel(l10n, k),
              keyOf: (k) => Key('expense-kind-$k'),
              onPicked: (k) => setState(() {
                _kind = k;
                if (_block == ExpenseBlock.noKind) _block = null;
              }),
              // A kind of spending the list does not have (Internet, say).
              addKey: const Key('expense-kind-new'),
              onAdd: (k) {
                fileOption(context, OptionKind.expenseKinds, k);
                setState(() {
                  _kind = k;
                  if (_block == ExpenseBlock.noKind) _block = null;
                });
              },
            ),
          ),
          if (_block == ExpenseBlock.noKind)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.expenseNeedKind,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 20),
          FieldLabel(l10n.expensePaidHow, required: true),
          const SizedBox(height: 8),
          IgnorePointer(
            ignoring: locked,
            child: PayRow(
              key: const Key('expense-pay'),
              // The expense has its own note, just below.
              note: false,
              name: 'expense',
              choice: _pay,
              values: kExpenseMethods,
              split: false,
              cardCharge: false,
              labelOf: (m) => expenseMethodLabel(l10n, m),
              keyOf: (m) => Key('expense-method-$m'),
              error: _payError,
              onChanged: () => setState(() => _payError = null),
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            key: const Key('expense-day'),
            enabled: !locked,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(SolarIconsOutline.calendar),
            title: Text(l10n.expenseDay),
            subtitle: Text(
              _block == ExpenseBlock.futureDay
                  ? l10n.expenseFutureDay
                  : formatDay(_day),
              style: _block == ExpenseBlock.futureDay
                  ? TextStyle(color: theme.colorScheme.error)
                  : null,
            ),
            trailing: const Icon(SolarIconsOutline.altArrowRight),
            onTap: () async {
              final picked = await pickDateSheet(
                context,
                initial: _day,
                first: DateTime(today.year - 2),
                last: today,
              );
              if (picked != null) setState(() => _day = picked);
            },
          ),
          const SizedBox(height: 12),
          BigBox(
            controller: _note,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: const Key('expense-note'),
              controller: _note,
              enabled: !locked,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                prefixIcon: const Icon(SolarIconsOutline.notes, size: 20),
                labelText: l10n.expenseNote,
                hintText: l10n.expenseNoteHint,
              ),
            ),
          ),
          if (_block == ExpenseBlock.adminOnly)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                l10n.expenseOwnerOnly,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
        ],
      ),
      bottomNavigationBar: locked
          ? null
          : BarSafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  height: 52,
                  child: BusyButton(
                    key: const Key('expense-save'),
                    busy: _saving,
                    busyLabel: l10n.savingNow,
                    onPressed: _save,
                    icon: SolarIconsOutline.checkCircle,
                    label: l10n.save,
                  ),
                ),
              ),
            ),
    );
    return guardClose(wholeForm, onClose: closeForm);
  }
}

/// "Again?": the last few different expenses as one row of buttons.
class _Usual extends StatelessWidget {
  const _Usual({required this.onPicked});

  final ValueChanged<Expense> onPicked;

  @override
  Widget build(BuildContext context) {
    final usual = usualExpenses(context.read<ExpenseRepository>().expenses);
    if (usual.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.expenseAgain, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (i, e) in usual.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  ActionChip(
                    key: Key('expense-again-$i'),
                    avatar: Icon(expenseKindIcon(e.kind), size: 18),
                    label: Text(
                      '${e.note.trim().isEmpty ? expenseKindLabel(l10n, e.kind) : e.note.trim()} · ${rupees(e.amount)}',
                    ),
                    onPressed: () => onPicked(e),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
