import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/data/printing/label_printer_prefs.dart';
import 'package:fm_shop/data/printing/print_look_store.dart';
import 'package:fm_shop/data/printing/sticker_render.dart';
import 'package:fm_shop/data/printing/system_print_server.dart';
import 'package:fm_shop/domain/printing/sticker_layout.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PrintLookStore> _store() async {
  SharedPreferences.setMockInitialValues({});
  return PrintLookStore(await SharedPreferences.getInstance());
}

Future<LabelPrinterPrefs> _prefs() async {
  final prefs = LabelPrinterPrefs();
  await prefs.setPrinter(address: 'AA:BB', name: 'XP-P323B');
  return prefs;
}

const _phonePart = StickerItem(
  id: 'ph',
  kind: StickerKind.field,
  field: StickerField.shopPhone,
  text: 'Ph ',
  x: 1,
  y: 1,
  w: 30,
  h: 4,
);

const _logoPart = StickerItem(
  id: 'lg',
  kind: StickerKind.logo,
  x: 1,
  y: 6,
  w: 12,
  h: 12,
  shade: 1,
  invert: true,
);

/// A 4 x 4 black PNG.
Future<Uint8List> _blackPng() async {
  final rec = ui.PictureRecorder();
  Canvas(rec).drawRect(
    const Rect.fromLTWH(0, 0, 4, 4),
    Paint()..color = const Color(0xFF000000),
  );
  final img = await rec.endRecording().toImage(4, 4);
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('one design per kind of sticker', () {
    test('a repair starts from its own ready design', () async {
      final store = await _store();
      final repair = store.sticker(StickerUse.repair);
      expect(repair.items.map((i) => i.field), contains(StickerField.customer));
      expect(store.stickerSavedFor(StickerUse.repair), isFalse);
    });

    test('second-hand prints the old shared design until changed', () async {
      final store = await _store();
      final shared = StickerLayout.standard(50, 25);
      await store.saveSticker(shared, use: StickerUse.secondHand);
      expect(store.sticker(StickerUse.secondHand).widthMm, 50);
      // The product sticker is its own.
      expect(store.stickerSaved, isFalse);
    });

    test('changing the product sticker leaves second-hand as it was', () async {
      final store = await _store();
      final before = store.sticker(StickerUse.secondHand).encode();
      await store.saveSticker(StickerLayout.standard(58, 40));
      expect(store.sticker().widthMm, 58);
      expect(store.sticker(StickerUse.secondHand).encode(), before);
    });

    test('each kind is saved apart, with its own date', () async {
      final store = await _store();
      final at = DateTime(2026, 12, 15, 10);
      await store.saveSticker(
        StickerLayout.standardRepair(40, 30),
        use: StickerUse.repair,
        now: at,
      );
      expect(store.sticker(StickerUse.repair).widthMm, 40);
      expect(store.stickerSavedAt(StickerUse.repair), at);
      expect(store.stickerSavedAt(), isNull);
    });
  });

  group('what a sticker is filled with', () {
    test('the shop phone with what goes before it', () {
      const d = StickerData(number: 1, shopPhone: '98765 43210');
      expect(d.textOf(_phonePart), 'Ph 98765 43210');
      expect(const StickerData(number: 1).textOf(_phonePart), '');
    });

    test('a repair job', () {
      final d = StickerData.sampleFor(StickerUse.repair);
      String of(StickerField f) => d.textOf(
        StickerItem(
          id: 'x',
          kind: StickerKind.field,
          field: f,
          x: 0,
          y: 0,
          w: 1,
          h: 1,
        ),
      );
      expect(of(StickerField.customer), 'Ravi K');
      expect(of(StickerField.device), 'Redmi Note 12');
      expect(of(StickerField.due), '17/12/2026');
    });

    test('a logo part and the phone lead survive saving', () {
      final layout = StickerLayout.standard()
          .added(_phonePart)
          .added(_logoPart);
      final back = StickerLayout.decode(layout.encode())!;
      final logo = back.byId('lg')!;
      expect(logo.kind, StickerKind.logo);
      expect(logo.shade, 1);
      expect(logo.invert, isTrue);
      expect(back.byId('ph')!.text, 'Ph ');
    });

    test('each sticker offers its own parts', () {
      expect(
        stickerFieldsFor(StickerUse.product),
        isNot(contains(StickerField.imei)),
      );
      expect(
        stickerFieldsFor(StickerUse.secondHand),
        contains(StickerField.grade),
      );
      expect(stickerFieldsFor(StickerUse.repair), contains(StickerField.due));
      for (final u in StickerUse.values) {
        expect(stickerFieldsFor(u), contains(StickerField.shopPhone));
      }
    });
  });

  group('printing', () {
    test('a label prints with its own kind\'s sticker', () async {
      final bt = RecordingPrintServer();
      final printer = ShopPrintServer(
        prefs: await _prefs(),
        bluetooth: bt,
        sticker: (use) => use == StickerUse.repair
            ? StickerLayout.standardRepair(40, 30)
            : StickerLayout.standard(50, 25),
      );
      await printer.printLabel(
        const LabelPrintJob(number: 1, title: 'x', use: StickerUse.repair),
      );
      await printer.printLabel(const LabelPrintJob(number: 2, title: 'y'));
      expect(bt.jobs[0].layout.widthMm, 40);
      expect(bt.jobs[1].layout.widthMm, 50);
    });

    test('a design the job carries is the one printed', () async {
      final bt = RecordingPrintServer();
      final printer = ShopPrintServer(
        prefs: await _prefs(),
        bluetooth: bt,
        sticker: (_) => StickerLayout.standard(50, 25),
      );
      await printer.printLabel(
        LabelPrintJob(
          number: 1,
          title: 'x',
          sticker: StickerLayout.standard(58, 40),
        ),
      );
      expect(bt.jobs.single.layout.widthMm, 58);
    });

    test('shop phone and logo are fetched only when shown, once', () async {
      final bt = RecordingPrintServer();
      var phoneAsks = 0, logoAsks = 0;
      var layout = StickerLayout.standard(50, 25);
      final logo = Uint8List.fromList([1, 2, 3]);
      final printer = ShopPrintServer(
        prefs: await _prefs(),
        bluetooth: bt,
        sticker: (_) => layout,
        loadShopPhone: () async {
          phoneAsks++;
          return '98765 43210';
        },
        loadLogo: () async {
          logoAsks++;
          return logo;
        },
      );
      await printer.printLabel(const LabelPrintJob(number: 1, title: 'x'));
      expect((phoneAsks, logoAsks), (0, 0));

      layout = layout.added(_phonePart).added(_logoPart);
      await printer.printLabel(const LabelPrintJob(number: 2, title: 'x'));
      await printer.printLabel(const LabelPrintJob(number: 3, title: 'x'));
      expect((phoneAsks, logoAsks), (1, 1));
      expect(bt.jobs.last.data().shopPhone, '98765 43210');
      expect(bt.jobs.last.data().logo, logo);
    });

    test('no internet for the phone number: the label still prints', () async {
      final bt = RecordingPrintServer();
      final printer = ShopPrintServer(
        prefs: await _prefs(),
        bluetooth: bt,
        sticker: (_) => StickerLayout.standard().added(_phonePart),
        loadShopPhone: () async => throw Exception('offline'),
      );
      final r = await printer.printLabel(
        const LabelPrintJob(number: 1, title: 'x'),
      );
      expect(r.sent, isTrue);
      expect(bt.jobs.single.data().shopPhone, '');
    });

    // Page prints ask for the shop's phone and logo; test prints do not. On
    // a slow line the ask never ended and the page sat on "Printing…"
    // (owner, 2026-12-24).
    testWidgets('a phone number or logo that never comes: the label prints '
        'anyway, soon', (tester) async {
      final bt = RecordingPrintServer();
      final printer = ShopPrintServer(
        prefs: await _prefs(),
        bluetooth: bt,
        sticker: (_) =>
            StickerLayout.standard().added(_phonePart).added(_logoPart),
        loadShopPhone: () => Completer<String>().future,
        loadLogo: () => Completer<Uint8List?>().future,
      );
      PrintResult? r;
      unawaited(
        printer
            .printLabel(const LabelPrintJob(number: 1, title: 'x'))
            .then((v) => r = v),
      );
      await tester.pump(kShopBitsWait * 2 + const Duration(seconds: 1));
      expect(r?.sent, isTrue);
      expect(bt.jobs.single.number, 1);
      expect(bt.jobs.single.data().shopPhone, '');
    });
  });

  testWidgets('the logo prints as black dots, white on black turned over', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final png = await _blackPng();
      int blackIn(StickerBitmap b) {
        var n = 0;
        for (var y = 6 * 8; y < 18 * 8; y++) {
          for (var x = 8; x < 13 * 8; x++) {
            if (b.isBlack(x, y)) n++;
          }
        }
        return n;
      }

      final plain = StickerLayout(
        widthMm: 20,
        heightMm: 20,
        items: [_logoPart.copyWith(shade: 0, invert: false)],
      );
      final data = const StickerData(number: 1).withLogo(png);
      final black = await renderSticker(plain, data);
      final white = await renderSticker(
        plain.replaced(plain.items.single.copyWith(invert: true)),
        data,
      );
      final none = await renderSticker(plain, const StickerData(number: 1));
      expect(blackIn(black), greaterThan(80 * 80));
      expect(blackIn(white), lessThan(100));
      expect(blackIn(none), 0);
    });
  });
}
