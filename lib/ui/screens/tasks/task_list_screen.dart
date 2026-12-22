import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/rise_in.dart';
import '../../../app/auth_state.dart';
import '../../../data/shop_repository.dart';
import '../../../data/task_repository.dart';
import '../../../domain/common/search.dart';
import '../../../domain/shops/membership.dart';
import '../../../domain/tasks/task.dart';
import '../../../domain/tasks/task_list.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'task_form_sheet.dart';
import '../../widgets/fading_scroll.dart';
import '../../widgets/loading.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/empty_state.dart';
import '../../shell/plus_room.dart';
import '../../shell/shell_plus_scope.dart';

/// THE TASK LIST — one screen behind two doors
///
/// `/admin/tasks` ([manage] true) is the owner's: every task in the shop, a
/// filter by staff member, and the button that adds one. `/tasks` is a staff
/// member's: their own tasks and a big Done button on each.
///
/// One widget rather than two, so a row cannot look or sort differently
/// depending on who opened it. What differs is decided by `canSeeTask`, which
/// the repository applies again on the write.
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key, required this.manage});

  /// The owner's page: add, edit, delete, and filter by staff member.
  final bool manage;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  TaskTab _tab = TaskTab.toDo;

  /// Null means everyone. Only the owner's page can set it.
  String? _staffUid;

  /// What is typed in the search box: narrows the rows, not the tab counts.
  String _query = SearchMemory.read('tasks');

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<TaskRepository>();
    final auth = context.watch<AuthState>();
    final l10n = context.l10n;
    final user = auth.user;

    if (repo.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(l10n.tasksCouldNotLoad),
              const SizedBox(height: 8),
              Text(repo.error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: repo.load, child: Text(l10n.tryAgain)),
            ],
          ),
        ),
      );
    }

    // The staff page never acts as an admin, even for an admin who opens it:
    // "My Tasks" means mine.
    final actor = TaskActor(
      uid: user?.uid ?? '',
      isAdmin: widget.manage && auth.isAdmin,
    );

    // Read once per build, so every count and row agrees what day it is.
    final now = DateTime.now();
    final tabs = taskTabsFor(actor);
    final tab = tabs.contains(_tab) ? _tab : TaskTab.toDo;
    final counts = taskTabCounts(
      repo.tasks,
      actor: actor,
      now: now,
      assignedTo: _staffUid,
    );
    final rows = taskRows(
      repo.tasks,
      tab: tab,
      actor: actor,
      now: now,
      assignedTo: _staffUid,
    )
        .where(
          (t) => matchesQuery(_query, [
            t.title,
            t.description,
            t.assignedToName,
          ]),
        )
        .toList();

    final shops = context.watch<ShopRepository?>();
    final shopId = auth.shopId;

    Widget body(List<ShopMember> members) => Column(
      children: [
        NavySearchBlock(
          fieldKey: const Key('task-search'),
          memoryKey: 'tasks',
          hint: l10n.searchEverythingHint,
          onChanged: (v) => setState(() => _query = v),
        ),
        if (widget.manage && members.isNotEmpty)
          _StaffFilter(
            members: members,
            selected: _staffUid,
            onChanged: (uid) => setState(() => _staffUid = uid),
          ),
        FadingScroll(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Row(
            children: [
              for (final t in tabs)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    key: Key('task-tab-${t.name}'),
                    selected: tab == t,
                    label: Text('${taskTabLabel(l10n, t)} ${counts[t]}'),
                    onSelected: (_) => setState(() => _tab = t),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: repo.loading
              ? LoadingWords(first: context.l10n.loadingTasks)
              : rows.isEmpty
              ? EmptyState(
                  icon: SolarIconsOutline.checklist,
                  title: _query.trim().isEmpty
                      ? l10n.taskNoTasks
                      : l10n.noMatchFor(_query),
                )
              : ListView.builder(
                  padding: PlusRoom.under(
                    context,
                    const EdgeInsets.fromLTRB(12, 12, 12, 96),
                  ),
                  itemCount: rows.length,
                  itemBuilder: (_, i) => rise(
                    _TaskCard(
                      task: rows[i],
                      now: now,
                      actor: actor,
                      manage: widget.manage,
                      memberUids: members.isEmpty
                          ? null
                          : {for (final m in members) m.uid},
                      memberNames: {for (final m in members) m.uid: m.label},
                      myName: user?.label ?? '',
                    ),
                  ),
                ),
        ),
      ],
    );

    return Scaffold(
      body: !widget.manage || shops == null || shopId == null
          ? body(const [])
          : StreamBuilder<List<ShopMember>>(
              stream: shops.watchMembers(shopId),
              builder: (_, snapshot) => body(snapshot.data ?? const []),
            ),
      // In the frame the + above the bar is this page's Add task
      // (ShellPlusScope); its own stood over the + and the last job's Done
      // (owner, 2026-12-22).
      floatingActionButton:
          widget.manage && auth.isAdmin && !ShellPlusScope.covers(context)
          ? FloatingActionButton.extended(
              key: const Key('tasks-new'),
              heroTag: 'task-new',
              onPressed: () => openTaskSheet(context),
              icon: const Icon(SolarIconsOutline.addCircle),
              label: Text(l10n.taskAdd),
            )
          : null,
    );
  }
}

