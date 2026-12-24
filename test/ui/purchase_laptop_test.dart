// Buying a phone, part 1 (owner's boards, 2026-12-17): does it work, the
// laptop check while the form goes on, several drafts, and a locked phone.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/checkup_watch.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/inventory/purchase_draft.dart';
import 'package:fm_shop/ui/screens/second_hand/second_hand_form_sheet.dart';
import 'package:fm_shop/ui/screens/second_hand/second_hand_list_screen.dart';
import 'package:fm_shop/ui/shell/phone_read_notice.dart';
import 'package:fm_shop/ui/widgets/signature_pad.dart';

import '../checkup_server.dart';
import 'purchase_form_test.dart'
    show fill, payInFull, pickSeller, pumpForm, sign, step, tapKey, tapText;

late CheckupServer server;

final list = Builder(
  builder: (page) => PhoneReadNotice(
    page: () => page,
    child: Scaffold(
      body: const SecondHandListScreen(),
      floatingActionButton: Builder(
        builder: (context) => IconButton(
          key: const Key('plus'),
          onPressed: () => openPurchaseSheet(context),
          icon: const Icon(Icons.add),
        ),
      ),
    ),
  ),
);

Finder k(String key) => find.byKey(Key(key));

Future<void> tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(k(key));
  await tester.tap(k(key));
  await tester.pumpAndSettle();
}

Future<void> later(
  WidgetTester tester, [
  Duration by = CheckupWatch.every,
]) async {
  server.time = server.time.add(by);
  await tester.pump(CheckupWatch.every);
  await tester.pumpAndSettle();
}

String box(WidgetTester tester, String field) =>
    tester.widget<TextField>(k('purchase-$field')).controller!.text;

List<Object?> findings({String google = 'pass', String brand = 'pass'}) => [
  for (final f in CheckupServer().findings)
    if ((f! as Map)['key'] != 'google_account') f,
  {
    'key': 'google_account',
    'status': google,
    'value': 'r***@gmail.com',
    'blocking': true,
  },
  {
    'key': 'vendor_account',
    'status': brand,
    'value': 'Samsung account: r***@gmail.com',
    'blocking': true,
  },
];

