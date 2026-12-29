// With the keyboard up on a small phone, a customer box and its list sit
// above the keyboard, "Add as a new customer" is the first row, and a
// second customer with the same name and another number can be added
// (owner, 2026-12-21: typing "Asen" showed one Asen under the box and the
// keyboard hid everything below it, the Add row too).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/ui/screens/customers/customer_form_sheet.dart';
import 'package:fm_shop/ui/screens/sales/sale_form_sheet.dart';

import '../form_steps.dart';
import 'purchase_form_test.dart' show pumpForm, lastCustomers;
import 'sales_test.dart' show pumpSales;

/// The screen of a small phone, with the keyboard taking 300 of its 740.
const _screen = Size(360, 740);
const _keyboard = 300.0;
const _keyboardTop = 740 - _keyboard;

const _asen = Customer(id: 'c-asen', name: 'Asen', phone: '9000012345');

Future<void> _smallPhoneWithKeyboard(WidgetTester tester) async {
  tester.view.physicalSize = _screen;
  tester.view.devicePixelRatio = 1.0;
  tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
  addTearDown(tester.view.reset);
  addTearDown(tester.view.resetViewInsets);
  await tester.pumpAndSettle();
}

/// [row] is drawn whole inside the scrolling [list], and the list ends at
/// the keyboard's top edge or above it.
void _expectAboveKeyboard(
  WidgetTester tester,
  Finder row,
  Finder list,
  String what,
) {
  final r = tester.getRect(row);
  final l = tester.getRect(list);
  expect(l.bottom, lessThanOrEqualTo(_keyboardTop + 0.5), reason: 'list');
  expect(r.top, greaterThanOrEqualTo(l.top - 0.5), reason: '$what top');
  expect(r.bottom, lessThan(_keyboardTop), reason: '$what bottom');
  expect(r.bottom, lessThanOrEqualTo(l.bottom + 0.5), reason: what);
}

bool _hasCursor(WidgetTester tester, Key field) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(field),
        matching: find.byType(EditableText),
      ),
    )
    .focusNode
    .hasFocus;

