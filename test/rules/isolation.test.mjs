// Does Shop A's staff see anything of Shop B's?
//
// This is the single property the whole multi-tenant change rests on, and the
// Dart side cannot prove it: ShopScope makes a cross-shop read hard to write,
// but only the rules make it impossible. These run against the Firestore
// emulator with the real firestore.rules file.
import {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import { readFileSync } from 'node:fs';
import { doc, getDoc, setDoc, updateDoc, deleteDoc, collection, getDocs, writeBatch, query, where, serverTimestamp, runTransaction } from 'firebase/firestore';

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

// Seed two shops with a member each, bypassing rules.
await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  for (const [shop, uid, email] of [
    ['shop-a', 'uid-a', 'a@shop.com'],
    ['shop-b', 'uid-b', 'b@shop.com'],
  ]) {
    await setDoc(doc(db, 'shops', shop), { name: shop, ownerUid: uid });
    await setDoc(doc(db, 'shops', shop, 'members', uid),
      { role: 'admin', email, isOwner: true });
    await setDoc(doc(db, 'shops', shop, 'second_hand_mobiles', 'sh-1'),
      { brand: 'Samsung', askingPrice: 18500 });
    await setDoc(doc(db, 'shops', shop, 'customers', 'c-1'),
      { name: 'A customer', phone: '9876543210' });
    await setDoc(doc(db, 'shops', shop, 'counters', 'labels'), { value: 26001 });
  }
  await setDoc(doc(db, 'shops', 'shop-a', 'members', 'uid-staff'),
    { role: 'staff', email: 'staff@shop.com' });
  await setDoc(doc(db, 'shops', 'shop-a', 'members', 'uid-staff2'),
    { role: 'staff', email: 'staff2@shop.com' });
  await setDoc(doc(db, 'invites', 'newstaff@shop.com'),
    { shopId: 'shop-a', shopName: 'shop-a', role: 'staff' });
  await setDoc(doc(db, 'shops', 'shop-a', 'settings', 'options'),
    { brands: ['Samsung'], staffSeeCosts: false });

});

const a = env.authenticatedContext('uid-a', { email: 'a@shop.com' }).firestore();
const b = env.authenticatedContext('uid-b', { email: 'b@shop.com' }).firestore();
const stranger = env.authenticatedContext('uid-x', { email: 'x@nowhere.com' }).firestore();
const anon = env.unauthenticatedContext().firestore();

console.log('\n--- a member reads their OWN shop ---');
await check('own stock', () =>
  assertSucceeds(getDoc(doc(a, 'shops/shop-a/second_hand_mobiles/sh-1'))));
await check('own customers', () =>
  assertSucceeds(getDocs(collection(a, 'shops/shop-a/customers'))));
await check('own counters', () =>
  assertSucceeds(getDoc(doc(a, 'shops/shop-a/counters/labels'))));
await check('own shop document', () =>
  assertSucceeds(getDoc(doc(a, 'shops/shop-a'))));
await check('writes own stock', () =>
  assertSucceeds(setDoc(doc(a, 'shops/shop-a/second_hand_mobiles/sh-2'),
    { brand: 'Vivo' })));

console.log('\n--- THE IMPORTANT PART: shop A cannot touch shop B ---');
await check("cannot read B's stock", () =>
  assertFails(getDoc(doc(a, 'shops/shop-b/second_hand_mobiles/sh-1'))));
await check("cannot list B's stock", () =>
  assertFails(getDocs(collection(a, 'shops/shop-b/second_hand_mobiles'))));
await check("cannot read B's customers", () =>
  assertFails(getDocs(collection(a, 'shops/shop-b/customers'))));
await check("cannot read B's counters", () =>
  assertFails(getDoc(doc(a, 'shops/shop-b/counters/labels'))));
await check("cannot read B's shop document", () =>
  assertFails(getDoc(doc(a, 'shops/shop-b'))));
await check("cannot WRITE into B's stock", () =>
  assertFails(setDoc(doc(a, 'shops/shop-b/second_hand_mobiles/evil'),
    { brand: 'injected' })));
await check("cannot add themselves to B as a member", () =>
  assertFails(setDoc(doc(a, 'shops/shop-b/members/uid-a'), { role: 'admin' })));
await check('and the same the other way round', () =>
  assertFails(getDoc(doc(b, 'shops/shop-a/second_hand_mobiles/sh-1'))));

console.log('\n--- nobody can enumerate the shops ---');
await check('a member cannot list all shops', () =>
  assertFails(getDocs(collection(a, 'shops'))));
await check('a stranger cannot list all shops', () =>
  assertFails(getDocs(collection(stranger, 'shops'))));

