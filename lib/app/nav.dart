import 'package:flutter/material.dart';

import 'package:solar_icons/solar_icons.dart';

import '../l10n/app_localizations.dart';
import '../domain/shops/permissions.dart';

import 'package:go_router/go_router.dart';

/// NAV ITEMS
///
/// One list, read by both the More page and the bottom bar, so the two can
/// never disagree about where something lives. `adminOnly` / `staffOnly` is the only
/// visibility rule there is.
///
/// Since the role switches (owner, 2026-12-28) an item with a [perm] shows
/// only to somebody whose role has that switch on, and a [staffOnly] item
/// shows only to somebody whose role has [hiddenBy] off (it is the other
/// door into the same area).
class NavItem {
  const NavItem(
    this.label,
    this.path,
    this.icon, {
    this.perm,
    this.staffOnly = false,
    this.hiddenBy,
  });

  /// The English label, and the key this item is translated by.
  ///
  /// Kept on the item rather than looked up by path, so adding a destination
  /// without a translation shows English rather than a blank drawer row.
  final String label;

  final String path;
  final IconData icon;

  /// The switch this item needs, or null when everybody sees it.
  final Perm? perm;

  final bool staffOnly;

  /// For a [staffOnly] item: the switch whose page replaces it.
  final Perm? hiddenBy;

  /// Before the switches: only an admin saw it.
  bool get adminOnly => perm != null;

  /// What this item is called in the shop's language.
  ///
  /// The drawer and the bottom bar both go through here, so they cannot drift
  /// into calling the same destination two things.
  String labelIn(AppLocalizations l10n) => switch (path) {
    '/dashboard' => l10n.navDashboard,
    '/customers' => l10n.navCustomers,
    '/inventory/second-hand' => l10n.navSecondHand,
    '/products' => l10n.navProducts,
    '/service' => l10n.navService,
    '/sales' => l10n.navSales,
    '/due-payments' => l10n.navDuePayments,
    // The Home row's own word for the page.
    '/owed-to-sellers' => l10n.homeOwedToSellers,
    '/enquiries' => l10n.navEnquiries,
    '/scanner' => l10n.navScanner,
    '/admin/labels' => l10n.navLabels,
    '/admin/settings' => l10n.navSettings,
    '/expenses' => l10n.navExpenses,
    '/suppliers' => l10n.navSuppliers,
    '/outside-labour' => l10n.outsideLabour,
    '/attendance' => l10n.navAttendance,
    '/reports' => l10n.navReports,
    '/admin/staff' => l10n.navStaff,
    '/admin/ratings' => l10n.navRatings,
    '/admin/tasks' => l10n.navTasks,
    '/tasks' => l10n.navMyTasks,
    '/my-wallet' => l10n.navMyWallet,
    '/label-printer' => l10n.labelPrinter,
    '/admin/import-contacts' => l10n.navImportContacts,
    // A destination added without a translation is not a blank row.
    _ => label,
  };

  /// As it was with only the two roles: an admin sees every item with a
  /// switch, staff the staff-only ones.
  bool visibleTo({required bool isAdmin}) {
    if (adminOnly) return isAdmin;
    if (staffOnly) return !isAdmin;
    return true;
  }

  /// Whether somebody who may do what [can] says sees this item.
  bool visibleWith(bool Function(Perm) can) {
    final p = perm;
    if (p != null) return can(p);
    if (staffOnly) {
      final h = hiddenBy;
      return h == null || !can(h);
    }
    return true;
  }
}

/// The pages under /admin that are the owner's: a staff member who follows a
/// link into one is sent home (the router, and the shell if they are made
/// staff while it is open).
///
/// Labels is the one page under /admin that staff open too (flow review #29,
/// owner's H): they print a peeled sticker again from it, and the page shows
/// them no prices. More lists it for them, and the Scanner's "Open the
/// registry" goes there.
bool isAdminArea(String location) =>
    location.startsWith('/admin') && !location.startsWith('/admin/labels');

