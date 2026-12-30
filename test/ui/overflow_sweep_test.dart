// Every main page, in Tamil and Hindi, on a 360-wide phone: nothing may
// overflow (text cut off, report 2 #16/#17). Detail pages use the seeded
// records of the in-memory stores.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/app/router.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/enquiry_repository.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/data/supplier_repository.dart';
import 'package:fm_shop/data/label_repository.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/rating_repository.dart';
import 'package:fm_shop/data/recent_records.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/task_repository.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/devices/tac_registry.dart';
import 'package:fm_shop/domain/labels/label_target.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/settings/settings_screen.dart'
    show SettingsGroup, SettingsPage;

typedef Stores = ({
  InMemorySecondHandStore stock,
  InMemoryCustomerStore customers,
  InMemoryServiceStore service,
  InMemoryProductStore products,
  InMemoryEnquiryStore enquiries,
  InMemorySalesStore sales,
});

Future<(GoRouter, Stores)> _pump(
  WidgetTester tester,
  String lang, {
  Role role = Role.admin,
}) async {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'owner@shop.com', role: role);
  final router = buildRouter(auth);
  final settings = InMemorySettingsStore();
  final stock = InMemorySecondHandStore();
  final customers = InMemoryCustomerStore();
  final service = InMemoryServiceStore(settings: settings);
  final products = InMemoryProductStore();
  final enquiries = InMemoryEnquiryStore();
  final tasks = InMemoryTaskStore();
  final sales = InMemorySalesStore(
    stock: stock,
    products: products,
    customers: customers,
  );
  final labels = InMemoryLabelStore(
    targets: {
      LabelTargetKind.secondHand: LabelTargetBinding(
        snapshot: stock.labelSnapshot,
        attach: (id, number) => stock.attachLabel(id, number),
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
  final ratings = InMemoryRatingStore();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        ChangeNotifierProvider<SecondHandRepository>.value(value: stock),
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
        ChangeNotifierProvider<RecentRecords>.value(value: RecentRecords()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: Locale(lang),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  return (
    router,
    (
      stock: stock,
      customers: customers,
      service: service,
      products: products,
      enquiries: enquiries,
      sales: sales,
    ),
  );
}

void main() {
  for (final (lang, role) in [
    ('ta', Role.admin),
    ('hi', Role.admin),
    ('en', Role.admin),
    ('ta', Role.staff),
  ]) {
    testWidgets('no page overflows in $lang (${role.name}) at 360 wide', (
      tester,
    ) async {
      final problems = <String>[];
      final old = FlutterError.onError;
      // Every layout error on the way is collected, then reported at once.
      FlutterError.onError = (d) {
        final text = d.exceptionAsString().split('\n').first;
        final at = RegExp(r'lib/[\w/]+\.dart:\d+')
            .firstMatch(d.toString())
            ?.group(0);
        final line = '${_where.last}: $text ${at ?? ''}';
        if (!problems.contains(line)) {
          problems.add(line);
          if (at == null) {
            // ignore: avoid_print
            print(
              'DETAIL ${d.toString().split('\n').where((l) => l.contains('Row') || l.contains('Column') || l.contains('creator') || l.contains('dart:')).take(6).join(' | ')}',
            );
          }
        }
      };

      final (router, s) = await _pump(tester, lang, role: role);
      final routes = [
        '/dashboard',
        '/service',
        '/sales',
        '/inventory/second-hand',
        '/customers',
        '/products',
        '/enquiries',
        '/more',
        '/reports',
        '/expenses',
        '/suppliers',
        '/tasks',
        '/admin/staff',
        '/admin/settings',
        '/admin/labels',
        '/due-payments',
        '/attendance',
        '/search',
        '/admin/ratings',
        for (final g in SettingsGroup.values) '/admin/settings/group/${g.name}',
        for (final page in SettingsPage.values) '/admin/settings/${page.name}',
        for (final o in s.service.orders.take(4)) '/service/${o.id}',
        for (final x in s.sales.sales.take(4)) '/sales/${x.id}',
        for (final d in s.stock.devices.take(4))
          '/inventory/second-hand/${d.id}',
        for (final c in s.customers.customers.take(3)) '/customers/${c.id}',
        for (final p in s.products.products.take(3)) '/products/${p.id}',
        for (final e in s.enquiries.enquiries.take(3)) '/enquiries/${e.id}',
      ];
      for (final r in routes) {
        _where.add(r);
        router.go(r);
        // Fixed frames, not "settled": some pages animate for ever (the
        // cycling loading words).
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
      }
      // The forms Home opens, each as it first appears.
      for (final k in [
        'home-new-sale',
        'home-new-repair',
        'home-buy-phone',
        'home-enquiry',
      ]) {
        _where.add('form $k');
        router.go('/dashboard');
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        // The four jobs live in the + in the dock: open it first.
        await tester.tap(find.byKey(const Key('home-actions')));
        for (var i = 0; i < 3; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        final f = find.byKey(Key(k));
        if (f.evaluate().isEmpty) continue;
        await tester.tap(f);
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        final close = find.byKey(const Key('form-close'));
        if (close.evaluate().isNotEmpty) {
          await tester.tap(close.first);
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
        }
      }
      FlutterError.onError = old;
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }

  // A folded section's title sits beside its summary, and the open section
  // holds more: both are checked, every section opened in turn.
  for (final lang in ['ta', 'hi']) {
    testWidgets('details pages with every section opened, $lang, 360 wide', (
      tester,
    ) async {
      final problems = <String>[];
      final old = FlutterError.onError;
      FlutterError.onError = (d) {
        final text = d.exceptionAsString().split('\n').first;
        final at = RegExp(r'lib/[\w/]+\.dart:\d+')
            .firstMatch(d.toString())
            ?.group(0);
        final line = '${_where.last}: $text ${at ?? ''}';
        if (!problems.contains(line)) problems.add(line);
      };
      var opened = 0;
      try {
        final (router, s) = await _pump(tester, lang);
        final routes = [
          for (final o in s.service.orders.take(4)) '/service/${o.id}',
          for (final x in s.sales.sales.take(4)) '/sales/${x.id}',
          for (final d in s.stock.devices.take(4))
            '/inventory/second-hand/${d.id}',
          for (final c in s.customers.customers.take(4)) '/customers/${c.id}',
          for (final p in s.products.products.take(4)) '/products/${p.id}',
          for (final e in s.enquiries.enquiries.take(4)) '/enquiries/${e.id}',
        ];
        for (final r in routes) {
          _where.add(r);
          router.go(r);
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
          final done = <String>{};
          // Down the page a screen at a time, opening each section met.
          for (var step = 0; step < 12; step++) {
            final names = [
              for (final el in find.byWidgetPredicate(_isFold).evaluate())
                (el.widget.key! as ValueKey<String>).value,
            ];
            for (final name in names) {
              if (!done.add(name)) continue;
              final f = find.byKey(Key(name)).hitTestable();
              if (f.evaluate().isEmpty) {
                done.remove(name);
                continue;
              }
              _where.add('$r $name');
              await tester.tap(f.first, warnIfMissed: false);
              for (var i = 0; i < 4; i++) {
                await tester.pump(const Duration(milliseconds: 200));
              }
              opened++;
            }
            final scroll = find.byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            );
            if (scroll.evaluate().isEmpty) break;
            await tester.drag(
              scroll.last,
              const Offset(0, -300),
              warnIfMissed: false,
            );
            for (var i = 0; i < 3; i++) {
              await tester.pump(const Duration(milliseconds: 200));
            }
          }
        }
      } finally {
        FlutterError.onError = old;
      }
      // The pages do have sections: a sweep that opened none tested nothing.
      expect(opened, greaterThan(10));
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }

  // The sweep above sees each form's first step only; the rest are reached
  // by the step buttons (`step-0`, `step-1`, ...), and each is scrolled down.
  for (final lang in ['ta', 'hi']) {
    testWidgets('every step of the Home forms, $lang, 360 wide', (
      tester,
    ) async {
      final problems = <String>[];
      final old = FlutterError.onError;
      FlutterError.onError = (d) {
        final text = d.exceptionAsString().split('\n').first;
        final at = RegExp(r'lib/[\w/]+\.dart:\d+')
            .firstMatch(d.toString())
            ?.group(0);
        final line = '${_where.last}: $text ${at ?? ''}';
        if (!problems.contains(line)) problems.add(line);
      };
      var steps = 0;
      try {
        final (router, _) = await _pump(tester, lang);
        for (final k in [
          'home-new-sale',
          'home-new-repair',
          'home-buy-phone',
          'home-enquiry',
        ]) {
          _where.add('form $k');
          router.go('/dashboard');
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
          await tester.tap(find.byKey(const Key('home-actions')));
          for (var i = 0; i < 3; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
          final f = find.byKey(Key(k));
          if (f.evaluate().isEmpty) continue;
          await tester.tap(f);
          for (var i = 0; i < 6; i++) {
            await tester.pump(const Duration(milliseconds: 300));
          }
          for (var step = 0; step < 6; step++) {
            final b = find.byKey(Key('step-$step')).hitTestable();
            if (b.evaluate().isEmpty) continue;
            _where.add('form $k step $step');
            await tester.tap(b.first, warnIfMissed: false);
            for (var i = 0; i < 5; i++) {
              await tester.pump(const Duration(milliseconds: 300));
            }
            steps++;
            for (var down = 0; down < 6; down++) {
              final scroll = find.byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
              );
              if (scroll.evaluate().isEmpty) break;
              await tester.drag(
                scroll.last,
                const Offset(0, -300),
                warnIfMissed: false,
              );
              for (var i = 0; i < 2; i++) {
                await tester.pump(const Duration(milliseconds: 200));
              }
            }
          }
          final close = find.byKey(const Key('form-close'));
          if (close.evaluate().isNotEmpty) {
            await tester.tap(close.first, warnIfMissed: false);
            for (var i = 0; i < 4; i++) {
              await tester.pump(const Duration(milliseconds: 300));
            }
          }
        }
      } finally {
        FlutterError.onError = old;
      }
      // The forms do have steps: a sweep that reached none tested nothing.
      expect(steps, greaterThan(8));
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }
}

/// A section's fold row (`fold-<name>`), not its close arrow.
bool _isFold(Widget w) {
  final k = w.key;
  return k is ValueKey<String> &&
      k.value.startsWith('fold-') &&
      !k.value.endsWith('-close');
}

final _where = <String>['start'];
