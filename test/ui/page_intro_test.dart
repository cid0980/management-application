import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/shell/page_intro.dart';
import 'package:fm_shop/ui/widgets/empty_state.dart';
import 'package:fm_shop/ui/widgets/floating_art.dart';

Future<void> pump(WidgetTester tester, String location, {Locale? locale}) =>
    tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          appBar: AppBar(
            actions: [
              PageHelpButton(location: location, onTour: () => tours++),
            ],
          ),
          body: Column(children: [PageLine(location: location)]),
        ),
      ),
    );

int tours = 0;

void main() {
  setUp(() => tours = 0);

  testWidgets('one short line, one question mark, and nothing opens by '
      'itself', (tester) async {
    await pump(tester, '/expenses');
    await tester.pumpAndSettle();
    expect(find.text('Money going out of the shop'), findsOneWidget);
    expect(find.text('What is this for?'), findsNothing);
    expect(find.byType(IconButton), findsOneWidget);
    // The question mark says more, and closes without starting the tour.
    await tester.tap(find.byKey(const Key('page-tour')));
    await tester.pumpAndSettle();
    expect(find.text('What is this for?'), findsOneWidget);
    expect(find.textContaining('Every entry is counted'), findsOneWidget);
    await tester.tap(find.byKey(const Key('page-help-close')));
    await tester.pumpAndSettle();
    expect(find.text('What is this for?'), findsNothing);
    expect(tours, 0);
    // Its green button starts the tour, with the sheet gone.
    await tester.tap(find.byKey(const Key('page-tour')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('page-help-tour')));
    await tester.pumpAndSettle();
    expect(find.text('What is this for?'), findsNothing);
    expect(tours, 1);
  });

  testWidgets('a page that explains itself gets no line, and its question '
      'mark starts the tour at once', (tester) async {
    await pump(tester, '/dashboard');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('page-line-/dashboard')), findsNothing);
    await tester.tap(find.byKey(const Key('page-tour')));
    await tester.pumpAndSettle();
    expect(find.text('What is this for?'), findsNothing);
    expect(tours, 1);
  });

  for (final lang in ['en', 'ta', 'hi']) {
    testWidgets('every line and its sheet fit a small phone in $lang', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final l in [
        '/customers',
        '/due-payments',
        '/enquiries',
        '/scanner',
        '/admin/labels',
        '/expenses',
        '/suppliers',
        '/reports',
        '/admin/ratings',
        '/admin/tasks',
        '/tasks',
        '/admin/import-contacts',
        '/products',
        '/outside-labour',
        '/owed-to-sellers',
        '/admin/staff',
        '/attendance',
      ]) {
        await pump(tester, l, locale: Locale(lang));
        await tester.pumpAndSettle();
        expect(find.byKey(Key('page-line-$l')), findsOneWidget, reason: l);
        await tester.tap(find.byKey(const Key('page-tour')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('page-help-words')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: l);
        await tester.tap(find.byKey(const Key('page-help-close')));
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('the empty-screen picture moves, then rests', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EmptyState(
            icon: SolarIconsOutline.sledgehammer,
            around: [
              SolarIconsOutline.smartphone,
              SolarIconsOutline.clockCircle,
            ],
            title: 'Nothing here',
          ),
        ),
      ),
    );
    expect(find.byType(FloatingArt), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpAndSettle(); // settles: it rests after four loops
  });

  testWidgets('the picture stands still when animations are off', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: FloatingArt(icon: SolarIconsOutline.sledgehammer),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
