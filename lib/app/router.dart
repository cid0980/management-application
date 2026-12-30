import '../domain/shops/membership.dart' show roleFrom;
import '../ui/screens/assistant/assistant_chat.dart';
import '../ui/screens/shops/role_switches_screen.dart';
import '../domain/shops/permissions.dart';

import 'package:flutter/material.dart';

import '../domain/common/dates.dart' show monthFromParam;
import '../ui/widgets/keep_place.dart';
import '../ui/widgets/rise_in.dart';
import '../ui/screens/suppliers/supplier_detail_screen.dart';
import '../ui/screens/suppliers/suppliers_screen.dart';
import '../ui/screens/service/outside_labour_screen.dart';
import '../ui/screens/attendance/attendance_screens.dart';

import 'package:go_router/go_router.dart';

import '../ui/theme/form_look.dart';

import '../ui/screens/login_screen.dart';
import '../ui/shell/profile_screen.dart';
import '../ui/screens/customers/customer_detail_screen.dart';
import '../ui/screens/customers/import_contacts_screen.dart';
import '../ui/screens/enquiries/enquiry_detail_screen.dart';
import '../ui/screens/enquiries/enquiry_list_screen.dart';
import '../ui/screens/labels/label_registry_screen.dart';
import '../ui/screens/labels/public_scan_screen.dart';
import '../ui/screens/scanner/scanner_screen.dart';
import '../ui/screens/customers/customer_list_screen.dart';
import '../ui/screens/dashboard/dashboard_screen.dart';
import '../ui/screens/reports/reports_screen.dart';
import '../ui/screens/shops/staff_screen.dart';
import '../ui/screens/tasks/task_list_screen.dart';
import '../domain/reports/shop_report.dart' show ReportPeriod;
import '../ui/screens/expenses/expense_list_screen.dart';
import '../ui/screens/products/product_detail_screen.dart';
import '../ui/screens/products/product_list_screen.dart';
import '../ui/screens/sales/due_payments_screen.dart';
import '../ui/screens/sales/sale_detail_screen.dart';
import '../ui/screens/sales/sale_list_screen.dart';
import '../ui/screens/second_hand/owed_to_sellers_screen.dart';
import '../ui/screens/second_hand/second_hand_detail_screen.dart';
import '../ui/screens/second_hand/second_hand_list_screen.dart';
import '../ui/screens/settings/settings_screen.dart';
import '../ui/screens/settings/sticker_editor.dart';
import '../ui/screens/settings/sticker_kinds.dart';
import '../ui/screens/shops/cannot_reach_screen.dart';
import '../ui/screens/shops/create_shop_screen.dart';
import '../domain/reminders/alarm_page.dart';
import '../ui/screens/service/alarm_screen.dart';
import '../ui/screens/service/service_detail_screen.dart';
import '../ui/screens/service/service_list_screen.dart';
import '../ui/shell/app_shell.dart';
import '../ui/shell/more_screen.dart';
import '../ui/screens/ratings/rate_screen.dart';
import '../ui/screens/ratings/ratings_screen.dart';
import '../ui/screens/ratings/reward_wallet_screen.dart';
import '../ui/screens/search/search_screen.dart';
import 'nav.dart';
import 'auth_state.dart';
import '../l10n/l10n.dart';

import 'package:solar_icons/solar_icons.dart';

import '../ui/theme/page_slide.dart';
import '../ui/widgets/shop_sound.dart';

/// THE ROUTE TABLE
///
/// The same paths the web app uses, so a label printed with a `/scan/:n` URL,
/// a rating link already in a customer's messages, and anything bookmarked on
/// the counter PC all still resolve.
///
/// Four routes are public: first-run setup, login, the customer rating page
/// and the scan summary. A scan has to work in the hand of someone who has
/// never signed in — that is the whole point of printing it on a label.
const Set<String> _publicPrefixes = {'/login', '/setup', '/scan', '/rate'};

bool _isPublic(String location) =>
    _publicPrefixes.any((p) => location == p || location.startsWith('$p/'));

/// The switch an area needs (permissions.dart), or null when everybody may
/// open it. Somebody whose role has it off and follows a link into it is put
/// back on the dashboard rather than shown an empty page.
Perm? routePerm(String location) {
  bool at(String p) => location == p || location.startsWith('$p/');
  if (at('/admin/labels')) return Perm.labels;
  if (at('/admin/staff')) return Perm.staffManage;
  if (at('/admin/ratings')) return Perm.ratings;
  if (at('/admin/tasks')) return Perm.tasksGive;
  if (at('/admin/import-contacts')) return Perm.importContacts;
  if (location.startsWith('/admin')) return Perm.settings;
  if (at('/reports')) return Perm.reports;
  if (at('/suppliers')) return Perm.suppliers;
  if (at('/outside-labour')) return Perm.outsideLabour;
  // What the shop paid for each phone: Home says "owner only".
  if (at('/owed-to-sellers')) return Perm.sellersPay;
  return null;
}

