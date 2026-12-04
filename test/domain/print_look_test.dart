import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/printing/label_design.dart';
import 'package:fm_shop/domain/printing/print_look.dart';
import 'package:fm_shop/domain/printing/tspl.dart';

void main() {
  group('paper designs', () {
    test('every paper has four different ready designs', () {
      for (final doc in PrintDoc.values) {
        final looks = {
          for (var i = 0; i < kTemplatesPerDoc; i++) presetLook(doc, i),
        };
        expect(looks.length, kTemplatesPerDoc, reason: doc.name);
      }
      expect(kTemplateNames.length, kTemplatesPerDoc);
    });

    test('the black and white design has no colour and no shading', () {
      final plain = presetLook(PrintDoc.bill, 3);
      expect(plain.accent, 0x000000);
      expect(plain.shaded, isFalse);
    });

    test('a look survives being saved and read back', () {
      const look = PrintLook(
        accent: 0x1D4ED8,
        header: HeaderStyle.band,
        margin: PageMargin.wide,
        showLogo: false,
        showTerms: false,
        showWatermark: false,
        shaded: false,
      );
      expect(PrintLook.fromMap(look.toMap(), const PrintLook()), look);
    });

    test('missing or odd values fall back to the ready design', () {
      const base = PrintLook(accent: 0x7C2D12, header: HeaderStyle.simple);
      final got = PrintLook.fromMap({
        'header': 'nonsense',
        'margin': 7,
        'logo': 'yes',
      }, base);
      expect(got.accent, base.accent);
      expect(got.header, HeaderStyle.simple);
      expect(got.margin, base.margin);
      expect(got.showLogo, base.showLogo);
    });
  });

  group('the sticker label', () {
    test('four ready designs, all with the number', () {
      for (var i = 0; i < kLabelTemplates; i++) {
        expect(presetLabel(i).visible, contains(LabelPart.number));
      }
      expect(kLabelTemplateNames.length, kLabelTemplates);
    });

    test('the number cannot be hidden', () {
      final d = presetLabel(0).toggled(LabelPart.number);
      expect(d.visible, contains(LabelPart.number));
    });

    test('a part can be hidden and shown again', () {
      final off = presetLabel(0).toggled(LabelPart.price);
      expect(off.visible, isNot(contains(LabelPart.price)));
      expect(off.toggled(LabelPart.price).visible, contains(LabelPart.price));
    });

    test('a part moves one place; the ends do not move off the list', () {
      final d = presetLabel(0);
      final i = d.order.indexOf(LabelPart.barcode);
      expect(
        d.moved(LabelPart.barcode, -1).order.indexOf(LabelPart.barcode),
        i - 1,
      );
      expect(d.moved(d.order.first, -1).order, d.order);
      expect(d.moved(d.order.last, 1).order, d.order);
    });

    test('a saved design reads back, and parts added later are kept', () {
      final saved = presetLabel(1).moved(LabelPart.price, 1).toMap();
      (saved['order'] as List).remove('shop');
      final got = LabelDesign.fromMap(saved, presetLabel(0));
      expect(got.order.length, LabelPart.values.length);
      expect(got.order.last, LabelPart.shop);
      expect(got.bigText, isTrue);
    });
  });

  group('the sticker on a Bluetooth printer', () {
    test('the standard layout is unchanged without a design', () {
      final a = tsplLabel(number: 5, title: 'Phone', price: 100);
      expect(a, contains('BARCODE'));
    });

    test('follows the order the shop chose', () {
      final out = tsplLabel(
        number: 7,
        title: 'Galaxy',
        subtitle: 'Good',
        price: 1500,
        design: presetLabel(1),
        shopName: 'Sri Mobiles',
      );
      // Big price design: name, price, then the barcode.
      expect(out.indexOf('Galaxy'), lessThan(out.indexOf('Rs.1,500')));
      expect(out.indexOf('Rs.1,500'), lessThan(out.indexOf('BARCODE')));
      expect(out, isNot(contains('Sri Mobiles')));
      expect(out, contains('"7"'));
    });

    test('a hidden part is not printed; the barcode of the number stays', () {
      final out = tsplLabel(
        number: 9,
        title: 'Galaxy',
        price: 1500,
        design: presetLabel(2),
      );
      expect(out, isNot(contains('Galaxy')));
      expect(out, isNot(contains('Rs.')));
      expect(out, contains('BARCODE'));
      expect(out, contains('"9"'));
    });

    test('the shop name shows when the design asks for it', () {
      final out = tsplLabel(
        number: 1,
        title: 'X',
        design: presetLabel(3),
        shopName: 'Sri Mobiles',
      );
      expect(out, contains('Sri Mobiles'));
    });
  });
}
