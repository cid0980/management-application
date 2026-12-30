import '../../../domain/shops/permissions.dart';

import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/page_top.dart';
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
import 'task_form_sheet.dart';
import '../../theme/green_white.dart';
import '../../widgets/input_sheet.dart';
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
  TaskTab _tab = SearchMemory.filter('tasks', TaskTab.values, TaskTab.toDo);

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
      isAdmin: widget.manage && auth.can(Perm.tasksGive),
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
    final rows =
        taskRows(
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

    final done = counts[TaskTab.done] ?? 0;
    final left = counts[TaskTab.toDo] ?? 0;
    final late = visibleTasks(
      repo.tasks,
      actor,
      assignedTo: _staffUid,
    ).where((t) => t.isOverdueOn(now)).length;
    // What is late, today's, this week's: each under its own heading, in the
    // order the rows already have.
    final parts = [
      for (final part in _Part.values)
        (part, rows.where((t) => _partOf(t, now) == part).toList()),
    ].where((p) => p.$2.isNotEmpty).toList();
    final items = <Widget Function(List<ShopMember>)>[
      for (final (part, tasks) in parts) ...[
        // The Done tab says it already.
        if (tab != TaskTab.done)
          (_) => _PartHead(part: part, count: tasks.length, now: now),
        for (final task in tasks)
          (members) => _TaskRow(
            task: task,
            now: now,
            actor: actor,
            manage: widget.manage,
            memberUids: members.isEmpty
                ? null
                : {for (final m in members) m.uid},
            memberNames: {for (final m in members) m.uid: m.label},
            myName: user?.label ?? '',
          ),
      ],
    ];

    Widget body(List<ShopMember> members) => CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: PageTop(
            line: repo.loading || left + done == 0
                ? ''
                : left == 0
                ? l10n.taskAllDone
                : [
                    l10n.leftCount(left),
                    if (late > 0) l10n.tabHeaderLate(late),
                  ].join(' · '),
            end: repo.loading || left + done == 0
                ? null
                : DoneRing(
                    key: const Key('tasks-ring'),
                    done: done,
                    of: left + done,
                  ),
          ),
        ),
        // The search and the filters stay in view while the list scrolls.
        PinnedHeaderSliver(
          child: ColoredBox(
            color: GreenWhite.page,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NavySearchBlock(
                  fieldKey: const Key('task-search'),
                  memoryKey: 'tasks',
                  hint: l10n.searchEverythingHint,
                  onChanged: (v) => setState(() => _query = v),
                  // Whose tasks, at the end of the box; the tabs are the one
                  // row of filters under it (owner, 2026-12-22).
                  inside: widget.manage && members.isNotEmpty
                      ? _WhoseTasks(
                          members: members,
                          selected: _staffUid,
                          onChanged: (uid) => setState(() => _staffUid = uid),
                        )
                      : null,
                ),
                LineTabs(
                  tabs: [
                    for (final t in tabs)
                      (
                        key: Key('task-tab-${t.name}'),
                        label: taskTabLabel(l10n, t),
                        count: counts[t],
                        on: tab == t,
                        tap: () => setState(() {
                          SearchMemory.keepFilter('tasks', t.name);
                          _tab = t;
                        }),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (repo.loading)
          SliverFillRemaining(
            child: LoadingWords(first: context.l10n.loadingTasks),
          )
        else if (rows.isEmpty)
          SliverFillRemaining(
            child: EmptyState(
              icon: SolarIconsOutline.checklist,
              title: _query.trim().isEmpty
                  ? l10n.taskNoTasks
                  : l10n.noMatchFor(_query),
            ),
          )
        else
          SliverPadding(
            padding: PlusRoom.under(
              context,
              const EdgeInsets.fromLTRB(16, 0, 16, 96),
            ),
            sliver: SliverList.builder(
              itemCount: items.length,
              itemBuilder: (_, i) => rise(items[i](members)),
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
          widget.manage &&
              auth.can(Perm.tasksGive) &&
              !ShellPlusScope.covers(context)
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

/// "Everyone", or one name, as a small button in the search box. A tap opens
/// the names from the bottom.
class _WhoseTasks extends StatelessWidget {
  const _WhoseTasks({
    required this.members,
    required this.selected,
    required this.onChanged,
  });

  final List<ShopMember> members;
  final String? selected;
  final ValueChanged<String?> onChanged;

  Future<void> _pick(BuildContext context, String? now) async {
    // '' is Everyone: a plain null is the sheet swiped away, which changes
    // nothing.
    final picked = await showInputSheet<String>(
      context: context,
      builder: (sheet) => PickSheet(
        title: Text(context.l10n.navTasks),
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final (uid, name) in [
                  ('', context.l10n.taskAllStaff),
                  for (final m in members) (m.uid, m.label),
                ])
                  ListTile(
                    key: Key('task-staff-${uid.isEmpty ? 'all' : uid}'),
                    leading: Icon(
                      uid.isEmpty
                          ? SolarIconsOutline.usersGroupRounded
                          : SolarIconsOutline.user,
                    ),
                    title: Text(name),
                    selected: uid == (now ?? ''),
                    trailing: uid == (now ?? '')
                        ? const Icon(SolarIconsOutline.checkCircle)
                        : null,
                    onTap: () => Navigator.of(sheet).pop(uid),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (picked == null) return;
    onChanged(picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final who = members.where((m) => m.uid == selected).firstOrNull;
    return Material(
      color: GreenWhite.soft,
      shape: const StadiumBorder(side: BorderSide(color: GreenWhite.edge)),
      child: InkWell(
        key: const Key('task-staff-filter'),
        customBorder: const StadiumBorder(),
        onTap: () => _pick(context, who?.uid),
        child: ConstrainedBox(
          // A long name is cut short, so there is room to type.
          constraints: const BoxConstraints(minHeight: 38, maxWidth: 150),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 8, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  SolarIconsOutline.user,
                  size: 16,
                  color: GreenWhite.greenInk,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    who?.label ?? context.l10n.taskAllStaff,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: GreenWhite.greenInk,
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                const Icon(
                  SolarIconsOutline.altArrowDown,
                  size: 16,
                  color: GreenWhite.greenInk,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Where a task stands in the list.
enum _Part { late, today, week, month, later, done }

_Part _partOf(ShopTask t, DateTime now) {
  if (t.isDoneOn(now)) return _Part.done;
  if (t.isOverdueOn(now)) return _Part.late;
  final due = t.dueDate;
  return switch (t.frequency) {
    TaskFrequency.daily => _Part.today,
    TaskFrequency.weekly => _Part.week,
    TaskFrequency.monthly => _Part.month,
    TaskFrequency.oneTime =>
      due != null && due.isAfter(DateTime(now.year, now.month, now.day))
          ? _Part.later
          : _Part.today,
  };
}

/// "Late 2", "Today 30/12/2026": over the tasks of one part of the list.
class _PartHead extends StatelessWidget {
  const _PartHead({required this.part, required this.count, required this.now});

  final _Part part;
  final int count;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = part == _Part.late ? GreenWhite.lossInk : GreenWhite.ink;
    return Padding(
      key: Key('task-part-${part.name}'),
      padding: const EdgeInsets.only(top: 16, bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              switch (part) {
                _Part.late => l10n.taskOverdue,
                _Part.today => l10n.today,
                _Part.week => l10n.taskThisWeek,
                _Part.month => l10n.expenseThisMonth,
                _Part.later => l10n.updLater,
                _Part.done => l10n.taskTabDone,
              },
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
          Text(
            part == _Part.today ? formatTaskDay(now) : '$count',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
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
    final l10n = context.l10n;
    final done = task.isDoneOn(now);
    final overdue = task.isOverdueOn(now);
    final given = task.assignedToName.isEmpty
        ? task.assignedTo
        : task.assignedToName;
    // Said on the row, because a task nobody can see looks exactly like one
    // that is being ignored.
    final warning = !manage || (task.isAssigned && !_left)
        ? null
        : task.isAssigned
        ? l10n.taskGivenToLeaver(given)
        : l10n.taskNobodySees;
    final name = manage && warning == null ? given : '';
    const small = TextStyle(
      fontSize: 13.5,
      height: 1.35,
      color: GreenWhite.inkMuted,
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: GreenWhite.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: Key('task-${task.id}'),
              onTap: manage && actor.isAdmin
                  ? () => openTaskSheet(context, editing: task)
                  : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      done
                          ? SolarIconsBold.checkCircle
                          : SolarIconsOutline.record,
                      color: overdue ? GreenWhite.lossInk : GreenWhite.greenInk,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w600,
                              decoration: done
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: done
                                  ? GreenWhite.inkMuted
                                  : GreenWhite.ink,
                            ),
                          ),
                          if (task.description.isNotEmpty)
                            Text(
                              task.description,
                              style: small.copyWith(color: GreenWhite.ink),
                            ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              if (name.isNotEmpty) ...[
                                LetterDot(name, size: 19),
                                const SizedBox(width: 6),
                              ],
                              Expanded(
                                child: Text(
                                  [
                                    if (name.isNotEmpty) name,
                                    taskFrequencyLabel(l10n, task.frequency),
                                    taskPriorityLabel(l10n, task.priority),
                                  ].join(' · '),
                                  style: small,
                                ),
                              ),
                            ],
                          ),
                          if (warning != null)
                            Text(
                              warning,
                              style: small.copyWith(color: GreenWhite.waitInk),
                            ),
                          if (task.frequency == TaskFrequency.oneTime &&
                              task.dueDate != null)
                            Text(
                              l10n.taskDueOn(formatTaskDay(task.dueDate!)),
                              style: small.copyWith(
                                color: overdue ? GreenWhite.lossInk : null,
                                fontWeight: overdue ? FontWeight.w600 : null,
                              ),
                            ),
                          // Who ticked it (X6).
                          if (done && _doneBy != null)
                            Text(
                              l10n.taskDoneBy(_doneBy!),
                              key: Key('task-done-by-${task.id}'),
                              style: small.copyWith(color: GreenWhite.greenInk),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Big words in Tamil never push the task's name out.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: done
                ? OutlinedButton.icon(
                    key: Key('task-undo-${task.id}'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    onPressed: () => _toggle(context, true),
                    icon: const Icon(SolarIconsOutline.undoLeft, size: 18),
                    label: Text(l10n.taskUndo),
                  )
                : FilledButton.icon(
                    key: Key('task-done-${task.id}'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    onPressed: () => _toggle(context, false),
                    icon: const Icon(SolarIconsOutline.checkCircle, size: 18),
                    label: Text(l10n.taskMarkDone),
                  ),
          ),
        ],
      ),
    );
  }
}