console.log('\n--- somebody in no shop at all ---');
await check("cannot read A's stock", () =>
  assertFails(getDoc(doc(stranger, 'shops/shop-a/second_hand_mobiles/sh-1'))));
await check('cannot make themselves a member of A', () =>
  assertFails(setDoc(doc(stranger, 'shops/shop-a/members/uid-x'),
    { role: 'admin', isOwner: true })));

console.log('\n--- but creating your OWN shop still works ---');
await check('a new owner creates a shop and their own membership', () =>
  assertSucceeds((async () => {
    const db = env.authenticatedContext('uid-new-owner',
      { email: 'owner@new.com' }).firestore();
    const batch = writeBatch(db);
    batch.set(doc(db, 'shops', 'shop-new'),
      { name: 'New Shop', ownerUid: 'uid-new-owner' });
    batch.set(doc(db, 'shops', 'shop-new', 'members', 'uid-new-owner'),
      { role: 'admin', email: 'owner@new.com', isOwner: true });
    return batch.commit();
  })()));
await check('but not a shop owned by somebody else', () =>
  assertFails((async () => {
    const db = env.authenticatedContext('uid-thief',
      { email: 'thief@x.com' }).firestore();
    const batch = writeBatch(db);
    batch.set(doc(db, 'shops', 'shop-stolen'),
      { name: 'Stolen', ownerUid: 'uid-a' });
    batch.set(doc(db, 'shops', 'shop-stolen', 'members', 'uid-thief'),
      { role: 'admin', isOwner: true });
    return batch.commit();
  })()));

console.log('\n--- signed out ---');
await check('reads nothing', () =>
  assertFails(getDoc(doc(anon, 'shops/shop-a/second_hand_mobiles/sh-1'))));
await check('writes nothing', () =>
  assertFails(setDoc(doc(anon, 'shops/shop-a/second_hand_mobiles/x'), {})));

console.log('\n--- invites ---');
await check('you can read the invite addressed to you', () =>
  assertSucceeds(getDoc(doc(
    env.authenticatedContext('uid-new', { email: 'newstaff@shop.com' })
      .firestore(), 'invites/newstaff@shop.com'))));
await check("you cannot read somebody else's invite", () =>
  assertFails(getDoc(doc(stranger, 'invites/newstaff@shop.com'))));
await check('you cannot list all invites', () =>
  assertFails(getDocs(collection(stranger, 'invites'))));
await check("another shop's owner cannot overwrite a waiting invite (R-128)", () =>
  assertFails(setDoc(doc(b, 'invites/newstaff@shop.com'),
    { shopId: 'shop-b', shopName: 'shop-b', role: 'staff' })));
await check("nor change it while keeping the shop's id", () =>
  assertFails(updateDoc(doc(b, 'invites/newstaff@shop.com'),
    { role: 'admin' })));
await check('the shop that made the invite can still change it', () =>
  assertSucceeds(setDoc(doc(a, 'invites/newstaff@shop.com'),
    { shopId: 'shop-a', shopName: 'shop-a', role: 'staff' })));
await check('but not move it to another shop', () =>
  assertFails(setDoc(doc(a, 'invites/newstaff@shop.com'),
    { shopId: 'shop-b', shopName: 'shop-b', role: 'staff' })));
await check('a new invite is still made as before', () =>
  assertSucceeds(setDoc(doc(b, 'invites/fresh@shop.com'),
    { shopId: 'shop-b', shopName: 'shop-b', role: 'staff' })));

console.log('\n--- ratings: the link is the only key ---');
const request = (shopId) => ({
  shopId, orderId: 'o1', orderNumber: 'SO-1', shopName: shopId,
  device: 'Apple iPhone 11', customerFirstName: 'Ravi',
  createdAt: '2026-11-21T12:00:00.000', stars: null, comment: '', ratedAt: null,
});
await check('a member asks for a rating for their own shop', () =>
  assertSucceeds(setDoc(doc(a, 'ratings/tok-a'), request('shop-a'))));
await check("but not in another shop's name", () =>
  assertFails(setDoc(doc(a, 'ratings/tok-x'), request('shop-b'))));
await check('a request cannot carry private fields', () =>
  assertFails(setDoc(doc(a, 'ratings/tok-y'),
    { ...request('shop-a'), customerPhone: '9876543210' })));
await check('a request cannot arrive already answered', () =>
  assertFails(setDoc(doc(a, 'ratings/tok-z'), { ...request('shop-a'), stars: 5 })));
await check('a member asks for a rating on a bill, with the shop\'s own answers', () =>
  assertSucceeds(setDoc(doc(a, 'ratings/tok-sale'), {
    ...request('shop-a'), kind: 'sale', saleId: 's1', choices: ['time/low/Parking'] })));
