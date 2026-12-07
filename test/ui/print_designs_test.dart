import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/printing/print_look_store.dart';
import 'package:fm_shop/domain/printing/label_design.dart';
import 'package:fm_shop/domain/printing/print_look.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/printing/pdf_preview.dart';
import 'package:fm_shop/ui/printing/print_sheet.dart';
import 'package:fm_shop/ui/screens/settings/print_designs.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PrintLookStore> pump(WidgetTester tester, Widget page) async {
  // No PDF drawing on the test machine: the cards show "No preview".
  pdfPagesOf = (_, _) async => [];
  pagePictureOf = (pdf, dpi) async {
    await pdf;
    return null;
  };
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(540, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
  final store = PrintLookStore(await SharedPreferences.getInstance());
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<PrintLookStore>.value(value: store),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: page,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('every paper is listed with the design it uses', (tester) async {
    await pump(tester, const PapersSection());
    for (final key in [
      'paper-bill',
      'paper-jobCard',
      'paper-finalBill',
      'paper-declaration',
      'paper-payslip',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget);
    }
    expect(find.text('Classic'), findsNWidgets(5));
    expect(find.textContaining('Everyone in this shop prints'), findsOneWidget);
  });

  testWidgets('pick a design, change it, go back to the original', (
    tester,
  ) async {
    final store = await pump(tester, const PapersSection());
    await tester.tap(find.byKey(const Key('paper-bill')));
    await tester.pumpAndSettle();

    // Four designs to pick from.
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(Key('design-pick-$i')), findsOneWidget);
    }
    await tester.tap(find.byKey(const Key('design-pick-1')));
    await tester.pumpAndSettle();
    expect(store.chosen(PrintDoc.bill), 1);
    expect(store.chosen(PrintDoc.payslip), 0);

    await tester.tap(find.byKey(const Key('design-colour-b91c1c')));
    await tester.pumpAndSettle();
    expect(store.current(PrintDoc.bill).accent, 0xB91C1C);
    expect(store.isEdited(PrintDoc.bill, 1), isTrue);

    await tester.tap(find.byKey(const Key('design-top-centered')));
    await tester.pumpAndSettle();
    expect(store.current(PrintDoc.bill).header, HeaderStyle.centered);

    await tester.scrollUntilVisible(
      find.byKey(const Key('design-terms')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('design-terms')));
    await tester.pumpAndSettle();
    expect(store.current(PrintDoc.bill).showTerms, isFalse);

    await tester.scrollUntilVisible(
      find.byKey(const Key('design-reset')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('design-reset')));
    await tester.pumpAndSettle();
    expect(store.current(PrintDoc.bill), presetLook(PrintDoc.bill, 1));
    expect(store.isEdited(PrintDoc.bill, 1), isFalse);
  });

  testWidgets('a pay slip has no terms switch', (tester) async {
    await pump(tester, const PapersSection());
    await tester.tap(find.byKey(const Key('paper-payslip')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('design-shaded')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byKey(const Key('design-terms')), findsNothing);
  });

  testWidgets('the sticker: choose what shows and move it', (tester) async {
    final store = await pump(tester, const LabelDesignSection());
    for (var i = 0; i < 4; i++) {
      expect(find.byKey(Key('label-design-$i')), findsOneWidget);
    }
    // The number switch cannot be turned off.
    final number = tester.widget<SwitchListTile>(
      find.byKey(const Key('label-show-number')),
    );
    expect(number.onChanged, isNull);

    await tester.tap(find.byKey(const Key('label-show-shop')));
    await tester.pumpAndSettle();
    expect(store.labelCurrent().shown, contains(LabelPart.shop));

    final before = store.labelCurrent().order.indexOf(LabelPart.price);
    await tester.tap(find.byKey(const Key('label-up-price')));
    await tester.pumpAndSettle();
    expect(store.labelCurrent().order.indexOf(LabelPart.price), before - 1);

    await tester.tap(find.byKey(const Key('label-size-1')));
    await tester.pumpAndSettle();
    expect(store.labelCurrent().size, 1);

    await tester.tap(find.byKey(const Key('label-design-2')));
    await tester.pumpAndSettle();
    expect(store.labelChosen(), 2);
    expect(store.labelEdited(2), isFalse);
  });

  testWidgets('a paper prints in the design chosen for it on this phone', (
    tester,
  ) async {
    final store = await pump(tester, const SizedBox());
    await store.choose(PrintDoc.bill, 3);
    await store.save(
      PrintDoc.bill,
      3,
      store.lookOf(PrintDoc.bill, 3).copyWith(margin: PageMargin.wide),
    );
    late BuildContext inside;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthState>.value(
            value: AuthState()
              ..signInLocally(email: 'o@shop.com', role: Role.admin),
          ),
          ChangeNotifierProvider<PrintLookStore>.value(value: store),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (c) {
              inside = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    final bill = await tester.runAsync(
      () => loadShopHeader(inside, PrintDoc.bill),
    );
    expect(bill!.look.accent, 0x000000);
    expect(bill.look.margin, PageMargin.wide);
    final slip = await tester.runAsync(
      () => loadShopHeader(inside, PrintDoc.payslip),
    );
    expect(slip!.look, presetLook(PrintDoc.payslip, 0));
    final none = await tester.runAsync(() => loadShopHeader(inside, null));
    expect(none!.look, const PrintLook());
  });

  testWidgets('any design can be opened full screen before it is chosen', (
    tester,
  ) async {
    await pump(tester, const PapersSection());
    await tester.tap(find.byKey(const Key('paper-bill')));
    await tester.pumpAndSettle();
    // The zoom button on design 2's card opens that design, not the chosen one.
    await tester.tap(find.byKey(const Key('design-zoom-2')));
    await tester.pumpAndSettle();
    expect(find.byType(PdfPreviewPage), findsOneWidget);
    expect(find.textContaining('Bill - Compact'), findsOneWidget);
    await tester.tap(find.byKey(const Key('preview-close')));
    await tester.pumpAndSettle();
    expect(find.byType(PdfPreviewPage), findsNothing);

    await tester.scrollUntilVisible(
      find.byKey(const Key('design-preview')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('design-preview')));
    await tester.pumpAndSettle();
    expect(find.byType(PdfPreviewPage), findsOneWidget);
    expect(find.textContaining('Bill - Classic'), findsOneWidget);
  });

  testWidgets('the sticker can be opened full screen', (tester) async {
    await pump(tester, const LabelDesignSection());
    await tester.tap(find.byKey(const Key('label-zoom')));
    await tester.pumpAndSettle();
    expect(find.byType(PdfPreviewPage), findsOneWidget);
  });

  testWidgets('the print sheet has a Preview button before Print', (
    tester,
  ) async {
    final store = await pump(tester, const SizedBox());
    late BuildContext inside;
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthState>.value(
            value: AuthState()
              ..signInLocally(email: 'o@shop.com', role: Role.admin),
          ),
          ChangeNotifierProvider<PrintLookStore>.value(value: store),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (c) {
              inside = c;
              return const Scaffold(body: SizedBox());
            },
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      showPrintSheet(
        inside,
        title: 'Bill',
        fileName: 'bill',
        paper: PrintDoc.bill,
        build: (shop, _) async => Uint8List(4),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('print-preview')), findsOneWidget);
    expect(find.byKey(const Key('print-now')), findsOneWidget);
    await tester.tap(find.byKey(const Key('print-preview')));
    await tester.pumpAndSettle();
    expect(find.byType(PdfPreviewPage), findsOneWidget);
  });
}
