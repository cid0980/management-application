import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/reminders/phone_reminders.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/reminders/alarm_page.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/service/alarm_screen.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class _Phone extends PhoneReminders {
  final stopped = <int>[];
  final again = <PlannedReminder>[];

  @override
  Future<void> stop(int id) async => stopped.add(id);

  @override
  Future<bool> ringAgain(PlannedReminder r) async {
    again.add(r);
    return true;
  }
}

ServiceOrder job(String id, {required Duration due, String device = 'A50'}) =>
    ServiceOrder(
      id: id,
      orderNumber: 'SO-20261230-0$id',
      brand: 'Samsung',
      model: device,
      customerName: 'Kumar',
      customerPhone: '9876543210',
      complaints: const ['Display broken'],
      status: 'In Progress',
      expectedCompletionAt: DateTime.now().add(due),
    );

Future<(_Phone, GoRouter)> pump(
  WidgetTester tester,
  String what, {
  required List<ServiceOrder> orders,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The phone's side: unlocked at once.
  const link = MethodChannel('fm_shop/alarm');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(link, (_) async => true);
  addTearDown(() => messenger.setMockMethodCallHandler(link, null));
  final auth = AuthState();
  await auth.signInLocally(email: 'a@b.c', role: Role.admin);
  final phone = _Phone();
  final store = InMemoryServiceStore(seed: orders);
  addTearDown(store.dispose);
  final router = GoRouter(
    initialLocation: '/dashboard',
    routes: [
      GoRoute(path: '/dashboard', builder: (_, _) => const Text('home')),
      GoRoute(
        path: '/service',
        builder: (_, s) => Text('list ${s.uri.queryParameters['tab']}'),
      ),
      GoRoute(
        path: '/alarm/:what',
        builder: (_, s) => AlarmScreen(
          what: s.pathParameters['what']!,
          notificationId: int.tryParse(s.uri.queryParameters['n'] ?? ''),
        ),
      ),
    ],
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<ServiceRepository>.value(value: store),
        Provider<PhoneReminders>.value(value: phone),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  router.push(alarmRoute(what, 77));
  await tester.pumpAndSettle();
  return (phone, router);
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  const quarter = Duration(minutes: 15);

  testWidgets('says which phone and how long; Stop stops the ringing and '
      'goes back', (tester) async {
    final (phone, _) = await pump(
      tester,
      '1',
      orders: [job('1', due: quarter)],
    );
    expect(find.text('15'), findsOneWidget);
    expect(find.text('minutes left'), findsOneWidget);
    expect(find.text('Samsung A50'), findsOneWidget);
    expect(find.byKey(const Key('alarm-ready')), findsOneWidget);
    expect(find.byKey(const Key('alarm-call')), findsOneWidget);
    await tapKey(tester, 'alarm-stop');
    expect(phone.stopped, [77]);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('10 minutes rings the same job again', (tester) async {
    final (phone, _) = await pump(
      tester,
      '1',
      orders: [job('1', due: quarter)],
    );
    final before = DateTime.now();
    await tapKey(tester, 'alarm-later');
    expect(phone.stopped, [77]);
    final r = phone.again.single;
    expect(r.kind, ReminderKind.alarm);
    expect(r.route, alarmRoute('1', snoozeId('1')));
    expect(r.at.difference(before).inMinutes, inInclusiveRange(9, 10));
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('all late jobs are one alarm, opening the late list', (
    tester,
  ) async {
    await pump(
      tester,
      kAlarmLate,
      orders: [
        job('1', due: const Duration(hours: -3)),
        job('2', due: const Duration(days: -2), device: 'M14'),
        job('3', due: quarter),
      ],
    );
    expect(find.text('2'), findsOneWidget);
    expect(find.text('jobs late'), findsOneWidget);
    await tapKey(tester, 'alarm-see-late');
    expect(find.text('list Overdue'), findsOneWidget);
  });

  testWidgets('a job already gone says so and can only be stopped', (
    tester,
  ) async {
    await pump(tester, '9', orders: [job('1', due: quarter)]);
    expect(find.text('Nothing left to do for this alarm.'), findsOneWidget);
    expect(find.byKey(const Key('alarm-ready')), findsNothing);
  });

  for (final code in ['ta', 'hi']) {
    testWidgets('fits a small phone in $code', (tester) async {
      await pump(
        tester,
        '1',
        orders: [job('1', due: const Duration(hours: -3))],
        locale: Locale(code),
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('alarm-stop')), findsOneWidget);
    });
  }
}
