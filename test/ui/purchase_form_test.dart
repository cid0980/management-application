import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/ui/theme/label_above_border.dart';

import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/app/checkup_watch.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/label_repository.dart';
import 'package:fm_shop/data/offline_write.dart';
import 'package:fm_shop/data/photo_uploader.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/inventory/purchase_costing.dart';
import 'package:fm_shop/domain/inventory/purchase_draft.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/labels/intake_prefill.dart';
import 'package:fm_shop/domain/labels/label_target.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/settings/after_saving.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/second_hand/second_hand_form_sheet.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:fm_shop/ui/widgets/shake.dart';
import 'package:fm_shop/ui/screens/customers/customer_form_sheet.dart';
import 'package:fm_shop/domain/checkup/checkup_code.dart';
import 'package:fm_shop/ui/widgets/checkup_scan.dart';
import 'package:fm_shop/ui/widgets/issue_picker.dart';
import 'package:fm_shop/ui/widgets/field_help.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';
import 'package:fm_shop/ui/widgets/signature_pad.dart';
import 'package:fm_shop/ui/widgets/typing_to_top.dart' show kRoomAboveBox;

/// The form, driven the way staff drive it. These assert the rules the screen
/// is responsible for, not its looks: that Next and Save ask the same
/// validator, that the grade follows the checklist, that a returning seller
/// fills in with one tap, and that what is typed joins the shop's lists.

/// The stores the last pumped form was given, so a test can read what the
/// form did.
late InMemorySettingsStore lastSettings;
late InMemoryCustomerStore lastCustomers;
late InMemoryServiceStore lastService;
late RecordingPrintServer lastPrinter;

Future<InMemorySecondHandStore> pumpForm(
  WidgetTester tester, {
  DraftStore? drafts,
  Widget home = const PurchaseForm(),
  List<SecondHandDevice> seed = const [],
  PhotoUploader? photos,
  CheckupWatch? laptop,
  Locale? locale,
  Role role = Role.admin,
  bool labelsRefuse = false,
  InMemorySecondHandStore? store,
}) async {
  // Tall enough that a whole step is laid out at once. The ListView builds
  // lazily, so scrolling between fields would only test the scroll.
  tester.view.physicalSize = const Size(500, 6000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final repo = store ?? InMemorySecondHandStore(seed: seed);
  addTearDown(repo.dispose);
  final settingsStore = InMemorySettingsStore();
  addTearDown(settingsStore.dispose);
  lastSettings = settingsStore;
  final customers = InMemoryCustomerStore(
    seed: const [
      Customer(
        id: 'c-ramesh',
        name: 'Ramesh Kumar',
        phone: '9876543210',
        altPhone: '9123456780',
        idType: 'Aadhaar',
        idNumber: '4412',
      ),
    ],
  );
  addTearDown(customers.dispose);
  lastCustomers = customers;
  final targets = {
    LabelTargetKind.secondHand: LabelTargetBinding(
      snapshot: repo.labelSnapshot,
      attach: (id, number) => repo.attachLabel(id, number),
    ),
  };
  final labels = labelsRefuse
      ? _NoNumberLabels(targets: targets)
      : InMemoryLabelStore(targets: targets);
  addTearDown(labels.dispose);
  lastPrinter = RecordingPrintServer();
  final service = InMemoryServiceStore(seed: const []);
  addTearDown(service.dispose);
  lastService = service;
  final auth = AuthState();
  await auth.signInLocally(email: 'a@b.c', role: role);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsRepository>.value(value: settingsStore),
        ChangeNotifierProvider<SecondHandRepository>.value(value: repo),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<LabelRepository>.value(value: labels),
        ChangeNotifierProvider<ServiceRepository>.value(value: service),
        ChangeNotifierProvider<AuthState>.value(value: auth),
        Provider<PrintServer>.value(value: lastPrinter),
        Provider<DraftStore>.value(value: drafts ?? InMemoryDraftStore()),
        if (photos != null) Provider<PhotoUploader>.value(value: photos),
        if (laptop != null)
          ChangeNotifierProvider<CheckupWatch>.value(value: laptop),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: locale == null
            ? null
            : AppLocalizations.localizationsDelegates,
        supportedLocales: locale == null
            ? const [Locale('en', 'US')]
            : AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

/// The form is five steps, with optional fields folded away. Finds [finder]
/// the way a worker would: tap through the steps, opening each step's fold,
/// until it is on screen.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) return;
  for (var step = 0; step < 6; step++) {
    await tester.tap(find.byKey(Key('step-$step')));
    await tester.pumpAndSettle();
    if (finder.evaluate().isNotEmpty) return;
    final more = find.byKey(Key('more-$step'));
    if (more.evaluate().isNotEmpty) {
      await tester.ensureVisible(more);
      await tester.tap(more);
      await tester.pumpAndSettle();
      if (finder.evaluate().isNotEmpty) return;
    }
  }
}

Future<void> fill(WidgetTester tester, String field, String value) async {
  final finder = find.byKey(Key('purchase-$field'));
  await reveal(tester, finder);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
  await tester.pump();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await reveal(tester, find.text(text));
  await tester.ensureVisible(find.text(text).first);
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

/// Save without a label: one of the other ways to save, behind "...".
Future<void> saveOnly(WidgetTester tester) async {
  await tapKey(tester, 'form-more');
  await tapKey(tester, 'purchase-save-only');
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await reveal(tester, find.byKey(Key(key)));
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

/// The seller, the way staff choose one: search, then tap the match.
Future<void> pickSeller(WidgetTester tester, String query, String id) async {
  await fill(tester, 'sellerSearch', query);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('customer-$id')));
  await tester.pumpAndSettle();
}

/// A seller who is not on the books: type them, tap "+ Add", fill the rest.
Future<void> addSeller(
  WidgetTester tester, {
  required String typed,
  String name = '',
  String phone = '',
}) async {
  await fill(tester, 'sellerSearch', typed);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('add-customer')));
  await tester.pumpAndSettle();
  if (name.isNotEmpty) {
    await tester.enterText(find.byKey(const Key('purchase-new-name')), name);
  }
  if (phone.isNotEmpty) {
    await tester.enterText(find.byKey(const Key('purchase-new-phone')), phone);
  }
  await tester.tap(find.byKey(const Key('purchase-new-save')));
  await tester.pumpAndSettle();
  // A new seller has no ID on file: said with the tick (owner, 2026-12-24).
  // A test that types an ID still can; the ID then counts.
  final noId = find.byKey(const Key('purchase-no-id'));
  if (noId.evaluate().isNotEmpty) {
    await tester.ensureVisible(noId);
    await tester.tap(noId);
    await tester.pumpAndSettle();
  }
}

Future<void> step(WidgetTester tester, int n) async {
  await tester.tap(find.byKey(Key('step-$n')));
  await tester.pumpAndSettle();
}

/// Everything the counter requires, filled.
Future<void> fillValid(
  WidgetTester tester, {
  String brand = 'Honor',
  String model = 'Hot 30',
  String ram = '8GB',
  String rom = '128GB',
  String colour = '',
  String serial = '',
  String askingPrice = '9000',
}) async {
  await tapKey(tester, 'intake-works');
  await pickSeller(tester, 'rames', 'c-ramesh');
  await fill(tester, 'brand', brand);
  await fill(tester, 'model', model);
  await fill(tester, 'ram', ram);
  await fill(tester, 'rom', rom);
  if (colour.isNotEmpty) await fill(tester, 'colour', colour);
  if (serial.isNotEmpty) await fill(tester, 'serial', serial);
  await fill(tester, 'imei', '490154203237518');
  await fill(tester, 'purchasePrice', '6000');
  if (askingPrice.isNotEmpty) await fill(tester, 'askingPrice', askingPrice);
  await payInFull(tester);
  await tapKey(tester, 'photo-front');
  await sign(tester);
}

/// How the seller was paid, and "All" in the Amount paid now box: tapped, as
/// the counter has to (owner, 2026-12-29).
Future<void> payInFull(WidgetTester tester, {String method = 'Cash'}) async {
  await tapKey(tester, 'purchase-pay-$method');
  if (method != 'Split') await tapKey(tester, 'purchase-paid-all');
}

/// Split, in its small form over the page (owner, 2026-12-29).
Future<void> fillSplit(WidgetTester tester, String cash, String upi) async {
  await tapKey(tester, 'purchase-pay-Split');
  await fill(tester, 'splitCash', cash);
  await fill(tester, 'splitUpi', upi);
  await tapKey(tester, 'split-done');
}

/// The seller's second number and address, in their small form.
Future<void> fillMore(
  WidgetTester tester, {
  String? line,
  String? city,
  String? number,
}) async {
  await tapKey(tester, 'purchase-seller-more');
  if (number != null) await fill(tester, 'sellerAltPhone', number);
  if (line != null) await fill(tester, 'sellerAddress-line', line);
  if (city != null) await fill(tester, 'sellerAddress-city', city);
  await tapKey(tester, 'seller-more-done');
}

/// A 1x1 PNG, as the signing page would hand back.
const _signedPng =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

/// The seller signs (on the Declaration step).
Future<void> sign(WidgetTester tester) => tapKey(tester, 'signature-pad');

