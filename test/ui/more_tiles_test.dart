// THE "MORE" SHEET AS TILES (look A, owner, 2026-12-30)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/theme/form_look.dart';
import 'package:fm_shop/ui/widgets/more_sheet.dart';
import 'package:solar_icons/solar_icons.dart';

void main() {
  test('three on a line, and never one left over alone', () {
    expect(moreTileRows(0), isEmpty);
    expect(moreTileRows(1), [1]);
    expect(moreTileRows(2), [2]);
    expect(moreTileRows(3), [3]);
    expect(moreTileRows(4), [2, 2]);
    expect(moreTileRows(5), [3, 2]);
    expect(moreTileRows(7), [3, 2, 2]);
    expect(moreTileRows(8), [3, 3, 2]);
  });

  Future<List<String>> open(
    WidgetTester tester,
    int count, {
    bool asList = false,
    double width = 320,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ran = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: GreenWhitePage.theme,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showMoreSheet(
              context,
              title: 'More',
              asList: asList,
              actions: [
                for (var i = 0; i < count; i++)
                  MoreAction(
                    key: 'a$i',
                    icon: SolarIconsOutline.pen,
                    label: 'ஸ்டாக்கிலிருந்து பாகம் எடு $i',
                    group: i < 3 ? 'First' : 'Second',
                    onTap: () => ran.add('a$i'),
                  ),
                MoreAction(
                  key: 'buy',
                  icon: SolarIconsOutline.handMoney,
                  label: 'Buy this phone',
                  foot: true,
                  onTap: () => ran.add('buy'),
                ),
                MoreAction(
                  key: 'back',
                  icon: SolarIconsOutline.undoLeft,
                  label: 'பழுதுபார்க்காமல் திருப்பியது',
                  destructive: true,
                  onTap: () => ran.add('back'),
                ),
              ],
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return ran;
  }

  testWidgets('groups with headings, the closing step at the foot, long '
      'Tamil words on a small phone', (tester) async {
    final ran = await open(tester, 6);
    expect(tester.takeException(), isNull);
    expect(find.text('FIRST'), findsOneWidget);
    expect(find.text('SECOND'), findsOneWidget);
    double top(String k) => tester.getTopLeft(find.byKey(Key(k))).dy;
    expect(top('a0'), top('a2'));
    expect(top('a3'), greaterThan(top('a0')));
    expect(top('back'), greaterThan(top('a5')));
    expect(top('buy'), top('back'));
    // Closed first, then run once.
    await tester.tap(find.byKey(const Key('a4')));
    await tester.pumpAndSettle();
    expect(ran, ['a4']);
    expect(find.text('More'), findsNothing);
  });

  testWidgets('a few tiles need no headings', (tester) async {
    await open(tester, 4);
    expect(find.text('FIRST'), findsNothing);
    expect(find.byKey(const Key('a3')), findsOneWidget);
  });

  testWidgets('a list to pick from stays rows', (tester) async {
    await open(tester, 3, asList: true);
    expect(find.byType(ListTile), findsNWidgets(5));
  });
}
