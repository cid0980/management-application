import 'dart:convert';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fm_shop/domain/sales/sale.dart' show Collection, Sale;
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/next_step.dart';
import 'package:flutter_test/flutter_test.dart';

import '../form_steps.dart';

import '../customer_pick.dart';

import '../more.dart';

import 'package:fm_shop/domain/labels/intake_prefill.dart';

import '../chips.dart';

import 'package:fm_shop/ui/widgets/pay_tiles.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/data/second_hand_repository.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/data/shop_photos.dart';
import 'package:fm_shop/ui/screens/sales/sale_form_sheet.dart';
import 'package:fm_shop/data/product_repository.dart';
import 'package:fm_shop/data/sales_repository.dart';
import 'package:fm_shop/data/label_repository.dart';
import 'package:fm_shop/data/offline_write.dart';
import 'package:fm_shop/data/firestore_errors.dart' show kErrNoInternet;
import 'package:fm_shop/domain/labels/label_entry.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/domain/labels/label_target.dart';
import 'package:fm_shop/domain/printing/sticker_layout.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_repair.dart' show jobRepairCost;
import 'package:fm_shop/ui/screens/second_hand/second_hand_form_sheet.dart';
import 'package:fm_shop/domain/common/counters.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/checkup/checkup_code.dart';
import 'package:fm_shop/domain/service/checklist.dart';
import 'package:fm_shop/ui/widgets/checkup_scan.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';
import 'package:fm_shop/ui/screens/service/hand_over_page.dart';
import 'package:fm_shop/ui/screens/service/hand_over_page.dart'
    as hand_over
    show openHandOver;
import 'package:fm_shop/ui/screens/service/service_detail_screen.dart';

import '../folds.dart';

import 'package:fm_shop/ui/screens/service/service_form_sheet.dart';
import 'package:fm_shop/ui/screens/service/service_list_screen.dart';
import 'package:fm_shop/ui/screens/service/outside_labour_screen.dart';

const _checklist = ['Display OK', 'Charging tested'];

/// The settings store the last pumped screen was given, so a test can read
/// what a form filed.
late InMemorySettingsStore lastSettings;

ServiceOrder _o(
  String id, {
  String status = 'In Progress',
  Map<String, bool>? checklist,
  num? finalPrice,
  DateTime? expected,
}) => ServiceOrder(
  id: id,
  orderNumber: 'SO-20260304-001',
  customerId: 'c-1',
  customerName: 'Ramesh K',
  customerPhone: '9876543210',
  brand: 'Samsung',
  model: 'Galaxy M14',
  imei: '354879104523681',
  complaints: const ['Not charging'],
  estimatedPrice: 1400,
  rawMaterialCost: 650,
  technician: 'Suresh',
  status: status,
  finalPrice: finalPrice,
  checklist: checklist ?? const {},
  receivedAt: DateTime(2026, 3, 1),
  expectedCompletionAt: expected ?? DateTime.now().add(const Duration(days: 2)),
);

late InMemoryCustomerStore lastBook;

/// The bills of the last [pumpService].
late InMemorySalesStore lastSales;

/// A shop whose list holds only recent jobs (as on the phone); [far] are
/// older ones only the server has, found by phone or job number.
class _WindowedJobs extends InMemoryServiceStore {
  _WindowedJobs(this.far)
    : super(
        seed: [],
        checklist: _checklist,
        counter: InMemoryCounter(),
        today: DateTime(2026, 3, 4),
      );

  final List<ServiceOrder> far;

  @override
  DateTime? get liveSince => DateTime(2026, 1, 1);

  @override
  Future<List<ServiceOrder>> fetchOlder({
    String? customerId,
    String? phone,
    String? number,
    String? imei,
  }) async => [
    for (final o in far)
      if (o.customerPhone == phone ||
          o.orderNumber == number ||
          (imei != null && imei.isNotEmpty && o.imei == imei))
        o,
  ];
}

/// What the last pumped screen sent to the label printer.
late RecordingPrintServer lastPrinter;

/// Opens the form as the + above the bottom bar does. The + belongs to the
/// app's shell, not to this page (navigation_test taps the real one).
Future<void> openNewRepair(WidgetTester tester) async {
  openServiceSheet(tester.element(find.byType(ServiceListScreen)));
  await tester.pumpAndSettle();
}

Future<InMemoryServiceStore> pumpService(
  WidgetTester tester,
  Widget screen, {
  List<ServiceOrder>? seed,
  bool isAdmin = false,
  DraftStore? drafts,
  List<SecondHandDevice> stock = const [],
  bool openAll = true,
  InMemoryServiceStore? store,
  LabelRepository Function(InMemoryServiceStore service)? labels,
  String usualPay = '',
}) async {
  tester.view.physicalSize = const Size(520, 3200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final service =
      store ??
      InMemoryServiceStore(
        seed: seed ?? [],
        checklist: _checklist,
        counter: InMemoryCounter(),
        today: DateTime(2026, 3, 4),
      );
  final customers = InMemoryCustomerStore();
  lastBook = customers;
  final auth = AuthState();
  await auth.signInLocally(
    email: 'a@b.c',
    role: isAdmin ? Role.admin : Role.staff,
  );
  addTearDown(service.dispose);
  addTearDown(customers.dispose);
  addTearDown(auth.dispose);

  final settingsStore = InMemorySettingsStore();

  addTearDown(settingsStore.dispose);
  // The shop's usual way to pay (owner, 2026-12-29); none unless given.
  if (usualPay.isNotEmpty) await settingsStore.setUsualPay(usualPay);
  lastSettings = settingsStore;
  // The shop's second-hand stock: where a repair customer's phone goes when
  // the shop buys it.
  final secondHand = InMemorySecondHandStore(seed: stock);
  addTearDown(secondHand.dispose);
  // The bill a repair is handed back on (owner, 2026-12-24).
  final products = InMemoryProductStore(seed: const []);
  addTearDown(products.dispose);
  final sales = InMemorySalesStore(
    stock: secondHand,
    products: products,
    customers: customers,
  );
  addTearDown(sales.dispose);
  lastSales = sales;

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<SettingsRepository>.value(value: settingsStore),
        ChangeNotifierProvider<ServiceRepository>.value(value: service),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        ChangeNotifierProvider<SecondHandRepository>.value(value: secondHand),
        ChangeNotifierProvider<ProductRepository>.value(value: products),
        ChangeNotifierProvider<SalesRepository>.value(value: sales),
        Provider<DraftStore>.value(value: drafts ?? InMemoryDraftStore()),
        ChangeNotifierProvider<LabelRepository>.value(
          value:
              labels?.call(service) ??
              InMemoryLabelStore(
                targets: {
                  LabelTargetKind.service: LabelTargetBinding(
                    snapshot: service.labelSnapshot,
                    attach: (_, _) async => null,
                  ),
                },
              ),
        ),
        Provider<PrintServer>.value(
          value: lastPrinter = RecordingPrintServer(),
        ),
      ],
      child: MaterialApp(home: screen),
    ),
  );
  await tester.pumpAndSettle();
  // The job page's sections start folded (layout B); these tests reach into
  // them, so they open them all first. 'the job page starts folded' checks
  // the folding itself.
  if (screen is ServiceDetailScreen && openAll) await openFolds(tester);
  return service;
}

