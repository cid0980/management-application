import 'package:solar_icons/solar_icons.dart';

import '../../../data/task_repository.dart';
import '../../../l10n/rule_messages.dart';
import '../../../domain/common/initials.dart';
import '../../../data/firestore_errors.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/attendance/salary_repository.dart';
import '../../../data/shop_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/shops/membership.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/busy.dart';
import '../../widgets/loading.dart';
import '../../theme/app_theme.dart';

/// STAFF
///
/// Who works here, what they may do, and who has been invited but has not
/// signed up yet.
///
/// **An invite is sent to an email, not to an account.** The person being
/// invited usually has no account at the moment the owner adds them — so the
/// invite waits under the shop, keyed by their email, and is claimed the first
/// time they sign in. That is why this page has two lists and not one: the
/// second list is people who cannot be given a role yet, because there is no
/// uid to give it to.
///
/// **Every refusal comes from the domain, not from this page.** The owner
/// cannot be demoted, the last admin cannot remove themselves, and only an
/// admin may change anything — `inviteBlockFor`, `roleChangeBlockFor` and
/// `removeBlockFor` decide all three, and the repository asks them. This
/// screen shows the answer. A screen that hid the button instead would be a
/// rule that a modified client could walk straight past.
///
/// **Nothing is changed without a confirmation.** Removing somebody takes
/// their access away mid-shift, and the undo is an invite and a sign-in.
class StaffScreen extends StatelessWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    // Null when the app is running without Firebase — see `main.dart`. There
    // is no local stand-in for a shop's membership, so the page says so.
    final shops = context.watch<ShopRepository?>();
    final shopId = auth.shopId;

    if (shops == null || shopId == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(context.l10n.staffOffline, textAlign: TextAlign.center),
        ),
      );
    }

    return StreamBuilder<List<ShopMember>>(
      stream: shops.watchMembers(shopId),
      builder: (context, memberSnapshot) {
        final members = memberSnapshot.data ?? const <ShopMember>[];

        if (memberSnapshot.hasError) {
          return _Problem(
            message: describeFirestoreError(
              memberSnapshot.error!,
              'staff list',
            ),
          );
        }
        if (!memberSnapshot.hasData) {
          return LoadingWords(first: context.l10n.loadingStaff);
        }

        return StreamBuilder<List<ShopInvite>>(
          stream: shops.watchInvites(shopId),
          builder: (context, inviteSnapshot) {
            final invites = inviteSnapshot.data ?? const <ShopInvite>[];
            // Whoever is signed in, as this shop sees them — the actor every
            // rule is checked against.
            final me = members
                .where((m) => m.uid == (auth.user?.uid ?? ''))
                .cast<ShopMember?>()
                .firstWhere((_) => true, orElse: () => null);

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const _RolesCard(),
                const SizedBox(height: 20),
                Text(
                  context.l10n.workingHere('${members.length}'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                for (final member in members)
                  _MemberCard(
                    member: member,
                    me: me,
                    members: members,
                    shopId: shopId,
                    shops: shops,
                  ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.invited,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    FilledButton.icon(
                      key: const Key('staff-invite'),
                      onPressed: () => _invite(
                        context,
                        shops: shops,
                        shopId: shopId,
                        shopName: '',
                        me: me,
                        members: members,
                      ),
                      icon: const Icon(SolarIconsOutline.userPlus),
                      label: Text(context.l10n.invite),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (inviteSnapshot.hasError)
                  _Problem(
                    message: describeFirestoreError(
                      inviteSnapshot.error!,
                      'invites',
                    ),
                  )
                else if (invites.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(context.l10n.nobodyWaitingToJoin),
                  )
                else
                  for (final invite in invites)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(SolarIconsOutline.letter),
                        // One line, smaller if need be: it broke inside
                        // ".com" (report 3 #6).
                        title: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(invite.email, maxLines: 1),
                        ),
                        subtitle: Text(
                          context.l10n.claimedOnFirstSignIn(
                            roleLabel(context, invite.role),
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: context.l10n.withdraw,
                          icon: const Icon(SolarIconsOutline.closeCircle),
                          onPressed: () async {
                            // Asked first, like every change to who works
                            // here (report 2 #7).
                            final sure = await confirmSheet(
                              context,
                              title: context.l10n.withdrawInviteQuestion(
                                invite.email,
                              ),
                              yes: context.l10n.withdraw,
                              no: context.l10n.keep,
                              yesKey: const Key('withdraw-confirm'),
                            );
                            if (!sure || !context.mounted) return;
                            final result = await shops.withdrawInvite(
                              shopId: shopId,
                              email: invite.email,
                              actor: me,
                            );
                            if (context.mounted) _say(context, result);
                          },
                        ),
                      ),
                    ),
                if (auth.isAdmin)
                  _FormerStaff(shopId: shopId, shops: shops, members: members),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _invite(
    BuildContext context, {
    required ShopRepository shops,
    required String shopId,
    required String shopName,
    required ShopMember? me,
    required List<ShopMember> members,
  }) async {
    final controller = TextEditingController();
    var role = ShopRole.staff;
    String? emailError;

    final send = await showInputSheet<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => InputSheet(
          title: Text(context.l10n.inviteSomebody),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                textInputAction: TextInputAction.next,
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: context.l10n.email,
                  helperText: context.l10n.claimFirstSignIn,
                  helperMaxLines: 3,
                  errorText: emailError,
                  errorMaxLines: 3,
                ),
                onChanged: (_) {
                  if (emailError != null) setState(() => emailError = null);
                },
              ),
              const SizedBox(height: 16),
              SegmentedButton<ShopRole>(
                segments: [
                  for (final r in ShopRole.values)
                    ButtonSegment(value: r, label: Text(roleLabel(context, r))),
                ],
                selected: {role},
                onSelectionChanged: (s) => setState(() => role = s.first),
              ),
              const SizedBox(height: 8),
              // What the chosen role means, in one line, so nobody has to
              // guess before sending the invite.
              Text(
                key: const Key('invite-role-help'),
                role == ShopRole.admin
                    ? context.l10n.staffRoleAdminShort
                    : context.l10n.staffRoleStaffShort,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel),
            ),
            // Checked here, so a wrong email keeps the sheet open with the
            // reason under the box; and the button says what it does —
            // nothing is sent (report 2 #27).
            FilledButton(
              key: const Key('invite-save'),
              onPressed: () {
                final block = inviteBlockFor(
                  actor: me,
                  email: controller.text,
                  existing: members,
                );
                if (block == MembershipRefusal.notAnEmail ||
                    block == MembershipRefusal.alreadyMember) {
                  setState(
                    () => emailError = ruleText(
                      context,
                      kMembershipMessages[block]!,
                    ),
                  );
                  return;
                }
                Navigator.pop(context, true);
              },
              child: Text(context.l10n.saveInvite),
            ),
          ],
        ),
      ),
    );

    if (send != true || !context.mounted) return;

    final result = await whileBusy(
      context,
      shops.invite(
        shopId: shopId,
        shopName: shopName,
        email: controller.text,
        role: role,
        actor: me,
        existing: members,
      ),
    );
    if (context.mounted) {
      _say(
        context,
        result,
        okMessage: context.l10n.inviteSentTo(controller.text),
      );
    }
  }
}

