import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/reminders/phone_reminders.dart';
import 'package:fm_shop/data/reminders/reminder_prefs.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/reminders/alarm_page.dart';
import 'package:fm_shop/domain/reminders/repair_alarms.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/shell/reminder_scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _Phone extends PhoneReminders {
  List<int> on = [];

  @override
  Future<List<int>> ringing() async => on;

  @override
  Future<bool> enabled() async => true;

  @override
  Future<bool> exactAllowed() async => true;
}

void main() {
  const order = ServiceOrder(id: 'o1', orderNumber: 'SO-1');

  test('a ringing number leads to its own page', () {
    final due = RepairAlarm(
      order: order,
      kind: RepairAlarmKind.dueNow,
      at: DateTime(2026),
    ).id;
    expect(alarmRouteFor(due, [order]), alarmRoute('o1', due));
    expect(
      alarmRouteFor(snoozeId('o1'), [order]),
      alarmRoute('o1', snoozeId('o1')),
    );
    expect(alarmRouteFor(kAlarmTestId, const []), startsWith('/alarm/test'));
    expect(alarmRouteFor(lateAlarmId(1), const []), startsWith('/alarm/late'));
    expect(alarmRouteFor(due, const []), isNull);
  });

  testWidgets('with the app open the alarm page opens by itself, once, over '
      'what was there', (tester) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'a@b.c', role: Role.admin);
    final phone = _Phone();
    final store = InMemoryServiceStore(seed: const [order]);
    addTearDown(store.dispose);
    final router = GoRouter(
      initialLocation: '/form',
      routes: [
        ShellRoute(
          builder: (_, _, child) => Column(
            children: [
              const ReminderScheduler(),
              Expanded(child: child),
            ],
          ),
          routes: [
            GoRoute(
              path: '/form',
              builder: (_, _) => const Material(child: TextField()),
            ),
          ],
        ),
        GoRoute(
          path: '/alarm/:what',
          builder: (_, s) => Text('alarm ${s.pathParameters['what']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthState>.value(value: auth),
          ChangeNotifierProvider<ServiceRepository>.value(value: store),
          ChangeNotifierProvider<ReminderPrefs>(create: (_) => ReminderPrefs()),
          Provider<PhoneReminders>.value(value: phone),
        ],
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'half typed');
    await tester.pump(const Duration(seconds: 5));
    expect(find.textContaining('alarm'), findsNothing);

    phone.on = [kAlarmTestId];
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('alarm test'), findsOneWidget);
    // Still ringing: not opened a second time over itself.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('half typed'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('alarm test'), findsNothing);

    // Opened from the banner: the page is not put up twice.
    phone.on = [];
    await tester.pump(const Duration(seconds: 3));
    router.push(alarmRoute(kAlarmTest, kAlarmTestId));
    phone.on = [kAlarmTestId];
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('half typed'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
