import '../../data/photo_queue.dart';
import '../widgets/page_top.dart' show PageName;
import '../widgets/input_sheet.dart';

import 'dart:math' as math;

import 'dart:async';

import '../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../domain/dashboard/board.dart' show QuickAction;

import '../../l10n/l10n.dart';

import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:provider/provider.dart';

import '../../app/auth_state.dart';
import '../../app/nav.dart';
import '../../app/router.dart' show routeAllowed;
import '../../domain/shops/permissions.dart';
import '../../data/demo_stores.dart' show TourSandbox;
import '../../data/recent_records.dart';
import '../../data/settings_repository.dart';
import '../../domain/search/global_search.dart' show isRecordPage;
import '../screens/settings/settings_screen.dart'
    show isBigTopSetting, settingsTitleFor;
import '../screens/shops/role_switches_screen.dart' show rolePageTitle;
import '../theme/form_look.dart';
import '../theme/green_white.dart';
import '../tour/app_tour.dart';
import 'app_shortcuts.dart';
import 'reminder_scheduler.dart';
import 'voice_announcer.dart';
import 'shop_widget_sync.dart';
import 'action_dial.dart';
import 'shell_plus_scope.dart';
import 'plus_room.dart';
import 'bar_hider.dart';
import 'page_intro.dart';
import '../widgets/press_dip.dart';
import '../widgets/assistant/assistant_bubble.dart';
import '../widgets/shop_sound.dart';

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
  ///
  /// The page is asked first, the way the phone's own Back asks it: a page
  /// with unsaved work (the sticker editor) says "Leave without saving?"
  /// and stays until the owner chooses. The arrow at the top once closed it
  /// without asking (R-27; owner, 2026-12-22: "Fix it").
  static void _back(BuildContext context, String up) {
    final pages = shellNavigatorOf(GoRouter.of(context));
    if (pages != null) {
      // The page on top, without taking it off (a predicate that stops at
      // once pops nothing).
      Route<dynamic>? top;
      pages.popUntil((route) {
        top = route;
        return true;
      });
      // Only a page that holds Back for itself is asked; every other page
      // goes where the arrow always took it.
      if (top?.popDisposition == RoutePopDisposition.doNotPop) {
        pages.maybePop();
        return;
      }
    }
    if (openedOnTop(context)) {
      context.pop();
    } else {
      context.go(up);
    }
  }

  /// Home and the three tabs after it draw their own top (search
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
      // The chat's own box is at the bottom.
      location == kChatPath ||
      isRecordPage(location) ||
      RegExp(r'^/attendance/[^/]+$').hasMatch(location) ||
      // A person's wallet: Pay is at the bottom.
      RegExp(r'^/admin/ratings/[^/]+$').hasMatch(location) ||
      location.startsWith('/admin/settings/');

  /// Pages that draw their own name in big letters ([PageTop]; owner, 30 Dec
  /// 2026).
  static bool _bigTop(String location) =>
      location == '/tasks' ||
      location == '/admin/tasks' ||
      location == '/suppliers' ||
      location == '/customers' ||
      location == '/expenses' ||
      location == '/due-payments' ||
      location == '/outside-labour' ||
      location == '/owed-to-sellers' ||
      location == '/products' ||
      location == '/enquiries' ||
      location == '/admin/staff' ||
      location == '/admin/ratings' ||
      location == '/admin/labels' ||
      location == '/attendance' ||
      location == '/admin/import-contacts' ||
      location == '/my-wallet' ||
      location == kProfilePath ||
      isBigTopSetting(location);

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
    // Made staff, or a switch turned off, while that page is open (even one
    // opened on top of another): it closes at once, home (fix prompt 108,
    // A8).
    if (!routeAllowed(location, auth.can)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) GoRouter.of(context).go('/dashboard');
      });
    }
    // Every page there is, not only the ones in this person's menu: the label
    // printer is under Settings for the owner, and was titled "Shop Manager".
    final current = kNavItems
        .where((i) => _isActive(location, i.path))
        .toList();
    // A bottom-bar tab is called what its tab says (Mobiles, Repairs), so
    // the bar and the title never name the same place two ways.
    final tab = kBottomNav.where((d) => _isActive(location, d.path));
    final title = location == kMorePath
        ? context.l10n.tabMore
        : location == kProfilePath
        ? context.l10n.profileTitle
        : location == '/search'
        ? context.l10n.searchTitle
        : location == kChatPath
        ? context.l10n.chatTitle
        : rolePageTitle(context, location) ??
              settingsTitleFor(context, location) ??
              (tab.isNotEmpty
                  ? tab.first.labelIn(context.l10n)
                  : current.isEmpty
                  ? context.l10n.appTitle
                  : current.first.labelIn(context.l10n));

    final bigTop = _bigTop(location);

    // Back goes up a level rather than out of the app — see [backTarget].
    final up = backTarget(location);
    return PopScope(
      canPop: up == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && up != null) _back(context, up);
      },
      child: BarHider(
        // The four tab pages, whose lists run on under the bar.
        enabled: _ownTop(location),
        location: location,
        builder: (context, shown, bringBack) => _pageLook(
          Scaffold(
            // Home draws its own top, with the search inside it.
            appBar: _ownTop(location)
                ? null
                : AppBar(
                    // A page below a tab (a record, an area opened from More, a
                    // setting) gets a back arrow, so the way out is on screen
                    // and not only on the phone's own Back.
                    automaticallyImplyLeading: false,
                    leading:
                        up == null ||
                            (_isTabRoot(location) && !openedOnTop(context))
                        ? null
                        : BackButton(onPressed: () => _back(context, up)),
                    // Said in big letters by the page itself ([PageTop]).
                    title: bigTop ? null : Text(title),
                    actions: [
                      // More left the dock for the +: each tab keeps a way in.
                      if (_isTabRoot(location) &&
                          location != kMorePath &&
                          !openedOnTop(context))
                        IconButton(
                          key: const Key('nav-more'),
                          tooltip: context.l10n.tabMore,
                          icon: const Icon(SolarIconsOutline.hamburgerMenu),
                          onPressed: () => openMorePage(context),
                        ),
                      // One question mark: what the page is for, and its tour.
                      PageHelpButton(
                        location: location,
                        onTour: () => runTourHere(context, location),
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
                    // The page's header starts here, under the clock: white on
                    // the four tab pages (the owner's pick D).
                    color: GreenWhite.page,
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
                const VoiceAnnouncer(),
                // The phone's home-screen widget, kept in step with Home.
                const ShopWidgetSync(),
                // An account with no name is asked for one, once per session.
                const _AskName(),
                // What a page under More is for, in one short line.
                if (!bigTop) PageLine(location: location),
                Expanded(
                  child: _ownTop(location)
                      // The body's own MediaQuery (Builder), not the shell's:
                      // the Scaffold has already made room for the keyboard
                      // there. Built from the shell's, the keyboard came back
                      // and the page made room for it a second time, squeezing
                      // Mobiles, Repairs and Sales to a sliver under the search
                      // box (owner's phone, 2026-12-13).
                      ? Builder(
                          builder: (body) {
                            final data = MediaQuery.of(body)
                                .removePadding(removeTop: true)
                                .removeViewPadding(removeTop: true);
                            // The room under a list stays the same while the
                            // bar slides away, so the list never jumps.
                            final room =
                                data.padding.bottom +
                                _kBarHeight * (1 - shown.value);
                            return MediaQuery(
                              data: data.copyWith(
                                padding: data.padding.copyWith(
                                  bottom: room.roundToDouble(),
                                ),
                              ),
                              child: child,
                            );
                          },
                        )
                      // The page runs on to the bar, under the + (owner,
                      // 2026-12-22: a band kept clear for the + cut the
                      // More list off above an empty strip). Its list adds
                      // the +'s room after its last row ([PlusRoom]).
                      : _LiftOverMessage(
                          // The page's own buttons go up over a message, as
                          // the + does (owner, 2026-12-22).
                          lift: _noDock(location),
                          child: PlusRoom(
                            // No + while the keyboard is up, so no room
                            // for it.
                            room:
                                _noDock(location) ||
                                    MediaQuery.viewInsetsOf(context).bottom > 0
                                ? 0
                                : _kPlusOverhang,
                            child: PageName(
                              name: bigTop ? title : '',
                              child: child,
                            ),
                          ),
                        ),
                ),
              ],
            ),
            // The tab pages run on under the bar too, so their lists' own
            // bottom room (bar + 120) keeps the last row clear of the +.
            extendBody: _ownTop(location),
            bottomNavigationBar: _noDock(location)
                ? null
                : _SlidingBar(
                    shown: shown,
                    child: _BottomBar(location: location, isAdmin: isAdmin),
                  ),
            // The + stands above the bar at the right (owner, 2026-12-15).
            // Suppliers has New purchase as a button at its top instead.
            floatingActionButton: _noDock(location) || location == '/suppliers'
                // Nothing to see: its place is where the message's height is
                // read (_AboveBarEnd).
                ? const SizedBox.shrink()
                : SideButton(
                    shown: shown,
                    onBringBack: bringBack,
                    child: ActionDial(
                      // Each list page's + opens its own form; elsewhere the menu.
                      direct: switch (location) {
                        '/inventory/second-hand' => QuickAction.purchase,
                        '/service' => QuickAction.serviceOrder,
                        '/sales' => QuickAction.sale,
                        // Their own Add stood right above the + (which
                        // opened the menu): now the + is their Add
                        // (owner, 2026-12-20). See ShellPlusScope.
                        '/expenses' => QuickAction.expense,
                        '/enquiries' => QuickAction.enquiry,
                        '/products' => QuickAction.product,
                        '/customers' => QuickAction.customer,
                        // On Outside labour it adds a person.
                        '/outside-labour' => QuickAction.outsidePerson,
                        // Add task stood over the + and the last job's
                        // Done (owner, 2026-12-22). Only the owner adds
                        // tasks; a staff member's My Tasks keeps the menu.
                        '/admin/tasks' when auth.can(Perm.tasksGive) =>
                          QuickAction.task,
                        _ => null,
                      },
                    ),
                  ),
            floatingActionButtonLocation: const _AboveBarEnd(),
          ),
          // The assistant floats over pages with the bar (owner,
          // 2026-12-22), never over the bar, the + or the keyboard.
          assistant: _noDock(location)
              ? null
              : Positioned.fill(
                  child: AssistantBubble(
                    barRoom: _kBarHeight + MediaQuery.paddingOf(context).bottom,
                    plusRoom: _kPlusOverhang,
                    messageHeight: _messageHeight,
                  ),
                ),
        ),
      ),
    );
  }

  /// Every page is green and white, as Mobiles, Repairs and Sales (owner,
  /// 2026-12-19).
  /// Inside the frame, a list page whose form the + opens leaves out its
  /// own Add ([ShellPlusScope]).
  static Widget _pageLook(Widget page, {Widget? assistant}) => GreenWhitePage(
    child: ShellPlusScope(
      // Always the same Stack, so the page under it keeps its place (and
      // its state) when the assistant comes and goes.
      child: Stack(fit: StackFit.expand, children: [page, ?assistant]),
    ),
  );
}

