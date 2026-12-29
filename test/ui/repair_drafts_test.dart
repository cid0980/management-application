// Several unfinished repairs at once, behind one line on Repairs (owner's
// pick 2B, 2026-12-17).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/service/intake_condition.dart';
import 'package:fm_shop/domain/service/repair_draft.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/ui/screens/service/service_form_sheet.dart';
import 'package:fm_shop/ui/screens/service/service_list_screen.dart';

import '../customer_pick.dart';
import 'repair_intake_test.dart' show deadJob, drafts, k, show, tap, type;

final list = Scaffold(
  body: const ServiceListScreen(),
  floatingActionButton: Builder(
    builder: (context) => IconButton(
      key: const Key('plus'),
      onPressed: () => openServiceSheet(context),
      icon: const Icon(Icons.add),
    ),
  ),
);

Future<void> keep(WidgetTester tester) async {
  await tap(tester, 'form-close');
  // A draft opened and not changed closes at once, still kept.
  if (k('leave-confirm').evaluate().isNotEmpty) {
    await tap(tester, 'leave-confirm');
  }
}

Future<void> start(
  WidgetTester tester,
  String phone, {
  String brand = 'Samsung',
}) async {
  await tap(tester, 'plus');
  await addCustomer(tester, 'service', phone: phone);
  await tap(tester, 'intake-dead');
  await type(tester, 'service-brand', brand);
  await tap(tester, 'model-not-sure');
}

