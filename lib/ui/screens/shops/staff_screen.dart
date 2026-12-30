import '../../widgets/person_photo.dart';
import '../../../data/settings_repository.dart';
import '../../widgets/page_buttons.dart';
import 'role_switches_screen.dart' show oldStaffSeeCosts, rolePagePath;
import '../../../app/nav.dart' show openPage;
import '../../../domain/shops/permissions.dart';

import 'package:solar_icons/solar_icons.dart';

import '../../widgets/rise_in.dart';
import '../../../data/task_repository.dart';
import '../../../data/service_repository.dart';
import '../../../data/rating_repository.dart';
import '../../../domain/common/money.dart';
import '../../../domain/ratings/rating_rewards.dart';
import '../ratings/reward_pay_sheet.dart';
import '../ratings/reward_wallets.dart';
import '../../../l10n/rule_messages.dart';
import '../../../domain/common/initials.dart';
import '../../../data/firestore_errors.dart';

import '../../widgets/field_help.dart' show HelpAbove, HelpTitle;

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/attendance/attendance_repository.dart';
import '../../../data/attendance/salary_repository.dart';
import '../../../data/shop_repository.dart';
import '../../../domain/attendance/attendance_rules.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/search.dart';
import '../../../domain/shops/membership.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/busy.dart';
import '../../widgets/loading.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/page_top.dart';
import '../attendance/pay_terms_fields.dart';
import '../../shell/plus_room.dart';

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
///
/// **Pay is set as somebody is added.** The invite asks for their pay type
/// and amount, punch-in and punch-out time, and what counts as a half day
/// (the same fields as their month page, see pay_terms_fields.dart). It is
/// kept with the invite and becomes theirs the moment they join, so their
/// first punch already counts. Each person here shows their pay, and "Pay and
/// work hours" changes it. Only while attendance is on: with it off the shop
/// keeps no pay at all (firestore.rules).
class StaffScreen extends StatelessWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    // Null when the app is running without Firebase — see `main.dart`. There
    // is no local stand-in for a shop's membership, so the page says so.
    final shops = context.watch<ShopRepository?>();
    final shopId = auth.shopId;
    final pay = StaffPay.of(context);

    if (shops == null || shopId == null) {
      return UnderPageTop(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(context.l10n.staffOffline, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    return StreamBuilder<List<ShopMember>>(
      stream: shops.watchMembers(shopId),
      builder: (context, memberSnapshot) {
        final members = memberSnapshot.data ?? const <ShopMember>[];

        if (memberSnapshot.hasError) {
          return UnderPageTop(
            child: _Problem(
              message: describeFirestoreError(
                memberSnapshot.error!,
                'staff list',
              ),
            ),
          );
        }
        if (!memberSnapshot.hasData) {
          return UnderPageTop(
            child: LoadingWords(first: context.l10n.loadingStaff),
          );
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

            Widget inset(Widget child) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: child,
            );
            return ListView(
              padding: PlusRoom.under(
                context,
                const EdgeInsets.only(bottom: 24),
              ),
              children: riseEach([
                PageTop(
                  line: context.l10n.workingHere('${members.length}'),
                  end: FilledButton.icon(
                    key: const Key('staff-invite'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: () => _invite(
                      context,
                      shops: shops,
                      shopId: shopId,
                      shopName: auth.shopName ?? '',
                      me: me,
                      members: members,
                      pay: pay,
                    ),
                    icon: const Icon(SolarIconsOutline.userPlus),
                    label: Text(context.l10n.invite),
                  ),
                ),
                _MemberList(
                  members: members,
                  card: (member, green) => _MemberCard(
                    member: member,
                    green: green,
                    me: me,
                    members: members,
                    shopId: shopId,
                    shops: shops,
                    pay: pay,
                  ),
                ),
                const SizedBox(height: 8),
                inset(ListPartHead(context.l10n.invited)),
                if (inviteSnapshot.hasError)
                  _Problem(
                    message: describeFirestoreError(
                      inviteSnapshot.error!,
                      'invites',
                    ),
                  )
                else if (invites.isEmpty)
                  inset(
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        context.l10n.nobodyWaitingToJoin,
                        style: kRowSmall,
                      ),
                    ),
                  )
                else
                  for (final invite in invites)
                    inset(
                      _PlainRow(
                        start: const Icon(
                          SolarIconsOutline.letter,
                          color: GreenWhite.greenInk,
                        ),
                        title: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            invite.email,
                            maxLines: 1,
                            style: kRowName,
                          ),
                        ),
                        line: Text(
                          [
                            context.l10n.claimedOnFirstSignIn(
                              roleLabel(context, invite.role),
                            ),
                            if (pay?.salary.invitePay[invite.email] != null)
                              context.l10n.payInviteKept(
                                payTermsLine(
                                  context.l10n,
                                  pay!.salary.invitePay[invite.email]!,
                                  pay.rules,
                                ),
                              ),
                          ].join('\n'),
                          key: Key('invite-sub-${invite.email}'),
                          style: kRowSmall,
                        ),
                        end: IconButton(
                          tooltip: context.l10n.withdraw,
                          style: softIconLook(context, danger: true),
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
                              canManage: context.read<AuthState>().can(
                                Perm.staffManage,
                              ),
                            );
                            if (context.mounted) _say(context, result);
                          },
                        ),
                      ),
                    ),
                const SizedBox(height: 8),
                inset(const _RolesCard()),
                if (auth.can(Perm.staffManage))
                  inset(
                    _FormerStaff(
                      shopId: shopId,
                      shops: shops,
                      members: members,
                    ),
                  ),
              ]),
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
    required StaffPay? pay,
  }) async {
    final controller = TextEditingController();
    var role = ShopRole.staff;
    String? emailError;
    final draft = PayTermsDraft();
    String? payError;

    final send = await showInputSheet<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => InputSheet(
          title: Text(context.l10n.inviteSomebody),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HelpAbove(
                title: context.l10n.email,
                body: context.l10n.claimFirstSignIn,
                child: BigBox(
                  controller: controller,
                  child: TextField(
                    textInputAction: TextInputAction.next,
                    controller: controller,
                    autofocus: true,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      label: FieldLabel(context.l10n.email),
                      errorText: emailError,
                      errorMaxLines: 3,
                    ),
                    onChanged: (_) {
                      if (emailError != null) setState(() => emailError = null);
                    },
                  ),
                ),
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
                _roleHelp(context, role),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (pay != null) ...[
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 4),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: HelpTitle(
                    key: const Key('invite-pay-title'),
                    text: context.l10n.payHoursTitle,
                    help: context.l10n.payHoursOptional,
                    size: 18,
                    beside: true,
                  ),
                ),
                const SizedBox(height: 12),
                PayTermsFields(
                  draft: draft,
                  // Pay is optional here: the heading says so.
                  amountRequired: false,
                  shop: pay.rules,
                  error: payError,
                  onChanged: () => setState(() => payError = null),
                ),
              ],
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
                  canManage: context.read<AuthState>().can(Perm.staffManage),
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
                // The pay is checked too: a wrong time is said here, not
                // found out on their first payslip.
                if (pay != null) {
                  final wrong = payTermsError(
                    context.l10n,
                    draft,
                    pay.rules,
                    optional: true,
                  );
                  if (wrong != null) {
                    setState(() => payError = wrong);
                    return;
                  }
                }
                Navigator.pop(context, true);
              },
              child: Text(context.l10n.saveInvite),
            ),
          ],
        ),
      ),
    );

    final rate = pay != null && !draft.isEmpty ? draft.toRate('') : null;
    if (send != true || !context.mounted) return;

    final result = await whileBusy(
      context,
      shops.invite(
        shopId: shopId,
        shopName: shopName,
        email: controller.text,
        role: role,
        actor: me,
        canManage: context.read<AuthState>().can(Perm.staffManage),
        existing: members,
        pay: rate,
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

/// The one line under the role picked on an invite. The usual words while
/// that role's switches are as they started; once the owner has changed
/// them, how many are on, so the line is never wrong.
String _roleHelp(BuildContext context, ShopRole role) {
  final auth = context.read<AuthState>();
  final changed = Perm.values.any((p) {
    final saved = auth.roles.stored(role, p);
    return saved != null && saved != startValue(role, p);
  });
  if (changed) {
    var old = false;
    try {
      old = context.read<SettingsRepository>().settings.staffSeeCosts;
    } on ProviderNotFoundException {
      // No settings above (a test).
    }
    final on = auth.roles.countOn(role, staffSeeCosts: old);
    final count = context.l10n.rolesCountOn('$on', '${Perm.values.length}');
    return '${roleLabel(context, role)}: $count';
  }
  return switch (role) {
    ShopRole.admin => context.l10n.staffRoleAdminShort,
    ShopRole.staff => context.l10n.staffRoleStaffShort,
    ShopRole.technician => context.l10n.staffRoleTechnicianShort,
  };
}

/// What a role is called in the shop's language.
///
/// The stored value is the enum; this is only what it is called on screen.
String roleLabel(BuildContext context, ShopRole role) => switch (role) {
  ShopRole.admin => context.l10n.roleAdmin,
  ShopRole.staff => context.l10n.roleStaff,
  ShopRole.technician => context.l10n.roleTechnician,
};

/// The pay side of the staff page: there only while attendance is on and the
/// shop's pay is kept (the owner's phone; see the class note on StaffScreen).
class StaffPay {
  const StaffPay(this.salary, this.rules);

  final SalaryRepository salary;

  /// The shop's attendance rules: what an empty time means.
  final AttendanceRules rules;

  static StaffPay? of(BuildContext context) {
    try {
      final attendance = context.watch<AttendanceRepository>();
      if (!attendance.enabled) return null;
      final salary = context.watch<SalaryRepository>();
      // Starts the pay readers, which also hand pay waiting on an invite to
      // whoever has joined (SalaryRepository.applyInvitePay).
      salary.load();
      return StaffPay(salary, attendance.rules);
    } on ProviderNotFoundException {
      return null;
    }
  }
}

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

/// The roles, what each can do, and where to change it. The page used to
/// start with a bare list, so nobody knew what "Admin" meant. Since the role
/// switches (owner, 2026-12-28) each role is a row the owner taps to open
/// its switches; the owner's own row is locked.
class _RolesCard extends StatelessWidget {
  const _RolesCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final auth = context.watch<AuthState>();
    final old = oldStaffSeeCosts(context);
    final total = Perm.values.length;
    Widget row(IconData icon, String title, int on, {ShopRole? opens}) {
      // The owner opens a role to change it; everybody else only reads.
      final tappable = opens != null && auth.isOwner;
      return DecoratedBox(
        decoration: kRowLine,
        child: InkWell(
          key: opens == null ? null : Key('roles-open-${opens.name}'),
          onTap: tappable ? () => openPage(context, rolePagePath(opens)) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                Icon(icon, size: 23, color: GreenWhite.greenInk),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        children: [
                          Text(title, style: kRowName),
                          Text(
                            l10n.rolesCountOn('$on', '$total'),
                            style: kRowSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      SplitBar([
                        (on, GreenWhite.green),
                        (total - on, GreenWhite.night),
                      ], height: 7),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 20,
                  child: opens == null
                      ? const Icon(
                          SolarIconsOutline.lock,
                          size: 18,
                          color: GreenWhite.greenInk,
                        )
                      : tappable
                      ? const Icon(SolarIconsOutline.altArrowRight, size: 18)
                      : null,
                ),
              ],
            ),
          ),
        ),
      );
    }

    int count(ShopRole r) => auth.roles.countOn(r, staffSeeCosts: old);
    return Column(
      key: const Key('staff-roles-card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListPartHead(
          l10n.staffRolesTitle,
          help:
              '${l10n.staffRolesHowTo}\n\n${l10n.owner}: ${l10n.rolesOwnerLine}',
        ),
        row(SolarIconsOutline.shop, l10n.owner, total),
        row(
          SolarIconsOutline.shieldUser,
          l10n.roleAdmin,
          count(ShopRole.admin),
          opens: ShopRole.admin,
        ),
        row(
          SolarIconsOutline.userId,
          l10n.roleStaff,
          count(ShopRole.staff),
          opens: ShopRole.staff,
        ),
        row(
          SolarIconsOutline.sledgehammer,
          l10n.roleTechnician,
          count(ShopRole.technician),
          opens: ShopRole.technician,
        ),
      ],
    );
  }
}

