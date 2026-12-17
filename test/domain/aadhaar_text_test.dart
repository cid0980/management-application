import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/customers/aadhaar_text.dart';
import 'package:fm_shop/domain/customers/id_proof.dart';

void main() {
  const front = '''
Government of India
Rajesh Kumar
DOB: 12/05/1990
Male
1234 5678 9012
VID : 9123 4567 8901 2345
''';
  const back = '''
Unique Identification Authority of India
Address:
S/O: Murugan, 12 Gandhi Road,
Karungalpalayam, Erode,
Tamil Nadu - 638003
1234 5678 9012
help@uidai.gov.in
''';

  group('reading an Aadhaar card', () {
    test('front and back give every part', () {
      final a = parseAadhaar(front: front, back: back);
      expect(a.name, 'Rajesh Kumar');
      expect(a.dob, '12/05/1990');
      expect(a.gender, 'Male');
      expect(a.number, '123456789012');
      expect(a.relation, 'S/O');
      expect(a.relative, 'Murugan');
      expect(
        a.address,
        '12 Gandhi Road, Karungalpalayam, Erode, Tamil Nadu - 638003',
      );
      expect(a.pincode, '638003');
    });

    test('the long VID is not taken for the number', () {
      final a = parseAadhaar(front: 'VID : 9123 4567 8901 2345\n$front');
      expect(a.number, '123456789012');
    });

    test('only the front gives name, birth day, gender and number', () {
      final a = parseAadhaar(front: front);
      expect(a.name, 'Rajesh Kumar');
      expect(a.number, '123456789012');
      expect(a.address, '');
    });

    test('a card that only has the year of birth', () {
      final a = parseAadhaar(
        front: 'Meena Devi\nYear of Birth : 1985\nFemale\n4321 8765 2109',
      );
      expect(a.dob, '1985');
      expect(a.gender, 'Female');
      expect(a.name, 'Meena Devi');
    });

    test('nothing readable gives nothing, not made-up words', () {
      expect(parseAadhaar(front: '~~ ##', back: '').isEmpty, isTrue);
    });

    test('kept as plain lines of text', () {
      final t = parseAadhaar(front: front, back: back).toText();
      expect(t, contains('Name: Rajesh Kumar'));
      expect(t, contains('Date of birth: 12/05/1990'));
      expect(t, contains('Son of: Murugan'));
      expect(t, contains('Aadhaar number: XXXX XXXX 9012'));
    });
  });

  group('what is kept of an ID number', () {
    test('an Aadhaar keeps only its last four digits', () {
      expect(keptIdNumber('Aadhaar', '123456789012'), 'XXXX XXXX 9012');
      expect(keptIdNumber('Aadhaar', '1234 5678 9012'), 'XXXX XXXX 9012');
      // Already cut down, or only the last four: left as it is.
      expect(keptIdNumber('Aadhaar', 'XXXX XXXX 9012'), 'XXXX XXXX 9012');
      expect(keptIdNumber('Aadhaar', '4412'), '4412');
    });

    test('other kinds of ID are kept as typed', () {
      expect(keptIdNumber('PAN', 'ABCDE1234F'), 'ABCDE1234F');
      expect(keptIdNumber('Voter ID', '123456789012'), '123456789012');
    });

    test('the one-line proof and free text are cut down the same way', () {
      expect(keptIdProof('Aadhaar 123456789012'), 'Aadhaar XXXX XXXX 9012');
      expect(keptIdProof('Aadhaar 4412'), 'Aadhaar 4412');
      expect(keptIdProof('PAN ABCDE1234F'), 'PAN ABCDE1234F');
      expect(keptIdProof(''), '');
      expect(
        keptIdText('Name: Ravi\nAadhaar number: 1234 5678 9012\nPincode: 600001'),
        'Name: Ravi\nAadhaar number: XXXX XXXX 9012\nPincode: 600001',
      );
    });
  });

  group('ID numbers', () {
    test('Aadhaar is exactly twelve digits', () {
      expect(idNumberProblem('Aadhaar', '123456789012'), isNull);
      expect(idNumberProblem('Aadhaar', '12345678901'), isNotNull);
      expect(idNumberProblem('Aadhaar', '1234 5678 9012'), isNotNull);
      expect(idNumberProblem('Aadhaar', ''), isNull);
    });

    test('pasting cuts it down to what the kind can hold', () {
      expect(cleanIdNumber('Aadhaar', '1234 5678 9012 99'), '123456789012');
      expect(cleanIdNumber('Aadhaar', 'AB12'), '12');
      expect(cleanIdNumber('PAN', 'abcde 1234f'), 'ABCDE1234F');
      expect(cleanIdNumber('Other', 'Ration #12'), 'Ration #12');
    });

    test('PAN has its shape', () {
      expect(idNumberProblem('PAN', 'ABCDE1234F'), isNull);
      expect(idNumberProblem('PAN', 'ABCDE'), isNotNull);
    });

    test('only Aadhaar is a numbers-only kind', () {
      expect(idIsNumeric('Aadhaar'), isTrue);
      expect(idIsNumeric('PAN'), isFalse);
    });

    test('the one-line proof joins and splits', () {
      expect(joinIdProof('Aadhaar', '123456789012'), 'Aadhaar 123456789012');
      final s = splitIdProof('PAN ABCDE1234F', kIdTypesForTest);
      expect((s.type, s.number), ('PAN', 'ABCDE1234F'));
      expect(splitIdProof('4412', kIdTypesForTest).type, '');
    });
  });
}

const kIdTypesForTest = [
  'Aadhaar',
  'PAN',
  'Driving License',
  'Voter ID',
  'Other',
];
