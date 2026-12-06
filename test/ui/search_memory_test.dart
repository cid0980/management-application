import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';

void main() {
  setUp(SearchMemory.clear);

  Widget box({String? memoryKey, ValueChanged<String>? onChanged}) =>
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: NavySearchBlock(
            fieldKey: const Key('s'),
            hint: 'Search',
            memoryKey: memoryKey,
            onChanged: onChanged ?? (_) {},
          ),
        ),
      );

  String shown(WidgetTester tester) =>
      tester.widget<TextField>(find.byKey(const Key('s'))).controller!.text;

  testWidgets('the words are back after opening a result and returning', (
    tester,
  ) async {
    await tester.pumpWidget(box(memoryKey: 'products'));
    await tester.enterText(find.byKey(const Key('s')), 'galaxy a14');
    // The list is left (a result opened) and a new one is built on return.
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    await tester.pumpWidget(box(memoryKey: 'products'));
    expect(shown(tester), 'galaxy a14');
    expect(SearchMemory.read('products'), 'galaxy a14');
  });

  testWidgets('each list keeps its own words', (tester) async {
    await tester.pumpWidget(box(memoryKey: 'products'));
    await tester.enterText(find.byKey(const Key('s')), 'cable');
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    await tester.pumpWidget(box(memoryKey: 'customers'));
    expect(shown(tester), isEmpty);
  });

  testWidgets('the cross wipes the words and tells the list', (tester) async {
    final heard = <String>[];
    await tester.pumpWidget(box(memoryKey: 'products', onChanged: heard.add));
    await tester.enterText(find.byKey(const Key('s')), 'cable');
    await tester.pump();
    await tester.tap(find.byKey(const Key('search-clear')));
    await tester.pump();
    expect(shown(tester), isEmpty);
    expect(heard.last, '');
    expect(SearchMemory.read('products'), isEmpty);
    expect(find.byKey(const Key('search-clear')), findsNothing);
  });

  testWidgets('a box with no memory key forgets, as before', (tester) async {
    await tester.pumpWidget(box());
    await tester.enterText(find.byKey(const Key('s')), 'cable');
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    await tester.pumpWidget(box());
    expect(shown(tester), isEmpty);
  });
}