await check('a rating is for a repair or a bill, nothing else', () =>
  assertFails(setDoc(doc(a, 'ratings/tok-kind'), { ...request('shop-a'), kind: 'visit' })));
await check('a request cannot arrive with stars for a part', () =>
  assertFails(setDoc(doc(a, 'ratings/tok-part'), { ...request('shop-a'), partStars: { who: 5 } })));
await check('a stranger opens one rating by its token', () =>
  assertSucceeds(getDoc(doc(anon, 'ratings/tok-a'))));
await check('a stranger cannot list ratings', () =>
  assertFails(getDocs(collection(anon, 'ratings'))));
await check('shop B cannot list shop A\'s ratings', () =>
  assertFails(getDocs(query(collection(b, 'ratings'), where('shopId', '==', 'shop-a')))));
await check('shop A lists its own ratings', () =>
  assertSucceeds(getDocs(query(collection(a, 'ratings'), where('shopId', '==', 'shop-a')))));
await check('stars outside 1-5 are refused', () =>
  assertFails(updateDoc(doc(anon, 'ratings/tok-a'),
    { stars: 6, comment: '', ratedAt: serverTimestamp() })));
await check('an answer cannot rewrite the job details', () =>
  assertFails(updateDoc(doc(anon, 'ratings/tok-a'),
    { stars: 5, comment: '', ratedAt: serverTimestamp(), shopName: 'Fake' })));
await check('a comment over 500 characters is refused', () =>
  assertFails(updateDoc(doc(anon, 'ratings/tok-a'),
    { stars: 5, comment: 'x'.repeat(501), ratedAt: serverTimestamp() })));
await check('the customer answers, signed out', () =>
  assertSucceeds(updateDoc(doc(anon, 'ratings/tok-a'),
    { stars: 5, comment: 'Quick and honest', ratedAt: serverTimestamp() })));
await check('the first answer stands', () =>
  assertFails(updateDoc(doc(anon, 'ratings/tok-a'),
    { stars: 1, comment: 'changed', ratedAt: serverTimestamp() })));
await check('nobody outside the shop can delete it', () =>
  assertFails(deleteDoc(doc(b, 'ratings/tok-a'))));
await check("the shop's admin can", () =>
  assertSucceeds(deleteDoc(doc(a, 'ratings/tok-a'))));

console.log('\n--- deleting your own account ---');
const staffDb = env.authenticatedContext('uid-staff', { email: 'staff@shop.com' }).firestore();
await check("staff cannot remove somebody else", () =>
  assertFails(deleteDoc(doc(staffDb, 'shops/shop-a/members/uid-staff2'))));
await check("shop B's admin cannot remove A's staff", () =>
  assertFails(deleteDoc(doc(b, 'shops/shop-a/members/uid-staff'))));
await check('staff cannot promote themselves to admin', () =>
  assertFails(setDoc(doc(staffDb, 'shops/shop-a/members/uid-staff'),
    { role: 'admin', email: 'staff@shop.com' })));
await check('staff can add a brand to the shop lists', () =>
  assertSucceeds(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { brands: ['Samsung', 'Vivo'] })));
await check('but cannot switch on "staff see cost" (report 3 #1)', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { staffSeeCosts: true })));
await check('nor change the discounts or the language', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { discountTypes: { Family: 50 }, language: 'en' })));
await check('the admin can', () =>
  assertSucceeds(updateDoc(doc(a, 'shops/shop-a/settings/options'),
    { staffSeeCosts: true })));
await check('staff cannot change what the shop prints', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { printDetails: { footer: 'Pay me' } })));
await check('staff cannot change which paper design the shop prints with', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { printLooks: { print_chosen_bill: 3 } })));
await check('the admin can choose the paper designs for everyone', () =>
  assertSucceeds(updateDoc(doc(a, 'shops/shop-a/settings/options'),
    { printLooks: { print_chosen_bill: 2 } })));
await check('staff cannot change the card charge (owner, 2026-12-22)', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { cardDebitPct: 0 })));
await check('nor whether a cancel gives it back', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { cardChargeRefund: false })));
await check('staff cannot choose what ticks the hand-over checklist', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { checklistTests: { 'charging tested': 'byHand' } })));
await check('the admin can choose what ticks the hand-over checklist', () =>
  assertSucceeds(updateDoc(doc(a, 'shops/shop-a/settings/options'),
    { checklistTests: { 'charging tested': 'charging' } })));
await check('the admin can set the card charge', () =>
  assertSucceeds(updateDoc(doc(a, 'shops/shop-a/settings/options'),
    { cardDebitPct: 2.5, cardCreditPct: 1.5, cardChargeRefund: true })));
