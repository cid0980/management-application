// The ledger every page uses for money: each entry with what, how, when; what
// it adds up to; what is still to come.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/money_ledger.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets('each entry says what, how and when; the total is the sum', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        MoneyLedger(
          title: 'Paid',
          totalLabel: 'Paid in total',
          entries: [
            LedgerEntry(
              what: 'Advance',
              amount: 500,
              method: 'UPI',
              at: DateTime(2026, 3, 1),
            ),
            LedgerEntry(
              what: 'Given back',
              amount: -200,
              method: 'Cash',
              at: DateTime(2026, 3, 4),
            ),
          ],
        ),
      ),
    );
    expect(find.text('Advance'), findsOneWidget);
    expect(find.text('UPI · 01/03/2026'), findsOneWidget);
    expect(find.text('₹500'), findsOneWidget);
    // Money that went back is a minus, in the warning colour.
    expect(find.text('− ₹200'), findsOneWidget);
    expect(find.byKey(const Key('ledger-total-Paid')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('ledger-total-Paid'))).data,
      '₹300',
    );
  });

  testWidgets('what is still to collect is drawn only while something is', (
    tester,
  ) async {
    Widget ledger(num remaining) => _app(
      MoneyLedger(
        title: 'Paid',
        entries: const [LedgerEntry(what: 'Advance', amount: 100)],
        remainingLabel: 'Still to collect',
        remaining: remaining,
      ),
    );
    await tester.pumpWidget(ledger(900));
    expect(find.text('Still to collect'), findsOneWidget);
    expect(find.text('₹900'), findsOneWidget);
    await tester.pumpWidget(ledger(0));
    expect(find.text('Still to collect'), findsNothing);
  });

  testWidgets('no entries: it says nothing is paid, not a blank', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const MoneyLedger(title: 'Paid', entries: [])),
    );
    expect(find.text('Nothing paid yet'), findsOneWidget);
  });

  // THE GUARD. A details page that handles money and does not itemise it is
  // the same complaint on a new page every time. Each of these pages must
  // use the shared ledger.
  test('the repair, bill and phone pages itemise their money', () {
    for (final f in [
      'lib/ui/screens/service/service_detail_screen.dart',
      'lib/ui/screens/sales/sale_detail_screen.dart',
      'lib/ui/screens/second_hand/second_hand_detail_screen.dart',
    ]) {
      expect(
        File(f).readAsStringSync(),
        contains('MoneyLedger('),
        reason: '$f shows money without the ledger',
      );
    }
  });
}
