// Settings > Reminders says whether messages-when-the-app-is-closed can
// work: is this phone signed up, has the shop's server ever sent anything.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/push/push_messaging.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/settings/settings_screen.dart';
import 'package:provider/provider.dart';

import 'help_tap.dart';

void main() {
  Future<void> pump(WidgetTester tester, PushMessaging? push) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    const app = MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: PushCheck())),
    );
    await tester.pumpWidget(
      push == null
          ? app
          : ChangeNotifierProvider<PushMessaging>.value(
              value: push,
              child: app,
            ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('not signed up and server silent: says both, and why you '
      'get nothing for your own actions', (tester) async {
    await pump(tester, PushMessaging());
    expect(find.byKey(const Key('push-check')), findsOneWidget);
    expect(find.textContaining('not signed up yet'), findsOneWidget);
    expect(find.textContaining('has not sent any message yet'), findsOneWidget);
    await openHelp(tester, 'Messages when the app is closed');
    expect(find.textContaining('another phone'), findsOneWidget);
  });

  testWidgets('signed up and server has sent: shows the date', (tester) async {
    final push = PushMessaging()
      ..debugSet(token: 'abc', lastSentAt: DateTime(2026, 12, 3));
    await pump(tester, push);
    expect(find.textContaining('is signed up'), findsOneWidget);
    expect(find.textContaining('last sent a message on'), findsOneWidget);
    expect(find.textContaining('has not sent any message yet'), findsNothing);
  });

  testWidgets('no push on this platform: shows nothing', (tester) async {
    await pump(tester, null);
    expect(find.byKey(const Key('push-check')), findsNothing);
  });
}
