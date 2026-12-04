import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/printing/documents.dart';
import 'package:fm_shop/data/printing/print_look_store.dart';
import 'package:fm_shop/data/printing/print_samples.dart';
import 'package:fm_shop/domain/printing/label_design.dart';
import 'package:fm_shop/domain/printing/print_look.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';

const _shop = ShopHeader(
  name: 'Sri Mobiles',
  address: '12 Gandhi Road, Puducherry',
  phone: '98765 43210',
  gstin: '34ABCDE1234F1Z5',
);

int _pages(List<int> bytes) =>
    RegExp(r'/Type\s*/Page(?![s\w])').allMatches(latin1.decode(bytes)).length;

void main() {
  setUpAll(() {
    usePrintFonts(
      base: pw.Font.ttf(
        File('assets/fonts/NotoSans-Regular.ttf')
            .readAsBytesSync()
            .buffer
            .asByteData(),
      ),
      bold: pw.Font.ttf(
        File('assets/fonts/NotoSans-Bold.ttf')
            .readAsBytesSync()
            .buffer
            .asByteData(),
      ),
    );
  });

  group('every paper builds in every design', () {
    for (final doc in PrintDoc.values) {
      for (var i = 0; i < kTemplatesPerDoc; i++) {
        test('${doc.name}, design $i', () async {
          final bytes = await samplePaperPdf(
            doc,
            _shop.copyWith(look: presetLook(doc, i)),
          );
          expect(ascii.decode(bytes.take(5).toList()), '%PDF-');
          expect(bytes.length, greaterThan(500));
        });
      }
    }
  });

  test('the sample declaration is one page in every design', () async {
    for (var i = 0; i < kTemplatesPerDoc; i++) {
      final bytes = await samplePaperPdf(
        PrintDoc.declaration,
        _shop.copyWith(look: presetLook(PrintDoc.declaration, i)),
      );
      expect(_pages(bytes), 1, reason: 'design $i');
    }
  });

  test('a design changes how the page looks, not its words', () async {
    final classic = await samplePaperPdf(
      PrintDoc.bill,
      _shop.copyWith(look: presetLook(PrintDoc.bill, 0)),
    );
    final blue = await samplePaperPdf(
      PrintDoc.bill,
      _shop.copyWith(look: presetLook(PrintDoc.bill, 1)),
    );
    expect(classic, isNot(blue));
  });

  test('turning the terms off leaves a bill without them', () async {
    final withTerms = await samplePaperPdf(
      PrintDoc.bill,
      _shop.copyWith(look: const PrintLook()),
    );
    final without = await samplePaperPdf(
      PrintDoc.bill,
      _shop.copyWith(look: const PrintLook(showTerms: false)),
    );
    expect(without.length, lessThan(withTerms.length));
  });

  test(
    'the purchase terms stay on a declaration whatever the design',
    () async {
      final a = await samplePaperPdf(
        PrintDoc.declaration,
        _shop.copyWith(look: const PrintLook()),
      );
      final b = await samplePaperPdf(
        PrintDoc.declaration,
        _shop.copyWith(look: const PrintLook(showTerms: false)),
      );
      expect(b.length, a.length);
    },
  );

  group('the sticker label builds', () {
    for (var i = 0; i < kLabelTemplates; i++) {
      test('design $i, one page per copy', () async {
        final bytes = await buildLabelPdf(
          number: 100245,
          title: 'Samsung A54',
          subtitle: 'Good',
          price: 18500,
          copies: 2,
          design: presetLabel(i),
          shopName: 'Sri Mobiles',
        );
        expect(_pages(bytes), 2);
      });
    }

    test('every size', () async {
      for (var s = 0; s < kLabelSizes.length; s++) {
        final bytes = await buildLabelPdf(
          number: 5,
          title: 'A very long phone name that cannot fit on a small sticker',
          price: 1,
          design: presetLabel(0).copyWith(size: s),
        );
        expect(_pages(bytes), 1);
      }
    });
  });

  group('kept on this phone only', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('a new phone starts with the first design for everything', () async {
      final store = PrintLookStore(await SharedPreferences.getInstance());
      for (final d in PrintDoc.values) {
        expect(store.chosen(d), 0);
        expect(store.current(d), presetLook(d, 0));
        expect(store.isEdited(d, 0), isFalse);
      }
      expect(store.labelChosen(), 0);
    });

    test('the choice and the changes are kept and read back', () async {
      final prefs = await SharedPreferences.getInstance();
      final store = PrintLookStore(prefs);
      await store.choose(PrintDoc.bill, 2);
      await store.save(
        PrintDoc.bill,
        2,
        store.lookOf(PrintDoc.bill, 2).copyWith(accent: 0xB91C1C),
      );
      // Another reading of the same phone file sees it.
      final again = PrintLookStore(prefs);
      expect(again.chosen(PrintDoc.bill), 2);
      expect(again.current(PrintDoc.bill).accent, 0xB91C1C);
      expect(again.isEdited(PrintDoc.bill, 2), isTrue);
      // The other papers are untouched.
      expect(again.chosen(PrintDoc.payslip), 0);
      await again.reset(PrintDoc.bill, 2);
      expect(again.current(PrintDoc.bill), presetLook(PrintDoc.bill, 2));
    });

    test('a damaged saved value falls back to the ready design', () async {
      SharedPreferences.setMockInitialValues({
        'print.look.bill.1': '{not json',
        'print.chosen.bill': 9,
        'print.label.design.0': '[]',
      });
      final store = PrintLookStore(await SharedPreferences.getInstance());
      expect(store.chosen(PrintDoc.bill), 0);
      expect(store.lookOf(PrintDoc.bill, 1), presetLook(PrintDoc.bill, 1));
      expect(store.labelOf(0).visible, presetLabel(0).visible);
    });

    test('label changes are kept per design', () async {
      final store = PrintLookStore(await SharedPreferences.getInstance());
      await store.chooseLabel(1);
      await store.saveLabel(1, store.labelOf(1).toggled(LabelPart.shop));
      expect(store.labelCurrent().shown, contains(LabelPart.shop));
      expect(store.labelOf(0).shown, isNot(contains(LabelPart.shop)));
      await store.resetLabel(1);
      expect(store.labelCurrent().shown, presetLabel(1).shown);
    });
  });
}
