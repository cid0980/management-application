import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/devices/tac_registry.dart';

void main() {
  tableRules();
  final registry = SeedTacRegistry();

  group('a TAC lookup takes whatever the scanner gave it', () {
    test('a full IMEI', () {
      final entry = registry.lookup('354879104523681');
      expect(entry!.brand, 'Samsung');
      expect(entry.model, 'Galaxy A54');
    });

    test('a bare TAC', () {
      expect(registry.lookup('35487910')!.brand, 'Samsung');
    });

    test('an IMEI with spaces and dashes', () {
      expect(registry.lookup('354 879-104 523681')!.brand, 'Samsung');
    });
  });

  group('not knowing is the ordinary case, not an error', () {
    test('a TAC the table does not have is null', () {
      // The table is never complete, and most of the shop's stock is not in
      // it. The intake form opens either way.
      expect(registry.lookup('99999999999999'), isNull);
    });

    test('too few digits to carry a TAC is null', () {
      expect(registry.lookup('26001'), isNull);
      expect(registry.lookup(''), isNull);
      expect(registry.lookup(null), isNull);
    });
  });

  test('the seed table has no duplicate TACs', () {
    final tacs = kSeedTacTable.map((e) => e.tac).toList();
    expect(tacs.toSet(), hasLength(tacs.length));
    expect(tacs.every((t) => t.length == 8), isTrue);
  });

  test('the device string skips the parts that are not filled in', () {
    expect(
      const TacEntry(tac: '1', brand: 'Samsung', model: 'A54').device,
      'Samsung A54',
    );
    expect(
      const TacEntry(
        tac: '1',
        brand: 'Samsung',
        model: 'A54',
        variant: '5G',
      ).device,
      'Samsung A54 5G',
    );
  });

  test('a custom table can be injected, which is how the real one arrives', () {
    final custom = SeedTacRegistry(const [
      TacEntry(tac: '12345678', brand: 'Nothing', model: 'Phone 2a'),
    ]);
    expect(custom.lookup('123456789012345')!.brand, 'Nothing');
    expect(custom.lookup('354879104523681'), isNull);
  });
}

void tableRules() {
  group('what a scan may put into a form', () {
    const samsung = TacEntry(
      tac: '35487910',
      brand: 'Samsung',
      model: 'Galaxy A54',
    );

    test('fills an empty brand and model', () {
      final fill = planTacFill(samsung, brand: '', model: '');
      expect(fill.brand, 'Samsung');
      expect(fill.model, 'Galaxy A54');
      expect(fill.differs, isFalse);
    });

    test('never replaces what somebody typed, and says it differs', () {
      final fill = planTacFill(samsung, brand: 'Vivo', model: 'T2x');
      expect(fill.brand, isNull);
      expect(fill.model, isNull);
      expect(fill.differs, isTrue);
    });

    test('the same thing typed in other letters is not a difference', () {
      final fill = planTacFill(samsung, brand: 'SAMSUNG', model: 'galaxy a54');
      expect(fill.differs, isFalse);
      expect(fill.brand, isNull);
    });

    test('fills only the box that is empty', () {
      final fill = planTacFill(samsung, brand: 'Samsung', model: '');
      expect(fill.brand, isNull);
      expect(fill.model, 'Galaxy A54');
    });

    test("the shop's own spelling of the brand wins", () {
      final fill = planTacFill(
        const TacEntry(tac: '1', brand: 'Oneplus', model: 'Nord'),
        brand: '',
        model: '',
        shopBrands: ['OnePlus', 'Samsung'],
      );
      expect(fill.brand, 'OnePlus');
    });
  });

  group('rows of the loaded table', () {
    test('brand letters are tidied, short makers stay as they are', () {
      expect(tidyBrand('SAMSUNG'), 'Samsung');
      expect(tidyBrand('  xiaomi  '), 'Xiaomi');
      expect(tidyBrand('LG'), 'LG');
      expect(tidyBrand('TECNO MOBILE'), 'Tecno Mobile');
    });

    test('a row becomes an entry, with specs as the model', () {
      final e = tacEntryFromMap('35301210', {
        'brand': 'APPLE',
        'specs': ' iPhone 11 A2221 2019 ',
      });
      expect(e!.brand, 'Apple');
      expect(e.model, 'iPhone 11 A2221 2019');
    });

    test('an empty or missing row is no entry', () {
      expect(tacEntryFromMap('1', null), isNull);
      expect(tacEntryFromMap('1', {'brand': ' ', 'specs': ''}), isNull);
    });

    test('the key is the first eight digits of whatever was scanned', () {
      expect(tacKey('354 879-104 523681'), '35487910');
      expect(tacKey('1234567'), isNull);
      expect(tacKey(null), isNull);
    });
  });
}
