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
const { makeDeliver } = require('./deliver');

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
