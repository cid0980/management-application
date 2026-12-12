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
}
