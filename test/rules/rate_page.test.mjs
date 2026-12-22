// The customer's rating page (hosting/rate.html) against the real rules.
//
// The page has no account and no key: it reads one rating by its code and
// answers it once through the database's public REST address. These drive
// the page's own logic (hosting/rate-core.js) against the emulator, so what
// the page does is what the rules allow — nothing more.
//
//   firebase emulators:exec --only firestore --project fm-shop-rules-test \
//     "node test/rules/rate_page.test.mjs firestore.rules"
import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { doc, getDoc, setDoc } from 'firebase/firestore';

const require = createRequire(import.meta.url);
const R = require('../../hosting/rate-core.js');

const project = 'fm-shop-rate-page-test';
const env = await initializeTestEnvironment({
  projectId: project,
  firestore: {
    rules: readFileSync(process.argv[2], 'utf8'),
    host: '127.0.0.1',
    port: 8080,
  },
});
const o = { api: 'http://127.0.0.1:8080/v1', project };

let passed = 0, failed = 0;
async function check(name, fn) {
  try { await fn(); console.log(`  PASS  ${name}`); passed++; }
  catch (e) { console.log(`  FAIL  ${name}\n        ${e.message}`); failed++; }
}
function expect(actual, wanted, what) {
  if (actual !== wanted) {
    throw new Error(`${what}: wanted ${JSON.stringify(wanted)}, got ${JSON.stringify(actual)}`);
  }
}

const open = 'tokOpen0000000000000001';
const done = 'tokDone0000000000000002';
const request = {
  shopId: 'shop-a', orderId: 'o1', orderNumber: 'R-104', shopName: 'Sri Mobiles',
  device: 'Redmi Note 12', customerFirstName: 'Ravi', createdAt: '2026-12-12T10:00:00Z',
  stars: null, comment: '', ratedAt: null,
};
await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  await setDoc(doc(db, 'ratings', open), request);
  await setDoc(doc(db, 'ratings', done), { ...request, stars: 4, ratedAt: new Date() });
});
async function stored(token) {
  let data;
  await env.withSecurityRulesDisabled(async (ctx) => {
    data = (await getDoc(doc(ctx.firestore(), 'ratings', token))).data();
  });
  return data;
}

console.log('the rating page');

await check('the code is read from the link, and nothing else is', async () => {
  expect(R.tokenFrom('/rate/' + open), open, 'code');
  expect(R.tokenFrom('/rate/' + open + '/'), open, 'code with slash');
  expect(R.tokenFrom('/rate/'), null, 'no code');
  expect(R.tokenFrom('/rate/../shops/x'), null, 'a path');
});

await check('it shows what is on the job card, with no sign-in', async () => {
  const r = await R.fetchRating(open, o);
  expect(r.status, 'ok', 'status');
  expect(r.rating.shopName, 'Sri Mobiles', 'shop');
  expect(r.rating.device, 'Redmi Note 12', 'device');
  expect(r.rating.orderNumber, 'R-104', 'job');
  expect(r.rating.answered, false, 'answered');
});

await check('a code that does not exist says so', async () => {
  expect((await R.fetchRating('tokNope000000000000000', o)).status, 'missing', 'status');
});

await check('a rated job shows as rated', async () => {
  const r = await R.fetchRating(done, o);
  expect(r.rating.answered, true, 'answered');
});

await check('no stars, or a long comment, is stopped on the page', async () => {
  expect(R.problemWith(0, ''), 'stars', 'no stars');
  expect(R.problemWith(6, ''), 'stars', 'six');
  expect(R.problemWith(5, 'x'.repeat(501)), 'long', 'long');
  expect(R.problemWith(5, 'Good'), null, 'fine');
});

await check('a long comment is refused by the database too', async () => {
  const res = await R.sendAnswer(open, 5, 'x'.repeat(501), o);
  expect(res, 'error', 'result');
  expect((await stored(open)).stars, null, 'stars untouched');
});

await check('the answer is saved once, at the server\'s time', async () => {
  const res = await R.sendAnswer(open, 5, '  Quick and honest ', o);
  expect(res, 'sent', 'result');
  const d = await stored(open);
  expect(d.stars, 5, 'stars');
  expect(d.comment, 'Quick and honest', 'comment');
  if (!d.ratedAt || typeof d.ratedAt.toDate !== 'function') throw new Error('no server time');
  expect(d.shopName, 'Sri Mobiles', 'the rest untouched');
});

await check('a second answer is refused and said as "already rated"', async () => {
  const res = await R.sendAnswer(open, 1, 'changed my mind', o);
  expect(res, 'already', 'result');
  expect((await stored(open)).stars, 5, 'first answer stands');
});

await check('an answer to a code that does not exist says so', async () => {
  expect(await R.sendAnswer('tokNope000000000000000', 5, '', o), 'missing', 'result');
});

// Owner, 2026-12-22: the optional questions after the stars.
const extra = 'tokExtra000000000000003';
const bad = 'tokBad00000000000000004';
await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  await setDoc(doc(db, 'ratings', extra), request);
  await setDoc(doc(db, 'ratings', bad), request);
});

await check('yes/no answers and reasons are saved with the stars', async () => {
  const res = await R.sendAnswer(extra, 5, '', o,
    { answers: { service: true, staff: false, made: 'up' }, reasons: ['fast', 'late'] });
  expect(res, 'sent', 'result');
  const d = await stored(extra);
  expect(d.stars, 5, 'stars');
  expect(d.answers.service, true, 'service');
  expect(d.answers.staff, false, 'staff');
  expect('made' in d.answers, false, 'unknown question dropped');
  expect(JSON.stringify(d.reasons), JSON.stringify(['fast']), 'reasons for 5 stars only');
});

await check('a question or reason not on the lists is refused by the database', async () => {
  const body = R.answerBody(project, bad, 4, '');
  body.writes[0].update.fields.answers = { mapValue: { fields: { secret: { stringValue: 'x' } } } };
  body.writes[0].updateMask.fieldPaths.push('answers');
  let res = await fetch(`${o.api}/projects/${project}/databases/(default)/documents:commit`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body),
  });
  expect(res.ok, false, 'unknown question');
  const body2 = R.answerBody(project, bad, 4, '');
  body2.writes[0].update.fields.reasons = { arrayValue: { values: [{ stringValue: 'my phone number 98' }] } };
  body2.writes[0].updateMask.fieldPaths.push('reasons');
  res = await fetch(`${o.api}/projects/${project}/databases/(default)/documents:commit`, {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(body2),
  });
  expect(res.ok, false, 'unknown reason');
  expect((await stored(bad)).stars, null, 'nothing saved');
});

await check('nobody can list the ratings without signing in', async () => {
  const res = await fetch(`${o.api}/projects/${project}/databases/(default)/documents/ratings`);
  expect(res.status, 403, 'status');
});

await env.cleanup();
console.log(`\n${passed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
