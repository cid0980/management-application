// Attendance and pay: who may read and write what (docs/ATTENDANCE_DESIGN.md).
//
// Staff create only their own punch, at server time, and never change it;
// pay is the owner's, and each person's own. Run against the Firestore
// emulator with the real firestore.rules file.
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import { readFileSync } from 'node:fs';
import {
  doc, getDoc, setDoc, updateDoc, deleteDoc, collection, getDocs, query,
  where, serverTimestamp,
} from 'firebase/firestore';

const env = await initializeTestEnvironment({
  projectId: 'fm-shop-attendance-test',
  firestore: {
    rules: readFileSync(process.argv[2], 'utf8'),
    host: '127.0.0.1',
    port: 8080,
  },
});

let passed = 0, failed = 0;
async function check(name, fn) {
  try { await fn(); console.log(`  PASS  ${name}`); passed++; }
  catch (e) { console.log(`  FAIL  ${name}\n        ${e.message}`); failed++; }
}

await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  for (const shop of ['shop-a', 'shop-off']) {
    await setDoc(doc(db, 'shops', shop), { name: shop, ownerUid: 'owner' });
    await setDoc(doc(db, 'shops', shop, 'members', 'owner'),
      { role: 'admin', email: 'o@x.com', isOwner: true });
    await setDoc(doc(db, 'shops', shop, 'members', 'ravi'),
      { role: 'staff', email: 'r@x.com' });
    await setDoc(doc(db, 'shops', shop, 'members', 'suresh'),
      { role: 'staff', email: 's@x.com' });
  }
  // On by default (shop-a has no switch at all); shop-off's owner switched
  // it off in Settings.
  await setDoc(doc(db, 'shops', 'shop-off', 'attendanceRules', 'current'),
    { off: true });
  const a = (p) => doc(db, 'shops', 'shop-a', ...p.split('/'));
  await setDoc(a('punches/p-suresh'),
    { uid: 'suresh', kind: 'in', at: new Date(), source: 'self', by: 'suresh' });
  await setDoc(a('punches/p-ravi'),
    { uid: 'ravi', kind: 'in', at: new Date(), source: 'self', by: 'ravi' });
  await setDoc(a('payRates/suresh'), { basis: 'monthly', rate: 15000 });
  await setDoc(a('payRates/ravi'), { basis: 'daily', rate: 600 });
  await setDoc(a('salaryAdvances/adv-1'), { uid: 'suresh', amount: 1000 });
  await setDoc(a('salaryMonths/suresh_202612'), { uid: 'suresh', net: 14000 });
  await setDoc(a('punchRequests/r-suresh'),
    { uid: 'suresh', kind: 'out', status: 'pending' });
});

const ownerDb = env.authenticatedContext('owner', { email: 'o@x.com' }).firestore();
const ravi = env.authenticatedContext('ravi', { email: 'r@x.com' }).firestore();
const stranger = env.authenticatedContext('x', { email: 'x@y.com' }).firestore();
const A = (p) => 'shops/shop-a/' + p;

const myPunch = (uid, extra = {}) => ({
  uid, kind: 'in', at: serverTimestamp(), source: 'self', by: uid,
  lat: 11.0, lng: 77.0, outsideShop: false, note: '', void: false, ...extra,
});

console.log('\n--- staff punch for themselves only ---');
await check('staff punch in, at server time', () =>
  assertSucceeds(setDoc(doc(ravi, A('punches/r1')), myPunch('ravi'))));
await check('not for somebody else', () =>
  assertFails(setDoc(doc(ravi, A('punches/r2')), myPunch('suresh', { by: 'ravi' }))));
await check('not with the phone\'s own time', () =>
  assertFails(setDoc(doc(ravi, A('punches/r3')),
    myPunch('ravi', { at: new Date(Date.now() - 3600000) }))));
await check('not as "owner" or "request"', () =>
  assertFails(setDoc(doc(ravi, A('punches/r4')), myPunch('ravi', { source: 'owner' }))));
await check('not already voided, not with extra fields', async () => {
  await assertFails(setDoc(doc(ravi, A('punches/r5')), myPunch('ravi', { void: true })));
  await assertFails(setDoc(doc(ravi, A('punches/r6')),
    myPunch('ravi', { voidBy: 'ravi' })));
});
await check('not a kind other than in/out', () =>
  assertFails(setDoc(doc(ravi, A('punches/r7')), myPunch('ravi', { kind: 'sleep' }))));
await check('staff never change or delete a punch, even their own', async () => {
  await assertFails(updateDoc(doc(ravi, A('punches/p-ravi')), { kind: 'out' }));
  await assertFails(deleteDoc(doc(ravi, A('punches/p-ravi'))));
});

console.log('\n--- staff read only their own ---');
await check('own punch: yes', () =>
  assertSucceeds(getDoc(doc(ravi, A('punches/p-ravi')))));
