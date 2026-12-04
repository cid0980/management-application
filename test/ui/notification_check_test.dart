// Settings › Reminders shows what this phone will actually do about
// reminders and alarms, and has the tests that let a person hear them.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/reminders/phone_reminders.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/settings/settings_screen.dart';
import 'package:provider/provider.dart';

void main() {
  Future<void> pump(WidgetTester tester, {bool withPhone = true}) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    const app = MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: NotificationCheck())),
    );
    await tester.pumpWidget(
      withPhone ? Provider(create: (_) => PhoneReminders(), child: app) : app,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('says plainly when notifications are blocked and offers the '
      'fix, the settings page and both tests', (tester) async {
    await pump(tester);
    expect(
      find.text('Notifications are blocked — alarms cannot ring'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('notif-allow')), findsOneWidget);
    expect(find.byKey(const Key('notif-open-settings')), findsOneWidget);
    expect(find.byKey(const Key('notif-test-now')), findsOneWidget);
    expect(find.byKey(const Key('notif-test-alarm')), findsOneWidget);
    expect(find.textContaining('Realme'), findsWidgets);
  });

  testWidgets('says where in the phone\'s own Settings each permission is, '
      'for phones that hide the page the button opens', (tester) async {
    await pump(tester);
    expect(find.textContaining('asked when the app opens'), findsOneWidget);
    expect(
      find.textContaining('Notifications > turn on "Allow notifications"'),
      findsOneWidget,
    );
    expect(find.textContaining('Alarms & reminders'), findsWidgets);
    expect(find.textContaining('Oppo'), findsWidgets);
    expect(find.textContaining('Unrestricted'), findsWidgets);
  });

  testWidgets('without the phone app (web) it says so and offers nothing', (
    tester,
  ) async {
    await pump(tester, withPhone: false);
    expect(
      find.text('Notifications are only on the phone app'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('notif-allow')), findsNothing);
  });
}
