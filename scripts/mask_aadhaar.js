#!/usr/bin/env node
// ONE-TIME FIX: CUT OLD AADHAAR NUMBERS DOWN TO THEIR LAST FOUR DIGITS
//
// The app now keeps only "XXXX XXXX 9012" of an Aadhaar number. Records saved
// before that still hold the whole number. This goes through every shop's
// customers and second-hand phones and cuts those down the same way the app
// does (keptIdNumber, keptIdProof and keptIdText in
// lib/domain/customers/id_proof.dart).
//
// It only READS unless you pass --write. Run it once without --write, look at
// what it lists, then run it again with --write.
//
//   cd functions && npm ci && cd ..
//   GOOGLE_APPLICATION_CREDENTIALS=/path/to/service-account.json \
//     node scripts/mask_aadhaar.js --project fm-shop-dev-71842
//   ...then the same with --write added.
//
// The service account file stays on your computer. Never commit it.
// It prints shop, record id and the last four digits only, never a whole
// number.

const path = require('path');
const admin = require(path.join(__dirname, '..', 'functions', 'node_modules', 'firebase-admin'));

const args = process.argv.slice(2);
const write = args.includes('--write');
const projectAt = args.indexOf('--project');
const projectId = projectAt >= 0 ? args[projectAt + 1] : '';
if (!projectId) {
  console.error('Say which Firebase project: --project <id>');
  process.exit(1);
}

admin.initializeApp({ projectId });
const db = admin.firestore();

const WHOLE_IN_TEXT = /(?<![0-9])([0-9]{4})[ -]?([0-9]{4})[ -]?([0-9]{4})(?![0-9])/g;

function keptIdNumber(type, number) {
  const t = String(type || '').trim();
  const n = String(number || '');
  if (t && t !== 'Aadhaar') return n;
  const digits = n.replace(/[^0-9]/g, '');
  if (digits.length !== 12 || !/^[0-9\s-]+$/.test(n.trim())) return n;
  return `XXXX XXXX ${digits.substring(8)}`;
}

function keptIdProof(text) {
  const t = String(text || '').trim();
  if (t === 'Aadhaar') return t;
  if (t.startsWith('Aadhaar ')) {
    return `Aadhaar ${keptIdNumber('Aadhaar', t.substring(8).trim())}`;
  }
  return keptIdNumber('', t);
}

function keptIdText(text) {
  return String(text || '').replace(WHOLE_IN_TEXT, (_, a, b, c) => `XXXX XXXX ${c}`);
}

function last4(s) {
  const d = String(s || '').replace(/[^0-9]/g, '');
  return d.substring(Math.max(0, d.length - 4));
}

async function main() {
  const shops = await db.collection('shops').listDocuments();
  let found = 0;
  for (const shop of shops) {
    const customers = await shop.collection('customers').get();
    for (const doc of customers.docs) {
      const c = doc.data();
      const change = {};
      const number = keptIdNumber(c.idType, c.idNumber);
      if (c.idNumber && number !== c.idNumber) change.idNumber = number;
      const details = keptIdText(c.idDetails);
      if (c.idDetails && details !== c.idDetails) change.idDetails = details;
      if (Object.keys(change).length) {
        found++;
        console.log(`customer  ${shop.id}/${doc.id}  ends ${last4(c.idNumber)}`);
        if (write) await doc.ref.update(change);
      }
    }
    const phones = await shop.collection('second_hand_mobiles').get();
    for (const doc of phones.docs) {
      const d = doc.data();
      const proof = keptIdProof(d.sellerIdProof);
      if (d.sellerIdProof && proof !== d.sellerIdProof) {
        found++;
        console.log(`handset   ${shop.id}/${doc.id}  ends ${last4(d.sellerIdProof)}`);
        if (write) await doc.ref.update({ sellerIdProof: proof });
      }
    }
  }
  console.log(
    write
      ? `Done: ${found} record(s) cut down to the last four digits.`
      : `${found} record(s) hold a whole Aadhaar number. Nothing was changed. Run again with --write to cut them down.`,
  );
}

main().catch((e) => {
  console.error(e.message || e);
  process.exit(1);
});