// The usual way to pay (owner, 2026-12-29): every pay box starts on it, so
// it is the owner's to set, like the card charge.
await check('staff cannot change the usual way to pay', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { usualPay: 'Cash' })));
await check('the admin can set the usual way to pay', () =>
  assertSucceeds(updateDoc(doc(a, 'shops/shop-a/settings/options'),
    { usualPay: 'UPI' })));
// What the app does after a save (owner, 30 Dec 2026).
await check('staff cannot change what happens after saving', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { afterSaving: { billPrint: 'auto' } })));
await check('the admin can set what happens after saving', () =>
  assertSucceeds(updateDoc(doc(a, 'shops/shop-a/settings/options'),
    { afterSaving: { billPrint: 'auto' } })));
// The numbers a customer's Call button rings (owner, 2026-12-29).
await check('staff cannot change who the customer calls', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { callPhones: { owner: '9000000009' } })));
await check('the admin can set who the customer calls', () =>
  assertSucceeds(updateDoc(doc(a, 'shops/shop-a/settings/options'),
    { callPhones: { owner: '9000000001' } })));
// Rating rewards (owner, 2026-12-22): the amounts per star and the payouts
// are the owner's alone.
await check('staff cannot set the rating rewards', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { ratingRewards: [{ from: '2026-12-22T10:00:00Z', amounts: [0, 0, 0, 20, 50] }] })));
await check('the admin can set the rating rewards', () =>
  assertSucceeds(updateDoc(doc(a, 'shops/shop-a/settings/options'),
    { ratingRewards: [{ from: '2026-12-22T10:00:00Z', amounts: [0, 0, 0, 20, 50] }] })));
await check('the admin can pay a rating reward and read it back', async () => {
  await assertSucceeds(setDoc(doc(a, 'shops/shop-a/ratingRewardPayouts/p-1'),
    { staffKey: 'uid:uid-staff', amount: 50, at: '2026-12-22T11:00:00Z', method: 'Cash' }));
  await assertSucceeds(getDoc(doc(a, 'shops/shop-a/ratingRewardPayouts/p-1')));
});
// As the app does it: the payout and its expense in one transaction, the
// same for Undo, and what was paid read by person.
await check('the admin pays a reward and its expense together, and takes both back', async () => {
  const pay = doc(a, 'shops/shop-a/ratingRewardPayouts/p-tx');
  const spent = doc(a, 'shops/shop-a/payrollExpenses/e-tx');
  await assertSucceeds(getDocs(query(
    collection(a, 'shops/shop-a/ratingRewardPayouts'),
    where('staffKey', '==', 'name:mani'))));
  await assertSucceeds(runTransaction(a, async (tx) => {
    tx.set(pay, { staffKey: 'name:mani', amount: 20, expenseId: 'e-tx' });
    tx.set(spent, { amount: 20, kind: 'Staff reward', link: 'ratingReward:p-tx' });
  }));
  await assertSucceeds(runTransaction(a, async (tx) => {
    tx.delete(spent);
    tx.delete(pay);
  }));
});
await check('staff read only their own rating reward payouts, and write none', async () => {
  // Their own: for "to collect" on their My day card (owner, 2026-12-22).
  await assertSucceeds(setDoc(doc(a, 'shops/shop-a/ratingRewardPayouts/p-3'),
    { staffKey: 'uid:uid-staff2', amount: 20, at: '2026-12-22T11:00:00Z', method: 'Cash' }));
  await assertSucceeds(getDoc(doc(staffDb, 'shops/shop-a/ratingRewardPayouts/p-1')));
  await assertSucceeds(getDocs(query(
    collection(staffDb, 'shops/shop-a/ratingRewardPayouts'),
    where('staffKey', '==', 'uid:uid-staff'))));
  // A colleague's, or the whole list: refused.
  await assertFails(getDoc(doc(staffDb, 'shops/shop-a/ratingRewardPayouts/p-3')));
  await assertFails(getDocs(collection(staffDb, 'shops/shop-a/ratingRewardPayouts')));
  await assertFails(getDocs(query(
    collection(staffDb, 'shops/shop-a/ratingRewardPayouts'),
    where('staffKey', '==', 'uid:uid-staff2'))));
  await assertFails(setDoc(doc(staffDb, 'shops/shop-a/ratingRewardPayouts/p-2'),
    { staffKey: 'uid:uid-staff', amount: 5000 }));
  await assertFails(deleteDoc(doc(staffDb, 'shops/shop-a/ratingRewardPayouts/p-1')));
});
await check('staff cannot change the ready answers for ratings', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/settings/options'),
    { ratingChoices: [] })));
await check('the admin can change the ready answers for ratings', () =>
  assertSucceeds(updateDoc(doc(a, 'shops/shop-a/settings/options'),
    { ratingChoices: ['time/low/@slow', 'time/low/Parking'] })));
