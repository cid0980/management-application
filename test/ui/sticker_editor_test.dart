import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/printing/print_look_store.dart';
import 'package:fm_shop/domain/printing/sticker_layout.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/settings/sticker_editor.dart';
import 'package:fm_shop/ui/screens/settings/sticker_kinds.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PrintLookStore> _pump(
  WidgetTester tester, {
  Size screen = const Size(420, 1800),
  Widget page = const StickerEditorPage(),
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = screen;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final store = PrintLookStore(await SharedPreferences.getInstance());
  await tester.pumpWidget(
    ChangeNotifierProvider<PrintLookStore>.value(
      value: store,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: page),
      ),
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
  testWidgets('the page lists the three stickers', (tester) async {
    await _pump(tester, page: const StickerKindsPage());
    for (final u in StickerUse.values) {
      expect(find.byKey(Key('stk-kind-${u.name}')), findsOneWidget);
    }
    expect(find.text('Repair sticker'), findsOneWidget);
    expect(find.text('Ready design, not changed yet'), findsNWidgets(3));
  });

  testWidgets('the repair sticker offers the job\'s parts and saves apart', (
    tester,
  ) async {
    final store = await _pump(
      tester,
      page: const StickerEditorPage(use: StickerUse.repair),
    );
    await _tap(tester, const Key('stk-add'));
    expect(find.byKey(const Key('stk-add-customer')), findsOneWidget);
    expect(find.byKey(const Key('stk-add-due')), findsOneWidget);
    expect(find.byKey(const Key('stk-add-imei')), findsNothing);
    await _tap(tester, const Key('stk-add-customerPhone'));
    await _tap(tester, const Key('stk-save'));
    expect(store.stickerSavedFor(StickerUse.repair), isTrue);
    expect(store.stickerSaved, isFalse);
    expect(
      store.sticker(StickerUse.repair).items.map((i) => i.field),
      contains(StickerField.customerPhone),
    );
  });

  testWidgets('a logo part: how dark and which colours', (tester) async {
    await _pump(tester);
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-logo'));
    expect(find.byKey(const Key('stk-details')), findsOneWidget);
    await _tap(tester, const Key('stk-shade-2'));
    await _tap(tester, const Key('stk-invert-1'));
    final state = tester.state(find.byType(StickerEditorPage)) as dynamic;
    final logo = (state.draftForTest as StickerLayout).items.last;
    expect(logo.kind, StickerKind.logo);
    expect(logo.shade, 1);
    expect(logo.invert, isTrue);
  });

  testWidgets('the shop phone can have words before it', (tester) async {
    await _pump(tester);
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-shopPhone'));
    await _tap(tester, const Key('stk-phone-as-1'));
    final state = tester.state(find.byType(StickerEditorPage)) as dynamic;
    final phone = (state.draftForTest as StickerLayout).items.last;
    expect(phone.field, StickerField.shopPhone);
    expect(phone.text, 'Ph ');
  });

  testWidgets('nothing changes for others until Save for everyone', (
    tester,
  ) async {
    final store = await _pump(tester);
    expect(store.stickerSaved, isFalse);
    expect(find.byKey(const Key('stk-unsaved')), findsNothing);

    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-qr'));
    expect(find.byKey(const Key('stk-unsaved')), findsOneWidget);
    expect(find.byKey(const Key('stk-bar')), findsOneWidget);
    // Not yet in the shop's layout.
    expect(
      store.sticker().items.where((i) => i.kind == StickerKind.qr),
      isEmpty,
    );

    await _tap(tester, const Key('stk-save'));
    expect(store.stickerSaved, isTrue);
    expect(
      store.sticker().items.where((i) => i.kind == StickerKind.qr),
      hasLength(1),
    );
    expect(find.byKey(const Key('stk-unsaved')), findsNothing);
  });

  testWidgets('a part is dragged to a new place, and Undo puts it back', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-qr'));
    final state = tester.state(find.byType(StickerEditorPage));
    StickerItem qr() => ((state as dynamic).draftForTest as StickerLayout).items
        .lastWhere((i) => i.kind == StickerKind.qr);
    final before = qr();

    final canvas = find.byKey(const Key('stk-gestures'));
    final box = tester.getRect(canvas);
    // The QR sits in the middle of the sticker; drag it left.
    final g = await tester.startGesture(box.center);
    // Past the drag slop first, then the real move.
    for (var n = 0; n < 6; n++) {
      await g.moveBy(const Offset(-10, 0));
      await tester.pump();
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(qr().x, lessThan(before.x));
    expect(qr().y, closeTo(before.y, 0.01));

    await _tap(tester, const Key('stk-undo'));
    expect(qr().x, closeTo(before.x, 0.01));
  });

  testWidgets('a picked QR code can become a barcode holding the IMEI', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-qr'));
    await _tap(tester, const Key('stk-holds-1'));
    await _tap(tester, const Key('stk-code-0'));
    final state = tester.state(find.byType(StickerEditorPage));
    final last = ((state as dynamic).draftForTest as StickerLayout).items.last;
    expect(last.kind, StickerKind.barcode);
    expect(last.holds, CodeHolds.imei);
  });

  testWidgets('text is lined up and sized from the bar over it', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-price'));
    final state = tester.state(find.byType(StickerEditorPage));
    StickerItem price() =>
        ((state as dynamic).draftForTest as StickerLayout).items.last;
    final pt = price().fontPt;
    await _tap(tester, const Key('stk-center'));
    await _tap(tester, const Key('stk-bigger'));
    await _tap(tester, const Key('stk-bold'));
    expect(price().align, StickerAlign.center);
    expect(price().fontPt, pt + 1);
    expect(price().bold, isTrue);
  });

  testWidgets('a new sticker size keeps every part in its place', (
    tester,
  ) async {
    final store = await _pump(tester);
    await _tap(tester, const Key('stk-size-50x25'));
    await _tap(tester, const Key('stk-save'));
    expect(store.sticker().widthMm, 50);
    expect(store.sticker().heightMm, 25);
  });

  testWidgets('a part is dragged up and down too, not the page', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-qr'));
    // Back to the top, with room left to scroll the page down.
    await tester.drag(
      find.byKey(const Key('stk-scroll')),
      const Offset(0, 900),
    );
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(420, 900);
    await tester.pumpAndSettle();
    final state = tester.state(find.byType(StickerEditorPage));
    StickerItem qr() => ((state as dynamic).draftForTest as StickerLayout).items
        .lastWhere((i) => i.kind == StickerKind.qr);
    final before = qr();
    final page = tester.getRect(find.byKey(const Key('stk-gestures')));
    final g = await tester.startGesture(page.center);
    for (var n = 0; n < 5; n++) {
      await g.moveBy(const Offset(0, 8));
      await tester.pump();
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(qr().y, greaterThan(before.y));
    // The page did not scroll under the finger.
    expect(tester.getRect(find.byKey(const Key('stk-gestures'))), page);
  });
}