void main() {
  testWidgets('buy form, seller step: typing a name already in the book '
      'shows Add first and the match, both above the keyboard; a second '
      'Asen with another number is added', (tester) async {
    await pumpForm(tester);
    await lastCustomers.save(_asen);
    await _smallPhoneWithKeyboard(tester);

    // Where the owner's phone had it, near the keyboard's edge: it may be
    // only partly on screen before typing starts.
    final search = find.byKey(
      const Key('purchase-sellerSearch'),
      skipOffstage: false,
    );
    expect(search, findsOneWidget);
    await tester.enterText(search, 'Asen');
    await tester.pumpAndSettle();

    final add = find.byKey(const Key('add-customer'));
    final match = find.byKey(const Key('customer-c-asen'));
    // A name is not a person: Add is still offered for a second Asen.
    expect(add, findsOneWidget);
    expect(match, findsOneWidget);
    final list = find.byKey(const ValueKey('step-body-0'));
    _expectAboveKeyboard(tester, add, list, 'Add row');
    _expectAboveKeyboard(tester, match, list, 'first match');
    expect(
      tester.getRect(add).top,
      lessThan(tester.getRect(match).top),
      reason: 'Add is the first row',
    );

    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('purchase-new-name')))
          .controller!
          .text,
      'Asen',
    );
    // The name came along; the cursor waits in the number box.
    expect(_hasCursor(tester, const Key('purchase-new-phone')), isTrue);

    await tester.enterText(
      find.byKey(const Key('purchase-new-phone')),
      '9000099999',
    );
    final save = find.byKey(const Key('purchase-new-save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    // Saved: the small form closes and the keyboard goes with it.
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();

    final asens = lastCustomers.customers.where((c) => c.name == 'Asen');
    expect(asens.map((c) => c.phone).toSet(), {'9000012345', '9000099999'});
    expect(find.byKey(const Key('seller-card')), findsOneWidget);
  });

  testWidgets('bill form, customer box: typing a name already in the book '
      'shows Add first and the match, both above the keyboard; a second '
      'Asen with another number is added', (tester) async {
    final h = await pumpSales(tester, const SaleForm());
    await h.customers.save(_asen);
    await _smallPhoneWithKeyboard(tester);

    final search = find.byKey(
      const Key('sale-customerSearch'),
      skipOffstage: false,
    );
    await reveal(tester, search);
    expect(search, findsOneWidget);
    await tester.enterText(search, 'Asen');
    await tester.pumpAndSettle();

    final add = find.byKey(const Key('sale-add-customer'));
    final match = find.byKey(const Key('customer-c-asen'));
    expect(add, findsOneWidget);
    expect(match, findsOneWidget);
    final list = find.byKey(const ValueKey('sale-step-0'));
    _expectAboveKeyboard(tester, add, list, 'Add row');
    _expectAboveKeyboard(tester, match, list, 'first match');
    expect(
      tester.getRect(add).top,
      lessThan(tester.getRect(match).top),
      reason: 'Add is the first row',
    );

    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('sale-new-name')))
          .controller!
          .text,
      'Asen',
    );
    expect(_hasCursor(tester, const Key('sale-new-phone')), isTrue);

    await tester.enterText(
      find.byKey(const Key('sale-new-phone')),
      '9000099999',
    );
    final save = find.byKey(const Key('sale-new-save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    // Saved: the small form closes and the keyboard goes with it.
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();

    final asens = h.customers.customers.where((c) => c.name == 'Asen');
    expect(asens.map((c) => c.phone).toSet(), {'9000012345', '9000099999'});
    expect(find.byKey(const Key('sale-customer-card')), findsOneWidget);
  });

  testWidgets('a whole number already in the book still offers no Add', (
    tester,
  ) async {
    final h = await pumpSales(tester, const SaleForm());
    await h.customers.save(_asen);
    final search = find.byKey(const Key('sale-customerSearch'));
    await reveal(tester, search);
    await tester.enterText(search, '9000012345');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('customer-c-asen')), findsOneWidget);
    expect(find.byKey(const Key('sale-add-customer')), findsNothing);
  });

  testWidgets('add a customer form: with the keyboard up the boxes keep the '
      'room above it, and Save sits just above it', (tester) async {
    await _smallPhoneWithKeyboard(tester);
    final customers = InMemoryCustomerStore();
    addTearDown(customers.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CustomerRepository>.value(value: customers),
          Provider<DraftStore>.value(value: InMemoryDraftStore()),
        ],
        child: const MaterialApp(home: CustomerForm()),
      ),
    );
    await tester.pumpAndSettle();
    final list = tester.getRect(
      find
          .descendant(
            of: find.byType(CustomerForm),
            matching: find.byType(ListView),
          )
          .first,
    );
    // Before: the keyboard's height was taken twice, leaving under 100.
    expect(list.height, greaterThan(200));
    expect(list.bottom, lessThanOrEqualTo(_keyboardTop + 0.5));
    final save = tester.getRect(find.widgetWithText(FilledButton, 'Save').last);
    expect(save.bottom, lessThanOrEqualTo(_keyboardTop + 0.5));
    expect(save.top, greaterThanOrEqualTo(list.bottom - 0.5));
  });

  testWidgets('buy form, seller step: the box moved up for the keyboard '
      'still shows its name above it', (tester) async {
    await pumpForm(tester);
    await _smallPhoneWithKeyboard(tester);
    final search = find.byKey(
      const Key('purchase-sellerSearch'),
      skipOffstage: false,
    );
    await tester.enterText(search, 'Ram');
    await tester.pumpAndSettle();
    final list = find.byKey(const ValueKey('step-body-0'));
    final name = find.descendant(
      of: list,
      matching: find.byWidgetPredicate((w) {
        if (w is! RichText) return false;
        final words = w.text.toPlainText().trim();
        return words.startsWith('Seller') && !words.startsWith("Seller's");
      }),
    );
    expect(name, findsOneWidget);
    // "Seller *" is drawn whole inside the form, not cut off by its top edge
    // as it was on the owner's phone (2026-12-21).
    expect(
      tester.getRect(name).top,
      greaterThanOrEqualTo(tester.getRect(list).top),
    );
    expect(tester.getRect(search).bottom, lessThan(_keyboardTop));
  });

  testWidgets('add a customer form: with the keyboard up, Save sits right on '
      'it, with no room kept for the phone\'s own buttons under it', (
    tester,
  ) async {
    await _smallPhoneWithKeyboard(tester);
    // The phone's own bottom buttons, under the keyboard while it is up.
    tester.view.padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.resetPadding);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.resetViewPadding);
    final customers = InMemoryCustomerStore();
    addTearDown(customers.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CustomerRepository>.value(value: customers),
          Provider<DraftStore>.value(value: InMemoryDraftStore()),
        ],
        child: const MaterialApp(home: CustomerForm()),
      ),
    );
    await tester.pumpAndSettle();
    final save = tester.getRect(find.widgetWithText(FilledButton, 'Save').last);
    // Only the bar's own 12 under the button: no empty gap (R-6).
    expect(save.bottom, greaterThanOrEqualTo(_keyboardTop - 12.5));
    expect(save.bottom, lessThanOrEqualTo(_keyboardTop + 0.5));
  });

  testWidgets('buy form, seller step: after a pick the form goes back to '
      'where it was, so the picked card is not cut off at the top', (
    tester,
  ) async {
    await pumpForm(tester);
    // A small phone, the keyboard down as the form opens.
    tester.view.physicalSize = _screen;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    final search = find.byKey(
      const Key('purchase-sellerSearch'),
      skipOffstage: false,
    );
    await tester.ensureVisible(search);
    await tester.pumpAndSettle();
    final form = Scrollable.of(tester.element(search)).position;
    final before = form.pixels;

    // Tap: the keyboard comes up and the box goes up with it.
    await tester.showKeyboard(search);
    tester.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
    await tester.pumpAndSettle();
    await tester.enterText(search, 'Ram');
    await tester.pumpAndSettle();
    expect((form.pixels - before).abs(), greaterThan(1));

    // Pick: the keyboard goes down and the form back to where it was.
    await tester.tap(find.byKey(const Key('customer-c-ramesh')));
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    final card = find.byKey(const Key('seller-card'));
    expect(card, findsOneWidget);
    // It stayed up and cut the card off at the top (owner, 2026-12-21).
    expect(form.pixels, closeTo(before, 1));
    final list = find.byKey(const ValueKey('step-body-0'));
    expect(
      tester.getRect(card).top,
      greaterThanOrEqualTo(tester.getRect(list).top),
    );
  });
}
