'use strict';
const test = require('node:test');
const assert = require('node:assert/strict');
const n = require('../news');

const order = (extra = {}) => ({
  id: 'o1',
  brand: 'Samsung',
  model: 'A54',
  customerName: 'Anand',
  status: 'Received',
  history: [{ kind: 'received', byUid: 'staff1', byName: 'Ravi', at: '2026-12-03T10:00:00Z' }],
  ...extra,
});

test('a repair taken in by staff tells the owners, but not the staff who did it', () => {
  const [item] = n.repairNews(null, order());
  assert.equal(item.kind, 'repair');
  assert.deepEqual(item.to, { admins: true, exceptUid: 'staff1' });
  assert.equal(item.route, '/service/o1');
  assert.deepEqual(n.render(item, 'en'), {
    title: 'New repair: Samsung A54',
    body: 'Anand · taken in by Ravi',
  });
});

test('editing a repair later does not tell the owner again', () => {
  assert.deepEqual(n.repairNews(order(), order({ customerName: 'Anand K' })), []);
});

test('a job given to a technician tells that technician, not the giver', () => {
  const before = order();
  const after = order({ technicianUid: 'tech1', assignedBy: 'owner' });
  const [item] = n.repairNews(before, after);
  assert.equal(item.kind, 'assigned');
  assert.deepEqual(item.to, { uid: 'tech1' });
  // Giving a job to yourself is not news.
  assert.deepEqual(
    n.repairNews(before, order({ technicianUid: 'tech1', assignedBy: 'tech1' })),
    [],
  );
  // The same technician saved again is not news.
  assert.deepEqual(n.repairNews(after, { ...after, notes: 'x' }), []);
  // A finished job is not given to anybody.
  assert.deepEqual(
    n.repairNews(before, order({ technicianUid: 'tech1', assignedBy: 'owner', status: 'Completed' })),
    [],
  );
});

test('a job made Ready by staff tells the owner once', () => {
  const ready = order({
    status: 'Ready',
    history: [
      ...order().history,
      { kind: 'status', detail: 'Ready', byUid: 'tech1', byName: 'Suresh', at: '2026-12-03T12:00:00Z' },
    ],
  });
  const [item] = n.repairNews(order(), ready);
  assert.equal(item.kind, 'ready');
  assert.deepEqual(item.to, { admins: true, exceptUid: 'tech1' });
  assert.equal(n.render(item, 'en').title, 'Ready: Samsung A54');
  assert.deepEqual(n.repairNews(ready, { ...ready, notes: 'x' }), []);
});

test('a bought phone and a completed bill tell the owners', () => {
  const [hs] = n.handsetNews(null, {
    id: 'h1', brand: 'Honor', model: 'Hot 30', sellerName: 'Ramesh',
    addedByUid: 'staff1', addedByName: 'Ravi',
  });
  assert.equal(n.render(hs, 'en').body, 'Ramesh · bought in by Ravi');
  assert.deepEqual(n.handsetNews({ id: 'h1' }, { id: 'h1', addedByUid: 'x' }), []);

  const sale = { id: 's1', status: 'completed', invoiceNumber: 'INV-9', customerName: 'Anand', soldBy: 'Ravi', soldByUid: 'staff1' };
  const [bill] = n.saleNews({ ...sale, status: 'draft' }, sale);
  assert.equal(n.render(bill, 'en').title, 'New bill INV-9');
  // Already completed: a later edit is not a new bill.
  assert.deepEqual(n.saleNews(sale, { ...sale, notes: 'x' }), []);
  // A draft is not a bill yet.
  assert.deepEqual(n.saleNews(null, { ...sale, status: 'draft' }), []);
});

test('a punch request tells the owners; the answer tells the sender', () => {
  const req = { id: 'r1', uid: 'staff1', name: 'Ravi', status: 'pending' };
  const [asked] = n.requestNews(null, req);
  assert.deepEqual(asked.to, { admins: true, exceptUid: 'staff1' });
  assert.equal(n.render(asked, 'en').title, 'Ravi sent a punch request');

  const [answered] = n.requestNews(req, { ...req, status: 'approved' });
  assert.deepEqual(answered.to, { uid: 'staff1' });
  assert.equal(answered.kind, 'requestApproved');
  assert.equal(n.requestNews({ ...req, status: 'approved' }, { ...req, status: 'approved' }).length, 0);
});

test('the words come in the shop language, and an unknown one is English', () => {
  const [item] = n.repairNews(null, order());
  assert.match(n.render(item, 'ta').title, /புதிய பழுது/);
  assert.match(n.render(item, 'hi').title, /नई मरम्मत/);
  assert.equal(n.render(item, 'fr').title, 'New repair: Samsung A54');
});

test('a missing name reads as "someone", never "undefined"', () => {
  const [item] = n.repairNews(null, order({ history: [{ kind: 'received', byUid: 'u', byName: '' }] }));
  const { body } = n.render(item, 'en');
  assert.equal(body, 'Anand · taken in by Someone');
  assert.ok(!/undefined|null/.test(body));
});

test('the promised time is written in the shop clock, the app date style', () => {
  assert.equal(n.formatWhen('2026-12-03T11:00:00Z'), '03/12/2026 4:30 PM');
  assert.equal(n.formatWhen(''), '');
  assert.equal(n.formatWhen('not a date'), '');
  const [item] = n.repairNews(order(), order({ technicianUid: 't', assignedBy: 'o', expectedCompletionAt: '2026-12-03T11:00:00Z' }));
  assert.equal(n.render(item, 'en').body, 'Anand · due 03/12/2026 4:30 PM');
});