/// One line of the page: a mark, a name, what is known, and its button.
class _PlainRow extends StatelessWidget {
  const _PlainRow({
    super.key,
    required this.start,
    required this.title,
    required this.line,
    required this.end,
    this.onTap,
  });

  final Widget start;
  final Widget title;
  final Widget line;
  final Widget end;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: kRowLine,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            start,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [title, line],
              ),
            ),
            const SizedBox(width: 10),
            end,
          ],
        ),
      ),
    ),
  );
}

class _MemberList extends StatefulWidget {
  const _MemberList({required this.members, required this.card});

  final List<ShopMember> members;
  final Widget Function(ShopMember member, bool green) card;

  @override
  State<_MemberList> createState() => _MemberListState();
}

class _MemberListState extends State<_MemberList> {
  String _query = SearchMemory.read('staff');

  @override
  Widget build(BuildContext context) {
    // A shop of two or three needs no box to find someone in.
    final searchable = widget.members.length > 5;
    final query = searchable ? _query : '';
    final shown = widget.members
        .where(
          (m) => matchesQuery(query, [
            m.name,
            m.email,
            roleLabel(context, m.role),
          ]),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (searchable)
          NavySearchBlock(
            fieldKey: const Key('staff-search'),
            memoryKey: 'staff',
            hint: context.l10n.searchEverythingHint,
            onChanged: (v) => setState(() => _query = v),
          ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.noMatchFor(query),
              key: const Key('staff-no-match'),
              textAlign: TextAlign.center,
            ),
          ),
        for (final (i, m) in shown.indexed) widget.card(m, i.isOdd),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.green,
    required this.me,
    required this.members,
    required this.shopId,
    required this.shops,
    this.pay,
  });

  final ShopMember member;
  final bool green;
  final ShopMember? me;
  final List<ShopMember> members;
  final String shopId;
  final ShopRepository shops;
  final StaffPay? pay;

  @override
  Widget build(BuildContext context) {
    final isMe = member.uid == me?.uid;
    final rate = pay?.salary.rates[member.uid];
    // The repairs given to them that are still open (R8).
    final openJobs = _openRepairs(context, member.uid, watch: true);
    final reward = _rewardWallet(context);
    // Until the payments made are read every reward looks unpaid: the due
    // is not said and Pay waits (flow review 34).
    final rewardKnown = _payoutsKnown(context);

    // What is known about them, each under its own small name.
    Widget fact(String words, String value, Key key, {Color? color}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(words, style: kRowSmall),
        Text(
          value,
          key: key,
          style: TextStyle(
            fontSize: 14,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: color ?? GreenWhite.ink,
          ),
        ),
      ],
    );
    final facts = [
      if (pay != null && (rate != null || !member.isAdmin))
        fact(
          context.l10n.payHoursTitle,
          rate == null
              ? context.l10n.salNoRate
              : payTermsLine(context.l10n, rate, pay!.rules),
          Key('member-pay-${member.uid}'),
          color: rate == null ? GreenWhite.lossInk : null,
        ),
      if (openJobs > 0)
        fact(
          context.l10n.staffJobsWord,
          '$openJobs',
          Key('member-jobs-${member.uid}'),
        ),
      if (reward != null && !reward.isEmpty && rewardKnown)
        fact(
          context.l10n.staffRewardWord,
          rupees(reward.due),
          Key('member-reward-${member.uid}'),
          color: GreenWhite.greenInk,
        ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: kRowLine,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  PersonPhoto(
                    photo: member.photo,
                    size: 48,
                    child: LetterDot(
                      member.label,
                      letters: _initials(member),
                      size: 48,
                      green: green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: kRowName,
                        ),
                        Text(
                          [
                            roleLabel(context, member.role),
                            if (member.isOwner) context.l10n.owner,
                            if (isMe) context.l10n.you,
                          ].join(' · '),
                          style: kRowSmall.copyWith(
                            fontWeight: FontWeight.w600,
                            color: GreenWhite.greenInk,
                          ),
                        ),
                        if (member.email.isNotEmpty)
                          // The whole address on one line, smaller if it has
                          // to be, never cut mid-word.
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              member.email,
                              maxLines: 1,
                              style: kRowSmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    key: Key('member-actions-${member.uid}'),
                    style: softIconLook(context),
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
                            if (reward != null && !reward.isEmpty)
                              ListTile(
                                key: const Key('member-reward'),
                                leading: const Icon(SolarIconsOutline.star),
                                title: Text(context.l10n.staffPayReward),
                                subtitle: Text(
                                  rewardSentence(
                                    context.l10n,
                                    reward,
                                    known: rewardKnown,
                                  ),
                                ),
                                enabled: rewardKnown,
                                onTap: () => Navigator.of(sheet).pop('reward'),
                              ),
                            if (pay != null)
                              ListTile(
                                key: const Key('member-pay'),
                                leading: const Icon(SolarIconsOutline.banknote),
                                title: Text(context.l10n.payHoursTitle),
                                subtitle: Text(
                                  rate == null
                                      ? context.l10n.salNoRate
                                      : payTermsLine(
                                          context.l10n,
                                          rate,
                                          pay!.rules,
                                        ),
                                ),
                                onTap: () => Navigator.of(sheet).pop('pay'),
                              ),
                            // A blocked choice stays visible, greyed, with the reason
                            // under it — the only admin cannot demote or remove
                            // themselves (report 2, "for you to check").
                            for (final role in ShopRole.values)
                              if (role != member.role)
                                Builder(
                                  builder: (_) {
                                    final block = roleChangeBlockFor(
                                      actor: me,
                                      canManage: context.read<AuthState>().can(
                                        Perm.staffManage,
                                      ),
                                      target: member,
                                      role: role,
                                      allMembers: members,
                                    );
                                    return ListTile(
                                      key: Key('member-role-${role.name}'),
                                      enabled: block == null,
                                      leading: const Icon(
                                        SolarIconsOutline.userId,
                                      ),
                                      title: Text(
                                        context.l10n.makeRole(
                                          roleLabel(
                                            context,
                                            role,
                                          ).toLowerCase(),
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
                                          Navigator.of(sheet)
                                              .pop('role:${role.name}'),
                                    );
                                  },
                                ),
                            Builder(
                              builder: (_) {
                                final block = removeBlockFor(
                                  actor: me,
                                  canManage: context.read<AuthState>().can(
                                    Perm.staffManage,
                                  ),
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
                                    style: block == null
                                        ? TextStyle(color: red)
                                        : null,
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
                                      Navigator.of(sheet).pop('remove'),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                      if (choice != null && context.mounted) {
                        _choose(context, choice);
                      }
                    },
                  ),
                ],
              ),
              if (facts.isNotEmpty) ...[
                const SizedBox(height: 9),
                Wrap(spacing: 26, runSpacing: 6, children: facts),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Their rating rewards (earned, paid, due), or null when the shop does
  /// not keep ratings here (a test without them).
  RewardWallet? _rewardWallet(BuildContext context, {bool listen = true}) {
    try {
      final ratings = Provider.of<RatingRepository>(context, listen: listen);
      // The owner's page: the payouts are theirs to read.
      ratings.loadPayouts();
      final data = RewardData.of(context, listen: listen);
      return data == null ? null : walletFor('uid:${member.uid}', data.wallets);
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// The payments made have been read (true when ratings are not kept
  /// here, so nothing waits on them).
  bool _payoutsKnown(BuildContext context, {bool listen = true}) {
    try {
      return Provider.of<RatingRepository>(context, listen: listen).payoutsRead;
    } on ProviderNotFoundException {
      return true;
    }
  }

  Future<void> _choose(BuildContext context, String choice) async {
    if (choice == 'reward') {
      final reward = _rewardWallet(context, listen: false);
      if (reward != null && _payoutsKnown(context, listen: false)) {
        await showRewardPaySheet(context, wallet: reward, name: member.label);
      }
      return;
    }
    final staffPay = pay;
    if (choice == 'pay' && staffPay != null) {
      final rate = await showPayTermsSheet(
        context,
        uid: member.uid,
        shop: staffPay.rules,
        current: staffPay.salary.rates[member.uid],
        title: context.l10n.payHoursTitle,
      );
      if (rate == null || !context.mounted) return;
      await staffPay.salary.setRate(rate);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.paySaved)));
      }
      return;
    }
    if (choice.startsWith('role:')) {
      final role = roleFrom(choice.substring('role:'.length));
      // One tap changed what somebody can see. Asked first (report 2 #7).
      final sure = await confirmSheet(
        context,
        title: context.l10n.makeRoleQuestion(
          member.label,
          roleLabel(context, role).toLowerCase(),
        ),
        body: switch (role) {
          ShopRole.admin => context.l10n.makeAdminBody,
          ShopRole.staff => context.l10n.makeStaffBody,
          ShopRole.technician => context.l10n.makeTechnicianBody,
        },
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
          canManage: context.read<AuthState>().can(Perm.staffManage),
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
    // Their open repairs too, the same count as on their card (flow
    // review 44): after they go, nobody signs in as those jobs' technician.
    final openJobs = _openRepairs(context, member.uid);
    final confirmed = await confirmSheet(
      context,
      title: context.l10n.removeNamed(member.label),
      body: [
        context.l10n.loseAccessNow,
        if (openTasks > 0) context.l10n.removeOpenTasks(openTasks),
        if (openJobs > 0) context.l10n.removeOpenRepairs('$openJobs'),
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
        canManage: context.read<AuthState>().can(Perm.staffManage),
        allMembers: members,
      ),
    );
    if (context.mounted) {
      _say(context, result, okMessage: context.l10n.removed);
    }
  }

  /// The repairs given to [uid] that are still open: the count on their
  /// card and in the Remove question.
  static int _openRepairs(
    BuildContext context,
    String uid, {
    bool watch = false,
  }) {
    try {
      final repairs = watch
          ? context.watch<ServiceRepository>()
          : context.read<ServiceRepository>();
      return repairs.orders
          .where((o) => o.technicianUid == uid && !o.closed)
          .length;
    } on ProviderNotFoundException {
      // Pumped without repairs in a test.
      return 0;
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
            const SizedBox(height: 8),
            ListPartHead(
              l10n.formerStaff,
              key: const Key('former-staff-title'),
              help: l10n.formerStaffHint,
            ),
            for (final f in all)
              _PlainRow(
                key: Key('former-${f.uid}'),
                start: LetterDot(
                  f.label,
                  letters: f.label.isEmpty ? null : initialsOf(f.label),
                  size: 40,
                ),
                title: Text(
                  f.label.isEmpty ? l10n.formerUnnamed : f.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kRowName,
                ),
                line: Text(
                  f.leftAt == null
                      ? l10n.formerLeftUnknown
                      : l10n.formerLeftOn(formatDay(f.leftAt!)),
                  style: kRowSmall,
                ),
                end: const Icon(SolarIconsOutline.altArrowRight, size: 18),
                onTap: () => context.push(
                  '/attendance/${f.uid}'
                  '?name=${Uri.encodeQueryComponent(f.label)}',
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
