// The laptop check on a repair (owner's boards, 2026-12-17): the code comes up
// by itself, nobody waits for it, and it fills only empty boxes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/checkup_watch.dart';
import 'package:fm_shop/domain/service/repair_draft.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/ui/screens/service/service_detail_screen.dart';
import 'package:fm_shop/ui/screens/service/service_form_sheet.dart';

import '../checkup_server.dart';
import '../customer_pick.dart';
import 'repair_drafts_test.dart' show keep, list;
import 'repair_intake_test.dart' show deadJob, drafts, k, show, tap, type;

late CheckupServer server;

/// Time passes on the phone, and the server is asked again.
Future<void> later(
  WidgetTester tester, [
  Duration by = CheckupWatch.every,
]) async {
  server.time = server.time.add(by);
  await tester.pump(CheckupWatch.every);
  await tester.pumpAndSettle();
}

Future<void> begin(
  WidgetTester tester, {
  bool customer = true,
  String phone = '9123456780',
  String name = 'Priya S',
}) async {
  await tap(tester, 'plus');
  if (customer) {
    await addCustomer(tester, 'service', phone: phone, name: name);
  }
  await tap(tester, 'intake-works');
}

String box(WidgetTester tester, String field) =>
    tester.widget<TextField>(k('service-$field')).controller!.text;

