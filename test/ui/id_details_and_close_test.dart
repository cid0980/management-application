import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/ui/screens/customers/customer_form_sheet.dart';
import 'package:fm_shop/ui/widgets/discard_guard.dart';
import 'package:fm_shop/ui/widgets/id_details_editor.dart';

/// The smallest form there is: one box, guarded like every real form.
class _Probe extends StatefulWidget {
  const _Probe();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> with DiscardGuard<_Probe> {
  final _box = TextEditingController();

  @override
  void dispose() {
    _box.dispose();
    super.dispose();
  }

  @override
  String formState() => _box.text;

  @override
  Widget build(BuildContext context) {
    final wholeForm = Scaffold(
      body: TextField(key: const Key('probe-box'), controller: _box),
    );
    return guardClose(wholeForm, onClose: closeForm);
  }
}

Future<void> _pumpProbe(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            key: const Key('open-probe'),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const _Probe())),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open-probe')));
  await tester.pumpAndSettle();
}

/// The customer form opened on [who] for an edit, as the customer page's
/// Edit and the pickers' Edit open it.
Future<InMemoryCustomerStore> _openEdit(
  WidgetTester tester,
  Customer who,
) async {
  tester.view.physicalSize = const Size(500, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final book = InMemoryCustomerStore(seed: [who]);
  addTearDown(book.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<CustomerRepository>.value(value: book),
        Provider<DraftStore>.value(value: InMemoryDraftStore()),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const Key('open'),
              onPressed: () => openCustomerSheet(context, existing: who),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('open')));
  await tester.pumpAndSettle();
  return book;
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  final save = find.widgetWithText(FilledButton, 'Save');
  await tester.tap(save);
  await tester.pumpAndSettle();
}