const List<NavItem> kNavItems = [
  NavItem('Dashboard', '/dashboard', SolarIconsOutline.home2),
  NavItem('Customers', '/customers', SolarIconsOutline.usersGroupRounded),
  NavItem(
    'Second-Hand',
    '/inventory/second-hand',
    SolarIconsOutline.smartphone,
  ),
  NavItem('Products', '/products', SolarIconsOutline.boxMinimalistic),
  NavItem('Service', '/service', SolarIconsOutline.sledgehammer),
  NavItem('Sales', '/sales', SolarIconsOutline.bag4),
  NavItem('Due Payments', '/due-payments', Icons.currency_rupee),
  // What the shop still owes people for phones it bought: for whoever may pay
  // sellers, as the page is (change F; before, only a Home row while money was owed).
  NavItem(
    'Owed to sellers',
    '/owed-to-sellers',
    SolarIconsOutline.handMoney,
    perm: Perm.sellersPay,
  ),
  NavItem('Enquiries', '/enquiries', SolarIconsOutline.chatRoundDots),
  NavItem('Scanner', '/scanner', SolarIconsOutline.scanner),
  NavItem(
    'Labels',
    '/admin/labels',
    SolarIconsOutline.tagPrice,
    perm: Perm.labels,
  ),
  NavItem(
    'Settings',
    '/admin/settings',
    SolarIconsOutline.settings,
    perm: Perm.settings,
  ),
  NavItem('Expenses', '/expenses', SolarIconsOutline.banknote),
  // What was bought from suppliers and is still owed: the owner's.
  NavItem(
    'Suppliers',
    '/suppliers',
    SolarIconsOutline.delivery,
    perm: Perm.suppliers,
  ),
  // Who did outside work on repairs and what is still owed to them: the
  // owner's, like Suppliers.
  NavItem(
    'Outside labour',
    '/outside-labour',
    SolarIconsOutline.handShake,
    perm: Perm.outsideLabour,
  ),
  // Shown only when the shop has attendance switched on (More filters it).
  NavItem('Attendance', '/attendance', SolarIconsOutline.userCheckRounded),
  NavItem('Reports', '/reports', SolarIconsOutline.chart, perm: Perm.reports),
  NavItem(
    'Staff',
    '/admin/staff',
    SolarIconsOutline.userId,
    perm: Perm.staffManage,
  ),
  NavItem(
    'Ratings',
    '/admin/ratings',
    SolarIconsOutline.star,
    perm: Perm.ratings,
  ),
  // One area, two doors: the owner writes and hands out the tasks, a staff
  // member sees only their own. Each role is shown exactly one of them.
  NavItem(
    'Tasks',
    '/admin/tasks',
    SolarIconsOutline.checklist,
    perm: Perm.tasksGive,
  ),
  NavItem(
    'My Tasks',
    '/tasks',
    SolarIconsOutline.checklist,
    staffOnly: true,
    hiddenBy: Perm.tasksGive,
  ),
  // Rating rewards earned and paid, a staff member's own.
  NavItem(
    'My wallet',
    '/my-wallet',
    SolarIconsOutline.wallet,
    staffOnly: true,
    hiddenBy: Perm.ratings,
  ),
  // The owner reaches it under Settings; staff phones choose their own
  // printer here.
  NavItem(
    'Label printer',
    '/label-printer',
    SolarIconsOutline.printer,
    staffOnly: true,
    hiddenBy: Perm.settings,
  ),
  NavItem(
    'Import contacts',
    '/admin/import-contacts',
    SolarIconsOutline.userRounded,
    perm: Perm.importContacts,
  ),
];

/// BOTTOM TAB BAR
///
/// Home, Mobiles, Repairs, Sales and More, the same five for the owner and
/// staff. Settings is inside More (owner, 2026-12-24). Scan
/// is not a tab — it is the button at the end of Home's search box, where
/// the thing being looked for is typed or scanned.
///
/// There is no side menu. The last tab, More, is a page listing every other
/// area and logout — what WhatsApp, Paytm and the banking apps staff already
/// use have taught them to look for.
class BottomDestination {
  const BottomDestination(
    this.label,
    this.path,
    this.icon, {
    this.selectedIcon,
    this.adminOnly = false,
  });

  /// A tab only the owner sees. None is today: owner and staff have the
  /// same five.
  final bool adminOnly;

  /// The English label, and the key this item is translated by.
  ///
  /// Kept on the item rather than looked up by path, so adding a destination
  /// without a translation shows English rather than a blank drawer row.
  final String label;

  final String path;
  final IconData icon;

  /// The filled icon shown on the active tab, where Material has one.
  final IconData? selectedIcon;

  /// What the tab is called in the shop's language. The bottom bar has room
  /// for two or three words at most, so these are the short forms.
  String labelIn(AppLocalizations l10n) => switch (path) {
    '/dashboard' => l10n.tabHome,
    '/inventory/second-hand' => l10n.tabMobiles,
    '/scanner' => l10n.tabScan,
    '/service' => l10n.tabRepairs,
    '/sales' => l10n.navSales,
    kMorePath => l10n.tabMore,
    _ => label,
  };
}

/// The More page. Not a [NavItem]: it is the list of areas, not one of them.
const String kMorePath = '/more';

/// The profile page, opened from the My day card on More.
const String kProfilePath = '/profile';

const List<BottomDestination> kBottomNav = [
  BottomDestination('Home', '/dashboard', SolarIconsOutline.home2),
  BottomDestination(
    'Mobiles',
    '/inventory/second-hand',
    SolarIconsOutline.smartphone,
  ),
  BottomDestination('Repairs', '/service', SolarIconsOutline.sledgehammer),
  BottomDestination('Sales', '/sales', SolarIconsOutline.billList),
  // More is the last tab, for the owner and staff (owner, 2026-12-24:
  // "replace that settings buttons with the more options"). Settings is the
  // first row inside More.
  BottomDestination('More', kMorePath, SolarIconsOutline.hamburgerMenu),
];

