'use strict';
// A PHONE CAME IN THAT SOMEBODY ASKED FOR (push, for a phone that is closed)
//
// The same rules as lib/domain/enquiries/stock_match.dart, which the app uses
// for the assistant's card and for its own reminder while it runs. Pure
// functions, no Firebase: index.js reads the records and sends.
//
// Owner's rules (24 December 2026):
// - brand and series, not brand alone (an M30 enquiry matches other Samsung M
//   phones, not an S24);
// - the same model is always "call now";
// - price: about 2,000 rupees either side of the budget (or the budget to the
//   "most they will pay", plus 2,000);
// - no budget: the last price the shop sold that model at, same window;
//   never sold: not checked, only a "maybe";
// - inside the window "call now", outside it (or no price yet) "maybe";
// - a closed enquiry gets nothing; each enquiry hears about each phone once.

const WINDOW = 2000;
const CLOSED = new Set(['won', 'lost', 'closed']);
const NOT_BUYING = new Set(['Repair', 'Accessory', 'Trade-in value']);
const ALIASES = {
  redmi: ['xiaomi', 'redmi'],
  poco: ['xiaomi', 'poco'],
  mi: ['xiaomi', 'mi'],
  iphone: ['apple', 'iphone'],
};
const FILLER = new Set(['galaxy']);

const text = (v) => (v == null ? '' : String(v)).trim();
const amount = (v) => {
  const n = typeof v === 'number' ? v : Number(String(v == null ? '' : v).replace(/[^0-9.-]/g, ''));
  return Number.isFinite(n) ? n : 0;
};
const words = (s) =>
  text(s)
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, ' ')
    .trim()
    .split(' ')
    .filter(Boolean);

function seriesOf(ws) {
  const i = ws.findIndex((w) => /\d/.test(w));
  if (i < 0) return ws.join(' ');
  const lead = (ws[i].match(/^[a-z]*/) || [''])[0];
  return [...ws.slice(0, i), ...(lead ? [lead] : [])].join(' ');
}

function phoneKey(brand, model) {
  const brandWords = words(brand);
  let b = brandWords.join(' ');
  const ws = words(model);
  while (ws.length && brandWords.includes(ws[0])) ws.shift();
  for (let i = ws.length - 1; i >= 0; i--) if (FILLER.has(ws[i])) ws.splice(i, 1);
  const alias = ALIASES[b];
  if (alias) {
    b = alias[0];
    if (!ws.length || ws[0] !== alias[1]) ws.unshift(alias[1]);
  }
  if (b === 'apple' && ws.length && /^\d/.test(ws[0])) ws.unshift('iphone');
  return { brand: b, model: ws.join(''), series: seriesOf(ws), empty: !b || !ws.length };
}

const isSold = (d) => text(d.status).toLowerCase() === 'sold';

// Can go on a bill today: not sold, not on the bench, and priced (the app's
// isSellable). Only such a phone is matched (flow review #25): a phone on
// the bench or waiting for its price waits, and is told once it is ready.
function isSellable(d) {
  const s = text(d.status).toLowerCase();
  return s !== 'sold' && s !== 'repairing' && s !== 'being repaired' &&
    amount(d.askingPrice) > 0;
}

function dateOf(v) {
  if (!v) return null;
  if (typeof v.toDate === 'function') return v.toDate();
  const d = new Date(v);
  return Number.isNaN(d.getTime()) ? null : d;
}

const cameInAt = (d) => dateOf(d.createdAt) || dateOf(d.purchasedAt);

function lastSoldPrice(key, sold) {
  let best = null;
  let bestAt = null;
  for (const d of sold) {
    if (!isSold(d) || amount(d.soldPrice) <= 0) continue;
    const k = phoneKey(d.brand, d.model);
    if (k.brand !== key.brand || k.model !== key.model) continue;
    const at = dateOf(d.soldAt) || dateOf(d.updatedAt) || dateOf(d.createdAt);
    if (!best || (at && (!bestAt || at > bestAt))) {
      best = d;
      bestAt = at;
    }
  }
  return best ? amount(best.soldPrice) : 0;
}

