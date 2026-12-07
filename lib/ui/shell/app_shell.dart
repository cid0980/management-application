import '../widgets/input_sheet.dart';

import 'dart:math' as math;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

import 'package:go_router/go_router.dart';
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
import 'page_intro.dart';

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
        appBar: location == '/dashboard'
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
                  // Brings back the "What is this for?" box once closed.
                  PageIntroButton(location: location),
                  IconButton(
                    key: const Key('page-tour'),
                    tooltip: context.l10n.tourThisPage,
                    icon: const Icon(Icons.help_outline),
                    onPressed: () => runTourHere(context, location),
                  ),
                ],
              ),
        body: Column(
          children: [
            // Home has no app bar, so the space under the clock and battery
            // is a solid strip here, and nothing below it can scroll into
            // it (report 2 #18; SafeArea alone did not hold on the phone).
            if (location == '/dashboard')
              Container(
                key: const Key('status-bar-strip'),
                color: Forest.canvas,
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
              child: location == '/dashboard'
                  ? MediaQuery(
                      data: MediaQuery.of(context)
                          .removePadding(removeTop: true)
                          .removeViewPadding(removeTop: true),
                      child: child,
                    )
                  : child,
            ),
          ],
        ),
        bottomNavigationBar: _BottomBar(location: location),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    // An area with no tab of its own (Customers, Settings…) was reached
    // through More, so More stays lit there — the bar never goes blank.
    final own = kBottomNav.indexWhere(
      (d) => d.path != kMorePath && AppShell._isActive(location, d.path),
    );
    final selected = own >= 0
        ? own
        : kBottomNav.indexWhere((d) => d.path == kMorePath);
    // The floating pill (Forest & Lime, the owner's 2026-11-25 design): the
    // open tab is a lime capsule with its name; the others keep a small name
    // under the icon, so nobody has to guess what an icon means.
    return ColoredBox(
      color: location == '/dashboard'
          ? Forest.canvas
          : Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: Material(
            key: const Key('nav-bar'),
            color: Forest.dock,
            elevation: 8,
            shadowColor: Colors.black45,
            shape: const StadiumBorder(),
            child: SizedBox(
              height: 62,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, dest) in kBottomNav.indexed)
                      Expanded(
                        child: _DockItem(
                          icon: i == selected
                              ? (dest.selectedIcon ?? dest.icon)
                              : dest.icon,
                          label: dest.labelIn(context.l10n),
                          active: i == selected,
                          onTap: () => context.go(dest.path),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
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
    const dim = Color(0xB3FFFFFF);
    final ink = active ? Forest.forest900 : dim;
    // Every tab the same width; the open one gets a small lime pill around
    // its own icon and name — not a bar stretched across the dock.
    return Semantics(
      selected: active,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: ShapeDecoration(
              color: active ? Forest.lime : Colors.transparent,
              shape: const StadiumBorder(),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: ink),
                const SizedBox(height: 1),
                // Shrunk to fit, never cut: Tamil names are long (report #12).
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                      color: ink,
                    ),
                  ),
                ),
              ],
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
              const Icon(Icons.cloud_off, size: 18),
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
