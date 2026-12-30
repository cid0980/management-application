import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/location_reader.dart';
import 'package:fm_shop/data/attendance/wifi_reader.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/shop_wifi.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_settings.dart';
import 'package:provider/provider.dart';

import 'help_tap.dart';

class _Wifi implements WifiReader {
  const _Wifi(this.seen);
  final WifiSeen seen;
  @override
  Future<WifiSeen> readOnce() async => seen;
}

Future<InMemoryAttendanceStore> pumpPage(
  WidgetTester tester, {
  AttendanceRules rules = const AttendanceRules(),
  Locale? locale,
  Size size = const Size(360, 800),
  WifiSeen wifi = const WifiSeen.problem(FixProblem.failed),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final store = InMemoryAttendanceStore(initialRules: rules);
  addTearDown(store.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AttendanceRepository>.value(value: store),
        Provider<WifiReader>.value(value: _Wifi(wifi)),
      ],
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

Future<void> scrollTo(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(
    f,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('it explains how the whole thing works behind the (i)', (
    tester,
  ) async {
    await pumpPage(tester);
    await scrollTo(tester, find.text('How attendance and pay work'));
    await openHelp(tester, 'How attendance and pay work');
    expect(find.textContaining('tap Punch in'), findsOneWidget);
  });

  testWidgets('one page: Wi-Fi, location, then the rest a line each', (
    tester,
  ) async {
    await pumpPage(tester);
    for (final k in [
      'att-place',
      'att-wifi-check',
      'att-location-check',
      'att-open-hours',
      'att-open-late',
      'att-open-off',
      'att-open-pay',
    ]) {
      await scrollTo(tester, find.byKey(Key(k)));
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
  });

  testWidgets('the shop Wi-Fi is saved from this phone, once, and can be '
      'removed; the top says how staff can punch', (tester) async {
    String says() =>
        tester.widget<Text>(find.byKey(const Key('att-place-says'))).data!;
    final store = await pumpPage(
      tester,
      size: const Size(360, 1600),
      wifi: const WifiSeen.on(
        ShopWifi(name: 'Shop_WiFi', id: 'a4:2b:b0:11:22:33'),
      ),
    );
    expect(says(), 'Not yet. Save the shop Wi-Fi or the location.');
    await tester.tap(find.byKey(const Key('att-wifi-check')));
    await tester.pumpAndSettle();
    expect(find.text('No Wi-Fi saved yet'), findsOneWidget);
    expect(says(), startsWith('Not yet'));
    await tester.tap(find.byKey(const Key('att-wifi-use')));
    await tester.pumpAndSettle();
    expect(store.rules.shopWifi.single.name, 'Shop_WiFi');
    expect(says(), 'On the shop Wi-Fi');
    await tester.tap(find.byKey(const Key('att-wifi-use')));
    await tester.pumpAndSettle();
    expect(store.rules.shopWifi, hasLength(1));
    // With the location on too, either one is enough.
    store.saveRules(
      store.rules.copyWith(locationCheck: true, shopLat: 11, shopLng: 77),
    );
    await tester.pumpAndSettle();
    expect(says(), 'On the shop Wi-Fi, or within 100 m');
    await tester.tap(find.byTooltip('Remove Shop_WiFi'));
    await tester.pumpAndSettle();
    expect(store.rules.shopWifi, isEmpty);
    expect(says(), 'Within 100 m of the shop');
  });

  testWidgets('not on Wi-Fi: said, with a way to the settings, nothing saved', (
    tester,
  ) async {
    final opened = <FixProblem>[];
    debugSettingsOpener = (p) async => opened.add(p);
    addTearDown(() => debugSettingsOpener = null);
    final store = await pumpPage(
      tester,
      size: const Size(360, 1600),
      rules: const AttendanceRules(wifiCheck: true),
      wifi: const WifiSeen.problem(FixProblem.notOnWifi),
    );
    await tester.tap(find.byKey(const Key('att-wifi-use')));
    await tester.pumpAndSettle();
    expect(find.text('This phone is not on Wi-Fi'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    expect(opened, [FixProblem.notOnWifi]);
    expect(store.rules.shopWifi, isEmpty);
  });

  testWidgets('a day off picked in its own form shows on the page', (
    tester,
  ) async {
    final store = await pumpPage(tester, size: const Size(360, 1600));
    await tester.tap(find.byKey(const Key('att-open-off')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('option-att-off-Sun')));
    await tester.pumpAndSettle();
    expect(store.rules.weeklyOff, [7]);
    await tester.tap(find.byKey(const Key('att-sheet-done')));
    await tester.pumpAndSettle();
    expect(find.text('Sun'), findsOneWidget);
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
    await openHelp(tester, 'How far from the shop can staff punch?');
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
    await scrollTo(tester, find.byKey(const Key('att-open-late')));
    await tester.tap(find.byKey(const Key('att-open-late')));
    await tester.pumpAndSettle();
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
    await scrollTo(tester, find.byKey(const Key('att-open-pay')));
    await tester.tap(find.byKey(const Key('att-open-pay')));
    await tester.pumpAndSettle();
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
          wifiCheck: true,
          shopWifi: [ShopWifi(name: 'A long shop Wi-Fi name 5G', id: 'a')],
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
      for (final k in ['hours', 'late', 'off', 'pay']) {
        final row = find.byKey(Key('att-open-$k'));
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        await tester.tap(row);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: k);
        final done = find.byKey(const Key('att-sheet-done'));
        await tester.ensureVisible(done);
        await tester.tap(done);
        await tester.pumpAndSettle();
      }
    });
  }
}
