// Fix prompt 108, B9: a list row offers "+ New", so a new brand, colour or
// supplier is added from the form without going to Settings.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';

void main() {
  Widget app(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );

  testWidgets('"+ New" asks for the value and hands it back', (tester) async {
    final added = <String>[];
    await tester.pumpWidget(
      app(
        PickRow(
          values: const ['Black', 'White'],
          onPicked: (_) {},
          keyPrefix: 'colour',
          addLabel: (t) => 'Add $t',
          onAdd: added.add,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('new-colour')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('new-value')), '  Mint green ');
    await tester.tap(find.byKey(const Key('new-value-save')));
    await tester.pumpAndSettle();
    expect(added, ['Mint green']);
  });

  testWidgets('a row that cannot add shows no "+ New"', (tester) async {
    await tester.pumpWidget(
      app(
        PickRow(values: const ['Black'], onPicked: (_) {}, keyPrefix: 'colour'),
      ),
    );
    expect(find.byKey(const Key('new-colour')), findsNothing);
  });
}
