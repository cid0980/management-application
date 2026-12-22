// THE RATING PAGE'S LOGIC (rate.html), kept apart so it can be tested
// against the database emulator (test/rules/rate_page.test.mjs).
//
// The customer has no account and installs nothing. The page talks to the
// shop's database through its public REST address, with no key and no
// sign-in: firestore.rules already let anyone read ONE rating by its
// unguessable code, and answer it ONCE (stars 1-5, a short comment, the
// time set by the server, and the optional yes/no answers and reasons from
// the fixed lists below). Nothing else is reachable this way.
(function (root) {
  'use strict';

  var PROJECT = 'fm-shop-dev-71842';
  var API = 'https://firestore.googleapis.com/v1';
  var COMMENT_MAX = 500;

  // The optional questions after the stars (owner, 2026-12-22). The same ids
  // as lib/domain/ratings/rating.dart and firestore.rules.
  var QUESTIONS = ['service', 'staff', 'onTime', 'price'];
  var BAD_REASONS = ['late', 'notFixed', 'rude', 'tooCostly'];
  var GOOD_REASONS = ['fast', 'friendly', 'goodWork', 'fairPrice'];

  /** "What you liked" for 4 or 5 stars, "what went wrong" for 1 to 3. */
  function reasonsFor(stars) {
    return stars >= 4 ? GOOD_REASONS : BAD_REASONS;
  }

  /** Only known questions with true or false. */
  function cleanAnswers(answers) {
    var out = {};
    QUESTIONS.forEach(function (q) {
      if (answers && typeof answers[q] === 'boolean') out[q] = answers[q];
    });
    return out;
  }

  /** Only the reasons offered for these stars, each once, in list order. */
  function cleanReasons(reasons, stars) {
    var picked = reasons || [];
    return reasonsFor(stars).filter(function (r) { return picked.indexOf(r) >= 0; });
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
   * The one write: stars and comment, the time from the server's clock, and
   * any answers and reasons given (none: the fields are left out).
   */
  function answerBody(project, token, stars, comment, extra) {
    var fields = {
      stars: { integerValue: String(stars) },
      comment: { stringValue: (comment || '').trim() },
    };
    var paths = ['stars', 'comment'];
    var answers = cleanAnswers(extra && extra.answers);
    var reasons = cleanReasons(extra && extra.reasons, stars);
    if (Object.keys(answers).length) {
      var map = {};
      Object.keys(answers).forEach(function (q) {
        map[q] = { booleanValue: answers[q] };
      });
      fields.answers = { mapValue: { fields: map } };
      paths.push('answers');
    }
    if (reasons.length) {
      fields.reasons = {
        arrayValue: { values: reasons.map(function (r) { return { stringValue: r }; }) },
      };
      paths.push('reasons');
    }
    return {
      writes: [
        {
          update: {
            name: docName(project, token),
            fields: fields,
          },
          updateMask: { fieldPaths: paths },
          updateTransforms: [
            { fieldPath: 'ratedAt', setToServerValue: 'REQUEST_TIME' },
          ],
          currentDocument: { exists: true },
        },
      ],
    };
  }

  function hasExtra(stars, extra) {
    return Object.keys(cleanAnswers(extra && extra.answers)).length > 0 ||
      cleanReasons(extra && extra.reasons, stars).length > 0;
  }

  /**
   * 'sent' | 'already' | 'missing' | 'error'. [extra] is optional:
   * { answers: { service: true, ... }, reasons: ['fast', ...] }.
   */
  function sendAnswer(token, stars, comment, o, extra) {
    var c = opts(o);
    return c
      .fetch(c.api + '/projects/' + c.project + '/databases/(default)/documents:commit', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(answerBody(c.project, token, stars, comment, extra)),
      })
      .then(function (res) {
        if (res.ok) return 'sent';
        if (res.status === 404) return 'missing';
        // Refused: the usual reason is that it was answered already. Asked
        // again rather than guessed.
        return fetchRating(token, o).then(function (r) {
          if (r.status === 'missing') return 'missing';
          if (r.status === 'ok' && r.rating.answered) return 'already';
          // Not answered, and refused with extra answers: a database whose
          // rules do not know them yet. The stars and comment still go.
          if (r.status === 'ok' && hasExtra(stars, extra)) {
            return sendAnswer(token, stars, comment, o, null);
          }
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
    QUESTIONS: QUESTIONS,
    BAD_REASONS: BAD_REASONS,
    GOOD_REASONS: GOOD_REASONS,
    reasonsFor: reasonsFor,
    cleanAnswers: cleanAnswers,
    cleanReasons: cleanReasons,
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
