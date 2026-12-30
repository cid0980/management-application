import 'package:solar_icons/solar_icons.dart';

import '../widgets/rise_in.dart';
import '../widgets/busy_button.dart';
import '../../l10n/rule_messages.dart';
import '../../domain/shops/membership.dart';

import 'package:flutter/material.dart';

import '../theme/green_white.dart';

import 'package:provider/provider.dart';

import '../../app/auth_state.dart';
import '../../app/nav.dart';
import '../../data/expense_repository.dart';
import '../../data/sales_repository.dart';
import '../../data/service_repository.dart';
import '../../domain/common/dates.dart';
import '../../domain/common/money.dart';
import '../../domain/dashboard/board.dart';
import '../../domain/expenses/expense.dart';
import '../../domain/sales/due_payments.dart';
import '../../domain/service/repair_dues.dart';
import '../../l10n/l10n.dart';
import '../../domain/common/search.dart';
import '../tour/app_tour.dart';
import '../screens/ratings/reward_wallets.dart';
import '../screens/search/page_finder.dart';
import '../screens/settings/settings_rows.dart';
import '../theme/money_eye.dart';
import '../widgets/press_dip.dart';
import '../widgets/shop_ui.dart' show NavySearchBlock;
import '../screens/attendance/attendance_screens.dart';
import '../widgets/input_sheet.dart';
import '../theme/label_above_border.dart' show boxIcon;
import 'my_day_card.dart';
import 'plus_room.dart';
import '../theme/shop_icons.dart';