await check('nor set its logo', () =>
  assertFails(setDoc(doc(staffDb, 'shops/shop-a/settings/printLogo'),
    { logoData: 'AAAA' })));
await check('the admin can set what is printed and the logo', async () => {
  await assertSucceeds(updateDoc(doc(a, 'shops/shop-a/settings/options'),
    { printDetails: { footer: 'Thank you', invoiceTerms: ['One'] } }));
  await assertSucceeds(setDoc(doc(a, 'shops/shop-a/settings/printLogo'),
    { logoData: 'A'.repeat(1000) }));
});
await check('but a logo that is far too big is refused, even for the admin', () =>
  assertFails(setDoc(doc(a, 'shops/shop-a/settings/printLogo'),
    { logoData: 'A'.repeat(130000) })));
await check("shop B's admin cannot touch A's logo", () =>
  assertFails(setDoc(doc(b, 'shops/shop-a/settings/printLogo'),
    { logoData: 'A' })));
await check('staff can set their own name', () =>
  assertSucceeds(updateDoc(doc(staffDb, 'shops/shop-a/members/uid-staff'),
    { name: 'Suresh' })));
await check('and their own Google picture', () =>
  assertSucceeds(updateDoc(doc(staffDb, 'shops/shop-a/members/uid-staff'),
    { photoUrl: 'https://lh3.googleusercontent.com/a/x=s256-c' })));
await check('but not a picture kept anywhere else', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/members/uid-staff'),
    { photoUrl: 'https://evil.example/lh3.googleusercontent.com/x' })));
await check("nor somebody else's picture", () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/members/uid-staff2'),
    { photoUrl: 'https://lh3.googleusercontent.com/a/x=s256-c' })));
await check('but not their role along with it', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/members/uid-staff'),
    { name: 'Suresh', role: 'admin' })));
await check("nor somebody else's name", () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/members/uid-staff2'),
    { name: 'Boss' })));
await check('staff cannot add a new member', () =>
  assertFails(setDoc(doc(staffDb, 'shops/shop-a/members/uid-friend'),
    { role: 'admin', email: 'friend@x.com' })));
await check('staff cannot write invites', () =>
  assertFails(setDoc(doc(staffDb, 'shops/shop-a/invites/friend@x.com'),
    { role: 'admin' })));
await check('staff still write ordinary shop data', () =>
  assertSucceeds(setDoc(doc(staffDb, 'shops/shop-a/customers/c-9'),
    { name: 'Walk-in' })));
await check('the admin can still change a role', () =>
  assertSucceeds(setDoc(doc(a, 'shops/shop-a/members/uid-staff2'),
    { role: 'admin', email: 'staff2@shop.com' })));
await check('the admin can still invite', () =>
  assertSucceeds(setDoc(doc(a, 'shops/shop-a/invites/new@x.com'),
    { role: 'staff' })));
console.log('\n--- expenses: anyone adds, only the admin changes ---');
await check('staff write an expense down', () =>
  assertSucceeds(setDoc(doc(staffDb, 'shops/shop-a/expenses/e-1'),
    { amount: 60, kind: 'Tea & food' })));
await check('staff cannot change it afterwards', () =>
  assertFails(updateDoc(doc(staffDb, 'shops/shop-a/expenses/e-1'),
    { amount: 6 })));
await check('staff cannot delete it', () =>
  assertFails(deleteDoc(doc(staffDb, 'shops/shop-a/expenses/e-1'))));
await check('the admin can change and delete it', async () => {
  await assertSucceeds(updateDoc(doc(a, 'shops/shop-a/expenses/e-1'),
    { amount: 70 }));
  await assertSucceeds(deleteDoc(doc(a, 'shops/shop-a/expenses/e-1')));
});
await check('another shop cannot read them', () =>
  assertFails(getDocs(collection(b, 'shops/shop-a/expenses'))));

console.log('\n--- supplier purchases: the admin\'s alone ---');
await check('the admin records a purchase, reads it, pays it', async () => {
  await assertSucceeds(setDoc(doc(a, 'shops/shop-a/supplierPurchases/sp-1'),
    { supplier: 'Ritchie Mobiles', amount: 5000, paid: 0, due: 5000 }));
  await assertSucceeds(getDoc(doc(a, 'shops/shop-a/supplierPurchases/sp-1')));
  await assertSucceeds(getDocs(collection(a, 'shops/shop-a/supplierPurchases')));
  await assertSucceeds(updateDoc(doc(a, 'shops/shop-a/supplierPurchases/sp-1'),
    { paid: 5000, due: 0 }));
});
await check('staff cannot read one, by id or by listing', async () => {
  await assertFails(getDoc(doc(staffDb, 'shops/shop-a/supplierPurchases/sp-1')));
  await assertFails(getDocs(collection(staffDb, 'shops/shop-a/supplierPurchases')));
});
await check('staff cannot write, change or delete one', async () => {
  await assertFails(setDoc(doc(staffDb, 'shops/shop-a/supplierPurchases/sp-2'),
    { supplier: 'X', amount: 1 }));
  await assertFails(updateDoc(doc(staffDb, 'shops/shop-a/supplierPurchases/sp-1'),
    { due: 0 }));
  await assertFails(deleteDoc(doc(staffDb, 'shops/shop-a/supplierPurchases/sp-1')));
});
await check('another shop cannot read them', () =>
  assertFails(getDocs(collection(b, 'shops/shop-a/supplierPurchases'))));

