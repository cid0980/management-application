import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';

void main() {
  group('everybody served ends up in the book', () {
    test('a new number is filed as a customer, cleaned', () {
      final c = newCustomerFor(
        book: const [],
        name: ' Ravi Kumar ',
        phone: '+91 98765 43210',
        id: 'x',
      );
      expect(c!.name, 'Ravi Kumar');
      expect(c.phone, '9876543210');
    });

    test('a number already in the book is not added twice', () {
      const book = [Customer(id: 'c1', name: 'Ravi', phone: '9876543210')];
      expect(
        newCustomerFor(
          book: book,
          name: 'R. Kumar',
          phone: '98765-43210',
          id: 'x',
        ),
        isNull,
      );
    });

    test("somebody's second number counts as them too", () {
      const book = [
        Customer(
          id: 'c1',
          name: 'Ravi',
          phone: '9000000000',
          altPhone: '9876543210',
        ),
      ];
      expect(
        newCustomerFor(book: book, name: '', phone: '9876543210', id: 'x'),
        isNull,
      );
    });

    test('no usable number, nobody to file', () {
      expect(
        newCustomerFor(book: const [], name: 'Walk-in', phone: '', id: 'x'),
        isNull,
      );
      expect(
        newCustomerFor(
          book: const [],
          name: 'Walk-in',
          phone: '12345',
          id: 'x',
        ),
        isNull,
      );
    });

    test('fileCustomer adds them once, however many times it runs', () async {
      final store = InMemoryCustomerStore(seed: const []);
      await fileCustomer(store, name: 'Ravi', phone: '9876543210');
      await fileCustomer(store, name: 'Ravi K', phone: '9876543210');
      expect(store.customers, hasLength(1));
      expect(store.customers.single.name, 'Ravi');
    });
  });

  test(
    'a customer saved without a date is stamped now, and keeps it',
    () async {
      final store = InMemoryCustomerStore(seed: const []);
      final saved = await store.save(
        const Customer(id: 'c9', name: 'Suresh', phone: '9988776655'),
      );
      expect(saved.createdAt, isNotNull);
      final edited = await store.save(saved.copyWith(name: 'Suresh K'));
      expect(edited.createdAt, saved.createdAt);
    },
  );

  group("a seller's ID card goes on their record", () {
    test('a new seller is filed with the ID, the number kept whole', () async {
      final book = InMemoryCustomerStore(seed: const []);
      final c = await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        idType: 'Aadhaar',
        idNumber: '123456789012',
        idDetails: 'Name: Ravi\nAadhaar number: 1234 5678 9012',
      );
      expect(c!.idType, 'Aadhaar');
      expect(c.idNumber, '123456789012');
      expect(c.idDetails, contains('Name: Ravi'));
      expect(book.byPhone('9876543210')!.idNumber, '123456789012');
    });

    test('a seller already in the book gets the ID added', () async {
      final book = InMemoryCustomerStore(
        seed: const [Customer(id: 'c1', name: 'Ravi', phone: '9876543210')],
      );
      await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        idType: 'Aadhaar',
        idNumber: '123456789012',
      );
      final who = book.byPhone('9876543210')!;
      expect(who.id, 'c1');
      expect(who.idNumber, '123456789012');
    });

    test('a seller with no address gets the one on the card', () async {
      final book = InMemoryCustomerStore(
        seed: const [Customer(id: 'c1', name: 'Ravi', phone: '9876543210')],
      );
      await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        idDetails:
            'Name: Ravi\nAddress: 3 Bazaar Street, Erode, Tamil Nadu\n'
            'Pincode: 638001',
      );
      expect(
        book.byPhone('9876543210')!.address,
        '3 Bazaar Street, Erode - 638001',
      );
    });

    test('an address they have is not replaced by the card', () async {
      final book = InMemoryCustomerStore(
        seed: const [
          Customer(
            id: 'c1',
            name: 'Ravi',
            phone: '9876543210',
            address: '7 Lake Road, Salem',
          ),
        ],
      );
      await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        idDetails: 'Address: 3 Bazaar Street, Erode - 638001',
      );
      expect(book.byPhone('9876543210')!.address, '7 Lake Road, Salem');
    });

    test('no ID given leaves their ID alone', () async {
      final book = InMemoryCustomerStore(
        seed: const [
          Customer(
            id: 'c1',
            name: 'Ravi',
            phone: '9876543210',
            idType: 'PAN',
            idNumber: 'ABCDE1234F',
          ),
        ],
      );
      await fileCustomer(book, name: 'Ravi', phone: '9876543210');
      expect(book.byPhone('9876543210')!.idNumber, 'ABCDE1234F');
    });
  });

  group("a seller's second number goes on their record (P6)", () {
    test('a new seller is filed with it', () async {
      final book = InMemoryCustomerStore(seed: const []);
      final c = await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        altPhone: '9123456780',
      );
      expect(c!.altPhone, '9123456780');
    });

    test('a known seller with none gets it; one with a number keeps it',
        () async {
      final book = InMemoryCustomerStore(
        seed: const [
          Customer(id: 'c1', name: 'Ravi', phone: '9876543210'),
          Customer(
            id: 'c2',
            name: 'Meena',
            phone: '9000011111',
            altPhone: '9000022222',
          ),
        ],
      );
      await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        altPhone: '9123456780',
      );
      await fileCustomer(
        book,
        name: 'Meena',
        phone: '9000011111',
        altPhone: '9123456780',
      );
      expect(book.byPhone('9876543210')!.altPhone, '9123456780');
      expect(book.byPhone('9000011111')!.altPhone, '9000022222');
    });
  });

  test('a whole Aadhaar number is saved as it was typed (owner, 2026-12-17)', () {
    const c = Customer(
      id: 'c1',
      name: 'Ravi',
      phone: '9876543210',
      idType: 'Aadhaar',
      idNumber: '123456789012',
      idDetails: 'Aadhaar number: 1234 5678 9012',
    );
    expect(c.toMap()['idNumber'], '123456789012');
    expect(c.toMap()['idDetails'], 'Aadhaar number: 1234 5678 9012');
    final d = SecondHandDevice(
      id: 'd1',
      brand: 'Samsung',
      model: 'A12',
      sellerIdProof: 'Aadhaar 123456789012',
    );
    expect(d.toMap()['sellerIdProof'], 'Aadhaar 123456789012');
  });

  group("an existing customer's ID changed in a form is saved", () {
    const ravi = Customer(
      id: 'c1',
      name: 'Ravi',
      phone: '9876543210',
      idType: 'PAN',
      idNumber: 'ABCDE1234F',
      idDetails: 'Name: Ravi\nDate of birth: 01/01/1990',
      idPhotos: ['fs://shop/id/1.jpg'],
    );

    test('a new number and kind replace the old ones', () async {
      final book = InMemoryCustomerStore(seed: const [ravi]);
      await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        idType: 'Aadhaar',
        idNumber: '123456789012',
        replaceId: true,
      );
      final who = book.byId('c1')!;
      expect(who.idType, 'Aadhaar');
      expect(who.idNumber, '123456789012');
      // Not asked about here: the card's words and photos stay.
      expect(who.idDetails, ravi.idDetails);
      expect(who.idPhotos, ravi.idPhotos);
    });

    test('changed card words replace the old ones', () async {
      final book = InMemoryCustomerStore(seed: const [ravi]);
      await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        idDetails: 'Name: Ravi Kumar',
        replaceIdDetails: true,
      );
      final who = book.byId('c1')!;
      expect(who.idDetails, 'Name: Ravi Kumar');
      expect(who.idNumber, 'ABCDE1234F');
    });

    test('an emptied ID box clears the ID on their record', () async {
      final book = InMemoryCustomerStore(seed: const [ravi]);
      await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        replaceId: true,
        replaceIdDetails: true,
        idPhotos: const [],
      );
      final who = book.byId('c1')!;
      expect(who.idType, isEmpty);
      expect(who.idNumber, isEmpty);
      expect(who.idDetails, isEmpty);
      expect(who.idPhotos, isEmpty);
      // Written, not left out, so a merged save clears them too.
      expect(who.toMap()['idNumber'], '');
      expect(who.toMap()['idDetails'], '');
      expect(who.toMap()['idPhotos'], isEmpty);
    });

    test('ID photos given replace the old ones', () async {
      final book = InMemoryCustomerStore(seed: const [ravi]);
      await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        idPhotos: const ['fs://shop/id/2.jpg', ' ', 'fs://shop/id/3.jpg'],
      );
      expect(book.byId('c1')!.idPhotos, [
        'fs://shop/id/2.jpg',
        'fs://shop/id/3.jpg',
      ]);
    });

    test('without replace, empty boxes leave the ID alone', () async {
      final book = InMemoryCustomerStore(seed: const [ravi]);
      final filed = await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        idType: '',
        idNumber: '',
        idDetails: '',
      );
      expect(filed, isNull);
      final who = book.byId('c1')!;
      expect(who.idNumber, 'ABCDE1234F');
      expect(who.idDetails, ravi.idDetails);
    });

    test('the same ID again writes nothing', () async {
      final book = InMemoryCustomerStore(seed: const [ravi]);
      final filed = await fileCustomer(
        book,
        name: 'Ravi',
        phone: '9876543210',
        idType: 'PAN',
        idNumber: 'ABCDE1234F',
        idDetails: ravi.idDetails,
        replaceId: true,
        replaceIdDetails: true,
      );
      expect(filed, isNull);
    });
  });
}
