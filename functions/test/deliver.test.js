'use strict';
// Delivery against the Firestore emulator (skipped when it is not running):
//   firebase emulators:exec --only firestore "npm test"
// or start the emulator and set FIRESTORE_EMULATOR_HOST=127.0.0.1:8081.
const test = require('node:test');
const assert = require('node:assert/strict');

const host = process.env.FIRESTORE_EMULATOR_HOST;
const skip = host ? false : 'FIRESTORE_EMULATOR_HOST is not set';

const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { makeDeliver, CHANNEL } = require('../deliver');
const news = require('../news');

let n = 0;
function setup() {
  const app = initializeApp({ projectId: 'demo-fm-push' }, `t${++n}`);
  const db = getFirestore(app);
  const sent = [];
  const staleCodes = new Set();
  const messaging = {
    async sendEachForMulticast(msg) {
      sent.push(msg);
      return {
        successCount: msg.tokens.filter((t) => !staleCodes.has(t)).length,
        failureCount: msg.tokens.filter((t) => staleCodes.has(t)).length,
        responses: msg.tokens.map((t) =>
          staleCodes.has(t)
            ? { success: false, error: { code: 'messaging/registration-token-not-registered' } }
            : { success: true },
        ),
      };
    },
  };
  const logger = { info() {}, warn() {} };
  const d = makeDeliver({ db, messaging, serverTime: () => FieldValue.serverTimestamp(), logger });
  return { db, sent, staleCodes, ...d };
}

async function shop(db, id, { language } = {}) {
  const base = db.doc(`shops/${id}`);
  await base.collection('members').doc('owner').set({ role: 'admin' });
  await base.collection('members').doc('owner2').set({ role: 'admin' });
  await base.collection('members').doc('ravi').set({ role: 'staff' });
  await base.collection('pushTokens').doc('tok-owner').set({ token: 'tok-owner', uid: 'owner' });
  await base.collection('pushTokens').doc('tok-owner2').set({ token: 'tok-owner2', uid: 'owner2' });
  await base.collection('pushTokens').doc('tok-ravi').set({ token: 'tok-ravi', uid: 'ravi' });
  if (language) await base.collection('settings').doc('options').set({ language });
}

const repair = {
  id: 'o1', brand: 'Samsung', model: 'A54', customerName: 'Anand', status: 'Received',
  history: [{ kind: 'received', byUid: 'ravi', byName: 'Ravi' }],
};

test('staff take in a repair: every admin is told, the staff member is not', { skip }, async () => {
  const t = setup();
  await shop(t.db, 'shop-a');
  await t.deliver('shop-a', news.repairNews(null, repair));
  assert.equal(t.sent.length, 1);
  const msg = t.sent[0];
  assert.deepEqual([...msg.tokens].sort(), ['tok-owner', 'tok-owner2']);
  assert.equal(msg.notification.title, 'New repair: Samsung A54');
  assert.equal(msg.data.route, '/service/o1');
  assert.equal(msg.android.notification.channelId, CHANNEL);
  assert.equal(msg.android.priority, 'high');
});

test('the same event is told once, however many times the trigger runs', { skip }, async () => {
  const t = setup();
  await shop(t.db, 'shop-b');
  const items = news.repairNews(null, repair);
  await t.deliver('shop-b', items);
  await t.deliver('shop-b', items);
  await t.deliver('shop-b', items);
  assert.equal(t.sent.length, 1);
});

test('the words follow the shop language', { skip }, async () => {
  const t = setup();
  await shop(t.db, 'shop-ta', { language: 'ta' });
  await t.deliver('shop-ta', news.repairNews(null, repair));
  assert.match(t.sent[0].notification.title, /புதிய பழுது/);
});

test('a job given to a technician reaches only that technician', { skip }, async () => {
  const t = setup();
  await shop(t.db, 'shop-c');
  const after = { ...repair, technicianUid: 'ravi', assignedBy: 'owner' };
  await t.deliver('shop-c', news.repairNews(repair, after));
  assert.equal(t.sent.length, 1);
  assert.deepEqual(t.sent[0].tokens, ['tok-ravi']);
});

test('somebody who has left the shop is not told', { skip }, async () => {
  const t = setup();
  await shop(t.db, 'shop-d');
  await t.db.doc('shops/shop-d/members/ravi').delete();
  const after = { ...repair, technicianUid: 'ravi', assignedBy: 'owner' };
  await t.deliver('shop-d', news.repairNews(repair, after));
  assert.equal(t.sent.length, 0);
});

test('a phone that no longer answers is forgotten', { skip }, async () => {
  const t = setup();
  await shop(t.db, 'shop-e');
  t.staleCodes.add('tok-owner2');
  await t.deliver('shop-e', news.repairNews(null, repair));
  const left = (await t.db.collection('shops/shop-e/pushTokens').get()).docs.map((d) => d.id).sort();
  assert.deepEqual(left, ['tok-owner', 'tok-ravi']);
});

test("another shop's phones are never reached", { skip }, async () => {
  const t = setup();
  await shop(t.db, 'shop-f');
  await shop(t.db, 'shop-g');
  await t.deliver('shop-f', news.repairNews(null, repair));
  const all = t.sent.flatMap((m) => m.tokens);
  assert.equal(all.length, 2);
  // Every token read came from shop-f's own list.
  const g = (await t.db.collection('shops/shop-g/pushLog').get()).size;
  assert.equal(g, 0);
});

test('nobody signed in on a phone: nothing is sent and nothing breaks', { skip }, async () => {
  const t = setup();
  await t.db.doc('shops/shop-h/members/owner').set({ role: 'admin' });
  await t.deliver('shop-h', news.repairNews(null, repair));
  assert.equal(t.sent.length, 0);
});

test('after a push goes out the shop is marked so phones know push works', { skip }, async () => {
  const t = setup();
  await shop(t.db, 'shop-i');
  assert.equal((await t.db.doc('shops/shop-i/pushStatus/server').get()).exists, false);
  await t.deliver('shop-i', news.repairNews(null, repair));
  const mark = await t.db.doc('shops/shop-i/pushStatus/server').get();
  assert.equal(mark.exists, true);
  assert.ok(mark.data().lastSentAt);
});

test('a push that reached nobody does not mark the shop', { skip }, async () => {
  const t = setup();
  await shop(t.db, 'shop-j');
  t.staleCodes.add('tok-owner');
  t.staleCodes.add('tok-owner2');
  await t.deliver('shop-j', news.repairNews(null, repair));
  assert.equal((await t.db.doc('shops/shop-j/pushStatus/server').get()).exists, false);
});
