import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/widgets/page_top.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';

/// The counted tab chip whose name and count read [label], e.g. "Overdue 1".
/// The chip draws them as two words; tests name it as one, as people read it.
Finder chipLabelled(String label) {
  final parts = label.split(' ');
  final count = parts.removeLast();
  final name = parts.join(' ');
  return find.byWidgetPredicate(
    (w) => w is CountChip && w.label == name && '${w.count}' == count,
    description: 'CountChip "$label"',
  );
}

/// Scrolling the tab into view first: the row scrolls sideways on a phone, so
/// a later tab is off-screen and a tap on it lands nowhere.
Future<void> tapChip(WidgetTester tester, String label) async {
  final chip = chipLabelled(label);
  await tester.ensureVisible(chip);
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

/// The picked tab's "name count", for asserting which tab a list opened on:
/// a round chip, or a word in the row of tabs with a line under it.
String selectedChipLabel(WidgetTester tester) {
  final rows = tester.widgetList<LineTabs>(find.byType(LineTabs));
  for (final t in rows.expand((r) => r.tabs)) {
    if (t.on) return '${t.label} ${t.count}';
  }
  final chip = tester
      .widgetList<CountChip>(find.byType(CountChip))
      .firstWhere((c) => c.selected);
  return '${chip.label} ${chip.count}';
}

/// The tab in a row of words ([LineTabs]) that reads [label], "Overdue 1".
Finder tabLabelled(String label) =>
    find.descendant(of: find.byType(LineTabs), matching: find.text(label));

Future<void> tapWordTab(WidgetTester tester, String label) async {
  final tab = tabLabelled(label);
  await tester.ensureVisible(tab);
  await tester.pumpAndSettle();
  await tester.tap(tab);
  await tester.pumpAndSettle();
}