/// Where Android Back goes from [location]: **one level up, and only Home
/// leaves the app.** Returns null on Home, meaning let the system close it.
///
/// Every move in this app is a `go`, never a `push` — the bottom bar and the
/// More list jump between areas, they do not stack them — so there is no
/// history for Back to pop. Left alone, Back closed the app from every page:
/// staff opened Customers from More, pressed Back to choose another area, and
/// were on the phone's home screen. So Back is not "previous page", which
/// would depend on how somebody happened to arrive; it is "up", which is the
/// same answer every time:
///
///     /customers/c1           → /customers   a record goes back to its list
///     /customers              → /more        an area opened from More
///     /service, /scanner, …   → /dashboard   a bottom-bar tab
///     /dashboard              → (exit)
///
/// A record opened from a list is stacked by its nested route, so the
/// navigator pops it before this is ever asked; the detail rule is here for a
/// record reached by a link or a scan, which has no list underneath it.
String? backTarget(String location) {
  if (location == '/dashboard') return null;
  // The scanner is opened from Home's search box, so Back returns there.
  if (location == '/scanner') return '/dashboard';
  // The profile is opened from the card at the top of More.
  if (location == kProfilePath) return kMorePath;
  // A brand's models were opened from the brands page.
  if (location.startsWith('/admin/settings/models/')) {
    return '/admin/settings/brands';
  }
  // A sticker's editor was opened from the list of stickers.
  if (location.startsWith('/admin/settings/sticker/')) {
    return '/admin/settings/labelDesign';
  }
  for (final item in kNavItems) {
    if (location.startsWith('${item.path}/')) return item.path;
  }
  if (kBottomNav.any((d) => d.path == location)) return '/dashboard';
  if (kNavItems.any((i) => i.path == location)) return kMorePath;
  return '/dashboard';
}

/// Opens [route] from a page: a bottom-bar tab is switched to (it sits beside
/// the others), anything else is opened ON TOP of the page you are on, so it
/// slides in over it and Back slides it off again, back to where you were —
/// Home or More, whichever it was opened from.
void openPage(BuildContext context, String route) {
  final path = Uri.parse(route).path;
  if (kBottomNav.any((d) => d.path == path)) {
    GoRouter.of(context).go(route);
  } else {
    GoRouter.of(context).push(route);
  }
}

/// Opens More over the page you are on: it slides in from the side, and Back
/// slides it off again (owner, 2026-12-22). Two quick taps open it once.
void openMorePage(BuildContext context) {
  final router = GoRouter.of(context);
  if (currentUri(router).path == kMorePath) return;
  router.push(kMorePath);
}

/// Which bottom-bar tab the page showing belongs to, or null for none.
///
/// The pages open, top first, are asked in turn: the first that is a tab,
/// or under one (`/service/abc`), names it. So Settings or Customers opened
/// over More lights More, and the profile opened from Home's picture lights
/// Home. A page reached on its own, with nothing under it, goes up a level
/// at a time ([backTarget]) until it reaches a tab.
String? tabOf(GoRouter router) {
  final config = router.routerDelegate.currentConfiguration;
  final open = <String>[config.uri.path];
  void walk(List<RouteMatchBase> matches) {
    for (final m in matches) {
      if (m is ImperativeRouteMatch) {
        open.add(m.matches.uri.path);
      } else if (m is ShellRouteMatch) {
        walk(m.matches);
      }
    }
  }

  walk(config.matches);
  String? tabFor(String location) {
    for (final d in kBottomNav) {
      if (location == d.path || location.startsWith('${d.path}/')) {
        return d.path;
      }
    }
    return null;
  }

  for (final location in open.reversed) {
    final tab = tabFor(location);
    if (tab != null) return tab;
  }
  String? up = open.last;
  for (var i = 0; i < 6 && up != null; i++) {
    final tab = tabFor(up);
    if (tab != null) return tab;
    up = backTarget(up);
  }
  return null;
}

/// Whether the page showing was opened on top of another ([openPage]), so
/// Back should take it off rather than go up a level.
bool openedOnTop(BuildContext context) =>
    _topMatch(GoRouter.of(context)) is ImperativeRouteMatch;

/// Where the app really is: the page on top, including one opened on top
/// with [openPage]. (The router's own location stays on the page under a
/// pushed one, which would leave the title bar naming the wrong page.)
Uri currentUri(GoRouter router) {
  final top = _topMatch(router);
  return top is ImperativeRouteMatch
      ? top.matches.uri
      : router.routerDelegate.currentConfiguration.uri;
}

/// The navigator the shell's pages sit in, or null outside the shell. Back
/// asks the page on top of it first, so a page with unsaved work can say
/// "Leave without saving?" (R-27).
NavigatorState? shellNavigatorOf(GoRouter router) {
  NavigatorState? found;
  RouteMatchBase? m = router.routerDelegate.currentConfiguration.matches
      .lastOrNull;
  while (m is ShellRouteMatch) {
    found = m.navigatorKey.currentState ?? found;
    m = m.matches.lastOrNull;
  }
  return found;
}

RouteMatchBase? _topMatch(GoRouter router) {
  final matches = router.routerDelegate.currentConfiguration.matches;
  if (matches.isEmpty) return null;
  RouteMatchBase last = matches.last;
  while (last is ShellRouteMatch && last.matches.isNotEmpty) {
    last = last.matches.last;
  }
  return last;
}