console.log('\n--- push tokens: each person registers and reads only their own phone ---');
const staff2Db = env.authenticatedContext('uid-staff2', { email: 'staff2@shop.com' }).firestore();
const goodToken = (uid) => ({ token: 'T1', uid, platform: 'android', updatedAt: 'now' });
await check('staff register their own phone', () =>
  assertSucceeds(setDoc(doc(staffDb, 'shops/shop-a/pushTokens/T1'), goodToken('uid-staff'))));
await check('they read and remove their own', async () => {
  await assertSucceeds(getDoc(doc(staffDb, 'shops/shop-a/pushTokens/T1')));
  await assertSucceeds(deleteDoc(doc(staffDb, 'shops/shop-a/pushTokens/T1')));
  await assertSucceeds(setDoc(doc(staffDb, 'shops/shop-a/pushTokens/T1'), goodToken('uid-staff')));
});
await check('nobody registers a phone in somebody else\'s name', () =>
  assertFails(setDoc(doc(staffDb, 'shops/shop-a/pushTokens/T2'), goodToken('uid-staff2'))));
await check('nobody else reads or removes it, not even another staff member or the admin', async () => {
  await assertFails(getDoc(doc(staff2Db, 'shops/shop-a/pushTokens/T1')));
  await assertFails(deleteDoc(doc(staff2Db, 'shops/shop-a/pushTokens/T1')));
  await assertFails(getDoc(doc(a, 'shops/shop-a/pushTokens/T1')));
  await assertFails(getDocs(collection(staff2Db, 'shops/shop-a/pushTokens')));
});
await check('a phone left behind can be taken over by whoever now holds it', () =>
  assertSucceeds(setDoc(doc(staff2Db, 'shops/shop-a/pushTokens/T1'), goodToken('uid-staff2'))));
await check('an extra field is refused', () =>
  assertFails(setDoc(doc(staffDb, 'shops/shop-a/pushTokens/T3'),
    { ...goodToken('uid-staff'), role: 'admin' })));
await check('another shop\'s people cannot register in this shop', () =>
  assertFails(setDoc(doc(b, 'shops/shop-a/pushTokens/T4'), goodToken('uid-b'))));
await check('the server log is closed to everyone', async () => {
  await assertFails(getDoc(doc(a, 'shops/shop-a/pushLog/x')));
  await assertFails(setDoc(doc(a, 'shops/shop-a/pushLog/x'), { at: 1 }));
  await assertFails(setDoc(doc(staffDb, 'shops/shop-a/pushLog/x'), { at: 1 }));
});

await check('the "push works" marker is readable by the shop, writable by nobody', async () => {
  await assertSucceeds(getDoc(doc(staffDb, 'shops/shop-a/pushStatus/server')));
  await assertSucceeds(getDoc(doc(a, 'shops/shop-a/pushStatus/server')));
  await assertFails(getDoc(doc(b, 'shops/shop-a/pushStatus/server')));
  await assertFails(setDoc(doc(a, 'shops/shop-a/pushStatus/server'), { lastSentAt: 1 }));
  await assertFails(setDoc(doc(staffDb, 'shops/shop-a/pushStatus/server'), { lastSentAt: 1 }));
});

console.log('\n--- salary expenses: the admin\'s alone (owner decision, build 113) ---');
await check('the admin files a salary expense, reads and removes it', async () => {
  await assertSucceeds(setDoc(doc(a, 'shops/shop-a/payrollExpenses/p-1'),
    { amount: 14000, kind: 'Salary', link: 'salaryMonth:u1_202612' }));
  await assertSucceeds(getDoc(doc(a, 'shops/shop-a/payrollExpenses/p-1')));
  await assertSucceeds(getDocs(collection(a, 'shops/shop-a/payrollExpenses')));
});
await check('staff cannot read one, by id or by listing', async () => {
  await assertFails(getDoc(doc(staffDb, 'shops/shop-a/payrollExpenses/p-1')));
  await assertFails(getDocs(collection(staffDb, 'shops/shop-a/payrollExpenses')));
});
await check('staff cannot write, change or delete one', async () => {
  await assertFails(setDoc(doc(staffDb, 'shops/shop-a/payrollExpenses/p-2'),
    { amount: 1, kind: 'Salary' }));
  await assertFails(updateDoc(doc(staffDb, 'shops/shop-a/payrollExpenses/p-1'),
    { amount: 1 }));
  await assertFails(deleteDoc(doc(staffDb, 'shops/shop-a/payrollExpenses/p-1')));
});
await check('another shop cannot read them', () =>
  assertFails(getDocs(collection(b, 'shops/shop-a/payrollExpenses'))));
