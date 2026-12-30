'use strict';
const test = require('node:test');
const assert = require('node:assert');
const { statusDoc, changed, settingsChanged, makeStatus } = require('../status');

const token = 'tokStatus00000000000001';
const shop = { name: 'Sri Mobiles', phone: '9000000001' };
const options = { language: 'ta', callPhones: { owner: '9000000002', t1: '9000000003' } };
const order = {
  id: 'o1', statusToken: token, orderNumber: 'SRV-1042', brand: 'Redmi', model: 'Note 12',
  status: 'In Progress', technicianUid: 't1', technician: 'Suresh',
  receivedAt: '2026-12-29T10:15:00.000', expectedCompletionAt: '2026-12-31T18:00:00.000',
  customerName: 'Ravi', customerPhone: '9876543210', imei: '123456789012345',
  lockValue: '4321', estimatedPrice: 1500, rawMaterialCost: 450, outsideLabourBy: 'Mani',
  complaintNotes: 'private words', photos: ['fs://x'],
  history: [
    { at: '2026-12-29T10:20:00.000', kind: 'received' },
    { at: '2026-12-29T12:00:00.000', kind: 'status', detail: 'In Progress' },
    { at: '2026-12-29T13:00:00.000', kind: 'status', detail: 'Parts Awaiting' },
    { at: '2026-12-29T14:40:00.000', kind: 'status', detail: 'In Progress' },
    { at: '2026-12-29T14:41:00.000', kind: 'price', detail: '1500' },
  ],
};

test('the public copy holds these fields and nothing else', () => {
  assert.deepStrictEqual(statusDoc(order, shop, options), {
    shopName: 'Sri Mobiles',
    orderNumber: 'SRV-1042',
    device: 'Redmi Note 12',
    status: 'In Progress',
    times: {
      Received: '2026-12-29T10:15:00.000',
      'In Progress': '2026-12-29T14:40:00.000',
      'Parts Awaiting': '2026-12-29T13:00:00.000',
    },
    promisedAt: '2026-12-31T18:00:00.000',
    call: '9000000003',
    language: 'ta',
  });
});

test('nothing private is in it, whatever the repair holds', () => {
  const all = JSON.stringify(statusDoc(order, shop, options));
  for (const secret of ['Ravi', '9876543210', '123456789012345', '4321', '1500', '450',
    'Mani', 'Suresh', 'private words', 'fs://x', 't1']) {
    assert.ok(!all.includes(secret), secret);
  }
});

test('a price is told only when the shop said why it changed', () => {
  const doc = (o) => statusDoc({ ...order, ...o }, shop, options);
  const told = doc({ finalPrice: 1650, priceNote: ' Battery too ' });
  assert.deepStrictEqual([told.priceWas, told.priceNow, told.priceWhy], ['1500', '1650', 'Battery too']);
  // A discount at hand-over is not the change that was explained.
  assert.equal(doc({ finalPrice: 1600, discount: 50, priceNote: 'x' }).priceNow, '1650');
  for (const o of [{ finalPrice: 1650 }, { finalPrice: 1500, priceNote: 'x' }, { priceNote: 'x' },
    { finalPrice: 900, estimatedPrice: 0, priceNote: 'x' },
    { finalPrice: 1650, priceNote: 'x', status: 'Returned' }]) {
    assert.ok(!('priceWhy' in doc(o)), JSON.stringify(o));
  }
  assert.ok(changed(order, { ...order, finalPrice: 1650, priceNote: 'x' }));
});

test('who is called: the technician, else the owner, else the shop', () => {
  const call = (o, opt) => statusDoc({ ...order, ...o }, shop, opt).call;
  assert.equal(call({}, options), '9000000003');
  assert.equal(call({ technicianUid: 't2' }, options), '9000000002');
  assert.equal(call({ technicianUid: '' }, options), '9000000002');
  assert.equal(call({ technicianUid: '' }, {}), '9000000001');
  assert.equal(statusDoc(order, null, null).call, '');
});

test('a repair with no code, or a bad one, has no copy', () => {
  assert.equal(statusDoc({ ...order, statusToken: '' }, shop, options), null);
  assert.equal(statusDoc({ ...order, statusToken: 'a/b' }, shop, options), null);
  assert.equal(statusDoc(null, shop, options), null);
});

test('only a change the customer can see is written', () => {
  assert.equal(changed(order, { ...order, estimatedPrice: 9, imei: '1' }), false);
  assert.equal(changed(order, { ...order, status: 'Ready' }), true);
  assert.equal(changed(order, { ...order, technicianUid: '' }), true);
  assert.equal(changed({ ...order, statusToken: '' }, order), true);
  assert.equal(changed(order, null), true);
  assert.equal(settingsChanged({ callPhones: { a: '1' }, brands: [1] }, { callPhones: { a: '1' } }), false);
  assert.equal(settingsChanged({ callPhones: { a: '1' } }, { callPhones: { a: '2' } }), true);
});

/** A database just big enough: documents by path. */
function fakeDb(docs) {
  const ref = (path) => ({
    path,
    get: async () => ({ exists: path in docs, data: () => docs[path] }),
    set: async (d) => { docs[path] = d; },
    delete: async () => { delete docs[path]; },
  });
  return {
    doc: ref,
    collection: (path) => ({
      doc: (id) => ref(`${path}/${id}`),
      where: (field, op, wanted) => ({
        get: async () => ({
          docs: Object.keys(docs).filter((p) => p.startsWith(`${path}/`) &&
            wanted.includes(docs[p][field])).map((p) => ({ data: () => docs[p] })),
        }),
      }),
    }),
    batch: () => {
      const todo = [];
      return {
        set: (r, d) => todo.push(() => r.set(d)),
        commit: async () => { for (const f of todo) await f(); },
      };
    },
  };
}

test('the copy follows the repair, the numbers, and goes with it', async () => {
  const docs = {
    'shops/s': shop,
    'shops/s/settings/options': options,
    'shops/s/service_orders/o1': order,
    'shops/s/service_orders/o2': { ...order, statusToken: '' },
  };
  const s = makeStatus({ db: fakeDb(docs) });
  const at = `repairStatus/${token}`;
  await s.onRepair('s', 'o1', null, order);
  assert.equal(docs[at].status, 'In Progress');

  const ready = { ...order, status: 'Ready' };
  docs['shops/s/service_orders/o1'] = ready;
  await s.onRepair('s', 'o1', order, ready);
  assert.equal(docs[at].status, 'Ready');

  const next = { callPhones: { owner: '9000000009' } };
  await s.onSettings('s', options, next);
  assert.equal(docs[at].call, '9000000009');
  assert.deepStrictEqual(Object.keys(docs).filter((p) => p.startsWith('repairStatus/')), [at]);

  // An older change that arrives late does not put the old status back.
  await s.onRepair('s', 'o1', null, order);
  assert.equal(docs[at].status, 'Ready');

  delete docs['shops/s/service_orders/o1'];
  await s.onRepair('s', 'o1', ready, null);
  assert.equal(at in docs, false);
});
