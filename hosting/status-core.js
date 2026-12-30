// THE REPAIR STATUS PAGE'S LOGIC (status.html), kept apart so it can be
// tested against the database emulator (test/rules/status_page.test.mjs).
//
// The customer has no account. The page reads one public copy by the
// unguessable code in its link (repairStatus/{code}); the server writes it
// (functions/status.js). It can read nothing else and change nothing.
(function (root) {
  'use strict';

  var PROJECT = 'fm-shop-dev-71842';
  var API = 'https://firestore.googleapis.com/v1';

  /** The code in "/status/<code>", or null. */
  function tokenFrom(pathname) {
    var m = /^\/status\/([A-Za-z0-9_-]{20,64})\/?$/.exec(pathname || '');
    return m ? m[1] : null;
  }

  function value(v) {
    if (!v) return null;
    if ('stringValue' in v) return v.stringValue;
    if ('mapValue' in v) {
      var out = {}, f = v.mapValue.fields || {};
      Object.keys(f).forEach(function (k) { out[k] = value(f[k]); });
      return out;
    }
    return null;
  }

  function repairFrom(doc) {
    var f = (doc && doc.fields) || {};
    return {
      shopName: value(f.shopName) || '',
      orderNumber: value(f.orderNumber) || '',
      device: value(f.device) || '',
      status: value(f.status) || 'Received',
      times: value(f.times) || {},
      promisedAt: value(f.promisedAt) || '',
      call: value(f.call) || '',
      language: value(f.language) || '',
      priceWas: value(f.priceWas) || '',
      priceNow: value(f.priceNow) || '',
      priceWhy: value(f.priceWhy) || '',
    };
  }

  /**
   * The line of steps: { status, state: 'done' | 'now' | 'next', at }.
   *
   * Received, being repaired, ready, given back. Waiting for a part or for a
   * yes is a step only while the repair is there. A phone given back without
   * having been ready skips Ready.
   */
  function stepsOf(repair) {
    var waiting = repair.status === 'Parts Awaiting' ||
      repair.status === 'Awaiting Customer Approval';
    var closed = repair.status === 'Completed' || repair.status === 'Returned';
    var line = ['Received', 'In Progress'];
    if (waiting) line.push(repair.status);
    if (!closed || repair.times.Ready) line.push('Ready');
    line.push(repair.status === 'Returned' ? 'Returned' : 'Completed');
    var now = Math.max(0, line.indexOf(repair.status));
    return line.map(function (s, i) {
      return {
        status: s,
        state: i < now || (closed && i === now) ? 'done' : i === now ? 'now' : 'next',
        at: i <= now ? repair.times[s] || '' : '',
      };
    });
  }

  /** The shop's clock: the app writes the time without a zone. */
  function dateOf(at) {
    var m = /^(\d{4})-(\d\d)-(\d\d)(?:[T ](\d\d):(\d\d)(?::\d\d(?:\.\d+)?)?)?(Z|[+-]\d\d:?\d\d)?$/
      .exec(at || '');
    if (!m) return null;
    if (m[6]) {
      var d = new Date(at);
      return isNaN(d) ? null : d;
    }
    return new Date(+m[1], +m[2] - 1, +m[3], +(m[4] || 0), +(m[5] || 0));
  }

  /** What the Call button opens, or null. A ten-digit number is Indian. */
  function callLink(number) {
    var n = String(number || '').replace(/[^\d+]/g, '');
    if (/^\d{10}$/.test(n)) return 'tel:+91' + n;
    if (/^0\d{10}$/.test(n)) return 'tel:+91' + n.slice(1);
    if (/^91\d{10}$/.test(n)) return 'tel:+' + n;
    return /^\+?\d{5,15}$/.test(n) ? 'tel:' + n : null;
  }

  /** { status: 'ok', repair } | { status: 'missing' } | { status: 'error' } */
  function fetchRepair(token, o) {
    o = o || {};
    var get = o.fetch || root.fetch.bind(root);
    return get((o.api || API) + '/projects/' + (o.project || PROJECT) +
        '/databases/(default)/documents/repairStatus/' + token)
      .then(function (res) {
        if (res.status === 404) return { status: 'missing' };
        if (!res.ok) return { status: 'error' };
        return res.json().then(function (doc) {
          return { status: 'ok', repair: repairFrom(doc) };
        });
      })
      .catch(function () { return { status: 'error' }; });
  }

  var api = {
    tokenFrom: tokenFrom, repairFrom: repairFrom, stepsOf: stepsOf,
    dateOf: dateOf, callLink: callLink, fetchRepair: fetchRepair,
  };
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  else root.RepairStatus = api;
})(typeof window !== 'undefined' ? window : globalThis);
