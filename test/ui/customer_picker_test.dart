import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/ui/widgets/customer_picker.dart';

/// A form that keeps its own boxes.
class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final query = TextEditingController();
  Customer? picked;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      children: [
        CustomerPicker(
          keyPrefix: 'x',
          nameController: name,
          phoneController: phone,
          queryController: query,
          onPicked: (c) => setState(() {
            picked = c;
            name.text = c.name;
            phone.text = c.phone;
          }),
        ),
      ],
    ),
  );
}

Future<InMemoryCustomerStore> _pump(
  WidgetTester tester, {
  List<Customer> seed = const [],
}) async {
  tester.view.physicalSize = const Size(500, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final customers = InMemoryCustomerStore(seed: [...seed]);
  addTearDown(customers.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        Provider<DraftStore>.value(value: InMemoryDraftStore()),
      ],
      child: const MaterialApp(home: _Host()),
    ),
  );
  await tester.pumpAndSettle();
  return customers;
}

const _hidden = Customer(
  id: 'c-h',
  name: 'Gone',
  phone: '9123456780',
  hidden: true,
);

void main() {
  // It opens over the form (owner, 2026-12-29), so the form cannot move to
  // another step under it: what is typed is lost only on purpose (bug
  // review 7).
  testWidgets('a new customer half typed is not lost by closing by mistake; '
      'Cancel changes nothing', (tester) async {
    final customers = await _pump(tester);
    await tester.enterText(find.byKey(const Key('x-customerSearch')), 'Ravi');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('x-add-customer')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('x-new-phone')), '9988776655');
    await tester.pump();

    await tester.tap(find.byKey(const Key('sheet-close')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-no')));
    await tester.pumpAndSettle();
    String text(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
    expect(text('x-new-name'), 'Ravi');
    expect(text('x-new-phone'), '9988776655');

    await tester.tap(find.byKey(const Key('x-new-cancel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('x-new-phone')), findsNothing);
    expect(find.byKey(const Key('x-customerSearch')), findsOneWidget);
    expect(customers.customers, isEmpty);
    expect(tester.state<_HostState>(find.byType(_Host)).picked, isNull);
  });

  testWidgets('a new customer saved in the small form is picked', (
    tester,
  ) async {
    final customers = await _pump(tester);
    await tester.enterText(find.byKey(const Key('x-customerSearch')), 'Ravi');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('x-add-customer')));
    await tester.pumpAndSettle();
    // How many digits are typed is beside the name, and counts by itself
    // (owner, 2026-12-29).
    expect(find.text('0/10'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('x-new-phone')), '9988776655');
    await tester.pump();
    expect(find.text('10/10'), findsOneWidget);
    await tester.tap(find.byKey(const Key('x-new-save')));
    await tester.pumpAndSettle();
    expect(customers.customers.single.phone, '9988776655');
    // The ID line was not touched: no kind of card is kept for them.
    expect(customers.customers.single.idType, isEmpty);
    expect(tester.state<_HostState>(find.byType(_Host)).picked?.name, 'Ravi');
    expect(find.byKey(const Key('x-customer-card')), findsOneWidget);
  });

  testWidgets('a new customer\'s ID card is filled in its own small form '
      '(owner, 2026-12-29)', (tester) async {
    final customers = await _pump(tester);
    await tester.enterText(find.byKey(const Key('x-customerSearch')), 'Ravi');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('x-add-customer')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('x-new-phone')), '9988776655');
    final line = find.byKey(const Key('x-new-id-line'));
    await tester.ensureVisible(line);
    await tester.pumpAndSettle();
    await tester.tap(line);
    await tester.pumpAndSettle();
    // A wrong number is said here, where the box is.
    await tester.enterText(find.byKey(const Key('x-new-id')), '1234');
    await tester.tap(find.byKey(const Key('x-new-id-done')));
    await tester.pumpAndSettle();
    expect(find.text('An Aadhaar number is exactly 12 digits'), findsWidgets);
    await tester.enterText(find.byKey(const Key('x-new-id')), '123456789012');
    await tester.tap(find.byKey(const Key('x-new-id-done')));
    await tester.pumpAndSettle();
    expect(find.text('Aadhaar 123456789012'), findsOneWidget);
    await tester.tap(find.byKey(const Key('x-new-save')));
    await tester.pumpAndSettle();
    expect(customers.customers.single.idType, 'Aadhaar');
    expect(customers.customers.single.idNumber, '123456789012');
  });

  testWidgets('a hidden customer\'s number offers that customer, not "Add as '
      'new", and picking them brings them back (bug review 42)', (
    tester,
  ) async {
    final customers = await _pump(tester, seed: [_hidden]);
    await tester.enterText(
      find.byKey(const Key('x-customerSearch')),
      '9123456780',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('x-add-customer')), findsNothing);
    await tester.tap(find.byKey(const Key('customer-c-h')));
    await tester.pumpAndSettle();

    final host = tester.state<_HostState>(find.byType(_Host));
    expect(host.picked?.id, 'c-h');
    expect(customers.customers.map((c) => c.id), contains('c-h'));
  });

  testWidgets('a hidden customer\'s number typed in the new-customer form: '
      'it offers to pick them (bug review 42)', (tester) async {
    final customers = await _pump(tester, seed: [_hidden]);
    await tester.enterText(find.byKey(const Key('x-customerSearch')), 'Ravi');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('x-add-customer')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('x-new-phone')), '9123456780');
    await tester.tap(find.byKey(const Key('x-new-save')));
    await tester.pumpAndSettle();

    final pick = find.byKey(const Key('x-new-pick-known'));
    expect(pick, findsOneWidget);
    await tester.tap(pick);
    await tester.pumpAndSettle();
    final host = tester.state<_HostState>(find.byType(_Host));
    expect(host.picked?.id, 'c-h');
    expect(customers.customers.map((c) => c.id), contains('c-h'));
    expect(
      customers.withHidden.where((c) => c.phone == '9123456780'),
      hasLength(1),
    );
  });
}
