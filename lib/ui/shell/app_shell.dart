import '../widgets/input_sheet.dart';

import 'dart:math' as math;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/dashboard/board.dart' show QuickAction;

import '../../l10n/l10n.dart';

import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:provider/provider.dart';

import '../../app/auth_state.dart';
import '../../app/nav.dart';
import '../../data/demo_stores.dart' show TourSandbox;
import '../../data/recent_records.dart';
import '../../data/settings_repository.dart';
import '../../domain/search/global_search.dart' show isRecordPage;
import '../screens/settings/settings_screen.dart' show settingsTitleFor;
import '../theme/forest.dart';
import '../tour/app_tour.dart';
import 'app_shortcuts.dart';
import 'reminder_scheduler.dart';
import 'shop_widget_sync.dart';
import 'action_dial.dart';
import 'page_intro.dart';
import '../widgets/press_dip.dart';

/// The frame every signed-in screen sits in: a title bar, and a bottom bar of
/// five. Scan is the button inside the search boxes, not a tab.
///
/// No side menu — a hamburger drawer is a website habit and makes the app feel
/// like one. The bottom bar is the destinations staff move between all day,
/// and its last tab, More, lists everything else, so any area is still at most
/// two taps from anywhere.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  /// The nav item whose area the current location is in. A detail page
  /// (`/service/abc123`) belongs to its list (`/service`), so the bar does not
  /// go blank the moment someone opens a record.
  /// A bottom-bar tab's own page, or More: nowhere further up to go but
  /// another tab.
  static bool _isTabRoot(String location) =>
      location == kMorePath || kBottomNav.any((d) => d.path == location);

  /// Back: a page opened on top of another slides off to show it again;
  /// otherwise up a level ([backTarget]).
  static void _back(BuildContext context, String up) {
    if (openedOnTop(context)) {
      context.pop();
    } else {
      context.go(up);
    }
  }

  /// Home and the three tabs after it draw their own forest top (search
  /// inside it), so they have no title bar.
  static bool _ownTop(String location) =>
      location == '/dashboard' ||
      location == '/inventory/second-hand' ||
      location == '/service' ||
      location == '/sales';

  /// Full-screen editors bring their own Save bar where the dock would be;
  /// a detail page (a repair, a bill, a customer, a person's attendance, a
  /// settings page) has its own buttons at the bottom and Back at the top,
  /// so the dock and the + under it were one bar too many (owner: "extra
  /// and unnecessary"). The tab pages keep the dock.
  static bool _noDock(String location) =>
      location == '/admin/settings/labelDesign' ||
      isRecordPage(location) ||
      RegExp(r'^/attendance/[^/]+$').hasMatch(location) ||
      location.startsWith('/admin/settings/');

  static bool _isActive(String location, String path) =>
      location == path || location.startsWith('$path/');

  /// A record page just opened goes on the Search page's "Recently opened"
  /// — unless it is the tour's practice data.
  static void _remember(BuildContext context, String location) {
    if (!isRecordPage(location)) return;
    RecentRecords? recent;
    try {
      if (context.read<TourSandbox>().active) return;
    } on ProviderNotFoundException {
      // No tour in this app (a test): nothing to skip.
    }
    try {
      recent = context.read<RecentRecords>();
    } on ProviderNotFoundException {
      return;
    }
    final r = recent;
    WidgetsBinding.instance.addPostFrameCallback((_) => r.visit(location));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final isAdmin = auth.isAdmin;
    // Subscribed to route changes; the location is the page on top, which
    // may have been opened over another (openPage).
    GoRouterState.of(context);
    final location = currentUri(GoRouter.of(context)).path;
    _remember(context, location);
    // Made staff while an admin page is open (even one opened on top of
    // another): it closes at once, home (fix prompt 108, A8).
    if (!isAdmin &&
        (location.startsWith('/admin') || location.startsWith('/reports'))) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) GoRouter.of(context).go('/dashboard');
      });
    }
    final items = kNavItems
        .where((i) => i.visibleTo(isAdmin: isAdmin))
        .toList();
    final current = items.where((i) => _isActive(location, i.path)).toList();
    // A bottom-bar tab is called what its tab says (Mobiles, Repairs), so
    // the bar and the title never name the same place two ways.
    final tab = kBottomNav.where((d) => _isActive(location, d.path));
    final title = location == kMorePath
        ? context.l10n.tabMore
        : settingsTitleFor(context, location) ??
              (tab.isNotEmpty
                  ? tab.first.labelIn(context.l10n)
                  : current.isEmpty
                  ? context.l10n.appTitle
                  : current.first.labelIn(context.l10n));

    // Back goes up a level rather than out of the app — see [backTarget].
    final up = backTarget(location);
    return PopScope(
      canPop: up == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && up != null) _back(context, up);
      },
      child: Scaffold(
        // Home draws its own navy top block, with the search inside it.
        appBar: _ownTop(location)
            ? null
            : AppBar(
                // A page below a tab (a record, an area opened from More, a
                // setting) gets a back arrow, so the way out is on screen
                // and not only on the phone's own Back.
                automaticallyImplyLeading: false,
                leading: up == null || _isTabRoot(location)
                    ? null
                    : BackButton(onPressed: () => _back(context, up)),
                title: Text(title),
                // The tour for this page, on practice data.
                actions: [
                  // More left the dock for the +: each tab keeps a way in.
                  if (_isTabRoot(location) && location != kMorePath)
                    IconButton(
                      key: const Key('nav-more'),
                      tooltip: context.l10n.tabMore,
                      icon: const Icon(SolarIconsOutline.hamburgerMenu),
                      onPressed: () => context.go(kMorePath),
                    ),
                  // Brings back the "What is this for?" box once closed.
                  PageIntroButton(location: location),
                  IconButton(
                    key: const Key('page-tour'),
                    tooltip: context.l10n.tourThisPage,
                    icon: const Icon(SolarIconsOutline.questionCircle),
                    onPressed: () => runTourHere(context, location),
                  ),
                ],
              ),
        body: Column(
          children: [
            // Home has no app bar, so the space under the clock and battery
            // is a solid strip here, and nothing below it can scroll into
            // it (report 2 #18; SafeArea alone did not hold on the phone).
            if (_ownTop(location))
              Container(
                key: const Key('status-bar-strip'),
                // Home's forest header starts here, under the clock.
                color: Forest.forest900,
                height: math.max(
                  MediaQuery.viewPaddingOf(context).top,
                  MediaQuery.paddingOf(context).top,
                ),
              ),
            const OfflineBanner(),
            const _TourOffer(),
            // Long-press the app icon: New repair, Buy phone, New bill, Scan.
            const AppShortcuts(),
            // The morning reminder and call-backs, kept up to date.
            const ReminderScheduler(),
            // The phone's home-screen widget, kept in step with Home.
            const ShopWidgetSync(),
            // An account with no name is asked for one, once per session.
            const _AskName(),
            // What a page under More is for, until "Got it".
            PageIntro(location: location),
            Expanded(
              child: _ownTop(location)
                  // The body's own MediaQuery (Builder), not the shell's:
                  // the Scaffold has already made room for the keyboard
                  // there. Built from the shell's, the keyboard came back
                  // and the page made room for it a second time, squeezing
                  // Mobiles, Repairs and Sales to a sliver under the search
                  // box (owner's phone, 2026-12-13).
                  ? Builder(
                      builder: (body) => MediaQuery(
                        data: MediaQuery.of(body)
                            .removePadding(removeTop: true)
                            .removeViewPadding(removeTop: true),
                        child: child,
                      ),
                    )
                  // The + stands about half its height out of the dock. A
                  // page with buttons of its own at the bottom (a job's
                  // "Start the repair", Search) kept them under it; this
                  // band lifts the page clear of it (seen on the phone,
                  // 2026-12-08). The tab pages scroll on under the dock.
                  : Padding(
                      padding: EdgeInsets.only(
                        bottom: _noDock(location) ? 0 : _kPlusOverhang,
                      ),
                      child: child,
                    ),
            ),
          ],
        ),
        // On Home the dock floats over the page, which scrolls on under it
        // with no band behind the dock (the design, 2026-12-07).
        extendBody: _ownTop(location),
        bottomNavigationBar: _noDock(location)
            ? null
            : _BottomBar(location: location),
        // The + sits in the dock's empty middle slot, half above it.
        floatingActionButton: _noDock(location)
            ? null
            : ActionDial(
                // Each list page's + opens its own form; elsewhere the menu.
                direct: switch (location) {
                  '/inventory/second-hand' => QuickAction.purchase,
                  '/service' => QuickAction.serviceOrder,
                  '/sales' => QuickAction.sale,
                  _ => null,
                },
              ),
        floatingActionButtonLocation: const _DockCentre(),
      ),
    );
  }
}

