// The address on an ID card becomes the customer's own Address, City and
// Pincode (owner, 2026-12-22).
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/address.dart';
import 'package:fm_shop/domain/customers/aadhaar_text.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/customers/id_card_address.dart';

void main() {
  group('the card\'s address as the three boxes', () {
    test('an Aadhaar: the town is the city, the state is left out', () {
      final a = addressFromIdCard(
        '12 Gandhi Road, Karungalpalayam, Erode, Tamil Nadu - 638003',
        pincode: '638003',
      );
      expect(a, '12 Gandhi Road, Karungalpalayam, Erode - 638003');
      final p = parseAddress(a);
      expect(p.line, '12 Gandhi Road, Karungalpalayam');
      expect(p.city, 'Erode');
      expect(p.pincode, '638003');
    });

    test('straight from the card reader', () {
      const back = '''
Unique Identification Authority of India
Address:
S/O: Murugan, 12 Gandhi Road,
Karungalpalayam, Erode,
Tamil Nadu - 638003
1234 5678 9012
help@uidai.gov.in
''';
      final d = parseAadhaar(front: 'Rajesh Kumar\n1234 5678 9012', back: back);
      final p = parseAddress(addressFromIdCard(d.address, pincode: d.pincode));
      expect(p.city, 'Erode');
      expect(p.pincode, '638003');
      expect(p.line, '12 Gandhi Road, Karungalpalayam');
    });

    test('a voter ID: number, street, town and pincode', () {
      final p = parseAddress(
        addressFromIdCard('12, Anna Street, Madurai - 625001'),
      );
      expect(p.line, '12, Anna Street');
      expect(p.city, 'Madurai');
      expect(p.pincode, '625001');
    });

    test('labelled parts: the district is the city, the town once', () {
      final a = addressFromIdCard(
        'No 4, Mission Street, VTC: Muthialpet, PO: Muthialpet, '
        'District: Puducherry, State: Puducherry, PIN Code: 605003',
      );
      final p = parseAddress(a);
      expect(p.city, 'Puducherry');
      expect(p.pincode, '605003');
      expect(p.line, 'No 4, Mission Street, Muthialpet');
    });

    test('a pincode read apart from the address goes in its box', () {
      final p = parseAddress(
        addressFromIdCard('5 Temple Street, Villupuram', pincode: '605602'),
      );
      expect(p.city, 'Villupuram');
      expect(p.pincode, '605602');
      expect(p.line, '5 Temple Street');
    });

    test('a card with no address gives none', () {
      expect(addressFromIdCard(''), '');
      expect(addressFromIdCard('  '), '');
    });

    test('one part only stays in the address line', () {
      final p = parseAddress(addressFromIdCard('Near bus stand'));
      expect(p.line, 'Near bus stand');
      expect(p.city, '');
    });
  });

  group('the address kept in the ID details', () {
    test('read back from what a scan saved', () {
      const card = AadhaarDetails(
        name: 'Rajesh Kumar',
        number: '123456789012',
        address: '12 Gandhi Road, Karungalpalayam, Erode, Tamil Nadu',
        pincode: '638003',
      );
      expect(
        addressFromIdDetails(card.toText()),
        '12 Gandhi Road, Karungalpalayam, Erode - 638003',
      );
    });

    test('details with no address give none', () {
      expect(addressFromIdDetails('Name: Ravi\nAadhaar number: 1234'), '');
      expect(addressFromIdDetails(''), '');
    });
  });

  group('what a form does with it', () {
    test('an empty address is filled', () {
      expect(
        idAddressStep(current: '', fromCard: '9 Main Road, Erode - 638001'),
        IdAddressStep.fill,
      );
    });

    test('a different address is asked about, never replaced quietly', () {
      expect(
        idAddressStep(
          current: '5 Temple Street, Salem',
          fromCard: '9 Main Road, Erode - 638001',
        ),
        IdAddressStep.ask,
      );
    });

    test('the same address, written another way, is left', () {
      expect(
        idAddressStep(
          current: '9 main road,  ERODE - 638001',
          fromCard: '9 Main Road, Erode - 638001',
        ),
        IdAddressStep.nothing,
      );
    });

    test('two different addresses in Tamil are told apart', () {
      expect(
        idAddressStep(
          current: 'காந்தி சாலை, ஈரோடு',
          fromCard: 'அண்ணா தெரு, மதுரை - 625001',
        ),
        IdAddressStep.ask,
      );
      final p = parseAddress(addressFromIdCard('12, அண்ணா தெரு, மதுரை - 625001'));
      expect(p.line, '12, அண்ணா தெரு');
      expect(p.city, 'மதுரை');
    });

    test('a card with no address changes nothing', () {
      expect(
        idAddressStep(current: '', fromCard: ''),
        IdAddressStep.nothing,
      );
    });
  });

  group('the one-time fill of older customers', () {
    const details =
        'Name: Ravi\nAddress: 3 Bazaar Street, Erode, Tamil Nadu - 638001';
    final book = [
      const Customer(id: 'a', name: 'Ravi', idDetails: details),
      const Customer(
        id: 'b',
        name: 'Meena',
        address: '7 Lake Road, Salem',
        idDetails: details,
      ),
      const Customer(id: 'c', name: 'Kumar', idDetails: 'Name: Kumar'),
      const Customer(id: 'd', name: 'Old', idDetails: details, deleted: true),
      const Customer(id: 'e', name: 'Hid', idDetails: details, hidden: true),
    ];

    test('only empty addresses with an address on the card are filled', () {
      final fills = customersToFillFromId(book);
      expect(fills.map((c) => c.id), ['a', 'e']);
      expect(fills.first.address, '3 Bazaar Street, Erode - 638001');
      // The card's words stay as they were.
      expect(fills.first.idDetails, details);
    });

    test('run again, it finds nothing more', () {
      final filled = {for (final c in customersToFillFromId(book)) c.id: c};
      final after = [for (final c in book) filled[c.id] ?? c];
      expect(customersToFillFromId(after), isEmpty);
    });
  });
}
