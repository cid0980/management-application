import 'package:flutter_test/flutter_test.dart';

import 'package:fm_shop/domain/common/search.dart';

void main() {
  List<String> marked(String text, String query) => [
    for (final r in matchRanges(text, query)) text.substring(r.start, r.end),
  ];

  test('the typed letters, big or small, wherever they are', () {
    expect(marked('Ramesh K', 'ram'), ['Ram']);
    expect(marked('Sitaram P', 'RAM'), ['ram']);
    expect(marked('Anand M', 'an'), ['Anan']);
    expect(marked('Priya S', 'ram'), isEmpty);
    expect(marked('Ramesh K', '  '), isEmpty);
  });

  test('every word typed, touching ones as one', () {
    expect(marked('Ramesh Kumar', 'kum ram'), ['Ram', 'Kum']);
    expect(marked('Ramesh', 'ram mes'), ['Rames']);
  });

  test('a number, whatever its spaces', () {
    expect(marked('98765 43210', '987654'), ['98765 4']);
    expect(marked('9876543210', '+91 98765 43210'), ['9876543210']);
    expect(marked('9876543210', '54'), ['54']);
  });
}
