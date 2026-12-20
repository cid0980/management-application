import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/service/order_list.dart';

void main() {
  group('a search worth asking the older jobs for', () {
    test('a phone number, with or without spaces and +91', () {
      expect(worthSearchingOlder('9876543210'), isTrue);
      expect(worthSearchingOlder('98765 43210'), isTrue);
      expect(worthSearchingOlder('+91 98765 43210'), isTrue);
    });

    test('a job number, in any case', () {
      expect(worthSearchingOlder('SO-20261018-001'), isTrue);
      expect(worthSearchingOlder('so-20261018-001'), isTrue);
      expect(olderSearchTerm(' so-20261018-001 '), 'SO-20261018-001');
    });

    test('a name or a short number is not', () {
      expect(worthSearchingOlder('Ramesh'), isFalse);
      expect(worthSearchingOlder('Ramesh K'), isFalse);
      expect(worthSearchingOlder('12'), isFalse);
      expect(worthSearchingOlder(''), isFalse);
    });

    test('the number is asked without its spaces', () {
      expect(olderSearchTerm('98765 43210'), '9876543210');
    });
  });
}
