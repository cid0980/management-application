import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/firestore_tac_registry.dart';

void main() {
  test('a model is one read the first time and none after that', () async {
    var reads = 0;
    final registry = FirestoreTacRegistry(
      fetch: (tac) async {
        reads++;
        expect(tac, '35999911');
        return {'brand': 'REALME', 'specs': 'Narzo 70 RMX3868 2024'};
      },
    );
    final first = await registry.find('359999111234567');
    expect(first.checked, isTrue);
    expect(first.entry!.brand, 'Realme');
    expect(first.entry!.model, 'Narzo 70 RMX3868 2024');
    final again = await registry.find('359999119999999');
    expect(again.entry!.model, 'Narzo 70 RMX3868 2024');
    expect(reads, 1);
    // The instant lookup now knows it too.
    expect(registry.lookup('359999110000000')!.brand, 'Realme');
  });

  test('a TAC the table lacks is remembered as missing, one read', () async {
    var reads = 0;
    final registry = FirestoreTacRegistry(
      fetch: (_) async {
        reads++;
        return null;
      },
    );
    for (var i = 0; i < 3; i++) {
      final a = await registry.find('99999999123456');
      expect(a.entry, isNull);
      expect(a.checked, isTrue);
    }
    expect(reads, 1);
  });

  test('when the table cannot be asked it says so, and asks again next '
      'time', () async {
    var reads = 0;
    var online = false;
    final registry = FirestoreTacRegistry(
      fetch: (_) async {
        reads++;
        if (!online) throw Exception('unavailable');
        return {'brand': 'VIVO', 'specs': 'Y28'};
      },
    );
    final down = await registry.find('86000000123456');
    expect(down.entry, isNull);
    expect(down.checked, isFalse);
    online = true;
    final up = await registry.find('86000000123456');
    expect(up.entry!.model, 'Y28');
    expect(reads, 2);
  });

  test('a built-in model answers even when the table is unreachable', () async {
    final registry = FirestoreTacRegistry(fetch: (_) async => throw 'down');
    final a = await registry.find('35301210999999');
    expect(a.entry!.brand, 'Apple');
    expect(a.checked, isTrue);
  });

  test('fewer than eight digits asks nothing', () async {
    var reads = 0;
    final registry = FirestoreTacRegistry(
      fetch: (_) async {
        reads++;
        return null;
      },
    );
    final a = await registry.find('1234');
    expect(a.entry, isNull);
    expect(reads, 0);
  });
}
