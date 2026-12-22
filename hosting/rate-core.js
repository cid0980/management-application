// THE RATING PAGE'S LOGIC (rate.html), kept apart so it can be tested
// against the database emulator (test/rules/rate_page.test.mjs).
//
// The customer has no account and installs nothing. The page talks to the
// shop's database through its public REST address, with no key and no
// sign-in: firestore.rules already let anyone read ONE rating by its
// unguessable code, and answer it ONCE (stars 1-5, a short comment, the
// time set by the server). Nothing else is reachable this way.
(function (root) {
  'use strict';

  var PROJECT = 'fm-shop-dev-71842';
  var API = 'https://firestore.googleapis.com/v1';
  var COMMENT_MAX = 500;

  // The ready answers when the shop has not changed them: part, high or low
  // stars, then "@" and a name the page translates. The same list as
  // usualChoices() in firestore.rules and kUsualRatingChoices in the app.
  var CHOICES = [
    'who/high/@friendly',
    'who/high/@explained',
    'who/high/@quick',
    'who/low/@rude',
    'who/low/@unexplained',
    'who/low/@waited',
    'repair/high/@works',
    'repair/high/@neat',
    'repair/high/@safe',
    'repair/low/@notfixed',
    'repair/low/@newproblem',
    'repair/low/@untidy',
    'sale/high/@quality',
    'sale/high/@wanted',
    'sale/high/@choice',
    'sale/low/@notastold',
    'sale/low/@fault',
    'sale/low/@fewchoices',
    'time/high/@ontime',
    'time/high/@goodprice',
    'time/low/@slow',
    'time/low/@costly',
    'time/low/@surprise',
  ];

  /** The parts rated one by one, for a repair or a bill. */
  function partsFor(kind) {
    return ['who', kind === 'sale' ? 'sale' : 'repair', 'time'];
  }

  /** 4 or 5 stars offer the good answers, 1 to 3 the others. */
  function levelOf(stars) {
    return stars >= 4 ? 'high' : 'low';
  }

  /** The ready answers for one part at these stars. */
  function choicesFor(choices, part, stars) {
    var start = part + '/' + levelOf(stars) + '/';
    return (choices || []).filter(function (c) { return c.indexOf(start) === 0; });
  }

  /** A ready answer without its part and level: "@slow", or the shop's words. */
  function wordOf(choice) {
    return choice.split('/').slice(2).join('/');
  }

  /** Stars given to a part: what was picked for the other level goes. */
  function setPart(answer, part, stars) {
    answer.parts[part] = stars;
    var keep = part + '/' + levelOf(stars) + '/';
    answer.picked = answer.picked.filter(function (c) {
      return c.indexOf(part + '/') !== 0 || c.indexOf(keep) === 0;
    });
    return answer;
  }

  /** A part passed over: no stars and nothing picked for it. */
  function skipPart(answer, part) {
    delete answer.parts[part];
    answer.picked = answer.picked.filter(function (c) {
      return c.indexOf(part + '/') !== 0;
    });
    return answer;
  }

  function docName(project, token) {
    return 'projects/' + project + '/databases/(default)/documents/ratings/' + token;
  }

  /** The code in "/rate/<code>", or null. */
  function tokenFrom(pathname) {
    var m = /^\/rate\/([A-Za-z0-9_-]{10,64})\/?$/.exec(pathname || '');
    return m ? m[1] : null;
  }

  function value(v) {
    if (!v) return null;
    if ('stringValue' in v) return v.stringValue;
    if ('integerValue' in v) return Number(v.integerValue);
    if ('doubleValue' in v) return v.doubleValue;
    if ('arrayValue' in v) return (v.arrayValue.values || []).map(value);
    return null;
  }

  /** What the page shows: what is already on the customer's job card. */
  function ratingFrom(doc) {
    var f = (doc && doc.fields) || {};
    var stars = value(f.stars);
    return {
      shopName: value(f.shopName) || '',
      device: value(f.device) || '',
      orderNumber: value(f.orderNumber) || '',
      firstName: value(f.customerFirstName) || '',
      kind: value(f.kind) === 'sale' ? 'sale' : 'repair',
      choices: value(f.choices) || CHOICES,
      answered: typeof stars === 'number' && stars >= 1 && stars <= 5,
    };
  }

  function opts(o) {
    o = o || {};
    return {
      api: o.api || API,
      project: o.project || PROJECT,
      fetch: o.fetch || root.fetch.bind(root),
    };
  }

  /**
   * { status: 'ok', rating } | { status: 'missing' } | { status: 'error' }
   */
  function fetchRating(token, o) {
    var c = opts(o);
    return c
      .fetch(c.api + '/' + docName(c.project, token))
      .then(function (res) {
        if (res.status === 404) return { status: 'missing' };
        if (!res.ok) return { status: 'error' };
        return res.json().then(function (doc) {
          return { status: 'ok', rating: ratingFrom(doc) };
        });
      })
      .catch(function () {
        return { status: 'error' };
      });
  }

  /** Why an answer cannot be sent as it is, or null. */
  function problemWith(stars, comment) {
    if (!(stars >= 1 && stars <= 5 && Math.floor(stars) === stars)) return 'stars';
    if (Array.from((comment || '').trim()).length > COMMENT_MAX) return 'long';
    return null;
  }

  /**
   * The one write: stars and comment, the parts and ready answers when there
   * are any (more: { parts, picked }), the time from the server's clock.
   */
  function answerBody(project, token, stars, comment, more) {
    var fields = {
      stars: { integerValue: String(stars) },
      comment: { stringValue: (comment || '').trim() },
    };
    var parts = {};
    Object.keys((more && more.parts) || {}).forEach(function (p) {
      parts[p] = { integerValue: String(more.parts[p]) };
    });
    if (Object.keys(parts).length) fields.partStars = { mapValue: { fields: parts } };
    if (more && more.picked && more.picked.length) {
      fields.picked = {
        arrayValue: {
          values: more.picked.map(function (c) { return { stringValue: c }; }),
        },
      };
    }
    return {
      writes: [
        {
          update: {
            name: docName(project, token),
            fields: fields,
          },
          updateMask: { fieldPaths: Object.keys(fields) },
          updateTransforms: [
            { fieldPath: 'ratedAt', setToServerValue: 'REQUEST_TIME' },
          ],
          currentDocument: { exists: true },
        },
      ],
    };
  }

  /** 'sent' | 'already' | 'missing' | 'error' */
  function sendAnswer(token, stars, comment, o, more) {
    var c = opts(o);
    return c
      .fetch(c.api + '/projects/' + c.project + '/databases/(default)/documents:commit', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(answerBody(c.project, token, stars, comment, more)),
      })
      .then(function (res) {
        if (res.ok) return 'sent';
        if (res.status === 404) return 'missing';
        // Refused: the usual reason is that it was answered already. Asked
        // again rather than guessed.
        return fetchRating(token, o).then(function (r) {
          if (r.status === 'missing') return 'missing';
          if (r.status === 'ok' && r.rating.answered) return 'already';
          return 'error';
        });
      })
      .catch(function () {
        return 'error';
      });
  }

  var api = {
    PROJECT: PROJECT,
    COMMENT_MAX: COMMENT_MAX,
    CHOICES: CHOICES,
    partsFor: partsFor,
    choicesFor: choicesFor,
    wordOf: wordOf,
    setPart: setPart,
    skipPart: skipPart,
    tokenFrom: tokenFrom,
    ratingFrom: ratingFrom,
    fetchRating: fetchRating,
    problemWith: problemWith,
    answerBody: answerBody,
    sendAnswer: sendAnswer,
  };
  if (typeof module === 'object' && module.exports) module.exports = api;
  root.ShopRating = api;
})(typeof globalThis !== 'undefined' ? globalThis : this);
