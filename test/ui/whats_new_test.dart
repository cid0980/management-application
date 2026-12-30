import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/shell/whats_new.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// "What's new" once after an update (owner, 30 Dec 2026).
void main() {
  Future<void> open(
    WidgetTester tester, {
    bool known = true,
    bool signedIn = true,
    bool? enabled = true,
    Locale locale = const Locale('en'),
  }) async {
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        navigatorKey: nav,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => WhatsNewWatch(
          enabled: enabled,
          knownPhone: known,
          signedIn: () => signedIn,
          page: () => nav.currentContext,
          child: child!,
        ),
        home: const Scaffold(body: Text('home')),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  final card = find.byKey(const Key('whats-new'));

  testWidgets('shows once after an update, then never again', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester);
    expect(card, findsOneWidget);
    await tester.tap(find.byKey(const Key('whats-new-ok')));
    await tester.pumpAndSettle();
    expect(card, findsNothing);
    await open(tester);
    expect(card, findsNothing);
  });

  testWidgets('shows again for a later update', (tester) async {
    SharedPreferences.setMockInitialValues({kNewsSeenKey: 20200101});
    await open(tester);
    expect(card, findsOneWidget);
  });

  testWidgets('a new install is not told what changed', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester, known: false);
    expect(card, findsNothing);
    await open(tester);
    expect(card, findsNothing);
  });

  testWidgets('waits while nobody is signed in, and is not used up', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester, signedIn: false);
    expect(card, findsNothing);
    await open(tester);
    expect(card, findsOneWidget);
  });

  testWidgets('never by itself in a build not from GitHub', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await open(tester, enabled: null);
    expect(card, findsNothing);
  });

  for (final code in ['en', 'ta', 'hi']) {
    testWidgets('fits a small phone with big text ($code)', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      SharedPreferences.setMockInitialValues({});
      await open(tester, locale: Locale(code));
      expect(card, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
