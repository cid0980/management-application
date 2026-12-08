import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'form_steps.dart';

/// Fills the one customer box of a form the way a person does: types the
/// number; a customer already in the book is tapped, a new one is added with
/// a name and saved.
///
/// [prefix] is the form's key prefix: `service`, `sale`, `enquiry`.
Future<void> addCustomer(
  WidgetTester tester,
  String prefix, {
  String phone = '9876543210',
  String name = 'Test Customer',
}) async {
  final search = find.byKey(Key('$prefix-customerSearch'));
  await reveal(tester, search);
  await tester.ensureVisible(search);
  await tester.enterText(search, phone);
  await tester.pumpAndSettle();
  final add = find.byKey(Key('$prefix-add-customer'));
  if (add.evaluate().isEmpty) {
    // The number is already a customer: tap them, as a person would.
    final known = find.byWidgetPredicate((w) {
      final k = w.key;
      return k is ValueKey<String> && k.value.startsWith('customer-');
    });
    await tester.tap(known.first);
    await tester.pumpAndSettle();
    return;
  }
  await tester.ensureVisible(add);
  await tester.tap(add);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(Key('$prefix-new-name')), name);
  final save = find.byKey(Key('$prefix-new-save'));
  await tester.ensureVisible(save);
  await tester.tap(save);
  await tester.pumpAndSettle();
}

/// Finds a customer already in the book by typing [query] and taps them.
Future<void> pickCustomer(
  WidgetTester tester,
  String prefix,
  String query,
  String customerId,
) async {
  final search = find.byKey(Key('$prefix-customerSearch'));
  await reveal(tester, search);
  await tester.ensureVisible(search);
  await tester.enterText(search, query);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('customer-$customerId')));
  await tester.pumpAndSettle();
}
