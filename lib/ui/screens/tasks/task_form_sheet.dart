import '../../../domain/shops/permissions.dart';

import 'package:solar_icons/solar_icons.dart';

import '../../widgets/busy_button.dart';
import '../../widgets/discard_guard.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../widgets/save_guard.dart';
import '../../../data/shop_repository.dart';
import '../../../data/task_repository.dart';
import '../../../domain/shops/membership.dart';
import '../../../domain/tasks/task.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/field_help.dart';
import 'task_list_screen.dart';
import '../../widgets/form_jump.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/busy.dart';
import '../../widgets/input_sheet.dart';
import '../../../domain/common/form_draft.dart';
import '../../widgets/date_sheet.dart';
import '../../theme/label_above_border.dart' show boxIcon;
import '../../widgets/bar_safe_area.dart';

/// Open the add / edit task form over the whole screen, bottom bar included.
Future<void> openTaskSheet(BuildContext context, {ShopTask? editing}) async {
  final repo = context.read<TaskRepository>();
  final auth = context.read<AuthState>();
  final shops = context.read<ShopRepository?>();
  DraftStore? drafts;
  try {
    drafts = context.read<DraftStore>();
  } on ProviderNotFoundException {
    drafts = null;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // No swipe-down close: a slip of the thumb lost a half-filled form
    // (owner, 2026-12-17). Back, a tap outside and the X close it, and
    // they ask first once something was typed (DiscardGuard.guardClose).
    showDragHandle: false,
    enableDrag: false,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider<TaskRepository>.value(value: repo),
        ChangeNotifierProvider<AuthState>.value(value: auth),
        if (drafts != null) Provider<DraftStore>.value(value: drafts),
      ],
      child: FractionallySizedBox(
        heightFactor: 0.95,
        child: TaskFormSheet(editing: editing, shops: shops),
      ),
    ),
  );
}

/// THE TASK FORM
///
/// Five questions, in the order the POS asks them: what, who, how often, how
/// important, and — only for a one-time job — by when. Each has a "?".
///
/// The form never touches the ticks. Editing a task's wording must not undo
/// the fact that somebody already did it this morning.
class TaskFormSheet extends StatefulWidget {
  const TaskFormSheet({super.key, this.editing, this.shops});

  final ShopTask? editing;

  /// Null offline or in a test: the form still works, with nobody to pick.
  final ShopRepository? shops;

