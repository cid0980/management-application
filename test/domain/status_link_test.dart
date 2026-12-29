import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/service/service_order.dart';
import 'package:fm_shop/domain/service/status_link.dart';
import 'package:fm_shop/domain/settings/shop_settings.dart';

ServiceOrder _job(String id, {String stock = '', String token = ''}) =>
    ServiceOrder(
      id: id,
      customerName: 'Ramesh K',
      customerPhone: '9876543210',
      brand: 'Samsung',
      model: 'Galaxy M14',
      stockDeviceId: stock,
      statusToken: token,
    );

void main() {
  test('a new repair gets its code once, and an edit keeps it', () async {
    final store = InMemoryServiceStore(seed: const []);
    addTearDown(store.dispose);
    final saved = await store.save(_job('a'));
    expect(saved.statusToken, matches(RegExp(r'^[A-Za-z0-9_-]{20,64}$')));
    // The form does not carry it: an edit neither changes nor clears it.
    final edited = await store.save(
      _job('a').copyWith(brand: 'Redmi', orderNumber: saved.orderNumber),
      opened: saved,
    );
    expect(edited.brand, 'Redmi');
    expect(edited.statusToken, saved.statusToken);
    final other = await store.save(_job('b'));
    expect(other.statusToken, isNot(saved.statusToken));
  });

  test("the shop's own phone gets none; a job from before gets one when a "
      'link is sent', () async {
    final store = InMemoryServiceStore(seed: [_job('old')]);
    addTearDown(store.dispose);
    expect(store.byId('old')!.statusToken, isEmpty);
    final given = await store.ensureStatusToken('old');
    expect(given.statusToken, isNotEmpty);
    expect(
      (await store.ensureStatusToken('old')).statusToken,
      given.statusToken,
    );
    expect((await store.save(_job('s', stock: 'd1'))).statusToken, isEmpty);
  });

  test('the link, and none without an address or a code', () {
    expect(
      statusLink('https://shop.example', 'abc').toString(),
      'https://shop.example/status/abc',
    );
    expect(statusLink('https://shop.example/', ''), isNull);
    expect(statusLink('', 'abc'), isNull);
    expect(statusLink('shop.example', 'abc'), isNull);
  });

  test('the call numbers are kept under the uid as it is written', () {
    final s = ShopSettings.fromMap({
      'callPhones': {'aBcD12': ' 9000000003 ', 'owner': '9000000002', 'x': ''},
    });
    expect(s.callPhones, {'aBcD12': '9000000003', 'owner': '9000000002'});
    expect(ShopSettings.fromMap(s.toMap()).callPhones, s.callPhones);
    expect(ShopSettings.fromMap(const {}).callPhones, isEmpty);
  });
}
