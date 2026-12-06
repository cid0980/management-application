// What is picked out of the text a camera reads from a PAN, voter ID or
// driving licence. Sample texts are written the way the phone's reader gives
// them: one line each, in reading order. A real card can differ; these pin
// what the picker does with the common layouts.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/customers/aadhaar_text.dart';
import 'package:fm_shop/domain/customers/id_card_text.dart';

void main() {
  group('PAN', () {
    test('a card read with its labels', () {
      final d = parseIdCard(
        'PAN',
        front:
            'INCOME TAX DEPARTMENT\nGOVT. OF INDIA\nPermanent Account Number Card\n'
            'ABCDE1234F\nName\nRAMESH KUMAR\nFather\'s Name\nSURESH KUMAR\n'
            'Date of Birth\n12/05/1990\nSignature',
      );
      expect(d.type, 'PAN');
      expect(d.number, 'ABCDE1234F');
      expect(d.name, 'Ramesh Kumar');
      expect(d.relative, 'Suresh Kumar');
      expect(d.dob, '12/05/1990');
    });

    test('labels and values on the same line', () {
      final d = parseIdCard(
        'PAN',
        front:
            'ABCDE1234F\nName : ANITA DEVI\nFather\'s Name : MOHAN LAL\n'
            'Date of Birth : 03-11-1985',
      );
      expect(d.name, 'Anita Devi');
      expect(d.relative, 'Mohan Lal');
      expect(d.dob, '03/11/1985');
    });

    test('no labels read: the two plain lines after the number', () {
      final d = parseIdCard(
        'PAN',
        front:
            'INCOME TAX DEPARTMENT\nGOVT. OF INDIA\nABCDE1234F\nRAMESH KUMAR\n'
            'SURESH KUMAR\n12/05/1990',
      );
      expect(d.name, 'Ramesh Kumar');
      expect(d.relative, 'Suresh Kumar');
    });

    test('letters mistaken for digits and back are put right by position', () {
      // 8 for B, lower-case l for 1 (as a camera often sees them).
      final d = parseIdCard(
        'PAN',
        front: 'Permanent Account Number\nA8CDEl234F',
      );
      expect(d.number, 'ABCDE1234F');
    });

    test('a ten-digit mobile number is not a PAN', () {
      final d = parseIdCard('PAN', front: 'Mobile 9876543210\nRAMESH KUMAR');
      expect(d.number, '');
    });

    test('nothing readable is empty, so the screen can say so', () {
      expect(parseIdCard('PAN', front: 'blurred glare').isEmpty, isTrue);
    });
  });

  group('Voter ID', () {
    const front =
        'ELECTION COMMISSION OF INDIA\nIDENTITY CARD\nABC1234567\n'
        "Elector's Name : Ramesh Kumar\nFather's Name : Suresh Kumar\n"
        'Sex : Male\nDate of Birth : 01/01/1990';
    const back =
        'Address :\n12, Anna Street,\nMadurai - 625001\n'
        'Assembly Constituency No. and Name : 186 Madurai\nPart No : 12';

    test('front and back', () {
      final d = parseIdCard('Voter ID', front: front, back: back);
      expect(d.type, 'Voter ID');
      expect(d.number, 'ABC1234567');
      expect(d.name, 'Ramesh Kumar');
      expect(d.relative, 'Suresh Kumar');
      expect(d.relation, '');
      expect(d.gender, 'Male');
      expect(d.dob, '01/01/1990');
      expect(d.address, '12, Anna Street, Madurai - 625001');
      expect(d.pincode, '625001');
    });

    test('the address stops before the constituency line', () {
      final d = parseIdCard('Voter ID', front: front, back: back);
      expect(d.address.toLowerCase(), isNot(contains('constituency')));
    });

    test('a husband\'s name is kept as husband of', () {
      final d = parseIdCard(
        'Voter ID',
        front: "ABC1234567\nElector's Name\nLATHA\nHusband's Name\nRAJU",
      );
      expect(d.relation, 'H/O');
      expect(d.relative, 'Raju');
      expect(d.toText(), contains('Husband of: Raju'));
    });

    test('front only still gives the number and name', () {
      final d = parseIdCard('Voter ID', front: front);
      expect(d.number, 'ABC1234567');
      expect(d.address, '');
    });
  });

  group('Driving licence', () {
    const card =
        'Union of India\nDriving Licence\nTAMIL NADU\nDL No: TN01 20110012345\n'
        'Name: RAMESH KUMAR\nS/D/W of: SURESH KUMAR\nDOB: 12-05-1990\n'
        'Address: 12, ANNA STREET, MADURAI - 625001\n'
        'Issue Date 14-03-2011\nValid Till 13-03-2031';

    test('number, name, father, birth date and address', () {
      final d = parseIdCard('Driving License', front: card);
      expect(d.type, 'Driving License');
      expect(d.number, 'TN0120110012345');
      expect(d.name, 'Ramesh Kumar');
      expect(d.relative, 'Suresh Kumar');
      expect(d.dob, '12/05/1990');
      expect(d.address, '12, ANNA STREET, MADURAI - 625001');
      expect(d.pincode, '625001');
    });

    test('the number in its other writings', () {
      for (final w in [
        'TN0120110012345',
        'TN-0120110012345',
        'TN01-20110012345',
        'TN 01 2011 0012345',
      ]) {
        expect(
          parseIdCard('Driving License', front: 'DL No $w').number,
          'TN0120110012345',
          reason: w,
        );
      }
    });

    test('the issue date is not taken for the birth date', () {
      final d = parseIdCard('Driving License', front: card);
      expect(d.dob, isNot('14/03/2011'));
    });

    test('an unlabelled form still gives its number', () {
      final d = parseIdCard('Driving License', front: 'KA0320190001234');
      expect(d.number, 'KA0320190001234');
    });
  });

  group('the details kept on a record', () {
    test('each card names its own number', () {
      expect(
        const AadhaarDetails(type: 'PAN', number: 'ABCDE1234F').toText(),
        'PAN number: ABCDE1234F',
      );
      expect(
        const AadhaarDetails(type: 'Voter ID', number: 'ABC1234567').toText(),
        'Voter ID number: ABC1234567',
      );
      expect(
        const AadhaarDetails(
          type: 'Driving License',
          number: 'TN0120110012345',
        ).toText(),
        'Driving licence number: TN0120110012345',
      );
      expect(
        const AadhaarDetails(number: '123456789012').toText(),
        'Aadhaar number: 1234 5678 9012',
      );
    });

    test('the kinds the camera can read', () {
      for (final t in ['Aadhaar', 'PAN', 'Voter ID', 'Driving License']) {
        expect(idCanBeRead(t), isTrue, reason: t);
      }
      expect(idCanBeRead('Other'), isFalse);
      expect(idHasBackToRead('PAN'), isFalse);
      expect(idHasBackToRead('Voter ID'), isTrue);
    });

    test('an Aadhaar still reads as before through the same door', () {
      final d = parseIdCard(
        'Aadhaar',
        front:
            'Government of India\nRamesh Kumar\nDOB: 12/05/1990\nMale\n'
            '1234 5678 9012',
      );
      expect(d.type, 'Aadhaar');
      expect(d.number, '123456789012');
    });
  });
}
