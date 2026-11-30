import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/input_rules.dart';
import 'package:fm_shop/ui/widgets/root_messenger.dart';

void main() {
  testWidgets('a dot in a count box is refused out loud, never in silence '
      '(report 2 #10)', (tester) async {
    final c = TextEditingController();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: rootMessengerKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TextField(controller: c, inputFormatters: wholeNumberInput()),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '1');
    await tester.enterText(find.byType(TextField), '1.5');
    await tester.pump();
    expect(c.text, '1');
    expect(find.text('Whole numbers only'), findsOneWidget);
  });
}
