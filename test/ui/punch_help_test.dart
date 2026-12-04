// After build 116: the "Send to the owner" sheet offers only the kind that
// fits (you are out: "In"), and a punch with location off says so, with a way
// out, instead of a vague "could not be read".
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/location_reader.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/punch_checks.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_screens.dart';
import 'package:provider/provider.dart';

class _Reader implements LocationReader {
  _Reader(this.fix);
  LocationFix fix;
  int reads = 0;
  @override
  Future<LocationFix> readOnce() async {
    reads++;
    return fix;
  }
}

class _SlowReader implements LocationReader {
  final done = Completer<LocationFix>();
  @override
  Future<LocationFix> readOnce() => done.future;
}

Punch _p(String id, PunchKind kind, DateTime at) =>
    Punch(id: id, uid: 'local-staff', kind: kind, at: at);

void main() {
  final day = DateTime(2026, 12, 3);
  DateTime at(int h, [int m = 0]) =>
      DateTime(day.year, day.month, day.day, h, m);

  group('the one kind that fits (nextKindFor)', () {
    PunchKind kindAt(
      List<Punch> punches,
      DateTime when, {
      List<PunchRequest> requests = const [],
    }) => nextKindFor(
      uid: 'local-staff',
      at: when,
      punches: punches,
      requests: requests,
    );

    test('nothing before: In', () {
      expect(kindAt(const [], at(9)), PunchKind.pin);
    });

    test('after an Out: In (the screenshot: out at 1:11, now 5:41 PM)', () {
      expect(
        kindAt([
          _p('a', PunchKind.pin, at(0, 40)),
          _p('b', PunchKind.pout, at(1, 11)),
        ], at(17, 41)),
        PunchKind.pin,
      );
    });

    test('after an In the same day: Out', () {
      expect(kindAt([_p('a', PunchKind.pin, at(9))], at(18)), PunchKind.pout);
    });

    test(
      'an In from last evening, within 16 hours: Out (a shift past midnight)',
      () {
        expect(
          kindAt([_p('a', PunchKind.pin, DateTime(2026, 12, 2, 22))], at(6)),
          PunchKind.pout,
        );
      },
    );

    test('an In left open from an earlier day is a new day: In', () {
      expect(
        kindAt([_p('a', PunchKind.pin, DateTime(2026, 12, 1, 9))], at(9)),
        PunchKind.pin,
      );
    });

    test('the time picked decides: earlier than the In, it is an In', () {
      final punches = [_p('a', PunchKind.pin, at(10))];
      expect(kindAt(punches, at(9)), PunchKind.pin);
      expect(kindAt(punches, at(11)), PunchKind.pout);
    });

    test('a struck punch does not count; a waiting request does', () {
      final struck = _p('a', PunchKind.pin, at(9)).copyWith(voided: true);
      expect(kindAt([struck], at(12)), PunchKind.pin);
      expect(
        kindAt(
          const [],
          at(12),
          requests: [
            PunchRequest(
              id: 'q',
              uid: 'local-staff',
              kind: PunchKind.pin,
              claimedAt: at(9),
              reason: RequestReason.forgot,
            ),
          ],
        ),
        PunchKind.pout,
      );
    });

    test('somebody else\'s punches do not count', () {
      final theirs = Punch(
        id: 'x',
        uid: 'other',
        kind: PunchKind.pin,
        at: at(9),
      );
      expect(kindAt([theirs], at(12)), PunchKind.pin);
    });
  });

  Future<(InMemoryAttendanceStore, _Reader)> pump(
    WidgetTester tester,
    Widget home, {
    List<Punch> seed = const [],
    AttendanceRules rules = const AttendanceRules(
      locationCheck: true,
      shopLat: 11,
      shopLng: 77,
      opensAt: '09:00',
      closesAt: '18:00',
    ),
    LocationFix fix = const LocationFix.ok(11, 77, 5),
  }) async {
    tester.view.physicalSize = const Size(540, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final auth = AuthState();
    await auth.signInLocally(email: 'ravi@shop.com', role: Role.staff);
    final store = InMemoryAttendanceStore(initialRules: rules, seed: seed);
    final reader = _Reader(fix);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthState>.value(value: auth),
          ChangeNotifierProvider<AttendanceRepository>.value(value: store),
          Provider<LocationReader>.value(value: reader),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: home),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (store, reader);
  }

  testWidgets('the sheet shows only "In" after an Out, and no "Out"', (
    tester,
  ) async {
    final now = DateTime.now();
    final earlier = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(hours: 3));
    late BuildContext ctx;
    final (store, _) = await pump(
      tester,
      Builder(
        builder: (c) {
          ctx = c;
          return const SizedBox();
        },
      ),
      seed: [
        _p('a', PunchKind.pin, earlier.subtract(const Duration(hours: 5))),
        _p('b', PunchKind.pout, earlier),
      ],
    );
    askOwner(
      ctx,
      store,
      kind: PunchKind.pout,
      reason: RequestReason.forgot,
      pickTime: true,
    );
    await tester.pumpAndSettle();
    expect(find.text('Send to the owner'), findsOneWidget);
    expect(find.byKey(const Key('request-kind-pin')), findsOneWidget);
    expect(find.byKey(const Key('request-kind-pout')), findsNothing);
    expect(find.text('Out'), findsNothing);
    await tester.tap(find.byKey(const Key('request-send')));
    await tester.pumpAndSettle();
    expect(store.requests.single.kind, PunchKind.pin);
  });

  testWidgets('and only "Out" once they are in', (tester) async {
    final now = DateTime.now();
    late BuildContext ctx;
    final (store, _) = await pump(
      tester,
      Builder(
        builder: (c) {
          ctx = c;
          return const SizedBox();
        },
      ),
      seed: [_p('a', PunchKind.pin, now.subtract(const Duration(hours: 2)))],
    );
    askOwner(
      ctx,
      store,
      kind: PunchKind.pin,
      reason: RequestReason.forgot,
      pickTime: true,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('request-kind-pout')), findsOneWidget);
    expect(find.byKey(const Key('request-kind-pin')), findsNothing);
    expect(find.text('In'), findsNothing);
  });

  group('location off, not allowed, or not read: said, with a way out', () {
    const checked = AttendanceRules(
      locationCheck: true,
      shopLat: 11,
      shopLng: 77,
      opensAt: '09:00',
      closesAt: '18:00',
    );

    tearDown(() => debugSettingsOpener = null);

    testWidgets('off: "Location is turned off", opens the location settings', (
      tester,
    ) async {
      final opened = <FixProblem>[];
      debugSettingsOpener = (p) async => opened.add(p);
      final (store, _) = await pump(
        tester,
        const PunchCard(),
        rules: checked,
        fix: const LocationFix.problem(FixProblem.serviceOff),
      );
      await tester.tap(find.byKey(const Key('punch-button')));
      await tester.pumpAndSettle();
      expect(find.text('Location is turned off'), findsOneWidget);
      expect(find.textContaining("phone's settings"), findsOneWidget);
      expect(store.punches, isEmpty);
      await tester.tap(find.byKey(const Key('loc-open-settings')));
      await tester.pumpAndSettle();
      expect(opened, [FixProblem.serviceOff]);
    });

    testWidgets('the buttons are stacked at full width, not crushed side by '
        'side, and the main one says "Turn on location"', (tester) async {
      await pump(
        tester,
        const PunchCard(),
        rules: checked,
        fix: const LocationFix.problem(FixProblem.serviceOff),
      );
      tester.view.physicalSize = const Size(360, 1400);
      await tester.tap(find.byKey(const Key('punch-button')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final sheet = tester.getSize(find.byKey(const Key('loc-help-title')));
      expect(sheet.width, greaterThan(150), reason: 'title not crushed');
      final turnOn = find.byKey(const Key('loc-open-settings'));
      expect(find.text('Turn on location'), findsOneWidget);
      final tryAgain = find.byKey(const Key('loc-try-again'));
      final owner = find.byKey(const Key('loc-send-owner'));
      // Each button has the whole width, one above the other, main first.
      for (final f in [turnOn, tryAgain, owner]) {
        expect(tester.getSize(f).width, greaterThan(280));
      }
      expect(
        tester.getTopLeft(turnOn).dy,
        lessThan(tester.getTopLeft(tryAgain).dy),
      );
      expect(
        tester.getTopLeft(tryAgain).dy,
        lessThan(tester.getTopLeft(owner).dy),
      );
    });

    testWidgets('after the phone settings, coming back punches by itself', (
      tester,
    ) async {
      final (store, reader) = await pump(
        tester,
        const PunchCard(),
        rules: checked,
        fix: const LocationFix.problem(FixProblem.serviceOff),
      );
      debugSettingsOpener = (p) async {};
      await tester.tap(find.byKey(const Key('punch-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('loc-open-settings')));
      await tester.pumpAndSettle();
      expect(store.punches, isEmpty);
      // They switch location on and return to the app.
      reader.fix = const LocationFix.ok(11, 77, 5);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(reader.reads, 2);
      expect(store.punches, hasLength(1));
      // A second return, later and unrelated, does not punch again.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(store.punches, hasLength(1));
    });

    testWidgets('not allowed: its own words', (tester) async {
      await pump(
        tester,
        const PunchCard(),
        rules: checked,
        fix: const LocationFix.problem(FixProblem.denied),
      );
      await tester.tap(find.byKey(const Key('punch-button')));
      await tester.pumpAndSettle();
      expect(find.text('Location is not allowed for this app'), findsOneWidget);
      expect(find.byKey(const Key('loc-open-settings')), findsOneWidget);
    });

    testWidgets('could not read: its own words, nothing to open', (
      tester,
    ) async {
      await pump(
        tester,
        const PunchCard(),
        rules: checked,
        fix: const LocationFix.problem(FixProblem.failed),
      );
      await tester.tap(find.byKey(const Key('punch-button')));
      await tester.pumpAndSettle();
      expect(find.text('The location could not be read'), findsOneWidget);
      expect(find.byKey(const Key('loc-open-settings')), findsNothing);
    });

    testWidgets(
      'Try again reads the location again and punches when it is on',
      (tester) async {
        final (store, reader) = await pump(
          tester,
          const PunchCard(),
          rules: checked,
          fix: const LocationFix.problem(FixProblem.serviceOff),
        );
        await tester.tap(find.byKey(const Key('punch-button')));
        await tester.pumpAndSettle();
        expect(reader.reads, 1);
        reader.fix = const LocationFix.ok(11, 77, 5);
        await tester.tap(find.byKey(const Key('loc-try-again')));
        await tester.pumpAndSettle();
        expect(reader.reads, 2);
        expect(store.punches, hasLength(1));
      },
    );

    testWidgets('"Send to the owner instead" opens the request', (
      tester,
    ) async {
      final (store, _) = await pump(
        tester,
        const PunchCard(),
        rules: checked,
        fix: const LocationFix.problem(FixProblem.serviceOff),
      );
      await tester.tap(find.byKey(const Key('punch-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('loc-send-owner')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('request-send')));
      await tester.pumpAndSettle();
      expect(store.requests.single.reason, RequestReason.noLocation);
    });
  });

  // THE BUTTON SAYS WHAT IT IS DOING. Before this it went grey for up to 20
  // seconds while the phone looked for a location, and said nothing.
  testWidgets('while the location is being read the button says so, with a '
      'spinner, and is not grey', (tester) async {
    tester.view.physicalSize = const Size(540, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final auth = AuthState();
    await auth.signInLocally(email: 'ravi@shop.com', role: Role.staff);
    final store = InMemoryAttendanceStore(
      initialRules: const AttendanceRules(
        locationCheck: true,
        shopLat: 11,
        shopLng: 77,
        opensAt: '09:00',
        closesAt: '18:00',
      ),
    );
    final reader = _SlowReader();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthState>.value(value: auth),
          ChangeNotifierProvider<AttendanceRepository>.value(value: store),
          Provider<LocationReader>.value(value: reader),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: PunchCard()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Punch in'), findsOneWidget);
    await tester.tap(find.byKey(const Key('punch-button')));
    await tester.pump();
    expect(find.text('Finding your location…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    // A second tap while it works does nothing.
    await tester.tap(find.byKey(const Key('punch-button')));
    await tester.pump();
    reader.done.complete(const LocationFix.ok(11, 77, 5));
    await tester.pumpAndSettle();
    expect(find.text('Finding your location…'), findsNothing);
    expect(store.punches, hasLength(1));
  });
}