void main() {
  testWidgets('two kept at once; + starts an empty one; each finishes as '
      'itself', (tester) async {
    final store = await show(tester, list);
    expect(k('repair-drafts'), findsNothing);
    await start(tester, '9876543210');
    await keep(tester);
    expect(find.byType(ServiceIntakeForm), findsNothing);
    expect(find.text('Kept as a draft. Find it on Repairs.'), findsOneWidget);
    expect(find.text('1 draft'), findsOneWidget);

    await tap(tester, 'plus');
    // Nothing of the first one is in it.
    expect(k('intake-works'), findsOneWidget);
    expect(k('service-customer-card'), findsNothing);
    await tap(tester, 'form-close');
    // Only looked at: nothing asked, nothing kept.
    expect(k('leave-confirm'), findsNothing);
    expect(find.text('1 draft'), findsOneWidget);

    await start(tester, '9000000001', brand: 'Vivo');
    await keep(tester);
    expect(find.text('2 drafts'), findsOneWidget);

    await tap(tester, 'repair-drafts');
    expect(find.text('Only on this phone'), findsOneWidget);
    expect(find.textContaining('Vivo'), findsOneWidget);
    expect(find.textContaining('Samsung'), findsOneWidget);
    // The newest is first; the Samsung under it.
    await tap(tester, 'repair-draft-1');
    expect(k('intake-picked-dead'), findsOneWidget);
    await tap(tester, 'step-2');
    await type(tester, 'service-estimatedPrice', '1500');
    await tap(tester, 'service-save');
    final o = store.orders.single;
    expect((o.brand, o.customerPhone), ('Samsung', '9876543210'));
    // The other still waits, untouched.
    final left = await drafts.list(kRepairDraftPrefix);
    expect(left.single.values['brand'], 'Vivo');
    expect(k('repair-drafts-page'), findsOneWidget);
    expect(k('repair-draft-0'), findsOneWidget);
    expect(k('repair-draft-1'), findsNothing);
  });

  testWidgets('finishing the last one goes back to Repairs, with no line', (
    tester,
  ) async {
    await show(tester, list);
    await start(tester, '9876543210');
    await keep(tester);
    await tap(tester, 'repair-drafts');
    await tap(tester, 'repair-draft-0');
    await tap(tester, 'step-2');
    await type(tester, 'service-estimatedPrice', '1500');
    await tap(tester, 'service-save');
    expect(k('repair-drafts-page'), findsNothing);
    expect(k('repair-drafts'), findsNothing);
    expect(await drafts.list(kRepairDraftPrefix), isEmpty);
  });

  testWidgets('pulled down, not closed: kept too', (tester) async {
    await show(tester, list);
    await start(tester, '9876543210');
    Navigator.of(tester.element(find.byType(ServiceIntakeForm))).pop();
    await tester.pumpAndSettle();
    expect(find.text('1 draft'), findsOneWidget);
  });

  testWidgets('the X and Back ask the same one question, and leaving keeps '
      'the draft', (tester) async {
    await show(tester, list);
    await start(tester, '9876543210');
    for (final close in [
      () => tap(tester, 'form-close'),
      () async {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      },
    ]) {
      await close();
      expect(find.text('Leave this form?'), findsOneWidget);
      expect(find.text('Finish this repair later?'), findsNothing);
      await tap(tester, 'confirm-no');
      expect(find.byType(ServiceIntakeForm), findsOneWidget);
    }
    await tap(tester, 'form-close');
    await tap(tester, 'leave-confirm');
    expect(find.byType(ServiceIntakeForm), findsNothing);
    expect(find.text('1 draft'), findsOneWidget);

    // Opened and only looked at: closes at once, and is not lost.
    await tap(tester, 'repair-drafts');
    await tap(tester, 'repair-draft-0');
    await tap(tester, 'form-close');
    expect(find.byType(ServiceIntakeForm), findsNothing);
    final left = await drafts.list(kRepairDraftPrefix);
    expect(left.single.values['brand'], 'Samsung');

    // Throw away, on the page itself: asked first, and then it is gone.
    await tap(tester, 'repair-draft-throw-0');
    await tap(tester, 'confirm-no');
    expect(k('repair-draft-0'), findsOneWidget);
    await tap(tester, 'repair-draft-throw-0');
    await tap(tester, 'discard-confirm');
    expect(k('repair-draft-0'), findsNothing);
    expect(await drafts.list(kRepairDraftPrefix), isEmpty);
  });

  testWidgets('it comes back on its step, with the day it came in and the '
      'promise', (tester) async {
    await show(tester, list);
    await drafts.write(newRepairDraftKey(DateTime(2026, 3, 1)), {
      'customerPhone': '9876543210',
      'customerName': 'Priya S',
      'condition': kIntakeDead,
      'brand': 'Samsung',
      'modelNotSure': true,
      'complaints': ['Dead / no power'],
      'photos': ['fs://shops/s/photos/202603/1.jpg'],
      'estimatedPrice': '1500',
      'receivedAt': '2026-03-01T10:30:00.000',
      'expectedAt': '2026-03-05T18:00:00.000',
      'step': 2,
    });
    repairDraftsTick.value++;
    await tester.pumpAndSettle();
    expect(find.text('Priya S'), findsOneWidget);
    await tap(tester, 'repair-drafts');
    expect(
      find.text('Everything is filled. Open it and save.'),
      findsOneWidget,
    );
    await tap(tester, 'repair-draft-0');
    expect(k('repair-step-title-2'), findsOneWidget);
    expect(find.text('01/03/2026, 10:30\u00A0AM'), findsOneWidget);
    await keep(tester);
    final d = (await drafts.list(kRepairDraftPrefix)).single;
    expect(d.values['expectedAt'], '2026-03-05T18:00:00.000');
  });

  testWidgets('a second phone of a visit stays in that visit', (tester) async {
    final first = deadJob().copyWith(visitId: 'v1');
    final store = await show(
      tester,
      Scaffold(
        body: const ServiceListScreen(),
        floatingActionButton: Builder(
          builder: (context) => IconButton(
            key: const Key('plus'),
            onPressed: () => openServiceSheet(context, sameVisitAs: first),
            icon: const Icon(Icons.add),
          ),
        ),
      ),
      seed: [first],
    );
    await tap(tester, 'plus');
    await tap(tester, 'intake-dead');
    await type(tester, 'service-brand', 'Vivo');
    await tap(tester, 'model-not-sure');
    await keep(tester);
    await tap(tester, 'repair-drafts');
    await tap(tester, 'repair-draft-0');
    await tap(tester, 'step-2');
    await type(tester, 'service-estimatedPrice', '900');
    await tap(tester, 'service-save');
    final ServiceOrder second = store.orders.firstWhere((o) => o.id != 'a');
    expect((second.brand, second.visitId), ('Vivo', 'v1'));
  });

  testWidgets('started again from the same enquiry: its own draft opens', (
    tester,
  ) async {
    await show(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => IconButton(
            key: const Key('plus'),
            onPressed: () => openServiceSheet(context, enquiryId: 'e1'),
            icon: const Icon(Icons.add),
          ),
        ),
      ),
    );
    await start(tester, '9876543210');
    await keep(tester);
    await tap(tester, 'plus');
    expect(k('intake-picked-dead'), findsOneWidget);
    await keep(tester);
    final d = (await drafts.list(kRepairDraftPrefix)).single;
    expect(d.values['enquiryId'], 'e1');
  });

  for (final lang in ['en', 'ta', 'hi']) {
    testWidgets('$lang at 320: the line, the page and the question fit', (
      tester,
    ) async {
      await show(tester, list, lang: lang, size: const Size(320, 2400));
      await start(tester, '9876543210');
      await tap(tester, 'form-close');
      expect(tester.takeException(), isNull);
      await tap(tester, 'leave-confirm');
      expect(tester.takeException(), isNull);
      await tap(tester, 'repair-drafts');
      expect(k('repair-draft-0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
