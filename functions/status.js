'use strict';
// WHAT A CUSTOMER SEES OF THEIR REPAIR (hosting/status.html)
//
// A repair with a statusToken has a public copy at repairStatus/{token}. The
// customer has no account, so that copy is all they can read: it is written
// here, by the server, and holds only what is listed in statusDoc(). A price only
// when the shop typed why it is not the estimate (owner, 30 Dec 2026). Never a cost, an IMEI, a lock code, the customer's number, a staff name,
// or that somebody outside the shop does the work.

const STATUSES = ['Received', 'In Progress', 'Parts Awaiting',
  'Awaiting Customer Approval', 'Ready', 'Completed', 'Returned'];

const text = (v) => (v == null ? '' : String(v)).trim();

/** A stored time as text: the app writes ISO words; a Timestamp is read too. */
function when(v) {
  if (v && typeof v.toDate === 'function') return v.toDate().toISOString();
  return text(v);
}

/** The last time the repair came to each status, from its own history. */
function timesOf(order) {
  const times = {};
  const received = when(order.receivedAt) || when(order.createdAt);
  if (received) times.Received = received;
  const kinds = { handedBack: 'Completed', returned: 'Returned' };
  for (const e of Array.isArray(order.history) ? order.history : []) {
    if (!e) continue;
    const status = e.kind === 'status' ? text(e.detail) : kinds[e.kind];
    // The day it came in is the form's, not when it was typed.
    if (!STATUSES.includes(status) || status === 'Received') continue;
    const at = when(e.at);
    if (at) times[status] = at;
  }
  return times;
}

/**
 * The number the Call button rings: the staff technician's, when the shop
 * gave one; otherwise the owner's (outside work, nobody picked, no number
 * typed); otherwise the shop's own.
 */
function callNumber(order, shop, options) {
  const phones = (options && options.callPhones) || {};
  const uid = text(order.technicianUid);
  return (uid && text(phones[uid])) || text(phones.owner) || text(shop && shop.phone);
}

/** The public copy, or null when this record has none. */
function statusDoc(order, shop, options) {
  if (!order || !validToken(order.statusToken)) return null;
  const language = text(options && options.language);
  return {
    shopName: text(shop && shop.name),
    orderNumber: text(order.orderNumber),
    device: [order.brand, order.model].map(text).filter(Boolean).join(' '),
    status: STATUSES.includes(order.status) ? order.status : 'Received',
    times: timesOf(order),
    promisedAt: when(order.expectedCompletionAt),
    call: callNumber(order, shop, options),
    language: ['en', 'ta', 'hi'].includes(language) ? language : '',
    ...priceChange(order),
  };
}

/**
 * The price told first, the price now and why, as words, once the shop typed
 * why. The same rule as ServiceOrder.priceChangeToTell in the app.
 */
function priceChange(order) {
  const why = text(order.priceNote);
  const was = Number(order.estimatedPrice) || 0;
  if (!why || was <= 0 || order.finalPrice == null || order.status === 'Returned') return {};
  const now = Math.round((Number(order.finalPrice) + (Number(order.discount) || 0)) * 100) / 100;
  if (!Number.isFinite(now) || now === was) return {};
  return { priceWas: String(was), priceNow: String(now), priceWhy: why };
}

function validToken(token) {
  return /^[A-Za-z0-9_-]{20,64}$/.test(text(token));
}

/** Whether a change to a repair changes what its customer sees. */
function changed(before, after) {
  const seen = (o) => {
    const doc = statusDoc(o, null, null);
    return doc && JSON.stringify([text(o.statusToken), text(o.technicianUid), doc]);
  };
  return seen(before) !== seen(after);
}

/** Whether a change to the shop's settings changes who is called. */
function settingsChanged(before, after) {
  const seen = (s) => {
    const phones = (s && s.callPhones) || {};
    return JSON.stringify([text(s && s.language),
      Object.keys(phones).sort().map((k) => [k, text(phones[k])])]);
  };
  return seen(before) !== seen(after);
}

function makeStatus({ db }) {
  const read = async (path) => {
    const snap = await db.doc(path).get();
    return snap.exists ? snap.data() : null;
  };
  const shopAndOptions = (shopId) => Promise.all([
    read(`shops/${shopId}`), read(`shops/${shopId}/settings/options`)]);
  const copy = (token) => db.collection('repairStatus').doc(text(token));

  /**
   * A repair was written: its public copy follows, or goes with it. Written
   * from the repair as it is now, not as the event has it: two quick changes
   * can arrive here the wrong way round.
   */
  async function onRepair(shopId, id, before, after) {
    if (!changed(before, after)) return;
    const [now, [shop, options]] = await Promise.all([
      read(`shops/${shopId}/service_orders/${id}`), shopAndOptions(shopId)]);
    if (before && validToken(before.statusToken) &&
        (!now || text(now.statusToken) !== text(before.statusToken))) {
      await copy(before.statusToken).delete();
    }
    const doc = statusDoc(now, shop, options);
    if (doc) await copy(now.statusToken).set(doc);
  }

  /** The Call numbers changed: every open repair's copy gets the new one. */
  async function onSettings(shopId, before, after) {
    if (!settingsChanged(before, after)) return;
    const shop = await read(`shops/${shopId}`);
    const open = await db.collection(`shops/${shopId}/service_orders`)
      .where('status', 'in', STATUSES.filter((s) => s !== 'Completed' && s !== 'Returned'))
      .get();
    let batch = db.batch();
    let n = 0;
    for (const d of open.docs) {
      const order = d.data();
      const doc = statusDoc(order, shop, after);
      if (!doc) continue;
      batch.set(copy(order.statusToken), doc);
      if (++n % 400 === 0) {
        await batch.commit();
        batch = db.batch();
      }
    }
    if (n % 400 !== 0) await batch.commit();
  }

  return { onRepair, onSettings };
}

module.exports = { statusDoc, timesOf, callNumber, changed, settingsChanged, makeStatus };
