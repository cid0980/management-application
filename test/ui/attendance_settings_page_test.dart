import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_settings.dart';
import 'package:provider/provider.dart';

import 'help_tap.dart';

Future<InMemoryAttendanceStore> pumpPage(
  WidgetTester tester, {
  AttendanceRules rules = const AttendanceRules(),
  Locale? locale,
  Size size = const Size(360, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final store = InMemoryAttendanceStore(initialRules: rules);
  addTearDown(store.dispose);
  await tester.pumpWidget(
    ChangeNotifierProvider<AttendanceRepository>.value(
      value: store,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: AttendanceSettingsPage()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

Future<void> scrollTo(WidgetTester tester, Finder f) => tester
    .scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable).first);

void main() {
  testWidgets('it explains how the whole thing works before any setting', (
    tester,
  ) async {
    await pumpPage(tester);
    expect(find.text('How attendance and pay work'), findsOneWidget);
    expect(find.text('Setup progress'), findsOneWidget);
    await openHelp(tester, 'How attendance and pay work');
    expect(find.textContaining('tap Punch in'), findsOneWidget);
  });

  testWidgets('each decision is its own numbered card', (tester) async {
    await pumpPage(tester);
    for (final t in [
      '1. Where is your shop?',
      '2. Opening and closing time',
      '3. What happens when someone is late?',
      '4. Weekly day off',
      '5. How pay is worked out',
    ]) {
      await scrollTo(tester, find.text(t));
      expect(find.text(t), findsOneWidget, reason: t);
    }
  });

  testWidgets('the checklist says what is done, and updates as it is', (
    tester,
  ) async {
    final store = await pumpPage(tester);
    expect(find.text('0 / 3'), findsNothing, reason: 'the spot check is off');
    // Nothing set yet except that the distance check has nothing to set.
    expect(find.text('1 / 3'), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('att-location-check')));
    await tester.ensureVisible(find.byKey(const Key('att-location-check')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('att-location-check')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Shop spot is not saved yet'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Shop spot is not saved yet'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Setup progress'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('0 / 3'), findsOneWidget);
    store.saveRules(
      store.rules.copyWith(shopLat: 11, shopLng: 77, opensAt: '09:00'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Shop spot is saved'), findsOneWidget);
    expect(find.text('2 / 3'), findsOneWidget);
  });

  testWidgets('the distance choice says in words how far that is', (
    tester,
  ) async {
    await pumpPage(
      tester,
      rules: const AttendanceRules(
        locationCheck: true,
        shopLat: 11,
        shopLng: 77,
        radiusM: 100,
      ),
    );
    await scrollTo(tester, find.byKey(const Key('att-radius')));
    expect(find.textContaining('A good choice for most shops'), findsOneWidget);
  });

  testWidgets('a per-minute cut is saved as it is typed, and when the page '
      'is left before Done (bug review 46)', (tester) async {
    final store = await pumpPage(
      tester,
      rules: const AttendanceRules(
        lateRule: LateRule.perMinute,
        lateRulePicked: true,
      ),
    );
    final box = find.byKey(const Key('att-minute-amount'));
    await scrollTo(tester, box);
    await tester.enterText(box, '2');
    await tester.pump(const Duration(seconds: 1));
    expect(store.rules.minuteAmount, 2);

    // Typed again and the page left at once: still kept.
    await tester.enterText(box, '3');
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(store.rules.minuteAmount, 3);
  });

  testWidgets('the pay choice shows a worked example', (tester) async {
    await pumpPage(tester);
    await scrollTo(tester, find.text('How much is one day of salary?'));
    await openHelp(tester, 'How much is one day of salary?');
    expect(find.textContaining('₹15,000 ÷ 30 = ₹500'), findsOneWidget);
  });

  for (final lang in ['en', 'ta', 'hi']) {
    testWidgets('fits a small phone in $lang, with everything on', (
      tester,
    ) async {
      await pumpPage(
        tester,
        locale: Locale(lang),
        size: const Size(320, 640),
        rules: const AttendanceRules(
          locationCheck: true,
          shopLat: 11,
          shopLng: 77,
          opensAt: '09:00',
          closesAt: '18:00',
          lateRule: LateRule.halfDayAfter,
          weeklyOff: [7],
        ),
      );
      // Scroll to the end: any overflow shows up on the way.
      await tester.drag(find.byType(ListView), const Offset(0, -6000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
