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
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/printing/documents.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/shop_photos.dart';
import 'package:fm_shop/domain/common/counters.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/service/intake_condition.dart';
import 'package:fm_shop/domain/service/repair_draft.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/service/service_detail_screen.dart';
import 'package:fm_shop/ui/screens/service/service_form_sheet.dart';
import 'package:fm_shop/ui/shell/phone_read_notice.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:fm_shop/ui/widgets/form_steps.dart' show FormBackCircle;
import 'package:fm_shop/ui/widgets/typing_to_top.dart' show kRoomAboveBox;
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
  List<SecondHandDevice>? stock,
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
  final phones = stock == null ? null : InMemorySecondHandStore(seed: stock);
  if (phones != null) addTearDown(phones.dispose);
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
        if (phones != null)
          ChangeNotifierProvider<SecondHandRepository>.value(value: phones),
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

const form = GreenWhiteForm(calm: true, child: ServiceIntakeForm());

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

/// The price asked at Ready when none is set (owner, 2026-12-24).
Future<void> chargeAtReady(WidgetTester tester) async {
  final box = find.byKey(const Key('charge-amount'));
  if (box.evaluate().isEmpty) return;
  await tester.enterText(box, '1500');
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('charge-set')));
  await tester.pumpAndSettle();
}

void main() {
  // Flow review #9: the shop's own phone goes to the bench through Send to
  // repair on its page, not as a customer's job. The form says so.
  testWidgets('an IMEI that is a stock phone is said in one plain line', (
    tester,
  ) async {
    await show(
      tester,
      form,
      stock: const [
        SecondHandDevice(
          id: 'mine',
          brand: 'Vivo',
          model: 'Y21',
          imei: '354879104523681',
          askingPrice: 9500,
        ),
      ],
    );
    await tap(tester, 'intake-works');
    await type(tester, 'service-imei', '354879104523681');
    expect(k('imei-is-shop-phone'), findsOneWidget);
    await type(tester, 'service-imei', '861234509876543');
    expect(k('imei-is-shop-phone'), findsNothing);
  });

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
    expect(
      [lock('PIN'), lock('Pattern'), lock('Password')],
      [false, false, false],
    );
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

  testWidgets('only PIN, Pattern and Password are offered; an old repair '
      'keeps its own (owner, 2026-12-29)', (tester) async {
    await show(tester, form);
    await tap(tester, 'intake-works');
    await tap(tester, 'step-1');
    for (final l in ['PIN', 'Pattern', 'Password']) {
      expect(k('option-lock-$l'), findsOneWidget);
    }
    for (final l in ['None', 'Other', 'Fingerprint', 'Face Unlock']) {
      expect(k('option-lock-$l'), findsNothing);
    }
    expect(k('new-lock'), findsNothing);

    final old = deadJob(
      condition: '',
      model: 'A16',
    ).copyWith(lockType: 'Fingerprint', lockValue: '4821');
    await show(
      tester,
      GreenWhiteForm(
        key: const Key('old-repair'),
        calm: true,
        child: ServiceIntakeForm(existing: old),
      ),
      seed: [old],
    );
    await tap(tester, 'step-1');
    expect(
      tester.widget<ChoiceChip>(k('option-lock-Fingerprint')).selected,
      isTrue,
    );
    expect(k('option-lock-Face Unlock'), findsNothing);
  });

  testWidgets('what was left with the phone is picked in a small form; Cancel '
      'changes nothing (owner, 2026-12-29)', (tester) async {
    final job = deadJob().copyWith(accessories: const ['Charger']);
    final store = await show(
      tester,
      GreenWhiteForm(calm: true, child: ServiceIntakeForm(existing: job)),
      seed: [job],
    );
    await tap(tester, 'step-1');
    expect(find.text('Charger'), findsOneWidget);
    expect(k('option-accessory-SIM card'), findsNothing);
    await tap(tester, 'service-accessories');
    expect(
      tester.widget<FilterChip>(k('option-accessory-Charger')).selected,
      isTrue,
    );
    await tap(tester, 'option-accessory-SIM card');
    await tap(tester, 'small-form-cancel');
    expect(find.text('Charger'), findsOneWidget);
    await tap(tester, 'service-accessories');
    await tap(tester, 'option-accessory-SIM card');
    await tap(tester, 'accessory-done');
    expect(find.text('Charger, SIM card'), findsOneWidget);
    // Taken off again, all of it: the save clears it too.
    await tap(tester, 'service-accessories');
    await tap(tester, 'option-accessory-SIM card');
    await tap(tester, 'option-accessory-Charger');
    await tap(tester, 'accessory-done');
    await tap(tester, 'step-2');
    await tap(tester, 'service-save');
    expect(store.byId('a')!.accessories, isEmpty);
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
        'service-lock-code',
        'service-accessories',
        'service-complaintNotes',
        'intake-photo-strip',
      ])
        tester.getTopLeft(k(key)).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
  });

  testWidgets('a new repair needs one photo, any side; one is enough (owner, '
      '2026-12-29)', (tester) async {
    final store = await show(tester, form, photos: _Camera());
    await addCustomer(tester, 'service', phone: '9876543210');
    await tap(tester, 'intake-dead');
    await type(tester, 'service-brand', 'Samsung');
    await tap(tester, 'model-not-sure');
    await tap(tester, 'step-2');
    await type(tester, 'service-estimatedPrice', '1500');
    await tap(tester, 'service-save');
    // Not saved: back on the photos' step, saying what is missing.
    expect(store.orders, isEmpty);
    expect(k('intake-photo-error'), findsOneWidget);
    expect(find.text('Add at least one photo of the phone'), findsWidgets);
    await photo(tester, 'back');
    expect(k('intake-photo-error'), findsNothing);
    await tap(tester, 'step-2');
    await tap(tester, 'service-save');
    final o = store.orders.single;
    expect(o.condition, kIntakeDead);
    expect((o.frontPhoto, o.backPhoto), ('', o.photos.single));
  });

  testWidgets('a phone that works needs one photo too, and an ordinary place '
      'clears the message', (tester) async {
    final store = await show(tester, form, photos: _Camera());
    await addCustomer(tester, 'service', phone: '9876543210');
    await tap(tester, 'intake-works');
    await type(tester, 'service-brand', 'Samsung');
    await type(tester, 'service-model', 'Galaxy A16');
    await type(tester, 'service-imei', '356789104523871');
    await tap(tester, 'step-1');
    await tap(tester, 'option-complaint-Not charging');
    await tap(tester, 'step-2');
    await type(tester, 'service-estimatedPrice', '900');
    await tap(tester, 'service-save');
    expect(store.orders, isEmpty);
    expect(k('intake-photo-error'), findsOneWidget);
    await tap(tester, 'intake-photo-empty-0');
    await tap(tester, 'photo-take');
    expect(k('intake-photo-error'), findsNothing);
    await tap(tester, 'step-2');
    await tap(tester, 'service-save');
    expect(store.orders.single.photos, hasLength(1));
  });

  testWidgets('an older repair with no photo still saves; one that has a '
      'photo keeps at least one', (tester) async {
    for (final photos in [
      <String>[],
      ['https://old.example/1.jpg'],
      ['fs://shops/s/photos/old/1.jpg'],
    ]) {
      final kept = photos.any((p) => p.startsWith('fs://'));
      final job = deadJob().copyWith(photos: photos);
      final store = await show(
        tester,
        GreenWhiteForm(calm: true, child: ServiceIntakeForm(existing: job)),
        seed: [job],
        photos: _Camera(),
      );
      await tap(tester, 'step-1');
      await type(tester, 'service-complaintNotes', 'Fell in water');
      if (kept) await tap(tester, 'intake-photo-0-remove');
      await tap(tester, 'step-2');
      await tap(tester, 'service-save');
      expect(store.byId('a')!.complaintNotes, kept ? '' : 'Fell in water');
      expect(k('intake-photo-error'), kept ? findsOneWidget : findsNothing);
    }
  });

  testWidgets('a dead phone keeps its front and back photos when they are '
      'taken', (tester) async {
    final store = await show(tester, form, photos: _Camera());
    await addCustomer(tester, 'service', phone: '9876543210');
    await tap(tester, 'intake-dead');
    await type(tester, 'service-brand', 'Samsung');
    await tap(tester, 'model-not-sure');
    await tap(tester, 'step-1');
    await photo(tester, 'front');
    expect(k('intake-photo-front'), findsOneWidget);
    await photo(tester, 'back');
    await tap(tester, 'step-2');
    await type(tester, 'service-estimatedPrice', '1500');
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

  testWidgets("step 1 asks how the phone is first, then whose it is, as Buy "
      'phone does (owner, 2026-12-22)', (tester) async {
    await show(tester, form);
    double y(String key) => tester.getTopLeft(k(key)).dy;
    expect(y('service-condition'), lessThan(y('repair-step-title-0')));
    expect(y('repair-step-title-0'), lessThan(y('service-customerSearch')));
    expect(k('repair-step-title-0'), findsOneWidget);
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

  testWidgets('editing a job: who did the outside work can be picked, and '
      'taken off again', (tester) async {
    final job = deadJob().copyWith(outsideLabourCost: 300);
    final store = await show(
      tester,
      GreenWhiteForm(calm: true, child: ServiceIntakeForm(existing: job)),
      seed: [job],
    );
    await settings.addOption(OptionKind.outsideLabour, 'Raju');
    await tester.pumpAndSettle();
    await tap(tester, 'step-2');
    await tap(tester, 'repair-fold-costs');
    await tap(tester, 'option-outside-person-Raju');
    expect(k('outside-person-picked'), findsOneWidget);
    await tap(tester, 'service-save');
    expect(store.byId('a')!.outsideLabourBy, 'Raju');
  });

  testWidgets('editing a job keeps the person it had, and a tap takes it off', (
    tester,
  ) async {
    final job = deadJob().copyWith(
      outsideLabourCost: 300,
      outsideLabourBy: 'Raju',
    );
    final store = await show(
      tester,
      GreenWhiteForm(calm: true, child: ServiceIntakeForm(existing: job)),
      seed: [job],
    );
    await tap(tester, 'step-2');
    await tap(tester, 'repair-fold-costs');
    expect(tester.widget<Text>(k('outside-person-picked')).data, 'Raju');
    await tap(tester, 'option-outside-person-Raju');
    expect(k('outside-person-picked'), findsNothing);
    await tap(tester, 'service-save');
    expect(store.byId('a')!.outsideLabourBy, '');
  });

  testWidgets('an old job, from before the question, is edited without it', (
    tester,
  ) async {
    await show(
      tester,
      GreenWhiteForm(
        calm: true,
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
    expect(find.text('Paid by'), findsOneWidget);
    // Closed until tapped. Who is on a new job is open, in sight (owner,
    // 2026-12-24).
    expect(k('service-rawMaterialCost'), findsNothing);
    expect(k('service-technician'), findsOneWidget);
    expect(k('service-receivedAt'), findsNothing);
    await tap(tester, 'repair-fold-costs');
    await type(tester, 'service-rawMaterialCost', '1500');
    await tap(tester, 'repair-fold-costs');
    expect(find.text('Costs ₹1,500 · profit ₹1,100'), findsOneWidget);
    await tap(tester, 'repair-fold-technician');
    expect(k('service-technician'), findsNothing);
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

  group('the same phone back again', () {
    // An earlier job on this customer's number, handed back and paid.
    ServiceOrder earlier() => ServiceOrder(
      id: 'old',
      orderNumber: 'SO-9',
      customerId: 'c-old',
      customerName: 'Priya S',
      customerPhone: '9876543210',
      brand: 'Samsung',
      model: 'Galaxy A16',
      imei: '356789104523871',
      lockType: 'PIN',
      lockValue: '4821',
      complaints: const ['Display broken'],
      complaintNotes: 'Dropped in water',
      photos: const ['fs://shops/s/photos/old/1.jpg'],
      estimatedPrice: 2500,
      finalPrice: 2500,
      advancePaid: 500,
      partsUsed: const [
        PartUse(productId: 'p1', name: 'Display', quantity: 1, unitCost: 1200),
      ],
      status: 'Completed',
      receivedAt: DateTime(2026, 2, 1),
      completedAt: DateTime(2026, 2, 3),
    );

    testWidgets('the card says so; See shows what was wrong, what was done '
        'and what it cost', (tester) async {
      await show(tester, form, seed: [earlier()]);
      await addCustomer(tester, 'service', phone: '9876543210');
      expect(find.text('Earlier repairs on this name: 1'), findsOneWidget);
      await tap(tester, 'earlier-repairs-see');
      expect(find.textContaining('SO-9'), findsOneWidget);
      expect(find.text('Notes: Dropped in water'), findsOneWidget);
      expect(find.text('Parts used: Display × 1'), findsOneWidget);
      expect(find.text('Charged ₹2,500'), findsOneWidget);
      expect(k('earlier-again-old'), findsOneWidget);
    });

    testWidgets('Repair this phone again fills the phone, its lock and its '
        'problems; the price is set fresh, the old photos kept on Skip, and '
        'the earlier job is left exactly as it was', (tester) async {
      final store = await show(
        tester,
        form,
        seed: [earlier()],
        photos: _Camera(),
      );
      final before = store.byId('old')!.toMap();
      await addCustomer(tester, 'service', phone: '9876543210');
      await tap(tester, 'earlier-repairs-see');
      await tap(tester, 'earlier-again-old');
      expect(k('repair-again-banner'), findsOneWidget);
      await tap(tester, 'intake-works');
      expect(
        tester.widget<TextField>(k('service-brand')).controller!.text,
        'Samsung',
      );
      expect(
        tester.widget<TextField>(k('service-model')).controller!.text,
        'Galaxy A16',
      );
      await tap(tester, 'step-1');
      expect(
        tester
            .widget<FilterChip>(k('option-complaint-Display broken'))
            .selected,
        isTrue,
      );
      // A new problem as well as the old one.
      await tap(tester, 'option-complaint-Not charging');
      expect(k('old-photos-line'), findsOneWidget);
      await tap(tester, 'old-photos-keep');
      expect(k('old-photos-line'), findsNothing);
      await tap(tester, 'step-2');
      // Nothing of the old money comes over.
      expect(
        tester.widget<TextField>(k('service-estimatedPrice')).controller!.text,
        isEmpty,
      );
      await type(tester, 'service-estimatedPrice', '900');
      await tap(tester, 'service-save');

      final fresh = store.orders.singleWhere((o) => o.id != 'old');
      expect(fresh.previousOrderId, 'old');
      expect(fresh.toMap()['previousOrderId'], 'old');
      expect(
        (fresh.brand, fresh.model, fresh.imei),
        ('Samsung', 'Galaxy A16', '356789104523871'),
      );
      expect((fresh.lockType, fresh.lockValue), ('PIN', '4821'));
      expect(fresh.complaints, ['Display broken', 'Not charging']);
      expect(fresh.photos, ['fs://shops/s/photos/old/1.jpg']);
      expect(fresh.estimatedPrice, 900);
      expect(fresh.advancePaid, 0);
      expect(fresh.finalPrice, isNull);
      expect(fresh.partsUsed, isEmpty);
      expect(fresh.warrantyDays, 0);
      expect(fresh.status, 'Received');
      expect(fresh.orderNumber, isNot('SO-9'));
      // The earlier job, its bill and its payments: untouched.
      expect(store.byId('old')!.toMap(), before);
    });

    testWidgets('Replace old photos takes them off, so new ones are taken', (
      tester,
    ) async {
      await show(tester, form, seed: [earlier()], photos: _Camera());
      await addCustomer(tester, 'service', phone: '9876543210');
      await tap(tester, 'earlier-repairs-see');
      await tap(tester, 'earlier-again-old');
      await tap(tester, 'intake-works');
      await tap(tester, 'step-1');
      await tap(tester, 'old-photos-replace');
      expect(k('old-photos-line'), findsNothing);
      final kept = (await drafts.list(kRepairDraftPrefix)).single;
      expect(kept.values['photos'], isEmpty);
      expect(kept.values['previousOrderId'], 'old');
    });

    testWidgets('editing a job only shows its earlier repairs: nothing to '
        'repair again from there', (tester) async {
      final now = ServiceOrder(
        id: 'new',
        orderNumber: 'SO-10',
        customerPhone: '9876543210',
        brand: 'Samsung',
        model: 'Galaxy A16',
        complaints: const ['Not charging'],
        estimatedPrice: 900,
        status: 'Received',
        previousOrderId: 'old',
        receivedAt: DateTime(2026, 3, 1),
        expectedCompletionAt: DateTime(2026, 3, 4),
      );
      await show(
        tester,
        GreenWhiteForm(calm: true, child: ServiceIntakeForm(existing: now)),
        seed: [earlier(), now],
      );
      expect(k('earlier-repairs'), findsOneWidget);
      expect(find.text('Earlier repairs on this name: 1'), findsNothing);
      await tap(tester, 'earlier-repairs-see');
      expect(k('earlier-again-old'), findsNothing);
      expect(k('repair-again-banner'), findsNothing);
    });

    test('the link is kept with the job, and a job without one is written '
        'as before', () {
      const linked = ServiceOrder(id: 'x', previousOrderId: 'old');
      expect(ServiceOrder.fromMap('x', linked.toMap()).previousOrderId, 'old');
      const plain = ServiceOrder(id: 'y');
      expect(plain.toMap().containsKey('previousOrderId'), isFalse);
      expect(ServiceOrder.fromMap('y', plain.toMap()).previousOrderId, '');
      expect(linked.copyWith(status: 'Ready').previousOrderId, 'old');
    });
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
      // What is charged is asked at Ready (owner, 2026-12-24).
      await chargeAtReady(tester);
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
      await chargeAtReady(tester);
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
      await chargeAtReady(tester);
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
        // Opening every fold scrolls to the bottom; on a long page (Tamil,
        // narrow) the note at the top is then out of reach of a plain find.
        await tester.ensureVisible(
          find.byKey(const Key('missing-details-add'), skipOffstage: false),
        );
        await tester.pumpAndSettle();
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

  // Owner, 2026-12-21: the repair form works like Buy phone. The box being
  // typed in goes to the top, so the choices under it show over the
  // keyboard; a lock with a code puts the cursor in its box.
  testWidgets('the box being typed in goes to the top of the repair form', (
    tester,
  ) async {
    await show(tester, form, size: const Size(400, 860));
    addTearDown(tester.view.resetViewInsets);
    await tap(tester, 'intake-works');
    final list = find.byWidgetPredicate(
      (w) =>
          w is ListView &&
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('repair-step-'),
    );
    for (final key in ['service-brand', 'service-model', 'service-imei']) {
      final box = k(key);
      await tester.ensureVisible(box);
      await tester.pumpAndSettle();
      await tester.showKeyboard(box);
      for (final up in [150.0, 380.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: up);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      final at = tester.getTopLeft(box).dy - tester.getTopLeft(list).dy;
      expect(at, lessThanOrEqualTo(kRoomAboveBox + 1), reason: key);
      expect(at, greaterThanOrEqualTo(-1), reason: key);
      FocusManager.instance.primaryFocus?.unfocus();
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
    }
  });

  testWidgets('picking PIN or Password opens a small form with the cursor in '
      'the code box; None and Pattern do not', (tester) async {
    await show(tester, form);
    await tap(tester, 'intake-works');
    await tap(tester, 'step-1');
    bool inCode() {
      final f = FocusManager.instance.primaryFocus;
      final box = find.descendant(
        of: k('service-lockValue'),
        matching: find.byType(EditableText),
      );
      return box.evaluate().isNotEmpty &&
          tester.widget<EditableText>(box).focusNode == f;
    }

    await tap(tester, 'option-lock-PIN');
    expect(inCode(), isTrue);
    TextInputType keys() => tester
        .widget<EditableText>(
          find.descendant(
            of: k('service-lockValue'),
            matching: find.byType(EditableText),
          ),
        )
        .keyboardType;
    // A PIN is numbers: the number keyboard (owner, 2026-12-22).
    expect(keys(), TextInputType.number);
    await tester.enterText(k('service-lockValue'), '4821');
    await tap(tester, 'lock-done');
    expect(find.text('4821'), findsOneWidget);
    // Cancel keeps the lock and its code (owner, 2026-12-29).
    await tap(tester, 'option-lock-Password');
    expect(inCode(), isTrue);
    expect(keys(), isNot(TextInputType.number));
    await tap(tester, 'small-form-cancel');
    expect(tester.widget<ChoiceChip>(k('option-lock-PIN')).selected, isTrue);
    expect(find.text('4821'), findsOneWidget);
    await tap(tester, 'option-lock-Pattern');
    expect(k('service-lock-code'), findsNothing);
    expect(k('service-lockValue'), findsNothing);
    // The picked one tapped again comes off: no lock, nothing asked.
    await tap(tester, 'option-lock-Pattern');
    expect(
      tester.widget<ChoiceChip>(k('option-lock-Pattern')).selected,
      isFalse,
    );
    expect(k('pattern-open'), findsNothing);
    expect(k('lock-no-code'), findsNothing);
    expect(k('service-lock-code'), findsNothing);
  });

  group('Next checks its own step first (owner, 2026-12-25)', () {
    testWidgets('a new repair: Next with nothing filled stays on the first '
        'step and says what is missing', (tester) async {
      await show(tester, form);
      expect(find.textContaining('Step 1 of 3'), findsOneWidget);
      await tap(tester, 'repair-next');
      expect(find.textContaining('Step 1 of 3'), findsOneWidget);
      expect(k('repair-step-title-1'), findsNothing);
      expect(find.text('Say whether the phone works'), findsOneWidget);
      expect(
        find.text('A customer is needed — pick one or add them'),
        findsOneWidget,
      );
      // What is missing on later steps is not said yet.
      expect(
        find.text('Say what is wrong with it — at least one complaint'),
        findsNothing,
      );
    });

    testWidgets('no customer: Next puts the cursor in the customer box, so '
        'the keyboard opens', (tester) async {
      final job = deadJob().copyWith(customerName: '', customerPhone: '');
      await show(
        tester,
        GreenWhiteForm(calm: true, child: ServiceIntakeForm(existing: job)),
        seed: [job],
      );
      await tap(tester, 'repair-next');
      expect(find.textContaining('Step 1 of 3'), findsOneWidget);
      final box = tester.widget<EditableText>(
        find.descendant(
          of: k('service-customerSearch'),
          matching: find.byType(EditableText),
        ),
      );
      expect(box.focusNode.hasFocus, isTrue);
    });

    testWidgets('the lock and issues step: Next waits for an issue', (
      tester,
    ) async {
      final job = deadJob().copyWith(complaints: const []);
      await show(
        tester,
        GreenWhiteForm(calm: true, child: ServiceIntakeForm(existing: job)),
        seed: [job],
      );
      await tap(tester, 'repair-next');
      expect(find.textContaining('Step 2 of 3'), findsOneWidget);
      await tap(tester, 'repair-next');
      expect(find.textContaining('Step 2 of 3'), findsOneWidget);
      expect(
        find.text('Say what is wrong with it — at least one complaint'),
        findsOneWidget,
      );
    });

    testWidgets('a job with every step filled goes through with Next', (
      tester,
    ) async {
      final job = deadJob();
      await show(
        tester,
        GreenWhiteForm(calm: true, child: ServiceIntakeForm(existing: job)),
        seed: [job],
      );
      await tap(tester, 'repair-next');
      expect(find.textContaining('Step 2 of 3'), findsOneWidget);
      await tap(tester, 'repair-next');
      expect(find.textContaining('Step 3 of 3'), findsOneWidget);
      expect(k('service-save'), findsOneWidget);
    });

    testWidgets('Back still goes back with nothing filled', (tester) async {
      final job = deadJob();
      await show(
        tester,
        GreenWhiteForm(calm: true, child: ServiceIntakeForm(existing: job)),
        seed: [job],
      );
      await tap(tester, 'repair-next');
      expect(find.textContaining('Step 2 of 3'), findsOneWidget);
      await tester.tap(find.byType(FormBackCircle).first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Step 1 of 3'), findsOneWidget);
    });
  });
}
