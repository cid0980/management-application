// Take in a repair as the owner picked it (2026-12-17): does the phone work,
// the dead phone's shorter way through, and what is asked before Ready.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/app/checkup_watch.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/photo_uploader.dart';
import 'package:fm_shop/data/printing/documents.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/shop_photos.dart';
import 'package:fm_shop/domain/common/counters.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/service/intake_condition.dart';
import 'package:fm_shop/domain/service/repair_draft.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/service/service_detail_screen.dart';
import 'package:fm_shop/ui/screens/service/service_form_sheet.dart';
import 'package:fm_shop/ui/shell/phone_read_notice.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:provider/provider.dart';

import '../customer_pick.dart';
import '../folds.dart';

class _Camera implements PhotoUploader {
  @override
  bool get shootsInARow => false;

  @override
  Future<String?> uploadTaken(XFile file, {PhotoProgress? onProgress}) async =>
      null;
  var _n = 0;

  @override
  bool get isConfigured => true;

  @override
  Future<String?> pickAndUpload({
    required bool camera,
    PhotoProgress? onProgress,
  }) async {
    final url = 'fs://shops/s/photos/202612/${++_n}.jpg';
    PhotoBytes.instance.remember(
      url,
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
      ),
    );
    return url;
  }

  @override
  Future<int> pickManyAndUpload({
    required int limit,
    required Future<void> Function(String url) onEach,
    PhotoProgress? onProgress,
    PhotoCount? onCount,
  }) async => throw StateError('one photo at a time for Front and Back');
}

late InMemorySettingsStore settings;
late InMemoryDraftStore drafts;

Future<InMemoryServiceStore> show(
  WidgetTester tester,
  Widget screen, {
  List<ServiceOrder> seed = const [],
  PhotoUploader? photos,
  CheckupWatch? laptop,
  String lang = 'en',
  Size size = const Size(420, 3000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final service = InMemoryServiceStore(
    seed: seed,
    checklist: const ['Display OK'],
    counter: InMemoryCounter(),
    today: DateTime(2026, 3, 4),
  );
  final customers = InMemoryCustomerStore();
  final auth = AuthState();
  await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
  settings = InMemorySettingsStore();
  drafts = InMemoryDraftStore();
  for (final d in [service, customers, auth, settings]) {
    addTearDown(d.dispose);
  }
  // New each time: a kept key would keep the last screen too.
  final pages = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        ChangeNotifierProvider<ServiceRepository>.value(value: service),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        Provider<DraftStore>.value(value: drafts),
        if (photos != null) Provider<PhotoUploader>.value(value: photos),
        if (laptop != null)
          ChangeNotifierProvider<CheckupWatch>(create: (_) => laptop),
      ],
      child: MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorKey: pages,
        builder: (context, child) =>
            PhoneReadNotice(page: () => pages.currentContext, child: child!),
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return service;
}

const form = GreenWhiteForm(child: ServiceIntakeForm());

Finder k(String key) => find.byKey(Key(key));

Future<void> tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(k(key));
  await tester.pumpAndSettle();
  await tester.tap(k(key));
  await tester.pumpAndSettle();
}

Future<void> type(WidgetTester tester, String key, String text) async {
  await tester.ensureVisible(k(key));
  await tester.enterText(k(key), text);
  await tester.pumpAndSettle();
}

Future<void> photo(WidgetTester tester, String side) async {
  await tap(tester, 'intake-photo-$side-empty');
  await tap(tester, 'photo-take');
}

ServiceOrder deadJob({
  String model = '',
  String condition = kIntakeDead,
  num? finalPrice,
}) => ServiceOrder(
  id: 'a',
  orderNumber: 'SO-1043',
  customerName: 'Priya S',
  customerPhone: '9876543210',
  brand: 'Samsung',
  model: model,
  modelNotSure: model.isEmpty,
  condition: condition,
  lockType: kLockUnchecked,
  complaints: const ['Dead / no power'],
  estimatedPrice: 1500,
  finalPrice: finalPrice,
  technician: 'Suresh',
  status: 'In Progress',
  receivedAt: DateTime(2026, 3, 1),
  expectedCompletionAt: DateTime.now().add(const Duration(days: 2)),
);