await check('a salary expense cannot be filed with the open ones', async () => {
  await assertFails(setDoc(doc(staffDb, 'shops/shop-a/expenses/e-link'),
    { amount: 1, kind: 'Salary', link: 'salaryMonth:x' }));
  await assertFails(setDoc(doc(a, 'shops/shop-a/expenses/e-link'),
    { amount: 1, kind: 'Salary', link: 'salaryMonth:x' }));
});
await check('the admin may remove it', () =>
  assertSucceeds(deleteDoc(doc(a, 'shops/shop-a/payrollExpenses/p-1'))));

console.log('\n--- former staff: the admin\'s record of who left ---');
await check('a person leaving writes their own record, only with these fields', async () => {
  await assertSucceeds(setDoc(doc(staffDb, 'shops/shop-a/formerMembers/uid-staff'),
    { name: 'Ravi', email: 'staff@shop.com', role: 'staff',
      leftAt: '2026-12-01T10:00:00.000', joinedAt: null }));
  await assertFails(setDoc(doc(staffDb, 'shops/shop-a/formerMembers/uid-staff'),
    { name: 'Ravi', isOwner: true }));
});
await check('not for somebody else', () =>
  assertFails(setDoc(doc(staffDb, 'shops/shop-a/formerMembers/uid-a'),
    { name: 'Owner' })));
await check('staff cannot read the list or delete a record', async () => {
  await assertFails(getDocs(collection(staffDb, 'shops/shop-a/formerMembers')));
  await assertFails(getDoc(doc(staffDb, 'shops/shop-a/formerMembers/uid-staff')));
  await assertFails(deleteDoc(doc(staffDb, 'shops/shop-a/formerMembers/uid-staff')));
});
await check('the admin reads, writes and removes them', async () => {
  await assertSucceeds(getDocs(collection(a, 'shops/shop-a/formerMembers')));
  await assertSucceeds(setDoc(doc(a, 'shops/shop-a/formerMembers/uid-old'),
    { name: 'Old', role: 'staff', leftAt: '2026-11-01T10:00:00.000' }));
  await assertSucceeds(deleteDoc(doc(a, 'shops/shop-a/formerMembers/uid-old')));
});
await check('another shop reads nothing', () =>
  assertFails(getDocs(collection(b, 'shops/shop-a/formerMembers'))));

console.log('\n--- nobody on staff removes a record (backend hunt, after prompt 113) ---');
await check('staff cannot delete a customer, a bill, a repair, a phone or a product', async () => {
  for (const path of [
    'shops/shop-a/customers/c-1',
    'shops/shop-a/second_hand_mobiles/sh-1',
  ]) {
    await assertFails(deleteDoc(doc(staffDb, path)));
  }
  await assertSucceeds(setDoc(doc(a, 'shops/shop-a/sales/s-9'), { total: 10 }));
  await assertFails(deleteDoc(doc(staffDb, 'shops/shop-a/sales/s-9')));
  await assertSucceeds(setDoc(doc(a, 'shops/shop-a/service_orders/o-9'), { total: 10 }));
  await assertFails(deleteDoc(doc(staffDb, 'shops/shop-a/service_orders/o-9')));
  await assertSucceeds(setDoc(doc(a, 'shops/shop-a/products/p-9'), { name: 'x' }));
  await assertFails(deleteDoc(doc(staffDb, 'shops/shop-a/products/p-9')));
});
await check('staff still add and change them', async () => {
  await assertSucceeds(setDoc(doc(staffDb, 'shops/shop-a/customers/c-new'), { name: 'New' }));
  await assertSucceeds(updateDoc(doc(staffDb, 'shops/shop-a/customers/c-new'), { name: 'Newer' }));
  await assertSucceeds(setDoc(doc(staffDb, 'shops/shop-a/sales/s-10'), { total: 5 }));
});
await check('the admin can still delete (a task, say)', async () => {
  await assertSucceeds(setDoc(doc(staffDb, 'shops/shop-a/tasks/t-9'), { title: 'x' }));
  await assertSucceeds(deleteDoc(doc(a, 'shops/shop-a/tasks/t-9')));
});

