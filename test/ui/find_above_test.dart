// A find box over every long sideways row of choices (owner, 2026-12-21):
// typed into, the row narrows; what is picked always shows; short rows have
// none.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';

Widget _app(Widget child, {double width = 400, Locale? locale}) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SizedBox(width: width, child: child),
      ),
    );

const _many = [
  'Alpha',
  'Bravo',
  'Charlie',
  'Delta',
  'Echo',
  'Foxtrot',
  'Golf',
  'Hotel',
  'India',
  'Juliet',
  'Kilo',
];

Finder _chip(String prefix, String v) => find.byKey(Key('option-$prefix-$v'));

void main() {
  test('narrowChoices: any case, anywhere in the words, starts first', () {
    expect(narrowChoices(['Back cover', 'Cable', 'Charger'], 'c'), [
      'Cable',
      'Charger',
      'Back cover',
    ]);
    expect(narrowChoices(['Back cover', 'Cable'], 'zz'), isEmpty);
    expect(
      narrowChoices(['x1'], 'tam', labelOf: (_) => 'Tamil words'),
      ['x1'],
    );
  });

  group('ToggleRow', () {
    testWidgets('a long row with no box of its own gets one; typing narrows '
        'it; what is picked stays; a pick empties the box', (tester) async {
      var picked = <String>{'Kilo'};
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => ToggleRow(
              keyPrefix: 'acc',
              values: _many,
              picked: picked,
              onToggle: (v, on) => setState(() {
                picked = {...picked};
                on ? picked.add(v) : picked.remove(v);
              }),
            ),
          ),
        ),
      );
      final box = find.byKey(const Key('acc-find'));
      expect(box, findsOneWidget);
      expect(_chip('acc', 'Alpha'), findsOneWidget);

      await tester.enterText(box, 'ECH');
      await tester.pumpAndSettle();
      expect(_chip('acc', 'Echo'), findsOneWidget);
      expect(_chip('acc', 'Alpha'), findsNothing);
      // Picked, though it does not match.
      expect(_chip('acc', 'Kilo'), findsOneWidget);

      await tester.tap(_chip('acc', 'Echo'));
      await tester.pumpAndSettle();
      expect(picked, {'Kilo', 'Echo'});
      expect(tester.widget<TextField>(box).controller!.text, isEmpty);
      expect(_chip('acc', 'Alpha'), findsOneWidget);
    });

    testWidgets('a short row has no box', (tester) async {
      await tester.pumpWidget(
        _app(
          ToggleRow(
            keyPrefix: 'acc',
            values: _many.take(5).toList(),
            picked: const {},
            onToggle: (_, _) {},
          ),
        ),
      );
      expect(find.byKey(const Key('acc-find')), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('a row under a box of the caller\'s own gets no second one', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          ToggleRow(
            keyPrefix: 'issue',
            values: _many,
            picked: const {},
            typed: '',
            onToggle: (_, _) {},
          ),
        ),
      );
      expect(find.byType(TextField), findsNothing);
    });
  });

  group('PickRow', () {
    testWidgets('long, with no box: one of its own, and a pick empties it', (
      tester,
    ) async {
      final picked = <String>[];
      await tester.pumpWidget(
        _app(
          PickRow(
            keyPrefix: 'supplier',
            values: _many,
            onPicked: picked.add,
          ),
        ),
      );
      final box = find.byKey(const Key('supplier-find'));
      expect(box, findsOneWidget);
      await tester.enterText(box, 'liet');
      await tester.pumpAndSettle();
      expect(_chip('supplier', 'Juliet'), findsOneWidget);
      expect(_chip('supplier', 'Bravo'), findsNothing);
      await tester.tap(_chip('supplier', 'Juliet'));
      await tester.pumpAndSettle();
      expect(picked, ['Juliet']);
      expect(tester.widget<TextField>(box).controller!.text, isEmpty);
    });

    testWidgets('typed as the pick (no box): findBox gives it one, and the '
        'pick still shows while looking', (tester) async {
      await tester.pumpWidget(
        _app(
          PickRow(
            keyPrefix: 'person',
            values: _many,
            typed: 'Golf',
            findBox: true,
            onPicked: (_) {},
          ),
        ),
      );
      final box = find.byKey(const Key('person-find'));
      expect(box, findsOneWidget);
      await tester.enterText(box, 'alp');
      await tester.pumpAndSettle();
      expect(_chip('person', 'Alpha'), findsOneWidget);
      expect(_chip('person', 'Golf'), findsOneWidget);
      expect(_chip('person', 'Hotel'), findsNothing);
    });

    testWidgets('a box of the caller\'s own: no second one', (tester) async {
      await tester.pumpWidget(
        _app(
          PickRow(
            keyPrefix: 'brand',
            values: _many,
            typed: 'Ec',
            onPicked: (_) {},
          ),
        ),
      );
      expect(find.byType(TextField), findsNothing);
      expect(_chip('brand', 'Echo'), findsOneWidget);
      expect(_chip('brand', 'Alpha'), findsNothing);
    });
  });

  group('ChoiceRow', () {
    Widget row({required List<String> values, bool add = false}) => ChoiceRow(
      key: const Key('kinds'),
      values: values,
      selected: values.last,
      labelOf: (v) => v,
      keyOf: (v) => Key('kind-$v'),
      onPicked: (_) {},
      onAdd: add ? (_) {} : null,
    );

    testWidgets('the shop\'s own long list gets a box; the chosen one stays', (
      tester,
    ) async {
      await tester.pumpWidget(_app(row(values: _many, add: true)));
      final box = find.byKey(const Key('kinds-find'));
      expect(box, findsOneWidget);
      await tester.enterText(box, 'del');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('kind-Delta')), findsOneWidget);
      expect(find.byKey(const Key('kind-Kilo')), findsOneWidget);
      expect(find.byKey(const Key('kind-Alpha')), findsNothing);
    });

    testWidgets('a fixed row or a short one has none', (tester) async {
      await tester.pumpWidget(_app(row(values: _many)));
      expect(find.byType(TextField), findsNothing);
      await tester.pumpWidget(
        _app(row(values: const ['Cash', 'UPI', 'Card'], add: true)),
      );
      expect(find.byType(TextField), findsNothing);
    });
  });

  testWidgets('the box fits a 320-wide phone in Tamil and Hindi', (
    tester,
  ) async {
    for (final lang in const ['ta', 'hi']) {
      await tester.pumpWidget(
        _app(
          ListView(
            children: [
              ToggleRow(
                keyPrefix: 'acc',
                values: _many,
                picked: const {'Alpha'},
                onToggle: (_, _) {},
                onAdd: (_) {},
              ),
              PickRow(keyPrefix: 'sup', values: _many, onPicked: (_) {}),
            ],
          ),
          width: 320,
          locale: Locale(lang),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: lang);
      expect(find.byKey(const Key('acc-find')), findsOneWidget);
      expect(find.byKey(const Key('sup-find')), findsOneWidget);
    }
  });
}
