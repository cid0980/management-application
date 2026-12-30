import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'form_steps.dart';

import 'customer_pick.dart';

import 'more.dart';

import 'chips.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/ui/widgets/page_top.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';
import 'package:fm_shop/ui/widgets/barcode_scan.dart';
import 'package:fm_shop/ui/widgets/issue_picker.dart';
import 'package:fm_shop/domain/reports/shop_report.dart' show ReportPeriod;
import 'package:fm_shop/data/file_out.dart';
import 'package:fm_shop/ui/screens/reports/reports_screen.dart';
import 'package:fm_shop/ui/shell/action_dial.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart' show OptionKind;
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/domain/common/money.dart';
import 'package:fm_shop/app/nav.dart';
import 'package:fm_shop/data/printing/print_look_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fm_shop/app/router.dart';
import 'package:fm_shop/data/recent_records.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/supplier_repository.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/enquiry_repository.dart';
import 'package:fm_shop/data/label_repository.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/rating_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart'
    show SellerPayment;
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/reports/cash_book.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/service/checklist.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/data/task_repository.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/dashboard/board.dart';
import 'package:fm_shop/domain/devices/tac_registry.dart';
import 'package:fm_shop/domain/labels/label_target.dart';
import 'package:fm_shop/ui/screens/enquiries/enquiry_form_sheet.dart';
import 'package:fm_shop/ui/screens/sales/sale_form_sheet.dart';
import 'package:fm_shop/ui/screens/second_hand/second_hand_form_sheet.dart';
import 'package:fm_shop/ui/screens/service/service_form_sheet.dart';
import 'package:fm_shop/ui/screens/customers/customer_list_screen.dart';
import 'package:fm_shop/ui/shell/more_screen.dart';
import 'package:fm_shop/ui/shell/plus_room.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';

import 'dart:async';

import 'package:fm_shop/ui/tour/app_tour.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/service/service_list_screen.dart';
import 'package:fm_shop/ui/screens/suppliers/supplier_detail_screen.dart';

Future<GoRouter> pumpApp(
  WidgetTester tester,
  AuthState auth, {
  ThemeData? theme,
  RecentRecords? recent,
  TourPrefs? tourPrefs,
  PrintLookStore? looks,
  Size size = const Size(400, 900),
}) async {
  // A phone, not the 800x600 default. Tests of the whole More page pass a
  // taller one: the grouped list runs below a phone's first screen.
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final router = buildRouter(auth);
  final settings = InMemorySettingsStore();
  addTearDown(settings.dispose);
  final secondHand = InMemorySecondHandStore();
  addTearDown(secondHand.dispose);
  final customers = InMemoryCustomerStore();
  addTearDown(customers.dispose);
  final service = InMemoryServiceStore(settings: settings);
  addTearDown(service.dispose);
  final products = InMemoryProductStore();
  addTearDown(products.dispose);
  final enquiries = InMemoryEnquiryStore();
  addTearDown(enquiries.dispose);
  final tasks = InMemoryTaskStore();
  addTearDown(tasks.dispose);
  final sales = InMemorySalesStore(
    stock: secondHand,
    products: products,
    customers: customers,
  );
  addTearDown(sales.dispose);
  final labels = InMemoryLabelStore(
    targets: {
      LabelTargetKind.secondHand: LabelTargetBinding(
        snapshot: secondHand.labelSnapshot,
        attach: (id, number) => secondHand.attachLabel(id, number),
      ),
      LabelTargetKind.service: LabelTargetBinding(
        snapshot: service.labelSnapshot,
        attach: (_, _) async => null,
      ),
      LabelTargetKind.product: LabelTargetBinding(
        snapshot: products.labelSnapshot,
        attach: (id, number) => products.attachLabel(id, number),
      ),
    },
  );
  addTearDown(labels.dispose);
  final ratings = InMemoryRatingStore();
  addTearDown(ratings.dispose);

  // The same providers main.dart gives the app. A screen that reaches for a
  // repository the test did not provide fails as a missing provider, not as a
  // routing problem, which is a long way from the real fault.
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        ChangeNotifierProvider<SecondHandRepository>.value(value: secondHand),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<ServiceRepository>.value(value: service),
        ChangeNotifierProvider<ProductRepository>.value(value: products),
        ChangeNotifierProvider<EnquiryRepository>.value(value: enquiries),
        ChangeNotifierProvider<TaskRepository>.value(value: tasks),
        ChangeNotifierProvider<SalesRepository>.value(value: sales),
        ChangeNotifierProvider<LabelRepository>.value(value: labels),
        ChangeNotifierProvider<RatingRepository>.value(value: ratings),
        Provider<PublicRatings>.value(value: ratings.public),
        Provider<TacRegistry>.value(value: SeedTacRegistry()),
        Provider<PrintServer>.value(value: RecordingPrintServer()),
        Provider<DraftStore>.value(value: InMemoryDraftStore()),
        ChangeNotifierProvider<SupplierRepository>.value(
          value: InMemorySupplierStore(),
        ),
        ChangeNotifierProvider<ExpenseRepository>.value(
          value: InMemoryExpenseStore(),
        ),
        ChangeNotifierProvider<RecentRecords>.value(
          value: recent ?? RecentRecords(),
        ),
        if (tourPrefs != null) Provider<TourPrefs>.value(value: tourPrefs),
        if (looks != null)
          ChangeNotifierProvider<PrintLookStore>.value(value: looks),
      ],
      child: MaterialApp.router(routerConfig: router, theme: theme),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// The page on top, including one opened over another (openPage).
String locationOf(GoRouter router) => currentUri(router).path;

/// Firebase still restoring the session: the router holds where it is.
class _Restoring extends AuthState {
  bool restoring = true;
  @override
  bool get loading => restoring;
  void finish() {
    restoring = false;
    notifyListeners();
  }
}

class _MemoryTourPrefs extends TourPrefs {
  bool wasOffered = false;
  @override
  Future<bool> offered() async => wasOffered;
  @override
  Future<void> markOffered() async => wasOffered = true;
}

/// No IMEI typed on a new repair: ticked as not readable (owner,
/// 2026-12-24). Through the tick's own callback: on a small test screen it
/// can sit under the sheet's buttons.
Future<void> noImei(WidgetTester tester) async {
  final f = find.byKey(const Key('imei-unreadable'));
  if (f.evaluate().isEmpty) await reveal(tester, f);
  if (f.evaluate().isEmpty) return;
  tester.widget<CheckboxListTile>(f).onChanged!(true);
  await tester.pumpAndSettle();
}