void main() {
  group('ID details as boxes', () {
    test('each "Label: value" line is a box, and back again', () {
      const text = 'Name: Ravi\nAadhaar number: 1234 5678 9012\nloose words';
      final boxes = splitIdDetails(text);
      expect([for (final b in boxes) b.$1], ['Name', 'Aadhaar number', '']);
      expect(boxes[1].$2.text, '1234 5678 9012');
      expect(joinIdDetails([for (final b in boxes) (b.$1, b.$2.text)]), text);
      for (final b in boxes) {
        b.$2.dispose();
      }
    });

    test('an emptied box drops its line', () {
      expect(
        joinIdDetails(const [('Name', 'Ravi'), ('Gender', '  ')]),
        'Name: Ravi',
      );
    });

    testWidgets(
      "the customer form shows the card's details to fix, and saves the fix "
      'with the whole Aadhaar number',
      (tester) async {
        tester.view.physicalSize = const Size(500, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        const who = Customer(
          id: 'c1',
          name: 'Ravi',
          phone: '9876543210',
          idType: 'Aadhaar',
          idNumber: '123456789012',
          idDetails: 'Name: Ravi\nAadhaar number: 1234 5678 9012',
        );
        final book = InMemoryCustomerStore(seed: const [who]);
        addTearDown(book.dispose);
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<CustomerRepository>.value(value: book),
              Provider<DraftStore>.value(value: InMemoryDraftStore()),
            ],
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    key: const Key('open'),
                    onPressed: () => openCustomerSheet(context, existing: who),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byKey(const Key('open')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('customer-id-details')), findsOneWidget);
        expect(
          find.byKey(const Key('customer-id-details-saved-to')),
          findsOneWidget,
        );
        final name = find.byKey(const Key('customer-id-detail-0'));
        await tester.ensureVisible(name);
        await tester.enterText(name, 'Ravi Kumar');
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Save'));
        await tester.pumpAndSettle();

        final saved = book.byId('c1')!;
        expect(saved.idDetails, contains('Name: Ravi Kumar'));
        expect(saved.idDetails, contains('Aadhaar number: 1234 5678 9012'));
        expect(saved.idNumber, '123456789012');
        expect(saved.toMap()['idNumber'], '123456789012');
      },
    );
  });

  group('a form is not closed by accident', () {
    testWidgets('nothing typed: Back closes it at once', (tester) async {
      await _pumpProbe(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('probe-box')), findsNothing);
    });

    testWidgets('something typed: Back asks, and "Keep editing" keeps it', (
      tester,
    ) async {
      await _pumpProbe(tester);
      await tester.enterText(find.byKey(const Key('probe-box')), 'half');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('discard-confirm')), findsOneWidget);
      await tester.tap(find.byKey(const Key('confirm-no')));
      await tester.pumpAndSettle();
      expect(find.text('half'), findsOneWidget);

      // Asked again, a yes throws it away.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('discard-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('probe-box')), findsNothing);
    });

    testWidgets(
      'the customer sheet with Aadhaar details: a swipe, Back or a tap '
      'outside asks first',
      (tester) async {
        tester.view.physicalSize = const Size(500, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        const who = Customer(
          id: 'c1',
          name: 'Ravi',
          phone: '9876543210',
          idType: 'Aadhaar',
          idNumber: '123456789012',
          idDetails: 'Name: Ravi\nAadhaar number: 1234 5678 9012',
        );
        final book = InMemoryCustomerStore(seed: const [who]);
        addTearDown(book.dispose);
        final drafts = InMemoryDraftStore();
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<CustomerRepository>.value(value: book),
              Provider<DraftStore>.value(value: drafts),
            ],
            child: MaterialApp(
              home: Builder(
                builder: (context) => Scaffold(
                  body: TextButton(
                    key: const Key('open'),
                    onPressed: () => openCustomerSheet(context, existing: who),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byKey(const Key('open')));
        await tester.pumpAndSettle();
        final name = find.byKey(const Key('customer-id-detail-0'));
        await tester.ensureVisible(name);
        await tester.enterText(name, 'Ravi Kumar');
        await tester.pumpAndSettle();

        // A swipe down the sheet asks first (owner, 2026-12-21: swipe closes
        // again, through the question); "Keep editing" keeps it.
        final top = tester.getTopLeft(find.byType(BottomSheet));
        await tester.dragFrom(
          top + const Offset(250, 8),
          const Offset(0, 1500),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('discard-confirm')), findsOneWidget);
        await tester.tap(find.byKey(const Key('confirm-no')));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);
        expect(find.text('Ravi Kumar'), findsOneWidget);

        // Back asks; "Keep editing" keeps everything typed.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('discard-confirm')), findsOneWidget);
        await tester.tap(find.byKey(const Key('confirm-no')));
        await tester.pumpAndSettle();
        expect(find.text('Ravi Kumar'), findsOneWidget);

        // A tap outside asks the same, and only a yes closes it.
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('discard-confirm')), findsOneWidget);
        await tester.tap(find.byKey(const Key('discard-confirm')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('customer-id-details')), findsNothing);
        expect(book.byId('c1')!.idDetails, isNot(contains('Ravi Kumar')));
      },
    );
  });

  group("an existing customer's ID, edited and saved", () {
    const who = Customer(
      id: 'c1',
      name: 'Ravi',
      phone: '9876543210',
      idType: 'Aadhaar',
      idNumber: '123456789012',
      idDetails: 'Name: Ravi\nAadhaar number: 1234 5678 9012',
    );

    testWidgets('a new kind and number go on their record', (tester) async {
      final book = await _openEdit(tester, who);
      // The kind is picked from the list the box opens (look B).
      await _tapKey(tester, 'customer-id-type');
      await _tapKey(tester, 'customer-id-type-PAN');
      final number = find.byKey(const Key('customer-id'));
      await tester.ensureVisible(number);
      await tester.enterText(number, 'ABCDE1234F');
      await tester.pumpAndSettle();
      await _save(tester);

      final saved = book.byId('c1')!;
      expect(saved.idType, 'PAN');
      expect(saved.idNumber, 'ABCDE1234F');
      expect(saved.idDetails, who.idDetails);
    });

    testWidgets('an emptied ID and removed details are cleared on the record', (
      tester,
    ) async {
      final book = await _openEdit(tester, who);
      final number = find.byKey(const Key('customer-id'));
      await tester.ensureVisible(number);
      await tester.enterText(number, '');
      await tester.pumpAndSettle();
      // An emptied number clears the kind too.
      await _tapKey(tester, 'customer-id-details-remove');
      await _save(tester);

      final saved = book.byId('c1')!;
      expect(saved.idType, isEmpty);
      expect(saved.idNumber, isEmpty);
      expect(saved.idDetails, isEmpty);
    });

    testWidgets('details typed with no card scanned are kept', (tester) async {
      final book = await _openEdit(
        tester,
        const Customer(id: 'c1', name: 'Ravi', phone: '9876543210'),
      );
      final box = find.byKey(const Key('customer-id-detail-new'));
      await tester.ensureVisible(box);
      await tester.enterText(box, 'Name: Ravi\nnear the temple');
      await tester.pumpAndSettle();
      await _save(tester);

      expect(book.byId('c1')!.idDetails, 'Name: Ravi\nnear the temple');
    });
  });

  // R-9 (owner, 2026-12-21): closed, the card had no way back.
  testWidgets('the ID details card folds from its title and opens again', (
    tester,
  ) async {
    var removed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: IdDetailsEditor(
            keyPrefix: 'p',
            text: 'Name: Ravi\nGender: Male',
            savedTo: 'Kept with this purchase',
            onChanged: (_) {},
            onRemove: () => removed = true,
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('p-id-detail-0')), findsOneWidget);
    await tester.tap(find.byKey(const Key('p-id-details-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('p-id-detail-0')), findsNothing);
    expect(find.byKey(const Key('p-id-details-saved-to')), findsNothing);
    // Still there, still removable.
    expect(find.byKey(const Key('p-id-details-remove')), findsOneWidget);
    await tester.tap(find.byKey(const Key('p-id-details-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('p-id-detail-0')), findsOneWidget);
    expect(removed, isFalse);
  });

  // Owner, 2026-12-21: with no remove (Buy phone step 1), the X only folds.
  testWidgets('with no remove, the X folds the card and the title opens it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: IdDetailsEditor(
            keyPrefix: 'p',
            text: 'Name: Ravi',
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('p-id-details-remove')), findsNothing);
    await tester.tap(find.byKey(const Key('p-id-details-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('p-id-detail-0')), findsNothing);
    expect(find.byKey(const Key('p-id-details')), findsOneWidget);
    await tester.tap(find.byKey(const Key('p-id-details-toggle')));
    await tester.pumpAndSettle();
    final line = tester.widget<TextField>(
      find.byKey(const Key('p-id-detail-0')),
    );
    expect(line.controller!.text, 'Ravi');
  });
}