/// What a role is called in the shop's language.
///
/// The stored value is the enum; this is only what it is called on screen.
String roleLabel(BuildContext context, ShopRole role) => switch (role) {
  ShopRole.admin => context.l10n.roleAdmin,
  ShopRole.staff => context.l10n.roleStaff,
};

void _say(BuildContext context, MemberResult result, {String? okMessage}) {
  final message = result.ok
      ? okMessage
      : (result.message == null ? null : ruleText(context, result.message!));
  if (message == null) return;
  // A long message stays long enough to be read (report 3 #3).
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      duration: Duration(seconds: message.length > 80 ? 10 : 4),
      showCloseIcon: message.length > 80,
    ),
  );
}

/// Two kinds of people, what each can do, and where to change it. The page
/// used to start with a bare list, so nobody knew what "Admin" meant.
class _RolesCard extends StatelessWidget {
  const _RolesCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    Widget row(IconData icon, String title, String body) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(body, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
    return Container(
      key: const Key('staff-roles-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSubtle,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                SolarIconsOutline.lightbulb,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.staffRolesTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          row(
            SolarIconsOutline.shieldUser,
            l10n.roleAdmin,
            l10n.staffRoleAdminLong,
          ),
          row(
            SolarIconsOutline.userId,
            l10n.roleStaff,
            l10n.staffRoleStaffLong,
          ),
          const SizedBox(height: 10),
          Text(l10n.staffRolesHowTo, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.me,
    required this.members,
    required this.shopId,
    required this.shops,
  });

  final ShopMember member;
  final ShopMember? me;
  final List<ShopMember> members;
  final String shopId;
  final ShopRepository shops;

  @override
  Widget build(BuildContext context) {
    final isMe = member.uid == me?.uid;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(child: Text(_initials(member))),
        // The email once, on one line. With no name the email IS the title,
        // so the subtitle does not repeat it — the card used to show it twice
        // and break it mid-word ("…gmail.co / m") on a narrow phone.
        // The name; the email only as a small second line (report 2 #6).
        title: Text(member.label, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Smaller rather than cut ("…@gmail…", report 2 #16).
            if (member.email.isNotEmpty)
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(member.email, maxLines: 1),
              ),
            Text(
              [
                roleLabel(context, member.role),
                if (member.isOwner) context.l10n.owner,
                if (isMe) context.l10n.you,
              ].join(' · '),
            ),
          ],
        ),
        isThreeLine: member.email.isNotEmpty,
        trailing: IconButton(
          key: Key('member-actions-${member.uid}'),
          tooltip: context.l10n.memberActionsFor(member.label),
          icon: const Icon(SolarIconsOutline.menuDots),
          // A sheet from the bottom, like the rest of the app, not a pop-up
          // menu.
          onPressed: () async {
            final choice = await showInputSheet<String>(
              context: context,
              builder: (sheet) => PickSheet(
                title: Text(member.label),
                children: [
                  // A blocked choice stays visible, greyed, with the reason
                  // under it — the only admin cannot demote or remove
                  // themselves (report 2, "for you to check").
                  for (final role in ShopRole.values)
                    if (role != member.role)
                      Builder(
                        builder: (_) {
                          final block = roleChangeBlockFor(
                            actor: me,
                            target: member,
                            role: role,
                            allMembers: members,
                          );
                          return ListTile(
                            key: Key('member-role-${role.name}'),
                            enabled: block == null,
                            leading: const Icon(SolarIconsOutline.userId),
                            title: Text(
                              context.l10n.makeRole(
                                roleLabel(context, role).toLowerCase(),
                              ),
                            ),
                            subtitle: block == null
                                ? null
                                : Text(
                                    ruleText(
                                      context,
                                      kMembershipMessages[block]!,
                                    ),
                                  ),
                            onTap: () =>
                                Navigator.of(sheet).pop('role:${role.name}'),
                          );
                        },
                      ),
                  Builder(
                    builder: (_) {
                      final block = removeBlockFor(
                        actor: me,
                        target: member,
                        allMembers: members,
                      );
                      final red = Theme.of(sheet).colorScheme.error;
                      return ListTile(
                        key: const Key('member-remove'),
                        enabled: block == null,
                        leading: Icon(
                          SolarIconsOutline.userMinus,
                          color: block == null ? red : null,
                        ),
                        title: Text(
                          context.l10n.removeFromShop,
                          style: block == null ? TextStyle(color: red) : null,
                        ),
                        subtitle: block == null
                            ? null
                            : Text(
                                ruleText(context, kMembershipMessages[block]!),
                              ),
                        onTap: () => Navigator.of(sheet).pop('remove'),
                      );
                    },
                  ),
                ],
              ),
            );
            if (choice != null && context.mounted) _choose(context, choice);
          },
        ),
      ),
    );
  }

  Future<void> _choose(BuildContext context, String choice) async {
    if (choice.startsWith('role:')) {
      final role = choice == 'role:${ShopRole.admin.name}'
          ? ShopRole.admin
          : ShopRole.staff;
      // One tap changed what somebody can see. Asked first (report 2 #7).
      final sure = await confirmSheet(
        context,
        title: context.l10n.makeRoleQuestion(
          member.label,
          roleLabel(context, role).toLowerCase(),
        ),
        body: role == ShopRole.admin
            ? context.l10n.makeAdminBody
            : context.l10n.makeStaffBody,
        yes: context.l10n.changeRole,
        no: context.l10n.keep,
      );
      if (!sure || !context.mounted) return;
      final result = await whileBusy(
        context,
        shops.setRole(
          shopId: shopId,
          target: member,
          role: role,
          actor: me,
          allMembers: members,
        ),
      );
      if (context.mounted) {
        _say(context, result, okMessage: context.l10n.roleChanged);
      }
      return;
    }

    // Removing somebody takes their access away mid-shift. Asked first,
    // with their open tasks counted (report 3 #5).
    var openTasks = 0;
    try {
      openTasks = context
          .read<TaskRepository>()
          .tasks
          .where((t) => t.assignedTo == member.uid)
          .length;
    } on ProviderNotFoundException {
      // Pumped without tasks in a test.
    }
    final confirmed = await confirmSheet(
      context,
      title: context.l10n.removeNamed(member.label),
      body: [
        context.l10n.loseAccessNow,
        if (openTasks > 0) context.l10n.removeOpenTasks(openTasks),
      ].join('\n\n'),
      yes: context.l10n.remove,
      no: context.l10n.keep,
    );
    if (!confirmed || !context.mounted) return;

    final result = await whileBusy(
      context,
      shops.removeMember(
        shopId: shopId,
        target: member,
        actor: me,
        allMembers: members,
      ),
    );
    if (context.mounted) {
      _say(context, result, okMessage: context.l10n.removed);
    }
  }

  static String _initials(ShopMember member) {
    return initialsOf(
      member.name.trim().isNotEmpty
          ? member.name
          : member.email.split('@').first,
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Icon(
            SolarIconsOutline.dangerCircle,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}

/// People who have left. The owner can still open their month and pay what
/// is owed: a person who left before their last salary was settled must not
/// be unreachable (owner decision, build 113).
class _FormerStaff extends StatelessWidget {
  const _FormerStaff({
    required this.shopId,
    required this.shops,
    required this.members,
  });

  final String shopId;
  final ShopRepository shops;
  final List<ShopMember> members;

  @override
  Widget build(BuildContext context) {
    final salary = _maybeSalary(context);
    return StreamBuilder<List<FormerMember>>(
      stream: shops.watchFormerMembers(shopId),
      builder: (context, snap) {
        final here = {for (final m in members) m.uid};
        final left = [
          for (final f in snap.data ?? const <FormerMember>[])
            if (!here.contains(f.uid)) f,
        ];
        // Somebody removed before their leaving was kept still has a pay
        // rate: they are listed too, without a name.
        final known = {for (final f in left) f.uid};
        final unnamed = [
          for (final uid in salary?.rates.keys ?? const <String>[])
            if (!here.contains(uid) && !known.contains(uid))
              FormerMember(uid: uid),
        ];
        final all = [...left, ...unnamed];
        if (all.isEmpty) return const SizedBox.shrink();
        final l10n = context.l10n;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Text(
              l10n.formerStaff,
              key: const Key('former-staff-title'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(l10n.formerStaffHint),
            const SizedBox(height: 8),
            for (final f in all)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  key: Key('former-${f.uid}'),
                  leading: CircleAvatar(
                    child: Text(f.label.isEmpty ? '?' : initialsOf(f.label)),
                  ),
                  title: Text(
                    f.label.isEmpty ? l10n.formerUnnamed : f.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    f.leftAt == null
                        ? l10n.formerLeftUnknown
                        : l10n.formerLeftOn(formatDay(f.leftAt!)),
                  ),
                  trailing: const Icon(SolarIconsOutline.altArrowRight),
                  onTap: () => context.push(
                    '/attendance/${f.uid}'
                    '?name=${Uri.encodeQueryComponent(f.label)}',
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  static SalaryRepository? _maybeSalary(BuildContext context) {
    try {
      final repo = context.read<SalaryRepository>();
      repo.load();
      return repo;
    } on ProviderNotFoundException {
      return null;
    }
  }
}
