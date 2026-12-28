// The role switches (owner, 2026-12-28): the owner turns each permission on
// or off per role in shops/{shop}/roles/current, and firestore.rules checks
// the same switches, so a switch turned off cannot be gone around with an
// old app or a modified one.
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import { readFileSync } from 'node:fs';
import { doc, getDoc, setDoc, updateDoc, deleteDoc } from 'firebase/firestore';

const env = await initializeTestEnvironment({
  projectId: 'fm-shop-roles-test',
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

const shop = 'shops/shop-r';
await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  await setDoc(doc(db, shop), { name: 'r', ownerUid: 'owner' });
  await setDoc(doc(db, `${shop}/members/owner`), { role: 'admin', isOwner: true, email: 'o@r.com' });
  await setDoc(doc(db, `${shop}/members/admin`), { role: 'admin', email: 'a@r.com' });
  await setDoc(doc(db, `${shop}/members/staff`), { role: 'staff', email: 's@r.com' });
  await setDoc(doc(db, `${shop}/members/tech`), { role: 'technician', email: 't@r.com' });
  await setDoc(doc(db, `${shop}/supplierPurchases/p1`), { amount: 100 });
  await setDoc(doc(db, `${shop}/payrollExpenses/x1`), { amount: 100 });
  await setDoc(doc(db, `${shop}/customers/c1`), { name: 'C' });
  await setDoc(doc(db, `${shop}/customers/c2`), { name: 'D' });
  await setDoc(doc(db, `${shop}/sales/s1`), { status: 'completed', total: 100 });
  await setDoc(doc(db, `${shop}/sales/s2`), { status: 'completed', total: 100 });
  await setDoc(doc(db, `${shop}/sales/d1`), { status: 'draft', total: 100 });
});

const as = (uid) => env.authenticatedContext(uid, { email: `${uid}@r.com` }).firestore();
const owner = as('owner'), admin = as('admin'), staff = as('staff'), tech = as('tech');

// --- the switches themselves ---------------------------------------------
await check('every member reads the switches', () =>
  assertSucceeds(getDoc(doc(staff, `${shop}/roles/current`))));
await check('staff cannot change the switches', () =>
  assertFails(setDoc(doc(staff, `${shop}/roles/current`), { staff: { salary: true } })));
await check('an admin cannot change the switches', () =>
  assertFails(setDoc(doc(admin, `${shop}/roles/current`), { admin: { salary: true } })));
await check('the owner changes the switches', () =>
  assertSucceeds(setDoc(doc(owner, `${shop}/roles/current`), { admin: { salary: true } }, { merge: true })));

// --- start values, before the owner changes anything ------------------------
await check('an admin reads supplier purchases by default', () =>
  assertSucceeds(getDoc(doc(admin, `${shop}/supplierPurchases/p1`))));
await check('staff cannot read supplier purchases by default', () =>
  assertFails(getDoc(doc(staff, `${shop}/supplierPurchases/p1`))));
await check('staff cannot read payroll by default', () =>
  assertFails(getDoc(doc(staff, `${shop}/payrollExpenses/x1`))));
await check('staff cannot delete a customer by default', () =>
  assertFails(deleteDoc(doc(staff, `${shop}/customers/c1`))));
await check('staff cannot cancel a finished bill by default', () =>
  assertFails(updateDoc(doc(staff, `${shop}/sales/s1`), { status: 'cancelled' })));
await check('staff can still cancel a draft', () =>
  assertSucceeds(updateDoc(doc(staff, `${shop}/sales/d1`), { status: 'cancelled' })));
await check('an admin cancels a finished bill by default', () =>
  assertSucceeds(updateDoc(doc(admin, `${shop}/sales/s2`), { status: 'cancelled' })));

// --- the owner turns things on and off --------------------------------------
await env.withSecurityRulesDisabled(async (ctx) => {
  await setDoc(doc(ctx.firestore(), `${shop}/roles/current`), {
    admin: { suppliers: false },
    staff: { salary: true, deleteRecords: true, billCancel: true },
    technician: { repairTake: false },
  });
  await setDoc(doc(ctx.firestore(), `${shop}/sales/s3`), { status: 'completed', total: 100 });
});
await check('an admin with Suppliers off cannot read supplier purchases', () =>
  assertFails(getDoc(doc(admin, `${shop}/supplierPurchases/p1`))));
await check('the owner always reads supplier purchases', () =>
  assertSucceeds(getDoc(doc(owner, `${shop}/supplierPurchases/p1`))));
await check('staff with Pay salary on read payroll', () =>
  assertSucceeds(getDoc(doc(staff, `${shop}/payrollExpenses/x1`))));
await check('a technician still cannot read payroll', () =>
  assertFails(getDoc(doc(tech, `${shop}/payrollExpenses/x1`))));
await check('staff with Delete on delete a customer', () =>
  assertSucceeds(deleteDoc(doc(staff, `${shop}/customers/c2`))));
await check('staff with Cancel on cancel a finished bill', () =>
  assertSucceeds(updateDoc(doc(staff, `${shop}/sales/s3`), { status: 'cancelled' })));

// --- people -------------------------------------------------------------
await env.withSecurityRulesDisabled(async (ctx) => {
  await setDoc(doc(ctx.firestore(), `${shop}/roles/current`), {
    staff: { staffManage: true },
  });
});
await check('staff with Add or remove people make someone a technician', () =>
  assertSucceeds(setDoc(doc(staff, `${shop}/members/new1`), { role: 'technician', email: 'n@r.com' })));
await check('...but cannot make anyone an admin', () =>
  assertFails(setDoc(doc(staff, `${shop}/members/new2`), { role: 'admin', email: 'm@r.com' })));
await check('...or make themselves an admin', () =>
  assertFails(updateDoc(doc(staff, `${shop}/members/staff`), { role: 'admin' })));
await check('...or remove an admin', () =>
  assertFails(deleteDoc(doc(staff, `${shop}/members/admin`))));
await check('...or touch the owner', () =>
  assertFails(updateDoc(doc(staff, `${shop}/members/owner`), { role: 'staff' })));
await check('a technician without the switch adds nobody', () =>
  assertFails(setDoc(doc(tech, `${shop}/members/new3`), { role: 'staff', email: 'x@r.com' })));
await check('an admin still makes someone an admin', () =>
  assertSucceeds(setDoc(doc(admin, `${shop}/members/new4`), { role: 'admin', email: 'y@r.com' })));
await check('an admin cannot make themselves the owner', () =>
  assertFails(updateDoc(doc(admin, `${shop}/members/admin`), { isOwner: true })));

console.log(`\n${passed} passed, ${failed} failed`);
await env.cleanup();
process.exit(failed === 0 ? 0 : 1);