void main() {
  setUp(() {
    server = CheckupServer()..findings = findings();
    SignatureField.debugSigner = (_) async => 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';
  });
  tearDown(() => SignatureField.debugSigner = null);

  testWidgets('Works brings the code; the form goes on; no empty boxes while '
      'it runs; no locks; the boxes fill', (tester) async {
    final store = await pumpForm(tester, laptop: server.watch);
    expect(k('imei-top-card'), findsNothing);
    await pickSeller(tester, 'rames', 'c-ramesh');
    await tap(tester, 'intake-works');
    expect(find.text('482 913'), findsOneWidget);
    expect(server.sent.single, {
      'shopId': 'local-shop',
      'purpose': 'buy',
      'label': 'Buy - Ramesh Kumar',
    });
    await tap(tester, 'laptop-carry-on');
    server.stage = 'claimed';
    await later(tester);
    expect(find.text('Laptop is checking…'), findsOneWidget);
    expect(k('laptop-keep'), findsOneWidget);

    // Next does not ask for what the laptop brings.
    await tap(tester, 'wizard-next');
    expect(k('purchase-laptop-fills'), findsOneWidget);
    expect(k('purchase-brand'), findsNothing);
    expect(k('purchase-imei'), findsNothing);
    expect(k('imei-top-card'), findsNothing);
    expect(k('purchase-colour'), findsOneWidget);
    await tap(tester, 'wizard-next');
    expect(k('purchase-grade'), findsOneWidget);

    server.stage = 'submitted';
    await later(tester);
    expect(k('locked-sheet'), findsNothing);
    expect(find.text('No locks'), findsOneWidget);
    expect(find.text('6 boxes filled in'), findsOneWidget);
    await tap(tester, 'laptop-see');
    // Board BuyThree-2: one card of what was read, only the colour to pick.
    expect(k('purchase-phone-card'), findsOneWidget);
    expect(find.text('Samsung Galaxy A16 5G'), findsOneWidget);
    expect(find.text('356789104321987'), findsOneWidget);
    expect(k('purchase-imei'), findsNothing);
    expect(k('purchase-colour'), findsOneWidget);
    await tap(tester, 'purchase-phone-edit');
    expect(k('purchase-phone-card'), findsNothing);
    expect(box(tester, 'model'), 'Galaxy A16 5G');
    expect(box(tester, 'rom'), '128GB');
    expect(box(tester, 'imei'), '356789104321987');
    expect(find.text('Measured'), findsNWidgets(6));

    await fill(tester, 'purchasePrice', '6000');
    await payInFull(tester);
    await fill(tester, 'askingPrice', '9000');
    await tapKey(tester, 'photo-front');
    await sign(tester);
    // The stand-in's IMEI has a wrong check digit, which buying refuses.
    await fill(tester, 'imei', '490154203237518');
    await tapText(tester, 'Save');
    final d = store.devices.single;
    expect((d.cameIn, d.checkupId, d.serial), ('works', 's1', 'R5CX12ABCDE'));
  });

  testWidgets('locked: the sheet, then a red card on every step, until a new '
      'check finds none; it never stops the purchase', (tester) async {
    server.findings = findings(google: 'fail', brand: 'fail');
    await pumpForm(tester, laptop: server.watch);
    await tap(tester, 'intake-works');
    server.stage = 'submitted';
    await later(tester);
    // The code goes by itself, and the warning comes up.
    expect(k('laptop-code'), findsNothing);
    expect(k('locked-sheet'), findsOneWidget);
    expect(find.text('r***@gmail.com'), findsOneWidget);
    expect(find.text('Samsung account'), findsOneWidget);
    expect(find.text('Signed in'), findsNWidgets(2));
    await tap(tester, 'locked-carry-on');
    for (var i = 0; i < 6; i++) {
      await step(tester, i);
      expect(k('locked-card'), findsOneWidget, reason: 'step $i');
    }
    expect(
      find.text(
        'Google account and Samsung account are signed in. Ask the seller to '
        'remove them.',
      ),
      findsOneWidget,
    );
    expect(find.text('No locks'), findsNothing);

    await tap(tester, 'locked-see');
    expect(k('locked-sheet'), findsOneWidget);
    server
      ..stage = 'open'
      ..findings = findings(brand: 'unknown');
    await tap(tester, 'locked-again');
    expect(server.started, 2);
    expect(find.text('482 913'), findsOneWidget);
    server.stage = 'submitted';
    await later(tester);
    // Google is gone; the other could not be read, so it stays.
    expect(find.text('Samsung account'), findsOneWidget);
    expect(find.text('Google account'), findsNothing);
    await tap(tester, 'locked-carry-on');

    server
      ..stage = 'open'
      ..findings = findings();
    await tap(tester, 'locked-card-again');
    server.stage = 'submitted';
    await later(tester);
    expect(k('locked-sheet'), findsNothing);
    expect(k('locked-card'), findsNothing);
    expect(find.text('No locks'), findsOneWidget);
  });

  testWidgets('a lock nobody could read is never called "No locks"', (
    tester,
  ) async {
    server.findings = findings(google: 'unknown');
    await pumpForm(tester, laptop: server.watch);
    await tap(tester, 'intake-works');
    server.stage = 'submitted';
    await later(tester);
    expect(find.text('No locks'), findsNothing);
    expect(find.text('Locks not read'), findsOneWidget);
  });

  testWidgets('Don\'t buy this phone asks, then throws the draft away', (
    tester,
  ) async {
    server.findings = findings(google: 'fail');
    final drafts = InMemoryDraftStore();
    await pumpForm(tester, laptop: server.watch, drafts: drafts, home: list);
    await tap(tester, 'plus');
    await tap(tester, 'intake-works');
    server.stage = 'submitted';
    await later(tester);
    await tap(tester, 'locked-dont-buy');
    expect(find.text('Throw away this draft?'), findsOneWidget);
    await tap(tester, 'discard-confirm');
    expect(find.byType(PurchaseForm), findsNothing);
    expect(await drafts.list(kPurchaseDraftPrefix), isEmpty);
    expect(k('buy-drafts'), findsNothing);
  });

  testWidgets('dead: no scan, no IMEI, Not sure; it saves', (tester) async {
    final store = await pumpForm(tester, laptop: server.watch);
    await pickSeller(tester, 'rames', 'c-ramesh');
    await tap(tester, 'intake-dead');
    expect(server.started, 0);
    await tap(tester, 'wizard-next');
    expect(k('imei-top-card'), findsNothing);
    for (final f in ['imei', 'imei2', 'serial']) {
      expect(k('purchase-$f'), findsNothing);
    }
    await fill(tester, 'brand', 'Vivo');
    for (final f in ['model', 'ram', 'rom']) {
      await tap(tester, '$f-not-sure');
    }
    await fill(tester, 'purchasePrice', '900');
    await payInFull(tester);
    await fill(tester, 'askingPrice', '1500');
    await tapKey(tester, 'photo-front');
    await sign(tester);
    await tapText(tester, 'Save');
    final d = store.devices.single;
    expect((d.brand, d.model, d.imei, d.cameIn), ('Vivo', '', '', 'dead'));
    expect(d.notSure, unorderedEquals(['model', 'ram', 'rom']));
  });

  testWidgets('changed to Dead while it runs: the check stops', (tester) async {
    await pumpForm(tester, laptop: server.watch);
    await tap(tester, 'intake-works');
    await tap(tester, 'laptop-carry-on');
    await tap(tester, 'intake-change');
    await tap(tester, 'intake-noDisplay');
    expect(k('laptop-strip-code'), findsNothing);
    await later(tester);
    expect(server.asked, 0);
  });

  testWidgets('Save before the phone is read asks; typing it in goes on', (
    tester,
  ) async {
    final store = await pumpForm(tester, laptop: server.watch);
    await pickSeller(tester, 'rames', 'c-ramesh');
    await tap(tester, 'intake-works');
    await tap(tester, 'laptop-carry-on');
    await fill(tester, 'purchasePrice', '6000');
    await payInFull(tester);
    await fill(tester, 'askingPrice', '9000');
    await tapKey(tester, 'photo-front');
    await sign(tester);
    await tapText(tester, 'Save');
    expect(store.devices, isEmpty);
    expect(find.textContaining('purchase cannot be saved'), findsOneWidget);
    await tap(tester, 'still-type');
    expect(k('purchase-brand'), findsOneWidget);
    expect(find.text('Phone not read'), findsOneWidget);
  });

  testWidgets('no laptop check here: the question alone, the form as before', (
    tester,
  ) async {
    await pumpForm(tester);
    await tap(tester, 'intake-works');
    expect(k('laptop-code'), findsNothing);
    await step(tester, 1);
    expect(k('purchase-brand'), findsOneWidget);
    expect(k('imei-top-card'), findsOneWidget);
  });

  testWidgets('several drafts: the line, the page, and the message when a '
      'kept one is read and locked', (tester) async {
    server.findings = findings(google: 'fail');
    final drafts = InMemoryDraftStore();
    await pumpForm(tester, laptop: server.watch, drafts: drafts, home: list);
    expect(k('buy-drafts'), findsNothing);
    // Only looked at: nothing kept.
    await tap(tester, 'plus');
    await tap(tester, 'form-close');
    expect(k('leave-confirm'), findsNothing);

    await tap(tester, 'plus');
    await tap(tester, 'intake-dead');
    await fill(tester, 'brand', 'Vivo');
    await tap(tester, 'form-close');
    expect(find.text('Leave this form?'), findsOneWidget);
    await tap(tester, 'leave-confirm');
    expect(find.text('Kept as a draft. Find it on Mobiles.'), findsOneWidget);
    expect(find.text('1 draft'), findsOneWidget);

    await tap(tester, 'plus');
    expect(k('intake-works'), findsOneWidget);
    await pickSeller(tester, 'rames', 'c-ramesh');
    await tap(tester, 'intake-works');
    await tap(tester, 'laptop-carry-on');
    server.stage = 'claimed';
    await later(tester);
    await tap(tester, 'laptop-keep');
    expect(find.text('2 drafts'), findsOneWidget);

    server.stage = 'submitted';
    await later(tester);
    expect(find.textContaining('Ramesh Kumar’s phone is read'), findsOneWidget);
    expect(
      find.text('Samsung Galaxy A16 5G · Locked. Do not pay yet'),
      findsOneWidget,
    );
    await tap(tester, 'phone-read-open');
    expect(k('locked-sheet'), findsOneWidget);
    await tap(tester, 'locked-carry-on');
    await step(tester, 1);
    await tap(tester, 'purchase-phone-edit');
    expect(box(tester, 'brand'), 'Samsung');
    await tap(tester, 'form-close');
    // Closes at once when the draft was not changed; kept either way.
    if (k('leave-confirm').evaluate().isNotEmpty) {
      await tap(tester, 'leave-confirm');
    }
    await tap(tester, 'buy-drafts');
    // Both still there, each its own; the lock is remembered.
    expect(k('buy-draft-1'), findsOneWidget);
    expect(find.text('Locked'), findsOneWidget);
    final left = await drafts.list(kPurchaseDraftPrefix);
    expect({for (final d in left) d.values['brand']}, {'Samsung', 'Vivo'});

    // Thrown away from the page, after asking; the other one stays.
    await tap(tester, 'buy-draft-throw-0');
    await tap(tester, 'confirm-no');
    expect(await drafts.list(kPurchaseDraftPrefix), hasLength(2));
    await tap(tester, 'buy-draft-throw-0');
    await tap(tester, 'discard-confirm');
    expect(await drafts.list(kPurchaseDraftPrefix), hasLength(1));
    expect(k('buy-draft-0'), findsOneWidget);
    expect(k('buy-draft-1'), findsNothing);
  });

  for (final lang in ['en', 'ta', 'hi']) {
    testWidgets('nothing runs past the edge on a narrow phone ($lang)', (
      tester,
    ) async {
      server.findings = findings(google: 'fail', brand: 'fail');
      await pumpForm(tester, laptop: server.watch, locale: Locale(lang));
      tester.view.physicalSize = const Size(320, 3000);
      await tester.pumpAndSettle();
      await tap(tester, 'intake-works');
      await tap(tester, 'laptop-carry-on');
      for (var i = 0; i < 6; i++) {
        await step(tester, i);
      }
      server.stage = 'submitted';
      await later(tester);
      await tap(tester, 'locked-carry-on');
      for (var i = 0; i < 6; i++) {
        await step(tester, i);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