String taskTabLabel(AppLocalizations l10n, TaskTab tab) => switch (tab) {
  TaskTab.toDo => l10n.taskTabToDo,
  TaskTab.done => l10n.taskTabDone,
  TaskTab.daily => l10n.taskFreqDaily,
  TaskTab.weekly => l10n.taskFreqWeekly,
  TaskTab.monthly => l10n.taskFreqMonthly,
  TaskTab.oneTime => l10n.taskFreqOnce,
  TaskTab.unassigned => l10n.taskTabUnassigned,
};

String taskFrequencyLabel(AppLocalizations l10n, TaskFrequency f) =>
    switch (f) {
      TaskFrequency.daily => l10n.taskFreqDaily,
      TaskFrequency.weekly => l10n.taskFreqWeekly,
      TaskFrequency.monthly => l10n.taskFreqMonthly,
      TaskFrequency.oneTime => l10n.taskFreqOnce,
    };

String taskPriorityLabel(AppLocalizations l10n, TaskPriority p) => switch (p) {
  TaskPriority.low => l10n.taskPriorityLow,
  TaskPriority.medium => l10n.taskPriorityMedium,
  TaskPriority.high => l10n.taskPriorityHigh,
};

String taskBlockLabel(AppLocalizations l10n, TaskBlock block) =>
    switch (block) {
      TaskBlock.noTitle => l10n.taskBlockNoTitle,
      TaskBlock.noDueDate => l10n.taskBlockNoDueDate,
      TaskBlock.pastDue => l10n.taskBlockPastDue,
      TaskBlock.adminOnly => l10n.taskBlockAdminOnly,
      TaskBlock.notYours => l10n.taskBlockNotYours,
    };

String formatTaskDay(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.month.toString().padLeft(2, '0')}/${d.year}';

class _StaffFilter extends StatelessWidget {
  const _StaffFilter({
    required this.members,
    required this.selected,
    required this.onChanged,
  });

