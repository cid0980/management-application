import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/date_sheet.dart';

void main() {
  Future<BuildContext> host(WidgetTester tester, {Locale? locale}) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold();
          },
        ),
      ),
    );
    return ctx;
  }

  DateTime today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  testWidgets('a promised date: Tomorrow is one tap, from the bottom', (
    tester,
  ) async {
    final ctx = await host(tester);
    final now = DateTime.now();
    DateTime? got;
    pickDateSheet(
      ctx,
      initial: now,
      first: DateTime(now.year - 1),
      last: DateTime(now.year + 2),
    ).then((d) => got = d);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byKey(const Key('date-yesterday')), findsNothing);
    await tester.tap(find.byKey(const Key('date-tomorrow')));
    await tester.pumpAndSettle();
    expect(got, today().add(const Duration(days: 1)));
  });

  testWidgets('a purchase date offers today and the days before, not after', (
    tester,
  ) async {
    final ctx = await host(tester);
    DateTime? got;
    pickDateSheet(
      ctx,
      initial: DateTime.now(),
      first: DateTime(2015),
      last: DateTime.now(),
    ).then((d) => got = d);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('date-tomorrow')), findsNothing);
    await tester.tap(find.byKey(const Key('date-yesterday')));
    await tester.pumpAndSettle();
    expect(got, today().subtract(const Duration(days: 1)));
  });

  testWidgets('any other day: the wheels open on the day and Done keeps it', (
    tester,
  ) async {
    final ctx = await host(tester);
    final now = DateTime.now();
    DateTime? got;
    pickDateSheet(
      ctx,
      initial: DateTime(now.year, now.month, 1),
      first: DateTime(now.year - 1),
      last: DateTime(now.year + 1),
    ).then((d) => got = d);
    await tester.pumpAndSettle();
    // No calendar grid: day, month and year turn like the time wheel.
    expect(find.byType(CalendarDatePicker), findsNothing);
    expect(find.byKey(const Key('date-calendar')), findsOneWidget);
    await tester.tap(find.byKey(const Key('date-done')));
    await tester.pumpAndSettle();
    expect(got, DateTime(now.year, now.month, 1));
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('turning the day wheel changes the day Done keeps', (
    tester,
  ) async {
    final ctx = await host(tester);
    DateTime? got;
    pickDateSheet(
      ctx,
      initial: DateTime(2026, 6, 10),
      first: DateTime(2020),
      last: DateTime(2030),
    ).then((d) => got = d);
    await tester.pumpAndSettle();
    // The wheels run day, month, year: drag the day (10) up two rows.
    await tester.drag(find.text('10'), const Offset(0, -64));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('date-done')));
    await tester.pumpAndSettle();
    expect(got, DateTime(2026, 6, 12));
  });

  testWidgets('each row the day wheel passes makes a tick', (tester) async {
    final sounds = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemSound.play') sounds.add('${call.arguments}');
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final ctx = await host(tester);
    pickDateSheet(
      ctx,
      initial: DateTime(2026, 6, 10),
      first: DateTime(2020),
      last: DateTime(2030),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.text('10'), const Offset(0, -64));
    await tester.pumpAndSettle();
    expect(sounds, isNotEmpty);
    expect(sounds.every((s) => s.contains('click')), isTrue);
  });

  testWidgets('a warranty offers 1, 3 and 6 months and a year, not tomorrow', (
    tester,
  ) async {
    final ctx = await host(tester);
    final now = DateTime.now();
    DateTime? got;
    pickDateSheet(
      ctx,
      initial: now,
      first: DateTime(now.year - 2),
      last: DateTime(now.year + 3),
      afterMonths: const [1, 3, 6, 12],
    ).then((d) => got = d);
    await tester.pumpAndSettle();
    expect(find.text('1 month'), findsOneWidget);
    expect(find.text('3 months'), findsOneWidget);
    expect(find.text('6 months'), findsOneWidget);
    expect(find.text('1 year'), findsOneWidget);
    expect(find.byKey(const Key('date-tomorrow')), findsNothing);
    expect(find.byKey(const Key('date-today')), findsNothing);
    await tester.tap(find.byKey(const Key('date-months3')));
    await tester.pumpAndSettle();
    expect(got, addMonthsTo(today(), 3));
  });

  test('months added never run past the end of the month', () {
    expect(addMonthsTo(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
    expect(addMonthsTo(DateTime(2027, 8, 31), 6), DateTime(2028, 2, 29));
    expect(addMonthsTo(DateTime(2026, 12, 6), 1), DateTime(2027, 1, 6));
    expect(addMonthsTo(DateTime(2026, 12, 6), 12), DateTime(2027, 12, 6));
  });

  for (final lang in ['ta', 'hi', 'en']) {
    testWidgets('fits a 360 x 640 phone in $lang', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final ctx = await host(tester, locale: Locale(lang));
      final now = DateTime.now();
      pickDateSheet(
        ctx,
        initial: now,
        first: DateTime(now.year - 1),
        last: DateTime(now.year + 1),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('date-calendar')), findsOneWidget);
    });
  }

  // Fix prompt 113, A3: the wheel opened on the NEAREST five minutes, which
  // can lie after "now"; "Done" with nothing changed was then refused. It
  // opens on the last step that is not after the latest time.
  group('with a latest time, the wheel opens on a time it accepts', () {
    Future<TimeOfDay?> openAndDone(
      WidgetTester tester,
      TimeOfDay latest,
    ) async {
      final ctx = await host(tester);
      TimeOfDay? got;
      pickTimeSheet(ctx, initial: latest, latest: latest).then((t) => got = t);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('time-done')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('time-error')), findsNothing);
      return got;
    }

    testWidgets('1:33 opens on 1:30, and Done is accepted', (tester) async {
      final got = await openAndDone(
        tester,
        const TimeOfDay(hour: 1, minute: 33),
      );
      expect(got, const TimeOfDay(hour: 1, minute: 30));
    });

    testWidgets('every minute of the hour, and the first minutes after '
        'midnight', (tester) async {
      for (final hour in [0, 1, 13, 23]) {
        for (var m = 0; m < 60; m++) {
          final latest = TimeOfDay(hour: hour, minute: m);
          final got = await openAndDone(tester, latest);
          expect(got, isNotNull, reason: '$hour:$m was refused');
          expect(
            got!.hour * 60 + got.minute,
            lessThanOrEqualTo(hour * 60 + m),
            reason: '$hour:$m opened after itself',
          );
          expect(got.minute % 5, 0);
        }
      }
    });

    testWidgets('a start time already after latest is brought back to it', (
      tester,
    ) async {
      final ctx = await host(tester);
      TimeOfDay? got;
      pickTimeSheet(
        ctx,
        initial: const TimeOfDay(hour: 9, minute: 0),
        latest: const TimeOfDay(hour: 1, minute: 33),
      ).then((t) => got = t);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('time-done')));
      await tester.pumpAndSettle();
      expect(got, const TimeOfDay(hour: 1, minute: 30));
    });

    testWidgets('without a latest time nothing changes: the nearest step', (
      tester,
    ) async {
      final ctx = await host(tester);
      TimeOfDay? got;
      pickTimeSheet(
        ctx,
        initial: const TimeOfDay(hour: 1, minute: 33),
      ).then((t) => got = t);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('time-done')));
      await tester.pumpAndSettle();
      expect(got, const TimeOfDay(hour: 1, minute: 35));
    });
  });
}