await check("someone else's punch: no", () =>
  assertFails(getDoc(doc(ravi, A('punches/p-suresh')))));
await check('all punches: no; own by query: yes', async () => {
  await assertFails(getDocs(collection(ravi, A('punches'))));
  await assertSucceeds(getDocs(query(collection(ravi, A('punches')),
    where('uid', '==', 'ravi'))));
});
await check("someone else's pay, advance, month, request: no", async () => {
  await assertFails(getDoc(doc(ravi, A('payRates/suresh'))));
  await assertFails(getDoc(doc(ravi, A('salaryAdvances/adv-1'))));
  await assertFails(getDoc(doc(ravi, A('salaryMonths/suresh_202612'))));
  await assertFails(getDoc(doc(ravi, A('punchRequests/r-suresh'))));
  await assertFails(getDocs(collection(ravi, A('payRates'))));
});
await check('own pay rate: yes', () =>
  assertSucceeds(getDoc(doc(ravi, A('payRates/ravi')))));
await check('staff cannot write pay, advances or months', async () => {
  await assertFails(setDoc(doc(ravi, A('payRates/ravi')), { basis: 'daily', rate: 9999 }));
  await assertFails(setDoc(doc(ravi, A('salaryAdvances/x')), { uid: 'ravi', amount: 1 }));
  await assertFails(setDoc(doc(ravi, A('salaryMonths/ravi_202612')), { uid: 'ravi', net: 1 }));
});
await check('staff read the rules, cannot change them', async () => {
  await assertSucceeds(getDoc(doc(ravi, A('attendanceRules/current'))));
  await assertFails(setDoc(doc(ravi, A('attendanceRules/current')), { locationCheck: false }));
});

console.log('\n--- requests ---');
await check('staff ask for themselves, pending, at server time', () =>
  assertSucceeds(setDoc(doc(ravi, A('punchRequests/q1')), {
    uid: 'ravi', kind: 'out', claimedAt: new Date(Date.now() - 3600e3),
    reason: 'forgot', note: '', createdAt: serverTimestamp(),
    status: 'pending', name: 'Ravi',
  })));
await check('but not for a time that has not come (fix prompt 108, A3)', () =>
  assertFails(setDoc(doc(ravi, A('punchRequests/q-future')), {
    uid: 'ravi', kind: 'out', claimedAt: new Date(Date.now() + 3 * 3600e3),
    reason: 'forgot', note: '', createdAt: serverTimestamp(),
    status: 'pending', name: 'Ravi',
  })));
await check('not already approved, not for someone else', async () => {
  await assertFails(setDoc(doc(ravi, A('punchRequests/q2')), {
    uid: 'ravi', kind: 'out', claimedAt: 'x', reason: 'forgot', note: '',
    createdAt: serverTimestamp(), status: 'approved', name: 'Ravi',
  }));
  await assertFails(setDoc(doc(ravi, A('punchRequests/q3')), {
    uid: 'suresh', kind: 'out', claimedAt: 'x', reason: 'forgot', note: '',
    createdAt: serverTimestamp(), status: 'pending', name: 'Ravi',
  }));
});
await check('staff cannot approve their own request', () =>
  assertFails(updateDoc(doc(ravi, A('punchRequests/q1')), { status: 'approved' })));

console.log('\n--- the owner ---');
await check('reads everyone\'s punches, pay, months, requests', async () => {
  await assertSucceeds(getDocs(collection(ownerDb, A('punches'))));
  await assertSucceeds(getDocs(collection(ownerDb, A('payRates'))));
  await assertSucceeds(getDocs(collection(ownerDb, A('salaryMonths'))));
  await assertSucceeds(getDocs(collection(ownerDb, A('punchRequests'))));
});
await check('marks a punch by hand (never later than now), voids one, never deletes', async () => {
  await assertSucceeds(setDoc(doc(ownerDb, A('punches/o1')), {
    uid: 'suresh', kind: 'out', at: new Date(Date.now() - 3600e3),
    source: 'owner', by: 'owner',
  }));
  await assertFails(setDoc(doc(ownerDb, A('punches/o-future')), {
    uid: 'suresh', kind: 'out', at: new Date(Date.now() + 3 * 3600e3),
    source: 'owner', by: 'owner',
  }));
  await assertSucceeds(updateDoc(doc(ownerDb, A('punches/p-suresh')),
    { void: true, voidReason: 'wrong', voidBy: 'owner' }));
  await assertFails(deleteDoc(doc(ownerDb, A('punches/p-suresh'))));
});
await check('writes rules, pay, advances, months; decides requests', async () => {
  await assertSucceeds(setDoc(doc(ownerDb, A('attendanceRules/current')), { opensAt: '10:00' }));
  await assertSucceeds(setDoc(doc(ownerDb, A('payRates/ravi')), { basis: 'daily', rate: 650 }));
  await assertSucceeds(setDoc(doc(ownerDb, A('salaryAdvances/a2')), { uid: 'ravi', amount: 500 }));
  await assertSucceeds(setDoc(doc(ownerDb, A('salaryMonths/ravi_202612')), { uid: 'ravi', net: 1 }));
  await assertSucceeds(updateDoc(doc(ownerDb, A('punchRequests/q1')), { status: 'approved' }));
});

