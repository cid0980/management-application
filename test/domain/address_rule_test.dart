// Every place that records a person keeps an address, and the one shared
// function that files a person never loses one.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/customer_repository.dart';
import 'package:fm_shop/domain/customers/customer.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/service/service_order.dart';

void main() {
  group('the address is kept on every record that names a person', () {
    test('a repair keeps it, and an old one reads as none', () {
      final o = ServiceOrder(
        id: 'a',
        customerName: 'Ramesh',
        customerAddress: '9 Gandhi Road, Erode',
      );
      expect(
        ServiceOrder.fromMap('a', o.toMap()).customerAddress,
        '9 Gandhi Road, Erode',
      );
      expect(ServiceOrder.fromMap('a', const {}).customerAddress, '');
    });

    test('a bill keeps it, and an old one reads as none', () {
      const s = Sale(id: 's', customerAddress: '9 Gandhi Road, Erode');
      expect(
        Sale.fromMap('s', s.toMap()).customerAddress,
        '9 Gandhi Road, Erode',
      );
      expect(Sale.fromMap('s', const {}).customerAddress, '');
    });

    test(
      'a bought phone keeps its seller\'s, and an old one reads as none',
      () {
        const d = SecondHandDevice(
          id: 'd',
          brand: 'Honor',
          model: 'X',
          sellerAddress: '5 Temple Street, Erode',
        );
        expect(
          SecondHandDevice.fromMap('d', d.toMap()).sellerAddress,
          '5 Temple Street, Erode',
        );
        expect(SecondHandDevice.fromMap('d', const {}).sellerAddress, '');
      },
    );
  });

  group('filing a person (one function, every form)', () {
    final book = [
      const Customer(id: 'c1', name: 'Ramesh', phone: '9876543210'),
      const Customer(
        id: 'c2',
        name: 'Meena',
        phone: '9000011111',
        address: '5 Temple Street',
      ),
    ];

    test('an address typed for a known customer is put on them', () {
      final c = withAddress(
        book: book,
        phone: '98765 43210',
        address: ' 9 Gandhi Road ',
      );
      expect(c!.id, 'c1');
      expect(c.address, '9 Gandhi Road');
    });

    test('an empty box never wipes the address they have', () {
      expect(
        withAddress(book: book, phone: '9000011111', address: '  '),
        isNull,
      );
    });

    test('the same address, or nobody known, changes nothing', () {
      expect(
        withAddress(
          book: book,
          phone: '9000011111',
          address: '5 Temple Street',
        ),
        isNull,
      );
      expect(
        withAddress(book: book, phone: '9111111111', address: 'Anywhere'),
        isNull,
      );
    });

    test('fileCustomer: a known customer is updated, a new one is added with '
        'it, and nothing is lost', () async {
      final repo = InMemoryCustomerStore(seed: book);
      addTearDown(repo.dispose);
      await fileCustomer(
        repo,
        name: 'Ramesh',
        phone: '9876543210',
        address: '9 Gandhi Road',
      );
      expect(repo.byId('c1')!.address, '9 Gandhi Road');
      await fileCustomer(repo, name: 'Meena', phone: '9000011111', address: '');
      expect(repo.byId('c2')!.address, '5 Temple Street');
      await fileCustomer(
        repo,
        name: 'New One',
        phone: '9222222222',
        address: '1 New Street',
      );
      expect(
        repo.customers.firstWhere((c) => c.phone == '9222222222').address,
        '1 New Street',
      );
    });
  });

  // THE GUARD. A form that takes a person's phone number and has no address
  // is the same complaint on a new page every time. Every form under lib/ui
  // that asks for a phone must also ask for an address.
  test('every form that asks for a phone number also asks for an address', () {
    final problems = <String>[];
    for (final f
        in Directory('lib/ui/screens')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('_form_sheet.dart'))) {
      final src = f.readAsStringSync();
      final asksPhone = RegExp(
        r"'(customerPhone|sellerPhone|phone)'|sale-phone|new-customer-phone",
      ).hasMatch(src);
      if (asksPhone && !RegExp('[Aa]ddress').hasMatch(src)) {
        problems.add(
          '${f.path.split('/').last} asks for a phone but no address',
        );
      }
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
