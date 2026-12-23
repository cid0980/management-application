import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/ui/widgets/field_help.dart';

/// Opens the (i) after [title]: long words sit behind it, not on the page
/// (owner, 2026-12-23).
Future<void> openHelp(WidgetTester tester, String title) async {
  final help = find.byWidgetPredicate(
    (w) => w is HelpButton && w.title == title,
  );
  await tester.ensureVisible(help);
  await tester.pumpAndSettle();
  await tester.tap(help);
  await tester.pumpAndSettle();
}