/// Whether somebody who may do what [can] says may open [location].
bool routeAllowed(String location, bool Function(Perm) can) {
  final p = routePerm(location);
  return p == null || can(p);
}

GoRouter buildRouter(AuthState auth) {
  return GoRouter(
    observers: [PageBuzz()],
    initialLocation: '/dashboard',
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.uri.path;

      // The session may still be restoring, AND the shop may still be
      // resolving. Bouncing anywhere during either would throw out someone
      // who is in fact signed in, or send a shop owner to set up a shop they
      // already have.
      if (auth.loading) return null;

      if (!auth.signedIn) return _isPublic(location) ? null : '/login';

      // The app could not find out whether this login has a shop. That is
      // not "no shop": say so, and try again, rather than offering the
      // set-up form (fix prompt 113, A2).
      if (auth.cannotFindOut) {
        return location == '/cannot-reach' ? null : '/cannot-reach';
      }
      if (location == '/cannot-reach') {
        return auth.hasShop ? '/dashboard' : '/shop/new';
      }

      // An account with no shop. Every screen in this app reads a shop's
      // data, so there is genuinely nothing to show them until they make one
      // — and a dashboard full of zeroes would look like a broken app rather
      // than an unfinished setup.
      if (!auth.hasShop) {
        return location == '/shop/new' ? null : '/shop/new';
      }

      // Signed in, with a shop: the setup screen is behind them.
      if (location == '/login' || location == '/' || location == '/shop/new') {
        return '/dashboard';
      }
      if (!routeAllowed(location, auth.can)) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (_, s) =>
            _page(s, const GreenWhitePage(child: LoginScreen())),
      ),

      // Outside the shell on purpose: there is no shop yet, so the bottom bar
      // would point at screens with nothing behind them.
      GoRoute(
        path: '/shop/new',
        pageBuilder: (_, s) =>
            _page(s, const GreenWhitePage(child: CreateShopScreen())),
      ),
      GoRoute(
        path: '/cannot-reach',
        pageBuilder: (_, s) =>
            _page(s, const GreenWhitePage(child: CannotReachScreen())),
      ),
      // First-run setup was a screen of its own in the React app, where an
      // admin account had to be made before anything else. Here signing up IS
      // that step — the first person to sign up creates the shop and becomes
      // its owner — so the route only exists to catch an old link.
      GoRoute(path: '/setup', redirect: (_, _) => '/login'),
      GoRoute(
        path: '/scan/:labelNumber',
        pageBuilder: (context, s) => _page(
          s,
          GreenWhitePage(
            child: Scaffold(
              appBar: AppBar(title: Text(context.l10n.labelTitle)),
              body: PublicScanScreen(
                labelNumber: s.pathParameters['labelNumber']!,
              ),
            ),
          ),
        ),
      ),
      // A repair alarm, full screen: no tab bar (look N2, 30 Dec 2026).
      GoRoute(
        path: '$kAlarmPath/:what',
        pageBuilder: (_, s) => _page(
          s,
          GreenWhitePage(
            child: AlarmScreen(
              what: s.pathParameters['what']!,
              notificationId: int.tryParse(s.uri.queryParameters['n'] ?? ''),
            ),
          ),
        ),
      ),
      // The customer's rating page: public, outside the shell, no tab bar —
      // the person opening it is not staff. See rate_screen.dart.
      GoRoute(
        path: '/rate/:token',
        pageBuilder: (_, s) => _page(
          s,
          GreenWhitePage(child: RateScreen(token: s.pathParameters['token']!)),
        ),
      ),
      ShellRoute(
        observers: [PageBuzz()],
        builder: (_, _, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            pageBuilder: (_, s) => _tab(s, 0, const DashboardScreen()),
          ),
          GoRoute(
            path: kChatPath,
            pageBuilder: (_, s) => _page(s, const AssistantChat()),
          ),
          GoRoute(
            path: '/search',
            pageBuilder: (_, s) => _page(s, const SearchScreen()),
          ),
          GoRoute(
            path: '/customers',
            pageBuilder: (_, s) => _page(s, const CustomerListScreen()),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (_, s) =>
                    _page(s, CustomerDetailScreen(id: s.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/inventory/second-hand',
            pageBuilder: (_, s) => _tab(s, 1, const SecondHandListScreen()),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (_, s) => _page(
                  s,
                  SecondHandDetailScreen(id: s.pathParameters['id']!),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/products',
            pageBuilder: (_, s) => _page(
              s,
              ProductListScreen(initialTab: s.uri.queryParameters['tab']),
            ),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (_, s) =>
                    _page(s, ProductDetailScreen(id: s.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/service',
            pageBuilder: (_, s) => _tab(
              s,
              2,
              ServiceListScreen(initialTab: s.uri.queryParameters['tab']),
            ),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (_, s) =>
                    _page(s, ServiceDetailScreen(id: s.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/sales',
            pageBuilder: (_, s) => _tab(
              s,
              3,
              SaleListScreen(initialTab: s.uri.queryParameters['tab']),
            ),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (_, s) =>
                    _page(s, SaleDetailScreen(id: s.pathParameters['id']!)),
              ),
            ],
          ),
          GoRoute(
            path: '/enquiries',
            pageBuilder: (_, s) => _page(s, const EnquiryListScreen()),
            routes: [
              GoRoute(
                path: ':id',
                // ?phone= is the phone a match alert told them about
                // (flow review #4).
                pageBuilder: (_, s) => _page(
                  s,
                  EnquiryDetailScreen(
                    id: s.pathParameters['id']!,
                    phoneId: s.uri.queryParameters['phone'],
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/owed-to-sellers',
            pageBuilder: (_, s) => _page(s, const OwedToSellersScreen()),
          ),
          GoRoute(
            path: '/due-payments',
            pageBuilder: (_, s) => _page(s, const DuePaymentsScreen()),
          ),
          GoRoute(
            path: '/scanner',
            pageBuilder: (_, s) =>
                _page(s, ScannerScreen(code: s.uri.queryParameters['code'])),
          ),
          // Each phone's own printer; not under /admin, so staff can open it.
          GoRoute(
            path: '/label-printer',
            pageBuilder: (_, s) =>
                _page(s, const SettingsPageScreen(page: SettingsPage.printer)),
          ),
          GoRoute(
            path: '/reports',
            pageBuilder: (_, s) => _page(
              s,
              ReportsScreen(
                // `?period=today` from Home's Today card.
                initialPeriod: ReportPeriod.values
                    .where((p) => p.name == s.uri.queryParameters['period'])
                    .firstOrNull,
              ),
            ),
          ),
          GoRoute(
            path: '/admin/labels',
            pageBuilder: (_, s) => _page(s, const LabelRegistryScreen()),
          ),
          GoRoute(
            path: '/admin/staff',
            pageBuilder: (_, s) => _page(s, const StaffScreen()),
            routes: [
              // One role's switches (owner, 2026-12-28).
              GoRoute(
                path: 'roles/:role',
                pageBuilder: (_, s) => _page(
                  s,
                  RoleSwitchesScreen(role: roleFrom(s.pathParameters['role'])),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/ratings',
            pageBuilder: (_, s) => _page(s, const RatingsScreen()),
            routes: [
              // One person's reward wallet; the key names who.
              GoRoute(
                path: ':who',
                pageBuilder: (_, s) => _page(
                  s,
                  RewardWalletScreen(who: s.pathParameters['who'] ?? ''),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/suppliers',
            pageBuilder: (_, s) => _page(s, const SuppliersScreen()),
            routes: [
              GoRoute(
                path: ':name',
                pageBuilder: (_, s) => _page(
                  s,
                  SupplierDetailScreen(name: s.pathParameters['name'] ?? ''),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/outside-labour',
            pageBuilder: (_, s) => _page(s, const OutsideLabourScreen()),
          ),
          GoRoute(
            path: '/expenses',
            pageBuilder: (_, s) => _page(s, const ExpenseListScreen()),
          ),
          GoRoute(
            path: '/attendance',
            pageBuilder: (_, s) => _page(s, const AttendanceScreen()),
            routes: [
              GoRoute(
                path: ':uid',
                pageBuilder: (_, s) => _page(
                  s,
                  MonthSheetScreen(
                    uid: s.pathParameters['uid'] ?? '',
                    name: s.uri.queryParameters['name'] ?? '',
                    // The month to open on (`2026-11`); none: this month.
                    month: monthFromParam(s.uri.queryParameters['month']),
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/admin/tasks',
            pageBuilder: (_, s) => _page(s, const TaskListScreen(manage: true)),
          ),
          // A staff member's own tasks. Not under /admin, so they can open it.
          GoRoute(
            path: '/tasks',
            pageBuilder: (_, s) =>
                _page(s, const TaskListScreen(manage: false)),
          ),
          // A staff member's own reward money. Not under /admin.
          GoRoute(
            path: '/my-wallet',
            pageBuilder: (_, s) => _page(s, const RewardWalletScreen.mine()),
          ),
          GoRoute(
            path: '/admin/import-contacts',
            pageBuilder: (_, s) => _page(s, const ImportContactsScreen()),
          ),
          GoRoute(
            path: '/admin/settings',
            // The owner's fifth tab (2026-12-22).
            pageBuilder: (_, s) => _tab(s, 4, const SettingsScreen()),
            routes: [
              // One setting per page; see SettingsPage.
              GoRoute(
                path: 'models/:brand',
                pageBuilder: (_, state) => _page(
                  state,
                  BrandModelsScreen(brand: state.pathParameters['brand']!),
                ),
              ),
              // One of the shop's stickers, opened from Sticker label design.
              GoRoute(
                path: 'sticker/:use',
                pageBuilder: (_, state) {
                  final use = stickerUseFromName(state.pathParameters['use']);
                  return _page(
                    state,
                    use == null
                        ? const SettingsPageScreen(
                            page: SettingsPage.labelDesign,
                          )
                        : StickerEditorPage(use: use),
                  );
                },
              ),
              // A tile's own rows.
              GoRoute(
                path: 'group/:group',
                pageBuilder: (_, state) => _page(
                  state,
                  SettingsScreen(
                    group: SettingsGroup.fromName(
                      state.pathParameters['group'],
                    ),
                  ),
                ),
              ),
              GoRoute(
                path: ':page',
                pageBuilder: (_, state) {
                  final page = SettingsPage.fromName(
                    state.pathParameters['page'],
                  );
                  return _page(
                    state,
                    page == null
                        ? const SettingsScreen()
                        : SettingsPageScreen(page: page),
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: kMorePath,
            // A page of its own: it slides over the one it was opened from
            // (owner, 2026-12-22).
            pageBuilder: (_, s) => _page(s, const MoreScreen()),
          ),
          GoRoute(
            path: kProfilePath,
            pageBuilder: (_, s) => _page(s, const ProfileScreen()),
          ),
        ],
      ),
    ],
    errorBuilder: (context, s) => Scaffold(
      appBar: AppBar(title: Text(context.l10n.notFound)),
      // With a way out (18 Dec list, 34): there is no bar and no back here.
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.noScreenFor('${s.uri}'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('not-found-home'),
                onPressed: () => context.go('/dashboard'),
                icon: const Icon(SolarIconsOutline.home),
                label: Text(context.l10n.goToHome),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A bottom-bar tab slides in from the side of the tab tapped — from the
/// right when moving right along the bar, from the left when moving left —
/// a third of the way, fading as it comes. Under an opened page it moves
/// left like any other page (page_slide.dart).
int _lastTab = 0;
Object? _lastTabKey;
double _tabFrom = 0.3;

Page<void> _tab(GoRouterState state, int index, Widget child) {
  // Decided once per visit: rebuilds of the same tab keep its direction.
  if (state.pageKey != _lastTabKey) {
    _tabFrom = index >= _lastTab ? 0.3 : -0.3;
    _lastTab = index;
    _lastTabKey = state.pageKey;
  }
  final from = _tabFrom;
  return CustomTransitionPage<void>(
    key: state.pageKey,
    // Its rows rise in as it opens (rise_in.dart).
    child: PageEntrance(child: _kept(state, child)),
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondary, child) =>
        pageSlide(context, animation, secondary, child, from: from, fade: true),
  );
}

/// Every page as a real MaterialPage, so it slides in and out (the theme's
/// SlidePageTransitionsBuilder). Left to itself, go_router 18 looks for
/// package:material_ui's MaterialApp, does not find the app's own, and
/// gives every page a NoTransitionPage — no movement at all, which is what
/// the owner saw opening pages from More.
Page<void> _page(GoRouterState state, Widget child) => MaterialPage<void>(
  key: state.pageKey,
  name: state.name ?? state.path,
  arguments: <String, String>{
    ...state.pathParameters,
    ...state.uri.queryParameters,
  },
  restorationId: state.pageKey.value,
  // Its cards and rows rise in as it slides in (rise_in.dart).
  child: PageEntrance(child: _kept(state, child)),
);

/// A list opens where it was left (keep_place.dart). A record, one setting
/// and More open at their top.
Widget _kept(GoRouterState state, Widget child) =>
    state.pathParameters.isNotEmpty || state.uri.path == kMorePath
    ? child
    : KeepPlace(name: '${state.uri}', child: child);