void main() {
  setUp(() => server = CheckupServer());

  Future<List<ServiceOrder> Function()> open(WidgetTester tester) async {
    final store = await show(tester, list, laptop: server.watch);
    return () => store.orders;
  }

  testWidgets('Works brings the code; Carry on goes to the issues; the phone '
      'fills its own boxes; the job keeps them', (tester) async {
    final orders = await open(tester);
    await begin(tester);
    expect(find.text('482 913'), findsOneWidget);
    expect(find.text('Code ends in 15:00'), findsOneWidget);
    expect(server.sent.single, {
      'shopId': 'local-shop',
      'purpose': 'repair',
      'label': 'Repair - Priya S',
    });

    await tap(tester, 'laptop-carry-on');
    expect(k('repair-step-title-1'), findsOneWidget);
    expect(find.text('Code 482 913'), findsOneWidget);
    server.stage = 'claimed';
    await later(tester);
    expect(find.text('Laptop is checking…'), findsOneWidget);

    // The first step while it runs: one line for who, and no empty boxes.
    await tap(tester, 'step-0');
    expect(k('intake-who'), findsOneWidget);
    expect(k('service-brand'), findsNothing);
    expect(k('service-condition'), findsNothing);

    await tap(tester, 'step-1');
    await tap(tester, 'option-complaint-Not charging');
    server.stage = 'submitted';
    await later(tester);
    expect(find.text('Phone read'), findsOneWidget);
    expect(find.text('6 boxes filled in'), findsOneWidget);
    await tap(tester, 'laptop-see');
    expect(box(tester, 'brand'), 'Samsung');
    expect(box(tester, 'model'), 'Galaxy A16 5G');
    expect(box(tester, 'storage'), '128GB');
    expect(find.text('Measured'), findsNWidgets(6));
    // The customer's own account on it is no warning on a repair.
    expect(find.textContaining('Do not buy'), findsNothing);

    // Changed by hand: not measured any more, and the reading is offered.
    await type(tester, 'service-model', 'Galaxy A16');
    expect(box(tester, 'model'), 'Galaxy A16');
    expect(find.text('Measured'), findsNWidgets(5));
    expect(find.text('The laptop read Galaxy A16 5G'), findsOneWidget);
    await tester.tap(find.text('Use'));
    await tester.pumpAndSettle();
    expect(find.text('Measured'), findsNWidgets(6));

    await tap(tester, 'step-2');
    await type(tester, 'service-estimatedPrice', '1500');
    await tap(tester, 'service-save');
    final o = orders().single;
    expect(
      (o.model, o.imei, o.ram, o.storage, o.serial, o.checkupId),
      ('Galaxy A16 5G', '356789104321987', '4GB', '128GB', 'R5CX12ABCDE', 's1'),
    );
    final again = ServiceOrder.fromMap('x', o.toMap());
    expect(
      (again.ram, again.serial, again.checkupId),
      ('4GB', 'R5CX12ABCDE', 's1'),
    );
    // Nothing is asked once it is saved.
    final asked = server.asked;
    await later(tester);
    expect(server.asked, asked);
  });

  testWidgets('Skip opens the boxes to type, and stops asking', (tester) async {
    await open(tester);
    await begin(tester);
    await tap(tester, 'laptop-skip');
    expect(find.text('Phone not read'), findsOneWidget);
    expect(k('service-brand'), findsOneWidget);
    expect(k('service-ram'), findsNothing);
    await later(tester);
    expect(server.asked, 0);
    await tap(tester, 'laptop-again');
    expect(server.started, 2);
    expect(find.text('482 913'), findsOneWidget);
  });

  testWidgets('no customer yet: Carry on stays; typing the number does not '
      'shut its box', (tester) async {
    await open(tester);
    await begin(tester, customer: false);
    await tap(tester, 'laptop-carry-on');
    expect(k('repair-step-title-0'), findsOneWidget);
    expect(k('intake-who'), findsNothing);
    await addCustomer(tester, 'service');
    expect(k('service-customer-card'), findsOneWidget);
    await tap(tester, 'step-1');
    await tap(tester, 'step-0');
    expect(k('intake-who'), findsOneWidget);
    await tap(tester, 'intake-who-change');
    expect(k('service-customer-card'), findsOneWidget);
    expect(k('intake-picked-works'), findsOneWidget);
  });

  testWidgets('changed to Dead: the check stops and its strip goes', (
    tester,
  ) async {
    await open(tester);
    await begin(tester);
    Navigator.of(tester.element(k('laptop-code'))).pop();
    await tester.pumpAndSettle();
    await tap(tester, 'intake-who-change');
    await tap(tester, 'intake-change');
    await tap(tester, 'intake-dead');
    expect(k('laptop-strip-code'), findsNothing);
    await later(tester);
    expect(server.asked, 0);
  });

  testWidgets('an expired code and no internet both leave the boxes open', (
    tester,
  ) async {
    await open(tester);
    await begin(tester);
    await tap(tester, 'laptop-carry-on');
    await later(tester, const Duration(minutes: 15));
    expect(find.text('Code expired'), findsOneWidget);
    await tap(tester, 'step-0');
    expect(k('service-brand'), findsOneWidget);

    server.offline = true;
    await tap(tester, 'laptop-again');
    expect(
      find.text('No answer. Check the internet and try again.'),
      findsOneWidget,
    );
    await tap(tester, 'laptop-skip');
    expect(k('service-brand'), findsOneWidget);
  });

  testWidgets('a server that does not know repairs yet: plain words, and the '
      'form still works', (tester) async {
    server.refuses = 'INVALID_ARGUMENT';
    await open(tester);
    await begin(tester);
    expect(find.text('for a developer'), findsNothing);
    expect(
      find.text('The laptop check did not work. Try again, or skip it.'),
      findsOneWidget,
    );
    await tap(tester, 'laptop-skip');
    expect(k('service-brand'), findsOneWidget);
  });

  testWidgets('Save before the phone is read asks; typing it in goes on', (
    tester,
  ) async {
    final orders = await open(tester);
    await begin(tester);
    await tap(tester, 'laptop-carry-on');
    await tap(tester, 'option-complaint-Not charging');
    await tap(tester, 'step-2');
    await tap(tester, 'service-save');
    // The price is missing too: that is asked for first.
    expect(k('still-keep'), findsNothing);
    await type(tester, 'service-estimatedPrice', '1500');
    await tap(tester, 'service-save');
    expect(find.text('The laptop is still checking'), findsOneWidget);
    await tap(tester, 'still-wait');
    expect(k('repair-step-title-2'), findsOneWidget);
    await tap(tester, 'service-save');
    await tap(tester, 'still-type');
    await type(tester, 'service-brand', 'Vivo');
    await type(tester, 'service-model', 'Y21');
    // No IMEI typed: ticked as not readable (owner, 2026-12-24).
    await tap(tester, 'imei-unreadable');
    await tap(tester, 'step-2');
    await tap(tester, 'service-save');
    expect(orders().single.model, 'Y21');
    expect(orders().single.checkupId, '');
  });

  testWidgets('kept as a draft while it checks: the message comes up over '
      'other work, and Open fills the form', (tester) async {
    await open(tester);
    await begin(tester);
    await tap(tester, 'laptop-carry-on');
    server.stage = 'claimed';
    await later(tester);
    await tap(tester, 'laptop-keep');
    expect(find.byType(ServiceIntakeForm), findsNothing);
    await tap(tester, 'repair-drafts');
    expect(find.text('Laptop checking'), findsOneWidget);
    expect(find.text('Phone not read yet'), findsOneWidget);
    await tap(tester, 'repair-drafts-back');

    server.stage = 'submitted';
    await later(tester);
    expect(find.text('Priya S’s phone is read'), findsOneWidget);
    expect(find.text('Samsung Galaxy A16 5G'), findsOneWidget);
    await tap(tester, 'phone-read-open');
    expect(k('phone-read-notice'), findsNothing);
    await tap(tester, 'laptop-see');
    expect(box(tester, 'model'), 'Galaxy A16 5G');
    await keep(tester);
    await tap(tester, 'repair-drafts');
    expect(find.text('Phone read'), findsOneWidget);
  });

  testWidgets('two at once: each phone\'s reading goes to its own form', (
    tester,
  ) async {
    await open(tester);
    await begin(tester);
    await tap(tester, 'laptop-skip');
    await type(tester, 'service-brand', 'Vivo');
    await keep(tester);
    await begin(tester, phone: '9000000001', name: 'Ravi K');
    server.stage = 'submitted';
    await later(tester);
    // The sheet closes by itself when the phone is read.
    expect(k('laptop-code'), findsNothing);
    expect(box(tester, 'brand'), 'Samsung');
    await keep(tester);
    final left = await drafts.list(kRepairDraftPrefix);
    expect(
      {for (final d in left) d.values['customerName']: d.values['brand']},
      {'Ravi K': 'Samsung', 'Priya S': 'Vivo'},
    );
  });

  testWidgets('the app was closed meanwhile: the draft picks its check up', (
    tester,
  ) async {
    server.stage = 'submitted';
    await open(tester);
    await drafts.write('$kRepairDraftPrefix-1', {
      'condition': 'works',
      'customerName': 'Ravi K',
      'customerPhone': '9000000001',
      'laptop': 'waiting',
      'laptopFills': true,
      'checkupId': 's9',
    });
    repairDraftsTick.value++;
    await tester.pumpAndSettle();
    await tap(tester, 'repair-drafts');
    expect(find.text('Phone read'), findsOneWidget);
    expect(find.text('Samsung Galaxy A16 5G'), findsWidgets);
    await tap(tester, 'repair-draft-0');
    expect(box(tester, 'brand'), 'Samsung');
  });

  testWidgets('before Ready: the laptop fills model and IMEI on the job', (
    tester,
  ) async {
    final store = await show(
      tester,
      const ServiceDetailScreen(id: 'a'),
      seed: [deadJob()],
      laptop: server.watch,
    );
    await tap(tester, 'mark-ready');
    await tap(tester, 'ready-laptop');
    expect(server.sent.single['label'], 'Repair SO-1043');
    expect(k('laptop-skip'), findsNothing);
    // Closed and opened again: the same check, not a second one.
    await tap(tester, 'laptop-close');
    expect(store.byId('a')!.status, 'In Progress');
    await tap(tester, 'ready-laptop');
    expect(server.started, 1);
    server.stage = 'submitted';
    await later(tester);
    expect(
      tester.widget<TextField>(k('fill-model')).controller!.text,
      'Galaxy A16 5G',
    );
    await tap(tester, 'option-fill-lock-None');
    await tap(tester, 'fill-save');
    // What is charged is asked at Ready (owner, 2026-12-24).
    await type(tester, 'charge-amount', '1500');
    await tap(tester, 'charge-set');
    final o = store.byId('a')!;
    expect(
      (o.status, o.imei, o.storage, o.checkupId),
      ('Ready', '356789104321987', '128GB', 's1'),
    );
  });

  for (final lang in ['hi', 'ta']) {
    testWidgets('nothing runs past the edge on a narrow phone ($lang)', (
      tester,
    ) async {
      await show(
        tester,
        list,
        laptop: server.watch,
        lang: lang,
        size: const Size(360, 1400),
      );
      await begin(tester);
      await tap(tester, 'laptop-carry-on');
      server.stage = 'claimed';
      await later(tester);
      await tap(tester, 'step-2');
      await tap(tester, 'step-1');
      server.stage = 'submitted';
      await later(tester);
      await tap(tester, 'laptop-see');
      expect(k('service-serial'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