/// The bottom bar's "More" sheet, and one row of it (the page keeps one big
/// button, the next step; everything else is in More).
Future<void> moreRow(WidgetTester tester, String key) async {
  await reveal(tester, find.byKey(const Key('repair-more')));
  await tester.tap(find.byKey(const Key('repair-more')));
  await tester.pumpAndSettle();
  await reveal(tester, find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<void> tapTab(WidgetTester tester, String label) =>
    tapChip(tester, label);

/// No IMEI typed on a new repair: ticked as not readable (owner,
/// 2026-12-24), as the counter now has to.
Future<void> noImei(WidgetTester tester) async {
  final f = find.byKey(const Key('imei-unreadable'));
  if (f.evaluate().isEmpty) await reveal(tester, f);
  if (f.evaluate().isEmpty) return;
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the job page starts folded, like the handset page', (
    tester,
  ) async {
    await pumpService(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [_o('a')],
      openAll: false,
    );
    // The job's summary over the top panel; the cards that are worked
    // from stay open.
    expect(find.byKey(const Key('repair-summary')), findsOneWidget);
    expect(find.text('Suresh'), findsOneWidget); // the technician's fold
    for (final name in [
      'lock',
      'technician',
      'money',
      'device',
      'complaints',
      'photos',
      'schedule',
    ]) {
      expect(find.byKey(Key('fold-$name')), findsOneWidget, reason: name);
    }
    expect(find.byKey(const Key('repair-money')), findsNothing);
    expect(find.byKey(const Key('technician-card')), findsNothing);

    // A tap opens one section; its arrow folds it again.
    await tester.tap(find.byKey(const Key('fold-money')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('repair-money')), findsOneWidget);
    await tester.tap(find.byKey(const Key('fold-money-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('repair-money')), findsNothing);
    expect(find.byKey(const Key('fold-money')), findsOneWidget);
  });

  testWidgets('the job page says a code or an IMEI was not given on purpose '
      '(flow review 45)', (tester) async {
    await pumpService(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [
        _o('a').copyWith(
          imei: '',
          lockType: 'PIN',
          lockValue: '',
          lockCodeNotGiven: true,
          imeiNotRead: true,
        ),
      ],
    );
    expect(find.text("No code, or the customer won't say"), findsOneWidget);
    expect(find.text("Can't read the IMEI"), findsWidgets);
  });

  group('the list', () {
    testWidgets('a job finished last month is not shown as an alarm', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceListScreen(),
        seed: [
          _o(
            'done',
            status: 'Completed',
            finalPrice: 1800,
            expected: DateTime(2026, 1, 1),
          ),
        ],
      );
      // Closed beats overdue: the Late tab (Overdue, shortened on its chip)
      // is empty and the row reads as finished.
      expect(chipLabelled('Late 0'), findsOneWidget);
      await tapTab(tester, 'Completed 1');
      // Its own status, and no "Overdue" alarm pill on the row.
      expect(find.widgetWithText(StatusPill, 'Completed'), findsOneWidget);
      expect(find.widgetWithText(StatusPill, 'Overdue'), findsNothing);
      expect(find.textContaining('late'), findsNothing);
    });

    testWidgets('an overdue job is in Overdue and reads as an alarm', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceListScreen(),
        seed: [
          _o(
            'late',
            expected: DateTime.now().subtract(const Duration(days: 2)),
          ),
        ],
      );
      expect(chipLabelled('Late 1'), findsOneWidget);
      // The corner tag says how late.
      expect(
        find.descendant(
          of: find.byKey(const Key('order-late-late')),
          matching: find.text('2 days late'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a status this build has never seen shows as itself', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceListScreen(),
        seed: [
          ServiceOrder.fromMap('x', {
            'orderNumber': 'SO-1',
            'brand': 'Vivo',
            'model': 'T2x',
            'status': 'Waiting For Spare',
            'complaints': ['Software / hanging'],
            'receivedAt': '2026-03-01T10:00:00.000Z',
            'expectedCompletionAt': DateTime.now()
                .add(const Duration(days: 2))
                .toIso8601String(),
          }),
        ],
      );
      expect(find.text('Waiting For Spare'), findsOneWidget);
      expect(chipLabelled('Open 1'), findsOneWidget);
    });

    testWidgets('My jobs: only the open jobs given to me', (tester) async {
      await pumpService(
        tester,
        const ServiceListScreen(),
        seed: [
          _o('a').copyWith(
            model: 'Mine Open',
            technicianUid: 'local-staff',
            technician: 'Me',
          ),
          _o('b').copyWith(
            model: 'Somebody Else',
            technicianUid: 'other',
            technician: 'Mani',
          ),
          _o(
            'c',
            status: 'Completed',
          ).copyWith(model: 'Mine Done', technicianUid: 'local-staff'),
        ],
      );
      final tab = find.byKey(const Key('service-tab-Mine'));
      expect(tab, findsOneWidget);
      await reveal(tester, tab);
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(find.text('Samsung Mine Open'), findsOneWidget);
      expect(find.text('Samsung Somebody Else'), findsNothing);
      expect(find.text('Samsung Mine Done'), findsNothing);
    });

    testWidgets('search covers the order number and the IMEI', (tester) async {
      await pumpService(tester, const ServiceListScreen(), seed: [_o('a')]);
      await reveal(tester, find.byKey(const Key('service-search')));
      await tester.enterText(
        find.byKey(const Key('service-search')),
        '354879104523681',
      );
      await tester.pumpAndSettle();
      expect(find.text('Samsung Galaxy M14'), findsOneWidget);

      await reveal(tester, find.byKey(const Key('service-search')));
      await tester.enterText(find.byKey(const Key('service-search')), 'iphone');
      await tester.pumpAndSettle();
      expect(find.textContaining('No match'), findsOneWidget);
    });
  });

  group("the customer's name on the job page", () {
    testWidgets('opens their page when the job is linked to them', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      final name = tester.widget<InkWell>(
        find.byKey(const Key('repair-customer-open')),
      );
      expect(name.onTap, isNotNull);
      expect(find.text('Ramesh K'), findsWidgets);
    });

    testWidgets('is plain text when the job has no customer record', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a').copyWith(customerId: '')],
      );
      expect(
        tester.widget(find.byKey(const Key('repair-customer-open'))),
        isNot(isA<InkWell>()),
      );
    });
  });

  group('searching older jobs', () {
    testWidgets('a phone number: Search older jobs finds a job the list does '
        'not hold', (tester) async {
      final old = _o(
        'old',
        status: 'Completed',
        finalPrice: 1400,
      ).copyWith(customerPhone: '9000000009', brand: 'Vivo', model: 'T2x');
      await pumpService(
        tester,
        const ServiceListScreen(),
        store: _WindowedJobs([old]),
      );
      await tester.enterText(
        find.byKey(const Key('service-search')),
        '90000 00009',
      );
      await tester.pumpAndSettle();
      expect(find.text('Vivo T2x'), findsNothing);
      await tester.tap(find.byKey(const Key('repairs-search-older')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('repairs-older-title')), findsOneWidget);
      expect(find.text('Vivo T2x'), findsOneWidget);
      // Asked once: the button is gone for the same search.
      expect(find.byKey(const Key('repairs-search-older')), findsNothing);
    });

    testWidgets('a name is not offered, and nothing older says so', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceListScreen(),
        store: _WindowedJobs(const []),
      );
      await tester.enterText(find.byKey(const Key('service-search')), 'Ravi');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('repairs-search-older')), findsNothing);
      await tester.enterText(
        find.byKey(const Key('service-search')),
        'SO-20250101-001',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('repairs-search-older')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('repairs-older-none')), findsOneWidget);
    });
  });

  group('the status sheet (More > Change status)', () {
    Future<void> openStatuses(WidgetTester tester) async {
      await reveal(tester, find.byKey(const Key('repair-more')));
      await tester.tap(find.byKey(const Key('repair-more')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('more-status')));
      await tester.tap(find.byKey(const Key('more-status')));
      await tester.pumpAndSettle();
    }

    testWidgets('Completed and Returned are not offered to anyone', (
      tester,
    ) async {
      for (final isAdmin in [false, true]) {
        await pumpService(
          tester,
          const ServiceDetailScreen(id: 'a'),
          seed: [_o('a')],
          isAdmin: isAdmin,
        );
        await openStatuses(tester);
        expect(find.byKey(const Key('status-Completed')), findsNothing);
        expect(find.byKey(const Key('status-Returned')), findsNothing);
        // The hand-over page and "Returned unrepaired" are the ways to those.
        expect(find.byKey(const Key('status-Ready')), findsOneWidget);
        // Unmounted, so this pass's open sheet does not cover the next one.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      }
    });

    testWidgets(
      'the card opens it too, with the status it has now ticked (18 Dec '
      'no. 12 and 31)',
      (tester) async {
        final store = await pumpService(
          tester,
          const ServiceDetailScreen(id: 'a'),
          seed: [_o('a')],
        );
        final was = store.orders.single.status;
        await reveal(tester, find.byKey(const Key('repair-status')));
        await tester.tap(find.byKey(const Key('repair-status')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('status-now')), findsOneWidget);
        expect(find.byKey(Key('status-$was')), findsNothing);
        // Tapping the one it has only closes.
        await tester.tap(find.byKey(const Key('status-now')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('status-now')), findsNothing);
        expect(store.orders.single.status, was);
        // Another one moves it.
        await tester.tap(find.byKey(const Key('repair-status')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('status-Parts Awaiting')));
        await tester.pumpAndSettle();
        expect(store.orders.single.status, 'Parts Awaiting');
      },
    );

    testWidgets('staff are not offered Received; an admin is', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      await openStatuses(tester);
      expect(find.byKey(const Key('status-Received')), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();

      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
        isAdmin: true,
      );
      await openStatuses(tester);
      expect(find.byKey(const Key('status-Received')), findsOneWidget);
    });

    testWidgets('waiting for parts is one tap in the sheet', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      await openStatuses(tester);
      await reveal(tester, find.byKey(const Key('status-Parts Awaiting')));
      await tester.tap(find.byKey(const Key('status-Parts Awaiting')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.status, 'Parts Awaiting');
    });
  });

  group('one button, the next step (step by step)', () {
    testWidgets('each state has its own one button, and only one filled', (
      tester,
    ) async {
      for (final (status, key, label) in [
        ('Received', 'next-step-start', 'Start the repair'),
        ('In Progress', 'mark-ready', 'Mark ready'),
        ('Parts Awaiting', 'next-step-resume', 'Parts arrived: back to work'),
        (
          'Awaiting Customer Approval',
          'next-step-resume',
          'Customer said yes: back to work',
        ),
        ('Ready', 'hand-back', 'Hand the phone back'),
        ('Completed', 'print-final-bill', 'Print final bill'),
      ]) {
        await pumpService(
          tester,
          const ServiceDetailScreen(id: 'a'),
          seed: [_o('a', status: status, finalPrice: 1800)],
          isAdmin: true,
        );
        expect(find.byKey(Key(key)), findsOneWidget, reason: status);
        expect(
          find.descendant(
            of: find.byKey(const Key('repair-actions')),
            matching: find.text(label),
          ),
          findsOneWidget,
          reason: status,
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('repair-actions')),
            matching: find.byType(FilledButton),
          ),
          findsOneWidget,
          reason: status,
        );
        // No row of status chips any more.
        expect(find.byType(ChoiceChip), findsNothing, reason: status);
      }
    });

    testWidgets('Received > In Progress > Ready > the hand-over page, one '
        'button at a time', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', status: 'Received', finalPrice: 1800)],
      );
      await reveal(tester, find.byKey(const Key('next-step-start')));
      await tester.tap(find.byKey(const Key('next-step-start')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.status, 'In Progress');
      await reveal(tester, find.byKey(const Key('mark-ready')));
      await tester.tap(find.byKey(const Key('mark-ready')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.status, 'Ready');
      await reveal(tester, find.byKey(const Key('hand-back')));
      await tester.tap(find.byKey(const Key('hand-back')));
      await tester.pumpAndSettle();
      expect(find.byType(HandOverPage), findsOneWidget);
    });

    testWidgets('after waiting for parts, the one button is "back to work"', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', status: 'Parts Awaiting')],
      );
      await reveal(tester, find.byKey(const Key('next-step-resume')));
      await tester.tap(find.byKey(const Key('next-step-resume')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.status, 'In Progress');
      expect(find.byKey(const Key('mark-ready')), findsOneWidget);
    });

    testWidgets('More holds the rest: edit, charge, parts, print, returned '
        'unrepaired', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      // None of them on the page itself.
      for (final label in [
        'Edit',
        'Set what is charged',
        'Use a part from stock',
        'Print job card',
        'Returned unrepaired',
      ]) {
        expect(find.text(label), findsNothing, reason: label);
      }
      await reveal(tester, find.byKey(const Key('repair-more')));
      await tester.tap(find.byKey(const Key('repair-more')));
      await tester.pumpAndSettle();
      for (final key in [
        'more-status',
        'more-edit',
        'more-charge',
        'use-part',
        'print-sticker',
        'print-job-card',
        'more-return',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
    });

    testWidgets('Print sticker sends the repair sticker, same number again', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      Future<void> printIt() async {
        await reveal(tester, find.byKey(const Key('repair-more')));
        await tester.tap(find.byKey(const Key('repair-more')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('print-sticker')));
        await tester.pumpAndSettle();
      }

      await printIt();
      final job = lastPrinter.jobs.single;
      expect(job.use, StickerUse.repair);
      expect(job.jobNumber, 'SO-20260304-001');
      expect(job.customer, 'Ramesh K');
      expect(job.device, 'Samsung Galaxy M14');
      expect(job.problem, 'Not charging');
      expect(job.due, isNotNull);

      await printIt();
      expect(lastPrinter.jobs, hasLength(2));
      expect(lastPrinter.jobs.last.number, job.number);
    });

    // The shop (24 Dec): test prints worked, the repair page's did not.
    // Getting the number failed and nothing was said.
    testWidgets('a sticker number that cannot be given is said, not dropped', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
        labels: (service) => _RefusingLabels(service),
      );
      await moreRow(tester, 'print-sticker');
      expect(lastPrinter.jobs, isEmpty);
      expect(find.text(kNeedsInternetLabel), findsOneWidget);
    });

    // The shop (28 Dec): test print worked, a page print did not. A job that
    // already has its sticker number prints it again at once, asking the
    // server for nothing, as a test print does.
    testWidgets('a job with its sticker number prints again without asking '
        'for a number', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
        labels: (service) => _RefusingLabels(
          service,
          seed: const [
            LabelEntry(
              number: 26050,
              kind: LabelTargetKind.service,
              recordId: 'a',
            ),
          ],
        ),
      );
      await moreRow(tester, 'print-sticker');
      expect(lastPrinter.jobs.single.number, 26050);
    });

    testWidgets('a sticker that did not print is said until it is closed', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      lastPrinter.failWith = 'Printer is off';
      await moreRow(tester, 'print-sticker');
      expect(find.textContaining('Printer is off'), findsOneWidget);
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(find.textContaining('Printer is off'), findsOneWidget);
    });

    // The shop (28 Dec): "Printing…" spun and never ended, on a phone with
    // no working internet. It always ends now, with the reason left on
    // screen.
    testWidgets('a sticker number that never comes: Printing ends with why', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
        labels: (service) => _HangingLabels(service),
      );
      await moreRow(tester, 'print-sticker');
      await tester.pump(const Duration(seconds: 31));
      await tester.pumpAndSettle();
      expect(lastPrinter.jobs, isEmpty);
      expect(find.text('Printing…'), findsNothing);
      expect(find.textContaining(kErrNoInternet), findsOneWidget);
    });

    testWidgets('Cancel on Printing says it stopped', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
        labels: (service) => _HangingLabels(service),
      );
      await reveal(tester, find.byKey(const Key('repair-more')));
      await tester.tap(find.byKey(const Key('repair-more')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('print-sticker')));
      await tester.pump(const Duration(seconds: 4));
      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.text('Printing stopped. Print it again from its page.'),
        findsOneWidget,
      );
      // The number step still ends by itself.
      await tester.pump(const Duration(seconds: 31));
      await tester.pumpAndSettle();
    });

    testWidgets('a reprint count that fails does not stop the sticker', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
        labels: (service) => _RefusingLabels(service, refuseNumber: false),
      );
      for (var i = 0; i < 2; i++) {
        await moreRow(tester, 'print-sticker');
      }
      expect(lastPrinter.jobs, hasLength(2));
      expect(lastPrinter.jobs.last.number, lastPrinter.jobs.first.number);
    });

    testWidgets('a handed-back repair: print the final bill, rating in More', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', status: 'Completed', finalPrice: 1800)],
      );
      expect(find.byKey(const Key('print-final-bill')), findsOneWidget);
      await reveal(tester, find.byKey(const Key('repair-more')));
      await tester.tap(find.byKey(const Key('repair-more')));
      await tester.pumpAndSettle();
      // Nothing to change on a closed job.
      expect(find.byKey(const Key('more-status')), findsNothing);
      expect(find.byKey(const Key('more-edit')), findsNothing);
    });
  });

  // The owner, 2026-12-13: the shop can buy a repair customer's phone into
  // its second-hand stock.
  group('buying the customer\'s phone', () {
    testWidgets('a closed repair: the purchase opens with the customer as '
        'the seller', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', status: 'Completed', finalPrice: 1800)],
      );
      await moreRow(tester, 'more-buy-phone');
      final form = find.byType(PurchaseForm);
      expect(form, findsOneWidget);
      // Customer c-1 in the book, as the seller.
      for (final said in ['Ramesh K', '9876543210']) {
        expect(
          find.descendant(of: form, matching: find.text(said)),
          findsOneWidget,
          reason: said,
        );
      }
    });

    testWidgets('a returned (unrepaired) phone can be bought too', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', status: 'Returned', finalPrice: 0)],
      );
      await moreRow(tester, 'more-buy-phone');
      expect(find.byType(PurchaseForm), findsOneWidget);
    });

    testWidgets('an open repair is closed first, so its bill is settled '
        'before the phone is bought', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      await moreRow(tester, 'more-buy-phone');
      expect(find.byType(PurchaseForm), findsNothing);
      expect(find.textContaining('Finish this repair first'), findsOneWidget);
    });

    testWidgets('a phone already in stock is not bought twice', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', status: 'Completed', finalPrice: 1800)],
        stock: [
          SecondHandDevice(
            id: 'sh-7',
            brand: 'Samsung',
            model: 'Galaxy M14',
            imei: '354879104523681',
            purchasedAt: DateTime(2026, 3, 5),
          ),
        ],
      );
      await moreRow(tester, 'more-buy-phone');
      expect(find.byType(PurchaseForm), findsNothing);
      expect(find.text('This phone is already in your stock'), findsOneWidget);
    });

    testWidgets('a phone the shop sold before can be bought back', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', status: 'Completed', finalPrice: 1800)],
        stock: [
          SecondHandDevice(
            id: 'sh-7',
            brand: 'Samsung',
            model: 'Galaxy M14',
            imei: '354879104523681',
            status: 'sold',
            purchasedAt: DateTime(2026, 1, 5),
          ),
        ],
      );
      await moreRow(tester, 'more-buy-phone');
      expect(find.byType(PurchaseForm), findsOneWidget);
    });

    testWidgets('the shop\'s own phone on the bench has no Buy', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o(
            'a',
            status: 'Completed',
            finalPrice: 0,
          ).copyWith(stockDeviceId: 'sh-1'),
        ],
      );
      await reveal(tester, find.byKey(const Key('repair-more')));
      await tester.tap(find.byKey(const Key('repair-more')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('more-buy-phone')), findsNothing);
    });
  });

  test('the next step of a repair, by status', () {
    expect(nextStepFor('Received').kind, RepairStepKind.start);
    expect(nextStepFor('In Progress').kind, RepairStepKind.ready);
    expect(nextStepFor('Parts Awaiting').kind, RepairStepKind.resume);
    expect(
      nextStepFor('Awaiting Customer Approval').kind,
      RepairStepKind.resume,
    );
    expect(nextStepFor('Ready').kind, RepairStepKind.handBack);
    expect(nextStepFor('Completed').kind, RepairStepKind.printBill);
    expect(nextStepFor('Returned').kind, RepairStepKind.printBill);
    // A status this build has never seen is still "being worked on".
    expect(nextStepFor('Waiting For Spare').kind, RepairStepKind.ready);
    expect(nextStepFor(null).kind, RepairStepKind.ready);
    // The step names the status it sets.
    expect(nextStepFor('Received').target, 'In Progress');
    expect(nextStepFor('In Progress').target, 'Ready');
  });

  group('handing the phone back', () {
    Future<void> openHandOver(WidgetTester tester) async {
      // Two steps, as a person takes them: mark it ready, then hand it back.
      if (find.byKey(const Key('mark-ready')).evaluate().isNotEmpty) {
        await reveal(tester, find.byKey(const Key('mark-ready')));
        await tester.tap(find.byKey(const Key('mark-ready')));
        await tester.pumpAndSettle();
      }
      await reveal(tester, find.byKey(const Key('hand-back')));
      await tester.tap(find.byKey(const Key('hand-back')));
      await tester.pumpAndSettle();
      expect(find.byType(HandOverPage), findsOneWidget);
    }

    Future<void> tickAll(WidgetTester tester) async {
      for (final e in checklistEntries(_checklist)) {
        final row = find.byKey(Key('handover-${e.key}'));
        await reveal(tester, row);
        await tester.ensureVisible(row);
        await reveal(tester, row);
        await tester.tap(row);
        await tester.pumpAndSettle();
      }
    }

    /// All ticked, then Next: the costs step.
    Future<void> toCosts(WidgetTester tester) async {
      await tickAll(tester);
      await reveal(tester, find.byKey(const Key('handover-confirm')));
      await tester.tap(find.byKey(const Key('handover-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 2'), findsOneWidget);
    }

    Future<void> pressConfirm(WidgetTester tester) async {
      await reveal(tester, find.byKey(const Key('handover-confirm')));
      await tester.tap(find.byKey(const Key('handover-confirm')));
      await tester.pumpAndSettle();
    }

    testWidgets('the button opens its own page; a missed check is pointed at', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', finalPrice: 1800)],
      );
      await openHandOver(tester);
      expect(find.text('Display OK'), findsOneWidget);
      expect(find.text('0 of 2 ticked'), findsOneWidget);
      // Never greyed out: pressed early, it says what is left, in red.
      await reveal(tester, find.byKey(const Key('handover-confirm')));
      await tester.tap(find.byKey(const Key('handover-confirm')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.closed, isFalse);
      expect(find.text('2 checks left'), findsWidgets);
    });

    testWidgets('a price that is not the estimate asks why, and the customer '
        'is told', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      final estimate = store.byId('a')!.estimatedPrice;
      final box = find.byKey(const Key('charge-amount'));
      final why = find.byKey(const Key('charge-note'));
      Future<void> open() async {
        await tester.tap(find.byKey(const Key('repair-more')));
        await tester.pumpAndSettle();
        final charge = find.byKey(const Key('more-charge'));
        await tester.ensureVisible(charge);
        await tester.pumpAndSettle();
        await tester.tap(charge);
        await tester.pumpAndSettle();
      }

      Future<void> set(String price) async {
        await tester.enterText(box, price);
        await tester.pumpAndSettle();
      }

      Future<void> press() async {
        await tester.tap(find.byKey(const Key('charge-set')));
        await tester.pumpAndSettle();
      }

      await open();
      // The estimate itself needs no reason.
      await set('$estimate');
      expect(why, findsNothing);
      await set('${estimate + 150}');
      expect(why, findsOneWidget);
      await tester.enterText(why, 'Battery changed too');
      await press();
      var order = store.byId('a')!;
      expect(order.finalPrice, estimate + 150);
      expect(order.priceNote, 'Battery changed too');
      expect(find.textContaining('Battery changed too'), findsOneWidget);
      final said = serviceCustomerMessage(
        tester.element(find.byType(ServiceDetailScreen)),
        order,
      );
      expect(said, contains(': Battery changed too'));

      // Opened again it is there; back on the estimate it goes.
      await open();
      expect(
        tester.widget<TextField>(why).controller!.text,
        'Battery changed too',
      );
      await set('$estimate');
      await press();
      order = store.byId('a')!;
      expect(order.priceNote, isEmpty);
      expect(order.priceChangeToTell, isFalse);
    });

    testWidgets('Tick all ticks every check, and Untick all clears them', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', finalPrice: 1800)],
      );
      await openHandOver(tester);
      final button = find.byKey(const Key('handover-tick-all'));
      await reveal(tester, button);
      expect(find.text('Tick all'), findsOneWidget);
      // All in one save, not one after another (owner, 2026-12-30).
      var saves = 0;
      void count() => saves++;
      store.addListener(count);
      await tester.tap(button);
      await tester.pumpAndSettle();
      store.removeListener(count);
      expect(saves, 1);
      expect(find.text('2 of 2 ticked'), findsOneWidget);
      for (final e in checklistEntries(_checklist)) {
        expect(store.byId('a')!.checklist[e.key], isTrue);
      }
      expect(find.text('Untick all'), findsOneWidget);
      await reveal(tester, button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('0 of 2 ticked'), findsOneWidget);
      expect(store.byId('a')!.checklist.values.where((v) => v), isEmpty);
    });

    testWidgets('Scan checkup ticks what passed and says what did not', (
      tester,
    ) async {
      addTearDown(() => debugScanCheckup = null);
      final order = _o('a', finalPrice: 1800);
      final minutes = DateTime.now().millisecondsSinceEpoch ~/ 60000;
      Future<PhoneCheckup?> Function() reads(String parts) =>
          () async => PhoneCheckup.parse(
            'FMC1|x|${order.brand}|${order.model}|$minutes|$parts',
          );
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [order],
      );
      await openHandOver(tester);
      final scan = find.byKey(const Key('scan-checkup'));

      debugScanCheckup = reads('port:f');
      await reveal(tester, scan);
      await tester.tap(scan);
      await tester.pumpAndSettle();
      expect(store.byId('a')!.checklist['charging_tested'], isNot(true));
      expect(
        find.text('Did not work in the checkup: Charging'),
        findsOneWidget,
      );

      debugScanCheckup = reads('port:p');
      await reveal(tester, scan);
      await tester.tap(scan);
      await tester.pumpAndSettle();
      expect(store.byId('a')!.checklist['charging_tested'], isTrue);
      // "Display OK" is for a person's eyes.
      expect(store.byId('a')!.checklist['display_ok'], isNot(true));
      expect(find.text('1 of 2 ticked'), findsOneWidget);
      expect(find.text('1 passed · 1 to check by hand'), findsOneWidget);
    });

    testWidgets('the owner types the costs on the hand-over page, then the '
        'bill opens with the repair on it', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', finalPrice: 1800)],
        isAdmin: true,
      );
      await openHandOver(tester);
      // The costs are their own step, after the checks.
      expect(find.byKey(const Key('handover-raw')), findsNothing);
      expect(find.text('Step 1 of 2'), findsOneWidget);
      await toCosts(tester);
      await reveal(tester, find.byKey(const Key('handover-raw')));
      await tester.enterText(find.byKey(const Key('handover-raw')), '300');
      await reveal(tester, find.byKey(const Key('handover-outside')));
      await tester.enterText(find.byKey(const Key('handover-outside')), '200');
      await tester.pumpAndSettle();
      // The money is on the bill now: no price or profit here.
      expect(find.byKey(const Key('handover-price')), findsNothing);
      expect(find.byKey(const Key('handover-bill-hint')), findsOneWidget);
      await pressConfirm(tester);
      expect(store.byId('a')!.rawMaterialCost, 300);
      expect(store.byId('a')!.outsideLabourCost, 200);
      // The bill opened with the repair as a line; nothing is handed back
      // until it is completed.
      expect(find.byType(SaleForm), findsOneWidget);
      expect(find.textContaining('Repair'), findsWidgets);
      expect(store.byId('a')!.closed, isFalse);
    });

    testWidgets('the owner picks who did the outside work on the hand-over '
        'page, beside its cost', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', finalPrice: 1800)],
        isAdmin: true,
      );
      await lastSettings.addOption(OptionKind.outsideLabour, 'Raju Chip Works');
      await tester.pumpAndSettle();
      await openHandOver(tester);
      await toCosts(tester);
      await reveal(tester, find.byKey(const Key('handover-outside')));
      await tester.enterText(find.byKey(const Key('handover-outside')), '200');
      await tester.pumpAndSettle();
      final chip = find.byKey(
        const Key('option-outside-person-Raju Chip Works'),
      );
      await reveal(tester, chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('handover-raw-none')));
      await tester.tap(find.byKey(const Key('handover-raw-none')));
      await tester.pumpAndSettle();
      await pressConfirm(tester);
      expect(store.byId('a')!.rawMaterialCost, 0);
      expect(store.byId('a')!.outsideLabourCost, 200);
      expect(store.byId('a')!.outsideLabourBy, 'Raju Chip Works');
      expect(store.byId('a')!.outsideLabourPayments, isEmpty);
      expect(find.byType(SaleForm), findsOneWidget);
    });

    testWidgets('who did the outside work, picked on the form, is already '
        'picked on the hand-over page', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o(
            'a',
            finalPrice: 1800,
          ).copyWith(outsideLabourCost: 200, outsideLabourBy: 'Raju'),
        ],
        isAdmin: true,
      );
      await openHandOver(tester);
      await toCosts(tester);
      await reveal(tester, find.byKey(const Key('outside-person-picked')));
      expect(
        tester
            .widget<Text>(find.byKey(const Key('outside-person-picked')))
            .data,
        'Raju',
      );
      await reveal(tester, find.byKey(const Key('handover-raw-none')));
      await tester.tap(find.byKey(const Key('handover-raw-none')));
      await tester.pumpAndSettle();
      await pressConfirm(tester);
      expect(store.byId('a')!.outsideLabourBy, 'Raju');
      expect(find.byType(SaleForm), findsOneWidget);
    });

    testWidgets('the shop\'s own phone: checks done close the page, and the '
        'job stays open for Repair done on the phone (R-112)', (tester) async {
      bool? done;
      final store = await pumpService(
        tester,
        Builder(
          builder: (c) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  done = await hand_over.openHandOver(c, 'a'),
              child: const Text('open'),
            ),
          ),
        ),
        seed: [
          _o(
            'a',
            status: 'Ready',
            finalPrice: 0,
          ).copyWith(stockDeviceId: 'sh-1'),
        ],
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(HandOverPage), findsOneWidget);
      await tickAll(tester);
      await pressConfirm(tester);
      expect(find.byType(HandOverPage), findsNothing);
      expect(done, isTrue);
      final job = store.byId('a')!;
      expect(job.closed, isFalse);
      expect(job.checklist.values, everyElement(isTrue));
    });

    testWidgets('costs and the person changed on another phone while the '
        'page was open stay: only what was changed here is written (R-109)', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o('a', finalPrice: 1800).copyWith(
            rawMaterialCost: 300,
            outsideLabourCost: 200,
            outsideLabourBy: 'Raju',
          ),
        ],
        isAdmin: true,
      );
      await openHandOver(tester);
      await toCosts(tester);
      // The other phone: a new raw cost and another outside person.
      await store.setCosts('a', rawMaterial: 450, outsideBy: 'Mani');
      await tester.pumpAndSettle();
      // Here only the outside cost is changed.
      await reveal(tester, find.byKey(const Key('handover-outside')));
      await tester.enterText(find.byKey(const Key('handover-outside')), '250');
      await tester.pumpAndSettle();
      await pressConfirm(tester);
      final job = store.byId('a')!;
      expect(job.rawMaterialCost, 450);
      expect(job.outsideLabourBy, 'Mani');
      expect(job.outsideLabourCost, 250);
      expect(find.byType(SaleForm), findsOneWidget);
    });

    testWidgets('the raw material from two suppliers: their sum is the cost, '
        'one taken off lowers it (owner, 2026-12-29)', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', finalPrice: 1800)],
        isAdmin: true,
      );
      await lastSettings.addOption(OptionKind.suppliers, 'Ritchie Mobiles');
      await lastSettings.addOption(OptionKind.suppliers, 'Kumar Traders');
      await tester.pumpAndSettle();
      await openHandOver(tester);
      await toCosts(tester);
      Future<void> tap(String key) async {
        await tester.ensureVisible(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
      }

      TextField box() =>
          tester.widget<TextField>(find.byKey(const Key('handover-raw')));

      // A cost already typed is the first supplier's.
      await reveal(tester, find.byKey(const Key('handover-raw')));
      await tester.enterText(find.byKey(const Key('handover-raw')), '300');
      await tester.pumpAndSettle();
      await tap('raw-supplier-add');
      // Nobody picked yet: said, and nothing closes.
      await tap('raw-supplier-done');
      expect(find.text('Pick the supplier'), findsOneWidget);
      await tap('option-raw-supplier-Ritchie Mobiles');
      await tap('raw-supplier-another');
      await tap('option-raw-supplier-Kumar Traders');
      await tester.enterText(
        find.byKey(const Key('raw-supplier-amount')),
        '150',
      );
      await tap('raw-supplier-done');
      expect(box().controller!.text, '450');
      expect(box().readOnly, isTrue);

      // Changed on its own line, then one taken off.
      await tap('raw-supplier-0');
      await tester.enterText(
        find.byKey(const Key('raw-supplier-amount')),
        '350',
      );
      await tap('raw-supplier-done');
      expect(box().controller!.text, '500');
      await tap('raw-supplier-remove-1');
      expect(box().controller!.text, '350');

      await tap('handover-outside-none');
      await pressConfirm(tester);
      final job = store.byId('a')!;
      expect(job.rawMaterialCost, 350);
      expect(job.rawMaterialFrom.single.supplier, 'Ritchie Mobiles');
    });

    testWidgets('a job that already paid its outside person keeps them: '
        'another name is refused before anything is written (R-106)', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o('a', finalPrice: 1800).copyWith(
            outsideLabourCost: 200,
            outsideLabourBy: 'Raju',
            outsideLabourPayments: [
              Collection(amount: 100, method: 'Cash', at: DateTime(2026, 3, 2)),
            ],
          ),
        ],
        isAdmin: true,
      );
      await lastSettings.addOption(OptionKind.outsideLabour, 'Mani');
      await tester.pumpAndSettle();
      await openHandOver(tester);
      await toCosts(tester);
      final chip = find.byKey(const Key('option-outside-person-Mani'));
      await reveal(tester, chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('handover-raw-none')));
      await tester.tap(find.byKey(const Key('handover-raw-none')));
      await tester.pumpAndSettle();
      await pressConfirm(tester);
      expect(
        find.text(
          'Already paid Raju on this job, so the outside person cannot be '
          'changed',
        ),
        findsOneWidget,
      );
      expect(store.byId('a')!.outsideLabourBy, 'Raju');
      expect(find.byType(SaleForm), findsNothing);
    });

    testWidgets('staff type the costs too, never see the profit, and both '
        'boxes are needed before the bill', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        // No cost typed on the job yet: both boxes start empty.
        seed: [_o('a', finalPrice: 1800).copyWith(rawMaterialCost: 0)],
      );
      await openHandOver(tester);
      await toCosts(tester);
      expect(find.byKey(const Key('handover-raw')), findsOneWidget);
      expect(find.byKey(const Key('handover-outside')), findsOneWidget);
      expect(find.byKey(const Key('handover-profit')), findsNothing);
      // Both empty: Make the bill says what is missing and opens nothing.
      await pressConfirm(tester);
      expect(find.text('Type the cost, or tap No cost'), findsNWidgets(2));
      expect(find.byType(SaleForm), findsNothing);
      // One typed, one "No cost": the bill opens.
      await reveal(tester, find.byKey(const Key('handover-raw')));
      await tester.enterText(find.byKey(const Key('handover-raw')), '150');
      await reveal(tester, find.byKey(const Key('handover-outside-none')));
      await tester.tap(find.byKey(const Key('handover-outside-none')));
      await tester.pumpAndSettle();
      await pressConfirm(tester);
      expect(store.byId('a')!.rawMaterialCost, 150);
      expect(store.byId('a')!.outsideLabourCost, 0);
      expect(find.byType(SaleForm), findsOneWidget);
    });

    testWidgets('No cost tapped again is taken back: the box is empty and '
        'the bill waits for it again', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', finalPrice: 1800).copyWith(rawMaterialCost: 0)],
      );
      await openHandOver(tester);
      await toCosts(tester);
      final none = find.byKey(const Key('handover-raw-none'));
      final raw = find.byKey(const Key('handover-raw'));
      await reveal(tester, none);
      await tester.tap(none);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(none).selected, isTrue);
      expect(tester.widget<TextField>(raw).controller!.text, '0');
      // Second tap: undone.
      await tester.tap(none);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(none).selected, isFalse);
      expect(tester.widget<TextField>(raw).controller!.text, '');
      await reveal(tester, find.byKey(const Key('handover-outside-none')));
      await tester.tap(find.byKey(const Key('handover-outside-none')));
      await tester.pumpAndSettle();
      await pressConfirm(tester);
      expect(find.text('Type the cost, or tap No cost'), findsOneWidget);
      expect(find.byType(SaleForm), findsNothing);
      // Typed now: the bill opens.
      await reveal(tester, raw);
      await tester.enterText(raw, '90');
      await tester.pumpAndSettle();
      await pressConfirm(tester);
      expect(store.byId('a')!.rawMaterialCost, 90);
      expect(store.byId('a')!.outsideLabourCost, 0);
      expect(find.byType(SaleForm), findsOneWidget);
    });

    testWidgets('a job that had no cost on purpose starts on No cost; one '
        'not known yet starts empty (flow review 16)', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o(
            'a',
            finalPrice: 1800,
          ).copyWith(rawMaterialCost: 0, rawCostNone: true),
        ],
      );
      await openHandOver(tester);
      await toCosts(tester);
      final raw = find.byKey(const Key('handover-raw'));
      final outside = find.byKey(const Key('handover-outside'));
      expect(tester.widget<TextField>(raw).controller!.text, '0');
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const Key('handover-raw-none')))
            .selected,
        isTrue,
      );
      expect(tester.widget<TextField>(outside).controller!.text, '');
      // No cost on the outside work too: kept as on purpose.
      await reveal(tester, find.byKey(const Key('handover-outside-none')));
      await tester.tap(find.byKey(const Key('handover-outside-none')));
      await tester.pumpAndSettle();
      await pressConfirm(tester);
      expect(store.byId('a')!.outsideLabourCost, 0);
      expect(store.byId('a')!.outsideCostNone, isTrue);
      expect(store.byId('a')!.rawCostNone, isTrue);
      expect(find.byType(SaleForm), findsOneWidget);
    });

    testWidgets('a repair on a kept bill: Make the bill opens that bill, no '
        'second one (R-147)', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', status: 'Ready', finalPrice: 1800)],
      );
      await lastSales.saveDraft(
        const Sale(
          id: 'kept',
          customerName: 'Ramesh K',
          customerPhone: '9876543210',
          items: [
            SaleItem(
              description: 'Repair SO-20260304-001',
              unitPrice: 1800,
              source: LineSource.repair,
              recordId: 'a',
            ),
          ],
        ),
      );
      await openHandOver(tester);
      await toCosts(tester);
      await reveal(tester, find.byKey(const Key('handover-outside-none')));
      await tester.tap(find.byKey(const Key('handover-outside-none')));
      await tester.pumpAndSettle();
      await pressConfirm(tester);
      final form = tester.widget<SaleForm>(find.byType(SaleForm));
      expect(form.existing?.id, 'kept');
      expect(form.initialItems, isEmpty);
    });

    group('a visit with more phones Ready (flow review 15)', () {
      // Ramesh's visit: this phone, one more Ready, one still on the bench,
      // one Ready but already on a bill.
      List<ServiceOrder> visit() => [
        _o('a', status: 'Ready', finalPrice: 1800).copyWith(visitId: 'a'),
        _o('b', status: 'Ready', finalPrice: 900).copyWith(
          visitId: 'a',
          orderNumber: 'SO-20260304-002',
          brand: 'Vivo',
          model: 'Y21',
        ),
        _o('c').copyWith(visitId: 'a', orderNumber: 'SO-20260304-003'),
        _o('d', status: 'Ready', finalPrice: 500).copyWith(
          visitId: 'a',
          orderNumber: 'SO-20260304-004',
          saleId: 'sale-old',
          saleNumber: 'INV-1',
        ),
      ];

      Finder onBill(String text) => find.descendant(
        of: find.byType(SaleForm),
        matching: find.textContaining(text),
      );

      testWidgets('the costs step says so; nothing is added without the '
          'tap', (tester) async {
        final store = await pumpService(
          tester,
          const ServiceDetailScreen(id: 'a'),
          seed: visit(),
        );
        await openHandOver(tester);
        // Not on the checks step.
        expect(find.byKey(const Key('handover-visit')), findsNothing);
        await toCosts(tester);
        await reveal(tester, find.byKey(const Key('handover-visit')));
        // Only the one that is Ready and on no bill.
        expect(
          find.text('1 more phone from this visit is ready.'),
          findsOneWidget,
        );
        expect(find.textContaining('SO-20260304-002'), findsOneWidget);
        expect(find.textContaining('SO-20260304-003'), findsNothing);
        expect(find.textContaining('SO-20260304-004'), findsNothing);
        final chip = find.byKey(const Key('handover-visit-add'));
        expect(tester.widget<ChoiceChip>(chip).selected, isFalse);
        await reveal(tester, find.byKey(const Key('handover-outside-none')));
        await tester.tap(find.byKey(const Key('handover-outside-none')));
        await tester.pumpAndSettle();
        await pressConfirm(tester);
        // The bill has this phone only, and no second hand-over opened.
        expect(find.byType(SaleForm), findsOneWidget);
        expect(onBill('SO-20260304-001'), findsWidgets);
        expect(onBill('SO-20260304-002'), findsNothing);
        expect(
          tester.widget<HandOverPage>(find.byType(HandOverPage)).orderId,
          'a',
        );
        expect(store.byId('b')!.closed, isFalse);
      });

      testWidgets('tapped: the other phone goes through its own checks and '
          'costs, then onto the same bill', (tester) async {
        final store = await pumpService(
          tester,
          const ServiceDetailScreen(id: 'a'),
          seed: visit(),
        );
        await openHandOver(tester);
        await toCosts(tester);
        await reveal(tester, find.byKey(const Key('handover-outside-none')));
        await tester.tap(find.byKey(const Key('handover-outside-none')));
        await tester.pumpAndSettle();
        final chip = find.byKey(const Key('handover-visit-add'));
        await reveal(tester, chip);
        expect(find.text('Add it to the bill'), findsOneWidget);
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(tester.widget<ChoiceChip>(chip).selected, isTrue);
        await pressConfirm(tester);

        // The bill opened, and over it the second phone's hand-over: its
        // own checks first, nothing on the bill yet.
        final page = find.byType(HandOverPage);
        expect(page, findsOneWidget);
        expect(tester.widget<HandOverPage>(page).orderId, 'b');
        expect(tester.widget<HandOverPage>(page).forBill, isTrue);
        await pressConfirm(tester);
        expect(find.text('2 checks left'), findsWidgets);
        await toCosts(tester);
        // Its costs are needed too.
        await pressConfirm(tester);
        expect(find.text('Type the cost, or tap No cost'), findsOneWidget);
        await reveal(tester, find.byKey(const Key('handover-outside-none')));
        await tester.tap(find.byKey(const Key('handover-outside-none')));
        await tester.pumpAndSettle();
        await pressConfirm(tester);

        // Both phones on the one bill; neither handed back until it is
        // completed.
        expect(find.byType(SaleForm), findsOneWidget);
        expect(onBill('SO-20260304-001'), findsWidgets);
        expect(onBill('SO-20260304-002'), findsWidgets);
        expect(store.byId('b')!.outsideCostNone, isTrue);
        expect(store.byId('a')!.closed, isFalse);
        expect(store.byId('b')!.closed, isFalse);
      });

      testWidgets('Back on the other phone\'s hand-over leaves it off the '
          'bill', (tester) async {
        await pumpService(
          tester,
          const ServiceDetailScreen(id: 'a'),
          seed: visit(),
        );
        await openHandOver(tester);
        await toCosts(tester);
        await reveal(tester, find.byKey(const Key('handover-outside-none')));
        await tester.tap(find.byKey(const Key('handover-outside-none')));
        await tester.pumpAndSettle();
        await reveal(tester, find.byKey(const Key('handover-visit-add')));
        await tester.tap(find.byKey(const Key('handover-visit-add')));
        await tester.pumpAndSettle();
        await pressConfirm(tester);
        expect(
          tester.widget<HandOverPage>(find.byType(HandOverPage)).orderId,
          'b',
        );
        await tester.tap(find.byKey(const Key('form-close')));
        await tester.pumpAndSettle();
        expect(find.byType(SaleForm), findsOneWidget);
        expect(onBill('SO-20260304-001'), findsWidgets);
        expect(onBill('SO-20260304-002'), findsNothing);
      });
    });

    testWidgets('Back on the costs goes back to the checks', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', finalPrice: 1800)],
      );
      await openHandOver(tester);
      await toCosts(tester);
      await tester.tap(find.byKey(const Key('form-close')));
      await tester.pumpAndSettle();
      expect(find.byType(HandOverPage), findsOneWidget);
      expect(find.text('Step 1 of 2'), findsOneWidget);
    });

    testWidgets('the owner can change the costs of a repair already handed '
        'back on a bill, from More', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o(
            'a',
            status: 'Completed',
            finalPrice: 1800,
          ).copyWith(saleId: 'bill-1', saleNumber: 'INV-1'),
        ],
        isAdmin: true,
      );
      expect(find.text('Handed back on bill INV-1'), findsOneWidget);
      await moreRow(tester, 'more-costs');
      expect(find.byKey(const Key('costs-raw')), findsOneWidget);
    });

    testWidgets('the repair page has a one-tap "Add or change costs" for the '
        'owner, with no edit form', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
        isAdmin: true,
      );
      await reveal(tester, find.byKey(const Key('repair-edit-costs')));
      await tester.ensureVisible(find.byKey(const Key('repair-edit-costs')));
      await reveal(tester, find.byKey(const Key('repair-edit-costs')));
      await tester.tap(find.byKey(const Key('repair-edit-costs')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('costs-raw')));
      await tester.enterText(find.byKey(const Key('costs-raw')), '450');
      await reveal(tester, find.byKey(const Key('costs-outside')));
      await tester.enterText(find.byKey(const Key('costs-outside')), '150');
      await reveal(tester, find.byKey(const Key('costs-save')));
      await tester.tap(find.byKey(const Key('costs-save')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.rawMaterialCost, 450);
      expect(store.byId('a')!.outsideLabourCost, 150);
      expect(find.text('₹450'), findsWidgets);
    });

    testWidgets('the Costs sheet has the hand-over\'s No cost: a tap is no '
        'cost on purpose, an empty box is not known yet (flow review 16)', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
        isAdmin: true,
      );
      Future<void> openCosts() async {
        await reveal(tester, find.byKey(const Key('repair-edit-costs')));
        await tester.ensureVisible(find.byKey(const Key('repair-edit-costs')));
        await reveal(tester, find.byKey(const Key('repair-edit-costs')));
        await tester.tap(find.byKey(const Key('repair-edit-costs')));
        await tester.pumpAndSettle();
      }

      Future<void> save() async {
        await reveal(tester, find.byKey(const Key('costs-save')));
        await tester.tap(find.byKey(const Key('costs-save')));
        await tester.pumpAndSettle();
      }

      await openCosts();
      // Raw material emptied: not known; outside work: No cost tapped.
      await reveal(tester, find.byKey(const Key('costs-raw')));
      await tester.enterText(find.byKey(const Key('costs-raw')), '');
      await reveal(tester, find.byKey(const Key('costs-outside-none')));
      await tester.tap(find.byKey(const Key('costs-outside-none')));
      await tester.pumpAndSettle();
      await save();
      final job = store.byId('a')!;
      expect(job.rawMaterialCost, 0);
      expect(job.rawCostNone, isFalse);
      expect(job.rawCostKnown, isFalse);
      expect(job.outsideLabourCost, 0);
      expect(job.outsideCostNone, isTrue);
      expect(job.outsideCostKnown, isTrue);
      // Opened again: the outside box says No cost, the raw box is empty.
      await openCosts();
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('costs-outside')))
            .controller!
            .text,
        '0',
      );
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const Key('costs-outside-none')))
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('costs-raw')))
            .controller!
            .text,
        '',
      );
    });

    testWidgets('outside labour: pick or add who did it, then pay them in '
        'parts: each payment is recorded with how and when', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
        isAdmin: true,
      );
      // The cost, and who: a new name is added to the shop's list.
      await reveal(tester, find.byKey(const Key('repair-edit-costs')));
      await tester.ensureVisible(find.byKey(const Key('repair-edit-costs')));
      await reveal(tester, find.byKey(const Key('repair-edit-costs')));
      await tester.tap(find.byKey(const Key('repair-edit-costs')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('costs-outside')));
      await tester.enterText(find.byKey(const Key('costs-outside')), '500');
      await reveal(tester, find.byKey(const Key('new-outside-person')));
      await tester.tap(find.byKey(const Key('new-outside-person')));
      await tester.pumpAndSettle();
      // The one form for an outside person: the name and the number.
      await tester.enterText(
        find.byKey(const Key('contact-name')),
        'Raju Chip Works',
      );
      await tester.enterText(
        find.byKey(const Key('contact-phone')),
        '9876543210',
      );
      await tester.tap(find.byKey(const Key('contact-save')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('costs-save')));
      await tester.tap(find.byKey(const Key('costs-save')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.outsideLabourCost, 500);
      expect(store.byId('a')!.outsideLabourBy, 'Raju Chip Works');
      expect(lastSettings.settings.list(OptionKind.outsideLabour).values, [
        'Raju Chip Works',
      ]);
      expect(
        lastSettings.settings.labourPhone('Raju Chip Works'),
        '9876543210',
      );

      // Nothing paid yet: all of it is still owed.
      expect(store.byId('a')!.outsideLabourOwed, 500);
      await reveal(tester, find.byKey(const Key('repair-pay-outside')));
      await tester.ensureVisible(find.byKey(const Key('repair-pay-outside')));
      await reveal(tester, find.byKey(const Key('repair-pay-outside')));
      await tester.tap(find.byKey(const Key('repair-pay-outside')));
      await tester.pumpAndSettle();

      // More than is owed is refused on the sheet.
      await reveal(tester, find.byKey(const Key('outside-pay-amount')));
      await tester.enterText(
        find.byKey(const Key('outside-pay-amount')),
        '900',
      );
      await reveal(tester, find.byKey(const Key('outside-pay-save')));
      await tester.tap(find.byKey(const Key('outside-pay-save')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.outsideLabourPayments, isEmpty);
      expect(find.textContaining('more than is owed'), findsOneWidget);

      // Part now, by UPI.
      await reveal(tester, find.byKey(const Key('outside-pay-amount')));
      await tester.enterText(
        find.byKey(const Key('outside-pay-amount')),
        '300',
      );
      await reveal(tester, find.byKey(const Key('outside-pay-method-UPI')));
      await tester.tap(find.byKey(const Key('outside-pay-method-UPI')));
      await reveal(tester, find.byKey(const Key('outside-pay-save')));
      await tester.tap(find.byKey(const Key('outside-pay-save')));
      await tester.pumpAndSettle();
      var o = store.byId('a')!;
      expect(o.outsideLabourPayments.single.amount, 300);
      expect(o.outsideLabourPayments.single.method, 'UPI');
      expect(o.outsideLabourPayments.single.at, isNotNull);
      expect(o.outsideLabourPaid, 300);
      expect(o.outsideLabourOwed, 200);

      // The rest, in cash: nothing left to pay, so the button goes.
      await reveal(tester, find.byKey(const Key('repair-pay-outside')));
      await tester.ensureVisible(find.byKey(const Key('repair-pay-outside')));
      await reveal(tester, find.byKey(const Key('repair-pay-outside')));
      await tester.tap(find.byKey(const Key('repair-pay-outside')));
      await tester.pumpAndSettle();
      expect(find.text('Raju Chip Works'), findsWidgets);
      // Nothing is filled in for them (owner, 2026-12-24): "All" and Cash.
      await reveal(tester, find.byKey(const Key('outside-pay-fill')));
      await tester.tap(find.byKey(const Key('outside-pay-fill')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('outside-pay-method-Cash')));
      await tester.tap(find.byKey(const Key('outside-pay-method-Cash')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('outside-pay-save')));
      await tester.tap(find.byKey(const Key('outside-pay-save')));
      await tester.pumpAndSettle();
      o = store.byId('a')!;
      expect(o.outsideLabourPayments.map((p) => p.amount), [300, 200]);
      expect(o.outsideLabourOwed, 0);
      expect(find.byKey(const Key('repair-pay-outside')), findsNothing);
    });

    testWidgets('paying the outside person needs a name', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a').copyWith(outsideLabourCost: 400)],
        isAdmin: true,
      );
      await reveal(tester, find.byKey(const Key('repair-pay-outside')));
      await tester.ensureVisible(find.byKey(const Key('repair-pay-outside')));
      await reveal(tester, find.byKey(const Key('repair-pay-outside')));
      await tester.tap(find.byKey(const Key('repair-pay-outside')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('outside-pay-save')));
      await tester.tap(find.byKey(const Key('outside-pay-save')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.outsideLabourPayments, isEmpty);
      expect(find.text('Pick who did the outside work'), findsOneWidget);
      // Nor with the amount and the way filled in (the shared money sheet).
      await reveal(tester, find.byKey(const Key('outside-pay-fill')));
      await tester.tap(find.byKey(const Key('outside-pay-fill')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('outside-pay-method-Cash')));
      await tester.tap(find.byKey(const Key('outside-pay-method-Cash')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('outside-pay-save')));
      await tester.tap(find.byKey(const Key('outside-pay-save')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.outsideLabourPayments, isEmpty);
      expect(find.byKey(const Key('outside-pay-save')), findsOneWidget);
    });

    testWidgets('the cost cannot be set below what was already paid', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o('a').copyWith(
            outsideLabourCost: 400,
            outsideLabourBy: 'Raju',
            outsideLabourPayments: [
              Collection(amount: 300, method: 'Cash', at: DateTime(2026, 3, 3)),
            ],
          ),
        ],
        isAdmin: true,
      );
      await reveal(tester, find.byKey(const Key('repair-edit-costs')));
      await tester.ensureVisible(find.byKey(const Key('repair-edit-costs')));
      await reveal(tester, find.byKey(const Key('repair-edit-costs')));
      await tester.tap(find.byKey(const Key('repair-edit-costs')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('costs-outside')));
      await tester.enterText(find.byKey(const Key('costs-outside')), '100');
      await reveal(tester, find.byKey(const Key('costs-save')));
      await tester.tap(find.byKey(const Key('costs-save')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.outsideLabourCost, 400);
      expect(find.textContaining('Already paid'), findsOneWidget);
    });

    testWidgets('the card on a job not Ready yet asks for Ready first '
        '(flow review #13)', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      await reveal(tester, find.byKey(const Key('handover-card')));
      await tester.tap(find.byKey(const Key('handover-card')));
      await tester.pumpAndSettle();
      expect(find.byType(HandOverPage), findsNothing);
      expect(find.text('Mark it Ready first, with its price'), findsOneWidget);
    });

    testWidgets('the card on the repair page opens the same page', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', status: 'Ready', finalPrice: 1400)],
      );
      expect(find.text('Before hand-over'), findsOneWidget);
      await reveal(tester, find.byKey(const Key('handover-card')));
      await tester.tap(find.byKey(const Key('handover-card')));
      await tester.pumpAndSettle();
      expect(find.byType(HandOverPage), findsOneWidget);
      // Back returns to the repair, nothing changed.
      await reveal(tester, find.byKey(const Key('form-close')));
      await tester.tap(find.byKey(const Key('form-close')));
      await tester.pumpAndSettle();
      expect(find.byType(HandOverPage), findsNothing);
      expect(find.byType(ServiceDetailScreen), findsOneWidget);
    });

    testWidgets('a closed order offers no checklist and no status change', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o(
            'a',
            status: 'Completed',
            finalPrice: 1800,
            checklist: {
              for (final e in checklistEntries(_checklist)) e.key: true,
            },
          ),
        ],
      );
      expect(find.text('Hand the phone back'), findsNothing);
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.textContaining('Nothing more is owed on it'), findsOneWidget);
      // The final bill replaces the job card once it has gone out.
      expect(find.text('Print final bill'), findsOneWidget);
    });

    testWidgets('returned unrepaired closes it with no checklist to pass', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      await moreRow(tester, 'more-return');
      await reveal(tester, find.byKey(const Key('return-reason')));
      await tester.enterText(
        find.byKey(const Key('return-reason')),
        'Beyond repair',
      );
      await reveal(tester, find.widgetWithText(FilledButton, 'Return it'));
      await tester.tap(find.widgetWithText(FilledButton, 'Return it'));
      await tester.pumpAndSettle();

      expect(store.byId('a')!.status, 'Returned');
      expect(store.byId('a')!.complaintNotes, contains('Beyond repair'));
    });

    testWidgets('returned unrepaired: the WhatsApp sheet is not "thank you" '
        '(fix prompt 113, A6)', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      await moreRow(tester, 'more-return');
      await reveal(tester, find.byKey(const Key('return-reason')));
      await tester.enterText(
        find.byKey(const Key('return-reason')),
        'Beyond repair',
      );
      await reveal(tester, find.widgetWithText(FilledButton, 'Return it'));
      await tester.tap(find.widgetWithText(FilledButton, 'Return it'));
      await tester.pumpAndSettle();
      expect(find.text('Tell the customer on WhatsApp?'), findsOneWidget);
      expect(find.text('Say thank you on WhatsApp?'), findsNothing);
    });
  });

  group('the foot of the repair page', () {
    for (final status in [
      'Received',
      'In Progress',
      'Parts Awaiting',
      'Awaiting Customer Approval',
      'Ready',
      'Completed',
      'Returned',
    ]) {
      testWidgets('$status: one main button and More', (tester) async {
        await pumpService(
          tester,
          const ServiceDetailScreen(id: 'a'),
          seed: [_o('a', status: status)],
          isAdmin: true,
          // As the page opens: its sections folded.
          openAll: false,
        );
        expectButtonBudget(
          tester,
          bar: 'repair-actions',
          more: 'repair-more',
          reason: status,
        );
      });
    }
  });

  group('the repair\'s money, entry by entry', () {
    ServiceOrder handedOver() =>
        _o('a', status: 'Completed', finalPrice: 1800).copyWith(
          advancePaid: 500,
          advanceMethod: 'UPI',
          payments: [
            Collection(amount: 500, method: 'UPI', at: DateTime(2026, 3, 1)),
          ],
          pickupPayment: Collection(
            amount: 1300,
            method: 'Cash',
            at: DateTime(2026, 3, 4),
          ),
          completedAt: DateTime(2026, 3, 4),
          rawMaterialCost: 650,
        );

    testWidgets('after hand-over: the advance and the pickup payment, each '
        'with how and when, and what they add up to', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [handedOver()],
        isAdmin: true,
      );
      final money = find.byKey(const Key('repair-money'));
      expect(money, findsOneWidget);
      for (final text in [
        'Advance',
        'Paid at pickup',
        'UPI · 01/03/2026',
        'Cash · 04/03/2026',
        '₹500',
        '₹1,300',
        'Paid in total',
        '₹1,800',
      ]) {
        expect(
          find.descendant(of: money, matching: find.text(text)),
          findsWidgets,
          reason: text,
        );
      }
      // Nothing left to collect once handed back.
      expect(find.text('Still to collect'), findsNothing);
    });

    testWidgets('the owner also sees what it cost and what was made', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [handedOver()],
        isAdmin: true,
      );
      final money = find.byKey(const Key('repair-money'));
      for (final text in ['Costs', 'Raw material', '₹650', 'Profit made']) {
        expect(
          find.descendant(of: money, matching: find.text(text)),
          findsWidgets,
          reason: text,
        );
      }
    });

    testWidgets('staff who may not see costs see the payments, not the costs', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [handedOver()],
      );
      final money = find.byKey(const Key('repair-money'));
      expect(
        find.descendant(of: money, matching: find.text('Paid at pickup')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: money, matching: find.text('Raw material')),
        findsNothing,
      );
      expect(
        find.descendant(of: money, matching: find.text('Profit made')),
        findsNothing,
      );
    });

    testWidgets('an open repair with an advance says what is still to '
        'collect', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o('a', finalPrice: 1800).copyWith(
            advancePaid: 500,
            advanceMethod: 'UPI',
            payments: [
              Collection(amount: 500, method: 'UPI', at: DateTime(2026, 3, 1)),
            ],
          ),
        ],
      );
      expect(find.text('Still to collect'), findsOneWidget);
      expect(find.text('₹1,300'), findsWidgets);
    });

    testWidgets('nothing paid yet says so', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      expect(find.text('Nothing paid yet'), findsOneWidget);
    });

    // The owner, 2026-12-24: nothing is picked for them; Save waits for a
    // tap.
    testWidgets('Take advance adds one more payment, by the method tapped', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o('a', finalPrice: 1800).copyWith(
            advancePaid: 500,
            payments: [
              Collection(amount: 500, method: 'Cash', at: DateTime(2026, 3, 1)),
            ],
          ),
        ],
      );
      final button = find.byKey(const Key('repair-take-advance'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('take-advance-amount')),
        '300',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('take-advance-save')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.advancePaid, 500);
      expect(find.text('Pick how it was paid'), findsOneWidget);
      await tester.tap(find.byKey(const Key('take-advance-UPI')));
      await tester.pumpAndSettle();
      // The payment note, under the ways (owner, 2026-12-29).
      await tester.enterText(
        find.byKey(const Key('take-advance-pay-note')),
        'Son paid',
      );
      await tester.tap(find.byKey(const Key('take-advance-save')));
      await tester.pumpAndSettle();
      final o = store.byId('a')!;
      expect(o.advancePaid, 800);
      expect(o.payments, hasLength(2));
      expect(o.payments.last.amount, 300);
      expect(o.payments.last.method, 'UPI');
      expect(o.payments.last.note, 'Son paid');
      // And it stands beside that payment on the page.
      expect(find.text('Son paid', skipOffstage: false), findsOneWidget);
    });

    testWidgets('taken by card: the charge goes on top, and back again when '
        'the phone is returned unrepaired', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', finalPrice: 1800)],
      );
      await lastSettings.setCardCharges(
        debitPct: 2.5,
        creditPct: 1.5,
        refundOnCancel: true,
      );
      await tester.pumpAndSettle();
      final button = find.byKey(const Key('repair-take-advance'));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('take-advance-amount')),
        '400',
      );
      await tester.tap(find.byKey(const Key('take-advance-Card')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('take-advance-card-Debit')));
      await tester.pumpAndSettle();
      expect(find.text('+ ₹10'), findsOneWidget);
      expect(find.text('₹410'), findsOneWidget);
      await tester.tap(find.byKey(const Key('take-advance-save')));
      await tester.pumpAndSettle();
      final o = store.byId('a')!;
      expect(o.advancePaid, 400);
      expect(o.toCollect, 1400);
      expect(o.payments.single.charge, 10);
      expect(find.text('Card charge (Debit card 2.5%)'), findsOneWidget);
      // Returned: the sheet says what goes back, charge and all.
      await moreRow(tester, 'more-return');
      // Given back or kept is tapped (owner, 2026-12-24).
      await tester.tap(find.byKey(const Key('advance-refund')));
      await tester.pumpAndSettle();
      expect(find.text('₹410 goes back, card charge included'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('return-reason')),
        'No parts',
      );
      await tester.tap(find.byKey(const Key('return-confirm')));
      await tester.pumpAndSettle();
      final back = store.byId('a')!;
      expect(back.status, 'Returned');
      expect(back.payments.last.withCharge, -410);
      expect(repairCardCharges(back), isEmpty);
    });

    testWidgets('an advance with no known way: how it went back is tapped, '
        'never taken for Cash (owner, 30 December)', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a').copyWith(advancePaid: 500, advanceMethod: 'Cheque')],
      );
      await tester.pumpAndSettle();
      await moreRow(tester, 'more-return');
      await tester.tap(find.byKey(const Key('advance-refund')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('return-reason')),
        'No parts',
      );
      await tester.tap(find.byKey(const Key('return-confirm')));
      await tester.pumpAndSettle();
      expect(find.text('Pick how the money went back'), findsOneWidget);
      expect(store.byId('a')!.status, isNot('Returned'));
      await tester.tap(find.byKey(const Key('return-refund-UPI')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('return-confirm')));
      await tester.pumpAndSettle();
      final back = store.byId('a')!;
      expect(back.status, 'Returned');
      expect(back.payments.last.method, 'UPI');
    });

    testWidgets('an advance paid two ways goes back the same two ways '
        '(R-104)', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o('a').copyWith(
            advancePaid: 500,
            advanceMethod: 'Cash',
            payments: [
              Collection(amount: 300, method: 'Cash', at: DateTime(2026, 3, 1)),
              Collection(amount: 200, method: 'UPI', at: DateTime(2026, 3, 1)),
            ],
          ),
        ],
      );
      await tester.pumpAndSettle();
      await moreRow(tester, 'more-return');
      await tester.tap(find.byKey(const Key('advance-refund')));
      await tester.pumpAndSettle();
      expect(find.text('Cash ₹300 · UPI ₹200'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('return-reason')),
        'No parts',
      );
      await tester.tap(find.byKey(const Key('return-confirm')));
      await tester.pumpAndSettle();
      final back = store.byId('a')!;
      expect(back.status, 'Returned');
      expect(
        [for (final p in back.payments.skip(2)) (p.method, p.amount)],
        [('Cash', -300), ('UPI', -200)],
      );
    });

    testWidgets('a handed-back job has no Take advance', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a', status: 'Completed', finalPrice: 1400)],
      );
      expect(find.byKey(const Key('repair-take-advance')), findsNothing);
    });
  });

  group('adding an option from the repair form (+ New)', () {
    Future<void> openForm(WidgetTester tester) async {
      await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
    }

    Future<void> addNew(WidgetTester tester, String key, String value) async {
      final chip = find.byKey(Key(key));
      await reveal(tester, chip);
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await reveal(tester, chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('new-value')));
      await tester.enterText(find.byKey(const Key('new-value')), value);
      await reveal(tester, find.byKey(const Key('new-value-save')));
      await tester.tap(find.byKey(const Key('new-value-save')));
      await tester.pumpAndSettle();
    }

    testWidgets('a complaint close to one the shop has asks first (battery '
        'dropping ~ battery draining); adding it anyway files and picks it', (
      tester,
    ) async {
      await openForm(tester);
      await addNew(tester, 'new-complaint', 'Battery dropping');
      expect(find.byKey(const Key('similar-title')), findsOneWidget);
      expect(find.text('Use “Battery draining”'), findsOneWidget);
      await reveal(tester, find.byKey(const Key('similar-add-new')));
      await tester.tap(find.byKey(const Key('similar-add-new')));
      await tester.pumpAndSettle();
      expect(
        lastSettings.settings
            .list(OptionKind.complaintTypes)
            .contains('Battery dropping'),
        isTrue,
      );
      // And it is picked.
      final chip = find.byKey(const Key('option-complaint-Battery dropping'));
      expect(chip, findsOneWidget);
      expect(tester.widget<FilterChip>(chip).selected, isTrue);
    });

    testWidgets('choosing the one the shop has adds nothing new', (
      tester,
    ) async {
      await openForm(tester);
      final before = lastSettings.settings
          .list(OptionKind.complaintTypes)
          .length;
      await addNew(tester, 'new-complaint', 'Battery dropping');
      await reveal(
        tester,
        find.byKey(const Key('similar-use-Battery draining')),
      );
      await tester.tap(find.byKey(const Key('similar-use-Battery draining')));
      await tester.pumpAndSettle();
      expect(
        lastSettings.settings.list(OptionKind.complaintTypes).length,
        before,
      );
      final chip = find.byKey(const Key('option-complaint-Battery draining'));
      expect(tester.widget<FilterChip>(chip).selected, isTrue);
    });

    testWidgets('an issue nothing like the list is added at once', (
      tester,
    ) async {
      await openForm(tester);
      await addNew(tester, 'new-complaint', 'Phone keeps restarting');
      expect(find.byKey(const Key('similar-title')), findsNothing);
      expect(
        lastSettings.settings
            .list(OptionKind.complaintTypes)
            .contains('Phone keeps restarting'),
        isTrue,
      );
    });

    testWidgets('what was left with the phone can be added too', (
      tester,
    ) async {
      await openForm(tester);
      final line = find.byKey(const Key('service-accessories'));
      await reveal(tester, line);
      await tester.ensureVisible(line);
      await tester.pumpAndSettle();
      await tester.tap(line);
      await tester.pumpAndSettle();
      await addNew(tester, 'new-accessory', 'Tripod');
      final chip = find.byKey(const Key('option-accessory-Tripod'));
      expect(tester.widget<FilterChip>(chip).selected, isTrue);
      await tester.ensureVisible(find.byKey(const Key('accessory-done')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('accessory-done')));
      await tester.pumpAndSettle();
      expect(
        lastSettings.settings.list(OptionKind.accessories).contains('Tripod'),
        isTrue,
      );
      expect(find.text('Tripod'), findsOneWidget);
    });
  });

  group('what an intake files', () {
    testWidgets('a complaint the shop has never seen joins the list', (
      tester,
    ) async {
      // The job card and the final bill are both built from these, so a
      // complaint typed once has to be findable the next time.
      final store = await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);

      await addCustomer(tester, 'service', phone: '9876543210');
      await reveal(tester, find.byKey(const Key('service-brand')));
      await tester.enterText(find.byKey(const Key('service-brand')), 'Honor');
      await reveal(tester, find.byKey(const Key('service-model')));
      await tester.enterText(find.byKey(const Key('service-model')), 'X9b');
      await tester.pumpAndSettle();
      await noImei(tester);
      await tester.pumpAndSettle();

      // Typed into the find box, as at the counter: the row is one line.
      await reveal(tester, find.byKey(const Key('service-complaintFind')));
      await tester.enterText(
        find.byKey(const Key('service-complaintFind')),
        'charging',
      );
      await tester.pumpAndSettle();
      final complaint = find.widgetWithText(FilterChip, 'Not charging');
      await reveal(tester, complaint);
      await tester.ensureVisible(complaint);
      await tester.pumpAndSettle();
      await reveal(tester, complaint);
      await tester.tap(complaint);
      await tester.pumpAndSettle();

      await reveal(tester, find.byKey(const Key('service-estimatedPrice')));
      await tester.enterText(
        find.byKey(const Key('service-estimatedPrice')),
        '1500',
      );
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Save');
      await reveal(tester, save);
      await tester.ensureVisible(save);
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(store.orders, hasLength(1));
      expect(
        lastSettings.settings.list(OptionKind.brands).contains('Honor'),
        isTrue,
      );
      expect(lastSettings.settings.modelsFor('Honor').values, ['X9b']);
    });

    testWidgets('the promised day in one tap: Tomorrow, 2 days, 1 week', (
      tester,
    ) async {
      await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
      bool shows(String text) => find
          .descendant(
            of: find.byKey(const Key('service-expectedAt')),
            matching: find.text(text),
          )
          .evaluate()
          .isNotEmpty;
      String day(int n) {
        final t = DateTime.now();
        final d = DateTime(t.year, t.month, t.day + n);
        return '${d.day.toString().padLeft(2, '0')}/'
            '${d.month.toString().padLeft(2, '0')}/${d.year}';
      }

      // It starts at 3 days, 6 PM, and that choice is shown as picked.
      await reveal(tester, find.byKey(const Key('service-expectedAt')));
      expect(shows(day(3)), isTrue);
      // The time has its own button, on the 12-hour clock.
      expect(shows('6:00\u00A0PM'), isTrue);
      for (final (key, n) in [
        ('promise-1', 1),
        ('promise-2', 2),
        ('promise-7', 7),
      ]) {
        final chip = find.byKey(Key(key));
        await reveal(tester, chip);
        await tester.ensureVisible(chip);
        await reveal(tester, chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(shows(day(n)), isTrue, reason: key);
      }
      final time = find.byKey(const Key('service-expectedAt-time'));
      await reveal(tester, time);
      await tester.ensureVisible(time);
      await reveal(tester, time);
      await tester.tap(time);
      await tester.pumpAndSettle();
      // Now comes first, so 2 PM may be off to the right.
      await reveal(tester, find.byKey(const Key('time-14')));
      await tester.ensureVisible(find.byKey(const Key('time-14')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('time-14')));
      await tester.tap(find.byKey(const Key('time-14')));
      await tester.pumpAndSettle();
      expect(shows('2:00\u00A0PM'), isTrue);
      // The day stays what was picked; only the time moved.
      expect(shows(day(7)), isTrue);
    });

    testWidgets("only the chosen brand's models are suggested", (tester) async {
      await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
      await reveal(tester, find.byKey(const Key('service-brand')));
      await tester.enterText(find.byKey(const Key('service-brand')), 'Apple');
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ChoiceChip, 'iPhone 11'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'Galaxy A54'), findsNothing);
    });

    testWidgets('a brand with no saved models offers what its repairs carry', (
      tester,
    ) async {
      // Redmi has no built-in models: the row used to stay empty for it.
      await pumpService(
        tester,
        const ServiceListScreen(),
        seed: [
          ServiceOrder(
            id: 'r1',
            orderNumber: 'SO-1',
            brand: 'Redmi',
            model: 'Note 13',
            status: 'In Progress',
            receivedAt: DateTime.now(),
          ),
        ],
      );
      await openNewRepair(tester);
      await reveal(tester, find.byKey(const Key('service-brand')));
      await tester.enterText(find.byKey(const Key('service-brand')), 'Redmi');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ChoiceChip, 'Note 13'), findsOneWidget);

      // A brand with nothing at all says how the row fills.
      await reveal(tester, find.byKey(const Key('service-brand')));
      await tester.enterText(find.byKey(const Key('service-brand')), 'Lava');
      await tester.pumpAndSettle();
      expect(find.textContaining('No Lava models saved yet'), findsOneWidget);
    });

    testWidgets('Save with no complaint takes them to the complaints', (
      tester,
    ) async {
      final store = await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
      await addCustomer(tester, 'service', phone: '9876543210');
      await reveal(tester, find.byKey(const Key('service-brand')));
      await tester.enterText(find.byKey(const Key('service-brand')), 'Honor');
      await reveal(tester, find.byKey(const Key('service-model')));
      await tester.enterText(find.byKey(const Key('service-model')), 'X9b');
      await tester.pumpAndSettle();
      await noImei(tester);
      await tester.pumpAndSettle();

      await reveal(tester, find.byKey(const Key('service-estimatedPrice')));
      await tester.enterText(
        find.byKey(const Key('service-estimatedPrice')),
        '1500',
      );
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Save');
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(store.orders, isEmpty);
      final box = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('service-complaintFind')),
          matching: find.byType(EditableText),
        ),
      );
      expect(box.focusNode.hasFocus, isTrue);
      expect(find.textContaining('at least one complaint'), findsOneWidget);
    });

    testWidgets('it opens on the customer and "Does the phone work?": no scan '
        'card, no phone boxes yet (owner, 2026-12-17)', (tester) async {
      await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
      expect(find.byKey(const Key('imei-top-card')), findsNothing);
      expect(find.byKey(const Key('service-customerSearch')), findsOneWidget);
      for (final c in ['works', 'noDisplay', 'dead']) {
        expect(find.byKey(Key('intake-$c')), findsOneWidget);
      }
      for (final f in ['brand', 'model', 'imei']) {
        expect(find.byKey(Key('service-$f')), findsNothing);
      }
    });

    testWidgets('the IMEI box has a camera button, as on Buy phone', (
      tester,
    ) async {
      // A repair's phone is in the hand: if it switches on, *#06# shows the
      // IMEI barcode on its screen.
      await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
      await reveal(tester, find.byKey(const Key('service-imei')));
      expect(
        find.descendant(
          of: find.byKey(const Key('service-imei')),
          matching: find.byKey(const Key('imei-scan')),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('a missing order is said so, not shown blank', (tester) async {
    await pumpService(tester, const ServiceDetailScreen(id: 'nope'));
    expect(find.textContaining('No service order nope'), findsOneWidget);
  });

  testWidgets('a phone back under the shop warranty is flagged at intake', (
    tester,
  ) async {
    final now = DateTime.now();
    await pumpService(
      tester,
      const ServiceListScreen(),
      seed: [
        ServiceOrder(
          id: 'old',
          orderNumber: 'SO-OLD',
          imei: '356789012345678',
          status: 'Completed',
          warrantyDays: 30,
          completedAt: now.subtract(const Duration(days: 3)),
        ),
      ],
    );
    await openNewRepair(tester);
    expect(find.byKey(const Key('warranty-hit')), findsNothing);
    await reveal(tester, find.byKey(const Key('service-imei')));
    await tester.enterText(
      find.byKey(const Key('service-imei')),
      '356789012345678',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('warranty-hit')), findsOneWidget);
    expect(find.textContaining('SO-OLD'), findsOneWidget);
  });

  testWidgets('a phone back under a warranty longer than the list keeps is '
      'still flagged at intake (R-108)', (tester) async {
    final now = DateTime.now();
    await pumpService(
      tester,
      const ServiceListScreen(),
      // Handed back 120 days ago with 180 days' warranty: only the server
      // has it now.
      store: _WindowedJobs([
        ServiceOrder(
          id: 'old',
          orderNumber: 'SO-OLD',
          imei: '356789012345678',
          status: 'Completed',
          warrantyDays: 180,
          completedAt: now.subtract(const Duration(days: 120)),
        ),
      ]),
    );
    await openNewRepair(tester);
    expect(find.byKey(const Key('warranty-hit')), findsNothing);
    await reveal(tester, find.byKey(const Key('service-imei')));
    await tester.enterText(
      find.byKey(const Key('service-imei')),
      '356789012345678',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('warranty-hit')), findsOneWidget);
    expect(find.textContaining('SO-OLD'), findsOneWidget);
  });

  testWidgets('marking a job Ready offers to tell the customer', (
    tester,
  ) async {
    await pumpService(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [_o('a', finalPrice: 1800)],
    );
    await reveal(tester, find.byKey(const Key('mark-ready')));
    await tester.tap(find.byKey(const Key('mark-ready')));
    await tester.pump();
    await tester.pump();
    expect(
      find.widgetWithText(SnackBarAction, 'Tell the customer'),
      findsOneWidget,
    );
  });

  testWidgets('the Mark ready button does the same in one tap', (tester) async {
    final store = await pumpService(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [_o('a', finalPrice: 1800)],
    );
    await reveal(tester, find.byKey(const Key('mark-ready')));
    await tester.tap(find.byKey(const Key('mark-ready')));
    await tester.pumpAndSettle();
    expect(store.byId('a')!.status, 'Ready');
    // Once Ready, the button has done its job and goes.
    expect(find.byKey(const Key('mark-ready')), findsNothing);
  });

  test('the track has four steps the customer understands', () {
    expect(trackStepOf('Received'), 0);
    expect(trackStepOf('In Progress'), 1);
    expect(trackStepOf('Parts Awaiting'), 1);
    expect(trackStepOf('Awaiting Customer Approval'), 1);
    expect(trackStepOf('Ready'), 2);
    expect(trackStepOf('Completed'), 3);
    expect(trackStepOf('Returned'), 3);
    // A status this build has never seen is still "being worked on".
    expect(trackStepOf('Waiting For Spare'), 1);
  });

  testWidgets('the job page shows where it is on the track', (tester) async {
    await pumpService(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [_o('a', finalPrice: 1800)],
    );
    expect(find.text('Where is it now?'), findsOneWidget);
    expect(find.byKey(const Key('track-1')), findsOneWidget);
    await reveal(tester, find.byKey(const Key('mark-ready')));
    await tester.tap(find.byKey(const Key('mark-ready')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('track-2')), findsOneWidget);
  });

  testWidgets('the track says what it is waiting for, as the status does', (
    tester,
  ) async {
    await pumpService(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [_o('a', finalPrice: 1800).copyWith(status: 'Parts Awaiting')],
    );
    final track = find.byKey(const Key('track-1'));
    expect(
      find.descendant(of: track, matching: find.text('Parts awaiting')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: track, matching: find.text('Working')),
      findsNothing,
    );
  });

  group('the technician is a staff member', () {
    Finder personChip() => find.byWidgetPredicate((w) {
      final k = w.key;
      return k is ValueKey<String> &&
          k.value.startsWith('technician-') &&
          !const [
            'technician-typed',
            'technician-card',
            'technician-change',
          ].contains(k.value);
    });

    testWidgets('picked on a new repair, the job is linked to their account', (
      tester,
    ) async {
      final store = await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
      await addCustomer(tester, 'service', phone: '9876543210');
      await reveal(tester, find.byKey(const Key('service-brand')));
      await tester.enterText(find.byKey(const Key('service-brand')), 'Honor');
      await reveal(tester, find.byKey(const Key('service-model')));
      await tester.enterText(find.byKey(const Key('service-model')), 'X9b');
      await tester.pumpAndSettle();
      await noImei(tester);
      await reveal(tester, find.byKey(const Key('service-complaintFind')));
      await tester.enterText(
        find.byKey(const Key('service-complaintFind')),
        'charging',
      );
      await tester.pumpAndSettle();
      final complaint = find.widgetWithText(FilterChip, 'Not charging');
      await reveal(tester, complaint);
      await tester.ensureVisible(complaint);
      await reveal(tester, complaint);
      await tester.tap(complaint);
      await tester.pumpAndSettle();
      // No free typing: the box is gone, the people are there — the owner
      // or whoever is signed in too, marked as themselves.
      await reveal(tester, find.byKey(const Key('service-technician')));
      expect(find.byKey(const Key('service-technician')), findsOneWidget);
      expect(find.textContaining('(me)'), findsOneWidget);
      final person = personChip().first;
      await reveal(tester, person);
      await tester.ensureVisible(person);
      await reveal(tester, person);
      await tester.tap(person);
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('service-estimatedPrice')));
      await tester.enterText(
        find.byKey(const Key('service-estimatedPrice')),
        '1500',
      );
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Save');
      await reveal(tester, save);
      await tester.ensureVisible(save);
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final o = store.orders.single;
      expect(o.technicianUid, isNotEmpty);
      expect(o.technician, isNotEmpty);
      expect(o.assignedAt, isNotNull);
    });

    Future<void> fillNewRepair(WidgetTester tester) async {
      await openNewRepair(tester);
      await addCustomer(tester, 'service', phone: '9876543210');
      await reveal(tester, find.byKey(const Key('service-brand')));
      await tester.enterText(find.byKey(const Key('service-brand')), 'Honor');
      await reveal(tester, find.byKey(const Key('service-model')));
      await tester.enterText(find.byKey(const Key('service-model')), 'X9b');
      await tester.pumpAndSettle();
      await noImei(tester);
      await reveal(tester, find.byKey(const Key('service-complaintFind')));
      await tester.enterText(
        find.byKey(const Key('service-complaintFind')),
        'charging',
      );
      await tester.pumpAndSettle();
      final complaint = find.widgetWithText(FilterChip, 'Not charging');
      await reveal(tester, complaint);
      await tester.ensureVisible(complaint);
      await reveal(tester, complaint);
      await tester.tap(complaint);
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('service-estimatedPrice')));
      await tester.enterText(
        find.byKey(const Key('service-estimatedPrice')),
        '1500',
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a new repair already has whoever is signed in as its '
        'technician: nobody has to be picked', (tester) async {
      final store = await pumpService(tester, const ServiceListScreen());
      await fillNewRepair(tester);
      final save = find.widgetWithText(FilledButton, 'Save');
      await reveal(tester, save);
      await tester.ensureVisible(save);
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final o = store.orders.single;
      expect(o.technicianUid, isNotEmpty);
      expect(o.technician, isNotEmpty);
    });

    testWidgets('there is no "Nobody" to pick; an old repair with nobody on '
        'it opens with nobody picked', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a').copyWith(technician: '', technicianUid: '')],
        isAdmin: true,
      );
      await reveal(tester, find.byKey(const Key('technician-change')));
      await tester.tap(find.byKey(const Key('technician-change')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('technician-none')), findsNothing);
      expect(find.text('Nobody'), findsNothing);
      expect(
        tester
            .widget<ChoiceRow<String>>(find.byType(ChoiceRow<String>).last)
            .selected,
        isNull,
      );
      expect(store.byId('a')!.technicianUid, isEmpty);
    });

    testWidgets('the owner changes it from the repair page; a typed name '
        'shows as not linked', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a').copyWith(technician: 'Suresh')],
        isAdmin: true,
      );
      expect(find.text('Suresh (not linked)'), findsOneWidget);
      await reveal(tester, find.byKey(const Key('technician-change')));
      await tester.tap(find.byKey(const Key('technician-change')));
      await tester.pumpAndSettle();
      await reveal(tester, personChip().first);
      await tester.tap(personChip().first);
      await tester.pumpAndSettle();
      final o = store.byId('a')!;
      expect(o.technicianUid, isNotEmpty);
      expect(o.technician, isNot('Suresh'));
      expect(find.byKey(const Key('technician-card')), findsOneWidget);
    });

    testWidgets('staff see who is on it but cannot change it', (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a').copyWith(technician: 'Suresh')],
      );
      expect(find.byKey(const Key('technician-card')), findsOneWidget);
      expect(find.byKey(const Key('technician-change')), findsNothing);
    });
  });

  testWidgets('the lock has its own card: hidden until Show, pattern drawn', (
    tester,
  ) async {
    await pumpService(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [_o('a').copyWith(lockType: 'Pattern', lockValue: '1-2-3-6-9')],
    );
    expect(find.byKey(const Key('lock-card')), findsOneWidget);
    expect(find.byKey(const Key('lock-pattern')), findsNothing);
    await reveal(tester, find.byKey(const Key('lock-show')));
    await tester.tap(find.byKey(const Key('lock-show')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('lock-pattern')), findsOneWidget);
  });

  testWidgets('a PIN shows as dots until Show', (tester) async {
    await pumpService(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [_o('a').copyWith(lockType: 'PIN', lockValue: '4417')],
    );
    expect(find.text('4417'), findsNothing);
    await reveal(tester, find.byKey(const Key('lock-show')));
    await tester.tap(find.byKey(const Key('lock-show')));
    await tester.pumpAndSettle();
    expect(find.text('4417'), findsOneWidget);
  });

  testWidgets(
    'the repair form shows the job\'s photos and keeps them on save',
    (tester) async {
      final order = _o(
        'a',
        status: 'Received',
      ).copyWith(photos: const ['fs://shops/s1/photos/202611/1.jpg']);
      final store = await pumpService(
        tester,
        Scaffold(body: ServiceIntakeForm(existing: order)),
        seed: [order],
      );
      await reveal(tester, find.byKey(const Key('intake-photo-strip')));
      expect(find.byKey(const Key('intake-photo-strip')), findsOneWidget);
      expect(find.byKey(const Key('intake-photo-0')), findsOneWidget);
      await reveal(tester, find.byKey(const Key('service-save')));
      await tester.ensureVisible(find.byKey(const Key('service-save')));
      await reveal(tester, find.byKey(const Key('service-save')));
      await tester.tap(find.byKey(const Key('service-save')));
      await tester.pumpAndSettle();
      expect(store.byId('a')!.photos, ['fs://shops/s1/photos/202611/1.jpg']);
    },
  );

  testWidgets('photos wait for a tap, but for the first; empty slots show '
      'where they go', (tester) async {
    // The first loads by itself for the big photo on top: here already.
    PhotoBytes.instance.remember(
      'fs://shops/s1/photos/202611/1.jpg',
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
      ),
    );
    await pumpService(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [
        _o('a').copyWith(
          photos: const [
            'fs://shops/s1/photos/202611/1.jpg',
            'fs://shops/s1/photos/202611/2.jpg',
          ],
        ),
      ],
    );
    expect(find.byKey(const Key('repair-photo-strip')), findsOneWidget);
    // Not downloaded yet: the tile says so.
    expect(
      find.descendant(
        of: find.byKey(const Key('repair-photo-1')),
        matching: find.text('Tap to view'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('repair-photo-empty-0')), findsOneWidget);
  });

  testWidgets('an enquiry\'s customer beats a stale repair draft', (
    tester,
  ) async {
    final drafts = InMemoryDraftStore();
    await drafts.write(draftKey('service'), {
      'customerPhone': '9000000000',
      'customerName': 'Yesterday',
      'brand': 'Nokia',
    });
    await pumpService(
      tester,
      const ServiceIntakeForm(
        prefill: IntakePrefill(
          customerPhone: '9876543210',
          customerName: 'Ramesh K',
        ),
      ),
      drafts: drafts,
    );
    // The enquiry's person is on the card, not yesterday's.
    expect(find.byKey(const Key('service-customer-card')), findsOneWidget);
    expect(find.text('Ramesh K'), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('Yesterday'), findsNothing);
  });

  testWidgets('a half-typed repair comes back when the form opens again', (
    tester,
  ) async {
    // The form's own first change (the technician filled in at the start)
    // used to save the new, near-empty form over the draft before it was
    // read: closing a half-typed repair lost it (seen on the phone).
    final drafts = InMemoryDraftStore();
    await drafts.write(draftKey('service'), {
      'brand': 'Samsung',
      'model': 'Galaxy A54',
      'imei': '356789104523871',
    });
    await pumpService(
      tester,
      ServiceIntakeForm(draft: draftKey('service')),
      drafts: drafts,
    );
    expect(find.text('Samsung'), findsWidgets);
    expect(find.text('Galaxy A54'), findsWidgets);
    expect(find.text('356789104523871'), findsOneWidget);
    final kept = await drafts.read(draftKey('service'));
    expect(kept?.values['brand'], 'Samsung');
  });

  testWidgets('money is drawn with commas, kept plain in the draft; the '
      'calculator adds up the parts', (tester) async {
    final drafts = InMemoryDraftStore();
    await drafts.write(draftKey('service'), {
      'brand': 'Samsung',
      'estimatedPrice': '125000',
      'rawMaterialCost': '1000',
    });
    await pumpService(
      tester,
      ServiceIntakeForm(draft: draftKey('service')),
      drafts: drafts,
    );
    String text(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
    final estimate = find.byKey(const Key('service-estimatedPrice'));
    await reveal(tester, estimate);
    expect(text('service-estimatedPrice'), '1,25,000');
    final calc = find.byKey(const Key('service-parts-calc'));
    await reveal(tester, calc);
    await tester.ensureVisible(calc);
    await tester.pumpAndSettle();
    await tester.tap(calc);
    await tester.pumpAndSettle();
    expect(find.text('Total ₹1,000'), findsOneWidget);
    for (final k in ['calc-key-plus', 'calc-key-5', 'calc-use']) {
      await tester.tap(find.byKey(Key(k)));
      await tester.pumpAndSettle();
    }
    expect(text('service-rawMaterialCost'), '1,005');
    await tester.pump(const Duration(seconds: 2));
    final kept = await drafts.read(draftKey('service'));
    expect(kept?.values['estimatedPrice'], '125000');
    expect(kept?.values['rawMaterialCost'], '1005');
  });

  testWidgets('a draft keeps a split advance', (tester) async {
    final drafts = InMemoryDraftStore();
    await drafts.write(draftKey('service'), {
      'brand': 'Samsung',
      'advanceMethod': 'Split',
      'splitCash': '300',
      'splitUpi': '200',
    });
    await pumpService(
      tester,
      ServiceIntakeForm(draft: draftKey('service')),
      drafts: drafts,
    );
    final split = find.byKey(const Key('service-split'));
    await reveal(tester, split);
    expect(find.text('Cash ₹300 · UPI ₹200'), findsOneWidget);
    expect(find.byKey(const Key('service-advancePaid')), findsNothing);
    await tester.ensureVisible(split);
    await tester.tap(split);
    await tester.pumpAndSettle();
    final cash = find.byKey(const Key('service-splitCash'));
    expect(tester.widget<TextField>(cash).controller!.text, '300');
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('service-splitUpi')))
          .controller!
          .text,
      '200',
    );
  });

  // The owner, 2026-12-24: a new repair's advance no longer starts at the
  // method used last time (2026-12-14): nothing is picked, and Save waits.
  testWidgets('a new repair\'s advance starts with nothing picked', (
    tester,
  ) async {
    await pumpService(tester, const ServiceIntakeForm());
    await reveal(tester, find.byKey(const Key('service-advancePaid')));
    await tester.enterText(find.byKey(const Key('service-advancePaid')), '500');
    await tester.pumpAndSettle();
    final row = find.ancestor(
      of: find.byKey(const Key('advance-UPI')),
      matching: find.byType(PayTiles),
    );
    expect(tester.widget<PayTiles>(row.first).picked, isNull);
  });

  // The usual way to pay (owner, 2026-12-29): a new repair's advance starts
  // on it; the Advance box still starts empty.
  testWidgets('a new repair\'s advance starts on the shop\'s usual way', (
    tester,
  ) async {
    await pumpService(tester, const ServiceIntakeForm(), usualPay: 'UPI');
    await reveal(tester, find.byKey(const Key('service-advancePaid')));
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('service-advancePaid')))
          .controller!
          .text,
      '',
    );
    await tester.enterText(find.byKey(const Key('service-advancePaid')), '500');
    await tester.pumpAndSettle();
    final row = find.ancestor(
      of: find.byKey(const Key('advance-UPI')),
      matching: find.byType(PayTiles),
    );
    expect(tester.widget<PayTiles>(row.first).picked, 'UPI');
  });

  // A repair with no advance stores Cash as its way: a first advance added on
  // an edit must not go in as Cash by itself (R-150).
  testWidgets('a first advance on a saved repair starts on the usual way, or '
      'on nothing', (tester) async {
    final o = _o('r9');
    for (final (usual, picked) in [('UPI', 'UPI'), ('', null)]) {
      await tester.pumpWidget(const SizedBox());
      await pumpService(
        tester,
        ServiceIntakeForm(existing: o),
        seed: [o],
        isAdmin: true,
        usualPay: usual,
      );
      final box = find.byKey(const Key('service-advancePaid'));
      await reveal(tester, box);
      await tester.enterText(box, '500');
      await tester.pumpAndSettle();
      final row = find.ancestor(
        of: find.byKey(const Key('advance-UPI')),
        matching: find.byType(PayTiles),
      );
      expect(tester.widget<PayTiles>(row.first).picked, picked);
    }
  });

  group('several phones in one visit', () {
    Future<void> fillPhone(
      WidgetTester tester,
      String brand,
      String model, {
      bool phone = true,
    }) async {
      if (phone) {
        await addCustomer(tester, 'service', phone: '9876543210');
      }
      await reveal(tester, find.byKey(const Key('service-brand')));
      await tester.enterText(find.byKey(const Key('service-brand')), brand);
      await reveal(tester, find.byKey(const Key('service-model')));
      await tester.enterText(find.byKey(const Key('service-model')), model);
      await tester.pumpAndSettle();
      await noImei(tester);
      await reveal(tester, find.byKey(const Key('service-complaintFind')));
      await tester.enterText(
        find.byKey(const Key('service-complaintFind')),
        'charging',
      );
      await tester.pumpAndSettle();
      final complaint = find.widgetWithText(FilterChip, 'Not charging');
      await reveal(tester, complaint);
      await tester.ensureVisible(complaint);
      await tester.pumpAndSettle();
      await reveal(tester, complaint);
      await tester.tap(complaint);
      await tester.pumpAndSettle();
      // The estimate is required.
      await reveal(tester, find.byKey(const Key('service-estimatedPrice')));
      await tester.enterText(
        find.byKey(const Key('service-estimatedPrice')),
        '1500',
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Save & add another phone: the customer is typed once and '
        'both jobs share the visit', (tester) async {
      final store = await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
      await fillPhone(tester, 'Honor', 'X9b');
      await reveal(tester, find.byKey(const Key('form-more')));
      await tester.tap(find.byKey(const Key('form-more')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('service-save-another')));
      await tester.pumpAndSettle();

      // A fresh form for the same customer, saying so.
      expect(find.byKey(const Key('service-visit-banner')), findsOneWidget);
      await fillPhone(tester, 'Vivo', 'Y21', phone: false);
      await reveal(tester, find.byKey(const Key('service-estimatedPrice')));
      await tester.enterText(
        find.byKey(const Key('service-estimatedPrice')),
        '1500',
      );
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Save');
      await reveal(tester, save);
      await tester.ensureVisible(save);
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(store.orders, hasLength(2));
      final ids = store.orders.map((o) => o.visitId).toSet();
      expect(ids, hasLength(1));
      expect(ids.single, isNotEmpty);
      expect(store.orders.map((o) => o.brand).toSet(), {'Honor', 'Vivo'});
      // The number was typed once, for the first phone only.
      expect(store.orders.map((o) => o.customerPhone).toSet(), {'9876543210'});
      // The sheet after the last Save has both phones, not only the last
      // (bug review 23 Dec, item 24).
      final sheet = find.byKey(const Key('after-new-repair'));
      expect(sheet, findsOneWidget);
      for (final o in store.orders) {
        expect(
          find.descendant(
            of: sheet,
            matching: find.textContaining(o.orderNumber),
          ),
          findsWidgets,
          reason: o.orderNumber,
        );
      }
      expect(
        find.descendant(
          of: sheet,
          matching: find.byWidgetPredicate(
            (w) =>
                w.key is ValueKey<String> &&
                (w.key! as ValueKey<String>).value.startsWith(
                  'after-save-whatsapp',
                ),
          ),
        ),
        findsNWidgets(2),
      );
    });

    // Board A, owner 2026-12-22: the advance in cash and UPI at once, as
    // in Buy phone. Each part is its own payment; the job keeps a real way
    // of paying, never "Split".
    testWidgets('a split advance saves a cash and a UPI payment', (
      tester,
    ) async {
      final store = await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
      await fillPhone(tester, 'Honor', 'X9b');
      final advance = find.byKey(const Key('service-advancePaid'));
      await reveal(tester, advance);
      await tester.enterText(advance, '500');
      await tester.pumpAndSettle();
      final split = find.byKey(const Key('advance-Split'));
      await reveal(tester, split);
      await tester.tap(split);
      await tester.pumpAndSettle();
      // What was typed starts as the cash part, in a small form on top.
      final cash = find.byKey(const Key('service-splitCash'));
      final upi = find.byKey(const Key('service-splitUpi'));
      expect(tester.widget<TextField>(cash).controller!.text, '500');
      await tester.enterText(cash, '300');
      await tester.enterText(upi, '200');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('split-done')));
      await tester.pumpAndSettle();
      // The one box is gone; a line says both parts.
      expect(advance, findsNothing);
      expect(find.text('Cash ₹300 · UPI ₹200'), findsOneWidget);
      // Left to pay counts both parts.
      expect(
        tester.widget<Text>(find.byKey(const Key('service-leftToPay'))).data,
        '₹1,000',
      );
      final save = find.widgetWithText(FilledButton, 'Save');
      await reveal(tester, save);
      await tester.ensureVisible(save);
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      final o = store.orders.single;
      expect(o.advancePaid, 500);
      expect(o.advanceMethod, 'Cash');
      expect(
        [for (final p in o.payments) (p.method, p.amount)],
        [('Cash', 300), ('UPI', 200)],
      );
    });

    testWidgets('an advance by card is charged; an edit charges only what '
        'was added', (tester) async {
      Future<void> save() async {
        final save = find.widgetWithText(FilledButton, 'Save');
        await reveal(tester, save);
        await tester.ensureVisible(save);
        await reveal(tester, save);
        await tester.tap(save);
        await tester.pumpAndSettle();
      }

      final advance = find.byKey(const Key('service-advancePaid'));
      final store = await pumpService(tester, const ServiceListScreen());
      await lastSettings.setCardCharges(
        debitPct: 2.5,
        creditPct: 1.5,
        refundOnCancel: true,
      );
      await openNewRepair(tester);
      await fillPhone(tester, 'Honor', 'X9b');
      await reveal(tester, advance);
      await tester.enterText(advance, '400');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('advance-Card')));
      await tester.tap(find.byKey(const Key('advance-Card')));
      await tester.pumpAndSettle();
      // Which card is tapped too (owner, 2026-12-24).
      await reveal(tester, find.byKey(const Key('advance-card-Debit')));
      await tester.tap(find.byKey(const Key('advance-card-Debit')));
      await tester.pumpAndSettle();
      expect(find.text('+ ₹10'), findsOneWidget);
      await save();
      final o = store.orders.single;
      expect(o.payments.single.charge, 10);
      expect(o.advancePaid, 400);

      await tester.pumpWidget(const SizedBox());
      final again = await pumpService(
        tester,
        ServiceIntakeForm(existing: o),
        seed: [o],
      );
      await lastSettings.setCardCharges(
        debitPct: 2.5,
        creditPct: 1.5,
        refundOnCancel: true,
      );
      await reveal(tester, advance);
      // Nothing added yet: nothing to charge.
      expect(find.byKey(const Key('advance-card-kind')), findsNothing);
      await tester.enterText(advance, '600');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('advance-card-Credit')));
      await tester.tap(find.byKey(const Key('advance-card-Credit')));
      await tester.pumpAndSettle();
      expect(find.text('+ ₹3'), findsOneWidget);
      await save();
      final edited = again.orders.single;
      expect(edited.advancePaid, 600);
      expect([for (final p in edited.payments) p.charge], [10, 3]);
    });

    testWidgets('leaving Split puts the parts back in one advance; an '
        'edit has no Split', (tester) async {
      final store = await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
      await fillPhone(tester, 'Honor', 'X9b');
      final advance = find.byKey(const Key('service-advancePaid'));
      await reveal(tester, advance);
      await tester.enterText(advance, '400');
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('advance-Split')));
      await tester.tap(find.byKey(const Key('advance-Split')));
      await tester.pumpAndSettle();
      final upi = find.byKey(const Key('service-splitUpi'));
      await tester.enterText(upi, '100');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('split-done')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('advance-UPI')));
      await tester.tap(find.byKey(const Key('advance-UPI')));
      await tester.pumpAndSettle();
      await reveal(tester, advance);
      expect(tester.widget<TextField>(advance).controller!.text, '500');
      final save = find.widgetWithText(FilledButton, 'Save');
      await reveal(tester, save);
      await tester.ensureVisible(save);
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final o = store.orders.single;
      expect(o.advancePaid, 500);
      expect(o.advanceMethod, 'UPI');
      expect(o.payments.single.method, 'UPI');

      // Editing it: Cash, UPI and Card, no Split.
      await tester.pumpWidget(const SizedBox());
      await pumpService(tester, ServiceIntakeForm(existing: o), seed: [o]);
      await reveal(tester, find.byKey(const Key('advance-UPI')));
      expect(find.byKey(const Key('advance-Split')), findsNothing);
    });

    testWidgets("a known number fills the customer's name without tapping the "
        'match (FM #18)', (tester) async {
      final store = await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
      await fillPhone(tester, 'Honor', 'X9b');
      await reveal(tester, find.byKey(const Key('service-estimatedPrice')));
      await tester.enterText(
        find.byKey(const Key('service-estimatedPrice')),
        '1500',
      );
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Save');
      await reveal(tester, save);
      await tester.ensureVisible(save);
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(store.orders.single.customerName, isNotEmpty);
      expect(store.orders.single.customerId, isNotNull);
    });

    testWidgets('searching by name lists the matching customers; tapping one '
        'fills their number, name and address', (tester) async {
      final store = await pumpService(tester, const ServiceListScreen());
      await lastBook.save(
        const Customer(
          id: 'c-ravi',
          name: 'Ravi Kumar',
          phone: '9444400001',
          address: '4 Mill Road, Erode',
        ),
      );
      await lastBook.save(
        const Customer(id: 'c-sita', name: 'Sita', phone: '9444400002'),
      );
      await openNewRepair(tester);

      final search = find.byKey(const Key('service-customerSearch'));
      await reveal(tester, search);
      await tester.ensureVisible(search);
      await reveal(tester, search);
      await tester.enterText(search, 'rav');
      await tester.pumpAndSettle();
      // Only the matching person, with their number to tell people apart.
      expect(find.byKey(const Key('customer-c-ravi')), findsOneWidget);
      expect(find.byKey(const Key('customer-c-sita')), findsNothing);

      await reveal(tester, find.byKey(const Key('customer-c-ravi')));
      await tester.tap(find.byKey(const Key('customer-c-ravi')));
      await tester.pumpAndSettle();
      // The person is on the card with their number; the box steps aside.
      expect(find.byKey(const Key('service-customer-card')), findsOneWidget);
      expect(find.text('Ravi Kumar'), findsOneWidget);
      expect(find.text('9444400001'), findsOneWidget);
      expect(search, findsNothing);
      // Their address is on its line, which opens it split into its boxes.
      expect(find.text('4 Mill Road, Erode'), findsOneWidget);
      await reveal(tester, find.byKey(const Key('service-customer-more')));
      await tester.tap(find.byKey(const Key('service-customer-more')));
      await tester.pumpAndSettle();
      String text(String f) =>
          tester.widget<TextField>(find.byKey(Key(f))).controller!.text;
      expect(text('service-customerAddress-line'), '4 Mill Road');
      expect(text('service-customerAddress-city'), 'Erode');
      expect(store.orders, isEmpty);
    });

    testWidgets(
      'a number finds them too, and a stranger says how to add them',
      (tester) async {
        await pumpService(tester, const ServiceListScreen());
        await lastBook.save(
          const Customer(id: 'c-ravi', name: 'Ravi Kumar', phone: '9444400001'),
        );
        await openNewRepair(tester);
        final search = find.byKey(const Key('service-customerSearch'));
        await reveal(tester, search);
        await tester.ensureVisible(search);
        await reveal(tester, search);
        await tester.enterText(search, '94444');
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('customer-c-ravi')), findsOneWidget);
        await reveal(tester, search);
        await tester.enterText(search, 'Zed Newcomer');
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('customer-c-ravi')), findsNothing);
        expect(find.byKey(const Key('service-add-customer')), findsOneWidget);
        // A screen reader finds it too, as a button.
        final handle = tester.ensureSemantics();
        expect(
          tester.getSemantics(find.byKey(const Key('service-add-customer'))),
          matchesSemantics(
            label: 'Add "Zed Newcomer" as a new customer',
            isButton: true,
            hasTapAction: true,
            isFocusable: true,
            hasFocusAction: true,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets('the address is asked of a known customer too: typed here, '
        'kept on the job and on their record', (tester) async {
      final store = await pumpService(tester, const ServiceListScreen());
      await openNewRepair(tester);
      await fillPhone(tester, 'Honor', 'X9b');
      await reveal(tester, find.byKey(const Key('service-customer-more')));
      await tester.tap(find.byKey(const Key('service-customer-more')));
      await tester.pumpAndSettle();
      final box = find.byKey(const Key('service-customerAddress-line'));
      await reveal(tester, box);
      await tester.ensureVisible(box);
      await reveal(tester, box);
      await tester.enterText(box, '9 Gandhi Road');
      await reveal(
        tester,
        find.byKey(const Key('service-customerAddress-city')),
      );
      await tester.enterText(
        find.byKey(const Key('service-customerAddress-city')),
        'Erode',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('address-done')));
      await tester.pumpAndSettle();
      expect(find.text('9 Gandhi Road, Erode'), findsOneWidget);
      await reveal(tester, find.byKey(const Key('service-estimatedPrice')));
      await tester.enterText(
        find.byKey(const Key('service-estimatedPrice')),
        '1500',
      );
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Save');
      await reveal(tester, save);
      await tester.ensureVisible(save);
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final job = store.orders.single;
      expect(job.customerAddress, '9 Gandhi Road, Erode');
      // The customer was already in the book: their record has it now.
      expect(lastBook.byId(job.customerId!)!.address, '9 Gandhi Road, Erode');
    });

    testWidgets("the job's page shows the customer's address", (tester) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a').copyWith(customerAddress: '9 Gandhi Road, Erode')],
      );
      expect(find.byKey(const Key('repair-customer-address')), findsOneWidget);
      expect(find.text('9 Gandhi Road, Erode'), findsOneWidget);
    });

    testWidgets("a job's page lists the other phones in its visit", (
      tester,
    ) async {
      final a = ServiceOrder.fromMap('a', {
        ..._o('a').toMap(),
        'visitId': 'a',
        'createdAt': '2026-03-01T10:00:00',
      });
      final b = ServiceOrder.fromMap('b', {
        ..._o('b').toMap(),
        'orderNumber': 'SO-20260304-002',
        'brand': 'Vivo',
        'model': 'Y21',
        'visitId': 'a',
        'createdAt': '2026-03-01T10:05:00',
      });
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [a, b],
      );
      expect(find.byKey(const Key('visit-card')), findsOneWidget);
      expect(find.text('Phones in this visit'), findsOneWidget);
      expect(find.byKey(const Key('visit-b')), findsOneWidget);
      expect(find.text('Vivo Y21'), findsOneWidget);
    });

    testWidgets('adding a phone to a lone job puts both in one visit', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      await reveal(tester, find.byKey(const Key('visit-add')));
      await tester.tap(find.byKey(const Key('visit-add')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('service-visit-banner')), findsOneWidget);
      await fillPhone(tester, 'Vivo', 'Y21', phone: false);
      await reveal(tester, find.byKey(const Key('service-estimatedPrice')));
      await tester.enterText(
        find.byKey(const Key('service-estimatedPrice')),
        '1500',
      );
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Save');
      await reveal(tester, save);
      await tester.ensureVisible(save);
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(store.orders, hasLength(2));
      expect(store.byId('a')!.visitId, 'a');
      expect(store.orders.every((o) => o.visitId == 'a'), isTrue);
    });
  });

  testWidgets('the X on an unchanged Edit just closes; a change asks first '
      '(report 2 #8)', (tester) async {
    await pumpService(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [_o('a')],
    );
    await moreRow(tester, 'more-edit');
    expect(find.byType(ServiceIntakeForm), findsOneWidget);
    await reveal(tester, find.byKey(const Key('form-close')));
    await tester.tap(find.byKey(const Key('form-close')));
    await tester.pumpAndSettle();
    expect(find.text('Throw away your changes?'), findsNothing);
    expect(find.byType(ServiceIntakeForm), findsNothing);

    await moreRow(tester, 'more-edit');
    await reveal(tester, find.byKey(const Key('service-complaintNotes')));
    await tester.enterText(
      find.byKey(const Key('service-complaintNotes')),
      'Also the speaker',
    );
    await reveal(tester, find.byKey(const Key('form-close')));
    await tester.tap(find.byKey(const Key('form-close')));
    await tester.pumpAndSettle();
    expect(find.text('Throw away your changes?'), findsOneWidget);
    await reveal(tester, find.byKey(const Key('discard-confirm')));
    await tester.tap(find.byKey(const Key('discard-confirm')));
    await tester.pumpAndSettle();
    expect(find.byType(ServiceIntakeForm), findsNothing);
  });

  testWidgets('an Edit saved after another phone changed the job keeps that '
      'change, and everything the form does not ask (B-7, B-8)', (
    tester,
  ) async {
    final job = _o('a').copyWith(
      customerId: 'c-old',
      customerPhone: '9000000001',
      stockDeviceId: 'sh-9',
      cardCharge: 25,
      cardKind: 'Credit card',
      cardChargePct: 2,
      discount: 40,
      discountReason: 'Regular',
      discountBy: 'Asen',
      walletUsed: 30,
    );
    final store = await pumpService(
      tester,
      Scaffold(body: ServiceIntakeForm(existing: job)),
      seed: [job],
    );
    // Meanwhile, at the other counter.
    await store.setCosts(
      'a',
      rawMaterial: 111,
      outsideLabour: 222,
      outsideBy: 'Kumar',
    );
    final before = {...store.byId('a')!.toMap()};
    await reveal(tester, find.byKey(const Key('service-complaintNotes')));
    await tester.enterText(
      find.byKey(const Key('service-complaintNotes')),
      'Also the speaker',
    );
    final save = find.byKey(const Key('service-save'));
    await reveal(tester, save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final after = store.byId('a')!;
    expect(after.complaintNotes, 'Also the speaker');
    expect(after.rawMaterialCost, 111);
    expect(after.outsideLabourCost, 222);
    expect(after.outsideLabourBy, 'Kumar');
    expect(after.customerId, 'c-old');
    expect(after.stockDeviceId, 'sh-9');
    expect(after.cardCharge, 25);
    expect(after.discount, 40);
    expect(after.walletUsed, 30);
    // And nothing else at all (the shop's check list is filled in unticked).
    const changed = {'complaintNotes', 'updatedAt', 'checklist'};
    expect(
      {...after.toMap()}..removeWhere((k, _) => changed.contains(k)),
      before..removeWhere((k, _) => changed.contains(k)),
    );
  });

  testWidgets('a new number on an Edit lets go of the old customer (B-8)', (
    tester,
  ) async {
    final job = _o('a')
        .copyWith(customerId: 'c-old', customerPhone: '9000000001');
    final store = await pumpService(
      tester,
      Scaffold(body: ServiceIntakeForm(existing: job)),
      seed: [job],
    );
    final change = find.byKey(const Key('service-customer-change'));
    await reveal(tester, change);
    await tester.tap(change);
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('service-customerSearch')));
    await tester.enterText(
      find.byKey(const Key('service-customerSearch')),
      '9000000002',
    );
    await tester.pumpAndSettle();
    final add = find.byKey(const Key('service-add-customer'));
    await reveal(tester, add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('service-new-name')), 'Meena');
    final keep = find.byKey(const Key('service-new-save'));
    await reveal(tester, keep);
    await tester.tap(keep);
    await tester.pumpAndSettle();
    final save = find.byKey(const Key('service-save'));
    await reveal(tester, save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(store.byId('a')!.customerPhone, '9000000002');
    expect(store.byId('a')!.customerName, 'Meena');
    expect(store.byId('a')!.customerId, isNot('c-old'));
  });

  group('collecting what was left due', () {
    ServiceOrder owing() => ServiceOrder(
      id: 'a',
      orderNumber: 'SO-20260304-001',
      customerId: 'c-1',
      customerName: 'Ramesh K',
      customerPhone: '9876543210',
      brand: 'Samsung',
      model: 'Galaxy M14',
      estimatedPrice: 1800,
      finalPrice: 1800,
      status: 'Completed',
      completedAt: DateTime(2026, 3, 2),
      receivedAt: DateTime(2026, 3, 1),
      pickupPayment: Collection(
        amount: 500,
        method: 'Cash',
        at: DateTime(2026, 3, 2),
      ),
      creditLeft: 1300,
    );

    testWidgets('an admin collects part, then the rest; the page follows', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [owing()],
        isAdmin: true,
      );
      expect(find.text('Collect ₹1,300 due'), findsOneWidget);
      await reveal(tester, find.byKey(const Key('collect-due')));
      await tester.tap(find.byKey(const Key('collect-due')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('collect-due-amount')));
      await tester.enterText(
        find.byKey(const Key('collect-due-amount')),
        '800',
      );
      await reveal(tester, find.byKey(const Key('collect-due-UPI')));
      await tester.tap(find.byKey(const Key('collect-due-UPI')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('collect-due-save')));
      await tester.tap(find.byKey(const Key('collect-due-save')));
      await tester.pumpAndSettle();

      expect(repairBalanceDue(store.byId('a')!), 500);
      expect(store.byId('a')!.duePayments.single.method, 'UPI');
      expect(find.text('Collect ₹500 due'), findsOneWidget);
      expect(find.text('Due collected'), findsOneWidget);

      await reveal(tester, find.byKey(const Key('collect-due')));
      await tester.tap(find.byKey(const Key('collect-due')));
      await tester.pumpAndSettle();
      // The rest: "All" and Cash, tapped (owner, 2026-12-24).
      await reveal(tester, find.byKey(const Key('collect-due-fill')));
      await tester.tap(find.byKey(const Key('collect-due-fill')));
      await reveal(tester, find.byKey(const Key('collect-due-Cash')));
      await tester.tap(find.byKey(const Key('collect-due-Cash')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('collect-due-save')));
      await tester.tap(find.byKey(const Key('collect-due-save')));
      await tester.pumpAndSettle();
      expect(repairBalanceDue(store.byId('a')!), 0);
      // Settled: back to the usual final-bill button.
      expect(find.byKey(const Key('collect-due')), findsNothing);
      expect(find.byKey(const Key('print-final-bill')), findsOneWidget);
    });

    testWidgets('more than is owed is refused', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [owing()],
        isAdmin: true,
      );
      await reveal(tester, find.byKey(const Key('collect-due')));
      await tester.tap(find.byKey(const Key('collect-due')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('collect-due-amount')));
      await tester.enterText(
        find.byKey(const Key('collect-due-amount')),
        '1301',
      );
      await reveal(tester, find.byKey(const Key('collect-due-save')));
      await tester.tap(find.byKey(const Key('collect-due-save')));
      await tester.pumpAndSettle();
      expect(find.text('That is more than is owed'), findsOneWidget);
      expect(store.byId('a')!.duePayments, isEmpty);
    });

    testWidgets('staff see what is due but do not collect it (as on bills)', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [owing()],
      );
      expect(find.byKey(const Key('collect-due')), findsNothing);
      expect(find.text('Still due'), findsOneWidget);
    });
  });

  group('the Outside labour page', () {
    testWidgets('each person, what is owed, and Pay all pays every job', (
      tester,
    ) async {
      final store = await pumpService(
        tester,
        const OutsideLabourScreen(),
        isAdmin: true,
        seed: [
          _o('a').copyWith(outsideLabourCost: 300, outsideLabourBy: 'Raju'),
          _o('b').copyWith(
            orderNumber: 'SO-20260304-002',
            outsideLabourCost: 200,
            outsideLabourBy: 'Raju',
          ),
          _o('c').copyWith(
            orderNumber: 'SO-20260304-003',
            outsideLabourCost: 150,
            outsideLabourBy: 'Mani',
          ),
          // No outside work: not on the page.
          _o('d').copyWith(orderNumber: 'SO-20260304-004'),
        ],
      );
      void total(String amount, String words) {
        final box = find.byKey(const Key('outside-total'));
        expect(
          find.descendant(of: box, matching: find.text(amount)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: box, matching: find.text(words)),
          findsOneWidget,
        );
      }

      total('₹650', 'You owe for outside work · 2 to pay');
      expect(find.byKey(const Key('outside-person-Raju')), findsOneWidget);
      expect(find.byKey(const Key('outside-person-Mani')), findsOneWidget);
      expect(find.byKey(const Key('outside-job-d')), findsNothing);

      await tester.tap(find.byKey(const Key('outside-pay-all-Raju')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('outside-all-fill')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('outside-all-method-UPI')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('outside-all-confirm')));
      await tester.tap(find.byKey(const Key('outside-all-confirm')));
      await tester.pumpAndSettle();
      for (final id in ['a', 'b']) {
        final o = store.byId(id)!;
        expect(o.outsideLabourOwed, 0, reason: id);
        expect(o.outsideLabourPayments.single.method, 'UPI', reason: id);
      }
      // Mani is untouched; the job's other money is untouched too.
      expect(store.byId('c')!.outsideLabourOwed, 150);
      expect(store.byId('a')!.payments, isEmpty);
      expect(store.byId('a')!.closed, isFalse);
      total('₹150', 'You owe for outside work · 1 to pay');

      // The search box narrows the people, never the total.
      await tester.enterText(find.byKey(const Key('outside-search')), 'raju');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('outside-person-Raju')), findsOneWidget);
      expect(find.byKey(const Key('outside-person-Mani')), findsNothing);
      total('₹150', 'You owe for outside work · 1 to pay');
      await tester.enterText(find.byKey(const Key('outside-search')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('outside-no-match')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('outside-search')), '');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('outside-person-Mani')), findsOneWidget);
    });

    // Owner, 2026-12-30 (R-145): Pay all had no Split.
    testWidgets('Pay all can be part cash, part UPI, the oldest job first; '
        'more than is owed is refused', (tester) async {
      final store = await pumpService(
        tester,
        const OutsideLabourScreen(),
        isAdmin: true,
        seed: [
          _o('new').copyWith(
            orderNumber: 'SO-20260304-002',
            receivedAt: DateTime(2026, 3, 4),
            outsideLabourCost: 200,
            outsideLabourBy: 'Raju',
          ),
          _o('old').copyWith(
            receivedAt: DateTime(2026, 3, 1),
            outsideLabourCost: 300,
            outsideLabourBy: 'Raju',
          ),
        ],
      );
      Future<void> press(String key) async {
        final at = find.byKey(Key(key));
        await reveal(tester, at);
        await tester.tap(at);
        await tester.pumpAndSettle();
      }

      List<(num, String)> paid(String id) => [
        for (final p in store.byId(id)!.outsideLabourPayments)
          (p.amount, p.method),
      ];
      await press('outside-pay-all-Raju');
      await press('outside-all-method-Split');
      await tester.enterText(
        find.byKey(const Key('outside-all-split-Cash')),
        '400',
      );
      await tester.enterText(
        find.byKey(const Key('outside-all-split-UPI')),
        '150',
      );
      await tester.pumpAndSettle();
      await press('outside-all-confirm');
      expect(paid('old'), isEmpty);
      // Without internet no job gets only half of its split.
      await tester.enterText(
        find.byKey(const Key('outside-all-split-UPI')),
        '100',
      );
      await tester.pumpAndSettle();
      ShopOnline.offline.value = true;
      addTearDown(() => ShopOnline.offline.value = false);
      await press('outside-all-confirm');
      ShopOnline.offline.value = false;
      expect(paid('old'), isEmpty);
      expect(paid('new'), isEmpty);
      expect(find.textContaining('needs internet'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await press('outside-pay-all-Raju');
      await press('outside-all-method-Split');
      await tester.enterText(
        find.byKey(const Key('outside-all-split-Cash')),
        '400',
      );
      await tester.enterText(
        find.byKey(const Key('outside-all-split-UPI')),
        '50',
      );
      await tester.pumpAndSettle();
      await press('outside-all-confirm');
      expect(paid('old'), [(300, 'Cash')]);
      expect(paid('new'), [(100, 'Cash'), (50, 'UPI')]);
      expect(store.byId('new')!.outsideLabourOwed, 50);
    });

    testWidgets('Edit and Usual prices open their own small forms', (
      tester,
    ) async {
      await pumpService(
        tester,
        const OutsideLabourScreen(),
        isAdmin: true,
        seed: [
          _o('a').copyWith(outsideLabourCost: 300, outsideLabourBy: 'Raju'),
        ],
      );
      expect(find.byKey(const Key('usual-price-add-Raju')), findsNothing);
      await tester.tap(find.byKey(const Key('outside-prices-Raju')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('usual-price-add-Raju')), findsOneWidget);
      await tester.tap(find.byKey(const Key('usual-prices-done')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('usual-price-add-Raju')), findsNothing);

      await tester.tap(find.byKey(const Key('outside-edit-Raju')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('contact-phone')), findsOneWidget);
    });

    testWidgets('nothing sent outside: says so', (tester) async {
      await pumpService(
        tester,
        const OutsideLabourScreen(),
        isAdmin: true,
        seed: [_o('a')],
      );
      expect(find.byKey(const Key('outside-none')), findsOneWidget);
      expect(find.text('Nothing owed for outside work'), findsOneWidget);
    });
  });

  // Bug review 23 Dec 2026, repair form and page.
  group('repair fixes, 23 Dec', () {
    Future<void> openHandOver(WidgetTester tester) async {
      if (find.byKey(const Key('mark-ready')).evaluate().isNotEmpty) {
        await reveal(tester, find.byKey(const Key('mark-ready')));
        await tester.tap(find.byKey(const Key('mark-ready')));
        await tester.pumpAndSettle();
      }
      await reveal(tester, find.byKey(const Key('hand-back')));
      await tester.tap(find.byKey(const Key('hand-back')));
      await tester.pumpAndSettle();
      expect(find.byType(HandOverPage), findsOneWidget);
    }

    Future<void> tickAll(WidgetTester tester) async {
      for (final e in checklistEntries(_checklist)) {
        final row = find.byKey(Key('handover-${e.key}'));
        await reveal(tester, row);
        await tester.ensureVisible(row);
        await reveal(tester, row);
        await tester.tap(row);
        await tester.pumpAndSettle();
      }
    }

    testWidgets('an Edit closed with Back opens again with its changes '
        '(item 15)', (tester) async {
      final drafts = InMemoryDraftStore();
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
        drafts: drafts,
      );
      await moreRow(tester, 'more-edit');
      final notes = find.byKey(const Key('service-complaintNotes'));
      await reveal(tester, notes);
      await tester.enterText(notes, 'Also the speaker');
      await tester.pumpAndSettle();
      // Back: "Leave this form?", and leaving keeps it as a draft.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('leave-confirm')));
      await tester.pumpAndSettle();
      expect(find.byType(ServiceIntakeForm), findsNothing);
      expect(store.byId('a')!.complaintNotes, isEmpty);

      await moreRow(tester, 'more-edit');
      expect(find.byKey(const Key('repair-edit-draft-banner')), findsOneWidget);
      await reveal(tester, notes);
      expect(
        tester.widget<TextField>(notes).controller!.text,
        'Also the speaker',
      );
      final save = find.byKey(const Key('service-save'));
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(store.byId('a')!.complaintNotes, 'Also the speaker');
      expect(await drafts.read(draftKey('service', id: 'a')), isNull);
    });

    testWidgets('an Edit only opened and closed brings nothing back', (
      tester,
    ) async {
      await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [_o('a')],
      );
      await moreRow(tester, 'more-edit');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ServiceIntakeForm), findsNothing);
      await moreRow(tester, 'more-edit');
      expect(find.byKey(const Key('repair-edit-draft-banner')), findsNothing);
    });

    testWidgets('an Edit that lowers the advance asks how it went back '
        '(item 19)', (tester) async {
      final job = _o('a').copyWith(
        advancePaid: 500,
        advanceMethod: 'Cash',
        payments: [
          Collection(amount: 500, method: 'Cash', at: DateTime(2026, 3, 1)),
        ],
      );
      final store = await pumpService(
        tester,
        Scaffold(body: ServiceIntakeForm(existing: job)),
        seed: [job],
      );
      final advance = find.byKey(const Key('service-advancePaid'));
      await reveal(tester, advance);
      expect(find.byKey(const Key('advance-back-how')), findsNothing);
      // None left: the question is still asked.
      await tester.enterText(advance, '');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('advance-back-how')), findsOneWidget);
      await tester.enterText(advance, '300');
      await tester.pumpAndSettle();
      final upi = find.byKey(const Key('advance-back-UPI'));
      await tester.ensureVisible(upi);
      await tester.pumpAndSettle();
      await tester.tap(upi);
      await tester.pumpAndSettle();
      final save = find.byKey(const Key('service-save'));
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final after = store.byId('a')!;
      expect(after.advancePaid, 300);
      expect(after.payments.last.amount, -200);
      expect(after.payments.last.method, 'UPI');
    });

    testWidgets('an Edit that only changes Cash to UPI moves the money '
        '(item 16)', (tester) async {
      final job = _o('a').copyWith(
        advancePaid: 500,
        advanceMethod: 'Cash',
        payments: [
          Collection(amount: 500, method: 'Cash', at: DateTime(2026, 3, 1)),
        ],
      );
      final store = await pumpService(
        tester,
        Scaffold(body: ServiceIntakeForm(existing: job)),
        seed: [job],
      );
      final upi = find.byKey(const Key('advance-UPI'));
      await reveal(tester, upi);
      await tester.ensureVisible(upi);
      await tester.pumpAndSettle();
      await tester.tap(upi);
      await tester.pumpAndSettle();
      final save = find.byKey(const Key('service-save'));
      await reveal(tester, save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final after = store.byId('a')!;
      expect(after.advancePaid, 500);
      expect(after.advanceMethod, 'UPI');
      num by(String m) =>
          advanceLedger(after)
              .where((p) => p.method == m)
              .fold<num>(0, (t, p) => t + p.amount);
      expect(by('Cash'), 0);
      expect(by('UPI'), 500);
    });

    testWidgets(
      'the picked lock tapped again takes the old code off (item 22)',
      (tester) async {
        final job = _o('a').copyWith(lockType: 'PIN', lockValue: '4417');
        final store = await pumpService(
          tester,
          Scaffold(body: ServiceIntakeForm(existing: job)),
          seed: [job],
        );
        final pin = find.byKey(const Key('option-lock-PIN'));
        await reveal(tester, pin);
        await tester.ensureVisible(pin);
        await tester.pumpAndSettle();
        await tester.tap(pin);
        await tester.pumpAndSettle();
        final save = find.byKey(const Key('service-save'));
        await reveal(tester, save);
        await tester.tap(save);
        await tester.pumpAndSettle();
        expect(store.byId('a')!.lockType, 'None');
        expect(store.byId('a')!.lockValue, isEmpty);
      },
    );

    testWidgets('the hand-over refuses an outside cost below what was paid, '
        'before anything is written (item 17)', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o('a', finalPrice: 1800).copyWith(
            outsideLabourCost: 400,
            outsideLabourBy: 'Raju',
            outsideLabourPayments: [
              Collection(amount: 300, method: 'Cash', at: DateTime(2026, 3, 3)),
            ],
          ),
        ],
        isAdmin: true,
      );
      await openHandOver(tester);
      // The checks, then Next to the costs.
      await tickAll(tester);
      await reveal(tester, find.byKey(const Key('handover-confirm')));
      await tester.tap(find.byKey(const Key('handover-confirm')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('handover-outside')));
      await tester.enterText(find.byKey(const Key('handover-outside')), '100');
      await reveal(tester, find.byKey(const Key('handover-raw-none')));
      await tester.tap(find.byKey(const Key('handover-raw-none')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('handover-confirm')));
      await tester.tap(find.byKey(const Key('handover-confirm')));
      await tester.pumpAndSettle();
      final o = store.byId('a')!;
      expect(o.closed, isFalse);
      expect(o.finalPrice, 1800);
      expect(o.outsideLabourCost, 400);
      expect(find.textContaining('Already paid'), findsOneWidget);
    });

    testWidgets('paying someone else does not move the job to them '
        '(item 20)', (tester) async {
      final store = await pumpService(
        tester,
        const ServiceDetailScreen(id: 'a'),
        seed: [
          _o('a').copyWith(outsideLabourCost: 400, outsideLabourBy: 'Raju'),
        ],
        isAdmin: true,
      );
      await lastSettings.addOption(OptionKind.outsideLabour, 'Raju');
      await lastSettings.addOption(OptionKind.outsideLabour, 'Kumar');
      await tester.pumpAndSettle();
      final pay = find.byKey(const Key('repair-pay-outside'));
      await reveal(tester, pay);
      await tester.ensureVisible(pay);
      await reveal(tester, pay);
      await tester.tap(pay);
      await tester.pumpAndSettle();
      final kumar = find.byKey(const Key('option-outside-person-Kumar'));
      await reveal(tester, kumar);
      await tester.tap(kumar);
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('outside-pay-save')));
      await tester.tap(find.byKey(const Key('outside-pay-save')));
      await tester.pumpAndSettle();
      final o = store.byId('a')!;
      expect(o.outsideLabourBy, 'Raju');
      expect(o.outsideLabourPayments, isEmpty);
      expect(find.textContaining('To pay someone else'), findsOneWidget);
    });
  });

  testWidgets('costs put right on the shop\'s own phone\'s job after Repair '
      'done reach the phone (R-115)', (tester) async {
    final job = _o('a', status: 'Completed', finalPrice: 0).copyWith(
      stockDeviceId: 'sh-1',
      rawMaterialCost: 50,
      outsideLabourCost: 300,
    );
    final store = await pumpService(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [job],
      isAdmin: true,
      stock: [
        SecondHandDevice(
          id: 'sh-1',
          brand: 'Redmi',
          model: 'Note 12',
          purchasePrice: 6000,
          askingPrice: 9000,
          repairs: [jobRepairCost(job)!],
        ),
      ],
    );
    await moreRow(tester, 'more-costs');
    final outside = find.byKey(const Key('costs-outside'));
    await reveal(tester, outside);
    await tester.enterText(outside, '500');
    await tester.pumpAndSettle();
    await reveal(tester, find.byKey(const Key('costs-save')));
    await tester.tap(find.byKey(const Key('costs-save')));
    await tester.pumpAndSettle();
    expect(store.byId('a')!.outsideLabourCost, 500);
    final phones = Provider.of<SecondHandRepository>(
      tester.element(find.byType(ServiceDetailScreen)),
      listen: false,
    );
    final phone = phones.byId('sh-1')!;
    expect(phone.repairs.single.amount, 550);
    expect(phone.repairs.single.job, 'a');
    // The asking price is the owner's to change.
    expect(phone.askingPrice, 9000);
  });
}

