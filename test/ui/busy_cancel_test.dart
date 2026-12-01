// Fix prompt 108, B1: a busy box ("Printing…") always ends — Cancel and the
// phone's Back close it even when the work never answers.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/busy.dart';

void main() {
  Future<BuildContext> pump(WidgetTester tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold(body: Text('page'));
          },
        ),
      ),
    );
    return ctx;
  }

  testWidgets('Cancel closes a box whose work never ends', (tester) async {
    final ctx = await pump(tester);
    String? result;
    unawaited(
      whileBusy<String>(
        ctx,
        Completer<String>().future,
        label: 'Printing…',
        onCancel: () => 'stopped',
      ).then((r) => result = r),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Printing…'), findsOneWidget);
    expect(find.byKey(const Key('busy-cancel')), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byKey(const Key('busy-cancel')));
    await tester.pump();
    expect(result, 'stopped');
    expect(find.text('Printing…'), findsNothing);
  });

  testWidgets("the phone's Back closes it too, and the page stays", (
    tester,
  ) async {
    final ctx = await pump(tester);
    var done = false;
    unawaited(
      whileBusy<void>(
        ctx,
        Completer<void>().future,
        label: 'Printing…',
        onCancel: () {},
      ).then((_) => done = true),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(done, isTrue);
    expect(find.text('Printing…'), findsNothing);
    expect(find.text('page'), findsOneWidget);
  });
}
