import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/inventory/price_suggestion.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';

SecondHandDevice _d(
  String id,
  num paid, {
  String brand = 'Redmi',
  String model = 'Note 12',
  num? sold,
}) => SecondHandDevice(
  id: id,
  brand: brand,
  model: model,
  purchasePrice: paid,
  status: sold == null ? kAvailable : kSold,
  soldPrice: sold,
);

void main() {
  group('suggestedSellingPrice', () {
    test('the average this model sold for before, case and spaces ignored', () {
      expect(
        suggestedSellingPrice(
          [
            _d('a', 9000, sold: 13000),
            _d('b', 11500, sold: 14000),
            _d('c', 10000),
            _d('x', 30000, brand: 'Apple', model: 'iPhone 13', sold: 40000),
          ],
          brand: ' redmi ',
          model: 'NOTE  12',
        ),
        13500,
      );
    });

    test('bought but never sold, or never bought: nothing to suggest', () {
      expect(
        suggestedSellingPrice(
          [_d('a', 9000)],
          brand: 'Redmi',
          model: 'Note 12',
        ),
        isNull,
      );
      expect(
        suggestedSellingPrice(
          [_d('a', 9000, sold: 12000)],
          brand: 'Vivo',
          model: 'Y21',
        ),
        isNull,
      );
    });

    test('no model typed yet: nothing to suggest', () {
      expect(
        suggestedSellingPrice(
          [_d('a', 9000, sold: 12000)],
          brand: 'Redmi',
          model: '',
        ),
        isNull,
      );
    });

    test('the phone being edited is not its own history', () {
      expect(
        suggestedSellingPrice(
          [_d('a', 9000, sold: 12000)],
          brand: 'Redmi',
          model: 'Note 12',
          excludeId: 'a',
        ),
        isNull,
      );
    });
  });

  group('askingPriceToFill', () {
    test('an empty box takes the suggestion', () {
      expect(
        askingPriceToFill(current: '', lastSuggested: null, suggestion: 13500),
        '13500',
      );
      expect(
        askingPriceToFill(
          current: '  ',
          lastSuggested: null,
          suggestion: 13500,
        ),
        '13500',
      );
    });

    test('a price the person typed is never written over', () {
      expect(
        askingPriceToFill(
          current: '12000',
          lastSuggested: null,
          suggestion: 13500,
        ),
        isNull,
      );
      expect(
        askingPriceToFill(
          current: '12000',
          lastSuggested: '13500',
          suggestion: 9000,
        ),
        isNull,
      );
    });

    test('its own earlier suggestion follows a changed model', () {
      expect(
        askingPriceToFill(
          current: '13500',
          lastSuggested: '13500',
          suggestion: 9000,
        ),
        '9000',
      );
      // The new model has no history: the old figure is taken out.
      expect(
        askingPriceToFill(
          current: '13500',
          lastSuggested: '13500',
          suggestion: null,
        ),
        '',
      );
    });

    test('nothing to change: left as it is', () {
      expect(
        askingPriceToFill(current: '', lastSuggested: null, suggestion: null),
        isNull,
      );
      expect(
        askingPriceToFill(
          current: '13500',
          lastSuggested: '13500',
          suggestion: 13500,
        ),
        isNull,
      );
    });

    test('a price emptied on purpose stays empty (bug review 2026-12-23, '
        '#31: it came back on every Back to Money)', () {
      expect(
        askingPriceToFill(
          current: '',
          lastSuggested: '13500',
          suggestion: 13500,
          clearedByHand: true,
        ),
        isNull,
      );
      expect(
        askingPriceToFill(
          current: '',
          lastSuggested: null,
          suggestion: 13500,
          clearedByHand: true,
        ),
        isNull,
      );
      // Typed again after, it is the person's own price, as before.
      expect(
        askingPriceToFill(
          current: '12000',
          lastSuggested: null,
          suggestion: 13500,
          clearedByHand: true,
        ),
        isNull,
      );
    });
  });
}
