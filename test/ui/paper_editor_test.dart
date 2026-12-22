// Settings > Bill and print details: a card for each paper, and each paper's
// words changed where they print, kept only on Save, with Back asking first.
// The same promises the old one-page form kept: "standard" stays standard
// unless changed, an empty terms box prints none, the logo is chosen and
// removed, the watermark can be switched off.
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/logo_picker.dart';
import 'package:fm_shop/data/settings_repository.dart';
import 'package:fm_shop/domain/settings/print_details.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/settings/paper_editor.dart';
import 'package:fm_shop/ui/screens/settings/paper_kinds.dart';
import 'package:fm_shop/ui/screens/settings/print_designs.dart';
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

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    // No PDF drawing on the test machine: the cards draw a plain page.
    pagePictureOf = (pdf, dpi) async {
      pdf.ignore();
      return null;
    };
    tester.view.physicalSize = const Size(420, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    store = InMemorySettingsStore();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsRepository>.value(value: store),
          Provider<LogoPicker>.value(value: _FakePicker()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// A page with one button that opens [kind]'s paper, opened.
  Future<void> open(WidgetTester tester, PaperKind kind) async {
    await pumpApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            key: const Key('open'),
            onPressed: () => openPaperEditor(context, kind),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    expect(find.byType(PaperEditorPage), findsOneWidget);
  }

  /// Taps the green box [id] on the paper, types [text], taps Done.
  Future<void> change(WidgetTester tester, String id, String text) async {
    await tester.tap(find.byKey(Key('ppr-spot-$id')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(Key('print-$id')), text);
    await tester.tap(find.byKey(const Key('ppr-sheet-done')));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('ppr-save')));
    await tester.pumpAndSettle();
  }

  bool saveOn(WidgetTester tester) =>
      tester
          .widget<ButtonStyleButton>(find.byKey(const Key('ppr-save')))
          .onPressed !=
      null;

  testWidgets('the list has a card for the shared parts and each paper', (
    tester,
  ) async {
    await pumpApp(tester, const Scaffold(body: PaperKindsPage()));
    for (final kind in PaperKind.values) {
      expect(find.byKey(Key('ppr-kind-${kind.name}')), findsOneWidget);
    }
    final status = find.byKey(const Key('ppr-status-bill'));
    expect(tester.widget<Text>(status).data, 'Each bill prints the standard words.');
    await store.setPrintDetails(
      const PrintDetails(invoiceTerms: ['No exchange.']),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(status).data, 'Each bill prints your own words.');
  });

  testWidgets('tapping a card opens that paper', (tester) async {
    await pumpApp(tester, const Scaffold(body: PaperKindsPage()));
    await tester.tap(find.byKey(const Key('ppr-kind-declaration')));
    await tester.pumpAndSettle();
    expect(find.byType(PaperEditorPage), findsOneWidget);
    expect(find.byKey(const Key('ppr-spot-purchase')), findsOneWidget);
    // Each paper shows only its own words.
    expect(find.byKey(const Key('ppr-spot-invoice')), findsNothing);
  });

  testWidgets('nothing changed: Save is off and nothing is written', (
    tester,
  ) async {
    await open(tester, PaperKind.bill);
    expect(saveOn(tester), isFalse);
    final d = store.settings.printDetails;
    expect(d.invoiceTerms, isNull);
    expect(d.warrantyText, isEmpty);
  });

  testWidgets('what the shop types on the bill is saved: its terms and the '
      'footer, and nothing else changes', (tester) async {
    await open(tester, PaperKind.bill);
    await change(tester, 'invoice', 'No exchange.\n\nKeep the bill.');
    await change(tester, 'footer', 'Come again');
    // On the paper at once.
    expect(find.textContaining('No exchange.'), findsOneWidget);
    expect(find.text('Come again'), findsOneWidget);
    // Not saved until Save.
    expect(store.settings.printDetails.invoiceTerms, isNull);
    expect(saveOn(tester), isTrue);
    await save(tester);
    final d = store.settings.printDetails;
    expect(d.invoiceTerms, ['No exchange.', 'Keep the bill.']);
    expect(d.footerText, 'Come again');
    expect(d.serviceTerms, isNull);
    expect(d.purchaseTerms, isNull);
    expect(d.hours, isEmpty);
    expect(saveOn(tester), isFalse);
  });

  testWidgets('an empty terms box prints none', (tester) async {
    await open(tester, PaperKind.jobCard);
    await change(tester, 'service', '');
    await save(tester);
    expect(store.settings.printDetails.serviceTerms, isEmpty);
  });

  testWidgets('"use the standard wording" puts the standard lines back', (
    tester,
  ) async {
    await open(tester, PaperKind.bill);
    await change(tester, 'invoice', 'Mine');
    await save(tester);
    expect(store.settings.printDetails.invoiceTerms, ['Mine']);
    await tester.tap(find.byKey(const Key('ppr-spot-invoice')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('print-invoice-standard')));
    await tester.tap(find.byKey(const Key('ppr-sheet-done')));
    await tester.pumpAndSettle();
    await save(tester);
    expect(store.settings.printDetails.invoiceTerms, isNull);
  });

  testWidgets('the job sheet keeps the hours and the technician title', (
    tester,
  ) async {
    await open(tester, PaperKind.jobCard);
    await change(tester, 'hours', '9 AM - 8 PM');
    await change(tester, 'tech', 'Technician');
    await save(tester);
    final d = store.settings.printDetails;
    expect(d.hours, '9 AM - 8 PM');
    expect(d.technicianTitle, 'Technician');
  });

  testWidgets('the repair bill: the warranty typed is kept, the standard '
      'one is stored as standard', (tester) async {
    await open(tester, PaperKind.finalBill);
    await change(tester, 'warranty', '30 days on parts.');
    await save(tester);
    expect(store.settings.printDetails.warrantyText, '30 days on parts.');
    await change(tester, 'warranty', kStandardRepairWarranty);
    await save(tester);
    expect(store.settings.printDetails.warrantyText, isEmpty);
  });

  testWidgets('saving one paper keeps a change saved meanwhile to another', (
    tester,
  ) async {
    await open(tester, PaperKind.declaration);
    // Another phone saves a footer while this paper is open.
    await store.setPrintDetails(const PrintDetails(footer: 'From elsewhere'));
    await change(tester, 'purchase', 'I own this phone.');
    await save(tester);
    final d = store.settings.printDetails;
    expect(d.purchaseTerms, ['I own this phone.']);
    expect(d.footer, 'From elsewhere');
  });

  testWidgets('the watermark can be switched off', (tester) async {
    await open(tester, PaperKind.shared);
    await tester.tap(find.byKey(const Key('ppr-spot-watermark')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('print-watermark-on')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('print-watermark')), findsNothing);
    await tester.tap(find.byKey(const Key('ppr-sheet-done')));
    await tester.pumpAndSettle();
    await save(tester);
    expect(store.settings.printDetails.showWatermark, isFalse);
  });

  testWidgets('the logo is chosen, kept and removed', (tester) async {
    await open(tester, PaperKind.shared);
    expect(await store.loadLogo(), isNull);
    await tester.tap(find.byKey(const Key('ppr-spot-logo')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('print-logo-remove')), findsNothing);
    await tester.tap(find.byKey(const Key('print-logo-gallery')));
    await tester.pumpAndSettle();
    expect(await store.loadLogo(), _png);
    await tester.tap(find.byKey(const Key('ppr-spot-logo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('print-logo-remove')));
    await tester.pumpAndSettle();
    expect(await store.loadLogo(), isNull);
  });

  testWidgets('Cancel in a box leaves the paper as it was', (tester) async {
    await open(tester, PaperKind.bill);
    await tester.tap(find.byKey(const Key('ppr-spot-footer')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('print-footer')), 'Typo');
    await tester.tap(find.byKey(const Key('ppr-sheet-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Typo'), findsNothing);
    expect(saveOn(tester), isFalse);
  });

  testWidgets('Back with nothing changed just closes', (tester) async {
    await open(tester, PaperKind.bill);
    await tester.tap(find.byKey(const Key('ppr-back')));
    await tester.pumpAndSettle();
    expect(find.byType(PaperEditorPage), findsNothing);
  });

  testWidgets('Back after a change asks first: Keep editing stays, Throw '
      'away closes without saving', (tester) async {
    await open(tester, PaperKind.bill);
    await change(tester, 'footer', 'Come again');
    await tester.tap(find.byKey(const Key('ppr-back')));
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-no')));
    await tester.pumpAndSettle();
    expect(find.byType(PaperEditorPage), findsOneWidget);
    expect(find.text('Come again'), findsOneWidget);

    // The phone's own Back asks the same.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ppr-leave-yes')));
    await tester.pumpAndSettle();
    expect(find.byType(PaperEditorPage), findsNothing);
    expect(store.settings.printDetails.footer, isEmpty);
  });

  test('saving words equal to the standard keeps the lists on "standard"', () {
    final opened = PaperWords.of(const PrintDetails());
    final typed = opened.copyWith(
      invoice: '${kStandardInvoiceTerms.join('\n')}\n',
    );
    final d = typed.onto(const PrintDetails(), opened);
    expect(d.invoiceTerms, isNull);
    expect(d.serviceTerms, isNull);
  });
}