/// The More tab: every area the bottom bar has no room for, then logout.
///
/// This is what the side menu used to hold, minus the four areas that already
/// have a tab — listing Service twice would only make staff wonder whether
/// they are the same place.
///
/// The box on top finds a page or a setting by its name, or by the words
/// people use for it (owner, 2026-12-22). It is empty each time More opens:
/// this is a menu, and a word left behind would hide most of it.
class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    // The tabs are on the bar; Settings is not, so it is here, first.
    final onBar = {for (final d in kBottomNav) d.path};
    final items = kNavItems
        .where((i) => i.visibleWith(auth.can))
        .where((i) => !onBar.contains(i.path))
        // Attendance only where the shop has it switched on.
        .where((i) => i.path != '/attendance' || attendanceOf(context) != null)
        .where((i) => i.path != '/my-wallet' || rewardsEverSet(context))
        .toList();

    Widget group(List<Widget> rows) => Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: 56),
            r,
          ],
        ],
      ),
    );
    final l10n = context.l10n;
    // Four large tiles with today's figures, the rest small icons under two
    // names, one tap each (look M1, owner, 30 Dec 2026). An area not named
    // here still shows, under Other.
    const large = ['/due-payments', '/reports', '/expenses', '/admin/settings'];
    var tiles = [for (final p in large) ...items.where((i) => i.path == p)];
    // Staff see few of them: one alone is an icon like the rest.
    if (tiles.length < 2) tiles = const [];
    final sections = <(String, List<String>)>[
      (
        l10n.moreGroupMoneyStock,
        [
          '/due-payments',
          '/expenses',
          // Owner only (change F).
          '/owed-to-sellers',
          '/suppliers',
          '/outside-labour',
          '/products',
          '/admin/labels',
          '/scanner',
          '/label-printer',
        ],
      ),
      (
        l10n.moreGroupPeopleWork,
        [
          '/customers',
          '/admin/staff',
          '/attendance',
          '/enquiries',
          '/admin/tasks',
          '/tasks',
          '/admin/ratings',
          '/my-wallet',
          '/admin/import-contacts',
        ],
      ),
    ];
    final named = {for (final (_, paths) in sections) ...paths, ...large};
    final others = items.where((i) => !named.contains(i.path)).toList();
    Widget icon(NavItem item) => MoreIcon(
      key: Key('more-${item.path}'),
      icon: _solid[item.path] ?? item.icon,
      label: item.labelIn(l10n),
      onTap: () => openPage(context, item.path),
    );
    List<Widget> section(String title, List<Widget> icons) => icons.isEmpty
        ? const []
        : [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: GreenWhite.ink,
                ),
              ),
            ),
            MoreIconGrid(icons: icons),
            const SizedBox(height: 10),
          ];
    final error = Theme.of(context).colorScheme.error;
    void openTours() => showTourMenu(
      context,
      canOpen: (path) {
        final nav = kNavItems.where((i) => i.path == path);
        return nav.isEmpty || nav.every((i) => i.visibleWith(auth.can));
      },
    );

    final tours = ListTile(
      key: const Key('more-tours'),
      leading: const Icon(
        SolarIconsOutline.squareAcademicCap,
        color: GreenWhite.greenInk,
      ),
      title: Text(l10n.tourMenuTitle),
      trailing: const Icon(SolarIconsOutline.altArrowRight),
      onTap: openTours,
    );
    final logout = ListTile(
      leading: const Icon(SolarIconsOutline.logout, color: GreenWhite.greenInk),
      title: Text(context.l10n.navLogout),
      key: const Key('more-logout'),
      // Asked first: it sits right above "Delete my account" (report 2).
      onTap: () => confirmSignOut(context),
    );
    // A Google Play requirement for any app with sign-up. Last, and
    // red, so it is findable without being tapped by accident.
    final remove = ListTile(
      key: const Key('delete-account'),
      leading: Icon(SolarIconsOutline.userMinus, color: error),
      title: Text(context.l10n.deleteMyAccount, style: TextStyle(color: error)),
      onTap: () => _confirmDelete(context),
    );

    final menu = ListView(
      padding: PlusRoom.under(
        context,
        const EdgeInsets.fromLTRB(16, 4, 16, 24),
      ),
      children: riseEach([
        // Who is signed in, and their day: punch and work for staff, who
        // is in for the owner. Tapped, it opens the profile (2026-12-22).
        const MyDayCard(),
        const SizedBox(height: 12),
        if (tiles.isNotEmpty) ...[
          SettingsTiles(
            tiles: [
              for (final t in tiles)
                SettingsTile(
                  key: Key('more-${t.path}'),
                  icon: _solid[t.path] ?? t.icon,
                  title: t.labelIn(l10n),
                  now: _now(context, t.path),
                  tone: switch (t.path) {
                    '/due-payments' => TileTone.green,
                    '/admin/settings' => TileTone.black,
                    _ => TileTone.soft,
                  },
                  onTap: () => openPage(context, t.path),
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        for (final (title, paths) in sections)
          ...section(title, [
            for (final p in paths)
              ...items
                  .where((i) => i.path == p && !tiles.contains(i))
                  .map(icon),
            // Staff have no Settings, so the tours are here for everyone.
            if (title == l10n.moreGroupPeopleWork)
              MoreIcon(
                key: const Key('more-tours'),
                icon: SolarIconsBold.squareAcademicCap,
                label: l10n.tourMenuTitle,
                onTap: openTours,
              ),
          ]),
        ...section(l10n.moreGroupOther, others.map(icon).toList()),
        const SizedBox(height: 4),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _EndButton(
                  key: const Key('more-logout'),
                  icon: SolarIconsOutline.logout,
                  label: l10n.navLogout,
                  // Asked first: it sits beside "Delete my account".
                  onTap: () => confirmSignOut(context),
                ),
              ),
              const SizedBox(width: 10),
              // A Google Play requirement for any app with sign-up. Last,
              // and red, so it is findable without being tapped by accident.
              Expanded(
                child: _EndButton(
                  key: const Key('delete-account'),
                  icon: SolarIconsOutline.userMinus,
                  label: l10n.deleteMyAccount,
                  ink: error,
                  onTap: () => _confirmDelete(context),
                ),
              ),
            ],
          ),
        ),
      ]),
    );

    return Column(
      children: [
        // Stays put while the menu scrolls, as on every list. A type box
        // needs Material above it when More is shown on its own (a test).
        Material(
          type: MaterialType.transparency,
          child: NavySearchBlock(
            fieldKey: const Key('more-search'),
            clearable: true,
            hint: l10n.searchTry(l10n.searchTryMore1, l10n.searchTryMore2),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          // Kept under the results, so clearing the box is back where the
          // menu was.
          child: Stack(
            fit: StackFit.expand,
            children: [
              Offstage(offstage: _searching, child: menu),
              if (_searching)
                _found(context, group, [
                  (l10n.tourMenuTitle, tours),
                  (l10n.navLogout, logout),
                  (l10n.deleteMyAccount, remove),
                ]),
            ],
          ),
        ),
      ],
    );
  }

  /// The solid icon of each page, as on the Settings tiles.
  static const _solid = {
    '/due-payments': SolarIconsBold.walletMoney,
    '/reports': SolarIconsBold.chartSquare,
    '/expenses': SolarIconsBold.banknote,
    '/admin/settings': SolarIconsBold.settings,
    '/owed-to-sellers': SolarIconsBold.cardTransfer,
    '/suppliers': SolarIconsBold.delivery,
    '/outside-labour': SolarIconsBold.handShake,
    '/products': SolarIconsBold.box,
    '/admin/labels': SolarIconsBold.tag,
    '/scanner': ShopIcons.scan,
    '/label-printer': SolarIconsBold.printer,
    '/customers': SolarIconsBold.usersGroupRounded,
    '/admin/staff': SolarIconsBold.userId,
    '/attendance': SolarIconsBold.userCheckRounded,
    '/enquiries': SolarIconsBold.chatRoundDots,
    '/admin/tasks': SolarIconsBold.checklist,
    '/tasks': SolarIconsBold.checklist,
    '/admin/ratings': SolarIconsBold.star,
    '/my-wallet': SolarIconsBold.wallet,
    '/admin/import-contacts': SolarIconsBold.userPlus,
  };

  /// The figure under a large tile's name: the same sums as its page.
  /// Hidden while Home's eye hides the amounts.
  String? _now(BuildContext context, String path) {
    final l10n = context.l10n;
    if (path == '/admin/settings') return l10n.moreTileSettings;
    if (MoneyEye.hidden) return '₹ •••••';
    final now = DateTime.now();
    try {
      switch (path) {
        case '/due-payments':
          final owed = combinedDues(
            dueAccounts(context.watch<SalesRepository>().sales),
            repairDueAccounts(context.watch<ServiceRepository>().orders),
          ).total;
          return owed > 0
              ? l10n.moreTileDue(rupees(owed))
              : l10n.moreTileDueNone;
        case '/reports':
          final sales = context.watch<SalesRepository>().sales;
          return '${l10n.homeTodaysSales} ${rupees(takingsOn(sales, now))}';
        case '/expenses':
          final all = context.watch<ExpenseRepository>().expenses;
          final spent = summarizeExpenses(all, DateRange.day(now)).total;
          return l10n.moreTileToday(rupees(spent));
      }
    } on ProviderNotFoundException {
      return null; // More on its own, with no records to read (a test).
    }
    return null;
  }

  bool get _searching => _query.trim().length > 1;

  /// The pages and settings that match, and More's own three buttons.
  Widget _found(
    BuildContext context,
    Widget Function(List<Widget>) group,
    List<(String, Widget)> own,
  ) {
    final rows = [
      for (final (title, icon, route) in pagesFor(context, _query))
        // Attendance only where the shop has it switched on.
        if (route != '/attendance' || attendanceOf(context) != null)
          ListTile(
            key: Key('more-found-$route'),
            leading: Icon(icon, color: GreenWhite.greenInk),
            title: Text(title),
            trailing: const Icon(SolarIconsOutline.altArrowRight),
            onTap: () {
              FocusScope.of(context).unfocus();
              openPage(context, route);
            },
          ),
      for (final (title, row) in own)
        if (matchesQuery(_query, [title])) row,
    ];
    return ListView(
      key: const Key('more-results'),
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.noMatchFor(_query.trim()),
              key: const Key('more-no-match'),
              textAlign: TextAlign.center,
            ),
          )
        else
          group(rows),
      ],
    );
  }

  /// The sheet does the deleting itself, so a wrong or empty password is
  /// said under the box and the sheet stays open (report 3 #3).
  Future<void> _confirmDelete(BuildContext context) =>
      openDeleteAccountSheet(context);
}

