// An address in three boxes (line, city, pincode), kept as one line.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/address.dart';

void main() {
  test('the boxes join into one line, leaving empty ones out', () {
    expect(
      joinAddress(line: '12 Gandhi Road', city: 'Erode', pincode: '638001'),
      '12 Gandhi Road, Erode - 638001',
    );
    expect(
      joinAddress(line: '12 Gandhi Road', city: 'Erode'),
      '12 Gandhi Road, Erode',
    );
    expect(joinAddress(city: 'Erode', pincode: '638001'), 'Erode - 638001');
    expect(joinAddress(), '');
  });

  test('a stored line splits back into the boxes', () {
    final p = parseAddress('12 Gandhi Road, Erode - 638001');
    expect((p.line, p.city, p.pincode), ('12 Gandhi Road', 'Erode', '638001'));
    final q = parseAddress('9 Gandhi Road, Erode');
    expect((q.line, q.city, q.pincode), ('9 Gandhi Road', 'Erode', ''));
  });

  test(
    'free text that is not in the usual shape stays whole in the first box',
    () {
      final p = parseAddress('Near the old bus stand');
      expect((p.line, p.city, p.pincode), ('Near the old bus stand', '', ''));
    },
  );

  test('joining then splitting gives the same boxes', () {
    const line = '3/45, Anna Nagar 2nd Street';
    final back = parseAddress(
      joinAddress(line: line, city: 'Puducherry', pincode: '605013'),
    );
    expect(
      (back.line, back.city, back.pincode),
      (line, 'Puducherry', '605013'),
    );
  });

  test('a pincode is six digits and does not start with 0', () {
    expect(isValidPincode('605013'), isTrue);
    expect(isValidPincode('60501'), isFalse);
    expect(isValidPincode('005013'), isFalse);
    expect(isValidPincode('60501a'), isFalse);
  });
}