  @override
  State<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<TaskFormSheet>
    with DiscardGuard<TaskFormSheet> {
  // Only a new task keeps a draft: an edit starts from the saved one.
  @override
  String? get draftSlot => widget.editing == null ? draftKey('task') : null;

  @override
  Map<String, Object?> draftValues() => {
    'title': _title.text,
    'description': _description.text,
    'assignedTo': _assignedTo,
    'assignedToName': _assignedToName,
    'frequency': _frequency.name,
    'priority': _priority.name,
    'due': _dueDate?.toIso8601String(),
  };

  @override
  void applyDraft(Map<String, Object?> v) {
    _title.text = '${v['title'] ?? ''}';
    _description.text = '${v['description'] ?? ''}';
    _assignedTo = '${v['assignedTo'] ?? ''}';
    _assignedToName = '${v['assignedToName'] ?? ''}';
    _frequency = TaskFrequency.values.firstWhere(
      (f) => f.name == v['frequency'],
      orElse: () => _frequency,
    );
    _priority = TaskPriority.values.firstWhere(
      (p) => p.name == v['priority'],
      orElse: () => _priority,
    );
    _dueDate = DateTime.tryParse('${v['due'] ?? ''}');
  }

  @override
  String formState() =>
      '${_title.text}|${_description.text}|$_assignedTo|$_frequency|$_priority|$_dueDate';

  late final _title = TextEditingController(text: widget.editing?.title ?? '');
  late final _description = TextEditingController(
    text: widget.editing?.description ?? '',
  );
  // A new task starts with the person signed in; there is no "Nobody" to
  // pick (docs/CONDITIONS.md §5). An old task with nobody on it keeps
  // showing that until somebody is picked (bug review 45). Set in initState.
  String _assignedTo = '';
  String _assignedToName = '';

  /// Who is signed in: never shown as having left the shop.
  String _meUid = '';
  late TaskFrequency _frequency =
      widget.editing?.frequency ?? TaskFrequency.daily;
  late TaskPriority _priority = widget.editing?.priority ?? TaskPriority.medium;
  late DateTime? _dueDate = widget.editing?.dueDate;

  TaskBlock? _block;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final editing = widget.editing;
    if (editing != null) {
      _assignedTo = editing.assignedTo;
      _assignedToName = editing.assignedToName;
    }
    final me = context.read<AuthState>().user;
    _meUid = me?.uid ?? '';
    if (editing == null) {
      _assignedTo = _meUid;
      _assignedToName = me?.label ?? '';
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  TaskActor _actor(BuildContext context) {
    final auth = context.read<AuthState>();
    return TaskActor(
      uid: auth.user?.uid ?? '',
      isAdmin: auth.can(Perm.tasksGive),
    );
  }

  Future<void> _save() async {
    final repo = context.read<TaskRepository>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.l10n.taskSaved;
    final editing = widget.editing;

    final task = ShopTask(
      id: editing?.id ?? repo.newId(),
      title: _title.text.trim(),
      description: _description.text.trim(),
      assignedTo: _assignedTo,
      assignedToName: _assignedToName,
      frequency: _frequency,
      priority: _priority,
      // A date left over from when this was a one-time job means nothing on a
      // repeating one, so it is not carried across.
      dueDate: _frequency == TaskFrequency.oneTime ? _dueDate : null,
      createdBy: editing?.createdBy ?? '',
      createdAt: editing?.createdAt,
    );

    setState(() => _saving = true);
    final result = await guardSave(
      context,
      () => repo.save(task, _actor(context)),
    );
    if (result == null) {
      // Not saved: the button comes back so it can be tried again.
      if (mounted) setState(() => _saving = false);
      return;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _block = result.block;
    });
    if (result.ok) {
      draftSaved();
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(saved)));
    } else if (result.block == TaskBlock.noTitle) {
      // The cursor into the title, where the error now is.
      await jumpToFirstError(context, const [Key('task-title')]);
    } else if (result.block == TaskBlock.noDueDate ||
        result.block == TaskBlock.pastDue) {
      // The day box can be below the Save bar: scrolled to, and its message
      // shown under it, as every other form does.
      await jumpToFirstError(context, const [Key('task-due')]);
    }
  }

  Future<void> _delete() async {
    final repo = context.read<TaskRepository>();
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    final actor = _actor(context);
    final sure = await confirmSheet(
      context,
      title: l10n.taskDeleteConfirm,
      body: widget.editing!.title,
      yes: l10n.taskDelete,
      no: l10n.cancel,
      yesKey: const Key('task-delete-confirm'),
    );
    if (!sure || !mounted) return;
    final result = await whileBusy(
      context,
      repo.delete(widget.editing!.id, actor),
    );
    if (!mounted) return;
    if (result.ok) {
      navigator.pop();
    } else {
      setState(() => _block = result.block);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await pickDateSheet(
      context,
      initial: _dueDate ?? now,
      // A new task's deadline is today or later; an old one may sit
      // earlier, and is shown as it was.
      first: widget.editing == null
          ? DateTime(now.year, now.month, now.day)
          : DateTime(now.year - 1),
      last: DateTime(now.year + 3),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked;
        if (_block == TaskBlock.noDueDate || _block == TaskBlock.pastDue) {
          _block = null;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final auth = context.watch<AuthState>();
    final shops = widget.shops;
    final shopId = auth.shopId;
    final editing = widget.editing;

    final wholeForm = Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('form-close'),
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(SolarIconsOutline.closeCircle),
          onPressed: closeForm,
        ),
        title: Text(editing == null ? l10n.taskNew : l10n.taskEdit),
        actions: [
          if (editing != null)
            IconButton(
              key: const Key('task-delete'),
              tooltip: l10n.taskDelete,
              icon: const Icon(SolarIconsOutline.trashBinMinimalistic),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          BigBox(
            controller: _title,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: const Key('task-title'),
              controller: _title,
              // The message goes as soon as there is something (#42).
              onChanged: (v) {
                if (_block == TaskBlock.noTitle && v.trim().isNotEmpty) {
                  setState(() => _block = null);
                }
              },
              textCapitalization: TextCapitalization.sentences,
              style: theme.textTheme.titleMedium,
              decoration: InputDecoration(
                label: FieldLabel(l10n.taskTitleLabel, required: true),
                errorText: _block == TaskBlock.noTitle
                    ? l10n.taskBlockNoTitle
                    : null,
                suffixIcon: boxIcon(
                  HelpButton(
                    title: l10n.taskTitleLabel,
                    body: l10n.helpTaskTitle,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          BigBox(
            controller: _description,
            lines: 4,
            child: TextField(
              key: const Key('task-description'),
              controller: _description,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(labelText: l10n.taskDescriptionLabel),
            ),
          ),
          const SizedBox(height: 20),
          HelpTitle(
            text: l10n.taskAssignLabel,
            help: l10n.helpTaskAssign,
            icon: SolarIconsOutline.user,
          ),
          const SizedBox(height: 8),
          if (shops == null || shopId == null)
            _assignPicker(const [])
          else
            StreamBuilder<List<ShopMember>>(
              stream: shops.watchMembers(shopId),
              builder: (_, snapshot) =>
                  _assignPicker(snapshot.data ?? const []),
            ),
          const SizedBox(height: 20),
          HelpTitle(
            text: l10n.taskFrequencyLabel,
            help: l10n.helpTaskFrequency,
            icon: SolarIconsOutline.repeat,
          ),
          const SizedBox(height: 8),
          ChoiceRow<TaskFrequency>(
            values: TaskFrequency.values,
            selected: _frequency,
            labelOf: (f) => taskFrequencyLabel(l10n, f),
            keyOf: (f) => Key('task-frequency-${f.name}'),
            onPicked: (f) => setState(() => _frequency = f),
          ),
          const SizedBox(height: 20),
          HelpTitle(
            text: l10n.taskPriorityLabel,
            help: l10n.helpTaskPriority,
            icon: SolarIconsOutline.flag,
          ),
          const SizedBox(height: 8),
          ChoiceRow<TaskPriority>(
            values: TaskPriority.values,
            selected: _priority,
            labelOf: (p) => taskPriorityLabel(l10n, p),
            keyOf: (p) => Key('task-priority-${p.name}'),
            onPicked: (p) => setState(() => _priority = p),
          ),
          // Asked only where it means something: a daily job has no deadline,
          // it is due today, every day.
          if (_frequency == TaskFrequency.oneTime) ...[
            const SizedBox(height: 20),
            HelpTitle(
              text: l10n.taskDueLabel,
              help: l10n.helpTaskDue,
              icon: SolarIconsOutline.calendar,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                key: const Key('task-due'),
                onPressed: _pickDate,
                icon: const Icon(SolarIconsOutline.calendar),
                label: Text(
                  _dueDate == null
                      ? l10n.taskPickDate
                      : formatTaskDay(_dueDate!),
                ),
              ),
            ),
            if (_block == TaskBlock.noDueDate || _block == TaskBlock.pastDue)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _block == TaskBlock.pastDue
                      ? l10n.taskBlockPastDue
                      : l10n.taskBlockNoDueDate,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
          ],
          if (_block == TaskBlock.adminOnly)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                l10n.taskBlockAdminOnly,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BarSafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 52,
            child: BusyButton(
              key: const Key('task-save'),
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

  Widget _assignPicker(List<ShopMember> members) {
    final l10n = context.l10n;
    // Somebody who has since left the shop still holds the task until the
    // owner moves it, so they stay in the list rather than the box going
    // blank and the next save quietly un-assigning it.
    final known = members.any((m) => m.uid == _assignedTo);
    final uids = [
      // "Unassigned" only for an old task that has nobody on it, until
      // somebody is picked: never offered on a new one (bug review 45).
      if (_assignedTo.isEmpty) '',
      if (_assignedTo.isNotEmpty && !known) _assignedTo,
      for (final m in members) m.uid,
    ];
    // A shop always has somebody in it, so no members at all means the list
    // could not be read (offline, no shop): the person on the task is then
    // shown by the saved name, not as having left (X5).
    final membersKnown = members.isNotEmpty;
    String savedName(String uid) =>
        _assignedToName.isEmpty ? uid : _assignedToName;
    String nameOf(String uid) {
      if (uid.isEmpty) return l10n.taskTabUnassigned;
      for (final m in members) {
        if (m.uid == uid) return m.label;
      }
      if (!membersKnown || uid == _meUid) return savedName(uid);
      // Somebody who has left: said so on the chip (report 3 #5).
      return l10n.personLeft(savedName(uid));
    }

    // The name kept on the task: the member's, or the saved one for
    // somebody not in the list (never with "left" added to it).
    String storedName(String uid) {
      if (uid.isEmpty) return '';
      for (final m in members) {
        if (m.uid == uid) return m.label;
      }
      return uid == _assignedTo ? _assignedToName : uid;
    }

    // Everyone in one sideways row: a tap, not a pop-up list.
    return ChoiceRow<String>(
      key: const Key('task-assign'),
      // The staff list grows: a find box over it once it is long.
      findBox: true,
      values: uids,
      selected: _assignedTo,
      labelOf: nameOf,
      keyOf: (uid) => Key('task-assign-$uid'),
      onPicked: (uid) => setState(() {
        _assignedToName = storedName(uid);
        _assignedTo = uid;
      }),
    );
  }
}