/// How far the + (58 across, a 5 ring round it) stands above the dock's
/// top edge, with a little air.
const double _kPlusOverhang = 36;

/// Where the + goes: the middle of the dock, its centre a little above the
/// dock's own middle so it stands out of the bar.
class _DockCentre extends FloatingActionButtonLocation {
  const _DockCentre();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry g) {
    final x = (g.scaffoldSize.width - g.floatingActionButtonSize.width) / 2;
    // contentBottom is the top of the bottom bar; the dock starts 6 below
    // it. The +'s centre sits 4 above the dock's top edge.
    final y = g.contentBottom + 6 - 4 - g.floatingActionButtonSize.height / 2;
    return Offset(x, y);
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.location});

  final String location;

  /// The dock's tabs, in order: More is not one of them any more — it is
  /// reached from the avatar on Home and the menu button on each tab.
  static final _tabs = [
    for (final d in kBottomNav)
      if (d.path != kMorePath) d,
  ];

  @override
  Widget build(BuildContext context) {
    final own = _tabs.indexWhere((d) => AppShell._isActive(location, d.path));
    // The floating pill, icons only (the owner's call, 2026-12-07): the open
    // tab is a lime capsule round its icon. Names stay for screen readers
    // and as a long-press tooltip. The middle slot is left empty for the +.
    return ColoredBox(
      color: AppShell._ownTop(location)
          ? Colors.transparent
          : Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Material(
              key: const Key('nav-bar'),
              color: Forest.dock,
              shape: const StadiumBorder(),
              child: SizedBox(
                // 58: the design, ~10% smaller (owner's pick, 2026-12-07).
                height: 58,
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, dest) in _tabs.indexed) ...[
                        if (i == 2) const Spacer(),
                        Expanded(
                          child: _DockItem(
                            key: Key('nav-${dest.path}'),
                            icon: dest.icon,
                            label: dest.labelIn(context.l10n),
                            active: i == own,
                            onTap: () => context.go(dest.path),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Behind the phone's own buttons: a plain strip in the page's
          // colour, so on Home the page shows round the dock but not under
          // the system buttons.
          SizedBox(
            width: double.infinity,
            height: MediaQuery.paddingOf(context).bottom,
            child: ColoredBox(
              color: AppShell._ownTop(location)
                  ? Forest.canvas
                  : Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const dim = Color(0xB8F4F7F2);
    return Semantics(
      selected: active,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          // The press every button has (owner, 2026-12-14).
          child: PressDip(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              decoration: ShapeDecoration(
                color: active ? Forest.lime : Colors.transparent,
                shape: const StadiumBorder(),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 24,
                color: active ? Forest.forest900 : dim,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Offline — saved on this phone". Shown only while the server cannot be
/// reached; nothing is lost meanwhile, and saying so stops a bill being
/// entered twice because the first one "didn't go through".
///
/// Only after [delay] of being offline: every app start serves the cache
/// for a moment before the server answers, and a banner that flashes each
/// morning is one people learn to ignore.
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key, this.delay = const Duration(seconds: 4)});

  final Duration delay;

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  Timer? _timer;
  bool _show = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool offline;
    try {
      offline = context.watch<SettingsRepository>().offline;
    } on ProviderNotFoundException {
      offline = false;
    }
    if (!offline) {
      _timer?.cancel();
      _timer = null;
      _show = false;
    } else if (!_show && _timer == null) {
      _timer = Timer(widget.delay, () {
        if (mounted) setState(() => _show = true);
      });
    }
    if (!_show) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Material(
      key: const Key('offline-banner'),
      color: theme.colorScheme.tertiaryContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(SolarIconsOutline.cloudCross, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.offlineBanner,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Offers the app tour the first time anyone signs in on this phone — once,
/// whatever they answer. Draws nothing. Without [TourPrefs] (a test pumping
/// the shell bare) it offers nothing.
class _TourOffer extends StatefulWidget {
  const _TourOffer();

  @override
  State<_TourOffer> createState() => _TourOfferState();
}

class _TourOfferState extends State<_TourOffer> {
  bool _asked = false;

  /// Only once someone is signed in and in a shop. While the app is still
  /// finding out who is signed in, the router holds the home page for a
  /// moment before sending a signed-out phone to login — offering then put
  /// the sheet over the login page and used up the one offer before anyone
  /// had logged in.
  void _maybeOffer(AuthState auth) {
    if (_asked || auth.loading || !auth.signedIn || !auth.hasShop) return;
    _asked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      TourPrefs? prefs;
      try {
        prefs = context.read<TourPrefs>();
      } on ProviderNotFoundException {
        prefs = null;
      }
      if (prefs != null) unawaited(offerTourOnce(context, prefs));
    });
  }

  @override
  Widget build(BuildContext context) {
    AuthState? auth;
    try {
      auth = context.watch<AuthState>();
    } on ProviderNotFoundException {
      auth = null;
    }
    if (auth != null) _maybeOffer(auth);
    return const SizedBox.shrink();
  }
}

/// Asks a signed-in person with no name for one (fix prompt 108, A1), so
/// the shop never shows their email instead.
class _AskName extends StatefulWidget {
  const _AskName();

  @override
  State<_AskName> createState() => _AskNameState();
}

class _AskNameState extends State<_AskName> {
  bool _asked = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    if (!_asked && auth.needsName && auth.hasShop) {
      _asked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final name = await showInputSheet<String>(
          context: context,
          builder: (_) => const _NameSheet(),
        );
        if (name != null && name.trim().isNotEmpty) {
          await auth.setMyName(name);
        }
      });
    }
    return const SizedBox.shrink();
  }
}

class _NameSheet extends StatefulWidget {
  const _NameSheet();

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.askNameTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.askNameBody),
          const SizedBox(height: 12),
          TextField(
            key: const Key('ask-name'),
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.yourName,
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('ask-name-save'),
          onPressed: () {
            if (_name.text.trim().isEmpty) {
              setState(() => _error = l10n.askNameNeeded);
              return;
            }
            Navigator.of(context).pop(_name.text.trim());
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
