import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/ui/widgets/customer_picker.dart';

/// A form that keeps its own boxes and can take the picker away, as a step
/// form does when the worker moves to the next step.
class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final query = TextEditingController();
  bool shown = true;
  Customer? picked;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      children: [
        TextButton(
          key: const Key('host-toggle'),
          onPressed: () => setState(() => shown = !shown),
          child: const Text('Step'),
        ),
        if (shown)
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
  testWidgets('a new customer half typed comes back after the form moves to '
      'another step and back (bug review 7)', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byKey(const Key('x-customerSearch')), 'Ravi');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('x-add-customer')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('x-new-phone')), '9988776655');
    await tester.pump();

    await tester.tap(find.byKey(const Key('host-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('x-new-phone')), findsNothing);
    await tester.tap(find.byKey(const Key('host-toggle')));
    await tester.pumpAndSettle();

    String text(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
    expect(text('x-new-name'), 'Ravi');
    expect(text('x-new-phone'), '9988776655');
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
    expect(customers.withHidden.where((c) => c.phone == '9123456780'),
        hasLength(1));
  });
}
