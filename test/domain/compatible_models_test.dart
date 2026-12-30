// THE MODELS A PRODUCT FITS (owner: "Compatible Models field with an auto
// comma after entering like t12, t67 when click space ... it should also be
// found in the search bar").
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/products/compatible_models.dart';
import 'package:fm_shop/domain/products/product.dart';
import 'package:fm_shop/domain/products/product_list.dart';

/// Types [keys] one at a time at the end of the box, as a keyboard does.
String typeKeys(String keys, {String start = ''}) {
  var text = start;
  for (final k in keys.split('')) {
    final next = text + k;
    text = typeModelList(text, next, next.length).text;
  }
  return text;
}

void main() {
  group('typing', () {
    test('a space after a model becomes a comma and a space', () {
      expect(typeKeys('t12 '), 't12, ');
      expect(typeKeys('t12 t67'), 't12, t67');
    });

    test('a comma typed by hand works the same', () {
      expect(typeKeys('t12,t67'), 't12, t67');
    });

    test('a second space, or one at the start, adds nothing', () {
      expect(typeKeys('t12  '), 't12, ');
      expect(typeKeys(' t12'), 't12');
      expect(typeKeys('t12 , t67'), 't12, t67');
    });

    test('deleting back over ", " takes the comma with it', () {
      final r = typeModelList('t12, ', 't12,', 4);
      expect(r.text, 't12');
      expect(r.cursor, 3);
      // Then letters delete as usual.
      expect(typeModelList('t12', 't1', 2).text, 't1');
    });

    test('a space typed in the middle splits there', () {
      final r = typeModelList('t12t67', 't12 t67', 4);
      expect(r.text, 't12, t67');
      expect(r.cursor, 5);
    });

    test('a pasted list is tidied in one go', () {
      final r = typeModelList('', 'T12  t67,,A15 ', 14);
      expect(r.text, 'T12, t67, A15, ');
      expect(r.cursor, r.text.length);
    });

    test('a paste leaves the rest of the box as it was', () {
      const old = 'SAM A20/A30 A31/A32 4G';
      final r = typeModelList(old, '$old, T12 T67', old.length + 9);
      expect(r.text, '$old, T12, T67');
      expect(r.cursor, r.text.length);
      // Put in before it, the cursor stays after what was put in.
      final first = typeModelList(old, 'T12 T67 $old', 8);
      expect(first.text, 'T12, T67, $old');
      expect(first.cursor, 'T12, T67, '.length);
    });
  });

  group('saving', () {
    test('split, trimmed, no empty ones, no repeats', () {
      expect(parseModelList('t12, T67, , t12 ,A15, '), ['t12', 'T67', 'A15']);
      expect(parseModelList(''), isEmpty);
      expect(modelListText(['T12', 'T67']), 'T12, T67');
    });

    test('kept on the product and read back, also from text', () {
      const p = Product(
        id: 'p',
        name: 'Case',
        compatibleModels: ['T12', 'T67'],
      );
      expect(p.toMap()['compatibleModels'], ['T12', 'T67']);
      expect(Product.fromMap('p', p.toMap()).compatibleModels, ['T12', 'T67']);
      expect(
        Product.fromMap('p', {
          'name': 'Case',
          'compatibleModels': 'T12, T67',
        }).compatibleModels,
        ['T12', 'T67'],
      );
      expect(Product.fromMap('p', {'name': 'Case'}).compatibleModels, isEmpty);
    });

    // Owner, 30 December 2026: the old app's glass has no commas between its
    // models, "so let's store it as one model".
    test('a list from the old app stays one model, opened and saved again', () {
      const old = 'SAM A20/A30/A40S A31/A32 4G';
      final p = Product.fromMap('p', {
        'name': 'T11',
        'compatibleModels': [old],
      });
      expect(p.compatibleModels, [old]);
      // The form's box and back, as an edit does.
      expect(parseModelList(modelListText(p.compatibleModels)), [old]);
      // A line break in it becomes a space.
      expect(parseModelList('T7\n\nVivo  Y27/Y36'), ['T7 Vivo Y27/Y36']);
      expect(productRows([p], query: 'a40s'), [p]);
      expect(productRows([p], query: 'sam a32'), [p]);
    });
  });

  group('search', () {
    const caseT12 = Product(
      id: 'a',
      name: 'Back cover',
      compatibleModels: ['T12', 'Note12'],
    );
    const glass = Product(id: 'b', name: 'Tempered glass');

    test('typing a model finds the products that fit it', () {
      expect(productRows([caseT12, glass], query: 't12'), [caseT12]);
      expect(productRows([caseT12, glass], query: 'note12'), [caseT12]);
      expect(productRows([caseT12, glass], query: 'cover t12'), [caseT12]);
      expect(productRows([caseT12, glass], query: 't67'), isEmpty);
    });
  });

  group('why a search found a glass (owner, 30 December 2026)', () {
    const long = [
      'T9 FOR RMI 10A/9C/91 XMI POCO C3/M5/SAM A12/A02S A03/VO Y20/'
          'RLME 5/5i/C15 5G/RM NOTE 9 PRO/12/13C(4G/5G)/1+7T',
    ];
    test('the phones are said one by one, with their full make', () {
      expect(modelsFound(['T4 iPhone 13/13 pro/14/16e'], '13'), [
        'iPhone 13',
        'iPhone 13 pro',
      ]);
      expect(modelsFound(long, 'a12'), ['Samsung A12']);
      expect(modelsFound(long, 'c3'), ['Poco C3']);
      expect(modelsFound(long, '13'), ['Redmi NOTE 13C(4G/5G)']);
      expect(modelsFound(['iPhone 12 pro Max 13 /14 13 pro Max'], '13'), [
        'iPhone 13',
        'iPhone 13 pro Max',
      ]);
    });
    test('short names and full names are the same', () {
      for (final typed in ['rlm 5', 'rlme 5', 'realme 5', 'Relme 5']) {
        expect(modelsFound(long, typed), [
          'Realme 5',
          'Realme 5i',
        ], reason: typed);
      }
      for (final typed in ['sam a12', 'samsung a12', 'samsug a 12']) {
        expect(modelsFound(long, typed), ['Samsung A12'], reason: typed);
      }
      expect(modelsFound(long, '1+ 7t'), ['OnePlus 7T']);
      expect(modelsFound(long, 'oneplus 7t'), ['OnePlus 7T']);
    });
    test('note12, note 12 and node 12 are the same', () {
      for (final typed in ['note12', 'note 12', 'redmi node 12']) {
        expect(modelsFound(long, typed), ['Redmi NOTE 12'], reason: typed);
      }
    });
    test('one that only holds the number is said when nothing is nearer', () {
      expect(modelsFound(['SAM A13/F13'], '13'), [
        'Samsung A13',
        'Samsung F13',
      ]);
      expect(modelsFound(['SAM A13/RM 13'], '13'), ['Redmi 13']);
    });
    test('nothing is said when the row already says it, or on no search', () {
      expect(modelsFound(long, ''), isEmpty);
      expect(modelsFound(long, 'glass', shown: ['Tempered Glass']), isEmpty);
      // The T5 on the row is not the 5 that was asked for.
      expect(modelsFound(long, 'realme 5', shown: ['T5']), [
        'Realme 5',
        'Realme 5i',
      ]);
    });
    test('on a card a make is said once, until it changes', () {
      expect(
        makesOnce(['Redmi 8', 'Redmi 8A', 'Samsung A05', 'Redmi 9', '13pro']),
        ['Redmi 8', '8A', 'Samsung A05', 'Redmi 9', '13pro'],
      );
    });
    test('a word that is no phone is left as typed', () {
      expect(fullMakeNames('charger cable'), 'charger cable');
      expect(fullMakeNames('sams'), 'sams');
    });
  });
}