Future<void> openReportTab(WidgetTester t, String name) async {
  final chip = find.byKey(Key('report-tab-$name'));
  await t.ensureVisible(chip);
  await t.pumpAndSettle();
  await t.tap(chip);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('the tour is not offered before login — only once signed in '
      'to a shop', (tester) async {
    final auth = _Restoring();
    final prefs = _MemoryTourPrefs();
    final router = await pumpApp(tester, auth, tourPrefs: prefs);
    // Still finding out who this is: no offer yet.
    expect(find.byKey(const Key('tour-start')), findsNothing);

    auth.finish(); // signed out
    await tester.pumpAndSettle();
    expect(locationOf(router), '/login');
    expect(find.byKey(const Key('tour-start')), findsNothing);
    expect(prefs.wasOffered, isFalse);

    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tour-start')), findsOneWidget);
    expect(prefs.wasOffered, isTrue);
  });

  testWidgets('a signed-out open lands on login', (tester) async {
    final router = await pumpApp(tester, AuthState());
    expect(locationOf(router), '/login');
  });

  testWidgets('the scan page opens without signing in — that is the point of '
      'printing it on a label', (tester) async {
    final router = await pumpApp(tester, AuthState());
    router.go('/scan/26042');
    await tester.pumpAndSettle();
    expect(locationOf(router), '/scan/26042');
    expect(find.text('Label 26042'), findsOneWidget);
  });

  testWidgets('the rating page opens without signing in — the customer has '
      'no account', (tester) async {
    final router = await pumpApp(tester, AuthState());
    router.go('/rate/some-token');
    await tester.pumpAndSettle();
    expect(locationOf(router), '/rate/some-token');
    expect(find.textContaining('not valid'), findsOneWidget);
  });

  testWidgets('an admin reaches ratings; staff are sent home', (tester) async {
    final admin = AuthState();
    await admin.signInLocally(email: 'a@b.c', role: Role.admin);
    var router = await pumpApp(tester, admin);
    router.go('/admin/ratings');
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/ratings');

    final staff = AuthState();
    await staff.signInLocally(email: 's@b.c', role: Role.staff);
    router = await pumpApp(tester, staff);
    router.go('/admin/ratings');
    await tester.pumpAndSettle();
    expect(locationOf(router), '/dashboard');
  });

  // Flow review #29, owner's H: Labels is the one /admin page staff open,
  // to print a peeled sticker again.
  testWidgets('staff open Labels; other /admin pages still send them home', (
    tester,
  ) async {
    final staff = AuthState();
    await staff.signInLocally(email: 's@b.c', role: Role.staff);
    final router = await pumpApp(tester, staff);
    router.go('/admin/labels');
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/labels');
    router.go('/admin/staff');
    await tester.pumpAndSettle();
    expect(locationOf(router), '/dashboard');
  });

  testWidgets('signing in lands on the dashboard', (tester) async {
    final auth = AuthState();
    final router = await pumpApp(tester, auth);
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    await tester.pumpAndSettle();
    expect(locationOf(router), '/dashboard');
  });

  testWidgets("a supplier's own page opens by name; staff are sent home", (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/suppliers/${Uri.encodeComponent('Kumar Traders')}');
    await tester.pumpAndSettle();
    final page = tester.widget<SupplierDetailScreen>(
      find.byType(SupplierDetailScreen),
    );
    expect(page.name, 'Kumar Traders');

    final staff = AuthState();
    await staff.signInLocally(email: 's@b.c', role: Role.staff);
    final staffRouter = await pumpApp(tester, staff);
    staffRouter.go('/suppliers/Kumar%20Traders');
    await tester.pumpAndSettle();
    expect(locationOf(staffRouter), '/dashboard');
  });

  testWidgets('staff following an admin link are put back on the dashboard', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.staff);
    final router = await pumpApp(tester, auth);
    router.go('/admin/settings');
    await tester.pumpAndSettle();
    expect(locationOf(router), '/dashboard');
  });

  testWidgets('what is owed to sellers (and what each phone cost) is the '
      "owner's page, as Home says", (tester) async {
    final staff = AuthState();
    await staff.signInLocally(email: 's@b.c', role: Role.staff);
    final router = await pumpApp(tester, staff);
    router.go('/owed-to-sellers');
    await tester.pumpAndSettle();
    expect(locationOf(router), '/dashboard');
  });

  testWidgets('an admin reaches settings', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/admin/settings');
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings');
  });

  testWidgets('Settings opened from More has a way back to More', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth, size: const Size(400, 1800));
    router.go('/more');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('more-/admin/settings')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(locationOf(router), kMorePath);
  });

  testWidgets('each setting has its own page, with its name and a way back', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    // Settings is under More now (2026-12-24): an arrow back to More.
    router.go('/admin/settings');
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget);

    // Its group's tile first (look A3, 30 Dec 2026).
    final tile = find.byKey(const Key('settings-group-lists'));
    await tester.scrollUntilVisible(
      tile,
      200,
      scrollable: find
          .ancestor(
            of: find.byKey(const Key('settings-shop')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings/group/lists');
    await reveal(tester, find.byKey(const Key('settings-brands')));
    await tester.tap(find.byKey(const Key('settings-brands')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings/brands');
    expect(find.text('Brands & models'), findsWidgets);

    // A brand opens its models, titled by the brand.
    final samsung = find.byKey(const Key('option-brands-Samsung'));
    await reveal(tester, samsung);
    await tester.ensureVisible(samsung);
    await tester.pumpAndSettle();
    await reveal(tester, samsung);
    await tester.tap(samsung);
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings/models/Samsung');

    await reveal(tester, find.byType(BackButton));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings/brands');
    // Back to the group, then to Settings.
    await reveal(tester, find.byType(BackButton));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings/group/lists');
    await reveal(tester, find.byType(BackButton));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings');
  });

  testWidgets('the arrow at the top asks before closing a sticker with '
      'unsaved changes, as the phone\'s Back does (R-27)', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    SharedPreferences.setMockInitialValues({});
    final looks = PrintLookStore(await SharedPreferences.getInstance());
    final router = await pumpApp(
      tester,
      auth,
      looks: looks,
      size: const Size(420, 1800),
    );
    router.go('/admin/settings/labelDesign');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stk-kind-product')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings/sticker/product');

    // Nothing changed: the arrow just goes back.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings/labelDesign');
    expect(find.text('Leave without saving?'), findsNothing);

    // A part added and not saved: the arrow asks first.
    await tester.tap(find.byKey(const Key('stk-kind-product')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('stk-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stk-add')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('stk-add-shopPhone')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stk-add-shopPhone')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-no')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings/sticker/product');

    // Throw away: closed, and asked only once.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-yes')));
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsNothing);
    expect(locationOf(router), '/admin/settings/labelDesign');
  });

  testWidgets('a bottom-bar tab has no back arrow', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/service');
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('every nav destination resolves to a screen', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    for (final item in kNavItems.where((i) => !i.staffOnly)) {
      router.go(item.path);
      await tester.pumpAndSettle();
      expect(locationOf(router), item.path, reason: item.label);
      expect(
        find.text('No screen for ${item.path}'),
        findsNothing,
        reason: item.label,
      );
    }
  });

  testWidgets('detail routes resolve under every list', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    const details = [
      '/customers/c1',
      '/inventory/second-hand/d1',
      '/products/p1',
      '/service/s1',
      '/sales/x1',
      '/enquiries/e1',
    ];
    for (final path in details) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(locationOf(router), path);
      expect(find.text('No screen for $path'), findsNothing, reason: path);
    }
    // A wrong address has a way out.
    router.go('/nowhere');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('not-found-home')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/dashboard');
  });

  group('an account with no shop', () {
    testWidgets('lands on shop setup, not on an empty dashboard', (
      tester,
    ) async {
      // Every screen reads a shop's data, so a dashboard full of zeroes would
      // look like a broken app rather than an unfinished setup.
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin, shopId: '');
      final router = await pumpApp(tester, auth);
      expect(locationOf(router), '/shop/new');
    });

    testWidgets('cannot reach any shop screen by deep link', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin, shopId: '');
      final router = await pumpApp(tester, auth);

      for (final path in ['/dashboard', '/customers', '/sales', '/service']) {
        router.go(path);
        await tester.pumpAndSettle();
        expect(locationOf(router), '/shop/new', reason: path);
      }
    });

    testWidgets('once a shop is attached the setup screen is behind them', (
      tester,
    ) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin, shopId: '');
      final router = await pumpApp(tester, auth);
      expect(locationOf(router), '/shop/new');

      auth.attachShop(shopId: 'sri-balaji-4f2a', shopName: 'Sri Balaji');
      await tester.pumpAndSettle();
      expect(locationOf(router), '/dashboard');
    });

    testWidgets('hasShop is what the gate reads, not signedIn alone', (
      tester,
    ) async {
      final auth = AuthState();
      expect(auth.hasShop, isFalse);
      await auth.signInLocally(email: 'a@b.c', role: Role.admin, shopId: '');
      expect(auth.signedIn, isTrue);
      expect(auth.hasShop, isFalse);
      auth.attachShop(shopId: 's1', shopName: 'S1');
      expect(auth.hasShop, isTrue);
      // Whoever creates a shop is its admin by definition.
      expect(auth.isAdmin, isTrue);
    });
  });

  testWidgets('signing out returns to login', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    await auth.signOut();
    await tester.pumpAndSettle();
    expect(locationOf(router), '/login');
  });

  testWidgets('the More page hides admin areas from staff', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.staff);
    final router = await pumpApp(tester, auth, size: const Size(400, 1800));
    // More is the last tab, for the owner and staff (2026-12-24).
    await tester.tap(find.byKey(const Key('nav-/more')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/more');
    expect(find.text('Settings'), findsNothing);
    expect(find.text('Reports'), findsNothing);
    expect(find.text('Staff'), findsNothing);
    // The areas staff do work in are still there (Sales is in the bar,
    // its name under its icon).
    expect(
      find.descendant(
        of: find.byKey(const Key('nav-bar')),
        matching: find.text('Sales'),
      ),
      findsOneWidget,
    );
    expect(find.text('Customers'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
  });

  testWidgets('the More page shows admins every area', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    await pumpApp(tester, auth, size: const Size(400, 1800));
    // More is the last tab, for the owner and staff (2026-12-24).
    await tester.tap(find.byKey(const Key('nav-/more')));
    await tester.pumpAndSettle();
    // Only in More: it left the owner's bar for More (2026-12-24).
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
    expect(find.text('Staff'), findsOneWidget);
  });

  testWidgets('there is no side menu', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    await pumpApp(tester, auth);
    expect(find.byTooltip('Open navigation menu'), findsNothing);
  });

  group('Back goes one level up, and only Home leaves the app', () {
    test('a record goes back to its list', () {
      expect(backTarget('/customers/c1'), '/customers');
      expect(backTarget('/inventory/second-hand/d1'), '/inventory/second-hand');
      expect(backTarget('/service/s1'), '/service');
    });

    test('an area opened from More goes back to More', () {
      for (final path in [
        '/customers',
        '/products',
        '/admin/staff',
        '/reports',
        '/admin/settings',
      ]) {
        expect(backTarget(path), kMorePath, reason: path);
      }
    });

    test('a bottom-bar tab goes back to Home', () {
      for (final path in [
        '/inventory/second-hand',
        '/scanner',
        '/service',
        '/sales',
        kMorePath,
      ]) {
        expect(backTarget(path), '/dashboard', reason: path);
      }
    });

    test('Home is the only place Back closes the app', () {
      expect(backTarget('/dashboard'), isNull);
      for (final item in kNavItems.where((i) => i.path != '/dashboard')) {
        expect(backTarget(item.path), isNotNull, reason: item.path);
      }
    });

    testWidgets('pressing Back from an area opened via More lands on More', (
      tester,
    ) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      router.go('/customers');
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), kMorePath);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), '/dashboard');
    });

    testWidgets('the menu button slides More over the page, once, and Back '
        'slides it off again', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      router.go('/service');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('nav-more')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      // On its way in from the right.
      expect(tester.getTopLeft(find.byType(MoreScreen)).dx, greaterThan(20));
      await tester.pumpAndSettle();
      expect(locationOf(router), kMorePath);
      expect(find.byType(BackButton), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), '/service');
    });

    testWidgets('More is on the bar for the owner and staff, and Settings '
        'is inside More for the owner only', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth, size: const Size(400, 1800));
      expect(find.byKey(const Key('nav-/admin/settings')), findsNothing);
      await tester.tap(find.byKey(const Key('nav-/more')));
      await tester.pumpAndSettle();
      expect(locationOf(router), kMorePath);
      // Settings opened from More keeps More lit, and Back returns to More.
      await tester.tap(find.byKey(const Key('more-/admin/settings')));
      await tester.pumpAndSettle();
      expect(locationOf(router), '/admin/settings');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), kMorePath);

      final staff = AuthState();
      await staff.signInLocally(email: 's@b.c', role: Role.staff);
      await pumpApp(tester, staff, size: const Size(400, 1800));
      expect(find.byKey(const Key('nav-/sales')), findsOneWidget);
      expect(find.byKey(const Key('nav-/more')), findsOneWidget);
      expect(find.byKey(const Key('nav-/admin/settings')), findsNothing);
      await tester.tap(find.byKey(const Key('nav-/more')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('more-/admin/settings')), findsNothing);
    });

    testWidgets('the picture on Home opens the profile, and Back returns '
        'Home', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      await tester.tap(find.byKey(const Key('home-profile')));
      await tester.pumpAndSettle();
      expect(locationOf(router), kProfilePath);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), '/dashboard');
    });

    testWidgets('a list comes back where it was left, with its filter', (
      tester,
    ) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth, size: const Size(400, 560));
      router.go('/service');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('service-tab-All')));
      await tester.pumpAndSettle();
      ScrollPosition list() => tester
          .stateList<ScrollableState>(
            find.descendant(
              of: find.byType(ServiceListScreen),
              matching: find.byType(Scrollable),
            ),
          )
          .map((s) => s.position)
          .firstWhere((p) => p.axis == Axis.vertical && p.maxScrollExtent > 0);
      list().jumpTo(90);
      await tester.pumpAndSettle();
      router.go('/sales');
      await tester.pumpAndSettle();
      router.go('/service');
      await tester.pumpAndSettle();
      expect(list().pixels, 90);
      expect(SearchMemory.filterName('repairs'), 'All');
      expect(
        tester
            .widget<CountChip>(
              find.byKey(const Key('service-tab-All'), skipOffstage: false),
            )
            .selected,
        isTrue,
      );
      // A Home tile opens its own list at the top.
      router.go('/dashboard');
      await tester.pumpAndSettle();
      router.go('/service?tab=Overdue');
      await tester.pumpAndSettle();
      expect(SearchMemory.placeOf('/service?tab=Overdue'), 0);
    });

    testWidgets('Mobiles has one Buy phone button, above the bar, and it '
        'opens the form', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      router.go('/inventory/second-hand');
      await tester.pumpAndSettle();
      final buy = find.byKey(const Key('mobiles-buy'));
      expect(buy, findsOneWidget);
      expect(find.byTooltip('Buy phone'), findsOneWidget);
      expect(
        tester.getRect(buy).bottom,
        lessThan(tester.getRect(find.byKey(const Key('nav-bar'))).top),
      );
      await tester.tap(buy);
      await tester.pumpAndSettle();
      expect(find.byType(PurchaseForm), findsOneWidget);
    });

    testWidgets('Repairs has one New repair button, above the bar, and it '
        'opens the form', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      router.go('/service');
      await tester.pumpAndSettle();
      final add = find.byKey(const Key('repairs-new'));
      expect(add, findsOneWidget);
      expect(find.byTooltip('New repair'), findsOneWidget);
      expect(
        tester.getRect(add).bottom,
        lessThan(tester.getRect(find.byKey(const Key('nav-bar'))).top),
      );
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('service-customerSearch')), findsOneWidget);
    });

    testWidgets('Sales has one New sale button, above the bar, and it '
        'opens the form', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      router.go('/sales');
      await tester.pumpAndSettle();
      final add = find.byKey(const Key('sales-new'));
      expect(add, findsOneWidget);
      expect(find.byTooltip('New sale'), findsOneWidget);
      expect(
        tester.getRect(add).bottom,
        lessThan(tester.getRect(find.byKey(const Key('nav-bar'))).top),
      );
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.byType(SaleForm), findsOneWidget);
    });

    testWidgets('a page under More runs on to the bar, under the +, with no '
        'empty band; its last row still scrolls up clear of the +', (
      tester,
    ) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      // A phone short enough for More to scroll.
      tester.view.physicalSize =
          const Size(400, 700) * tester.view.devicePixelRatio;
      router.go(kMorePath);
      await tester.pumpAndSettle();
      final bar = tester.getRect(find.byKey(const Key('nav-bar')));
      final plus = tester.getRect(find.byKey(const Key('home-actions')));
      final list = find
          .descendant(
            of: find.byType(MoreScreen),
            matching: find.byType(ListView),
          )
          .first;
      // The list's window goes down to the bar: the + floats over it. It
      // used to stop 68 above the bar, cut off at Labels over a white strip.
      expect(tester.getRect(list).bottom, moreOrLessEquals(bar.top));
      await tester.drag(list, const Offset(0, -5000));
      await tester.pumpAndSettle();
      // At the end, the last row stands above the +, not under it.
      expect(
        tester.getRect(find.byKey(const Key('delete-account'))).bottom,
        lessThanOrEqualTo(plus.top),
      );
    });

    testWidgets('every page with the + runs on to the bar; a page with no + '
        'keeps no room for it', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      for (final path in [
        kMorePath,
        '/search',
        '/customers',
        '/products',
        '/enquiries',
        '/owed-to-sellers',
        '/due-payments',
        '/scanner',
        '/label-printer',
        '/reports',
        '/admin/labels',
        '/admin/staff',
        '/suppliers',
        '/outside-labour',
        '/expenses',
        '/attendance',
        '/admin/tasks',
        '/admin/import-contacts',
        '/admin/settings',
      ]) {
        router.go(path);
        await tester.pumpAndSettle();
        // Every page says its own name, never the app's (18 Dec no. 28).
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text('Shop Manager'),
          ),
          findsNothing,
          reason: path,
        );
        final room = find.byType(PlusRoom);
        expect(room, findsOneWidget, reason: path);
        expect(
          tester.widget<PlusRoom>(room).room,
          greaterThan(0),
          reason: path,
        );
        expect(
          tester.getRect(room).bottom,
          moreOrLessEquals(
            tester.getRect(find.byKey(const Key('nav-bar'))).top,
          ),
          reason: path,
        );
      }
      router.go('/service/s1');
      await tester.pumpAndSettle();
      expect(tester.widget<PlusRoom>(find.byType(PlusRoom)).room, 0);
    });

    testWidgets("the owner's Tasks page has one Add: the +, above the bar, "
        'and it opens a new task', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      router.go('/admin/tasks');
      await tester.pumpAndSettle();
      final add = find.byKey(const Key('tasks-new'));
      expect(add, findsOneWidget);
      // The page's own Add task, which stood over the + and the last job's
      // Done, is gone.
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byKey(const Key('home-actions')), findsNothing);
      expect(
        tester.getRect(add).bottom,
        lessThan(tester.getRect(find.byKey(const Key('nav-bar'))).top),
      );
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('task-title')), findsOneWidget);
    });

    testWidgets("a staff member's My Tasks keeps the + menu: staff add no "
        'tasks', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.staff);
      final router = await pumpApp(tester, auth);
      router.go('/tasks');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tasks-new')), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byKey(const Key('home-actions')), findsOneWidget);
    });

    testWidgets('scrolling down slides the bar away and the button off the '
        'right side; scrolling up, or its tab, brings both back', (
      tester,
    ) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      // A phone short enough for the list to scroll.
      tester.view.physicalSize =
          const Size(400, 480) * tester.view.devicePixelRatio;
      router.go('/service');
      await tester.pumpAndSettle();
      final bar = find.byKey(const Key('nav-bar'));
      final plus = find.byType(ActionDial);
      final list = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      final up = tester.getRect(plus);
      expect(tester.getRect(bar).bottom, 480);

      await tester.drag(list.first, const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(bar.hitTestable(), findsNothing);
      expect(tester.getRect(plus).left, greaterThanOrEqualTo(400));
      final tab = find.byKey(const Key('side-tab'));
      expect(tester.getRect(tab).right, 400);
      expect(tester.getRect(tab).bottom, lessThan(480));
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(tester.getRect(plus), up);
      expect(tester.getRect(bar).bottom, 480);
      expect(tab, findsNothing);

      await tester.drag(list.first, const Offset(0, -100));
      await tester.pumpAndSettle();
      expect(bar.hitTestable(), findsNothing);

      await tester.drag(list.first, const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(tester.getRect(bar).bottom, 480);
      expect(tester.getRect(plus), up);

      // A mouse wheel or trackpad does the same as a finger.
      Future<void> wheel(double dy) async {
        final mouse = TestPointer(9, PointerDeviceKind.mouse)
          ..hover(tester.getCenter(list.first));
        for (var i = 0; i < 4; i++) {
          await tester.sendEventToBinding(mouse.scroll(Offset(0, dy)));
        }
        await tester.pumpAndSettle();
      }

      await wheel(8);
      expect(bar.hitTestable(), findsNothing);
      await wheel(-8);
      expect(tester.getRect(bar).bottom, 480);

      // Another page always starts with the bar up.
      await tester.drag(list.first, const Offset(0, -150));
      await tester.pumpAndSettle();
      router.go('/sales');
      await tester.pumpAndSettle();
      expect(tester.getRect(bar).bottom, 480);
    });

    testWidgets('a detail page hides the dock and the +; Back brings both '
        'back on the list', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      router.go('/service');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('nav-bar')), findsOneWidget);
      expect(find.byType(ActionDial), findsOneWidget);

      for (final detail in [
        '/service/s1',
        '/inventory/second-hand/sh-1',
        '/admin/settings/brands',
      ]) {
        router.go(detail);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('nav-bar')), findsNothing, reason: detail);
        expect(find.byType(ActionDial), findsNothing, reason: detail);
        // The way out is on screen.
        expect(find.byType(BackButton), findsOneWidget, reason: detail);
      }

      router.go('/service/s1');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(locationOf(router), '/service');
      expect(find.byKey(const Key('nav-bar')), findsOneWidget);
      expect(find.byType(ActionDial), findsOneWidget);

      // The phone's own Back does the same.
      router.go('/service/s1');
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), '/service');
      expect(find.byKey(const Key('nav-bar')), findsOneWidget);
    });

    testWidgets('a message on a record page lifts the page\'s own buttons '
        'over it, and lets them down after (R-15)', (tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      router.go('/service');
      await tester.pumpAndSettle();
      final repo = tester
          .element(find.byType(ActionDial))
          .read<ServiceRepository>();
      await repo.save(
        const ServiceOrder(id: 'm1', brand: 'Vivo', model: 'Y21'),
      );
      router.go('/service/m1');
      await tester.pumpAndSettle();
      final start = find.text('Start the repair');
      final before = tester.getRect(start);
      await tester.tap(start);
      await tester.pumpAndSettle();
      final message = tester.getRect(find.byType(SnackBar));
      // The main button (now "Mark ready") stands clear on top of it.
      final ready = find.text('Mark ready');
      expect(message.height, greaterThan(30));
      expect(tester.getRect(ready).bottom, lessThanOrEqualTo(message.top));
      // And it can be pressed while the message is there.
      await tester.tap(ready);
      await tester.pumpAndSettle();
      // What is charged is asked at Ready (owner, 2026-12-24).
      await tester.enterText(find.byKey(const Key('charge-amount')), '1500');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('charge-set')));
      await tester.pumpAndSettle();
      expect(repo.byId('m1')!.status, 'Ready');
      // Gone: the buttons are back down.
      await tester.pump(const Duration(seconds: 12));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 12));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(
        tester.getRect(find.text('Hand the phone back')).top,
        moreOrLessEquals(before.top, epsilon: 3),
      );
    });

    testWidgets('pressing Back from a record lands on its list', (
      tester,
    ) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      router.go('/service/s1');
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), '/service');
    });
  });

  testWidgets('logging out from More returns to login', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.staff);
    final router = await pumpApp(tester, auth, size: const Size(400, 1800));
    // More is the last tab, for the owner and staff (2026-12-24).
    await tester.tap(find.byKey(const Key('nav-/more')));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Logout'));
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    // Asked first (report 2): "Stay" keeps them in, the second Logout leaves.
    expect(find.text('Log out of this phone?'), findsOneWidget);
    await reveal(tester, find.byKey(const Key('logout-confirm')));
    await tester.tap(find.byKey(const Key('logout-confirm')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/login');
  });

  group('a "New …" button on Home opens the form, not the list', () {
    Future<GoRouter> home(WidgetTester tester) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      expect(locationOf(router), '/dashboard');
      return router;
    }

    testWidgets('New sale', (tester) async {
      final router = await home(tester);
      await openActions(tester);
      await reveal(tester, find.byKey(const Key('home-new-sale')));
      await tester.tap(find.byKey(const Key('home-new-sale')));
      await tester.pumpAndSettle();
      expect(find.byType(SaleForm), findsOneWidget);
      expect(locationOf(router), '/dashboard');
    });

    testWidgets('New repair', (tester) async {
      final router = await home(tester);
      await openActions(tester);
      await reveal(tester, find.byKey(const Key('home-new-repair')));
      await tester.tap(find.byKey(const Key('home-new-repair')));
      await tester.pumpAndSettle();
      expect(find.byType(ServiceIntakeForm), findsOneWidget);
      expect(locationOf(router), '/dashboard');
    });

    testWidgets('after saving a repair, Open goes straight to it', (
      tester,
    ) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth, size: const Size(400, 3200));
      await openActions(tester);
      await reveal(tester, find.byKey(const Key('home-new-repair')));
      await tester.tap(find.byKey(const Key('home-new-repair')));
      await tester.pumpAndSettle();
      await addCustomer(tester, 'service', phone: '9876543210');
      await reveal(tester, find.byKey(const Key('service-brand')));
      await tester.enterText(find.byKey(const Key('service-brand')), 'Honor');
      await reveal(tester, find.byKey(const Key('service-model')));
      await tester.enterText(find.byKey(const Key('service-model')), 'X9b');
      await reveal(tester, find.byKey(const Key('service-complaintFind')));
      await tester.enterText(
        find.byKey(const Key('service-complaintFind')),
        'charging',
      );
      await tester.pumpAndSettle();
      final complaint = find.widgetWithText(FilterChip, 'Not charging');
      await reveal(tester, complaint);
      await tester.ensureVisible(complaint);
      await tester.pumpAndSettle();
      await reveal(tester, complaint);
      await tester.tap(complaint);
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('service-estimatedPrice')));
      await tester.enterText(
        find.byKey(const Key('service-estimatedPrice')),
        '1500',
      );
      await tester.pumpAndSettle();
      await noImei(tester);
      final save = find.widgetWithText(FilledButton, 'Save');
      await reveal(tester, save);
      await tester.ensureVisible(save);
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.byType(ServiceIntakeForm), findsNothing);
      await reveal(tester, find.byKey(const Key('saved-open')));
      await tester.tap(find.byKey(const Key('saved-open')));
      await tester.pumpAndSettle();
      expect(locationOf(router), startsWith('/service/'));
      expect(locationOf(router), isNot('/service/new'));
    });

    testWidgets('New purchase', (tester) async {
      final router = await home(tester);
      await openActions(tester);
      await reveal(tester, find.byKey(const Key('home-buy-phone')));
      await tester.tap(find.byKey(const Key('home-buy-phone')));
      await tester.pumpAndSettle();
      expect(find.byType(PurchaseForm), findsOneWidget);
      expect(locationOf(router), '/dashboard');
    });

    testWidgets('Enquiry', (tester) async {
      final router = await home(tester);
      await openActions(tester);
      await reveal(tester, find.byKey(const Key('home-enquiry')));
      await tester.tap(find.byKey(const Key('home-enquiry')));
      await tester.pumpAndSettle();
      expect(find.byType(EnquiryForm), findsOneWidget);
      expect(locationOf(router), '/dashboard');
    });
  });

  testWidgets('More has its tiles and two groups; every area '
      'still listed once', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth, size: const Size(400, 1800));
    router.go('/more');
    await tester.pumpAndSettle();
    for (final h in ['Money and stock', 'People and work']) {
      expect(find.text(h), findsOneWidget, reason: h);
    }
    // Nothing fell into "Other": every admin area has a heading.
    expect(find.text('Other'), findsNothing);
    final onBar = kBottomNav.map((d) => d.path).toSet();
    for (final item in kNavItems.where(
      (i) =>
          i.visibleTo(isAdmin: true) &&
          !onBar.contains(i.path) &&
          // Only for a shop with attendance switched on (off here).
          i.path != '/attendance',
    )) {
      final key = find.byKey(Key('more-${item.path}'), skipOffstage: false);
      expect(key, findsOneWidget, reason: item.path);
    }
    // The large tiles are over the two groups of small icons.
    double top(Finder f) => tester.getTopLeft(f).dy;
    expect(
      top(find.byKey(const Key('more-/due-payments'))),
      lessThan(top(find.text('Money and stock'))),
    );
    expect(
      top(find.text('Money and stock')),
      lessThan(top(find.text('People and work'))),
    );
    // The figure under a tile's name.
    expect(find.textContaining("Today's sales ₹"), findsOneWidget);
  });

  // Change F: Owed to sellers has its own row under Money, for the owner.
  testWidgets('More lists Owed to sellers under Money, for the owner only', (
    tester,
  ) async {
    final owner = AuthState();
    await owner.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, owner, size: const Size(400, 1800));
    router.go('/more');
    await tester.pumpAndSettle();
    final row = find.byKey(const Key('more-/owed-to-sellers'));
    expect(row, findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('more-/due-payments'))).dy,
      lessThan(tester.getTopLeft(row).dy),
    );
    expect(
      tester.getTopLeft(row).dy,
      lessThan(tester.getTopLeft(find.text('People and work')).dy),
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(locationOf(router), '/owed-to-sellers');

    final staff = AuthState();
    await staff.signInLocally(email: 's@b.c', role: Role.staff);
    final again = await pumpApp(tester, staff, size: const Size(400, 1800));
    again.go('/more');
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('more-/owed-to-sellers'), skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('the search box on More finds a page, a setting, and a page by '
      'the word people use for it; X brings the menu back', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/more');
    await tester.pumpAndSettle();
    final box = find.byKey(const Key('more-search'));
    Finder found(String route) => find.byKey(Key('more-found-$route'));

    await tester.enterText(box, 'udhaar');
    await tester.pumpAndSettle();
    expect(found('/due-payments'), findsOneWidget);
    expect(find.byKey(const Key('more-/customers')), findsNothing);

    await tester.enterText(box, 'zzzz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('more-no-match')), findsOneWidget);

    await tester.enterText(box, 'log out');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('more-logout')), findsOneWidget);

    await tester.enterText(box, 'brand');
    await tester.pumpAndSettle();
    await tester.tap(found('/admin/settings/brands'));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings/brands');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    // Back on what was found.
    expect(locationOf(router), kMorePath);
    expect(found('/admin/settings/brands'), findsOneWidget);

    await tester.tap(find.byKey(const Key('search-clear')));
    await tester.pumpAndSettle();
    expect(found('/admin/settings/brands'), findsNothing);
    expect(find.text('Money and stock'), findsOneWidget);
  });

  testWidgets("the name on More opens My profile, and the shop there opens the "
      "shop's details, for the owner only", (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/more');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('my-day-open-profile')));
    await tester.pumpAndSettle();
    expect(locationOf(router), kProfilePath);
    await tester.tap(find.byKey(const Key('profile-shop')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/settings/shop');
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(locationOf(router), kMorePath);
  });

  testWidgets("staff: the shop on My profile opens nothing, More finds no "
      'settings, and My wallet shows only once rewards are set', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 's@b.c', role: Role.staff);
    final router = await pumpApp(tester, auth);
    router.go('/more');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('more-/my-wallet')), findsNothing);
    await tester.tap(find.byKey(const Key('my-day-open-profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-shop')));
    await tester.pumpAndSettle();
    expect(locationOf(router), kProfilePath);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('more-search')), 'brand');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('more-no-match')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('more-search')), '');
    await tester
        .element(find.byType(MoreScreen))
        .read<SettingsRepository>()
        .setRatingRewards([0, 0, 0, 20, 50]);
    await tester.pumpAndSettle();
    final wallet = find.byKey(const Key('more-/my-wallet'));
    await tester.scrollUntilVisible(
      wallet,
      100,
      scrollable: find
          .descendant(
            of: find.byType(MoreScreen),
            matching: find.byType(Scrollable),
          )
          .last,
    );
    // Clear of the bar and the +.
    await tester.drag(find.byType(MoreScreen), const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(wallet);
    await tester.pumpAndSettle();
    expect(locationOf(router), '/my-wallet');
    expect(find.byKey(const Key('wallet-total')), findsOneWidget);
  });

  testWidgets("a person's wallet has no bottom bar and no + over its Pay", (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/admin/ratings/name%3Amani');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wallet-total')), findsOneWidget);
    expect(find.byKey(const Key('nav-bar')), findsNothing);
    expect(find.byKey(const Key('home-actions')), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/admin/ratings');
  });

  testWidgets('staff see My Tasks under Work, and no admin areas', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 's@b.c', role: Role.staff);
    final router = await pumpApp(tester, auth, size: const Size(400, 1800));
    router.go('/more');
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('more-/tasks'), skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('more-/admin/staff'), skipOffstage: false),
      findsNothing,
    );
    expect(find.text('Other'), findsNothing);
  });

  testWidgets('a page opened from More slides over it; Back returns to More', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/more');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('more-/customers')),
      200,
      scrollable: find.descendant(
        of: find.descendant(
          of: find.byType(MoreScreen),
          matching: find.byType(ListView),
        ),
        matching: find.byType(Scrollable),
      ),
    );
    // The list is longer than the screen: brought into view first.
    await tester.ensureVisible(find.byKey(const Key('more-/customers')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('more-/customers')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/customers');
    expect(
      find.descendant(
        of: find.byType(PageTop),
        matching: find.text('Customers'),
      ),
      findsOneWidget,
    );
    await reveal(tester, find.byType(BackButton));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/more');
  });

  testWidgets('the opened page slides in from the right over More', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    // The app's own theme, which is where the slide is set.
    final router = await pumpApp(tester, auth, theme: AppTheme.light());
    router.go('/more');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('more-/customers')),
      200,
      scrollable: find.descendant(
        of: find.descendant(
          of: find.byType(MoreScreen),
          matching: find.byType(ListView),
        ),
        matching: find.byType(Scrollable),
      ),
    );
    // The list is longer than the screen: brought into view first.
    await tester.ensureVisible(find.byKey(const Key('more-/customers')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('more-/customers')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    // Mid-slide: the new page is part-way in from the right, and More is
    // still there underneath it.
    final page = find.byType(CustomerListScreen);
    final width = tester.getSize(find.byType(Scaffold).first).width;
    final x = tester.getTopLeft(page).dx;
    expect(x, greaterThan(0));
    expect(x, lessThan(width));
    expect(find.byType(MoreScreen), findsOneWidget);

    await tester.pumpAndSettle();
    expect(tester.getTopLeft(page).dx, 0);
  });

  testWidgets('the New repair tour fills the form itself, and keeps nothing', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/service');
    await tester.pumpAndSettle();
    final service = Provider.of<ServiceRepository>(
      tester.element(find.byType(ServiceListScreen)),
      listen: false,
    );
    final before = service.orders.length;

    Future<void> wait() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.pumpAndSettle();
    }

    final context = tester.element(find.byType(ServiceListScreen));
    final chapter = tourChapters(lookupAppLocalizations(const Locale('en')))
        .firstWhere((c) => c.id == 'repair');
    unawaited(runTour(context, chapter));
    await wait();
    expect(find.text('Repairs, by where they are'), findsOneWidget);

    await reveal(tester, find.byKey(const Key('tour-next')));
    await tester.tap(find.byKey(const Key('tour-next')));
    await wait();
    await reveal(tester, find.byKey(const Key('tour-next')));
    await tester.tap(find.byKey(const Key('tour-next')));
    await wait();

    // The tour tapped New repair and typed the number, a letter at a time.
    expect(find.byType(ServiceIntakeForm), findsOneWidget);
    final phone = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('service-customerSearch')),
        matching: find.byType(EditableText),
      ),
    );
    expect(phone.controller.text, '9876500001');
    expect(find.text('Find the customer'), findsOneWidget);

    await reveal(tester, find.byKey(const Key('tour-skip')));
    await tester.tap(find.byKey(const Key('tour-skip')));
    await wait();
    // The form it opened is closed, and nothing was saved.
    expect(find.byType(ServiceIntakeForm), findsNothing);
    expect(find.byKey(const Key('tour-card')), findsNothing);
    expect(service.orders.length, before);
    expect(locationOf(router), '/service');
  });

  group('the scan button in the Home search box', () {
    tearDown(() => debugScanOneBarcode = null);

    testWidgets('opens the camera at once; what it reads is looked up, and '
        'Back is Home', (tester) async {
      debugScanOneBarcode = () async => '354879104523681';
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      await reveal(tester, find.byKey(const Key('home-scan')));
      await tester.tap(find.byKey(const Key('home-scan')));
      await tester.pumpAndSettle();
      expect(locationOf(router), '/scanner');
      // The answer is there without another tap.
      expect(find.text('IMEI 354879104523681'), findsOneWidget);
      await reveal(tester, find.byType(BackButton));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(locationOf(router), '/dashboard');
    });

    testWidgets('camera closed without a code: still on Home', (tester) async {
      var opened = 0;
      debugScanOneBarcode = () async {
        opened++;
        return null;
      };
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      await reveal(tester, find.byKey(const Key('home-scan')));
      await tester.tap(find.byKey(const Key('home-scan')));
      await tester.pumpAndSettle();
      expect(opened, 1);
      expect(locationOf(router), '/dashboard');
    });
  });

  group('a Home tile opens its list on the tab it counts', () {
    String selectedChip(WidgetTester tester) => selectedChipLabel(tester);

    for (final (tile, starts) in [
      // The chips use the short names (Late, Ready).
      (BoardTile.overdue, 'Late'),
      (BoardTile.dueToday, 'Due today'),
      (BoardTile.readyForPickup, 'Ready'),
      (BoardTile.lowStock, 'To order'),
      (BoardTile.pendingBills, 'Drafts'),
    ]) {
      testWidgets('$tile', (tester) async {
        final auth = AuthState();
        await auth.signInLocally(email: 'a@b.c', role: Role.admin);
        final router = await pumpApp(tester, auth);
        router.go(kBoardTileRoutes[tile]!);
        await tester.pumpAndSettle();
        expect(selectedChip(tester), startsWith(starts));
      });
    }

    testWidgets('an unknown tab falls back to the list\'s usual one', (
      tester,
    ) async {
      final auth = AuthState();
      await auth.signInLocally(email: 'a@b.c', role: Role.admin);
      final router = await pumpApp(tester, auth);
      router.go('/service?tab=Nonsense');
      await tester.pumpAndSettle();
      expect(selectedChip(tester), startsWith('Open'));
    });
  });

  testWidgets('the Home search box finds a record on Home and opens it', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    final box = find.byKey(const Key('home-search-field'));
    await reveal(tester, box);
    await tester.tap(box);
    await tester.pumpAndSettle();
    // No other page: the results are under the box, the keyboard still on it.
    expect(locationOf(router), '/dashboard');
    expect(find.byKey(const Key('home-search-results')), findsOneWidget);
    expect(find.byKey(const Key('home-today')), findsNothing);
    expect(tester.testTextInput.isVisible, isTrue);

    // The seeded customer book has Ramesh K on 9876543210.
    await tester.enterText(box, 'ramesh');
    await tester.pumpAndSettle();
    final hit = find.byKey(const Key('hit-customer-c-1'));
    expect(hit, findsOneWidget);
    await reveal(tester, hit);
    await tester.tap(hit);
    await tester.pumpAndSettle();
    expect(locationOf(router), '/customers/c-1');

    // Back: the words and what they found are still there.
    router.pop();
    await tester.pumpAndSettle();
    expect(locationOf(router), '/dashboard');
    expect(hit, findsOneWidget);

    // The phone's Back ends the search, not the app.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-search-results')), findsNothing);
    expect(find.byKey(const Key('home-today')), findsOneWidget);
    expect(tester.widget<TextField>(box).controller!.text, isEmpty);
  });

  testWidgets('the close button in the Home search box brings Home back', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    await pumpApp(tester, auth);
    await reveal(tester, find.byKey(const Key('home-search-field')));
    await tester.tap(find.byKey(const Key('home-search-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-search-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-today')), findsOneWidget);
    expect(find.byKey(const Key('home-search-close')), findsNothing);
  });

  // Flow review 22: Home, Reports and the cash book each say what their
  // number counts.
  testWidgets("Home's and Reports' numbers say what they count", (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    expect(find.byKey(const Key('home-today-counts')), findsOneWidget);
    router.go('/reports');
    await tester.pumpAndSettle();
    // Behind the (?), not on the page (owner, 30 Dec 2026).
    expect(find.byKey(const Key('report-takings-counts')), findsNothing);
    await tester.tap(find.byKey(const Key('report-explain')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('report-takings-counts')), findsOneWidget);
  });

  testWidgets('Search finds pages too: "exp" opens Expenses, "gst" Settings', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/search');
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('global-search')));
    await tester.enterText(find.byKey(const Key('global-search')), 'exp');
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('page-/expenses')));
    await tester.tap(find.byKey(const Key('page-/expenses')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/expenses');
    router.pop();
    await tester.pumpAndSettle();

    await reveal(tester, find.byKey(const Key('global-search')));
    await tester.enterText(find.byKey(const Key('global-search')), 'gst');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('page-/admin/settings/shop')), findsOneWidget);

    // A name is not a page.
    await reveal(tester, find.byKey(const Key('global-search')));
    await tester.enterText(find.byKey(const Key('global-search')), 'ramesh');
    await tester.pumpAndSettle();
    expect(find.textContaining('Pages'), findsNothing);
  });

  testWidgets('staff are not offered pages they cannot open', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.staff);
    final router = await pumpApp(tester, auth);
    router.go('/search');
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('global-search')));
    await tester.enterText(find.byKey(const Key('global-search')), 'report');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('page-/reports')), findsNothing);
    await reveal(tester, find.byKey(const Key('global-search')));
    await tester.enterText(find.byKey(const Key('global-search')), 'gst');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('page-/admin/settings/shop')), findsNothing);
  });

  testWidgets('Search lists the records opened lately, newest first', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final recent = RecentRecords();
    addTearDown(recent.dispose);
    final router = await pumpApp(tester, auth, recent: recent);
    router.go('/customers/c-1');
    await tester.pumpAndSettle();
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    // Lists are not records: not remembered.
    router.go('/service');
    await tester.pumpAndSettle();
    expect(recent.routes, ['/inventory/second-hand/sh-1', '/customers/c-1']);

    router.go('/search');
    await tester.pumpAndSettle();
    final phone = find.byKey(const Key('recent-phone-sh-1'));
    final person = find.byKey(const Key('recent-customer-c-1'));
    expect(phone, findsOneWidget);
    expect(person, findsOneWidget);
    expect(tester.getTopLeft(phone).dy, lessThan(tester.getTopLeft(person).dy));

    // A tap opens it over Search; Back comes back to the list.
    await reveal(tester, person);
    await tester.tap(person);
    await tester.pumpAndSettle();
    expect(locationOf(router), '/customers/c-1');
    expect(recent.routes.first, '/customers/c-1');
    router.pop();
    await tester.pumpAndSettle();
    expect(locationOf(router), '/search');

    await reveal(tester, find.byKey(const Key('recent-clear')));
    await tester.tap(find.byKey(const Key('recent-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('recent-list')), findsNothing);
    expect(recent.routes, isEmpty);
  });

  testWidgets("Home says what was spent today; a tap opens Expenses", (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    final spent = find.byKey(const Key('today-spent'));
    expect(spent, findsOneWidget);
    // The seed has tea (₹60) and parts (₹1,800) today.
    expect(find.text('₹1,860 spent'), findsOneWidget);
    await reveal(tester, spent);
    await tester.tap(spent);
    await tester.pumpAndSettle();
    expect(locationOf(router), '/expenses');
    router.pop();
    await tester.pumpAndSettle();
    expect(locationOf(router), '/dashboard');
  });

  testWidgets("Shop details say why when the shop's record cannot be read", (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/admin/settings/shop');
    await tester.pumpAndSettle();
    // Signed in locally: no shop account, so not a blank page.
    expect(find.text("Could not open the shop's details"), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('Settings > Expense types feeds the Add expense row', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    final settings = Provider.of<SettingsRepository>(
      tester.element(find.byType(Scaffold).first),
      listen: false,
    );
    await settings.addOption(OptionKind.expenseKinds, 'Internet');
    await settings.removeOption(OptionKind.expenseKinds, 'Rent');
    router.go('/expenses');
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('expenses-new')));
    await tester.tap(find.byKey(const Key('expenses-new')));
    await tester.pumpAndSettle();
    final internet = find.byKey(const Key('expense-kind-Internet'));
    await reveal(tester, internet);
    await tester.ensureVisible(internet);
    expect(internet, findsOneWidget);
    expect(find.byKey(const Key('expense-kind-Rent')), findsNothing);
  });

  testWidgets("the owner taps Home's Today card for today's report", (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    // The Daybook button is its own; the rest of the card turns it over.
    await reveal(tester, find.byKey(const Key('home-today-daybook')));
    await tester.tap(find.byKey(const Key('home-today-daybook')));
    await tester.pumpAndSettle();
    expect(locationOf(router), '/reports');
    expect(
      tester.widget<ReportsScreen>(find.byType(ReportsScreen)).initialPeriod,
      ReportPeriod.today,
    );
    router.pop();
    await tester.pumpAndSettle();
    expect(locationOf(router), '/dashboard');
  });

  testWidgets("staff get no Daybook on Home's sales card", (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.staff);
    final router = await pumpApp(tester, auth);
    // The Daybook is the owner's: staff have no Reports to open.
    expect(find.byKey(const Key('home-today-daybook')), findsNothing);
    expect(locationOf(router), '/dashboard');
  });

  testWidgets("a customer's repair opens over their page; Back returns", (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth, size: const Size(400, 3200));
    router.go('/customers/c-1');
    await tester.pumpAndSettle();
    final row = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key as ValueKey<String>).value.startsWith('history-'),
    );
    await reveal(tester, row.first);
    await tester.tap(row.first);
    await tester.pumpAndSettle();
    expect(locationOf(router), isNot('/customers/c-1'));
    router.pop();
    await tester.pumpAndSettle();
    expect(locationOf(router), '/customers/c-1');
  });

  testWidgets("the ID taken when a person sold a phone is on THEIR page "
      'too, not only on the phone', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth, size: const Size(400, 3200));
    router.go('/customers/c-1');
    await tester.pumpAndSettle();
    // Folded to a line (layout B): open it first.
    expect(find.byKey(const Key('customer-id-on-file')), findsNothing);
    await tester.tap(find.byKey(const Key('fold-id-on-file')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('customer-id-on-file')), findsOneWidget);
    expect(find.text('ID proof on file'), findsOneWidget);
    expect(find.byKey(const Key('customer-idcard-strip')), findsOneWidget);
  });

  testWidgets("a phone's page shows the declaration: ticks, ID photos, "
      'and the signature itself', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth, size: const Size(400, 3200));
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    // The declaration is folded to a line (layout B): open it first.
    await tester.tap(find.byKey(const Key('fold-declaration')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('declaration-card')), findsOneWidget);
    expect(find.byKey(const Key('idcard-photo-strip')), findsOneWidget);
    final repo = Provider.of<SecondHandRepository>(
      tester.element(find.byKey(const Key('declaration-card'))),
      listen: false,
    );
    final device = repo.devices.firstWhere((d) => d.id == 'sh-1');
    // Unsigned: said so, in words.
    await repo.save(
      device.copyWith(sellerSignature: '', sellerIdVerified: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('Not signed'), findsOneWidget);
    expect(find.text('ID not checked'), findsOneWidget);
    // Signed: the picture is on the page.
    const png =
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/x8AAwMCAO+ip1sAAAAASUVORK5CYII=';
    await repo.save(
      device.copyWith(
        sellerSignature: png,
        sellerIdVerified: true,
        agreementAcceptedAt: DateTime(2026, 11, 20),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('declaration-signature')),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    expect(find.text('Not signed'), findsNothing);
    expect(find.text('Government photo ID checked'), findsOneWidget);
  });

  testWidgets('a phone on the bench shows its repair job, the job shows the '
      'phone: the way back is two visible buttons', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth, size: const Size(400, 3200));
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bench-card')), findsNothing);
    await tapMoreRow(tester, 'phone-more', 'tile-repair');
    await tester.tap(
      find
          .byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith(
                  'option-stock-complaint-',
                ),
          )
          .first,
    );
    await reveal(tester, find.byKey(const Key('stock-send')));
    await tester.tap(find.byKey(const Key('stock-send')));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.byKey(const Key('phone-actions'))))
        .clearSnackBars();
    await tester.pumpAndSettle();

    // The phone says where its job is, with one button to it.
    expect(find.byKey(const Key('bench-card')), findsOneWidget);
    expect(find.text('On the bench in Repairs'), findsOneWidget);
    await reveal(tester, find.byKey(const Key('open-repair-job')));
    await tester.ensureVisible(find.byKey(const Key('open-repair-job')));
    await reveal(tester, find.byKey(const Key('open-repair-job')));
    await tester.tap(find.byKey(const Key('open-repair-job')));
    await tester.pumpAndSettle();
    // The job says it is the shop's own phone, with one button back.
    expect(find.byKey(const Key('stock-phone-card')), findsOneWidget);
    await reveal(tester, find.byKey(const Key('open-stock-phone-card')));
    await tester.ensureVisible(find.byKey(const Key('open-stock-phone-card')));
    await reveal(tester, find.byKey(const Key('open-stock-phone-card')));
    await tester.tap(find.byKey(const Key('open-stock-phone-card')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('phone-actions')), findsOneWidget);
    expect(find.byKey(const Key('bench-card')), findsOneWidget);
  });

  testWidgets('send to repair: the find box narrows the long issue list, and '
      'a pick clears it', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth, size: const Size(400, 3200));
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    final service = Provider.of<ServiceRepository>(
      tester.element(find.byKey(const Key('phone-actions'))),
      listen: false,
    );
    await tapMoreRow(tester, 'phone-more', 'tile-repair');
    const prefix = 'option-stock-complaint-';
    final issueChips = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith(prefix),
    );
    List<String> shown() => [
      for (final e in issueChips.evaluate())
        (e.widget.key! as ValueKey<String>).value.substring(prefix.length),
    ];
    final all = shown();
    expect(all.length, greaterThan(1));
    final target = all.last;

    await tester.enterText(
      find.byKey(const Key('stock-complaint-find')),
      target,
    );
    await tester.pumpAndSettle();
    expect(shown(), contains(target));
    expect(shown().length, lessThan(all.length));

    await tester.tap(find.byKey(Key('$prefix$target')));
    await tester.pumpAndSettle();
    // Picked: the box is empty again and the whole row is back.
    final box = tester.widget<TextField>(
      find.byKey(const Key('stock-complaint-find')),
    );
    expect(box.controller!.text, isEmpty);
    expect(shown().length, all.length);

    await reveal(tester, find.byKey(const Key('stock-send')));
    await tester.tap(find.byKey(const Key('stock-send')));
    await tester.pumpAndSettle();
    final job = service.orders.singleWhere((o) => o.stockDeviceId == 'sh-1');
    expect(job.complaints, [target]);
  });

  testWidgets('a phone the old switch marked as being repaired, with no job, '
      'offers to make the job', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth, size: const Size(400, 3200));
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    final repo = Provider.of<SecondHandRepository>(
      tester.element(find.byKey(const Key('phone-actions'))),
      listen: false,
    );
    await repo.setRepairing('sh-1', repairing: true);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bench-card')), findsOneWidget);
    expect(
      find.text('Marked as being repaired, but there is no repair job for it.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('open-repair-job')), findsNothing);
    await reveal(tester, find.byKey(const Key('make-repair-job')));
    await tester.ensureVisible(find.byKey(const Key('make-repair-job')));
    await reveal(tester, find.byKey(const Key('make-repair-job')));
    await tester.tap(find.byKey(const Key('make-repair-job')));
    await tester.pumpAndSettle();
    // The same step as everywhere: what is wrong, who, by when.
    expect(find.byKey(const Key('stock-send')), findsOneWidget);
  });

  testWidgets('repair done on a bought phone: the cost goes on it and the '
      'price moves up with it', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth, size: const Size(400, 3200));
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    final repo = Provider.of<SecondHandRepository>(
      tester.element(find.byKey(const Key('phone-actions'))),
      listen: false,
    );
    final before = repo.devices.firstWhere((d) => d.id == 'sh-1');
    final service = Provider.of<ServiceRepository>(
      tester.element(find.byKey(const Key('phone-actions'))),
      listen: false,
    );
    // Real buttons with names that fit: no 'Send to the b...'.
    await tapMoreRow(tester, 'phone-more', 'tile-repair');
    // Taps only: a fault from the shop's list, then send.
    await reveal(tester, find.byKey(const Key('stock-send')));
    await tester.tap(find.byKey(const Key('stock-send')));
    await tester.pumpAndSettle();
    expect(find.text('Pick at least one fault'), findsOneWidget);
    await tester.tap(
      find
          .byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith(
                  'option-stock-complaint-',
                ),
          )
          .first,
    );
    await reveal(tester, find.byKey(const Key('stock-send')));
    await tester.tap(find.byKey(const Key('stock-send')));
    await tester.pumpAndSettle();
    expect(
      repo.devices.firstWhere((d) => d.id == 'sh-1').isBeingRepaired,
      isTrue,
    );
    // A job in Repairs, for the shop's own phone: no customer, no charge.
    final job = service.orders.singleWhere((o) => o.stockDeviceId == 'sh-1');
    expect(job.isShopStock, isTrue);
    expect(job.customerName, 'Shop stock');
    expect(job.complaints, isNotEmpty);

    // The "sent to repair" message floats over the bar until it goes.
    ScaffoldMessenger.of(tester.element(find.byKey(const Key('phone-actions'))))
        .clearSnackBars();
    await tester.pumpAndSettle();
    // Not done before its checklist is ticked.
    await reveal(tester, find.byKey(const Key('phone-repair-done')));
    await tester.tap(find.byKey(const Key('phone-repair-done')));
    await tester.pumpAndSettle();
    expect(find.text('Tick the checklist on its repair first'), findsOneWidget);
    expect(find.byKey(const Key('repair-done-what')), findsNothing);
    for (final e in checklistEntries(service.checklistItems)) {
      await service.setCheck(job.id, e.key, ticked: true);
    }
    // What the job used went into this phone: ₹50 of material and ₹300 to
    // an outside technician.
    await service.setCosts(job.id, rawMaterial: 50, outsideLabour: 300);
    ScaffoldMessenger.of(tester.element(find.byKey(const Key('phone-actions'))))
        .clearSnackBars();
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('phone-repair-done')));
    await tester.tap(find.byKey(const Key('phone-repair-done')));
    await tester.pumpAndSettle();
    // The job's cost is on the sheet, and goes on the phone with it.
    expect(find.byKey(const Key('repair-done-from-job')), findsOneWidget);
    // What was done is not asked again: the faults its job was made for are
    // already picked (still from the shop's list, and can be changed).
    expect(
      tester
          .widget<IssuePicker>(find.byKey(const Key('repair-done-what')))
          .picked,
      job.complaints,
    );
    await reveal(tester, find.byKey(const Key('repair-done-cost')));
    await tester.enterText(find.byKey(const Key('repair-done-cost')), '1000');
    await tester.pumpAndSettle();
    // The price follows: old price + the repair (the job's ₹350 and the
    // ₹1,000 typed), so the profit stays.
    final price = tester.widget<TextField>(
      find.byKey(const Key('repair-done-price')),
    );
    expect(price.controller!.text, '${before.askingPrice + 1350}');
    expect(
      find.text(
        'Profit at this price: ${rupees(before.costing.expectedProfit)}',
      ),
      findsOneWidget,
    );
    await reveal(tester, find.byKey(const Key('repair-done-save')));
    await tester.tap(find.byKey(const Key('repair-done-save')));
    await tester.pumpAndSettle();
    final after = repo.devices.firstWhere((d) => d.id == 'sh-1');
    expect(after.isBeingRepaired, isFalse);
    expect(after.askingPrice, before.askingPrice + 1350);
    expect(after.costing.repairTotal, before.costing.repairTotal + 1350);
    expect(after.repairs.last.description, job.complaints.join(', '));
    final fromJob = after.repairs[after.repairs.length - 2];
    expect(fromJob.amount, 350);
    expect(fromJob.job, job.id);
    // Its job is closed with it, and earns nothing in Reports.
    final closed = service.byId(job.id)!;
    expect(closed.closed, isTrue);
    expect(closed.finalPrice, isNull);
  });

  testWidgets("a phone's page offers 'buy another from this seller'", (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    final add = find.byKey(const Key('batch-add'));
    await tester.scrollUntilVisible(
      add,
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    // All of it above the floating menu, not just its top edge.
    await reveal(tester, add);
    await tester.ensureVisible(add);
    await tester.pumpAndSettle();
    await reveal(tester, add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('purchase-batch-banner')), findsOneWidget);
  });

  testWidgets('Reports show money out and the cash left in the drawer', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/reports');
    await tester.pumpAndSettle();
    await openReportTab(tester, 'money');
    final card = find.byKey(const Key('report-money-out'));
    await tester.scrollUntilVisible(
      card,
      300,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    // This month includes today's seeded tea (₹60, cash) and parts (UPI).
    expect(
      find.descendant(of: card, matching: find.text('Tea & food')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Parts')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('report-cash-left')), findsOneWidget);
  });

  testWidgets('Reports show every rupee in and out, and what is not settled', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/reports');
    await tester.pumpAndSettle();
    await openReportTab(tester, 'money');
    final book = find.byKey(const Key('report-cash-book'));
    expect(book, findsOneWidget);
    // The three figures and the sum behind them.
    expect(find.byKey(const Key('cashbook-in')), findsOneWidget);
    expect(find.byKey(const Key('cashbook-out')), findsOneWidget);
    expect(find.byKey(const Key('cashbook-net')), findsOneWidget);
    // What it counts, so it is not taken for the bills made (flow review 22).
    expect(find.byKey(const Key('cashbook-counts')), findsOneWidget);
    // The drawer is the Cash row.
    await tester.scrollUntilVisible(
      find.byKey(const Key('cashbook-method-Cash')),
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    expect(find.byKey(const Key('cashbook-method-Cash')), findsOneWidget);
    final settled = find.byKey(const Key('report-not-settled'));
    await openReportTab(tester, 'owed');
    expect(settled, findsOneWidget);
  });

  testWidgets('Export: saved on this phone, or sent; a failure is said', (
    tester,
  ) async {
    final saved = <(String, Uint8List, String)>[];
    final sent = <String>[];
    var saveAnswer = true;
    saveFileOnPhone = (name, bytes, mime) async {
      saved.add((name, bytes, mime));
      return saveAnswer;
    };
    sendFileToApp = (name, bytes, mime) async => sent.add(name);
    addTearDown(() {
      saveFileOnPhone = (_, _, _) async => false;
      sendFileToApp = (_, _, _) async {};
    });
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/reports');
    await tester.pumpAndSettle();

    Future<void> export(String what, String how) async {
      await tester.tap(find.byKey(const Key('export-csv')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('export-$what')));
      await tester.pumpAndSettle();
      expect(find.text('Save or send?'), findsOneWidget);
      await tester.tap(find.byKey(Key('export-$how')));
      await tester.pumpAndSettle();
    }

    await export('bills', 'save');
    expect(saved.single.$1, startsWith('bills-'));
    expect(saved.single.$1, endsWith('.csv'));
    expect(saved.single.$3, 'text/csv');
    // The mark that makes Excel read ₹ and Tamil, then the header row.
    expect(saved.single.$2.take(3), [0xEF, 0xBB, 0xBF]);
    expect(find.text('Saved: ${saved.single.$1}'), findsOneWidget);

    // Backing out of the folder picker is not "saved".
    saveAnswer = false;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await export('stock', 'save');
    expect(saved.length, 2);
    expect(find.textContaining('Saved:'), findsNothing);

    await export('repairs', 'send');
    expect(sent.single, startsWith('repairs-'));

    sendFileToApp = (_, _, _) async =>
        throw StateError('No app on this phone can take this file.');
    await export('expenses', 'send');
    expect(find.textContaining('Could not export'), findsOneWidget);
  });

  testWidgets("Sell on a handset's page opens a bill with it already on it", (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    final sell = find.byKey(const Key('sell-make-bill'));
    await reveal(tester, sell);
    await tester.ensureVisible(sell);
    await reveal(tester, sell);
    await tester.tap(sell);
    await tester.pumpAndSettle();
    expect(find.byType(SaleForm), findsOneWidget);
    expect(find.textContaining('Galaxy A54'), findsWidgets);
  });

  testWidgets('a phone in stock: one big button, and the other way out '
      '(sold without a bill) is in More', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sell-make-bill')), findsOneWidget);
    expect(find.byKey(const Key('sold-without-bill')), findsNothing);
    await openMore(tester, 'phone-more');
    expect(find.byKey(const Key('sold-without-bill')), findsOneWidget);
  });

  // Owner, 2026-12-21: a phone with no selling price says so on its page.
  // An admin's big button sets the price (the Buy form, on Money); staff
  // are told it waits. "Make a bill" comes back once it has a price.
  Future<SecondHandRepository> waitingPhone(WidgetTester tester) async {
    final repo = Provider.of<SecondHandRepository>(
      tester.element(find.byType(Scaffold).first),
      listen: false,
    );
    final d = repo.devices.firstWhere((d) => d.id == 'sh-1');
    await repo.save(d.copyWith(askingPrice: 0));
    await tester.pumpAndSettle();
    return repo;
  }

  testWidgets('a phone waiting for its price: admin sets it from its page', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    final repo = await waitingPhone(tester);
    expect(find.text('Needs price'), findsOneWidget);
    expect(find.text('No price yet'), findsOneWidget);
    expect(find.text('In stock'), findsNothing);
    expect(find.byKey(const Key('sell-make-bill')), findsNothing);
    final set = find.byKey(const Key('phone-set-price'));
    await reveal(tester, set);
    await tester.tap(set);
    await tester.pumpAndSettle();
    expect(find.byType(PurchaseForm), findsOneWidget);
    expect(find.textContaining('Step 4 of 6'), findsOneWidget);
    expect(find.text('Selling price'), findsWidgets);

    // With a price it is a phone for sale again.
    Navigator.of(tester.element(find.byType(PurchaseForm))).pop();
    await tester.pumpAndSettle();
    final d = repo.devices.firstWhere((d) => d.id == 'sh-1');
    await repo.save(d.copyWith(askingPrice: 9000));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sell-make-bill')), findsOneWidget);
    expect(find.text('Needs price'), findsNothing);
  });

  testWidgets('a phone waiting for its price: staff are told it waits', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.staff);
    final router = await pumpApp(tester, auth);
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    await waitingPhone(tester);
    expect(find.byKey(const Key('sell-make-bill')), findsNothing);
    expect(find.byKey(const Key('phone-set-price')), findsNothing);
    final waits = find.byKey(const Key('phone-waits-for-price'));
    await reveal(tester, waits);
    await tester.tap(waits);
    await tester.pump();
    expect(find.textContaining('no selling price yet'), findsOneWidget);
    expect(find.byType(PurchaseForm), findsNothing);
  });

  testWidgets('sold without a bill: how it was paid is kept, and Reports '
      'count it as money in', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    await openMore(tester, 'phone-more');
    await tester.tap(find.byKey(const Key('sold-without-bill')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('sold-price')), '9500');
    await tester.tap(find.byKey(const Key('sold-how-UPI')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Mark sold'));
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(Scaffold).first);
    final phone = context.read<SecondHandRepository>().byId('sh-1')!;
    expect(phone.isSold, isTrue);
    expect(phone.soldPrice, 9500);
    expect(phone.soldMethod, 'UPI');
    final book = buildCashBook(
      range: DateRange.day(DateTime.now()),
      sales: const [],
      orders: const [],
      stock: [phone],
    );
    expect(book.inOf(CashSource.phoneSold), 9500);
    expect(book.flowOf('UPI').moneyIn, 9500);
  });

  // R-114: "Sold elsewhere" tapped by mistake can be undone, by the same
  // people, from More; a phone sold on a bill comes back only by cancelling
  // that bill.
  testWidgets('sold elsewhere can be put back on the shelf, asked first; '
      'a phone sold on a bill cannot', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    await openMore(tester, 'phone-more');
    expect(find.byKey(const Key('sold-elsewhere-undo')), findsNothing);
    await tester.tap(find.byKey(const Key('sold-without-bill')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('sold-price')), '9500');
    await tester.tap(find.byKey(const Key('sold-how-UPI')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Mark sold'));
    await tester.pumpAndSettle();
    final repo = tester
        .element(find.byType(Scaffold).first)
        .read<SecondHandRepository>();
    expect(repo.byId('sh-1')!.soldWithoutBill, isTrue);
    void noMessages() => ScaffoldMessenger.of(
      tester.element(find.byKey(const Key('phone-actions'))),
    ).clearSnackBars();
    noMessages();
    await tester.pumpAndSettle();

    await tapMoreRow(tester, 'phone-more', 'sold-elsewhere-undo');
    await tester.tap(find.byKey(const Key('sold-elsewhere-undo-yes')));
    await tester.pumpAndSettle();
    final back = repo.byId('sh-1')!;
    expect(back.isSold, isFalse);
    expect(back.soldPrice, isNull);
    expect(back.soldMethod, isEmpty);

    // Sold on a bill: not offered.
    await repo.markSold('sh-1', soldPrice: 9000, saleId: 'sale-1');
    noMessages();
    await tester.pumpAndSettle();
    await openMore(tester, 'phone-more');
    expect(find.byKey(const Key('sold-elsewhere-undo')), findsNothing);
  });

  // Flow review 19: "Sold elsewhere" is a second way to sell, so it keeps
  // the bill's checks and is the owner's.
  testWidgets('sold without a bill is not offered to staff', (tester) async {
    final staff = AuthState();
    await staff.signInLocally(email: 's@b.c', role: Role.staff);
    final router = await pumpApp(tester, staff);
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    await openMore(tester, 'phone-more');
    expect(find.byKey(const Key('sold-without-bill')), findsNothing);
  });

  testWidgets('sold without a bill: not offered on the bench or with no '
      'selling price', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/inventory/second-hand/sh-1');
    await tester.pumpAndSettle();
    final repo = await waitingPhone(tester);
    await openMore(tester, 'phone-more');
    expect(find.byKey(const Key('sold-without-bill')), findsNothing);
    Navigator.of(tester.element(find.byKey(const Key('tile-edit')))).pop();
    await tester.pumpAndSettle();

    final d = repo.devices.firstWhere((d) => d.id == 'sh-1');
    await repo.save(d.copyWith(askingPrice: 9000));
    await repo.setRepairing('sh-1', repairing: true);
    await tester.pumpAndSettle();
    await openMore(tester, 'phone-more');
    expect(find.byKey(const Key('sold-without-bill')), findsNothing);
  });

  // Flow review 20: what the seller is still owed, and paying it, are the
  // owner's, like the Owed to sellers page.
  testWidgets("staff do not see or pay what is owed to a phone's seller", (
    tester,
  ) async {
    Future<void> openOwed(AuthState auth) async {
      final router = await pumpApp(tester, auth);
      router.go('/inventory/second-hand/sh-1');
      await tester.pumpAndSettle();
      final repo = Provider.of<SecondHandRepository>(
        tester.element(find.byType(Scaffold).first),
        listen: false,
      );
      final d = repo.devices.firstWhere((d) => d.id == 'sh-1');
      await repo.save(
        d.copyWith(
          sellerPayments: [
            SellerPayment(
              amount: d.purchasePrice - 2000,
              method: 'Cash',
              at: DateTime.now(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    final staff = AuthState();
    await staff.signInLocally(email: 's@b.c', role: Role.staff);
    await openOwed(staff);
    expect(find.byKey(const Key('owed-to-seller')), findsNothing);
    await openMore(tester, 'phone-more');
    expect(find.byKey(const Key('pay-seller')), findsNothing);

    final owner = AuthState();
    await owner.signInLocally(email: 'a@b.c', role: Role.admin);
    await openOwed(owner);
    expect(find.byKey(const Key('owed-to-seller')), findsOneWidget);
    await openMore(tester, 'phone-more');
    expect(find.byKey(const Key('pay-seller')), findsOneWidget);
  });

  testWidgets('a part used on a repair leaves stock and lands on the job', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    final context = tester.element(find.byType(Scaffold).first);
    final products = Provider.of<ProductRepository>(context, listen: false);
    final service = Provider.of<ServiceRepository>(context, listen: false);
    final before = products.byId('p-2')!.stockCount;

    router.go('/service/so-1');
    await tester.pumpAndSettle();
    // "Use a part from stock" is in the repair's More sheet.
    await reveal(tester, find.byKey(const Key('repair-more')));
    await tester.tap(find.byKey(const Key('repair-more')));
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('use-part')));
    await tester.tap(find.byKey(const Key('use-part')));
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('part-p-2')));
    await tester.tap(find.byKey(const Key('part-p-2')));
    await tester.pumpAndSettle();

    expect(products.byId('p-2')!.stockCount, before - 1);
    final job = service.byId('so-1')!;
    expect(job.partsUsed.single.productId, 'p-2');
    expect(job.partsUsed.single.unitCost, 420);
    expect(job.costs, greaterThanOrEqualTo(420));

    // A wrong tap is one tap to put right.
    await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
    await tester.pumpAndSettle();
    expect(products.byId('p-2')!.stockCount, before);
    expect(service.byId('so-1')!.partsUsed, isEmpty);
  });

  testWidgets('an enquiry becomes a repair, and is marked Won with its job', (
    tester,
  ) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    final ctx = tester.element(find.byType(Scaffold).first);
    final enquiries = Provider.of<EnquiryRepository>(ctx, listen: false);
    final service = Provider.of<ServiceRepository>(ctx, listen: false);
    final before = service.orders.length;

    // A phone that is not working: a repair (FM #46 — a second-hand
    // enquiry offers a bill instead, checked below).
    router.go('/enquiries/enq-2');
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('enquiry-start-repair')));
    await tester.tap(find.byKey(const Key('enquiry-start-repair')));
    await tester.pumpAndSettle();
    expect(find.byType(ServiceIntakeForm), findsOneWidget);
    // Carried over from the enquiry.
    expect(find.text('9123456780'), findsWidgets);

    final findBox = find.byKey(const Key('service-complaintFind'));
    await reveal(tester, findBox);
    await tester.scrollUntilVisible(
      findBox,
      300,
      scrollable: find
          .descendant(
            of: find.byType(ServiceIntakeForm),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await reveal(tester, findBox);
    await tester.enterText(findBox, 'Not charging');
    await tester.pumpAndSettle();
    final complaint = find.widgetWithText(FilterChip, 'Not charging');
    // Selected through the chip itself: on a 900-pixel test screen the
    // chip can sit under the sheet's button bar.
    tester.widget<FilterChip>(complaint).onSelected!(true);
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('service-estimatedPrice')));
    await tester.enterText(
      find.byKey(const Key('service-estimatedPrice')),
      '1500',
    );
    await tester.pumpAndSettle();
    await noImei(tester);
    await reveal(tester, find.widgetWithText(FilledButton, 'Save'));
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(service.orders.length, before + 1);
    final won = enquiries.byId('enq-2')!;
    expect(won.status, 'Won');
    expect(won.outcomeRef, isNotEmpty);

    // Someone asking for a second-hand phone is offered a bill, not a repair.
    router.go('/enquiries/enq-1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('enquiry-make-bill')), findsOneWidget);
    expect(find.byKey(const Key('enquiry-start-repair')), findsNothing);
  });

  testWidgets('an enquiry\'s repair kept as a draft and finished later from '
      'Repairs still marks it Won', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    final ctx = tester.element(find.byType(Scaffold).first);
    final enquiries = Provider.of<EnquiryRepository>(ctx, listen: false);
    Future<void> tap(String key) async {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    router.go('/enquiries/enq-2');
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('enquiry-start-repair')));
    await tap('enquiry-start-repair');
    await tap('intake-noDisplay');
    await tap('form-close');
    await tap('leave-confirm');
    expect(enquiries.byId('enq-2')!.status, isNot('Won'));

    router.go('/service');
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tap('repair-drafts');
    await tap('repair-draft-0');
    await tap('step-2');
    await tester.enterText(
      find.byKey(const Key('service-estimatedPrice')),
      '1500',
    );
    await tester.pumpAndSettle();
    await tap('service-save');
    expect(enquiries.byId('enq-2')!.status, 'Won');
    expect(enquiries.byId('enq-2')!.outcomeRef, isNotEmpty);
  });

  testWidgets('a home-screen widget button opens its form', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final router = await pumpApp(tester, auth);
    router.go('/sales?new=bill');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('New sale'), findsWidgets);
    expect(find.byKey(const Key('sale-customerSearch')), findsOneWidget);
    // The address is cleaned, so Back to the list does not reopen it.
    expect(router.routeInformationProvider.value.uri.query, isEmpty);
  });
}

/// Opens the + in the middle of the dock, where Home's four "New …" jobs
/// live since the 2026-12-07 redesign.
Future<void> openActions(WidgetTester tester) async {
  await reveal(tester, find.byKey(const Key('home-actions')));
  await tester.tap(find.byKey(const Key('home-actions')));
  await tester.pumpAndSettle();
}
