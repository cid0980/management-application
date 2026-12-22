import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/tour/app_tour.dart';
import 'package:go_router/go_router.dart';

/// A bare app with the tour's five pages, each carrying the keys the tour
/// points at, and a button on Home that starts it.
Future<GoRouter> _pumpApp(WidgetTester tester) async {
  Widget page(String name, List<String> keys) => Scaffold(
    body: Builder(
      builder: (context) => ListView(
        children: [
          Text('page $name'),
          for (final k in keys)
            SizedBox(key: Key(k), height: 60, child: Text(k)),
          TextButton(
            onPressed: () => runAppTour(context),
            child: Text('start on $name'),
          ),
        ],
      ),
    ),
  );
  final router = GoRouter(
    initialLocation: '/dashboard',
    routes: [
      GoRoute(
        path: '/dashboard',
        builder: (_, _) => page('home', [
          'home-search',
          'home-today',
          'home-actions',
          'home-queue',
          'nav-bar',
        ]),
      ),
      GoRoute(
        path: '/inventory/second-hand',
        builder: (_, _) =>
            page('mobiles', ['mobiles-summary', 'mobiles-tabs', 'mobiles-buy']),
      ),
      GoRoute(
        path: '/service',
        builder: (_, _) => page('repairs', ['repairs-tabs', 'repairs-new']),
      ),
      GoRoute(
        path: '/sales',
        builder: (_, _) => page('sales', ['sales-tabs', 'sales-new']),
      ),
      // No Settings row here, as for a staff member: that step is still
      // shown, as a card in the middle.
      GoRoute(path: '/more', builder: (_, _) => page('more', const [])),
    ],
  );
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await _wait(tester);
}

/// The tour waits for pages and forms to settle between steps.
Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the tour walks forward and back, and Skip ends it', (
    tester,
  ) async {
    await _pumpApp(tester);
    await tester.tap(find.text('start on home'));
    await _wait(tester);

    expect(find.byKey(const Key('tour-card')), findsOneWidget);
    expect(find.text('Welcome to your shop app'), findsOneWidget);
    expect(find.text('1 of 17'), findsOneWidget);
    // No Back on the first card.
    expect(find.byKey(const Key('tour-back')), findsNothing);

    await _tap(tester, 'tour-next');
    expect(find.text('Find anything'), findsOneWidget);
    expect(find.text('2 of 17'), findsOneWidget);

    await _tap(tester, 'tour-back');
    expect(find.text('Welcome to your shop app'), findsOneWidget);

    await _tap(tester, 'tour-skip');
    expect(find.byKey(const Key('tour-card')), findsNothing);
    expect(find.text('page home'), findsOneWidget);
  });

  testWidgets('the whole tour visits every page and ends on Home', (
    tester,
  ) async {
    final router = await _pumpApp(tester);
    await tester.tap(find.text('start on home'));
    await _wait(tester);

    final seen = <String>{};
    for (var i = 0; i < 15; i++) {
      seen.add(router.routerDelegate.currentConfiguration.uri.path);
      await _tap(tester, 'tour-next');
    }
    seen.add(router.routerDelegate.currentConfiguration.uri.path);
    expect(seen, {
      '/dashboard',
      '/inventory/second-hand',
      '/service',
      '/sales',
      '/more',
    });
    // The last card says Done and has no Skip.
    expect(find.text("That's the tour"), findsOneWidget);
    expect(find.byKey(const Key('tour-skip')), findsNothing);
    await _tap(tester, 'tour-next');

    expect(find.byKey(const Key('tour-card')), findsNothing);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/dashboard');
  });

  testWidgets('a step whose button is gone from the page is passed over', (
    tester,
  ) async {
    await _pumpApp(tester);
    final context = tester.element(find.text('page home'));
    final chapter = TourChapter(
      id: 'test',
      icon: Icons.tour,
      title: 'Test',
      blurb: 'Test',
      steps: const [
        TourStep('home-search', 'First', 'On the page'),
        // Renamed or removed since the tour was written.
        TourStep('home-gone', 'Gone', 'Not on the page any more'),
        TourStep('home-today', 'Third', 'On the page'),
      ],
    );
    runTour(context, chapter);
    await _wait(tester);
    expect(find.text('First'), findsOneWidget);

    await _tap(tester, 'tour-next');
    // Straight to the next step that is there, never a card pointing at
    // nothing.
    expect(find.text('Gone'), findsNothing);
    expect(find.text('Third'), findsOneWidget);

    // Back skips it too.
    await _tap(tester, 'tour-back');
    expect(find.text('Gone'), findsNothing);
    expect(find.text('First'), findsOneWidget);

    await _tap(tester, 'tour-skip');
    expect(find.byKey(const Key('tour-card')), findsNothing);
  });

  testWidgets('every tour has words in English, Tamil and Hindi', (
    tester,
  ) async {
    for (final code in ['en', 'ta', 'hi']) {
      final l = lookupAppLocalizations(Locale(code));
      final chapters = tourChapters(l);
      expect(chapters.first.id, 'around');
      expect(chapters.first.steps, hasLength(17));
      // One for every part of the shop.
      expect(chapters.map((c) => c.id), [
        'around',
        'repair',
        'buy',
        'bill',
        'customers',
        'products',
        'enquiries',
        'money',
        'labels',
        'team',
        'owed',
        'attendance',
        'printer',
        'settings',
      ]);
      for (final c in chapters) {
        expect(c.title.trim(), isNotEmpty);
        expect(c.blurb.trim(), isNotEmpty);
        for (final s in c.steps) {
          expect(s.title.trim(), isNotEmpty, reason: '${c.id} in $code');
          expect(s.body.trim(), isNotEmpty, reason: '${c.id} in $code');
        }
      }
    }
  });

  test('the ? button finds the tour for the page it is on', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(tourForPage(l, '/service')?.id, 'repair');
    expect(tourForPage(l, '/service/so-1')?.id, 'repair');
    expect(tourForPage(l, '/inventory/second-hand/sh-1')?.id, 'buy');
    expect(tourForPage(l, '/sales')?.id, 'bill');
    expect(tourForPage(l, '/admin/settings/brands')?.id, 'settings');
    expect(tourForPage(l, '/due-payments')?.id, 'money');
    expect(tourForPage(l, '/outside-labour')?.id, 'money');
    expect(tourForPage(l, '/dashboard')?.id, 'around');
    expect(tourForPage(l, '/nowhere'), isNull);
  });
}
