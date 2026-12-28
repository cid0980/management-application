'use strict';
// The same cases as test/domain/stock_match_test.dart: the app's card and
// the closed-app push must agree.
const test = require('node:test');
const assert = require('node:assert/strict');
const m = require('../matches');
const n = require('../news');

const asked = '2026-12-20T10:00:00Z';
const came = '2026-12-24T09:00:00Z';
const enquiry = (extra = {}) => ({
  id: 'e1',
  customerName: 'Ravi',
  customerPhone: '9876543210',
  about: 'Second-hand handset',
  brand: 'Samsung',
  model: 'M30',
  status: 'Open',
  askedAt: asked,
  ...extra,
});
const phone = (extra = {}) => ({
  id: 'p1',
  brand: 'Samsung',
  model: 'M31',
  askingPrice: 10500,
  status: 'available',
  createdAt: came,
  ...extra,
});

test('the series is the letters in front of the number', () => {
  assert.equal(m.phoneKey('Samsung', 'Galaxy M30s').series, 'm');
  assert.equal(m.phoneKey('Samsung', 'Samsung Galaxy M30').model, 'm30');
  assert.equal(m.phoneKey('Redmi', 'Note 12').series, 'redmi note');
  assert.equal(m.phoneKey('Xiaomi', 'Redmi Note 12 Pro').series, 'redmi note');
  assert.equal(m.phoneKey('Redmi', 'Note 12').brand, 'xiaomi');
  assert.equal(m.phoneKey('Apple', '13').series, 'iphone');
  assert.equal(m.phoneKey('Apple', 'iPhone 14').series, 'iphone');
});

test('same series inside 2,000 of the budget: call now', () => {
  const [x] = m.matchesFor(phone(), [enquiry({ budget: 10000 })], []);
  assert.equal(x.callNow, true);
  assert.equal(x.basis, 'budget');
  assert.equal(x.asked, 'Samsung M30');
});

test('same series outside the window: maybe', () => {
  const [x] = m.matchesFor(phone({ askingPrice: 15000 }), [enquiry({ budget: 10000 })], []);
  assert.equal(x.callNow, false);
});

test('the most they will pay widens the top of the window', () => {
  const [x] = m.matchesFor(
    phone({ askingPrice: 13500 }),
    [enquiry({ budget: 10000, maxBudget: 12000 })],
    [],
  );
  assert.equal(x.callNow, true);
});

test('the same model is call now whatever the price', () => {
  const [x] = m.matchesFor(
    phone({ model: 'Galaxy M30', askingPrice: 30000 }),
    [enquiry({ budget: 10000 })],
    [],
  );
  assert.equal(x.callNow, true);
  assert.equal(x.sameModel, true);
});

test('brand alone is not a match: an S24 for an M30 enquiry', () => {
  assert.deepEqual(m.matchesFor(phone({ model: 'S24' }), [enquiry({ budget: 10000 })], []), []);
  assert.deepEqual(m.matchesFor(phone({ brand: 'Vivo', model: 'M30' }), [enquiry()], []), []);
});

test('no budget: the last price the shop sold that model at', () => {
  const sold = [
    { id: 's1', brand: 'Samsung', model: 'M30', status: 'sold', soldPrice: 8000, soldAt: '2026-11-01T00:00:00Z' },
    { id: 's2', brand: 'Samsung', model: 'M30', status: 'sold', soldPrice: 11000, soldAt: '2026-12-01T00:00:00Z' },
  ];
  const [x] = m.matchesFor(phone(), [enquiry()], sold);
  assert.equal(x.basis, 'lastSold');
  assert.equal(x.basisPrice, 11000);
  assert.equal(x.callNow, true);
});

test('no budget and never sold: only a maybe', () => {
  const [x] = m.matchesFor(phone(), [enquiry()], []);
  assert.equal(x.basis, 'none');
  assert.equal(x.callNow, false);
});

test('a phone that cannot be sold yet is not matched until it can (flow review #25)', () => {
  assert.deepEqual(m.matchesFor(phone({ askingPrice: 0 }), [enquiry({ budget: 10000 })], []), []);
  assert.deepEqual(
    m.matchesFor(phone({ model: 'M30', askingPrice: 0 }), [enquiry({ budget: 10000 })], []),
    [],
  );
  assert.deepEqual(
    m.matchesFor(phone({ model: 'M30', status: 'repairing' }), [enquiry({ budget: 10000 })], []),
    [],
  );
  assert.equal(
    m.matchesFor(phone({ model: 'M30' }), [enquiry({ budget: 10000 })], [])[0].callNow,
    true,
  );
});

test('closed, repair and earlier enquiries are left alone', () => {
  assert.deepEqual(m.matchesFor(phone(), [enquiry({ status: 'Won' })], []), []);
  assert.deepEqual(m.matchesFor(phone(), [enquiry({ status: 'lost' })], []), []);
  assert.deepEqual(m.matchesFor(phone(), [enquiry({ about: 'Repair' })], []), []);
  // The phone was already in the shop when they asked.
  assert.deepEqual(m.matchesFor(phone(), [enquiry({ askedAt: '2026-12-24T12:00:00Z' })], []), []);
});

test('another phone they asked about counts too', () => {
  const [x] = m.matchesFor(
    phone({ brand: 'Vivo', model: 'Y22', askingPrice: 9000 }),
    [enquiry({ budget: 10000, moreModels: ['Vivo Y21'] })],
    [],
  );
  assert.equal(x.asked, 'Vivo Y21');
  assert.equal(x.callNow, true);
});

test('the push goes to everybody, once per enquiry and phone', () => {
  const [item] = m.matchNews(phone(), [enquiry({ budget: 10000 })], []);
  assert.equal(item.key, 'match:e1:p1');
  assert.deepEqual(item.to, { everyone: true });
  assert.equal(item.route, '/enquiries/e1?phone=p1');
  assert.deepEqual(n.render(item, 'en'), {
    title: 'A phone came in for Ravi',
    body: 'Samsung M31 · they asked about a Samsung M30. Give them a call.',
  });
  const [maybe] = m.matchNews(phone({ askingPrice: 20000 }), [enquiry({ budget: 10000 })], []);
  assert.equal(maybe.kind, 'enquiryMaybe');
  assert.equal(n.render(maybe, 'ta').title, 'Ravi அவர்களுக்கு ஒரு போன் பொருந்தலாம்');
  assert.ok(n.render(maybe, 'hi').body.includes('Samsung M30'));
  // A sold phone tells nobody.
  assert.deepEqual(m.matchNews(phone({ status: 'Sold' }), [enquiry()], []), []);
});