void main() {
  // Signing opens a full-screen pad; most tests only need it signed.
  setUp(() => SignatureField.debugSigner = (_) async => _signedPng);
  tearDown(() => SignatureField.debugSigner = null);

  group('the steps', () {
    testWidgets('the steps are the counter app order', (tester) async {
      await pumpForm(tester);
      expect(find.text('Step 1 of 6 · draft saved'), findsOneWidget);
      expect(find.text('Who sold it to you?'), findsOneWidget);
    });

    testWidgets('a repair before resale is picked from the issues list, '
        'not typed', (tester) async {
      await pumpForm(tester);
      final add = find.byKey(const Key('purchase-add-repair'));
      await reveal(tester, add);
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      // Nothing to type for what was done: only the find box and the row.
      expect(find.byKey(const Key('resale-repair-find')), findsOneWidget);
      await tester.tap(find.byKey(const Key('repair-add')));
      await tester.pumpAndSettle();
      expect(find.text('Say what was done'), findsOneWidget);
      await tester.tap(
        find.byKey(const Key('option-resale-repair-Display broken')),
      );
      await tester.enterText(find.byKey(const Key('repair-amount')), '1500');
      await tester.tap(find.byKey(const Key('repair-add')));
      await tester.pumpAndSettle();
      expect(find.text('Display broken'), findsWidgets);
    });

    testWidgets('a repair before resale starts with what the purchase '
        'found, and a fault already on a repair line is not picked again', (
      tester,
    ) async {
      await pumpForm(tester);
      // "Turns on, nothing to see": the display is broken.
      await tapKey(tester, 'intake-noDisplay');
      final add = find.byKey(const Key('purchase-add-repair'));
      Future<void> openRepair() async {
        await reveal(tester, add);
        await tester.ensureVisible(add);
        await tester.pumpAndSettle();
        await tester.tap(add);
        await tester.pumpAndSettle();
      }

      List<String> picked() => tester
          .widget<IssuePicker>(find.byKey(const Key('repair-description')))
          .picked;

      await openRepair();
      expect(picked(), ['Display broken']);
      await tester.enterText(find.byKey(const Key('repair-amount')), '1500');
      await tester.tap(find.byKey(const Key('repair-add')));
      await tester.pumpAndSettle();
      expect(find.text('Display broken'), findsWidgets);

      // A second repair: the display is on a repair line already.
      await openRepair();
      expect(picked(), isEmpty);
    });

    testWidgets('an empty form saves nothing and goes back to the seller', (
      tester,
    ) async {
      final store = await pumpForm(tester);
      await saveOnly(tester);
      expect(store.devices, isEmpty);
      expect(find.text('Who sold it to you?'), findsOneWidget);
      expect(find.textContaining("seller's name is needed"), findsWidgets);
    });

    testWidgets('a "new" seller on a number already in the book is refused '
        '(FM #9)', (tester) async {
      await pumpForm(tester);
      // 9123456780 is Ramesh Kumar's second number.
      await addSeller(tester, typed: 'Seller Probe', phone: '9123456780');
      expect(find.textContaining('Already in the book as'), findsOneWidget);
      expect(lastCustomers.customers, hasLength(1));
    });

    testWidgets('Next checks only the step on screen', (tester) async {
      await pumpForm(tester);
      // Nothing red before anyone has tried.
      expect(find.textContaining("seller's name is needed"), findsNothing);
      await tester.tap(find.byKey(const Key('wizard-next')));
      await tester.pumpAndSettle();
      expect(find.textContaining("seller's name is needed"), findsOneWidget);
      expect(find.text('Step 1 of 6 · draft saved'), findsOneWidget);

      expect(find.text('Say whether the phone works'), findsOneWidget);

      await tapKey(tester, 'intake-works');
      await addSeller(tester, typed: 'Priya S', phone: '9000012345');
      await tester.tap(find.byKey(const Key('wizard-next')));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 6 · draft saved'), findsOneWidget);
      // The phone step has not been tried yet, so no "Brand is needed".
      expect(find.text('Brand is needed'), findsNothing);
    });

    testWidgets('optional fields stay folded until asked for', (tester) async {
      await pumpForm(tester);
      await step(tester, 1);
      expect(find.byKey(const Key('purchase-imei')), findsOneWidget);
      expect(find.byKey(const Key('purchase-colour')), findsNothing);
      await tester.tap(find.byKey(const Key('more-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('purchase-colour')), findsOneWidget);
    });

    testWidgets('the fold is one Colour line that shows the colour picked', (
      tester,
    ) async {
      // Board B (owner, 2026-12-21): "Colour", no "Add more
      // details", and once closed it says which colour was picked.
      await pumpForm(tester);
      await step(tester, 1);
      final line = find.byKey(const Key('more-1'));
      expect(
        find.descendant(of: line, matching: find.text('Colour')),
        findsOneWidget,
      );
      // Never the word "optional" (owner, 2026-12-29).
      expect(find.text('optional'), findsNothing);
      expect(find.text('Add more details'), findsNothing);
      expect(find.byKey(const Key('purchase-colour-picked')), findsNothing);
      await tester.ensureVisible(line);
      await tester.tap(line);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('purchase-colour')), 'Black');
      await tester.pumpAndSettle();
      // Open, the box says it: not the line too.
      expect(find.byKey(const Key('purchase-colour-picked')), findsNothing);
      await tester.ensureVisible(line);
      await tester.tap(line);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('purchase-colour')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('purchase-colour-picked')),
          matching: find.text('Black'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('models wait for a brand', (tester) async {
      await pumpForm(tester);
      await step(tester, 1);
      expect(
        find.text('Choose the brand first to see its models'),
        findsOneWidget,
      );
      await fill(tester, 'brand', 'Apple');
      await fill(tester, 'model', 'iph');
      await tester.pumpAndSettle();
      expect(
        find.text('Choose the brand first to see its models'),
        findsNothing,
      );
      expect(find.byKey(const Key('option-model-iPhone 11')), findsOneWidget);
    });
  });

  group('saving', () {
    testWidgets('a complete purchase saves, A-grade with nothing marked', (
      tester,
    ) async {
      final store = await pumpForm(tester);
      await fillValid(tester, brand: 'Samsung', model: 'Galaxy A54');
      await saveOnly(tester);

      final saved = store.devices.single;
      expect(saved.brand, 'Samsung');
      expect(saved.ram, '8GB');
      expect(saved.rom, '128GB');
      expect(saved.title, 'Samsung Galaxy A54 8GB/128GB');
      expect(saved.imei, '490154203237518');
      expect(saved.costing.expectedProfit, 3000);
      expect(saved.grade, 'A');
      // Today, without anyone having to say so.
      expect(saved.purchasedAt, isNotNull);
      expect(saved.isSellable, isTrue);
    });

    testWidgets('a front photo is required — a listing without one is not a '
        'listing', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await tapKey(tester, 'photo-front'); // tapped again: still there
      // Remove it.
      await tester.tap(find.byKey(const Key('photo-front-remove')));
      await tester.pumpAndSettle();
      await saveOnly(tester);

      expect(store.devices, isEmpty);
      expect(find.text('A front view of the device is needed'), findsWidgets);
    });

    testWidgets('an iPhone is not saved without its serial', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester, brand: 'Apple', model: 'iPhone 12');
      await saveOnly(tester);
      expect(store.devices, isEmpty);
      expect(
        find.text('The serial number is needed for an iPhone'),
        findsWidgets,
      );

      await fill(tester, 'serial', 'F2LX1234');
      await saveOnly(tester);
      expect(store.devices, hasLength(1));
    });

    testWidgets('After saving, label off: Save prints nothing, and the label '
        'is in More', (tester) async {
      final store = await pumpForm(tester);
      await lastSettings.setAfterSaving(AfterStep.boughtLabel, AfterDo.off);
      await tester.pumpAndSettle();
      await fillValid(tester);
      expect(find.text('Save & print label'), findsNothing);
      await tapText(tester, 'Save');
      expect(store.devices, hasLength(1));
      expect(lastPrinter.jobs, isEmpty);
    });

    testWidgets('Save & print label saves, then assigns and prints a label', (
      tester,
    ) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await tapText(tester, 'Save & print label');

      expect(store.devices.single.labelNumber, isNotNull);
      expect(lastPrinter.jobs, hasLength(1));
      expect(lastPrinter.jobs.single.number, store.devices.single.labelNumber);
    });

    // The shop (24 Dec): Save & print printed nothing and said nothing when
    // the sticker number could not be given; the form stayed open.
    // Before, the refusal was thrown out of the save: the test fails on it.
    // What the form then says is checked on the repair page (service_test).
    testWidgets('Save & print with no number to give: the phone is saved '
        'and the form closes, nothing thrown', (tester) async {
      final store = await pumpForm(tester, labelsRefuse: true);
      await fillValid(tester);
      await tapText(tester, 'Save & print label');

      expect(store.devices, hasLength(1));
      expect(lastPrinter.jobs, isEmpty);
      expect(find.byType(PurchaseForm), findsNothing);
    });

    Finder aFault() => find
        .byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith(
                'option-stock-complaint-',
              ),
        )
        .first;

    testWidgets('"Send to repair" saves the phone, then makes a '
        'real job in Repairs for it', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await tapText(tester, 'Send to repair');
      // Asked as the switch is turned on, not after Save (owner, 30 Dec):
      // what is wrong, who, by when.
      expect(find.byKey(const Key('stock-send')), findsOneWidget);
      await tester.tap(aFault());
      await tester.tap(find.byKey(const Key('stock-send')));
      await tester.pumpAndSettle();
      expect(store.devices, isEmpty);
      // One line says what was picked; it opens again to change it.
      await tapKey(tester, 'purchase-bench-line');
      expect(find.byKey(const Key('stock-send')), findsOneWidget);
      await tester.tap(find.byKey(const Key('stock-send')));
      await tester.pumpAndSettle();
      await saveOnly(tester);
      // Not asked a second time.
      expect(find.byKey(const Key('stock-send')), findsNothing);

      final phone = store.devices.single;
      expect(phone.isBeingRepaired, isTrue);
      expect(phone.isSellable, isFalse);
      // A job in Repairs, tied to the phone, not just a flag on it.
      final job = lastService.orders.single;
      expect(job.stockDeviceId, phone.id);
      expect(job.isShopStock, isTrue);
      expect(job.complaints, isNotEmpty);
    });

    testWidgets('closing the repair step leaves the switch off: the phone is '
        'saved in stock, with no job', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await tapText(tester, 'Send to repair');
      expect(find.byKey(const Key('stock-send')), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('purchase-bench-line')), findsNothing);
      await saveOnly(tester);

      expect(store.devices.single.isBeingRepaired, isFalse);
      expect(store.devices.single.isSellable, isTrue);
      expect(lastService.orders, isEmpty);
    });

    testWidgets('"Paid now" over the price is said while it is typed', (
      tester,
    ) async {
      await pumpForm(tester);
      const words = 'Paid now cannot be more than the price';
      await fill(tester, 'paidNow', '5000');
      // No price yet: nothing to compare it with.
      expect(find.text(words), findsNothing);
      await fill(tester, 'purchasePrice', '1000');
      expect(find.text(words), findsOneWidget);
      await fill(tester, 'paidNow', '1000');
      expect(find.text(words), findsNothing);
    });

    // Owner, 2026-12-29: one box, "Amount paid now", in place of "All of it"
    // and "Part".
    testWidgets('Amount paid now starts empty and is asked for; All puts the '
        'whole price in', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await fill(tester, 'paidNow', '');
      await saveOnly(tester);
      expect(store.devices, isEmpty);
      expect(find.text('Type how much was paid now'), findsWidgets);
      await tapKey(tester, 'purchase-paid-all');
      expect(find.byKey(const Key('purchase-balance')), findsNothing);
      await saveOnly(tester);
      expect(store.devices.single.paidToSeller, 6000);
      expect(store.devices.single.owedToSeller, 0);
    });

    testWidgets('a draft kept with "All of it" opens with the price in the '
        'box', (tester) async {
      final drafts = InMemoryDraftStore();
      final key = '${kPurchaseDraftPrefix}old';
      await drafts.write(key, {
        'purchasePrice': '7000',
        'payMethod': 'Cash',
        'paidChoice': 'all',
        'paidNow': '',
      });
      await pumpForm(
        tester,
        drafts: drafts,
        home: PurchaseForm(draft: key),
      );
      await step(tester, 3);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('purchase-paidNow')))
            .controller!
            .text,
        '7,000',
      );
      expect(find.byKey(const Key('purchase-balance')), findsNothing);
    });

    group('split payment', () {
      // Owner, 2026-12-21: part cash, part UPI. Saved as two payments, one
      // each way, so the cash book and Money out count each in its place.
      testWidgets('cash and UPI save as two payments; the rest is owed', (
        tester,
      ) async {
        final store = await pumpForm(tester);
        await fillValid(tester);
        await step(tester, 3);
        await fillSplit(tester, '3000', '2000');
        // The one "Paid now" box gives way to a line that says both.
        expect(find.byKey(const Key('purchase-paidNow')), findsNothing);
        expect(find.byKey(const Key('purchase-splitCash')), findsNothing);
        expect(find.text('Cash ₹3,000 · UPI ₹2,000'), findsOneWidget);
        expect(find.text('To pay the seller later: ₹1,000'), findsOneWidget);
        await saveOnly(tester);
        final saved = store.devices.single;
        expect(
          [for (final p in saved.paymentsToSeller) (p.method, p.amount)],
          [('Cash', 3000), ('UPI', 2000)],
        );
        expect(saved.owedToSeller, 1000);
      });

      // Owner, 2026-12-22: the seller can be paid by card too.
      testWidgets('paid by card saves a card payment', (tester) async {
        final store = await pumpForm(tester);
        await fillValid(tester);
        await step(tester, 3);
        await tapKey(tester, 'purchase-pay-Card');
        await saveOnly(tester);
        final saved = store.devices.single;
        expect(saved.paymentsToSeller.single.method, 'Card');
      });

      testWidgets('split with nothing typed, or more than the price, is '
          'stopped', (tester) async {
        final store = await pumpForm(tester);
        await fillValid(tester);
        await step(tester, 3);
        await tapKey(tester, 'purchase-pay-Split');
        // Not red before anything is typed: only once Done is tried.
        expect(find.text('Say how much was paid each way'), findsNothing);
        await tapKey(tester, 'split-done');
        expect(find.text('Say how much was paid each way'), findsOneWidget);
        await fill(tester, 'splitCash', '4000');
        await fill(tester, 'splitUpi', '4000');
        expect(
          find.text('Paid now cannot be more than the price'),
          findsOneWidget,
        );
        await tapKey(tester, 'split-done');
        expect(find.byKey(const Key('purchase-splitCash')), findsOneWidget);
        await fill(tester, 'splitUpi', '2000');
        expect(
          find.text('Total ₹6,000. Nothing left to pay the seller.'),
          findsOneWidget,
        );
        await tapKey(tester, 'split-done');
        await saveOnly(tester);
        expect(store.devices.single.owedToSeller, 0);
      });

      testWidgets('Cancel leaves how the seller was paid as it was; the × '
          'asks first when something was typed', (tester) async {
        await pumpForm(tester);
        await fillValid(tester);
        await step(tester, 3);
        await tapKey(tester, 'purchase-pay-Split');
        await fill(tester, 'splitCash', '3000');
        await tapKey(tester, 'sheet-close');
        expect(find.byKey(const Key('discard-confirm')), findsOneWidget);
        await tapKey(tester, 'confirm-no');
        expect(find.byKey(const Key('purchase-splitCash')), findsOneWidget);
        await tapKey(tester, 'small-form-cancel');
        expect(find.byKey(const Key('purchase-splitCash')), findsNothing);
        expect(find.byKey(const Key('purchase-split')), findsNothing);
        expect(find.byKey(const Key('purchase-paidNow')), findsOneWidget);
      });

      testWidgets('a split over a price lowered later is said on its line', (
        tester,
      ) async {
        final store = await pumpForm(tester);
        await fillValid(tester);
        await step(tester, 3);
        await fillSplit(tester, '3000', '3000');
        await fill(tester, 'purchasePrice', '5000');
        await saveOnly(tester);
        expect(store.devices, isEmpty);
        expect(
          find.descendant(
            of: find.byKey(const Key('purchase-split')),
            matching: find.text('Paid now cannot be more than the price'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('a draft keeps the split', (tester) async {
        final drafts = InMemoryDraftStore();
        await pumpForm(tester, drafts: drafts);
        await fillValid(tester);
        await step(tester, 3);
        await fillSplit(tester, '2500', '1500');
        await tester.pumpAndSettle();
        final draft = (await drafts.list(kPurchaseDraftPrefix)).single;
        expect(draft.values['payMethod'], 'Split');
        expect(draft.values['splitCash'], '2500');
        expect(draft.values['splitUpi'], '1500');
        // Opened again, the split comes back.
        await pumpForm(
          tester,
          drafts: drafts,
          home: PurchaseForm(key: const Key('again'), draft: draft.key),
        );
        await tester.pumpAndSettle();
        await step(tester, 3);
        expect(find.text('Cash ₹2,500 · UPI ₹1,500'), findsOneWidget);
        await tapKey(tester, 'purchase-split');
        String text(String k) => tester
            .widget<EditableText>(
              find.descendant(
                of: find.byKey(Key('purchase-$k')),
                matching: find.byType(EditableText),
              ),
            )
            .controller
            .text;
        expect(text('splitCash'), '2,500');
        expect(text('splitUpi'), '1,500');
      });
    });

    Future<void> addCost(WidgetTester tester, String what, String much) async {
      await tapKey(tester, 'purchase-add-cost');
      await tester.enterText(find.byKey(const Key('cost-what')), what);
      await tester.enterText(find.byKey(const Key('cost-amount')), much);
      await tester.tap(find.byKey(const Key('cost-add')));
      await tester.pumpAndSettle();
    }

    testWidgets('a cost as big as the buy price is asked about, and the '
        'tick adds a cost to the selling price', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      // 6,000 for a 6,000 phone: "Is this right?" first; Change it keeps
      // the box open and adds nothing.
      await tapKey(tester, 'purchase-add-cost');
      await tester.enterText(find.byKey(const Key('cost-what')), 'Display');
      await tester.enterText(find.byKey(const Key('cost-amount')), '6000');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cost-add')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('confirm-no')), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirm-no')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cost-amount')), findsOneWidget);
      // A real 500 cost, ticked to go on the selling price (9,000).
      await tester.enterText(find.byKey(const Key('cost-amount')), '500');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cost-add-to-price')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('cost-add')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('confirm-no')), findsNothing);
      await saveOnly(tester);
      final saved = store.devices.single;
      expect(saved.otherCost, 500);
      expect(saved.askingPrice, 9500);
    });

    testWidgets('other costs: several, each with its name, saved with their '
        'total', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await addCost(tester, 'Auto fare', '120');
      await addCost(tester, 'Cleaning', '80');
      await addCost(tester, 'New cover', '50');
      expect(find.text('Auto fare'), findsOneWidget);
      final row = find.widgetWithText(ListTile, 'New cover');
      await tester.ensureVisible(row);
      await tester.tap(
        find.descendant(of: row, matching: find.byTooltip('Remove')),
      );
      await tester.pumpAndSettle();
      await saveOnly(tester);
      final saved = store.devices.single;
      expect(saved.otherCost, 200);
      expect(
        [for (final c in saved.otherCosts) '${c.description} ${c.amount}'],
        ['Auto fare 120', 'Cleaning 80'],
      );
      expect(saved.costing.totalCost, 6200);
    });

    testWidgets('a cost taken off comes back to its place with Undo', (
      tester,
    ) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await addCost(tester, 'Auto fare', '1200');
      await addCost(tester, 'Cleaning', '80');
      final row = find.widgetWithText(ListTile, 'Auto fare');
      await tester.ensureVisible(row);
      await tester.tap(
        find.descendant(of: row, matching: find.byTooltip('Remove')),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'Auto fare'), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      await saveOnly(tester);
      expect(
        [
          for (final c in store.devices.single.otherCosts)
            '${c.description} ${c.amount}',
        ],
        ['Auto fare 1200', 'Cleaning 80'],
      );
    });

    testWidgets('Save from the last step with a wrong amount goes back and '
        'counts the try once the box is there, for its shake', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await fill(tester, 'paidNow', '9000');
      Shake shake() => tester.widget<Shake>(
        find.ancestor(
          of: find.byKey(const Key('purchase-paidNow')),
          matching: find.byType(Shake),
        ),
      );
      // Said while it is typed, and nothing was refused yet.
      expect(shake().wrong, isTrue);
      expect(shake().tries, 0);
      await saveOnly(tester);
      expect(store.devices, isEmpty);
      expect(shake().wrong, isTrue);
      expect(shake().tries, 1);
    });

    testWidgets('the box being typed in is the bigger one, and what is saved '
        'has no commas or gaps', (tester) async {
      final store = await pumpForm(
        tester,
        home: const GreenWhiteForm(calm: true, child: PurchaseForm()),
      );
      await fillValid(tester, askingPrice: '125000');
      await step(tester, 1);
      double high(String k) =>
          tester.getSize(find.byKey(Key('purchase-$k'))).height;
      await tester.showKeyboard(find.byKey(const Key('purchase-brand')));
      await tester.pumpAndSettle();
      expect(high('brand'), greaterThan(high('model') + 15));
      await tester.showKeyboard(find.byKey(const Key('purchase-model')));
      await tester.pumpAndSettle();
      expect(high('model'), greaterThan(high('brand') + 15));
      await step(tester, 3);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('purchase-askingPrice')))
            .controller!
            .text,
        '1,25,000',
      );
      await saveOnly(tester);
      final saved = store.devices.single;
      expect(saved.askingPrice, 125000);
      expect(saved.purchasePrice, 6000);
      expect(saved.imei, '490154203237518');
      expect(saved.sellerPhone, '9876543210');
    });

    testWidgets('the total above Next opens what the phone cost', (
      tester,
    ) async {
      await pumpForm(tester);
      expect(find.byKey(const Key('cost-total')), findsNothing);
      await fill(tester, 'purchasePrice', '6000');
      await addCost(tester, 'Auto fare', '120');
      final total = find.byKey(const Key('cost-total'));
      expect(
        find.descendant(of: total, matching: find.text('₹6,120')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('cost-list')), findsNothing);
      await tester.tap(total);
      await tester.pumpAndSettle();
      final list = find.byKey(const Key('cost-list'));
      for (final words in ['Paid to seller', '₹6,000', 'Auto fare', '₹120']) {
        expect(
          find.descendant(of: list, matching: find.text(words)),
          findsOneWidget,
        );
      }
      // A small form over this one; × closes it.
      await tester.tap(find.byKey(const Key('sheet-close')));
      await tester.pumpAndSettle();
      expect(list, findsNothing);
    });

    testWidgets('an other cost with no name or no amount is not added', (
      tester,
    ) async {
      await pumpForm(tester);
      await addCost(tester, '', '');
      expect(find.text('Say what it was for'), findsOneWidget);
      expect(find.text('Type the amount'), findsOneWidget);
    });

    testWidgets('a full IMEI goes on to the next box', (tester) async {
      await pumpForm(tester);
      await fill(tester, 'imei', '490154203237518');
      await tester.pumpAndSettle();
      final next = find.descendant(
        of: find.byKey(const Key('purchase-imei2')),
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(next).focusNode.hasFocus, isTrue);
    });

    testWidgets('without the switch, nothing goes to repair', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await saveOnly(tester);
      expect(find.byKey(const Key('stock-send')), findsNothing);
      expect(store.devices.single.isSellable, isTrue);
      expect(lastService.orders, isEmpty);
    });
  });

  group('condition', () {
    testWidgets('the grade follows the faults tapped', (tester) async {
      await pumpForm(tester);
      await fill(tester, 'brand', 'Samsung');
      await step(tester, 2);
      expect(find.text('No faults found'), findsOneWidget);

      await tapKey(tester, 'check-line-Connectivity-toggle');
      await tapKey(tester, 'check-wifi-no');
      expect(find.textContaining('Wi-Fi'), findsWidgets);
      expect(find.text('1 fault found'), findsOneWidget);
      // Which one, in the small form with the four grades.
      await tapKey(tester, 'purchase-grade');
      expect(find.textContaining('Faults: Wi-Fi'), findsOneWidget);
      expect(find.text('1 to 3 things do not work'), findsOneWidget);
      await tapKey(tester, 'grade-B');

      // For a person to see: always open, under "Check by hand".
      await tapKey(tester, 'check-display_replaced-no');
      await tapKey(tester, 'check-physical_damage-no');
      expect(find.textContaining('Physical Damage'), findsWidgets);
    });

    testWidgets('a grade picked by hand is saved as such', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await tapKey(tester, 'purchase-grade');
      await tapKey(tester, 'grade-C');
      expect(find.textContaining('Chosen by hand'), findsOneWidget);
      await fill(tester, 'description', 'Scratches on the back');
      await saveOnly(tester);

      final saved = store.devices.single;
      expect(saved.grade, 'C');
      expect(saved.gradeOverridden, isTrue);
      expect(saved.gradeDetails['description'], 'Scratches on the back');
    });

    testWidgets('a hand-picked grade gives way when a check changes', (
      tester,
    ) async {
      await pumpForm(tester);
      await fill(tester, 'brand', 'Samsung');
      await step(tester, 2);
      await tapKey(tester, 'purchase-grade');
      await tapKey(tester, 'grade-D');
      expect(find.textContaining('Chosen by hand'), findsOneWidget);

      // Marking something as not working puts the checks back in charge.
      await tapKey(tester, 'check-line-Connectivity-toggle');
      await tapKey(tester, 'check-wifi-no');
      expect(find.textContaining('Chosen by hand'), findsNothing);
      expect(find.text('1 fault found'), findsOneWidget);
    });

    testWidgets('accessories: a tap puts one in the box, another takes it out, '
        'and what was typed stays', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await fill(tester, 'accessories', 'Pouch, box');
      await tester.pumpAndSettle();
      final box = find.byKey(const Key('purchase-accessories'));
      String typed() => tester.widget<TextField>(box).controller!.text;
      FilterChip chip(String v) => tester.widget<FilterChip>(
        find.byKey(Key('option-purchase-accessory-$v')),
      );
      // Typed in any case, it is still the one on the list.
      expect(chip('Box').selected, isTrue);
      expect(chip('Charger').selected, isFalse);

      await tapKey(tester, 'option-purchase-accessory-Charger');
      expect(typed(), 'Pouch, box, Charger');
      await tapKey(tester, 'option-purchase-accessory-Box');
      expect(typed(), 'Pouch, Charger');

      await saveOnly(tester);
      expect(store.devices.single.gradeDetails[kAccessories], 'Pouch, Charger');
    });

    // R-12 (owner, 2026-12-21): one accessories box, not a second find
    // box under it; typing in the box narrows the row.
    testWidgets('typing in the accessories box narrows the row; a tap '
        'finishes the word', (tester) async {
      await pumpForm(tester);
      await fillValid(tester);
      await fill(tester, 'accessories', 'Pouch, cha');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('purchase-accessory-find')), findsNothing);
      expect(
        find.byKey(const Key('option-purchase-accessory-Charger')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('option-purchase-accessory-Box')),
        findsNothing,
      );
      await tapKey(tester, 'option-purchase-accessory-Charger');
      final box = find.byKey(const Key('purchase-accessories'));
      expect(tester.widget<TextField>(box).controller!.text, 'Pouch, Charger');
      // Finished, the whole row is back.
      expect(
        find.byKey(const Key('option-purchase-accessory-Box')),
        findsOneWidget,
      );
    });

    // Owner, 2026-12-21: the seller's ID comes after the seller, so an ID
    // already on the customer is filled in, not asked again.
    testWidgets('the seller ID shows once a seller is chosen', (tester) async {
      await pumpForm(tester);
      expect(find.byKey(const Key('step1-idcard-front')), findsNothing);
      await pickSeller(tester, 'rames', 'c-ramesh');
      await reveal(tester, find.byKey(const Key('step1-idcard-front')));
      expect(find.byKey(const Key('step1-idcard-front')), findsOneWidget);
    });

    // R-10 (owner, 2026-12-21), every row of choices under a box.
    testWidgets('a brand picked while typing moves to the model box; '
        'tapped again it is taken off', (tester) async {
      await pumpForm(tester);
      await step(tester, 1);
      final brand = find.byKey(const Key('purchase-brand'));
      await tester.ensureVisible(brand);
      await tester.tap(brand);
      await tester.enterText(brand, 'sam');
      await tester.pumpAndSettle();
      await tapKey(tester, 'option-brand-Samsung');
      String text(String k) => tester
          .widget<TextField>(find.byKey(Key('purchase-$k')))
          .controller!
          .text;
      expect(text('brand'), 'Samsung');
      bool typingIn(String k) => tester
          .widgetList<EditableText>(
            find.descendant(
              of: find.byKey(Key('purchase-$k')),
              matching: find.byType(EditableText),
            ),
          )
          .any((e) => e.focusNode.hasFocus);
      expect(typingIn('model'), isTrue);
      expect(typingIn('brand'), isFalse);
      await tapKey(tester, 'option-brand-Samsung');
      expect(text('brand'), '');
    });

    testWidgets('an iPhone gets the iCloud check', (tester) async {
      await pumpForm(tester);
      await fill(tester, 'brand', 'Apple');
      await step(tester, 2);
      expect(find.byKey(const Key('check-icloud_lock-no')), findsOneWidget);
      expect(find.byKey(const Key('check-sd_card_slot-no')), findsNothing);
    });
  });

  group('scan checkup', () {
    tearDown(() => debugScanCheckup = null);

    /// A Samsung checked just now: the back camera broken, one SIM in.
    void scans(String parts, {String os = 'a', String model = 'Galaxy A54'}) {
      final minutes = DateTime.now().millisecondsSinceEpoch ~/ 60000;
      debugScanCheckup = () async =>
          PhoneCheckup.parse('FMC1|$os|Samsung|$model|$minutes|$parts');
    }

    const nearly =
        'camF:p,camB:f,torch:p,spk:p,ear:p,mic:p,prox:p,wifi:p,bt:p,'
        'bio:p,port:p,vol:p,pow:p,data:p,sim1:p,sim2:n';

    Future<InMemorySecondHandStore> scanned(WidgetTester tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await fill(tester, 'brand', 'Samsung');
      await fill(tester, 'model', 'Galaxy A54');
      await step(tester, 2);
      await tapKey(tester, 'scan-checkup');
      return store;
    }

    testWidgets('fills what it tested, leaves the rest to a person, and Save '
        'asks about them', (tester) async {
      scans(nearly);
      final store = await scanned(tester);
      expect(find.text('Samsung Galaxy A54'), findsOne);
      expect(
        find.text('14 passed · 1 not working · 7 to check by hand'),
        findsOne,
      );

      // Not looked at by the checkup: neither answer is picked, and it moved
      // to "Check by hand".
      expect(find.text('From the checkup'), findsOne);
      expect(find.text('Check by hand'), findsOne);
      expect(find.byKey(const Key('check-sim_slot_2-yes')), findsOne);
      expect(find.byKey(const Key('check-sim_slot_2-no')), findsOne);
      expect(find.byKey(const Key('check-sim_slot_1-yes')), findsNothing);
      await tapKey(tester, 'check-sim_slot_2-no');

      await saveOnly(tester);
      expect(store.devices, isEmpty);
      expect(find.text('6 checks are left'), findsOne);
      await tapKey(tester, 'checks-left-look');
      expect(store.devices, isEmpty);
      expect(find.byKey(const Key('checkup-strip')), findsOne);

      await saveOnly(tester);
      await tapKey(tester, 'checks-left-fine');
      final answers = store.devices.single.conditionAnswers;
      expect(answers['rear_camera'], isFalse);
      expect(answers['sim_slot_2'], isFalse);
      expect(answers['front_camera'], isTrue);
      expect(store.devices.single.grade, 'B');
    });

    testWidgets('what staff tapped stays, also after a second scan', (
      tester,
    ) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await fill(tester, 'brand', 'Samsung');
      await fill(tester, 'model', 'Galaxy A54');
      await step(tester, 2);
      await tapKey(tester, 'check-line-Connectivity-toggle');
      await tapKey(tester, 'check-wifi-no');
      scans(nearly);
      await tapKey(tester, 'scan-checkup');
      // The second phone's checkup says nothing of the camera.
      scans('wifi:p,spk:p');
      await tapKey(tester, 'scan-checkup');
      expect(
        find.text('1 passed · 1 not working · 20 to check by hand'),
        findsOne,
      );
      await saveOnly(tester);
      await tapKey(tester, 'checks-left-fine');
      final answers = store.devices.single.conditionAnswers;
      expect(answers['wifi'], isFalse);
      expect(answers['rear_camera'], isTrue);
    });

    testWidgets('a fault under an All fine is said, not hidden', (
      tester,
    ) async {
      await pumpForm(tester);
      await fillValid(tester);
      await fill(tester, 'brand', 'Samsung');
      await fill(tester, 'model', 'Galaxy A54');
      await step(tester, 2);
      await tapKey(tester, 'check-line-Camera-toggle');
      await tapKey(tester, 'check-line-Camera-fine');
      scans(nearly);
      await tapKey(tester, 'scan-checkup');
      // Under "Check by hand", the answer is still the person's.
      const said = 'Did not work in the checkup: Back camera';
      expect(find.text(said), findsOne);
      await tapKey(tester, 'check-rear_camera-no');
      expect(find.text(said), findsNothing);
    });

    testWidgets("another phone's checkup is asked about first", (tester) async {
      scans(nearly, os: 'i', model: 'iPhone 13');
      await scanned(tester);
      expect(find.text('Is this the right phone?'), findsOne);
      expect(find.text('One is an iPhone and the other is not.'), findsOne);
      scans(nearly);
      await tapKey(tester, 'checkup-again');
      expect(find.text('Is this the right phone?'), findsNothing);
      expect(find.byKey(const Key('checkup-strip')), findsOne);
    });
  });

  group('condition lines', () {
    // Board BuyFour (owner, 2026-12-17): one closed line per part of the
    // phone. All closed to start (2026-12-29); finishing one opens the next.
    String says(WidgetTester tester, String line) => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(Key('check-line-$line-toggle')),
            matching: find.byType(Text),
          ),
        )
        .map((t) => t.data)
        .join(' | ');

    testWidgets('a new phone starts with every line closed; All fine marks '
        'one and opens the next', (tester) async {
      await pumpForm(tester);
      await fill(tester, 'brand', 'Samsung');
      await step(tester, 2);
      expect(find.byKey(const Key('check-power_button-no')), findsNothing);
      expect(says(tester, 'Physical'), contains('5 to check'));

      await tapKey(tester, 'check-line-Physical-toggle');
      expect(find.byKey(const Key('check-power_button-no')), findsOne);
      await tapKey(tester, 'check-line-Physical-fine');
      expect(says(tester, 'Physical'), contains('All fine'));
      expect(find.byKey(const Key('check-power_button-no')), findsNothing);
      expect(find.byKey(const Key('check-sim_slot_1-no')), findsOne);
    });

    // Owner, 2026-12-29: what a checkup does by itself in one part, what a
    // person has to see in another.
    testWidgets('what only a person can see is open under Check by hand, and '
        'All fine there never takes back a fault', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await step(tester, 2);
      for (final k in [
        'display_clarity',
        'white_spots',
        'display_replaced',
        'physical_damage',
        'face_unlock',
        'sd_card_slot',
      ]) {
        expect(
          find.descendant(
            of: find.byKey(const Key('check-hand')),
            matching: find.byKey(Key('check-$k-no')),
          ),
          findsOne,
          reason: k,
        );
      }
      await tapKey(tester, 'check-white_spots-no');
      expect(find.text('The rest are fine'), findsOne);
      await tapKey(tester, 'check-hand-fine');
      expect(find.byKey(const Key('check-hand-fine')), findsNothing);
      expect(find.byKey(const Key('check-hand-done')), findsOne);

      await saveOnly(tester);
      final answers = store.devices.single.conditionAnswers;
      expect(answers['white_spots'], isFalse);
      expect(answers['face_unlock'], isTrue);
      expect(store.devices.single.grade, 'C');
    });

    testWidgets('a line with a fault says so, and Done goes on without '
        'changing it', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await step(tester, 2);
      await tapKey(tester, 'check-line-Physical-toggle');
      await tapKey(tester, 'check-flashlight-no');
      expect(says(tester, 'Physical'), contains('1 not working'));
      expect(find.text('Done'), findsOne);

      await tapKey(tester, 'check-line-Physical-fine');
      expect(says(tester, 'Physical'), contains('1 not working'));
      expect(find.byKey(const Key('check-sim_slot_1-no')), findsOne);

      await saveOnly(tester);
      expect(store.devices.single.conditionAnswers['flashlight'], isFalse);
    });

    testWidgets('a phone being edited opens with every line closed and '
        'looked at', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await step(tester, 2);
      await tapKey(tester, 'check-line-Physical-toggle');
      await tapKey(tester, 'check-flashlight-no');
      await saveOnly(tester);
      await tester.pumpAndSettle();

      final saved = store.devices.single;
      await tester.pumpWidget(const SizedBox());
      await pumpForm(
        tester,
        seed: [saved],
        home: PurchaseForm(existing: saved),
      );
      await step(tester, 2);
      expect(find.byKey(const Key('check-power_button-no')), findsNothing);
      expect(says(tester, 'Audio'), contains('All fine'));
      expect(says(tester, 'Physical'), contains('1 not working'));
      expect(find.byKey(const Key('check-hand-done')), findsOne);
    });
  });

  testWidgets('Edit saved with nothing changed writes nothing over the phone '
      '(B-6)', (tester) async {
    final store = await pumpForm(tester);
    await fillValid(tester);
    await saveOnly(tester);
    final full = store.devices.single.copyWith(
      photos: const ['fs://shops/s/photos/202612/1.jpg'],
      labelNumber: 26010,
      batchId: 'b-1',
      locks: const ['iCloud'],
      checkupId: 'chk-1',
      notes: 'Scratched',
      otherCosts: const [RepairCost(description: 'Case', amount: 50)],
      otherCost: 50,
      addedByUid: 'u-9',
      addedByName: 'Asen',
    );
    await tester.pumpWidget(const SizedBox());
    final again = await pumpForm(
      tester,
      seed: [full],
      home: PurchaseForm(existing: full),
    );
    // Sold at the other counter while the form was open.
    await again.markSold(full.id, soldPrice: 9000, saleId: 's-1');
    final before = {...again.byId(full.id)!.toMap()}..remove('updatedAt');
    // The photo goes on loading here, so the page never comes to rest.
    for (
      var at = 0;
      at < 6 && find.byKey(const Key('form-more')).evaluate().isEmpty;
      at++
    ) {
      final dot = find.byKey(Key('step-$at'));
      if (dot.evaluate().isEmpty) break;
      await tester.tap(dot);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
    await tester.tap(find.byKey(const Key('form-more')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.byKey(const Key('purchase-save-only')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // It did save, and closed.
    expect(find.byType(PurchaseForm), findsNothing);
    expect({...again.byId(full.id)!.toMap()}..remove('updatedAt'), before);
  });

  // Owner, 2026-12-21: staff buy with the buy price and paid now only; the
  // phone waits, and cannot be sold, until an admin sets its selling price.
  group('selling price later', () {
    testWidgets('staff never see the selling price box; the phone saves and '
        'waits for a price', (tester) async {
      final store = await pumpForm(tester, role: Role.staff);
      await fillValid(tester, askingPrice: '');
      expect(find.byKey(const Key('purchase-askingPrice')), findsNothing);
      await saveOnly(tester);
      final saved = store.devices.single;
      expect(saved.askingPrice, 0);
      expect(saved.needsPrice, isTrue);
      expect(saved.isSellable, isFalse);
    });

    testWidgets('staff adding a repair cost does not make a price', (
      tester,
    ) async {
      final store = await pumpForm(tester, role: Role.staff);
      await fillValid(tester, askingPrice: '');
      final add = find.byKey(const Key('purchase-add-repair'));
      await reveal(tester, add);
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const Key('option-resale-repair-Display broken')),
      );
      await tester.enterText(find.byKey(const Key('repair-amount')), '1500');
      await tester.pump();
      expect(find.byKey(const Key('repair-add-to-price')), findsNothing);
      await tester.tap(find.byKey(const Key('repair-add')));
      await tester.pumpAndSettle();
      await saveOnly(tester);
      expect(store.devices.single.askingPrice, 0);
    });

    testWidgets('an admin may leave it empty; it waits', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester, askingPrice: '');
      await saveOnly(tester);
      expect(store.devices.single.needsPrice, isTrue);
    });

    testWidgets('an admin sets the price by Edit, and it can be sold; '
        'cleared again, it waits', (tester) async {
      final store = await pumpForm(tester, role: Role.staff);
      await fillValid(tester, askingPrice: '');
      await saveOnly(tester);
      final waiting = store.devices.single;

      await tester.pumpWidget(const SizedBox());
      final again = await pumpForm(
        tester,
        seed: [waiting],
        home: PurchaseForm(existing: waiting),
      );
      await fill(tester, 'askingPrice', '9500');
      await saveOnly(tester);
      final priced = again.devices.single;
      expect(priced.askingPrice, 9500);
      expect(priced.isSellable, isTrue);

      await tester.pumpWidget(const SizedBox());
      final third = await pumpForm(
        tester,
        seed: [priced],
        home: PurchaseForm(existing: priced),
      );
      await step(tester, 3);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('purchase-askingPrice')))
            .controller!
            .text,
        '9,500',
      );
      await fill(tester, 'askingPrice', '');
      await saveOnly(tester);
      expect(third.devices.single.needsPrice, isTrue);
    });

    testWidgets('staff editing a priced phone keep its price', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await saveOnly(tester);
      final saved = store.devices.single;

      await tester.pumpWidget(const SizedBox());
      final again = await pumpForm(
        tester,
        seed: [saved],
        home: PurchaseForm(existing: saved),
        role: Role.staff,
      );
      await fill(tester, 'imei', '490154203237518');
      await saveOnly(tester);
      expect(again.devices.single.askingPrice, 9000);
    });
  });

  group('money step', () {
    // Owner, 2026-12-29: the supplier is a square that opens a small form.
    testWidgets('the supplier square says walk-in; its small form finds one, '
        'and a new name is added with its number', (tester) async {
      await pumpForm(tester);
      await step(tester, 3);
      expect(find.text('What did you pay?'), findsOneWidget);
      expect(find.text('What will you sell it for?'), findsOneWidget);
      final square = find.byKey(const Key('purchase-supplier-line'));
      await reveal(tester, square);
      expect(find.text('Last few things'), findsOneWidget);
      expect(find.text('None, walk-in seller'), findsOneWidget);
      expect(find.byKey(const Key('purchase-supplier')), findsNothing);

      final settings = tester.element(square).read<SettingsRepository>();
      await tapKey(tester, 'purchase-supplier-line');
      await tester.enterText(
        find.byKey(const Key('purchase-supplier')),
        'Zenith Parts',
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'add-supplier');
      // The one form for a new supplier, the name already in it.
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('contact-name')))
            .controller!
            .text,
        'Zenith Parts',
      );
      await tester.enterText(
        find.byKey(const Key('contact-phone')),
        '9876543210',
      );
      await tester.tap(find.byKey(const Key('contact-save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('purchase-supplier')), findsNothing);
      expect(
        find.descendant(of: square, matching: find.text('Zenith Parts')),
        findsOneWidget,
      );
      expect(
        settings.settings.list(OptionKind.suppliers).values,
        contains('Zenith Parts'),
      );
      expect(settings.settings.supplierPhone('Zenith Parts'), '9876543210');

      // Back to a walk-in seller.
      await tapKey(tester, 'purchase-supplier-line');
      await tapKey(tester, 'supplier-none');
      await tapKey(tester, 'supplier-done');
      expect(find.text('None, walk-in seller'), findsOneWidget);
    });

    testWidgets('a supplier typed and not tapped is kept', (tester) async {
      await pumpForm(tester);
      await step(tester, 3);
      await tapKey(tester, 'purchase-supplier-line');
      await tester.enterText(
        find.byKey(const Key('purchase-supplier')),
        'Kumar Traders',
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'supplier-done');
      expect(find.text('Kumar Traders'), findsOneWidget);
    });

    testWidgets('no ring until an amount is typed, a dash until both '
        'prices are, then the profit, and a loss in words', (tester) async {
      await pumpForm(tester);
      await step(tester, 3);
      Future<String> amount() async {
        final figure = find.byKey(const Key('purchase-profit-amount'));
        await reveal(tester, figure);
        await tester.pumpAndSettle();
        return tester.widget<Text>(figure).data!;
      }

      expect(find.byKey(const Key('purchase-profit-card')), findsNothing);
      await fill(tester, 'purchasePrice', '6000');
      await tester.pumpAndSettle();
      expect(await amount(), '—');
      await fill(tester, 'askingPrice', '9000');
      await tester.pumpAndSettle();
      expect(await amount(), '₹3,000');
      expect(find.text('33%'), findsOneWidget);
      await fill(tester, 'askingPrice', '5000');
      await tester.pumpAndSettle();
      expect(await amount(), '−₹1,000');
      expect(find.text('Loss'), findsWidgets);
    });
  });

  group('cost card', () {
    // Board "Money costs B", Colour 1 (owner, 2026-12-21): the costs sit in
    // the profit card as the sum, with Add on their own lines.
    testWidgets('the owner gets both Add buttons, and with a price typed '
        'the sum, the costs and the profit in one card', (tester) async {
      await pumpForm(tester);
      await step(tester, 3);
      final card = find.byKey(const Key('purchase-cost-card'));
      for (final key in ['purchase-add-repair', 'purchase-add-cost']) {
        expect(
          find.descendant(of: card, matching: find.byKey(Key(key))),
          findsOneWidget,
          reason: key,
        );
      }
      await fill(tester, 'purchasePrice', '6000');
      final sum = find.byKey(const Key('purchase-profit-card'));
      await reveal(tester, sum);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: sum,
          matching: find.byKey(const Key('purchase-profit')),
        ),
        findsOneWidget,
      );
      for (final words in [
        'Selling price',
        'Paid to seller',
        'Repairs',
        'Other costs',
      ]) {
        expect(
          find.descendant(of: sum, matching: find.text(words)),
          findsOneWidget,
          reason: words,
        );
      }
      // No fold for the costs any more.
      expect(find.byKey(const Key('more-3')), findsNothing);
    });

    testWidgets('staff who may not see the profit still get both Add buttons '
        'on a new purchase, and no sums', (tester) async {
      await pumpForm(tester, role: Role.staff);
      await step(tester, 3);
      final card = find.byKey(const Key('purchase-cost-card'));
      expect(
        find.descendant(
          of: card,
          matching: find.byKey(const Key('purchase-add-repair')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: card,
          matching: find.byKey(const Key('purchase-add-cost')),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('purchase-profit')), findsNothing);
      expect(
        find.descendant(of: card, matching: find.text('Selling price')),
        findsNothing,
      );
    });
  });

  group('photos step', () {
    // Board BuySix-1 (owner, 2026-12-17): one after another, the next photo
    // in a big card with the camera and the gallery.
    testWidgets('the card names the next photo and moves on; gone once all '
        'are taken', (tester) async {
      await pumpForm(tester);
      await step(tester, 4);
      final card = find.byKey(const Key('photo-next'));
      expect(
        find.descendant(of: card, matching: find.text('Front view')),
        findsOne,
      );
      // How many are taken, beside the heading.
      expect(find.text('0 of 6'), findsOne);

      await tapKey(tester, 'photo-next-camera');
      expect(
        find.descendant(of: card, matching: find.text('Back view')),
        findsOne,
      );
      expect(find.text('1 of 6'), findsOne);

      for (var n = 2; n <= 6; n++) {
        await tapKey(tester, 'photo-next-gallery');
      }
      expect(card, findsNothing);
    });
  });

  group('the seller', () {
    testWidgets('a returning seller fills in with one tap', (tester) async {
      final store = await pumpForm(tester);
      await tapKey(tester, 'intake-works');
      await pickSeller(tester, 'rames', 'c-ramesh');

      final card = find.byKey(const Key('seller-card'));
      expect(
        find.descendant(of: card, matching: find.text('9876543210')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('edit-seller')), findsOneWidget);

      await fill(tester, 'brand', 'Vivo');
      await fill(tester, 'model', 'Y21');
      await fill(tester, 'ram', '4GB');
      await fill(tester, 'rom', '64GB');
      await fill(tester, 'imei', '490154203237518');
      await fill(tester, 'purchasePrice', '4000');
      await fill(tester, 'askingPrice', '6000');
      await payInFull(tester);
      await tapKey(tester, 'photo-front');
      await sign(tester);
      await saveOnly(tester);

      final saved = store.devices.single;
      expect(saved.sellerCustomerId, 'c-ramesh');
      expect(saved.sellerAltPhone, '9123456780');
      expect(saved.sellerIdProof, 'Aadhaar 4412');
    });

    testWidgets('typing a seller with the keyboard up: the box moves to the '
        'top, Add new is first, and nothing is behind the keyboard', (
      tester,
    ) async {
      await pumpForm(tester);
      // A phone, not the tall page the other tests use.
      tester.view.physicalSize = const Size(400, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      final box = find.byKey(const Key('purchase-sellerSearch'));
      final before = tester.getTopLeft(box).dy;
      await tester.tap(box);
      await tester.pump();
      for (final up in [120.0, 260.0, 380.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: up);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      final top = tester.getTopLeft(find.byType(ListView).first).dy;
      expect(tester.getTopLeft(box).dy, lessThan(before));

      await tester.enterText(box, 'Ram');
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(box).dy, lessThan(top + kRoomAboveBox + 1));
      final add = tester.getRect(find.byKey(const Key('add-customer')));
      final who = tester.getRect(find.byKey(const Key('customer-c-ramesh')));
      // The list starts close under the white box.
      expect(
        add.top - tester.getRect(box).bottom,
        inInclusiveRange(-LabelAboveBorder.belowSpace, 2),
      );
      expect(add.bottom, lessThanOrEqualTo(who.top + 1));
      expect(who.bottom, lessThanOrEqualTo(860 - 380));
      await tester.tap(find.byKey(const Key('customer-c-ramesh')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('purchase-sellerSearch')), findsNothing);
    });

    testWidgets('the seller box starts on letters; 123 switches to the '
        'number pad while typing, and ABC back', (tester) async {
      await pumpForm(tester);
      final box = find.byKey(const Key('purchase-sellerSearch'));
      final keys = find.byKey(const Key('purchase-search-keys'));
      TextInputType? kind() => tester.widget<TextField>(box).keyboardType;
      expect(kind(), TextInputType.text);
      await tester.ensureVisible(box);
      await tester.tap(box);
      await tester.pumpAndSettle();
      await tester.tap(keys);
      await tester.pumpAndSettle();
      expect(kind(), TextInputType.phone);
      // Still being typed in: the keyboard changed, it did not close.
      expect(tester.testTextInput.isVisible, isTrue);
      expect(
        tester.testTextInput.setClientArgs!['inputType']['name'],
        'TextInputType.phone',
      );
      await tester.tap(keys);
      await tester.pumpAndSettle();
      expect(kind(), TextInputType.text);
    });

    testWidgets('tapping the seller box moves the form one way only, once '
        '(owner, 2026-12-22: it jumped twice on every tap)', (tester) async {
      await pumpForm(tester);
      tester.view.physicalSize = const Size(400, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      final box = find.byKey(const Key('purchase-sellerSearch'));
      final page = tester
          .state<ScrollableState>(
            find.ancestor(of: box, matching: find.byType(Scrollable)).first,
          )
          .position;
      final seen = <double>[page.pixels];
      await tester.tap(box);
      await tester.pump();
      seen.add(page.pixels);
      for (final up in [120.0, 260.0, 380.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: up);
        await tester.pump(const Duration(milliseconds: 16));
        seen.add(page.pixels);
      }
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        seen.add(page.pixels);
      }
      // Never back down on the way up.
      for (var i = 1; i < seen.length; i++) {
        expect(
          seen[i],
          greaterThanOrEqualTo(seen[i - 1] - 0.5),
          reason: '$seen',
        );
      }
      // And it ends where it was going, with the name over the box.
      final top = tester.getTopLeft(find.byType(ListView).first).dy;
      expect(tester.getTopLeft(box).dy, lessThan(top + kRoomAboveBox + 1));
      // Typing does not move it again.
      final at = page.pixels;
      await tester.enterText(box, 'Ram');
      await tester.pumpAndSettle();
      expect(page.pixels, closeTo(at, 1));
    });

    // With the bigger box too (owner, 2026-12-30): its new height is there
    // before the form measures it.
    {
      testWidgets('every text box on every step goes to the top when the '
          'keyboard opens', (tester) async {
        await pumpForm(
          tester,
          home: GreenWhiteForm(calm: true, child: const PurchaseForm()),
        );
        tester.view.physicalSize = const Size(400, 860);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        await tapKey(tester, 'intake-works');

        final list = find.byWidgetPredicate(
          (w) =>
              w is ListView &&
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('step-body-'),
        );
        final seen = <Key>{};
        Future<void> check() async {
          // A phone builds only what is near the screen: walk down the step.
          final inner = find
              .descendant(of: list, matching: find.byType(Scrollable))
              .first;
          ScrollPosition page() =>
              tester.state<ScrollableState>(inner).position;
          page().jumpTo(0);
          await tester.pumpAndSettle();
          while (true) {
            final boxes = find.descendant(
              of: list,
              matching: find.byType(TextField),
            );
            final keys = [
              for (final e in boxes.evaluate())
                if ((e.widget as TextField).enabled != false &&
                    !(e.widget as TextField).readOnly)
                  e.widget.key,
            ].nonNulls.where((k) => !seen.contains(k)).toList();
            for (final key in keys) {
              seen.add(key);
              final box = find.byKey(key);
              if (box.evaluate().isEmpty) continue;
              await tester.ensureVisible(box);
              await tester.pumpAndSettle();
              await tester.showKeyboard(box);
              for (final up in [150.0, 380.0]) {
                tester.view.viewInsets = FakeViewPadding(bottom: up);
                await tester.pump(const Duration(milliseconds: 16));
              }
              await tester.pumpAndSettle();
              final from = tester.getTopLeft(list).dy;
              final at = tester.getTopLeft(box).dy - from;
              // A box near the start of a step is already as high as it goes.
              // Room is left over it for its name (owner, 2026-12-21).
              expect(
                at <= kRoomAboveBox + 1 || page().pixels == 0,
                isTrue,
                reason: '$key is $at under the top',
              );
              expect(at, greaterThanOrEqualTo(-1), reason: '$key');
              FocusManager.instance.primaryFocus?.unfocus();
              tester.view.viewInsets = FakeViewPadding.zero;
              await tester.pumpAndSettle();
            }
            if (page().pixels >= page().maxScrollExtent - 1) break;
            page().jumpTo(
              (page().pixels + 200).clamp(0, page().maxScrollExtent),
            );
            await tester.pumpAndSettle();
          }
        }

        for (var n = 0; n < 6; n++) {
          await step(tester, n);
          final more = find.byKey(Key('more-$n'));
          if (more.evaluate().isNotEmpty) {
            await tester.ensureVisible(more);
            await tester.tap(more);
            await tester.pumpAndSettle();
          }
          await check();
        }
        // ignore: avoid_print
        print('BOXES ${seen.length}: $seen');
        expect(seen.length, greaterThan(10));
      });

      testWidgets('a second person with the same name can be added; the same '
          'number cannot', (tester) async {
        await pumpForm(tester);
        final known = tester
            .element(find.byKey(const Key('purchase-sellerSearch')))
            .read<CustomerRepository>();
        final ramesh = known.byId('c-ramesh')!;
        final count = known.customers.length;

        await fill(tester, 'sellerSearch', ramesh.phone);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('add-customer')), findsNothing);

        await fill(tester, 'sellerSearch', ramesh.name.toLowerCase());
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('customer-c-ramesh')), findsOneWidget);
        await tapKey(tester, 'add-customer');
        await tester.enterText(
          find.byKey(const Key('purchase-new-phone')),
          '9000022222',
        );
        await tapKey(tester, 'purchase-new-save');
        expect(known.customers, hasLength(count + 1));
        expect(known.byId('c-ramesh')!.phone, ramesh.phone);
        expect(known.byPhone('9000022222')!.id, isNot('c-ramesh'));
      });
    }

    testWidgets('a new seller is added to the customers and picked', (
      tester,
    ) async {
      await pumpForm(tester);
      await fill(tester, 'sellerSearch', 'Anbu');
      await tester.pumpAndSettle();
      expect(find.text('Add "Anbu" as a new customer'), findsOneWidget);
      await tapKey(tester, 'add-customer');
      // What was typed comes along into the new customer form.
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('purchase-new-name')))
            .controller!
            .text,
        'Anbu',
      );
      await tester.enterText(
        find.byKey(const Key('purchase-new-phone')),
        '9000011111',
      );
      // The ID card has a small form of its own.
      await tapKey(tester, 'purchase-new-id-line');
      await tapKey(tester, 'purchase-new-id-type');
      await tapKey(tester, 'purchase-new-id-type-PAN');
      await tester.enterText(
        find.byKey(const Key('purchase-new-id')),
        'ABCDE1234F',
      );
      await tapKey(tester, 'purchase-new-id-done');
      expect(find.text('PAN ABCDE1234F'), findsOneWidget);
      await tester.tap(find.byKey(const Key('purchase-new-save')));
      await tester.pumpAndSettle();

      final added = lastCustomers.customers.firstWhere((c) => c.name == 'Anbu');
      expect(added.idType, 'PAN');
      expect(added.idNumber, 'ABCDE1234F');
      expect(find.byKey(const Key('edit-seller')), findsOneWidget);
    });

    testWidgets('a new customer with a number already in the book is refused '
        'in the small form', (tester) async {
      await pumpForm(tester);
      final before = lastCustomers.customers.length;
      await fill(tester, 'sellerSearch', 'Anbu');
      await tester.pumpAndSettle();
      await tapKey(tester, 'add-customer');
      await tester.enterText(
        find.byKey(const Key('purchase-new-phone')),
        '9876543210',
      );
      await tapKey(tester, 'purchase-new-save');
      expect(find.byKey(const Key('purchase-new-save')), findsOneWidget);
      expect(lastCustomers.customers, hasLength(before));
    });

    testWidgets('search finds a seller by phone number as well as by name', (
      tester,
    ) async {
      await pumpForm(tester);
      await fill(tester, 'sellerSearch', '98765');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('customer-c-ramesh')), findsOneWidget);
      // Only a partial number, so adding someone new is still offered.
      expect(find.byKey(const Key('add-customer')), findsOneWidget);
    });

    testWidgets('a whole number already on the books offers no second record', (
      tester,
    ) async {
      await pumpForm(tester);
      await fill(tester, 'sellerSearch', '9876543210');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('customer-c-ramesh')), findsOneWidget);
      expect(find.byKey(const Key('add-customer')), findsNothing);
    });

    testWidgets('a number typed goes into the phone box of the new customer', (
      tester,
    ) async {
      await pumpForm(tester);
      await fill(tester, 'sellerSearch', '9000022222');
      await tester.pumpAndSettle();
      await tapKey(tester, 'add-customer');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('purchase-new-phone')))
            .controller!
            .text,
        '9000022222',
      );
    });

    testWidgets('Edit changes the picked customer\'s name and number on '
        'their record, and in this purchase', (tester) async {
      await pumpForm(tester);
      await pickSeller(tester, 'rames', 'c-ramesh');
      await tapKey(tester, 'edit-seller');
      await tester.enterText(
        find.byKey(const Key('customer-name')),
        'Ramesh Kumar',
      );
      await tester.enterText(
        find.byKey(const Key('customer-phone')),
        '9000033333',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(CustomerForm),
          matching: find.widgetWithText(FilledButton, 'Save'),
        ),
      );
      await tester.pumpAndSettle();

      final saved = lastCustomers.customers.singleWhere(
        (c) => c.id == 'c-ramesh',
      );
      expect(saved.name, 'Ramesh Kumar');
      expect(saved.phone, '9000033333');
      final card = find.byKey(const Key('seller-card'));
      expect(
        find.descendant(of: card, matching: find.text('Ramesh Kumar')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('9000033333')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('edit-seller')), findsOneWidget);
    });

    testWidgets('an ID cleared with Edit stays cleared when the purchase '
        'is saved', (tester) async {
      final store = await pumpForm(tester);
      await tapKey(tester, 'intake-works');
      await pickSeller(tester, 'rames', 'c-ramesh');
      await tapKey(tester, 'edit-seller');
      final number = find.descendant(
        of: find.byType(CustomerForm),
        matching: find.byKey(const Key('customer-id')),
      );
      await tester.enterText(number, '');
      await tester.pumpAndSettle();
      // An emptied number clears the kind too.
      await tester.tap(
        find.descendant(
          of: find.byType(CustomerForm),
          matching: find.widgetWithText(FilledButton, 'Save'),
        ),
      );
      await tester.pumpAndSettle();
      expect(lastCustomers.byId('c-ramesh')!.idNumber, isEmpty);
      // No ID now: said with the tick (owner, 2026-12-24).
      await tapKey(tester, 'purchase-no-id');

      await fill(tester, 'brand', 'Vivo');
      await fill(tester, 'model', 'Y21');
      await fill(tester, 'ram', '4GB');
      await fill(tester, 'rom', '64GB');
      await fill(tester, 'imei', '490154203237518');
      await fill(tester, 'purchasePrice', '4000');
      await fill(tester, 'askingPrice', '6000');
      await payInFull(tester);
      await tapKey(tester, 'photo-front');
      await sign(tester);
      await saveOnly(tester);
      await tester.pumpAndSettle();

      // The purchase does not keep the old number, and does not write it
      // back over the edit.
      expect(store.devices.single.sellerIdProof, isEmpty);
      final who = lastCustomers.byId('c-ramesh')!;
      expect(who.idType, isEmpty);
      expect(who.idNumber, isEmpty);
    });

    testWidgets('a seller typed in, not picked, has no Edit', (tester) async {
      await pumpForm(tester);
      await fill(tester, 'sellerSearch', 'Anbu');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('edit-seller')), findsNothing);
    });

    testWidgets('Change goes back to an empty search', (tester) async {
      await pumpForm(tester);
      await pickSeller(tester, 'rames', 'c-ramesh');
      await tapKey(tester, 'change-seller');
      expect(find.byKey(const Key('seller-card')), findsNothing);
      final search = find.byKey(const Key('purchase-sellerSearch'));
      expect(search, findsOneWidget);
      // Ready to type in, with no tap on the box (owner, 2026-12-19).
      final box = find.descendant(
        of: search,
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(box).focusNode.hasFocus, isTrue);
      // Only that once: coming back to the step does not open the keyboard.
      await step(tester, 1);
      await step(tester, 0);
      expect(tester.widget<EditableText>(box).focusNode.hasFocus, isFalse);
    });
  });

  testWidgets('every step has a "?" and the bubble explains in place', (
    tester,
  ) async {
    await pumpForm(tester);
    for (var s = 0; s < 5; s++) {
      await step(tester, s);
      expect(find.byTooltip('What is this?'), findsWidgets, reason: 'step $s');
    }

    await step(tester, 1);
    // On the name line over the box, not in it (owner, 2026-12-19).
    final imeiHelp = find.descendant(
      of: find
          .ancestor(
            of: find.byKey(const Key('purchase-imei')),
            matching: find.byType(HelpAbove),
          )
          .first,
      matching: find.byTooltip('What is this?'),
    );
    expect(
      tester.getRect(imeiHelp).center.dy,
      lessThan(tester.getRect(find.byKey(const Key('purchase-imei'))).top + 4),
    );
    await tester.tap(imeiHelp);
    await tester.pumpAndSettle();
    // A small bubble beside the "?", over the form — not a page of its own.
    expect(find.textContaining('*#06#'), findsOneWidget);
    expect(find.byKey(const Key('purchase-imei')), findsOneWidget);

    // A tap anywhere closes it.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.textContaining('*#06#'), findsNothing);
  });

  group('what is typed joins the shop lists', () {
    testWidgets('a brand the shop has never seen is filed on save', (
      tester,
    ) async {
      final store = await pumpForm(tester);
      expect(
        lastSettings.settings.list(OptionKind.brands).contains('Honor'),
        isFalse,
      );

      await fillValid(tester);
      await saveOnly(tester);

      expect(store.devices, hasLength(1));
      expect(
        lastSettings.settings.list(OptionKind.brands).contains('Honor'),
        isTrue,
      );
      // And the model lands under that brand, not loose.
      expect(lastSettings.settings.modelsFor('Honor').values, ['Hot 30']);
    });

    testWidgets('a new colour is filed too', (tester) async {
      await pumpForm(tester);
      await fillValid(tester, colour: 'Awesome Violet');
      await saveOnly(tester);
      expect(
        lastSettings.settings
            .list(OptionKind.colours)
            .contains('Awesome Violet'),
        isTrue,
      );
    });

    testWidgets('a new RAM and storage are filed too', (tester) async {
      await pumpForm(tester);
      await fillValid(tester, ram: '24GB', rom: '2TB');
      await saveOnly(tester);
      expect(
        lastSettings.settings.list(OptionKind.ram).contains('24GB'),
        isTrue,
      );
      expect(
        lastSettings.settings.list(OptionKind.rom).contains('2TB'),
        isTrue,
      );
    });

    testWidgets("typed in any case, it is saved in the shop's spelling", (
      tester,
    ) async {
      final store = await pumpForm(tester);
      await fillValid(
        tester,
        brand: 'samsung',
        model: 'galaxy a54',
        ram: '8gb',
      );
      await saveOnly(tester);
      expect(store.devices.single.brand, 'Samsung');
      expect(store.devices.single.model, 'Galaxy A54');
      expect(store.devices.single.ram, '8GB');
    });

    testWidgets('typing narrows the list to what matches', (tester) async {
      await pumpForm(tester);
      await fill(tester, 'brand', 'Samsung');
      await fill(tester, 'model', 'a5');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('option-model-Galaxy A54')), findsOneWidget);
      expect(find.byKey(const Key('option-model-Galaxy M14')), findsNothing);
    });

    testWidgets('the brands are in a row before anything is typed', (
      tester,
    ) async {
      // As on New repair: the row is there to tap, typing only narrows it.
      await pumpForm(tester);
      await step(tester, 1);
      expect(find.byKey(const Key('option-brand-Samsung')), findsOneWidget);
      expect(find.byKey(const Key('option-brand-Apple')), findsOneWidget);
      await fill(tester, 'brand', 'sam');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('option-brand-Samsung')), findsOneWidget);
      expect(find.byKey(const Key('option-brand-Apple')), findsNothing);
    });

    testWidgets('the row is one line that scrolls, not a block', (
      tester,
    ) async {
      await pumpForm(tester);
      await step(tester, 1);
      final rows = find.ancestor(
        of: find.byKey(const Key('option-brand-Samsung')),
        matching: find.byWidgetPredicate(
          (w) =>
              w is SingleChildScrollView &&
              w.scrollDirection == Axis.horizontal,
        ),
      );
      expect(rows, findsWidgets);
      expect(find.byType(Wrap), findsNothing);
    });

    testWidgets('something the shop has never had is flagged as new', (
      tester,
    ) async {
      await pumpForm(tester);
      await fill(tester, 'brand', 'Samsung');
      await tester.pumpAndSettle();
      expect(find.textContaining('New —'), findsNothing);

      await fill(tester, 'model', 'Galaxy Z Fold 9');
      await tester.pumpAndSettle();
      // While typing, the list offers to add it…
      expect(find.text('Add "Galaxy Z Fold 9" as a new model'), findsOneWidget);
      // …and that is the only message about it (owner, 2026-12-15).
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(find.textContaining('New —'), findsNothing);
    });

    testWidgets('"+ Add" puts a new brand on the list straight away', (
      tester,
    ) async {
      await pumpForm(tester);
      await fill(tester, 'brand', 'Nothing');
      await tester.pumpAndSettle();
      await tapKey(tester, 'create-brand');
      expect(
        lastSettings.settings.list(OptionKind.brands).contains('Nothing'),
        isTrue,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('purchase-brand')))
            .controller!
            .text,
        'Nothing',
      );
    });

    testWidgets('a new model is added under its own brand only', (
      tester,
    ) async {
      await pumpForm(tester);
      await fill(tester, 'brand', 'Apple');
      await fill(tester, 'model', 'iPhone 16');
      await tester.pumpAndSettle();
      await tapKey(tester, 'create-model');
      expect(
        lastSettings.settings.modelsFor('Apple').contains('iPhone 16'),
        isTrue,
      );
      expect(
        lastSettings.settings.modelsFor('Samsung').contains('iPhone 16'),
        isFalse,
      );
    });

    testWidgets('a brand typed in another case is not offered as new', (
      tester,
    ) async {
      await pumpForm(tester);
      await fill(tester, 'brand', 'SAMSUNG');
      await tester.pumpAndSettle();
      // Already on the list in another case: ticked as known, no "+ Add".
      expect(find.byKey(const Key('create-brand')), findsNothing);
      expect(find.byIcon(SolarIconsBold.checkCircle), findsWidgets);
    });

    testWidgets('new RAM and storage sizes can be added the same way', (
      tester,
    ) async {
      await pumpForm(tester);
      await fill(tester, 'ram', '24GB');
      await tester.pumpAndSettle();
      await tapKey(tester, 'create-ram');
      await fill(tester, 'rom', '2TB');
      await tester.pumpAndSettle();
      await tapKey(tester, 'create-rom');
      expect(
        lastSettings.settings.list(OptionKind.ram).contains('24GB'),
        isTrue,
      );
      expect(
        lastSettings.settings.list(OptionKind.rom).contains('2TB'),
        isTrue,
      );
    });

    testWidgets('a brand already on the list files nothing new', (
      tester,
    ) async {
      await pumpForm(tester);
      final before = lastSettings.settings.list(OptionKind.brands).length;
      await fillValid(tester, brand: 'Samsung', model: 'Galaxy A54');
      await saveOnly(tester);
      expect(lastSettings.settings.list(OptionKind.brands).length, before);
    });

    testWidgets('a failed filing does not lose the purchase', (tester) async {
      // The customer is standing at the counter for the purchase, not for a
      // dropdown entry.
      final store = await pumpForm(tester);
      lastSettings.failWith = 'The shop network is down';

      await fillValid(tester);
      await saveOnly(tester);

      expect(store.devices, hasLength(1));
      expect(store.devices.single.brand, 'Honor');
      expect(
        lastSettings.settings.list(OptionKind.brands).contains('Honor'),
        isFalse,
      );
    });

    testWidgets('tapping a suggestion fills the field', (tester) async {
      await pumpForm(tester);
      await fill(tester, 'brand', 'Samsung');
      await fill(tester, 'model', 'a54');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('option-model-Galaxy A54')));
      await tester.pumpAndSettle();
      // The row stays, with the picked one marked, so a wrong tap is undone
      // with one more.
      expect(
        tester
            .widget<ChoiceChip>(
              find.byKey(const Key('option-model-Galaxy A54')),
            )
            .selected,
        isTrue,
      );
      expect(find.byKey(const Key('option-model-Galaxy M14')), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('purchase-model')))
            .controller!
            .text,
        'Galaxy A54',
      );
    });
  });

  group('the declaration', () {
    testWidgets('agreeing and checking the ID are kept on the record', (
      tester,
    ) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await tapKey(tester, 'declaration-agreed');
      // First try: asks for the ID photos; with both in, it ticks.
      await tapKey(tester, 'declaration-id-checked');
      await tapKey(tester, 'idcard-front');
      await tapKey(tester, 'idcard-back');
      await tapKey(tester, 'declaration-id-checked');
      await saveOnly(tester);

      final saved = store.devices.single;
      expect(saved.agreementAcceptedAt, isNotNull);
      expect(saved.sellerIdVerified, isTrue);
    });

    testWidgets('a third ID photo, not needed: saved, there on Edit, and '
        'taken off again (owner, 2026-12-22)', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await tapKey(tester, 'declaration-agreed');
      await tapKey(tester, 'declaration-id-checked');
      // The third alone does not stand for a side.
      await tapKey(tester, 'idcard-front');
      await tapKey(tester, 'idcard-more');
      await tapKey(tester, 'declaration-id-checked');
      expect(
        find.text('Add both sides of the ID card first, then tick'),
        findsOneWidget,
      );
      await tapKey(tester, 'idcard-back');
      await tapKey(tester, 'declaration-id-checked');
      await saveOnly(tester);
      final saved = store.devices.single;
      expect(saved.sellerIdVerified, isTrue);
      expect(saved.idCardPhotos, hasLength(3));

      await tester.pumpWidget(const SizedBox());
      final again = await pumpForm(
        tester,
        seed: [saved],
        home: PurchaseForm(existing: saved),
      );
      await tapKey(tester, 'idcard-more-remove');
      await saveOnly(tester);
      expect(again.devices.single.idCardPhotos, saved.idCardPhotos.take(2));
      expect(again.devices.single.sellerIdVerified, isTrue);
    });

    testWidgets('an empty ID tile carries its name inside the dashed box '
        '(board Buy-1), and a taken one can be retaken or removed', (
      tester,
    ) async {
      await pumpForm(tester);
      await fillValid(tester);
      await tapKey(tester, 'declaration-id-checked');
      final tile = tester.getRect(find.byKey(const Key('idcard-front')));
      // The name may carry the * that says it must be filled.
      final name = tester.getRect(find.textContaining('ID card — front'));
      expect(tile.contains(name.center), isTrue);
      // Taken (no uploader here: recorded as taken): the buttons sit on the
      // tile.
      await tapKey(tester, 'idcard-front');
      expect(find.byKey(const Key('idcard-front-remove')), findsOneWidget);
      await tapKey(tester, 'idcard-front-remove');
      expect(find.byKey(const Key('idcard-front-remove')), findsNothing);
    });

    testWidgets('three points show first; the button opens all of them', (
      tester,
    ) async {
      await pumpForm(tester);
      await step(tester, 5);
      const last = 'I have shown valid government photo ID';
      expect(find.textContaining(last), findsNothing);
      await tapKey(tester, 'declaration-more');
      expect(find.textContaining(last), findsOneWidget);
      await tapKey(tester, 'declaration-done');
      expect(find.textContaining(last), findsNothing);
    });

    testWidgets('removing an ID photo takes the ID tick off', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await tapKey(tester, 'declaration-id-checked');
      await tapKey(tester, 'idcard-front');
      await tapKey(tester, 'idcard-back');
      await tapKey(tester, 'declaration-id-checked');
      final tick = find.byKey(const Key('declaration-id-checked'));
      expect(
        find.descendant(of: tick, matching: find.byType(Checkbox)),
        findsOneWidget,
      );
      expect(tester.getSemantics(tick), isSemantics(isChecked: true));
      await tapKey(tester, 'idcard-front-remove');
      expect(tester.getSemantics(tick), isSemantics(isChecked: false));
      await saveOnly(tester);
      expect(store.devices.single.sellerIdVerified, isFalse);
    });

    testWidgets('"Add another ID proof" is a full-width button', (
      tester,
    ) async {
      await pumpForm(tester);
      await fillValid(tester);
      await tapKey(tester, 'declaration-id-checked');
      await tapKey(tester, 'idcard-front');
      await tapKey(tester, 'idcard-back');
      final add = tester.getRect(find.byKey(const Key('add-extra-id')));
      final card = tester.getRect(find.byKey(const Key('idcard-front')));
      expect(add.width, greaterThan(card.width * 1.8));
      expect(add.height, greaterThanOrEqualTo(48));
    });

    testWidgets('the ID tick asks for both ID photos first, right under it', (
      tester,
    ) async {
      await pumpForm(tester);
      await fillValid(tester);
      expect(find.byKey(const Key('idcard-front')), findsNothing);
      await tapKey(tester, 'declaration-id-checked');
      // Not ticked: the two photos are asked for instead.
      expect(
        find.text('Add both sides of the ID card first, then tick'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('idcard-front')), findsOneWidget);
      expect(find.byKey(const Key('idcard-back')), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(const Key('declaration-id-checked'))),
        isSemantics(isChecked: false),
      );
    });

    testWidgets('a returning seller\'s ID photos come from their last sale', (
      tester,
    ) async {
      await pumpForm(
        tester,
        seed: [
          SecondHandDevice(
            id: 'old',
            brand: 'Vivo',
            model: 'Y21',
            status: 'Sold',
            sellerCustomerId: 'c-ramesh',
            sellerName: 'Ramesh K',
            sellerPhone: '9876543210',
            idCardPhotos: const ['photo://id-front', 'photo://id-back'],
            purchasedAt: DateTime(2026, 10, 2),
          ),
        ],
      );
      await pickSeller(tester, 'rames', 'c-ramesh');
      await tester.tap(find.byKey(const Key('step-5')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('idcard-from-earlier')), findsOneWidget);
      // So the tick goes on with one tap.
      await tapKey(tester, 'declaration-id-checked');
      expect(
        find.text('Add both sides of the ID card first, then tick'),
        findsNothing,
      );
    });

    testWidgets('no earlier sale with ID photos: the ones on their customer '
        'record are used', (tester) async {
      await pumpForm(tester);
      await lastCustomers.save(
        lastCustomers
            .byId('c-ramesh')!
            .copyWith(
              idPhotos: const ['photo://rec-front', 'photo://rec-back'],
            ),
      );
      await tester.pumpAndSettle();
      await pickSeller(tester, 'rames', 'c-ramesh');
      await tester.tap(find.byKey(const Key('step-5')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('idcard-from-customer')), findsOneWidget);
      expect(find.byKey(const Key('idcard-from-earlier')), findsNothing);
      // Both sides are there, so the tick goes on with one tap.
      await tapKey(tester, 'declaration-id-checked');
      expect(
        find.text('Add both sides of the ID card first, then tick'),
        findsNothing,
      );
    });

    testWidgets('an earlier sale\'s ID photos come before the customer '
        'record\'s', (tester) async {
      await pumpForm(
        tester,
        seed: [
          SecondHandDevice(
            id: 'old',
            brand: 'Vivo',
            model: 'Y21',
            status: 'Sold',
            sellerCustomerId: 'c-ramesh',
            sellerName: 'Ramesh K',
            sellerPhone: '9876543210',
            idCardPhotos: const ['photo://id-front', 'photo://id-back'],
            purchasedAt: DateTime(2026, 10, 2),
          ),
        ],
      );
      await lastCustomers.save(
        lastCustomers
            .byId('c-ramesh')!
            .copyWith(
              idPhotos: const ['photo://rec-front', 'photo://rec-back'],
            ),
      );
      await tester.pumpAndSettle();
      await pickSeller(tester, 'rames', 'c-ramesh');
      await tester.tap(find.byKey(const Key('step-5')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('idcard-from-earlier')), findsOneWidget);
      expect(find.byKey(const Key('idcard-from-customer')), findsNothing);
    });

    testWidgets('untouched, nothing is claimed but the signature', (
      tester,
    ) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await saveOnly(tester);

      final saved = store.devices.single;
      expect(saved.agreementAcceptedAt, isNull);
      expect(saved.sellerIdVerified, isFalse);
      expect(saved.sellerSignature, _signedPng);
    });

    testWidgets('a new purchase is not saved unsigned; it goes to the '
        'signature', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await tapKey(tester, 'signature-clear');
      await saveOnly(tester);
      expect(store.devices, isEmpty);
      expect(find.text('Step 6 of 6 · draft saved'), findsOneWidget);
      expect(
        find.text('The seller has to sign before the phone is bought'),
        findsOneWidget,
      );
    });

    testWidgets('a signature drawn with a finger is saved as a picture', (
      tester,
    ) async {
      SignatureField.debugSigner = null;
      final store = await pumpForm(tester);
      await fillValid(tester);
      // Signed full screen: a page of its own that does not move under
      // the finger.
      final pad = find.descendant(
        of: find.byKey(const Key('signature-full-pad')),
        matching: find.byKey(const Key('signature-pad')),
      );
      await tester.drag(pad, const Offset(120, 30));
      await tester.pump();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('signature-done')));
        // The picture is encoded off the UI thread; under a full test run
        // 300 ms was sometimes not enough.
        await Future<void>.delayed(const Duration(milliseconds: 1500));
      });
      await tester.pumpAndSettle();
      await saveOnly(tester);

      expect(
        store.devices.single.sellerSignature,
        startsWith('data:image/png;base64,'),
      );
    });

    testWidgets('battery health is saved as a number', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await fill(tester, 'batteryHealth', '88');
      await saveOnly(tester);
      expect(store.devices.single.batteryHealth, 88);
    });

    // Owner, 2026-12-28: "need password option. To store pin, pattern
    // password and none."
    testWidgets(
      'the phone lock: nothing picked to start, a PIN typed is saved, opens '
      'again on edit, and another lock clears the old code',
      (tester) async {
        final store = await pumpForm(tester);
        await fillValid(tester);
        await step(tester, 2);
        // Three choices, none picked, no code box yet (owner, 2026-12-29: no
        // "None", the picked one tapped again comes off).
        expect(
          find.byKey(const Key('option-purchase-lock-None')),
          findsNothing,
        );
        for (final l in ['PIN', 'Pattern', 'Password']) {
          expect(find.byKey(Key('option-purchase-lock-$l')), findsOneWidget);
        }
        expect(find.byKey(const Key('purchase-lockValue')), findsNothing);
        // Cancel: still no lock (owner, 2026-12-29: a small form on top).
        await tapKey(tester, 'option-purchase-lock-PIN');
        await tapKey(tester, 'small-form-cancel');
        expect(find.byKey(const Key('purchase-lock-code')), findsNothing);
        await tapKey(tester, 'option-purchase-lock-PIN');
        await fill(tester, 'lockValue', '4821');
        await tapKey(tester, 'lock-done');
        expect(
          find.descendant(
            of: find.byKey(const Key('purchase-lock-code')),
            matching: find.text('4821'),
          ),
          findsOneWidget,
        );
        await saveOnly(tester);
        await tester.pumpAndSettle();
        final saved = store.devices.single;
        expect(saved.lockType, 'PIN');
        expect(saved.lockValue, '4821');

        await tester.pumpWidget(const SizedBox());
        final again = await pumpForm(
          tester,
          seed: [saved],
          home: PurchaseForm(existing: saved),
        );
        await step(tester, 2);
        await tapKey(tester, 'purchase-lock-code');
        final box = tester.widget<EditableText>(
          find.descendant(
            of: find.byKey(const Key('purchase-lockValue')),
            matching: find.byType(EditableText),
          ),
        );
        expect(box.controller.text, '4821');
        await tapKey(tester, 'small-form-cancel');
        // A pattern is drawn, not typed: the line goes, the button comes.
        await tapKey(tester, 'option-purchase-lock-Pattern');
        expect(find.byKey(const Key('purchase-lock-code')), findsNothing);
        expect(find.byKey(const Key('purchase-pattern-open')), findsOneWidget);
        await tapKey(tester, 'option-purchase-lock-Pattern');
        expect(find.byKey(const Key('purchase-pattern-open')), findsNothing);
        await saveOnly(tester);
        await tester.pumpAndSettle();
        final cleared = again.byId(saved.id)!;
        expect(cleared.lockType, 'None');
        expect(cleared.lockValue, '');
      },
    );

    testWidgets('a phone sent to repair takes its lock to the job', (
      tester,
    ) async {
      await pumpForm(tester);
      await fillValid(tester);
      await step(tester, 2);
      await tapKey(tester, 'option-purchase-lock-Password');
      await fill(tester, 'lockValue', 'ravi2026');
      await tapKey(tester, 'lock-done');
      await tapText(tester, 'Send to repair');
      await tester.tap(
        find
            .byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith(
                    'option-stock-complaint-',
                  ),
            )
            .first,
      );
      await tester.tap(find.byKey(const Key('stock-send')));
      await tester.pumpAndSettle();
      await saveOnly(tester);
      final job = lastService.orders.single;
      expect(job.lockType, 'Password');
      expect(job.lockValue, 'ravi2026');
    });

    testWidgets('brand, RAM and storage are one tap', (tester) async {
      await pumpForm(tester);
      await step(tester, 1);
      final ram = find.byKey(const Key('option-ram-8GB'));
      await tester.ensureVisible(ram);
      await tester.pumpAndSettle();
      await tester.tap(ram);
      await tester.pumpAndSettle();
      final field = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('purchase-ram')),
          matching: find.byType(EditableText),
        ),
      );
      expect(field.controller.text, '8GB');
      expect(find.byKey(const Key('option-rom-128GB')), findsOneWidget);
      expect(find.byKey(const Key('option-brand-Samsung')), findsOneWidget);
    });

    testWidgets('the IMEI box has a camera button', (tester) async {
      await pumpForm(tester);
      await step(tester, 1);
      expect(find.byKey(const Key('imei-scan')), findsOneWidget);
    });

    testWidgets('the scan card is on the Phone step, not over the seller '
        '(owner, 2026-12-17)', (tester) async {
      await pumpForm(tester);
      final card = find.byKey(const Key('imei-top-card'));
      expect(card, findsNothing);
      await step(tester, 1);
      expect(card, findsOneWidget);
      expect(find.byKey(const Key('imei-scan-top')), findsOneWidget);
      expect(
        tester.getTopLeft(card).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('purchase-brand'))).dy),
      );
    });

    testWidgets('Next with a box empty puts the cursor in it', (tester) async {
      await pumpForm(tester);
      await step(tester, 1);
      await tester.tap(find.byKey(const Key('wizard-next')));
      await tester.pumpAndSettle();
      // Still on the Phone step, in the first box that needs something.
      final brand = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('purchase-brand')),
          matching: find.byType(EditableText),
        ),
      );
      expect(brand.focusNode.hasFocus, isTrue);
      expect(find.text('Brand is needed'), findsOneWidget);
    });

    testWidgets('required boxes carry a red *', (tester) async {
      await pumpForm(tester);
      await step(tester, 1);
      expect(
        find.descendant(
          of: find.byKey(const Key('purchase-brand')),
          matching: find.byType(RequiredMark),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('purchase-imei2')),
          matching: find.byType(RequiredMark),
        ),
        findsNothing,
      );
    });

    testWidgets('the serial box has a camera button too', (tester) async {
      await pumpForm(tester);
      await step(tester, 1);
      expect(
        find.descendant(
          of: find.byKey(const Key('purchase-serial')),
          matching: find.byKey(const Key('serial-scan')),
        ),
        findsOneWidget,
      );
    });
  });

  group('drafts', () {
    testWidgets('typing is kept, under a key of its own', (tester) async {
      final drafts = InMemoryDraftStore();
      await pumpForm(tester, drafts: drafts);
      await fill(tester, 'brand', 'Vivo');
      await tester.pumpAndSettle();

      final draft = (await drafts.list(kPurchaseDraftPrefix)).single;
      expect(draft.key, startsWith('$kPurchaseDraftPrefix-'));
      expect(draft.values['brand'], 'Vivo');
    });

    testWidgets('half-filled, Back asks what the X asks, and leaving '
        'keeps it', (tester) async {
      final drafts = InMemoryDraftStore();
      await pumpForm(
        tester,
        drafts: drafts,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open-purchase'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PurchaseForm()),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('open-purchase')));
      await tester.pumpAndSettle();
      await fill(tester, 'brand', 'Vivo');
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Leave this form?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirm-no')));
      await tester.pumpAndSettle();
      expect(find.byType(PurchaseForm), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('leave-confirm')));
      await tester.pumpAndSettle();
      expect(find.byType(PurchaseForm), findsNothing);
      final draft = (await drafts.list(kPurchaseDraftPrefix)).single;
      expect(draft.values['brand'], 'Vivo');
    });

    testWidgets('the X asks once, and leaving keeps the draft', (tester) async {
      final drafts = InMemoryDraftStore();
      await pumpForm(tester, drafts: drafts);
      await fill(tester, 'brand', 'Vivo');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('form-close')));
      await tester.pumpAndSettle();
      expect(find.text('Leave this form?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('leave-confirm')));
      await tester.pumpAndSettle();
      expect(await drafts.list(kPurchaseDraftPrefix), hasLength(1));
    });

    testWidgets('opening a new form is not "carried on" from anything', (
      tester,
    ) async {
      final drafts = InMemoryDraftStore();
      await pumpForm(tester, drafts: drafts);
      await tester.pumpAndSettle();
      // Opened and left without typing: the next one starts clean.
      await pumpForm(
        tester,
        drafts: drafts,
        home: const PurchaseForm(key: Key('again')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('purchase-resumed')), findsNothing);
    });

    testWidgets('a new purchase starts empty; the kept one opens whole, on '
        'its step', (tester) async {
      final drafts = InMemoryDraftStore();
      await pumpForm(tester, drafts: drafts);
      await tapKey(tester, 'intake-dead');
      await fill(tester, 'brand', 'Vivo');
      await tapKey(tester, 'ram-not-sure');
      await tester.pumpAndSettle();
      final kept = (await drafts.list(kPurchaseDraftPrefix)).single;
      await pumpForm(
        tester,
        drafts: drafts,
        home: const PurchaseForm(key: Key('new')),
      );
      expect(find.byKey(const Key('intake-dead')), findsOneWidget);
      expect(find.byKey(const Key('purchase-resumed')), findsNothing);
      expect(await drafts.list(kPurchaseDraftPrefix), hasLength(1));
      await pumpForm(
        tester,
        drafts: drafts,
        home: PurchaseForm(key: const Key('again'), draft: kept.key),
      );
      expect(find.text('Step 2 of 6 · draft saved'), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(
              find.descendant(
                of: find.byKey(const Key('ram-not-sure')),
                matching: find.byType(ChoiceChip),
              ),
            )
            .selected,
        isTrue,
      );
      await step(tester, 0);
      expect(find.byKey(const Key('intake-picked-dead')), findsOneWidget);
    });

    testWidgets('a scanned phone beats yesterday\'s draft', (tester) async {
      final drafts = InMemoryDraftStore();
      await pumpForm(tester, drafts: drafts);
      await fill(tester, 'imei', '490154203237518');
      await tester.pumpAndSettle();
      await pumpForm(
        tester,
        drafts: drafts,
        home: const PurchaseForm(
          key: Key('scanned'),
          prefill: IntakePrefill(imei: '354879104523681'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('step-1')));
      await tester.pumpAndSettle();
      final imei = tester.widget<TextField>(
        find.byKey(const Key('purchase-imei')),
      );
      expect(imei.controller!.text, '354879104523681');
    });

    testWidgets('a saved form leaves no draft behind', (tester) async {
      final drafts = InMemoryDraftStore();
      await pumpForm(tester, drafts: drafts);
      await fillValid(tester);
      await saveOnly(tester);

      expect(await drafts.list(kPurchaseDraftPrefix), isEmpty);
    });
  });

  group('several phones from one seller', () {
    Widget opener() => Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => openPurchaseSheet(context),
          child: const Text('Buy phone'),
        ),
      ),
    );

    testWidgets('buy another: the seller carries over, both share a batch', (
      tester,
    ) async {
      final store = await pumpForm(tester, home: opener());
      await tester.tap(find.text('Buy phone'));
      await tester.pumpAndSettle();
      await fillValid(tester, brand: 'Samsung', model: 'Galaxy A54');
      await tapKey(tester, 'form-more');
      await tapKey(tester, 'purchase-save-another');

      // The next phone: straight to the phone step, seller already there.
      expect(find.byKey(const Key('purchase-batch-banner')), findsOneWidget);
      expect(find.text('Another phone from Ramesh Kumar'), findsOneWidget);
      // Asked here, so nobody has to go back to the seller for it.
      await tester.tap(find.byKey(const Key('intake-works')));
      await tester.pumpAndSettle();
      await fill(tester, 'brand', 'Vivo');
      await fill(tester, 'model', 'Y21');
      await fill(tester, 'ram', '4GB');
      await fill(tester, 'rom', '64GB');
      await fill(tester, 'imei', '356938035643809');
      await fill(tester, 'purchasePrice', '3000');
      await fill(tester, 'askingPrice', '5000');
      await payInFull(tester);
      await tapKey(tester, 'photo-front');
      await saveOnly(tester);

      expect(store.devices, hasLength(2));
      expect(store.devices.map((d) => d.batchId).toSet(), hasLength(1));
      expect(store.devices.first.batchId, isNotEmpty);
      expect(store.devices.map((d) => d.sellerName).toSet(), {'Ramesh Kumar'});
      expect(store.devices.map((d) => d.sellerPhone).toSet(), {'9876543210'});
      // The first went on the shelf with its sticker (the button prints);
      // the second was saved with plain Save.
      expect(store.devices.where((d) => d.labelNumber != null), hasLength(1));
    });
  });

  group('fix prompt 108, B5 and B6: more ID, and the ID at step 1', () {
    testWidgets('the ID taken at step 1 is already done at step 6, and a '
        'live photo of the seller is kept', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await step(tester, 0);
      await tapKey(tester, 'step1-idcard-front');
      await tapKey(tester, 'step1-idcard-back');
      await tapKey(tester, 'step1-idcard-face');
      await tapKey(tester, 'declaration-agreed');
      // No second entry: the tick takes, no "add both sides" asked.
      await tapKey(tester, 'declaration-id-checked');
      expect(
        find.text('Add both sides of the ID card first, then tick'),
        findsNothing,
      );
      await saveOnly(tester);
      final saved = store.devices.single;
      expect(saved.sellerIdVerified, isTrue);
      expect(saved.idCardPhotos.every((p) => p.isNotEmpty), isTrue);
      expect(saved.sellerPhoto, isNotEmpty);
    });

    testWidgets('up to two more ID proofs, each a type and a photo', (
      tester,
    ) async {
      final store = await pumpForm(tester);
      await fillValid(tester);
      await tapKey(tester, 'declaration-agreed');
      await tapKey(tester, 'declaration-id-checked');
      await tapKey(tester, 'idcard-front');
      await tapKey(tester, 'idcard-back');
      await tapKey(tester, 'declaration-id-checked');
      // Each in a small form of its own; Cancel adds nothing.
      await tapKey(tester, 'add-extra-id');
      await tapKey(tester, 'small-form-cancel');
      expect(find.byKey(const Key('extra-id-0')), findsNothing);
      await tapKey(tester, 'add-extra-id');
      await tapKey(tester, 'extra-id-0-PAN');
      await tapKey(tester, 'extra-id-done');
      await tapKey(tester, 'add-extra-id');
      await tapKey(tester, 'extra-id-1-photo');
      await tapKey(tester, 'extra-id-done');
      // Two more is the most.
      expect(find.byKey(const Key('add-extra-id')), findsNothing);
      // Half an ID is refused, in a sentence.
      await saveOnly(tester);
      expect(store.devices, isEmpty);
      expect(
        find.text('Each extra ID needs its type and a photo, or remove it'),
        findsWidgets,
      );
      await tapKey(tester, 'extra-id-0');
      await tapKey(tester, 'extra-id-0-photo');
      await tapKey(tester, 'extra-id-done');
      await tapKey(tester, 'extra-id-remove-1');
      await saveOnly(tester);
      final saved = store.devices.single;
      expect(saved.extraIds, hasLength(1));
      expect(saved.extraIds.single.type, 'PAN');
      expect(saved.extraIds.single.photo, isNotEmpty);
    });
  });

  test('extra IDs and the seller photo survive saving', () {
    final d = SecondHandDevice(
      id: 'x',
      brand: 'Honor',
      model: 'X',
      extraIds: const [ExtraId(type: 'PAN', photo: 'p://1')],
      sellerPhoto: 'p://face',
    );
    final back = SecondHandDevice.fromMap('x', d.toMap());
    expect(back.extraIds.single.type, 'PAN');
    expect(back.extraIds.single.photo, 'p://1');
    expect(back.sellerPhoto, 'p://face');
    expect(SecondHandDevice.fromMap('x', {'brand': 'Honor'}).extraIds, isEmpty);
  });

  group('the seller\'s address (every form that names a person asks)', () {
    testWidgets('the seller panel has an address box; what is typed is kept '
        'on the phone and on the seller\'s record', (tester) async {
      final store = await pumpForm(tester);
      await fillValid(tester, brand: 'Samsung', model: 'Galaxy A54');
      await fillMore(tester, line: '12 Main Road', city: 'Salem');
      await saveOnly(tester);
      await tester.pumpAndSettle();
      expect(store.devices.single.sellerAddress, '12 Main Road, Salem');
      // Kept on Ramesh, so the next form that finds him already has it.
      expect(lastCustomers.byId('c-ramesh')!.address, '12 Main Road, Salem');
    });

    testWidgets('no address on their record: it is asked for, and the line '
        'stays with what was typed', (tester) async {
      await pumpForm(tester);
      await pickSeller(tester, 'rames', 'c-ramesh');
      // The second number is on the record, the address is not.
      await tapKey(tester, 'purchase-seller-more');
      expect(find.byKey(const Key('purchase-sellerAltPhone')), findsNothing);
      await tapKey(tester, 'small-form-cancel');
      await fillMore(tester, line: '12 Main Road', city: 'Salem');
      expect(await _addressBoxes(tester), ('12 Main Road', 'Salem', ''));
    });

    testWidgets('a second number that is wrong is said in the small form, '
        'and a right one is saved', (tester) async {
      final store = await pumpForm(tester);
      await lastCustomers.save(
        const Customer(id: 'c-mani', name: 'Mani S', phone: '9000011112'),
      );
      await fillValid(tester);
      await tapKey(tester, 'change-seller');
      await pickSeller(tester, 'mani', 'c-mani');
      await tapKey(tester, 'purchase-no-id');
      await fillMore(tester, number: '9000011112');
      expect(find.text('That is the same number as above'), findsOneWidget);
      await fill(tester, 'sellerAltPhone', '9000011113');
      await tapKey(tester, 'seller-more-done');
      await sign(tester);
      await saveOnly(tester);
      expect(store.devices.single.sellerAltPhone, '9000011113');
    });

    testWidgets('a seller picked from the book comes with their address', (
      tester,
    ) async {
      await pumpForm(tester);
      await lastCustomers.save(
        const Customer(
          id: 'c-meena',
          name: 'Meena S',
          phone: '9000011111',
          address: '5 Temple Street, Erode',
        ),
      );
      await pickSeller(tester, 'meena', 'c-meena');
      // On their record already, so not asked again (owner, 2026-12-19).
      expect(find.byKey(const Key('purchase-seller-more')), findsNothing);
      // Edit still has all of it.
      await tapKey(tester, 'edit-seller');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('customer-address-line')))
            .controller!
            .text,
        '5 Temple Street',
      );
    });

    testWidgets('a saved address is on the phone, and is not wiped', (
      tester,
    ) async {
      final store = await pumpForm(tester);
      // Ramesh, who is already in the book, now with an address.
      await lastCustomers.save(
        const Customer(
          id: 'c-ramesh',
          name: 'Ramesh Kumar',
          phone: '9876543210',
          address: '5 Temple Street, Erode',
        ),
      );
      await fillValid(tester, brand: 'Samsung', model: 'Galaxy A54');
      // Saved again without an ID number: the tick says so.
      await tapKey(tester, 'purchase-no-id');
      await saveOnly(tester);
      await tester.pumpAndSettle();
      expect(store.devices.single.sellerAddress, '5 Temple Street, Erode');
      expect(lastCustomers.byId('c-ramesh')!.address, '5 Temple Street, Erode');
    });
  });

  // The owner, 2026-12-13: a repair customer's phone can be bought into
  // stock, with the money, every field, the seller's signature and ID.
  group('buying a repair customer\'s phone', () {
    ServiceOrder job({String? customerId}) => ServiceOrder(
      id: 'so-9',
      orderNumber: 'SO-20261210-009',
      customerId: customerId,
      customerName: 'Selvi P',
      customerPhone: '9012345678',
      customerAddress: '12 Gandhi Road, Madurai',
      brand: 'Honor',
      model: 'Hot 30',
      imei: '490154203237518',
      complaints: const ['Display broken'],
      estimatedPrice: 2000,
      status: 'Completed',
    );
    const note = 'Bought from repair job SO-20261210-009';

    String box(WidgetTester tester, String key) => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(Key('purchase-$key')),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .text;

    /// What the repair cannot say: the rest of the phone, the price, a photo.
    Future<void> finish(WidgetTester tester) async {
      await tapKey(tester, 'intake-works');
      await fill(tester, 'ram', '8GB');
      await fill(tester, 'rom', '128GB');
      await fill(tester, 'purchasePrice', '6000');
      await tapKey(tester, 'purchase-pay-Cash');
      await fill(tester, 'paidNow', '4000');
      await fill(tester, 'askingPrice', '9000');
      await tapKey(tester, 'photo-front');
    }

    testWidgets('the phone and the customer come filled in; the seller '
        'still signs, and is paid as for any purchase', (tester) async {
      final store = await pumpForm(
        tester,
        home: PurchaseForm(fromRepair: job(), repairNote: note),
      );
      // The seller is the repair's customer, not an empty search.
      expect(find.text('Selvi P'), findsOneWidget);
      expect(find.text('9012345678'), findsOneWidget);
      expect(find.byKey(const Key('purchase-sellerSearch')), findsNothing);
      expect(await _addressBoxes(tester), ('12 Gandhi Road', 'Madurai', ''));
      await step(tester, 1);
      expect(box(tester, 'brand'), 'Honor');
      expect(box(tester, 'model'), 'Hot 30');
      expect(box(tester, 'imei'), '490154203237518');
      await finish(tester);

      // Not signed, not bought.
      await saveOnly(tester);
      expect(store.devices, isEmpty);

      await sign(tester);
      // Signed, but no ID yet: a repair customer's phone is not bought
      // without it (owner, 2026-12-13).
      await saveOnly(tester);
      expect(store.devices, isEmpty);
      expect(
        find.text("Add the seller's ID: its number, or photos of both sides"),
        findsWidgets,
      );

      // The failed save went back to the seller's step: the ID card's two
      // sides, taken there, are enough.
      await tapKey(tester, 'step1-idcard-front');
      await tapKey(tester, 'step1-idcard-back');
      await saveOnly(tester);
      final saved = store.devices.single;
      expect(saved.hasIdCardPhotos, isTrue);
      expect(saved.brand, 'Honor');
      expect(saved.imei, '490154203237518');
      expect(saved.sellerName, 'Selvi P');
      expect(saved.sellerPhone, '9012345678');
      expect(saved.sellerAddress, '12 Gandhi Road, Madurai');
      expect(saved.sellerSignature, isNotEmpty);
      expect(saved.notes, note);
      expect(saved.purchasePrice, 6000);
      expect(saved.paidToSeller, 4000);
      expect(saved.isSold, isFalse);
    });

    testWidgets('a customer on the books comes with their other number and '
        'ID, and the phone is filed under them', (tester) async {
      final store = await pumpForm(
        tester,
        home: PurchaseForm(
          fromRepair: job(customerId: 'c-ramesh'),
          repairNote: note,
        ),
      );
      expect(find.text('Ramesh Kumar'), findsOneWidget);
      await finish(tester);
      await sign(tester);
      await saveOnly(tester);
      final saved = store.devices.single;
      expect(saved.sellerCustomerId, 'c-ramesh');
      expect(saved.sellerPhone, '9876543210');
      expect(saved.sellerAltPhone, '9123456780');
      expect(saved.sellerIdProof, 'Aadhaar 4412');
      // The book has no address for them: the one on the job is used.
      expect(saved.sellerAddress, '12 Gandhi Road, Madurai');
    });

    testWidgets('a customer who sold here before: their ID photos come from '
        'that sale', (tester) async {
      await pumpForm(
        tester,
        seed: [
          SecondHandDevice(
            id: 'old',
            brand: 'Vivo',
            model: 'Y21',
            status: 'Sold',
            sellerCustomerId: 'c-ramesh',
            sellerName: 'Ramesh Kumar',
            sellerPhone: '9876543210',
            idCardPhotos: const ['photo://id-front', 'photo://id-back'],
            purchasedAt: DateTime(2026, 10, 2),
          ),
        ],
        home: PurchaseForm(
          fromRepair: job(customerId: 'c-ramesh'),
          repairNote: note,
        ),
      );
      await step(tester, 5);
      expect(find.byKey(const Key('idcard-from-earlier')), findsOneWidget);
    });

    testWidgets('a half-typed purchase from someone else is neither carried '
        'in nor lost', (tester) async {
      final drafts = InMemoryDraftStore();
      await pumpForm(tester, drafts: drafts);
      await pickSeller(tester, 'rames', 'c-ramesh');
      await sign(tester);
      await pumpForm(
        tester,
        drafts: drafts,
        home: PurchaseForm(
          key: const Key('from-repair'),
          fromRepair: job(),
          repairNote: note,
        ),
      );
      await tester.pumpAndSettle();
      // Not Ramesh, and not Ramesh's signature.
      expect(find.text('Selvi P'), findsOneWidget);
      expect(find.text('Ramesh Kumar'), findsNothing);
      // Only opened: no draft of its own yet.
      expect(
        await drafts.read(draftKey('second_hand', id: 'repair-so-9')),
        isNull,
      );
      // Ramesh's purchase is still there for later.
      final his = (await drafts.list(kPurchaseDraftPrefix)).single;
      expect(his.values['sellerName'], 'Ramesh Kumar');
      expect(his.values['sellerSignature'], isNotEmpty);
    });

    testWidgets('the repair\'s own unfinished purchase is picked up again', (
      tester,
    ) async {
      final drafts = InMemoryDraftStore();
      await pumpForm(
        tester,
        drafts: drafts,
        home: PurchaseForm(fromRepair: job(), repairNote: note),
      );
      await fill(tester, 'purchasePrice', '5500');
      await tester.pumpAndSettle();
      await pumpForm(
        tester,
        drafts: drafts,
        home: PurchaseForm(
          key: const Key('again'),
          fromRepair: job(),
          repairNote: note,
        ),
      );
      await tester.pumpAndSettle();
      // On the step it was left on.
      expect(box(tester, 'purchasePrice'), '5,500');
      expect(find.byKey(const Key('purchase-resumed')), findsOneWidget);
      await step(tester, 0);
      expect(find.text('Selvi P'), findsOneWidget);
    });
  });
}

/// What the three address boxes hold: line, city, pincode. Opens their small
/// form and closes it again.
Future<(String, String, String)> _addressBoxes(WidgetTester tester) async {
  await tapKey(tester, 'purchase-seller-more');
  String text(String box) => tester
      .widget<TextField>(find.byKey(Key('purchase-sellerAddress-$box')))
      .controller!
      .text;
  final held = (text('line'), text('city'), text('pincode'));
  await tapKey(tester, 'small-form-cancel');
  return held;
}

/// A label registry with no number to give: no internet, none kept on the
/// phone.
class _NoNumberLabels extends InMemoryLabelStore {
  _NoNumberLabels({required super.targets});

  @override
  Future<LabelAssignment> assign(LabelTargetKind kind, String recordId) async =>
      throw const NeedsInternet(kNeedsInternetLabel);
}
