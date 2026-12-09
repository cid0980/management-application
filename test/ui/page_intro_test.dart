import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/shell/page_intro.dart';
import 'package:fm_shop/ui/widgets/empty_state.dart';
import 'package:fm_shop/ui/widgets/floating_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pump(WidgetTester tester, String location, {Locale? locale}) =>
    tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          appBar: AppBar(actions: [PageIntroButton(location: location)]),
          body: Column(children: [PageIntro(location: location)]),
        ),
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a More page says what it is for, until Got it', (tester) async {
    await pump(tester, '/expenses');
    await tester.pumpAndSettle();
    expect(find.text('What is this for?'), findsOneWidget);
    expect(find.textContaining('Money going out of the shop'), findsOneWidget);
    await tester.tap(find.byKey(const Key('page-intro-close')));
    await tester.pumpAndSettle();
    expect(find.text('What is this for?'), findsNothing);
    // The i button brings it back.
    await tester.tap(find.byKey(const Key('page-intro-open')));
    await tester.pumpAndSettle();
    expect(find.text('What is this for?'), findsOneWidget);
  });

  testWidgets('a page that explains itself gets no box and no button', (
    tester,
  ) async {
    await pump(tester, '/dashboard');
    await tester.pumpAndSettle();
    expect(find.text('What is this for?'), findsNothing);
    expect(find.byKey(const Key('page-intro-open')), findsNothing);
  });

  for (final lang in ['en', 'ta', 'hi']) {
    testWidgets('every intro fits a small phone in $lang', (tester) async {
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
      ]) {
        await pump(tester, l, locale: Locale(lang));
        await tester.pumpAndSettle();
        expect(find.byKey(Key('page-intro-$l')), findsOneWidget, reason: l);
        expect(tester.takeException(), isNull, reason: l);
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