  final List<ShopMember> members;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      // Everyone in one sideways row: a tap, not a pop-up list.
      child: ChoiceRow<String?>(
        key: const Key('task-staff-filter'),
        values: [null, for (final m in members) m.uid],
        selected: members.any((m) => m.uid == selected) ? selected : null,
        labelOf: (uid) => uid == null
            ? context.l10n.taskAllStaff
            : members.firstWhere((m) => m.uid == uid).label,
        keyOf: (uid) => Key('task-staff-${uid ?? 'all'}'),
        onPicked: onChanged,
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.now,
    required this.actor,
    required this.manage,
    this.memberUids,
    this.memberNames = const {},
    this.myName = '',
  });

  /// Everybody in the shop by login, for who ticked it (X6).
  final Map<String, String> memberNames;

  /// The name of whoever is signed in.
  final String myName;

  /// The name of whoever ticked it last, when it can be said; null when
  /// nobody ticked it or the login is not known here.
  String? get _doneBy {
    final uid = task.lastCompletedBy.trim();
    if (uid.isEmpty) return null;
    final named = memberNames[uid];
    if (named != null && named.isNotEmpty) return named;
    if (uid == task.assignedTo && task.assignedToName.isNotEmpty) {
      return task.assignedToName;
    }
    if (uid == actor.uid && myName.isNotEmpty) return myName;
    return null;
  }

  /// Everybody still in the shop; null when not known. A task given to
  /// somebody not in it says so (report 3 #5).
  final Set<String>? memberUids;

  bool get _left =>
      task.isAssigned &&
      memberUids != null &&
      !memberUids!.contains(task.assignedTo);

  final ShopTask task;
  final DateTime now;
  final TaskActor actor;
  final bool manage;

  Future<void> _toggle(BuildContext context, bool done) async {
    final repo = context.read<TaskRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final result = done
        ? await repo.untick(task.id, actor, day: now)
        : await repo.tick(task.id, actor, day: now);
    if (!result.ok) {
      messenger.showSnackBar(
        SnackBar(content: Text(taskBlockLabel(l10n, result.block!))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.shopColors;
    final l10n = context.l10n;
    final done = task.isDoneOn(now);
    final overdue = task.isOverdueOn(now);

    // Every state is a word and an icon as well as a colour.
    final (Color fg, Color bg, IconData icon) = switch (task.priority) {
      TaskPriority.high => (
        colors.stop,
        colors.stopSoft,
        SolarIconsOutline.danger,
      ),
      TaskPriority.medium => (
        colors.wait,
        colors.waitSoft,
        SolarIconsOutline.minusCircle,
      ),
      TaskPriority.low => (
        colors.info,
        colors.infoSoft,
        SolarIconsOutline.arrowDown,
      ),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        key: Key('task-${task.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: manage && actor.isAdmin
            ? () => openTaskSheet(context, editing: task)
            : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    done
                        ? SolarIconsBold.checkCircle
                        : SolarIconsOutline.record,
                    color: done ? colors.good : theme.disabledColor,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      task.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done ? theme.disabledColor : null,
                      ),
                    ),
                  ),
                ],
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(task.description, style: theme.textTheme.bodyMedium),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _Badge(
                    icon: icon,
                    text: taskPriorityLabel(l10n, task.priority),
                    fg: fg,
                    bg: bg,
                  ),
                  _Badge(
                    icon: SolarIconsOutline.repeat,
                    text: taskFrequencyLabel(l10n, task.frequency),
                    fg: colors.done,
                    bg: colors.doneSoft,
                  ),
                  if (overdue)
                    _Badge(
                      icon: SolarIconsOutline.dangerTriangle,
                      text: l10n.taskOverdue,
                      fg: colors.stop,
                      bg: colors.stopSoft,
                    ),
                ],
              ),
              if (task.frequency == TaskFrequency.oneTime &&
                  task.dueDate != null) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.taskDueOn(formatTaskDay(task.dueDate!)),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: overdue ? colors.stop : null,
                  ),
                ),
              ],
              // Who ticked it (X6).
              if (done && _doneBy != null) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.taskDoneBy(_doneBy!),
                  key: Key('task-done-by-${task.id}'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.good,
                  ),
                ),
              ],
              if (manage) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      task.isAssigned
                          ? SolarIconsOutline.user
                          : SolarIconsOutline.eyeClosed,
                      size: 18,
                      color: task.isAssigned ? null : colors.wait,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        task.isAssigned && _left
                            ? l10n.taskGivenToLeaver(
                                task.assignedToName.isEmpty
                                    ? task.assignedTo
                                    : task.assignedToName,
                              )
                            : task.isAssigned
                            ? (task.assignedToName.isEmpty
                                  ? task.assignedTo
                                  : task.assignedToName)
                            // Said on the row, because a task nobody can see
                            // looks exactly like one that is being ignored.
                            : l10n.taskNobodySees,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: task.isAssigned && !_left ? null : colors.wait,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: done
                    ? OutlinedButton.icon(
                        key: Key('task-undo-${task.id}'),
                        onPressed: () => _toggle(context, true),
                        icon: const Icon(SolarIconsOutline.undoLeft),
                        label: Text(l10n.taskUndo),
                      )
                    : FilledButton.icon(
                        key: Key('task-done-${task.id}'),
                        onPressed: () => _toggle(context, false),
                        icon: const Icon(SolarIconsOutline.checkCircle),
                        label: Text(l10n.taskMarkDone),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.text,
    required this.fg,
    required this.bg,
  });

  final IconData icon;
  final String text;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
