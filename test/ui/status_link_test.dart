// The customer's repair status link: in the message after a new repair, sent
// again from the repair's page, and never one that leads nowhere.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/rating_page.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/service/after_new_repair.dart';
import 'package:fm_shop/ui/screens/service/send_status_link.dart';
import 'package:fm_shop/ui/screens/settings/call_numbers_section.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:fm_shop/domain/settings/after_saving.dart';
import 'package:fm_shop/domain/settings/print_details.dart';

class _Host implements StatusPageHost {
  const _Host(this.state);
  final RatingPageState state;
  @override
  String? get projectId => 'demo';
  @override
  Future<RatingPageState> check(String address) async => state;
}

const _token = 'tokStatus00000000000001';

ServiceOrder _job({String token = _token, String phone = '9876543210'}) =>
    ServiceOrder(
      id: 'a',
      orderNumber: 'SRV-1042',
      customerName: 'Ramesh K',
      customerPhone: phone,
      brand: 'Redmi',
      model: 'Note 12',
      statusToken: token,
    );

late List<String> _opened;
late List<String> _copied;

Future<InMemoryServiceStore> _pump(
  WidgetTester tester,
  RatingPageState state,
  ServiceOrder job,
  Future<void> Function(BuildContext context) onTap, {
  Map<AfterStep, AfterDo> after = const {},
}) async {
  _opened = [];
  _copied = [];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/url_launcher'),
    (call) async {
      if (call.method == 'launch') {
        _opened.add((call.arguments as Map)['url'] as String);
      }
      return true;
    },
  );
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      _copied.add((call.arguments as Map)['text'] as String);
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  final store = InMemoryServiceStore(seed: [job]);
  final settings = InMemorySettingsStore();
  for (final e in after.entries) {
    await settings.setAfterSaving(e.key, e.value);
  }
  addTearDown(store.dispose);
  addTearDown(settings.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<StatusPageHost>.value(value: _Host(state)),
        ChangeNotifierProvider<ServiceRepository>.value(value: store),
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => onTap(context),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
  return store;
}

String _words(String url) => Uri.parse(url).queryParameters['text'] ?? '';

void main() {
  const link = 'https://demo.web.app/status/$_token';

  testWidgets('after a new repair the message carries the link', (t) async {
    final job = _job();
    await _pump(t, RatingPageState.up, job, (c) => offerAfterNewRepair(c, job));
    expect(find.text('WhatsApp with status link'), findsOneWidget);
    await t.tap(find.byKey(const Key('after-save-whatsapp')));
    await t.pumpAndSettle();
    expect(_words(_opened.single), endsWith('See its status any time: $link'));
    expect(_words(_opened.single), contains('SRV-1042'));
  });

  // Settings > After saving (T2, owner, 30 Dec 2026).
  testWidgets('WhatsApp by itself opens it with no sheet, the link left out '
      'and the repair terms put in', (t) async {
    final job = _job();
    await _pump(
      t,
      RatingPageState.up,
      job,
      (c) => offerAfterNewRepair(c, job),
      after: const {
        AfterStep.repairPrint: AfterDo.off,
        AfterStep.repairWhatsApp: AfterDo.auto,
        AfterStep.repairLink: AfterDo.off,
        AfterStep.repairTerms: AfterDo.auto,
      },
    );
    final words = _words(_opened.single);
    expect(words, contains('SRV-1042'));
    expect(words, isNot(contains('/status/')));
    expect(words, contains(kStandardServiceTerms.first));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('after-new-repair')), findsNothing);
    expect(find.textContaining('Saved'), findsOneWidget);
  });

  testWidgets('print off: the sheet has only what is asked', (t) async {
    final job = _job();
    await _pump(
      t,
      RatingPageState.up,
      job,
      (c) => offerAfterNewRepair(c, job),
      after: const {AfterStep.repairPrint: AfterDo.off},
    );
    expect(find.byKey(const Key('after-save-print')), findsNothing);
    expect(find.byKey(const Key('after-save-whatsapp')), findsOneWidget);
    expect(_opened, isEmpty);
  });

  testWidgets('while the page is not up, the message goes without a link', (
    t,
  ) async {
    final job = _job();
    await _pump(
      t,
      RatingPageState.notPublished,
      job,
      (c) => offerAfterNewRepair(c, job),
    );
    expect(find.text('WhatsApp the customer'), findsOneWidget);
    await t.tap(find.byKey(const Key('after-save-whatsapp')));
    await t.pumpAndSettle();
    expect(_words(_opened.single), contains('SRV-1042'));
    expect(_words(_opened.single), isNot(contains('/status/')));
  });

  testWidgets('Send status link gives a job from before its code', (t) async {
    final job = _job(token: '');
    final store = await _pump(
      t,
      RatingPageState.up,
      job,
      (c) => sendStatusLink(c, job),
    );
    final token = store.byId('a')!.statusToken;
    expect(token, isNotEmpty);
    expect(
      _words(_opened.single),
      endsWith('https://demo.web.app/status/$token'),
    );
  });

  testWidgets('Send status link says why when nothing can be sent', (t) async {
    final job = _job(token: '');
    final store = await _pump(
      t,
      RatingPageState.unreachable,
      job,
      (c) => sendStatusLink(c, job),
    );
    expect(find.textContaining('No internet'), findsOneWidget);
    expect(_opened, isEmpty);
    expect(store.byId('a')!.statusToken, isEmpty);
  });

  testWidgets('with no number on the repair the message is copied', (t) async {
    final job = _job(phone: '');
    await _pump(t, RatingPageState.up, job, (c) => sendStatusLink(c, job));
    expect(_opened, isEmpty);
    expect(_copied.single, endsWith(link));
  });

  testWidgets('the owner types who is called, and can take it off', (t) async {
    final auth = AuthState();
    await auth.signInLocally(email: 'tech@shop.com', role: Role.staff);
    final settings = InMemorySettingsStore();
    addTearDown(auth.dispose);
    addTearDown(settings.dispose);
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthState>.value(value: auth),
          ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: [
                Builder(
                  builder: (c) => CallNumbersSection(
                    phones: c.watch<SettingsRepository>().settings.callPhones,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final uid = auth.user!.uid;
    expect(find.text('No number: owner is called'), findsOneWidget);
    Future<void> type(String who, String phone) async {
      await t.tap(find.byKey(Key('call-number-$who')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('supplier-number')), phone);
      await t.tap(find.byKey(const Key('supplier-number-save')));
      await t.pumpAndSettle();
    }

    await type(uid, '9000000003');
    await type('owner', '9000000002');
    expect(settings.settings.callPhones, {
      uid: '9000000003',
      'owner': '9000000002',
    });
    expect(find.text('No number: owner is called'), findsNothing);
    await type(uid, '');
    expect(settings.settings.callPhones, {'owner': '9000000002'});
  });
}
