// Owner, 2026-12-24: printing a record's sticker asks which of the four
// designs (the primary already picked) and how many copies.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/data/printing/print_look_store.dart';
import 'package:fm_shop/domain/printing/sticker_layout.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/label_print_sheet.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A page with one button that asks; what the sheet gave back lands in
/// [got] (a list, so "closed" is told apart from "not asked yet").
Future<PrintLookStore?> _pump(
  WidgetTester tester,
  List<LabelPrintChoice?> got, {
  bool withStore = true,
  Size screen = const Size(400, 900),
  Locale? locale,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final store = withStore
      ? PrintLookStore(await SharedPreferences.getInstance())
      : null;
  final app = MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: FilledButton(
            key: const Key('ask'),
            onPressed: () async =>
                got.add(await pickLabelPrint(context, StickerUse.repair)),
            child: const Text('Ask'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpWidget(
    store == null
        ? app
        : ChangeNotifierProvider<PrintLookStore>.value(
            value: store,
            child: app,
          ),
  );
  await tester.pumpAndSettle();
  return store;
}

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Print at once: the primary, one copy', (tester) async {
    final got = <LabelPrintChoice?>[];
    final store = await _pump(tester, got);
    await store!.setStickerPrimary(StickerUse.repair, 2);
    await _tap(tester, const Key('ask'));
    for (var i = 0; i < kStickerDesigns; i++) {
      expect(find.byKey(Key('lp-design-$i')), findsOneWidget);
    }
    expect(find.text('1 sticker'), findsOneWidget);
    await _tap(tester, const Key('lp-print'));
    expect(got.single!.design, 2);
    expect(got.single!.copies, 1);
  });

  testWidgets('another design and three copies', (tester) async {
    final got = <LabelPrintChoice?>[];
    await _pump(tester, got);
    await _tap(tester, const Key('ask'));
    await _tap(tester, const Key('lp-design-3'));
    await _tap(tester, const Key('lp-copies-more'));
    await _tap(tester, const Key('lp-copies-more'));
    expect(find.text('3 stickers, all with the same number'), findsOneWidget);
    await _tap(tester, const Key('lp-copies-less'));
    await _tap(tester, const Key('lp-copies-more'));
    await _tap(tester, const Key('lp-print'));
    expect(got.single!.design, 3);
    expect(got.single!.copies, 3);
  });

  testWidgets('copies stop at 1 and at 10', (tester) async {
    final got = <LabelPrintChoice?>[];
    await _pump(tester, got);
    await _tap(tester, const Key('ask'));
    await _tap(tester, const Key('lp-copies-less'));
    expect(find.text('1 sticker'), findsOneWidget);
    for (var i = 0; i < 12; i++) {
      await _tap(tester, const Key('lp-copies-more'));
    }
    expect(
      tester.widget<Text>(find.byKey(const Key('lp-copies'))).data,
      '${LabelPrintChoice.maxCopies}',
    );
  });

  testWidgets('Cancel prints nothing', (tester) async {
    final got = <LabelPrintChoice?>[];
    await _pump(tester, got);
    await _tap(tester, const Key('ask'));
    await _tap(tester, const Key('lp-cancel'));
    expect(got, [null]);
  });

  testWidgets('no shop designs loaded: the primary once, nothing asked', (
    tester,
  ) async {
    final got = <LabelPrintChoice?>[];
    await _pump(tester, got, withStore: false);
    await _tap(tester, const Key('ask'));
    expect(find.byKey(const Key('lp-print')), findsNothing);
    expect(got.single!.design, isNull);
    expect(got.single!.copies, 1);
  });

  for (final lang in ['ta', 'hi']) {
    testWidgets('the sheet fits a 360 wide phone: $lang', (tester) async {
      final got = <LabelPrintChoice?>[];
      await _pump(
        tester,
        got,
        screen: const Size(360, 740),
        locale: Locale(lang),
      );
      await _tap(tester, const Key('ask'));
      expect(find.byKey(const Key('lp-print')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