console.log('\n--- switched off, other shops ---');
await check('switched off by its owner: nobody punches, no pay rates', async () => {
  const offRavi = env.authenticatedContext('ravi', { email: 'r@x.com' }).firestore();
  await assertFails(setDoc(doc(offRavi, 'shops/shop-off/punches/z'), myPunch('ravi')));
  await assertFails(setDoc(doc(ownerDb, 'shops/shop-off/payRates/ravi'),
    { basis: 'daily', rate: 1 }));
});
await check('staff cannot switch it back on', async () => {
  const offRavi = env.authenticatedContext('ravi', { email: 'r@x.com' }).firestore();
  await assertFails(setDoc(doc(offRavi, 'shops/shop-off/attendanceRules/current'),
    { off: false }));
});
await check('the owner can switch it back on', () =>
  assertSucceeds(setDoc(doc(ownerDb, 'shops/shop-off/attendanceRules/current'),
    { off: false })));
await check('a stranger reads and writes nothing', async () => {
  await assertFails(getDoc(doc(stranger, A('punches/p-ravi'))));
  await assertFails(getDoc(doc(stranger, A('payRates/ravi'))));
  await assertFails(setDoc(doc(stranger, A('punches/s1')), myPunch('x')));
});

console.log('\n--- pay set on an invite (salary.dart, "Pay set on an invite") ---');
const pay = { basis: 'daily', rate: 700, from: null, overtimePerHour: null,
  startsAt: '09:00', endsAt: '19:00', halfDayHours: 5 };
await check('the owner saves pay on an invite', () =>
  assertSucceeds(setDoc(doc(ownerDb, A('payRates/invite:nila@x.com')), pay)));
await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  // Nila has just claimed her invite: she is a member now.
  await setDoc(doc(db, 'shops/shop-a/members/nila'),
    { role: 'staff', email: 'nila@x.com' });
  await setDoc(doc(db, 'shops/shop-a/payRates/invite:kavi@x.com'), pay);
});
const nila = env.authenticatedContext('nila', { email: 'Nila@x.com' }).firestore();
await check('other staff cannot read pay waiting on an invite', async () => {
  await assertFails(getDoc(doc(ravi, A('payRates/invite:nila@x.com'))));
  await assertFails(getDoc(doc(nila, A('payRates/invite:kavi@x.com'))));
});
await check('the person who joined reads the pay set for her', () =>
  assertSucceeds(getDoc(doc(nila, A('payRates/invite:nila@x.com')))));
await check('she cannot give herself a different amount', async () => {
  await assertFails(setDoc(doc(nila, A('payRates/nila')), { ...pay, rate: 9000 }));
  await assertFails(setDoc(doc(nila, A('payRates/nila')), { ...pay, startsAt: '11:00' }));
});
await check('nor copy it under somebody else', () =>
  assertFails(setDoc(doc(nila, A('payRates/ravi')), pay)));
await check('she copies it exactly as her own', () =>
  assertSucceeds(setDoc(doc(nila, A('payRates/nila')), pay)));
await check('once: never over pay already set', () =>
  assertFails(setDoc(doc(nila, A('payRates/nila')), pay)));
await check('she clears her own waiting pay, not anybody else\'s', async () => {
  await assertFails(deleteDoc(doc(nila, A('payRates/invite:kavi@x.com'))));
  await assertSucceeds(deleteDoc(doc(nila, A('payRates/invite:nila@x.com'))));
});
await check('staff with no invite pay cannot create their own', () =>
  assertFails(setDoc(doc(env.authenticatedContext('suresh', { email: 's@x.com' })
    .firestore(), A('payRates/suresh-2')), pay)));
await check('a stranger with the invited email but not in the shop: nothing', async () => {
  const kavi = env.authenticatedContext('kavi', { email: 'kavi@x.com' }).firestore();
  await assertFails(getDoc(doc(kavi, A('payRates/invite:kavi@x.com'))));
  await assertFails(setDoc(doc(kavi, A('payRates/kavi')), pay));
});
await check('attendance switched off: the copy is refused', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'shops/shop-off/members/nila'),
      { role: 'staff', email: 'nila@x.com' });
    await setDoc(doc(db, 'shops/shop-off/payRates/invite:nila@x.com'), pay);
    await setDoc(doc(db, 'shops/shop-off/attendanceRules/current'), { off: true });
  });
  await assertFails(setDoc(doc(nila, 'shops/shop-off/payRates/nila'), pay));
});

console.log(`\n${passed} passed, ${failed} failed`);
await env.cleanup();
process.exit(failed === 0 ? 0 : 1);
