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
const parted = 'tokPart0000000000000003';
const ownWords = 'tokOwn00000000000000004';
await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  await setDoc(doc(db, 'ratings', parted), request);
  await setDoc(doc(db, 'ratings', ownWords), {
    ...request, orderId: '', kind: 'sale', saleId: 's1',
    choices: ['who/high/@friendly', 'time/low/Parking is hard'],
  });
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

await check('changing the stars drops what was picked for the other level', async () => {
  const a = { parts: {}, picked: [] };
  R.setPart(a, 'time', 1);
  a.picked.push('time/low/@slow', 'who/high/@friendly');
  R.setPart(a, 'time', 3);
  expect(a.picked.length, 2, 'same level keeps them');
  R.setPart(a, 'time', 5);
  expect(a.picked.join(), 'who/high/@friendly', 'other level');
  R.skipPart(a, 'who');
  expect(a.picked.length, 0, 'skipped');
  expect('who' in a.parts, false, 'no stars for a skipped part');
});

await check('an answer that was never offered is refused', async () => {
  const more = { parts: { time: 1 }, picked: ['time/low/made up'] };
  expect(await R.sendAnswer(parted, 2, '', o, more), 'error', 'result');
  expect((await stored(parted)).stars, null, 'untouched');
});

await check('stars for a part must be 1 to 5, and the part a real one', async () => {
  for (const parts of [{ who: 0 }, { time: 6 }, { price: 4 }]) {
    expect(await R.sendAnswer(parted, 4, '', o, { parts, picked: [] }), 'error',
      JSON.stringify(parts));
  }
  expect((await stored(parted)).stars, null, 'untouched');
});

await check('stars for each part and the ready answers are saved', async () => {
  const more = {
    parts: { who: 5, repair: 4, time: 2 },
    picked: ['who/high/@friendly', 'time/low/@slow'],
  };
  expect(await R.sendAnswer(parted, 4, 'ok', o, more), 'sent', 'result');
  const d = await stored(parted);
  expect(JSON.stringify([d.partStars.who, d.partStars.repair, d.partStars.time]), '[5,4,2]', 'parts');
  expect(d.picked.join(), 'who/high/@friendly,time/low/@slow', 'picked');
  expect(await R.sendAnswer(parted, 1, '', o, more), 'already', 'once only');
});

await check("a bill's rating offers the shop's own answers, and only those", async () => {
  const r = (await R.fetchRating(ownWords, o)).rating;
  expect(r.kind, 'sale', 'kind');
  expect(R.partsFor(r.kind).join(), 'who,sale,time', 'parts');
  expect(R.choicesFor(r.choices, 'time', 2).map(R.wordOf).join(), 'Parking is hard', 'offered');
  expect(await R.sendAnswer(ownWords, 3, '', o,
    { parts: { time: 2 }, picked: ['time/low/@slow'] }), 'error', 'a usual one, not offered');
  expect(await R.sendAnswer(ownWords, 3, '', o,
    { parts: { time: 2 }, picked: ['time/low/Parking is hard'] }), 'sent', 'its own');
});

await check('nobody can list the ratings without signing in', async () => {
  const res = await fetch(`${o.api}/projects/${project}/databases/(default)/documents/ratings`);
  expect(res.status, 403, 'status');
});

await env.cleanup();
console.log(`\n${passed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
