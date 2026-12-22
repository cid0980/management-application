import 'package:solar_icons/solar_icons.dart';

import '../widgets/rise_in.dart';
import '../widgets/busy_button.dart';
import '../../l10n/rule_messages.dart';
import '../../domain/shops/membership.dart';

import 'package:flutter/material.dart';

import '../theme/green_white.dart';

import 'package:provider/provider.dart';

import '../theme/app_theme.dart';

import '../../app/auth_state.dart';
import '../../app/nav.dart';
import '../../l10n/l10n.dart';
import '../../domain/common/search.dart';
import '../tour/app_tour.dart';
import '../screens/search/page_finder.dart';
import '../widgets/shop_ui.dart' show NavySearchBlock;
import '../screens/attendance/attendance_screens.dart';
import '../widgets/input_sheet.dart';
import '../theme/label_above_border.dart' show boxIcon;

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
    final user = auth.user;
    // Settings is on the owner's bar and here too: nobody has to look for it.
    final onBar = {
      for (final d in kBottomNav)
        if (d.path != '/admin/settings') d.path,
    };
    final items = kNavItems
        .where((i) => i.visibleTo(isAdmin: auth.isAdmin))
        .where((i) => !onBar.contains(i.path))
        // Attendance only where the shop has it switched on.
        .where((i) => i.path != '/attendance' || attendanceOf(context) != null)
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
    Widget row(NavItem item) => ListTile(
      key: Key('more-${item.path}'),
      leading: Icon(item.icon, color: GreenWhite.greenInk),
      title: Text(item.labelIn(context.l10n)),
      trailing: const Icon(SolarIconsOutline.altArrowRight),
      onTap: () => openPage(context, item.path),
    );
    // Under a few headings rather than one long list, so a page is found
    // by what it is about. An area not named here still shows, under Other.
    final l10n = context.l10n;
    final sections = <(String?, List<String>)>[
      (
        l10n.moreGroupMoney,
        [
          '/due-payments',
          '/expenses',
          '/suppliers',
          '/outside-labour',
          '/reports',
        ],
      ),
      (
        l10n.moreGroupStock,
        ['/products', '/admin/labels', '/scanner', '/label-printer'],
      ),
      (
        l10n.moreGroupPeople,
        ['/customers', '/admin/staff', '/attendance', '/admin/import-contacts'],
      ),
      (
        l10n.moreGroupWork,
        ['/enquiries', '/admin/tasks', '/tasks', '/admin/ratings'],
      ),
      (null, ['/admin/settings']),
    ];
    final named = {for (final (_, paths) in sections) ...paths};
    final others = items.where((i) => !named.contains(i.path)).toList();
    final heading = Theme.of(context).textTheme.titleSmall
        ?.copyWith(color: AppTheme.textSecondary);
    List<Widget> section(String? title, List<NavItem> rows) => rows.isEmpty
        ? const []
        : [
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
                child: Text(title, style: heading),
              ),
            group([for (final r in rows) row(r)]),
            const SizedBox(height: 12),
          ];
    final error = Theme.of(context).colorScheme.error;

    final tours = ListTile(
      key: const Key('more-tours'),
      leading: const Icon(
        SolarIconsOutline.squareAcademicCap,
        color: GreenWhite.greenInk,
      ),
      title: Text(l10n.tourMenuTitle),
      trailing: const Icon(SolarIconsOutline.altArrowRight),
      onTap: () => showTourMenu(
        context,
        canOpen: (path) {
          final nav = kNavItems.where((i) => i.path == path);
          return nav.isEmpty ||
              nav.every((i) => i.visibleTo(isAdmin: auth.isAdmin));
        },
      ),
    );
    final logout = ListTile(
      leading: const Icon(SolarIconsOutline.logout, color: GreenWhite.greenInk),
      title: Text(context.l10n.navLogout),
      key: const Key('more-logout'),
      // Asked first: it sits right above "Delete my account" (report 2).
      onTap: () async {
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
      },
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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: riseEach([
        // Who is signed in, and as what.
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            key: const Key('more-profile'),
            // The shop's name, address and GST (owner, 2026-12-22). Staff
            // have no Settings, so theirs only says who they are.
            onTap: auth.isAdmin
                ? () => openPage(context, '/admin/settings/shop')
                : null,
            trailing: auth.isAdmin
                ? const Icon(SolarIconsOutline.altArrowRight)
                : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            leading: CircleAvatar(
              backgroundColor: GreenWhite.green,
              foregroundColor: Colors.white,
              child: Text(
                user?.initials ?? '?',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            title: Text(
              user?.label ?? context.l10n.signedOut,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              [
                if (auth.shopName != null) auth.shopName!,
                // In the shop's language, not "admin" (#43).
                if (user != null)
                  user.isAdmin
                      ? context.l10n.roleAdmin
                      : context.l10n.roleStaff,
              ].where((p) => p.isNotEmpty).join(' · '),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final (title, paths) in sections)
          ...section(title, [
            for (final p in paths) ...items.where((i) => i.path == p),
          ]),
        ...section(l10n.moreGroupOther, others),
        // Staff have no Settings, so the tours are here for everyone.
        group([tours]),
        const SizedBox(height: 12),
        group([logout, remove]),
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
            hint: l10n.moreSearchHint,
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
