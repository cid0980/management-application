// Fix prompt 113, A6: five slips in forms.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/input_rules.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SizedBox(width: 360, child: child)),
);

void main() {
  group('1. "New" stays once the box is filled', () {
    Widget row(String typed) => _app(
      PickRow(
        values: const ['Black', 'White', 'Other'],
        onPicked: (_) {},
        typed: typed,
        keyPrefix: 'colour',
        addLabel: (t) => 'Add $t',
        onAdd: (_) {},
      ),
    );

    testWidgets('empty box: New', (tester) async {
      await tester.pumpWidget(row(''));
      expect(find.byKey(const Key('new-colour')), findsOneWidget);
    });

    testWidgets('the box holds a value that is on the list: New is still '
        'there', (tester) async {
      await tester.pumpWidget(row('White'));
      expect(find.byKey(const Key('new-colour')), findsOneWidget);
      expect(find.byKey(const Key('create-colour')), findsNothing);
    });

    testWidgets('the box holds something new: "+ Add" instead, one chip '
        'for it', (tester) async {
      await tester.pumpWidget(row('Mint'));
      expect(find.byKey(const Key('create-colour')), findsOneWidget);
      expect(find.byKey(const Key('new-colour')), findsNothing);
    });
  });

  testWidgets('2. a choice made later is brought into view', (tester) async {
    final values = [for (var i = 0; i < 30; i++) 'Category number $i'];
    Widget row(String selected) => _app(
      ChoiceRow<String>(
        values: values,
        selected: selected,
        labelOf: (v) => v,
        keyOf: (v) => Key(v),
        onPicked: (_) {},
      ),
    );
    await tester.pumpWidget(row('Category number 0'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(const Key('Category number 0'))).left,
      greaterThanOrEqualTo(0),
    );
    // "+ New category" picks one far along the row, from outside it.
    await tester.pumpWidget(row('Category number 28'));
    await tester.pumpAndSettle();
    final r = tester.getRect(find.byKey(const Key('Category number 28')));
    expect(r.right, lessThanOrEqualTo(360 + 1));
    expect(r.left, greaterThanOrEqualTo(0));
  });

  group('3. boxes of one kind capitalise the same way', () {
    test('names of things and people: each word', () {
      for (final k in [
        'name',
        'brand',
        'model',
        'colour',
        'supplier',
        'variant',
        'sellerName',
        'address',
      ]) {
        expect(capitalizationFor(k), TextCapitalization.words, reason: k);
      }
    });

    test('notes: the start of a sentence', () {
      for (final k in ['notes', 'note', 'complaint', 'description']) {
        expect(capitalizationFor(k), TextCapitalization.sentences, reason: k);
      }
    });

    test('numbers and codes: left alone', () {
      for (final k in ['imei', 'sku', 'costPrice', 'sellerPhone']) {
        expect(capitalizationFor(k), TextCapitalization.none, reason: k);
      }
    });
  });
}
