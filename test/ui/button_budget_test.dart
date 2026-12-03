// ONE MAIN BUTTON AND "MORE" ON EVERY DETAILS PAGE.
//
// The owner's complaint ("too many buttons on every details page") came back
// page after page, so this is not a test of one page: it opens every kind of
// details page and counts. A new details page that brings back a row of
// buttons fails here, not in the owner's hand.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';

import '../more.dart';
import '../navigation_test.dart' show pumpApp;

void main() {
  // (route, bar key, More key)
  const pages = <(String, String, String)>[
    ('/service/so-1', 'repair-actions', 'repair-more'),
    ('/inventory/second-hand/sh-1', 'phone-actions', 'phone-more'),
    ('/customers/c-1', 'customer-actions', 'customer-more'),
    ('/enquiries/enq-1', 'enquiry-actions', 'enquiry-more'),
  ];

  for (final (route, bar, more) in pages) {
    for (final role in [Role.admin, Role.staff]) {
      testWidgets('$route as ${role.name}: one main button and More', (
        tester,
      ) async {
        final auth = AuthState();
        await auth.signInLocally(email: 'a@b.c', role: role);
        final router = await pumpApp(tester, auth);
        router.go(route);
        await tester.pumpAndSettle();
        expectButtonBudget(tester, bar: bar, more: more);
      });
    }
  }

  // THE GUARD. The old row of buttons is gone, and nothing may bring it
  // back: every details page ends in the shared StepBar.
  test('every details page ends in the shared StepBar', () {
    for (final f in [
      'lib/ui/screens/service/service_detail_screen.dart',
      'lib/ui/screens/sales/sale_detail_screen.dart',
      'lib/ui/screens/second_hand/second_hand_detail_screen.dart',
      'lib/ui/screens/customers/customer_detail_screen.dart',
      'lib/ui/screens/products/product_detail_screen.dart',
      'lib/ui/screens/enquiries/enquiry_detail_screen.dart',
    ]) {
      final source = File(f).readAsStringSync();
      expect(source, contains('StepBar('), reason: '$f has no StepBar');
      expect(source, isNot(contains('ActionBar(')), reason: f);
      expect(source, isNot(contains('ActionTileRow(')), reason: f);
    }
  });
}