/// The gap between the + and the bar under it.
const double _kPlusGap = 12;

/// The room the + takes above the bar.
const double _kPlusOverhang = kActionButtonSize + _kPlusGap;

/// Where the + goes: above the bar, at the right edge of the page.
class _AboveBarEnd extends FloatingActionButtonLocation {
  const _AboveBarEnd();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry g) {
    _messageHeight.report(g.snackBarSize.height);
    return Offset(
      // To the very edge: the button keeps its own margin, its tab has none.
      g.scaffoldSize.width - g.floatingActionButtonSize.width,
      // Up over a message fixed to the bar ("Saved · Open"), so its button
      // can be tapped. A floating message already sits above the +.
      g.contentBottom -
          g.snackBarSize.height -
          g.floatingActionButtonSize.height -
          _kPlusGap,
    );
  }
}

/// How high the message at the foot of the shell is right now, 0 with none.
/// Read while the shell is laid out, told just after, so the page is never
/// changed in the middle of its own layout.
class _MessageHeight extends ValueNotifier<double> {
  _MessageHeight() : super(0);

  double _next = 0;
  bool _asked = false;

  void report(double height) {
    _next = height;
    if (_asked || height == value) return;
    _asked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _asked = false;
      value = _next;
    });
  }
}

final _messageHeight = _MessageHeight();

