import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/printing/print_look_store.dart';
import 'package:fm_shop/domain/printing/sticker_layout.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/settings/sticker_editor.dart';
import 'package:fm_shop/ui/screens/settings/sticker_kinds.dart';
import 'package:fm_shop/ui/widgets/field_help.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PrintLookStore> _pump(
  WidgetTester tester, {
  Size screen = const Size(420, 1800),
  Widget page = const StickerEditorPage(),
  Locale? locale,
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
        locale: locale,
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
    // Everything the job's page shows can go on, and nothing of a phone
    // the shop is selling.
    expect(find.byKey(const Key('stk-add-imei')), findsOneWidget);
    expect(find.byKey(const Key('stk-add-estimate')), findsOneWidget);
    expect(find.byKey(const Key('stk-add-ram')), findsNothing);
    await _tap(tester, const Key('stk-add-customerPhone'));
    await _tap(tester, const Key('stk-save'));
    expect(store.stickerSavedFor(StickerUse.repair), isTrue);
    expect(store.stickerSaved, isFalse);
    expect(
      store.sticker(StickerUse.repair).items.map((i) => i.field),
      contains(StickerField.customerPhone),
    );
  });

  testWidgets('writing can take more lines without getting bigger', (
    tester,
  ) async {
    await _pump(tester, page: const StickerEditorPage(use: StickerUse.repair));
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-problem'));
    final state = tester.state(find.byType(StickerEditorPage)) as dynamic;
    StickerItem part() => (state.draftForTest as StickerLayout).items.last;
    // A fault is often long: it starts with room for two.
    expect(stickerLinesOf(part()), 2);
    expect(part().fontPt, 9);
    await _tap(tester, const Key('stk-lines-2'));
    expect(stickerLinesOf(part()), 3);
    expect(part().fontPt, 9);
    // All of it stays on the sticker.
    final layout = state.draftForTest as StickerLayout;
    expect(part().y + part().h, lessThanOrEqualTo(layout.heightMm + 0.01));
    await _tap(tester, const Key('stk-lines-0'));
    expect(stickerLinesOf(part()), 1);
    expect(part().fontPt, 9);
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
    await _tap(tester, const Key('stk-tab-size'));
    await _tap(tester, const Key('stk-size-50x25'));
    await _tap(tester, const Key('stk-save'));
    expect(store.sticker().widthMm, 50);
    expect(store.sticker().heightMm, 25);
  });

  testWidgets('the arrows move the picked part half a millimetre', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-qr'));
    final state = tester.state(find.byType(StickerEditorPage)) as dynamic;
    StickerItem qr() => (state.draftForTest as StickerLayout).items.lastWhere(
      (i) => i.kind == StickerKind.qr,
    );
    final before = qr();
    await _tap(tester, const Key('stk-nudge-right'));
    await _tap(tester, const Key('stk-nudge-right'));
    await _tap(tester, const Key('stk-nudge-up'));
    expect(qr().x, closeTo(before.x + 1.0, 1e-9));
    expect(qr().y, closeTo(before.y - 0.5, 1e-9));
    await _tap(tester, const Key('stk-undo'));
    expect(qr().y, closeTo(before.y, 1e-9));
  });

  // Owner, 2026-12-30: the sticker stayed on top and the settings hid under
  // it. The whole page scrolls; a small sticker shows once it is off the top
  // (28 Dec: a change must be seen while it is made).
  testWidgets('the page scrolls as one, with a small sticker once the big '
      'one is off the top', (tester) async {
    await _pump(tester);
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-price'));
    tester.view.physicalSize = const Size(420, 900);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('stk-small')), findsNothing);
    final before = tester.getRect(find.byKey(const Key('stk-canvas')));
    final page = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const Key('stk-scroll')),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    page.jumpTo(100);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(const Key('stk-canvas'))).top,
      closeTo(before.top - 100, 0.1),
    );
    page.jumpTo(page.maxScrollExtent);
    await tester.pumpAndSettle();
    final small = find.byKey(const Key('stk-small'));
    expect(small, findsOneWidget);
    expect(tester.getSize(small).height, lessThan(80));
    await tester.tap(small);
    await tester.pumpAndSettle();
    expect(small, findsNothing);
    expect(tester.getRect(find.byKey(const Key('stk-canvas'))), before);
  });

  group('parts over each other (owner, 2026-12-30)', () {
    // The price with the barcode added over it.
    Future<(dynamic, StickerItem, StickerItem, Offset Function(double, double))>
    overlap(WidgetTester tester) async {
      await _pump(tester);
      await _tap(tester, const Key('stk-add'));
      await _tap(tester, const Key('stk-add-price'));
      await _tap(tester, const Key('stk-add'));
      await _tap(tester, const Key('stk-add-barcode'));
      final state = tester.state(find.byType(StickerEditorPage)) as dynamic;
      final layout = state.draftForTest as StickerLayout;
      final canvas = tester.getRect(find.byKey(const Key('stk-canvas')));
      final [price, code] = layout.items.sublist(layout.items.length - 2);
      return (
        state,
        price,
        code,
        (double x, double y) =>
            canvas.topLeft +
            Offset(
              x * canvas.width / layout.widthMm,
              y * canvas.height / layout.heightMm,
            ),
      );
    }

    testWidgets('a second tap reaches the part below, and their names pick '
        'one', (tester) async {
      final (state, price, code, at) = await overlap(tester);
      // The barcode is picked (just added). A tap on the price under it.
      final on = at(price.x + 2, price.y + price.h / 2);
      await tester.tapAt(on);
      await tester.pumpAndSettle();
      for (var n = 0; n < 4 && state.pickedForTest != price.id; n++) {
        await tester.tapAt(on);
        await tester.pumpAndSettle();
      }
      expect(state.pickedForTest, price.id);
      // The names sit side by side.
      expect(
        tester.getRect(find.byKey(Key('stk-under-${code.id}'))).top,
        tester.getRect(find.byKey(Key('stk-under-${price.id}'))).top,
      );
      await _tap(tester, Key('stk-under-${code.id}'));
      expect(state.pickedForTest, code.id);
      await _tap(tester, Key('stk-under-${price.id}'));
      expect(state.pickedForTest, price.id);
      // Picked, it is dragged from under the barcode.
      final g = await tester.startGesture(on);
      for (var n = 0; n < 6; n++) {
        await g.moveBy(const Offset(0, -10));
        await tester.pump();
      }
      await g.up();
      await tester.pumpAndSettle();
      final layout = state.draftForTest as StickerLayout;
      expect(layout.byId(price.id)!.y, lessThan(price.y));
      expect(layout.byId(code.id)!.y, code.y);
    });

    testWidgets('the bar is above the sticker, never over it', (tester) async {
      await overlap(tester);
      expect(
        tester.getRect(find.byKey(const Key('stk-bar'))).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byKey(const Key('stk-canvas'))).top,
        ),
      );
    });
  });

  testWidgets('writing has a frame as wide as its letters, and keeps its room '
      'when it is made bigger', (tester) async {
    await _pump(tester);
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-price'));
    final state = tester.state(find.byType(StickerEditorPage)) as dynamic;
    StickerItem price() => (state.draftForTest as StickerLayout).items.last;
    final before = price();
    final seen = state.seenForTest(before) as Rect;
    expect(seen.width, lessThan(before.w * 0.8));
    expect(seen.left, before.x);
    // The bottom right corner of the frame, dragged out.
    final layout = state.draftForTest as StickerLayout;
    final canvas = tester.getRect(find.byKey(const Key('stk-canvas')));
    final px = canvas.width / layout.widthMm;
    final g = await tester.startGesture(canvas.topLeft + seen.bottomRight * px);
    for (var n = 0; n < 6; n++) {
      await g.moveBy(const Offset(8, 2));
      await tester.pump();
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(price().fontPt, greaterThan(before.fontPt));
    expect(price().w, greaterThanOrEqualTo(before.w));
    expect(price().x, closeTo(before.x, 0.01));
    expect((state.seenForTest(price()) as Rect).width, greaterThan(seen.width));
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

  testWidgets('a part inside a border is picked and dragged, not the border', (
    tester,
  ) async {
    await _pump(tester);
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-qr'));
    // The border goes on last, so it is the top layer, all round the QR.
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-box'));
    final state = tester.state(find.byType(StickerEditorPage)) as dynamic;
    StickerItem part(StickerKind k) => (state.draftForTest as StickerLayout)
        .items
        .lastWhere((i) => i.kind == k);
    final canvas = tester.getRect(find.byKey(const Key('stk-canvas')));
    final layout = state.draftForTest as StickerLayout;
    Offset at(double x, double y) =>
        canvas.topLeft +
        Offset(
          x * canvas.width / layout.widthMm,
          y * canvas.height / layout.heightMm,
        );

    // The border was just added, so it is the picked part. The QR inside
    // it is tapped to pick it, then dragged (only the picked part moves).
    final box = part(StickerKind.box), qr = part(StickerKind.qr);
    await tester.tapAt(canvas.center);
    await tester.pumpAndSettle();
    expect(state.pickedForTest, qr.id);
    final g = await tester.startGesture(canvas.center);
    for (var n = 0; n < 6; n++) {
      await g.moveBy(const Offset(-10, 0));
      await tester.pump();
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(part(StickerKind.qr).x, lessThan(qr.x));
    expect(part(StickerKind.box).x, box.x);
    expect(state.pickedForTest, part(StickerKind.qr).id);

    // Its line still picks the border (the bottom one: the dark bar of the
    // picked part floats over the top).
    await tester.tapAt(at(box.x + box.w * 0.6, box.y + box.h));
    await tester.pumpAndSettle();
    expect(state.pickedForTest, box.id);
    // And a tap on the part inside picks that part again.
    final q = part(StickerKind.qr);
    await tester.tapAt(at(q.x + q.w / 2, q.y + q.h / 2));
    await tester.pumpAndSettle();
    expect(state.pickedForTest, q.id);
  });

  testWidgets('RAM and storage go on the second-hand sticker, with or '
      'without their names', (tester) async {
    final store = await _pump(
      tester,
      page: const StickerEditorPage(use: StickerUse.secondHand),
    );
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-storage'));
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-ram'));
    final state = tester.state(find.byType(StickerEditorPage)) as dynamic;
    StickerItem last() => (state.draftForTest as StickerLayout).items.last;
    expect(last().field, StickerField.ram);
    expect(last().text, 'RAM ');
    await _tap(tester, const Key('stk-lead-0'));
    expect(last().text, '');
    await _tap(tester, const Key('stk-save'));
    expect(
      store.sticker(StickerUse.secondHand).items.map((i) => i.field),
      containsAll([StickerField.storage, StickerField.ram]),
    );
  });

  testWidgets('a lock code says that anyone can read it', (tester) async {
    await _pump(tester, page: const StickerEditorPage(use: StickerUse.repair));
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-lock'));
    expect(find.textContaining('Anyone who sees the sticker'), findsOneWidget);
  });

  for (final lang in ['ta', 'hi']) {
    for (final use in [StickerUse.secondHand, StickerUse.repair]) {
      testWidgets('every part fits a 360 wide phone: $lang ${use.name}', (
        tester,
      ) async {
        await _pump(
          tester,
          screen: const Size(360, 2600),
          page: StickerEditorPage(use: use),
          locale: Locale(lang),
        );
        for (final f in stickerMoreFieldsFor(use)) {
          await _tap(tester, const Key('stk-add'));
          await _tap(tester, Key('stk-add-${f.name}'));
          expect(tester.takeException(), isNull, reason: f.name);
        }
      });
    }
  }

  testWidgets('several lines, across and up and down, stay together', (
    tester,
  ) async {
    final store = await _pump(tester);
    final had = store.sticker().items.length;
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-line'));
    await _tap(tester, const Key('stk-thick-2'));
    await _tap(tester, const Key('stk-line-down'));
    await _tap(tester, const Key('stk-line-across'));
    // From the sheet too: not on top of the lines already there.
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-line'));
    await _tap(tester, const Key('stk-save'));
    final all = store.sticker().items;
    final lines = all.where((i) => i.kind == StickerKind.line).toList();
    expect(all, hasLength(had + 4));
    expect(lines.map((l) => l.across), [true, false, true, true]);
    expect(lines.where((l) => l.across).map((l) => l.y).toSet(), hasLength(3));
    // Another line looks like the one it was added beside.
    expect(lines[1].thickMm, 0.8);
  });

  for (final lang in ['ta', 'hi']) {
    testWidgets('the line buttons fit a 360 wide phone: $lang', (tester) async {
      await _pump(tester, screen: const Size(360, 2600), locale: Locale(lang));
      await _tap(tester, const Key('stk-add'));
      await _tap(tester, const Key('stk-add-line'));
      expect(find.byKey(const Key('stk-line-down')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  // Owner, 2026-12-24: four designs for each sticker, one the primary.
  testWidgets('the editor opens the primary, and each design saves apart', (
    tester,
  ) async {
    final store = await _pump(
      tester,
      page: const StickerEditorPage(use: StickerUse.repair),
    );
    await _tap(tester, const Key('stk-tab-designs'));
    for (var i = 0; i < kStickerDesigns; i++) {
      expect(find.byKey(Key('stk-design-$i')), findsOneWidget);
    }
    expect(find.text('Primary'), findsOneWidget);
    expect(find.byKey(const Key('stk-make-primary')), findsNothing);
    final first = store.sticker(StickerUse.repair).encode();

    await _tap(tester, const Key('stk-tab-designs'));
    await _tap(tester, const Key('stk-design-2'));
    expect(find.byKey(const Key('stk-make-primary')), findsOneWidget);
    // What that means is behind the mark, not on the page.
    final note = find.textContaining(
      'This one prints only when you pick it. Design 1 is the primary.',
    );
    expect(note, findsNothing);
    await tester.tap(find.byType(HelpButton).first);
    await tester.pumpAndSettle();
    expect(note, findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await _tap(tester, const Key('stk-tab-parts'));
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-customerPhone'));
    await _tap(tester, const Key('stk-save'));
    expect(store.stickerSavedFor(StickerUse.repair, design: 2), isTrue);
    expect(store.stickerSavedFor(StickerUse.repair), isFalse);
    // Design 1 still prints.
    expect(store.sticker(StickerUse.repair).encode(), first);

    await _tap(tester, const Key('stk-tab-designs'));
    await _tap(tester, const Key('stk-make-primary'));
    expect(store.stickerPrimary(StickerUse.repair), 2);
    expect(
      store.sticker(StickerUse.repair).items.map((i) => i.field),
      contains(StickerField.customerPhone),
    );
    expect(find.byKey(const Key('stk-make-primary')), findsNothing);
  });

  testWidgets('opening another design with changes asks first', (tester) async {
    final store = await _pump(tester);
    await _tap(tester, const Key('stk-add'));
    await _tap(tester, const Key('stk-add-qr'));
    await _tap(tester, const Key('stk-tab-designs'));
    await _tap(tester, const Key('stk-design-1'));
    expect(find.text('Open another design without saving?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('stk-unsaved')), findsOneWidget);
    await _tap(tester, const Key('stk-tab-designs'));
    await _tap(tester, const Key('stk-design-1'));
    await tester.tap(find.text('Throw away changes'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('stk-unsaved')), findsNothing);
    expect(find.byKey(const Key('stk-make-primary')), findsOneWidget);
    expect(store.stickerSaved, isFalse);
  });

  // Owner, 2026-12-30: look L1, and the test print must not get lost.
  testWidgets('the test print is under every key, and a tap on a part of the '
      'sticker opens the parts', (tester) async {
    await _pump(tester);
    for (final tab in ['size', 'designs', 'parts']) {
      await _tap(tester, Key('stk-tab-$tab'));
      expect(find.byKey(const Key('stk-test')), findsOneWidget, reason: tab);
      expect(find.text('Test print'), findsOneWidget, reason: tab);
    }
    await _tap(tester, const Key('stk-tab-size'));
    expect(find.byKey(const Key('stk-layers')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('stk-canvas')));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.byKey(const Key('stk-canvas'))));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('stk-details')), findsOneWidget);
    expect(find.byKey(const Key('stk-layers')), findsOneWidget);
  });

  testWidgets('the sticker list says which design prints', (tester) async {
    final store = await _pump(tester, page: const StickerKindsPage());
    expect(find.text('Prints design 1 of 4'), findsNWidgets(3));
    await store.setStickerPrimary(StickerUse.secondHand, 3);
    await tester.pumpAndSettle();
    expect(find.text('Prints design 4 of 4'), findsOneWidget);
  });

  // Owner, 2026-12-28: after opening Design 2 or 3 of the repair sticker
  // the page would not scroll: its parts fill the sticker, and a swipe on
  // any part moved that part instead of the page.
  testWidgets('a swipe on a part that is not picked moves nothing', (
    tester,
  ) async {
    await _pump(
      tester,
      screen: const Size(420, 700),
      page: const StickerEditorPage(use: StickerUse.repair),
    );
    await _tap(tester, const Key('stk-tab-designs'));
    await _tap(tester, const Key('stk-design-2'));
    await _tap(tester, const Key('stk-tab-parts'));
    final state = tester.state(find.byType(StickerEditorPage)) as dynamic;
    expect(state.pickedForTest, isNull);
    final before = (state.draftForTest as StickerLayout).encode();
    final sticker = tester.getRect(find.byKey(const Key('stk-canvas')));
    final g = await tester.startGesture(sticker.center);
    for (var n = 0; n < 8; n++) {
      await g.moveBy(const Offset(0, -20));
      await tester.pump();
    }
    await g.up();
    await tester.pumpAndSettle();
    // Nothing moved and nothing to save; the page went up with the finger.
    expect((state.draftForTest as StickerLayout).encode(), before);
    expect(find.byKey(const Key('stk-unsaved')), findsNothing);
    expect(
      tester.getRect(find.byKey(const Key('stk-canvas'))).top,
      lessThan(sticker.top),
    );
    // Tapped where the sticker is now, the part under the finger is picked.
    await tester.tapAt(
      tester
          .getRect(find.byKey(const Key('stk-canvas')))
          .bottomCenter
          .translate(0, -30),
    );
    await tester.pumpAndSettle();
    expect(state.pickedForTest, isNotNull);
  });
}
