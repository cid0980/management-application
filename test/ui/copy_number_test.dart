import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/detail_layout.dart';

/// The person on a details page: the number has a copy button (owner,
/// 30 Dec 2026), and the whole name line opens their page.
void main() {
  testWidgets('copy puts the number alone on the clipboard and says so', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PersonCard(
            role: 'Customer',
            name: 'Ramesh K',
            phone: '9876543210',
            message: '',
            nameKey: const Key('name'),
            onOpen: () => opened++,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('copy-phone')));
    await tester.pumpAndSettle();
    expect(copied, '9876543210');
    expect(find.text('Number copied'), findsOneWidget);
    expect(opened, 0);
    await tester.tap(find.byKey(const Key('name')));
    expect(opened, 1);
  });
}
