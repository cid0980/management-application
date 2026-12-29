import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/service_repository.dart';
import 'package:fm_shop/domain/service/raw_buy.dart';
import 'package:fm_shop/domain/service/service_order.dart';

const _two = [
  RawBuy(supplier: 'Ritchie Mobiles', amount: 300),
  RawBuy(supplier: 'Kumar Traders', amount: 150),
];

ServiceOrder _job({num raw = 450, List<RawBuy> from = _two}) => ServiceOrder(
  id: 'a',
  orderNumber: 'SO-1',
  customerName: 'Ramesh K',
  customerPhone: '9876543210',
  brand: 'Samsung',
  model: 'Galaxy M14',
  rawMaterialCost: raw,
  rawMaterialFrom: from,
);

void main() {
  test('the suppliers of a job are written and read back', () {
    final back = ServiceOrder.fromMap('a', _job().toMap());
    expect(back.rawMaterialFrom, _two);
    expect(back.toMap()['rawMaterialSuppliers'], [
      'ritchie mobiles',
      'kumar traders',
    ]);
    expect(back.boughtRawFrom('ritchie  MOBILES'), isTrue);
    expect(back.boughtRawFrom('Raj'), isFalse);
  });

  test('a job from before has none, and taking them off is written', () {
    final old = _job().toMap()
      ..remove('rawMaterialFrom')
      ..remove('rawMaterialSuppliers');
    expect(ServiceOrder.fromMap('a', old).rawMaterialFrom, isEmpty);
    final cleared = _job(from: const []).toMap();
    expect(cleared['rawMaterialFrom'], isEmpty);
    expect(cleared['rawMaterialSuppliers'], isEmpty);
  });

  test('a list that no longer adds up to the cost is not shown', () {
    final map = _job().toMap()..['rawMaterialCost'] = 500;
    expect(ServiceOrder.fromMap('a', map).rawMaterialFrom, isEmpty);
  });

  test('the store: the list decides the cost, a cost alone drops an old list, '
      'an empty list takes it off', () async {
    final store = InMemoryServiceStore(seed: [_job(raw: 0, from: const [])]);
    addTearDown(store.dispose);
    var job = await store.setCosts('a', rawMaterial: 9, rawFrom: _two);
    expect(job.rawMaterialCost, 450);
    expect(await store.fetchRawMaterialJobs('Kumar Traders'), hasLength(1));

    job = await store.setCosts('a', rawMaterial: 450);
    expect(job.rawMaterialFrom, _two);
    job = await store.setCosts('a', outsideLabour: 50);
    expect(job.rawMaterialFrom, _two);

    job = await store.setCosts('a', rawMaterial: 600);
    expect(job.rawMaterialFrom, isEmpty);
    expect(job.rawMaterialCost, 600);

    await store.setCosts('a', rawFrom: _two);
    job = await store.setCosts(
      'a',
      rawMaterial: 0,
      rawFrom: const [],
      rawNone: true,
    );
    expect(job.rawMaterialFrom, isEmpty);
    expect(job.rawCostNone, isTrue);
  });
}