/// A label registry that cannot give a number (no internet and none kept on
/// the phone), or whose reprint count is refused.
class _RefusingLabels extends InMemoryLabelStore {
  _RefusingLabels(
    InMemoryServiceStore service, {
    this.refuseNumber = true,
    super.seed,
  }) : super(
         targets: {
           LabelTargetKind.service: LabelTargetBinding(
             snapshot: service.labelSnapshot,
             attach: (_, _) async => null,
           ),
         },
       );

  final bool refuseNumber;

  @override
  Future<LabelAssignment> assign(LabelTargetKind kind, String recordId) {
    if (refuseNumber) throw const NeedsInternet(kNeedsInternetLabel);
    return super.assign(kind, recordId);
  }

  @override
  Future<LabelEntry> markReprinted(int number) async =>
      throw NoSuchLabel(number);
}

/// A label registry whose number never comes (a phone with no working
/// internet and no numbers kept).
class _HangingLabels extends InMemoryLabelStore {
  _HangingLabels(InMemoryServiceStore service)
    : super(
        targets: {
          LabelTargetKind.service: LabelTargetBinding(
            snapshot: service.labelSnapshot,
            attach: (_, _) async => null,
          ),
        },
      );

  @override
  Future<LabelAssignment> assign(LabelTargetKind kind, String recordId) =>
      Completer<LabelAssignment>().future;
}