function askedPhones(e) {
  const out = [];
  if (text(e.brand) && text(e.model)) {
    out.push({ label: `${text(e.brand)} ${text(e.model)}`, brand: e.brand, model: e.model });
  }
  for (const more of Array.isArray(e.moreModels) ? e.moreModels : []) {
    const t = text(more);
    const space = t.indexOf(' ');
    if (space < 0) continue;
    const model = t.slice(space + 1).trim();
    if (model) out.push({ label: t, brand: t.slice(0, space), model });
  }
  return out;
}

const wantsPhone = (e) =>
  !CLOSED.has(text(e.status).toLowerCase()) && !NOT_BUYING.has(text(e.about));

// One asked phone against the phone that came in, or null.
function matchOne(e, asked, device, sold) {
  const want = phoneKey(asked.brand, asked.model);
  const have = phoneKey(device.brand, device.model);
  if (want.empty || have.empty || want.brand !== have.brand) return null;
  const sameModel = want.model === have.model;
  if (!sameModel && want.series !== have.series) return null;
  const budget = amount(e.budget);
  const most = amount(e.maxBudget);
  let basis = 'none';
  let around = 0;
  let low = 0;
  let high = 0;
  if (budget > 0) {
    basis = 'budget';
    around = budget;
    low = budget - WINDOW;
    high = Math.max(budget, most) + WINDOW;
  } else {
    const last = lastSoldPrice(want, sold);
    if (last > 0) {
      basis = 'lastSold';
      around = last;
      low = last - WINDOW;
      high = last + WINDOW;
    }
  }
  const price = amount(device.askingPrice);
  const inside = basis !== 'none' && price > 0 && price >= low && price <= high;
  return {
    callNow: sameModel || inside,
    sameModel,
    basis,
    basisPrice: around,
    asked: asked.label,
  };
}

// The enquiries a phone that just came in may suit, the best match for each.
function matchesFor(device, enquiries, sold) {
  if (!device || !isSellable(device)) return [];
  const at = cameInAt(device);
  const out = [];
  for (const e of enquiries) {
    if (!wantsPhone(e)) continue;
    const since = dateOf(e.askedAt) || dateOf(e.createdAt);
    if (since && at && at < since) continue;
    let best = null;
    for (const asked of askedPhones(e)) {
      const m = matchOne(e, asked, device, sold);
      if (!m) continue;
      if (
        !best ||
        (m.callNow && !best.callNow) ||
        (m.callNow === best.callNow && m.sameModel && !best.sameModel)
      ) {
        best = m;
      }
    }
    if (best) out.push({ enquiry: e, ...best });
  }
  return out;
}

const matchKey = (enquiryId, deviceId) => `match:${enquiryId}:${deviceId}`;

// The push for each match: everybody in the shop hears (owner and staff).
function matchNews(device, enquiries, sold) {
  const title = [text(device.brand), text(device.model)].filter(Boolean).join(' ');
  return matchesFor(device, enquiries, sold).map((m) => ({
    key: matchKey(m.enquiry.id, device.id),
    kind: m.callNow ? 'enquiryMatch' : 'enquiryMaybe',
    to: { everyone: true },
    subject: text(m.enquiry.customerName) || text(m.enquiry.customerPhone),
    detail: title,
    asked: m.asked,
    by: '',
    // The enquiry, with the phone that came in (flow review #4): the page
    // shows that phone and Make a bill sells it. The app's matchRoute.
    route: `/enquiries/${m.enquiry.id}?phone=${encodeURIComponent(text(device.id))}`,
  }));
}

module.exports = {
  phoneKey, seriesOf, matchesFor, matchNews, matchKey, lastSoldPrice, isSellable, WINDOW,
};
