// Settings > Bill and print details: the logo, the wording and the terms
// are the shop's to set, and "standard" stays standard unless changed.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/logo_picker.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/settings/print_details.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/settings/print_details_section.dart';
import 'package:provider/provider.dart';

// A real 1x1 PNG, so the logo preview can draw it.
final _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xFF, 0xFF, 0x3F,
  0x00, 0x05, 0xFE, 0x02, 0xFE, 0xA7, 0x35, 0x81, 0x84, 0x00, 0x00, 0x00,
  0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

class _FakePicker implements LogoPicker {
  @override
  Future<Uint8List?> pick({required bool camera}) async => _png;
}

void main() {
  late InMemorySettingsStore store;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 4200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    store = InMemorySettingsStore();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsRepository>.value(value: store),
          Provider<LogoPicker>.value(value: _FakePicker()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(child: PrintDetailsSection()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('saving without changing anything keeps every list on '
      '"standard"', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('print-save')));
    await tester.pumpAndSettle();
    final d = store.settings.printDetails;
    expect(d.invoiceTerms, isNull);
    expect(d.serviceTerms, isNull);
    expect(d.purchaseTerms, isNull);
    expect(d.warrantyText, isEmpty);
  });

  testWidgets('what the shop types is saved: hours, footer, its own terms, '
      'and none at all', (tester) async {
    await pump(tester);
    await tester.enterText(find.byKey(const Key('print-hours')), '9 AM - 8 PM');
    await tester.enterText(find.byKey(const Key('print-footer')), 'Come again');
    await tester.enterText(
      find.byKey(const Key('print-invoice')),
      'No exchange.\n\nKeep the bill.',
    );
    await tester.enterText(find.byKey(const Key('print-service')), '');
    await tester.tap(find.byKey(const Key('print-save')));
    await tester.pumpAndSettle();
    final d = store.settings.printDetails;
    expect(d.hours, '9 AM - 8 PM');
    expect(d.footerText, 'Come again');
    expect(d.invoiceTerms, ['No exchange.', 'Keep the bill.']);
    expect(d.serviceTerms, isEmpty);
    expect(d.purchaseTerms, isNull);
  });

  testWidgets('"use the standard wording" puts the standard lines back', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byKey(const Key('print-invoice')), 'Mine');
    await tester.tap(find.byKey(const Key('print-invoice-standard')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('print-save')));
    await tester.pumpAndSettle();
    expect(store.settings.printDetails.invoiceTerms, isNull);
  });

  testWidgets('the logo is chosen, kept and removed', (tester) async {
    await pump(tester);
    expect(await store.loadLogo(), isNull);
    await tester.tap(find.byKey(const Key('print-logo-gallery')));
    await tester.pumpAndSettle();
    expect(await store.loadLogo(), _png);
    expect(find.byKey(const Key('print-logo-remove')), findsOneWidget);
    await tester.tap(find.byKey(const Key('print-logo-remove')));
    await tester.pumpAndSettle();
    expect(await store.loadLogo(), isNull);
    expect(find.byKey(const Key('print-logo-remove')), findsNothing);
  });

  testWidgets('the watermark can be switched off', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('print-watermark-on')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('print-watermark')), findsNothing);
    await tester.tap(find.byKey(const Key('print-save')));
    await tester.pumpAndSettle();
    expect(store.settings.printDetails.showWatermark, isFalse);
  });
}