/// Small icons with their names, four in a row; three where the words are
/// long (Tamil, Hindi) or the phone's letters are large.
class MoreIconGrid extends StatelessWidget {
  const MoreIconGrid({super.key, required this.icons});

  final List<Widget> icons;

  @override
  Widget build(BuildContext context) {
    final big = MediaQuery.textScalerOf(context).scale(10) > 11.5;
    final english = Localizations.localeOf(context).languageCode == 'en';
    final across = english && !big ? 4 : 3;
    return Column(
      children: [
        for (var i = 0; i < icons.length; i += across)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = i; j < i + across; j++)
                  Expanded(
                    child: j < icons.length ? icons[j] : const SizedBox(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One page of the app: its solid icon on a raised green key, its name under.
class MoreIcon extends StatelessWidget {
  const MoreIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressDip(
    child: Semantics(
      container: true,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: GreenWhite.soft,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: GreenWhite.softEdge,
                        offset: Offset(0, 3),
                      ),
                    ],
                    border: Border.fromBorderSide(
                      BorderSide(color: GreenWhite.edge),
                    ),
                  ),
                  child: Icon(icon, size: 27, color: GreenWhite.greenInk),
                ),
                const SizedBox(height: 9),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: GreenWhite.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Logout and Delete my account, side by side at the end.
class _EndButton extends StatelessWidget {
  const _EndButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.ink = GreenWhite.greenInk,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color ink;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      foregroundColor: ink,
      side: BorderSide(color: ink),
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    onPressed: onTap,
    icon: Icon(icon, size: 19),
    label: Text(label, textAlign: TextAlign.center),
  );
}

/// Logout, asked first: from More, and from the profile page.
Future<void> confirmSignOut(BuildContext context) async {
  final auth = context.read<AuthState>();
  final sure = await confirmSheet(
    context,
    title: context.l10n.logoutQuestion,
    body: context.l10n.logoutBody,
    yes: context.l10n.navLogout,
    no: context.l10n.stayLoggedIn,
    yesKey: const Key('logout-confirm'),
    destructive: false,
  );
  if (sure) await auth.signOut();
}

/// The Delete my account sheet: from More, and from "Set up your shop" for
/// somebody who was removed from their shop and has none (owner's choice).
Future<void> openDeleteAccountSheet(BuildContext context) async {
  final auth = context.read<AuthState>();
  await showInputSheet<bool>(
    context: context,
    builder: (_) => _DeleteAccountDialog(auth: auth),
  );
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.auth});

  final AuthState auth;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _show = false;
  bool _busy = false;
  String? _error;

  /// Everybody in the shop, read once: the last person is warned, an owner
  /// is told who takes the shop over.
  List<ShopMember>? _members;

  @override
  void initState() {
    super.initState();
    widget.auth.shopMembers().then((m) {
      if (mounted) setState(() => _members = m);
    });
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final withGoogle = !widget.auth.signsInWithPassword;
    if (!withGoogle && _password.text.isEmpty) {
      setState(() => _error = l10n.passwordNeededToDelete);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final lang = Localizations.localeOf(context).languageCode;
    final problem = await widget.auth.deleteAccount(password: _password.text);
    if (!mounted) return;
    if (problem == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _error = ruleTextIn(lang, problem);
    });
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  /// What deleting means for the shop: nobody left, or who takes it over.
  List<Widget> _consequence(BuildContext context) {
    final members = _members;
    final me = widget.auth.user;
    if (members == null || me == null) return const [];
    final mine = members.where((m) => m.uid == me.uid).firstOrNull;
    if (mine == null) return const [];
    final error = Theme.of(context).colorScheme.error;
    if (members.length == 1) {
      return [
        const SizedBox(height: 12),
        Text(
          context.l10n.deleteAloneWarning,
          key: const Key('delete-alone-warning'),
          style: TextStyle(color: error, fontWeight: FontWeight.w700),
        ),
      ];
    }
    final heir = mine.isOwner ? nextOwnerFor(mine, members) : null;
    if (heir == null) return const [];
    return [
      const SizedBox(height: 12),
      Text(
        context.l10n.deleteOwnerHandover(heir.label),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;
    return InputSheet(
      title: Text(l10n.deleteMyAccount),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // No shop (removed, or never made one): nothing to be taken out
          // of (fix prompt 108, A8).
          Text(
            widget.auth.hasShop
                ? l10n.deleteAccountExplain
                : l10n.deleteAccountExplainNoShop,
          ),
          ..._consequence(context),
          const SizedBox(height: 16),
          // A Google login has no password: it confirms with Google.
          if (!widget.auth.signsInWithPassword) ...[
            Text(
              l10n.deleteConfirmWithGoogle,
              key: const Key('delete-account-google'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: error)),
            ],
          ] else
            TextField(
              key: const Key('delete-account-password'),
              controller: _password,
              obscureText: !_show,
              enableSuggestions: false,
              autocorrect: false,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: l10n.passwordToConfirm,
                errorText: _error,
                errorMaxLines: 4,
                suffixIcon: boxIcon(
                  IconButton(
                    tooltip: _show ? l10n.hidePassword : l10n.showPassword,
                    icon: Icon(
                      _show
                          ? SolarIconsOutline.eyeClosed
                          : SolarIconsOutline.eye,
                    ),
                    onPressed: () => setState(() => _show = !_show),
                  ),
                ),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        BusyButton(
          key: const Key('delete-account-confirm'),
          style: FilledButton.styleFrom(backgroundColor: error),
          busy: _busy,
          busyLabel: l10n.busyDeleting,
          onPressed: _delete,
          label: l10n.deleteForever,
        ),
      ],
    );
  }
}