void main() {
  testWidgets('Dead: only that answer stays, with Change; the phone boxes open '
      'with no IMEI, and Change brings the three back', (tester) async {
    await show(tester, form);
    await tap(tester, 'intake-dead');
    expect(k('intake-picked-dead'), findsOneWidget);
    expect(k('intake-works'), findsNothing);
    expect(k('intake-noDisplay'), findsNothing);
    expect(k('service-brand'), findsOneWidget);
    expect(k('service-model'), findsOneWidget);
    expect(k('service-imei'), findsNothing);
    expect(k('imei-scan'), findsNothing);
    expect(k('model-not-sure'), findsOneWidget);

    await tap(tester, 'intake-change');
    expect(k('intake-works'), findsOneWidget);
    await tap(tester, 'intake-works');
    expect(k('service-imei'), findsOneWidget);
    // A phone that works can be looked at: "Not sure" is not offered.
    expect(k('model-not-sure'), findsNothing);
  });

  testWidgets('the issue and the lock follow the answer, and go back with it', (
    tester,
  ) async {
    await show(tester, form);
    bool issue(String c) =>
        tester.widget<FilterChip>(k('option-complaint-$c')).selected;
    bool lock(String l) =>
        tester.widget<ChoiceChip>(k('option-lock-$l')).selected;

    await tap(tester, 'intake-dead');
    await tap(tester, 'step-1');
    expect(find.text('Dead when received'), findsOneWidget);
    expect(issue('Dead / no power'), isTrue);
    expect(lock(kLockUnchecked), isTrue);

    await tap(tester, 'step-0');
    await tap(tester, 'intake-change');
    await tap(tester, 'intake-noDisplay');
    await tap(tester, 'step-1');
    expect(find.text('No display when received'), findsOneWidget);
    expect(issue('Dead / no power'), isFalse);
    expect(issue('Display broken'), isTrue);

    await tap(tester, 'step-0');
    await tap(tester, 'intake-change');
    await tap(tester, 'intake-works');
    await tap(tester, 'step-1');
    expect(k('intake-untested'), findsNothing);
    expect(issue('Display broken'), isFalse);
    expect(k('option-lock-$kLockUnchecked'), findsNothing);
    expect(lock('None'), isTrue);
  });

  testWidgets('an issue picked by a person stays when the answer changes', (
    tester,
  ) async {
    await show(tester, form);
    await tap(tester, 'intake-works');
    await tap(tester, 'step-1');
    await tap(tester, 'option-complaint-Display broken');
    await tap(tester, 'step-0');
    await tap(tester, 'intake-change');
    await tap(tester, 'intake-noDisplay');
    await tap(tester, 'intake-change');
    await tap(tester, 'intake-works');
    await tap(tester, 'step-1');
    expect(
      tester.widget<FilterChip>(k('option-complaint-Display broken')).selected,
      isTrue,
    );
  });

  testWidgets('issues, lock, what was left, the notes, photos last', (
    tester,
  ) async {
    await show(tester, form, photos: _Camera());
    await tap(tester, 'intake-dead');
    await tap(tester, 'step-1');
    final tops = [
      for (final key in [
        'service-complaintFind',
        'service-lockType',
        'service-lockValue',
        'option-accessory-SIM card',
        'service-complaintNotes',
        'intake-photo-strip',
      ])
        tester.getTopLeft(k(key)).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
  });

  testWidgets('a dead phone is saved with Not sure, and only with its front '
      'and back photos', (tester) async {
    final store = await show(tester, form, photos: _Camera());
    await addCustomer(tester, 'service', phone: '9876543210');
    await tap(tester, 'intake-dead');
    await type(tester, 'service-brand', 'Samsung');
    await tap(tester, 'model-not-sure');
    await tap(tester, 'step-2');
    await type(tester, 'service-estimatedPrice', '1500');
    await tap(tester, 'service-save');
    // Taken to the step with the photos, which say what is missing.
    expect(store.orders, isEmpty);
    expect(k('repair-step-title-1'), findsOneWidget);
    expect(find.text('A photo of the front is needed'), findsOneWidget);
    expect(find.text('A photo of the back is needed'), findsOneWidget);

    await photo(tester, 'front');
    expect(k('intake-photo-front'), findsOneWidget);
    await photo(tester, 'back');
    await tap(tester, 'step-2');
    await tap(tester, 'service-save');
    final o = store.orders.single;
    expect(o.condition, kIntakeDead);
    expect((o.model, o.modelNotSure, o.imei), ('', true, ''));
    expect(o.lockType, kLockUnchecked);
    expect(o.complaints, ['Dead / no power']);
    expect(o.photos, [o.frontPhoto, o.backPhoto]);
    expect(o.frontPhoto, isNot(o.backPhoto));
    expect(o.frontPhoto, isNotEmpty);
    expect(
      settings.settings.list(OptionKind.lockTypes).contains(kLockUnchecked),
      isFalse,
    );
  });

  testWidgets('a removed front photo is asked for again', (tester) async {
    await show(tester, form, photos: _Camera());
    await tap(tester, 'intake-dead');
    await tap(tester, 'step-1');
    await photo(tester, 'front');
    expect(k('intake-photo-front-empty'), findsNothing);
    await tap(tester, 'intake-photo-front-remove');
    expect(k('intake-photo-front-empty'), findsOneWidget);
  });

  testWidgets('not answered: Save goes back to the question', (tester) async {
    final store = await show(tester, form);
    await tap(tester, 'step-2');
    await tap(tester, 'service-save');
    expect(store.orders, isEmpty);
    expect(k('repair-step-title-0'), findsOneWidget);
    expect(find.text('Say whether the phone works'), findsOneWidget);
  });

  testWidgets('the answer comes back with the draft', (tester) async {
    await show(tester, form);
    await tap(tester, 'intake-noDisplay');
    await tap(tester, 'model-not-sure');
    final kept = (await drafts.list(kRepairDraftPrefix)).single;
    expect(kept.values['condition'], kIntakeNoDisplay);
    expect(kept.values['modelNotSure'], isTrue);
    expect(kept.values['autoIssue'], 'Display broken');
  });

  testWidgets('an old job, from before the question, is edited without it', (
    tester,
  ) async {
    await show(
      tester,
      GreenWhiteForm(
        child: ServiceIntakeForm(
          existing: deadJob(condition: '', model: 'A16'),
        ),
      ),
    );
    expect(k('service-condition'), findsNothing);
    expect(k('service-brand'), findsOneWidget);
    expect(k('service-imei'), findsOneWidget);
  });

  testWidgets('left to pay, and the shop\'s part folded with what is inside', (
    tester,
  ) async {
    await show(tester, form);
    await tap(tester, 'step-2');
    expect(k('service-leftToPay'), findsNothing);
    await type(tester, 'service-estimatedPrice', '2600');
    await type(tester, 'service-advancePaid', '500');
    expect(tester.widget<Text>(k('service-leftToPay')).data, '₹2,100');
    expect(find.text('How the advance was paid'), findsOneWidget);
    // Closed until tapped.
    expect(k('service-rawMaterialCost'), findsNothing);
    expect(k('service-technician'), findsNothing);
    expect(k('service-receivedAt'), findsNothing);
    await tap(tester, 'repair-fold-costs');
    await type(tester, 'service-rawMaterialCost', '1500');
    await tap(tester, 'repair-fold-costs');
    expect(find.text('Costs ₹1,500 · profit ₹1,100'), findsOneWidget);
    await tap(tester, 'repair-fold-technician');
    expect(k('service-technician'), findsOneWidget);
    await tap(tester, 'repair-fold-cameIn');
    expect(k('service-receivedAt'), findsOneWidget);
  });

  testWidgets('a customer who came before: their last repair, and See', (
    tester,
  ) async {
    await show(
      tester,
      form,
      seed: [
        ServiceOrder(
          id: 'old',
          orderNumber: 'SO-9',
          customerPhone: '9876543210',
          brand: 'Samsung',
          model: 'Galaxy A16',
          complaints: const ['Display broken'],
          status: 'Completed',
          receivedAt: DateTime(2026, 2, 1),
        ),
      ],
    );
    expect(k('earlier-repairs'), findsNothing);
    await addCustomer(tester, 'service', phone: '9876543210');
    expect(find.textContaining('Samsung Galaxy A16'), findsOneWidget);
    await tap(tester, 'earlier-repairs-see');
    expect(find.textContaining('SO-9'), findsOneWidget);
  });

  group('once it turns on', () {
    const page = ServiceDetailScreen(id: 'a');

    testWidgets('one small line; Add fills it in and the line goes', (
      tester,
    ) async {
      final store = await show(tester, page, seed: [deadJob()]);
      expect(k('missing-details'), findsOneWidget);
      expect(find.text('Still missing: Model, IMEI, Lock'), findsOneWidget);
      await tap(tester, 'missing-details-add');
      await type(tester, 'fill-model', 'Galaxy A16');
      await type(tester, 'fill-imei', '356789104523871');
      await tap(tester, 'option-fill-lock-PIN');
      await type(tester, 'fill-code', '4821');
      await tap(tester, 'fill-save');
      final o = store.byId('a')!;
      expect((o.model, o.modelNotSure), ('Galaxy A16', false));
      expect(o.imei, '356789104523871');
      expect((o.lockType, o.lockValue), ('PIN', '4821'));
      // It is still a phone that came in dead.
      expect(o.condition, kIntakeDead);
      expect(k('missing-details'), findsNothing);
    });

    testWidgets('a short IMEI is refused in the sheet', (tester) async {
      final store = await show(tester, page, seed: [deadJob()]);
      await tap(tester, 'missing-details-add');
      await type(tester, 'fill-imei', '12345');
      await tap(tester, 'fill-save');
      expect(k('fill-save'), findsOneWidget);
      expect(store.byId('a')!.imei, '');
    });

    testWidgets('Mark ready asks first; "anyway" marks it', (tester) async {
      final store = await show(tester, page, seed: [deadJob()]);
      await tap(tester, 'mark-ready');
      expect(find.text('Before you mark it Ready'), findsOneWidget);
      expect(store.byId('a')!.status, 'In Progress');
      await tap(tester, 'ready-anyway');
      expect(store.byId('a')!.status, 'Ready');
    });

    testWidgets('closing the question leaves the job as it was', (
      tester,
    ) async {
      final store = await show(tester, page, seed: [deadJob()]);
      await tap(tester, 'mark-ready');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.status, 'In Progress');
    });

    testWidgets('typed in from the question, it goes on to Ready', (
      tester,
    ) async {
      final store = await show(tester, page, seed: [deadJob()]);
      await tap(tester, 'mark-ready');
      await tap(tester, 'ready-type-in');
      await type(tester, 'fill-model', 'Galaxy A16');
      await type(tester, 'fill-imei', '356789104523871');
      await tap(tester, 'option-fill-lock-None');
      await tap(tester, 'fill-save');
      final o = store.byId('a')!;
      expect(o.status, 'Ready');
      expect(o.imei, '356789104523871');
    });

    testWidgets('the status list asks too; a phone that worked is not asked', (
      tester,
    ) async {
      final store = await show(tester, page, seed: [deadJob()]);
      await tap(tester, 'repair-more');
      await tap(tester, 'more-status');
      await tap(tester, 'status-Ready');
      expect(k('ready-anyway'), findsOneWidget);
      expect(store.byId('a')!.status, 'In Progress');

      final other = await show(
        tester,
        page,
        seed: [deadJob(condition: kIntakeWorks, model: 'A16')],
      );
      expect(k('missing-details'), findsNothing);
      expect(k('found-after'), findsNothing);
      await tap(tester, 'mark-ready');
      expect(other.byId('a')!.status, 'Ready');
    });

    testWidgets('a fault found later: the new price waits for the customer', (
      tester,
    ) async {
      final store = await show(tester, page, seed: [deadJob()]);
      await tap(tester, 'add-fault');
      await tap(tester, 'fault-save');
      expect(find.text('Pick what else is wrong'), findsOneWidget);
      await tap(tester, 'option-fault-Display broken');
      await type(tester, 'fault-price', '2500');
      await tap(tester, 'fault-save');
      final o = store.byId('a')!;
      expect(o.complaints, ['Dead / no power', 'Display broken']);
      expect(o.estimatedPrice, 2500);
      expect(o.status, 'Awaiting Customer Approval');
    });

    testWidgets('no new price: the fault is added and the work goes on', (
      tester,
    ) async {
      final store = await show(tester, page, seed: [deadJob()]);
      await tap(tester, 'add-fault');
      await tap(tester, 'option-fault-Display broken');
      await tap(tester, 'fault-save');
      final o = store.byId('a')!;
      expect(o.complaints, hasLength(2));
      expect((o.estimatedPrice, o.status), (1500, 'In Progress'));
    });
  });

  test('the job card says what could not be tested, only for such a phone', () {
    expect(untestedNote(deadJob())!.$1, 'Dead when received.');
    expect(
      untestedNote(deadJob(condition: kIntakeNoDisplay))!.$1,
      'No display when received.',
    );
    expect(untestedNote(deadJob(condition: kIntakeWorks)), isNull);
    expect(untestedNote(deadJob(condition: '')), isNull);
  });

  for (final lang in ['en', 'ta', 'hi']) {
    for (final width in [320.0, 360.0]) {
      testWidgets('$lang at $width: every step, sheet and the job page fit', (
        tester,
      ) async {
        await show(
          tester,
          form,
          lang: lang,
          size: Size(width, 3000),
          photos: _Camera(),
        );
        expect(tester.takeException(), isNull);
        for (final c in ['works', 'noDisplay', 'dead']) {
          await tap(tester, 'intake-$c');
          expect(tester.takeException(), isNull);
          await tap(tester, 'step-1');
          expect(tester.takeException(), isNull);
          await tap(tester, 'step-0');
          if (c != 'dead') await tap(tester, 'intake-change');
        }
        await tap(tester, 'step-2');
        await type(tester, 'service-estimatedPrice', '125000');
        await type(tester, 'service-advancePaid', '25000');
        expect(tester.takeException(), isNull);
        for (final f in ['technician', 'costs', 'cameIn']) {
          await tap(tester, 'repair-fold-$f');
          expect(tester.takeException(), isNull);
        }

        await show(
          tester,
          const ServiceDetailScreen(id: 'a'),
          lang: lang,
          size: Size(width, 3000),
          seed: [deadJob()],
        );
        await openFolds(tester);
        expect(tester.takeException(), isNull);
        await tap(tester, 'missing-details-add');
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        await tap(tester, 'add-fault');
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();
        await tap(tester, 'mark-ready');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
