// The one pay row and the one collect / pay sheet (flow review 40), with
// Split in cash and UPI (change A) and ask-first before closing (flow
// review 47).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/theme/app_theme.dart';
import 'package:fm_shop/ui/widgets/card_charge_picker.dart' show MoneyTaken;
import 'package:fm_shop/ui/widgets/input_sheet.dart';
import 'package:fm_shop/ui/widgets/money_sheet.dart';

/// Opens a Collect sheet over ₹1,000 owed; what it hands back goes in
/// [got] (null when it was closed with nothing).
Future<List<List<MoneyTaken>?>> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(520, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final got = <List<MoneyTaken>?>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => got.add(
              await showInputSheet<List<MoneyTaken>>(
                context: context,
                askBeforeClose: true,
                builder: (_) => MoneySheet(
                  name: 'm',
                  title: 'Collect',
                  owed: 1000,
                  amountLabel: 'Amount',
                  check: (amount) => amount <= 0
                      ? 'Type an amount'
                      : amount > 1000
                      ? 'Too much'
                      : null,
                  confirm: 'Collect',
                  cancel: true,
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return got;
}

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

String _text(WidgetTester tester, String key) =>
    tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

void main() {
  testWidgets('nothing is typed or picked for them; one way is one payment', (
    tester,
  ) async {
    final got = await _open(tester);
    expect(_text(tester, 'm-amount'), '');
    // Cash, UPI, Card and Split, none picked.
    for (final way in ['Cash', 'UPI', 'Card', 'Split']) {
      expect(find.byKey(Key('m-method-$way')), findsOneWidget);
    }
    await _tap(tester, 'm-confirm');
    expect(find.text('Type an amount'), findsOneWidget);
    await _tap(tester, 'm-fill');
    expect(_text(tester, 'm-amount'), '1,000');
    await _tap(tester, 'm-confirm');
    expect(find.text('Pick how it was paid'), findsOneWidget);
    await _tap(tester, 'm-method-UPI');
    await _tap(tester, 'm-confirm');
    expect([for (final t in got.single!) (t.method, t.amount)], [('UPI', 1000)]);
  });

  testWidgets('Split: the amount typed starts as the cash part, each part is '
      'its own payment and the rest stays due', (tester) async {
    final got = await _open(tester);
    await tester.enterText(find.byKey(const Key('m-amount')), '600');
    await _tap(tester, 'm-method-Split');
    // The one box gives way to a Cash box and a UPI box.
    expect(find.byKey(const Key('m-amount')), findsNothing);
    expect(_text(tester, 'm-split-Cash'), '600');
    await tester.enterText(find.byKey(const Key('m-split-UPI')), '250');
    await tester.pumpAndSettle();
    expect(find.text('₹150 stays due.'), findsOneWidget);

    // Back to one way: the two parts are the one amount again.
    await _tap(tester, 'm-method-Cash');
    expect(_text(tester, 'm-amount'), '850');
    await _tap(tester, 'm-method-Split');
    expect(_text(tester, 'm-split-Cash'), '600');
    expect(_text(tester, 'm-split-UPI'), '250');

    // More than is owed is said under the two parts.
    await tester.enterText(find.byKey(const Key('m-split-UPI')), '500');
    await _tap(tester, 'm-confirm');
    expect(find.text('Too much'), findsOneWidget);
    expect(got, isEmpty);

    await tester.enterText(find.byKey(const Key('m-split-UPI')), '250');
    await _tap(tester, 'm-confirm');
    expect([for (final t in got.single!) (t.method, t.amount)], [
      ('Cash', 600),
      ('UPI', 250),
    ]);
  });

  testWidgets('a part left empty is no payment', (tester) async {
    final got = await _open(tester);
    await _tap(tester, 'm-method-Split');
    await tester.enterText(find.byKey(const Key('m-split-UPI')), '300');
    await _tap(tester, 'm-confirm');
    expect([for (final t in got.single!) (t.method, t.amount)], [('UPI', 300)]);
  });

  testWidgets('with something typed, Back asks first; with nothing typed it '
      'closes at once (flow review 47)', (tester) async {
    final got = await _open(tester);
    await tester.enterText(find.byKey(const Key('m-amount')), '400');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('discard-confirm')), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'm-amount'), '400');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('discard-confirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('m-amount')), findsNothing);
    expect(got.single, isNull);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('discard-confirm')), findsNothing);
    expect(find.byKey(const Key('m-amount')), findsNothing);
  });
}
