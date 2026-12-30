// The customer's repair status page (hosting/status.html) against the real
// rules: it reads one public copy by its code, and can do nothing else. The
// copy itself is the server's (functions/status.js).
//
//   firebase emulators:exec --only firestore --project fm-shop-rules-test \
//     "node test/rules/status_page.test.mjs firestore.rules"
import {
  assertFails, assertSucceeds, initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import {
  collection, deleteDoc, doc, getDoc, getDocs, setDoc,
} from 'firebase/firestore';

const require = createRequire(import.meta.url);
const S = require('../../hosting/status-core.js');

let passed = 0, failed = 0;
async function check(name, fn) {
  try { await fn(); console.log(`  PASS  ${name}`); passed++; }
  catch (e) { console.log(`  FAIL  ${name}\n        ${e.message}`); failed++; }
}
function expect(actual, wanted, what) {
  if (JSON.stringify(actual) !== JSON.stringify(wanted)) {
    throw new Error(`${what}: wanted ${JSON.stringify(wanted)}, got ${JSON.stringify(actual)}`);
  }
}
const line = (r) => S.stepsOf(r).map((s) => `${s.status}:${s.state}`).join(' ');

await check('the steps for each status', () => {
  const at = { times: { Received: 'a', Ready: 'b' } };
  expect(line({ ...at, status: 'Received' }),
    'Received:now In Progress:next Ready:next Completed:next', 'received');
  expect(line({ ...at, status: 'Parts Awaiting' }),
    'Received:done In Progress:done Parts Awaiting:now Ready:next Completed:next', 'parts');
  expect(line({ ...at, status: 'Ready' }),
    'Received:done In Progress:done Ready:now Completed:next', 'ready');
  expect(line({ ...at, status: 'Completed' }),
    'Received:done In Progress:done Ready:done Completed:done', 'given back');
  expect(line({ times: {}, status: 'Returned' }),
    'Received:done In Progress:done Returned:done', 'returned, never ready');
  // Put back to the bench after Ready: the old Ready time is not shown.
  expect(S.stepsOf({ ...at, status: 'In Progress' })[2].at, '', 'old ready time');
});
await check('the call button', () => {
  expect(S.callLink('9000000001'), 'tel:+919000000001', 'ten digits');
  expect(S.callLink('+91 90000 00001'), 'tel:+919000000001', 'with +91');
  expect(S.callLink(''), null, 'none');
  expect(S.callLink('javascript:1'), null, 'not a number');
});
await check('the code in the address', () => {
  expect(S.tokenFrom('/status/tokStatus00000000000001'), 'tokStatus00000000000001', 'good');
  expect(S.tokenFrom('/status/check'), null, 'the check page');
  expect(S.tokenFrom('/status/a/b'), null, 'a path');
});

const project = 'fm-shop-status-page-test';
const env = await initializeTestEnvironment({
  projectId: project,
  firestore: { rules: readFileSync(process.argv[2], 'utf8'), host: '127.0.0.1', port: 8080 },
});
const o = { api: 'http://127.0.0.1:8080/v1', project };
const token = 'tokStatus00000000000001';
await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  await setDoc(doc(db, 'repairStatus', token), {
    shopName: 'Sri Mobiles', orderNumber: 'SRV-1042', device: 'Redmi Note 12',
    status: 'In Progress', times: { Received: '2026-12-29T10:15:00.000' },
    promisedAt: '', call: '9000000001', language: 'ta',
    priceWas: '800', priceNow: '950', priceWhy: 'Battery too',
  });
  await setDoc(doc(db, 'shops', 'shop-a'), { name: 'Sri Mobiles', ownerUid: 'boss' });
  await setDoc(doc(db, 'shops', 'shop-a', 'members', 'boss'), { role: 'admin' });
});

await check('the page reads the repair by its code, with no account', async () => {
  const r = await S.fetchRepair(token, o);
  expect(r.status, 'ok', 'status');
  expect(r.repair.device, 'Redmi Note 12', 'device');
  expect(r.repair.times.Received, '2026-12-29T10:15:00.000', 'time');
  expect(r.repair.language, 'ta', 'language');
  expect(r.repair.priceNow, '950', 'price now');
  expect(r.repair.priceWhy, 'Battery too', 'why');
});
await check('a code nobody has is said to be missing', async () => {
  expect((await S.fetchRepair('tokStatus99999999999999', o)).status, 'missing', 'status');
});
await check('nobody lists them or writes one, the shop owner neither', async () => {
  for (const db of [env.unauthenticatedContext().firestore(),
    env.authenticatedContext('boss').firestore()]) {
    await assertSucceeds(getDoc(doc(db, 'repairStatus', token)));
    await assertFails(getDocs(collection(db, 'repairStatus')));
    await assertFails(setDoc(doc(db, 'repairStatus', token), { status: 'Ready' }));
    await assertFails(setDoc(doc(db, 'repairStatus', 'tokStatus00000000000002'), { status: 'Ready' }));
    await assertFails(deleteDoc(doc(db, 'repairStatus', token)));
  }
});

await env.cleanup();
console.log(`\n${passed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