/// Keeps a page with buttons of its own at the bottom clear of a message:
/// the page ends where the message starts, so its buttons stand on top of
/// it, and go back down with it.
class _LiftOverMessage extends StatelessWidget {
  const _LiftOverMessage({required this.lift, required this.child});

  final bool lift;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The page's own bar already leaves room for the phone's buttons.
    final system = MediaQuery.paddingOf(context).bottom;
    return ValueListenableBuilder<double>(
      valueListenable: _messageHeight,
      child: child,
      builder: (context, height, child) => Padding(
        padding: EdgeInsets.only(
          bottom: lift ? math.max(0, height - system) : 0,
        ),
        child: child,
      ),
    );
  }
}

/// The bar without the phone's own buttons under it, its top line
/// included.
const double _kBarHeight = 55;

/// The bar on its way off the bottom edge. Its room shrinks with it, which
/// is what carries the +'s tab (and any message) down into its place.
class _SlidingBar extends StatelessWidget {
  const _SlidingBar({required this.shown, required this.child});

  final Animation<double> shown;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final system = MediaQuery.paddingOf(context).bottom;
    final full = _kBarHeight + system;
    return AnimatedBuilder(
      animation: shown,
      child: child,
      builder: (context, child) {
        final t = shown.value;
        return IgnorePointer(
          ignoring: t < 0.5,
          child: ExcludeSemantics(
            excluding: t < 0.5,
            child: SizedBox(
              height: system + _kBarHeight * t,
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: full,
                maxHeight: full,
                // Past the phone's own buttons too, and its shadow with it.
                child: Transform.translate(
                  offset: Offset(0, system * (1 - t)),
                  child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.location, required this.isAdmin});

  final String location;
  final bool isAdmin;

  /// The dock's tabs, in order, More last (owner, 2026-12-24).
  List<BottomDestination> get _tabs => [
    for (final d in kBottomNav)
      if (isAdmin || !d.adminOnly) d,
  ];

  @override
  Widget build(BuildContext context) {
    final tabs = _tabs;
    // The tab of the page showing, or of the page it was opened over:
    // Settings, Customers or a profile opened from More keep More lit.
    final lit = tabOf(GoRouter.of(context));
    final own = tabs.indexWhere((d) => d.path == lit);
    // A white bar joined to the bottom edge, each icon with its name under
    // it (the owner's own drawing, 2026-12-15): the open tab's are green.
    return Container(
      key: const Key('nav-bar'),
      decoration: const BoxDecoration(
        color: GreenWhite.surface,
        border: Border(top: BorderSide(color: GreenWhite.line)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      // White on down behind the phone's own buttons.
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: Material(
        type: MaterialType.transparency,
        child: SizedBox(
          // Just the icon and its name (50), with little room round them
          // (owner, 2026-12-19).
          height: _kBarHeight - 1,
          child: Row(
            children: [
              for (final (i, dest) in tabs.indexed)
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
          ),
        ),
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
    return Semantics(
      selected: active,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        // No splash here, so it buzzes by itself.
        onTap: () {
          ShopBuzz.tap();
          onTap();
        },
        // No colour on the bar, only the icon and its name pressing in and
        // springing back (owner, 2026-12-22: "Tap C"). The whole quarter of
        // the bar takes the tap.
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        child: PressDip(
          scale: 0.8,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 30,
                child: Icon(
                  icon,
                  size: 24,
                  color: active ? GreenWhite.green : GreenWhite.inkMuted,
                ),
              ),
              const SizedBox(height: 2),
              // A long name, or big letters on the phone, shrinks to fit.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: SizedBox(
                  height: 18,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        // The bright green is too light to read as words.
                        color: active
                            ? GreenWhite.greenInk
                            : GreenWhite.inkMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ],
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
    final theme = Theme.of(context);
    // Photos taken without internet and not sent yet (photo_queue.dart):
    // said while there are any, online or not, so nobody wipes the app's
    // data or swaps the phone with them still on it.
    return ListenableBuilder(
      listenable: PhotoQueue.instance,
      builder: (context, _) {
        final waiting = PhotoQueue.instance.waiting.length;
        if (!_show && waiting == 0) return const SizedBox.shrink();
        final l10n = context.l10n;
        return Material(
          key: Key(_show ? 'offline-banner' : 'photos-waiting-banner'),
          color: theme.colorScheme.tertiaryContainer,
          shape: const Border(bottom: BorderSide(color: GreenWhite.edge)),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    _show
                        ? SolarIconsOutline.cloudCross
                        : SolarIconsOutline.upload,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      [
                        if (_show) l10n.offlineBanner,
                        if (waiting > 0) l10n.photosWaitingUpload('$waiting'),
                      ].join('\n'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
          BigBox(
            controller: _name,
            child: TextField(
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
