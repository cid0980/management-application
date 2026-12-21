import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/customers/customer.dart';

/// Two people can share a name; they cannot share a number (owner,
/// 2026-12-21: a second "Asen" with another number has to be addable).
void main() {
  const asen = Customer(id: 'c-1', name: 'Asen', phone: '9000012345');

  test('the same name with another number is a new customer', () {
    final second = validateCustomer(
      const Customer(id: 'c-2', name: 'Asen', phone: '9000099999'),
      existing: const [asen],
    );
    expect(second.isValid, isTrue, reason: '${second.errors}');
  });

  test('a number already in the book is refused, whatever the name', () {
    final again = validateCustomer(
      const Customer(id: 'c-2', name: 'Someone Else', phone: '9000012345'),
      existing: const [asen],
    );
    expect(again.errors.containsKey('phone'), isTrue);
  });

  test('a name is not a number: typing "Asen" finds nobody by phone', () {
    expect(findByPhone(const [asen], 'Asen'), isNull);
    expect(findByPhone(const [asen], '9000012345')?.id, 'c-1');
  });
}