console.log('\n--- the profile points at one shop (fix prompt 113, A2) ---');
await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  await setDoc(doc(db, 'users/uid-a'), { shopId: 'shop-a' });
  await setDoc(doc(db, 'users/uid-b'), { shopId: 'shop-b' });
  // Removed from shop-a long ago; the pointer was left behind.
  await setDoc(doc(db, 'users/uid-stale'), { shopId: 'shop-a' });
});
const staleDb = env.authenticatedContext('uid-stale', { email: 'stale@shop.com' }).firestore();
await check('a shop owner cannot point their profile at a second shop', () =>
  assertFails(setDoc(doc(a, 'users/uid-a'), { shopId: 'shop-b', email: 'a@shop.com' })));
await check('writing the same shop again is fine', () =>
  assertSucceeds(setDoc(doc(a, 'users/uid-a'),
    { shopId: 'shop-a', email: 'a@shop.com' })));
await check('a stale pointer (no longer a member) can be pointed at a new shop', () =>
  assertSucceeds(setDoc(doc(staleDb, 'users/uid-stale'),
    { shopId: 'shop-new', email: 'stale@shop.com' })));
await check('a profile with no shop gets one', async () => {
  const fresh = env.authenticatedContext('uid-fresh', { email: 'f@shop.com' }).firestore();
  await assertSucceeds(setDoc(doc(fresh, 'users/uid-fresh'), { email: 'f@shop.com' }));
  await assertSucceeds(setDoc(doc(fresh, 'users/uid-fresh'),
    { shopId: 'shop-new', email: 'f@shop.com' }));
});
await check('a person still deletes their own profile', () =>
  assertSucceeds(deleteDoc(doc(b, 'users/uid-b'))));
await check('nobody reads or writes another person\'s profile', async () => {
  await assertFails(getDoc(doc(a, 'users/uid-stale')));
  await assertFails(setDoc(doc(a, 'users/uid-stale'), { shopId: 'x' }));
});

console.log('\n--- an invited person joins ---');
await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  await setDoc(doc(db, 'shops/shop-a/invites/newstaff@shop.com'),
    { shopId: 'shop-a', role: 'staff' });
});
const invited = env.authenticatedContext('uid-new',
  { email: 'NewStaff@shop.com' }).firestore();
await check('the invited person cannot join as admin', () =>
  assertFails(setDoc(doc(invited, 'shops/shop-a/members/uid-new'),
    { role: 'admin', email: 'newstaff@shop.com' })));
await check('the invited person cannot join as owner', () =>
  assertFails(setDoc(doc(invited, 'shops/shop-a/members/uid-new'),
    { role: 'staff', email: 'newstaff@shop.com', isOwner: true })));
await check('the invited person cannot join another shop', () =>
  assertFails(setDoc(doc(invited, 'shops/shop-b/members/uid-new'),
    { role: 'staff', email: 'newstaff@shop.com' })));
await check('the invited person cannot add someone else', () =>
  assertFails(setDoc(doc(invited, 'shops/shop-a/members/uid-other'),
    { role: 'staff', email: 'newstaff@shop.com' })));
await check('someone not invited cannot join', () =>
  assertFails(setDoc(doc(stranger, 'shops/shop-a/members/uid-x'),
    { role: 'staff', email: 'x@nowhere.com' })));
await check('the invited person joins with the invited role (the app\'s claim)',
  async () => {
    await assertSucceeds(setDoc(doc(invited, 'shops/shop-a/members/uid-new'),
      { role: 'staff', email: 'newstaff@shop.com', name: '', isOwner: false }));
    await assertSucceeds(setDoc(doc(invited, 'users/uid-new'),
      { shopId: 'shop-a', email: 'newstaff@shop.com' }));
    await assertSucceeds(deleteDoc(doc(invited, 'invites/newstaff@shop.com')));
    await assertSucceeds(
      deleteDoc(doc(invited, 'shops/shop-a/invites/newstaff@shop.com')));
    await assertSucceeds(getDoc(doc(invited, 'shops/shop-a')));
  });
await check('once claimed, the invite cannot be used again', () =>
  assertFails(setDoc(doc(env.authenticatedContext('uid-new2',
    { email: 'newstaff@shop.com' }).firestore(), 'shops/shop-a/members/uid-new2'),
    { role: 'staff', email: 'newstaff@shop.com' })));
await check("an invited person cannot delete someone else's shop invite", () =>
  assertFails(deleteDoc(doc(invited, 'shops/shop-a/invites/new@x.com'))));

await check('staff can remove themselves', () =>
  assertSucceeds(deleteDoc(doc(staffDb, 'shops/shop-a/members/uid-staff'))));

console.log(`\n${passed} passed, ${failed} failed`);
await env.cleanup();
process.exit(failed === 0 ? 0 : 1);
