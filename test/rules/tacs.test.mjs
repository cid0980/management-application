// The phone model table: one document per TAC, read by ID only, never written
// from an app.
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import { readFileSync } from 'node:fs';
import { doc, getDoc, setDoc, updateDoc, deleteDoc, collection, getDocs } from 'firebase/firestore';

const env = await initializeTestEnvironment({
  projectId: 'fm-shop-rules-test',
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
  await setDoc(doc(ctx.firestore(), 'tacs', '35301210'),
    { tac: '35301210', brand: 'Apple', specs: 'iPhone 11', source: 'tac-database' });
});

const person = env.authenticatedContext('uid-a', { email: 'a@shop.com' }).firestore();
const stranger = env.unauthenticatedContext().firestore();

console.log('tacs');
await check('a signed-in person can read one model by its TAC', () =>
  assertSucceeds(getDoc(doc(person, 'tacs', '35301210'))));
await check('a TAC the table does not have reads as missing, not an error', () =>
  assertSucceeds(getDoc(doc(person, 'tacs', '99999999'))));
await check('a signed-out person cannot read it', () =>
  assertFails(getDoc(doc(stranger, 'tacs', '35301210'))));
await check('an ID that is not eight digits is refused', () =>
  assertFails(getDoc(doc(person, 'tacs', '3530121'))));
await check('nobody can list the whole table', () =>
  assertFails(getDocs(collection(person, 'tacs'))));
await check('nobody can add a model from an app', () =>
  assertFails(setDoc(doc(person, 'tacs', '12345678'), { brand: 'X', specs: 'Y' })));
await check('nobody can change a model from an app', () =>
  assertFails(updateDoc(doc(person, 'tacs', '35301210'), { brand: 'Wrong' })));
await check('nobody can delete a model from an app', () =>
  assertFails(deleteDoc(doc(person, 'tacs', '35301210'))));

await env.cleanup();
console.log(`\n${passed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
