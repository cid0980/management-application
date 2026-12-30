'use strict';
// PUSH NOTIFICATIONS FOR THE SHOP APP
//
// The app already tells people things while it is running. These functions do
// the same from the server, so a phone that is closed, asleep or locked hears
// too: a staff member takes in a repair, the owner's phone buzzes.
//
// What is watched (shops/{shopId}/...): service_orders, second_hand_mobiles,
// sales, punchRequests. What is sent to: the phones signed in to that shop,
// found in shops/{shopId}/pushTokens (written by the app after sign-in).
//
// Change REGION to where the Firestore database lives (Firebase console →
// Firestore → Data: "Location"). A Firestore trigger must be deployed to a
// region that matches its database.

const { onDocumentWritten } = require('firebase-functions/v2/firestore');
const { setGlobalOptions } = require('firebase-functions/v2');
const logger = require('firebase-functions/logger');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const news = require('./news');
const matches = require('./matches');
const { makeDeliver } = require('./deliver');
const { makeStatus } = require('./status');

const REGION = process.env.FM_REGION || 'asia-south1';
setGlobalOptions({ region: REGION, maxInstances: 5 });

initializeApp();
const db = getFirestore();


const { deliver, dataOf } = makeDeliver({
  db,
  messaging: getMessaging(),
  serverTime: () => FieldValue.serverTimestamp(),
  logger,
});

const watch = (collection, make) =>
  onDocumentWritten(`shops/{shopId}/${collection}/{docId}`, async (event) => {
    const { before, after } = event.data;
    await deliver(event.params.shopId, make(dataOf(before), dataOf(after)));
  });

exports.pushRepairs = watch('service_orders', news.repairNews);
exports.pushHandsets = watch('second_hand_mobiles', news.handsetNews);
exports.pushBills = watch('sales', news.saleNews);
exports.pushPunchRequests = watch('punchRequests', news.requestNews);

// A phone came into stock: every open enquiry it may suit is told to the
// whole shop, owner and staff, once (matches.js). Only on a new phone; the
// enquiries and the phones of that brand already sold (for "last sold at")
// are read here, a shop's worth, no index needed.
exports.pushEnquiryMatches = onDocumentWritten(
  'shops/{shopId}/second_hand_mobiles/{docId}',
  async (event) => {
    const { before, after } = event.data;
    const device = dataOf(after);
    const was = dataOf(before);
    // A new phone, or one that just became sellable (priced, or back from
    // the bench): the push waits until the bill could sell it (flow review
    // #25). Keyed by enquiry and phone, so nobody hears twice.
    if (!device || !matches.isSellable(device)) return;
    if (was && matches.isSellable(was)) return;
    const shopId = event.params.shopId;
    const shop = db.collection('shops').doc(shopId);
    const enquiries = (await shop.collection('enquiries').get()).docs.map((d) => ({
      id: d.id,
      ...d.data(),
    }));
    if (enquiries.length === 0) return;
    const brand = String(device.brand || '').trim();
    const spellings = [...new Set([brand, brand.toLowerCase(), brand.toUpperCase(),
      brand.charAt(0).toUpperCase() + brand.slice(1).toLowerCase()])].filter(Boolean);
    const sold = spellings.length === 0
      ? []
      : (await shop.collection('second_hand_mobiles').where('brand', 'in', spellings).get())
          .docs.map((d) => ({ id: d.id, ...d.data() }));
    await deliver(shopId, matches.matchNews(device, enquiries, sold));
  },
);

// The customer's repair status page (hosting/status.html): its public copy
// follows the repair, and the numbers in Settings > Call numbers (status.js).
const status = makeStatus({ db });
exports.repairStatusPage = onDocumentWritten(
  'shops/{shopId}/service_orders/{docId}',
  (event) => status.onRepair(event.params.shopId, event.params.docId,
    dataOf(event.data.before), dataOf(event.data.after)),
);
exports.repairStatusNumbers = onDocumentWritten(
  'shops/{shopId}/settings/options',
  (event) => status.onSettings(event.params.shopId,
    dataOf(event.data.before), dataOf(event.data.after)),
);
