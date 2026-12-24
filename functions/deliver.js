'use strict';
// Who to tell, with what, and the bookkeeping that makes it happen once.
// Takes its database and messenger so a test can give it an emulator and a
// fake.

const news = require('./news');

// The Android channel the app creates for team news (see
// phone_reminders_android.dart: 'repair-assigned').
const CHANNEL = 'repair-assigned';

// FCM sends at most this many messages in one call.
const BATCH = 500;

// What a phone filed in pushTokens is one of two things. The app (with
// firebase_messaging 17) files its Firebase Installation ID: 22 letters, no
// colon. An older app filed a registration token, which always has a colon
// ("<installation id>:APA91b..."). Each goes in its own field: an
// installation ID sent as a token is refused by FCM, and was then taken for a
// dead phone and deleted, so a closed app never heard anything.
function targetOf(value) {
  const v = String(value);
  return v.includes(':') ? { token: v } : { fid: v };
}

// Only these mean the phone is gone for good. A refused message
// ("invalid-registration-token" is also what FCM says for a bad request)
// does not delete anybody's phone.
const GONE = new Set([
  'messaging/registration-token-not-registered',
  'messaging/installation-id-not-registered',
]);

function makeDeliver({ db, messaging, serverTime, logger }) {
  const dataOf = (snap) => {
    if (!snap || !snap.exists) return null;
    return { id: snap.id, ...snap.data() };
  };

  async function shopLanguage(shopId) {
    try {
      const s = await db.doc(`shops/${shopId}/settings/options`).get();
      const code = s.exists ? String(s.data().language || '') : '';
      return ['en', 'ta', 'hi'].includes(code) ? code : 'en';
    } catch (e) {
      return 'en';
    }
  }

  // Every current admin's uid, and (when [uid] is given) that person if they
  // are still a member, or (when [everyone] is set) every member.
  async function recipients(shopId, to) {
    if (to.uid) {
      const m = await db.doc(`shops/${shopId}/members/${to.uid}`).get();
      return m.exists ? [to.uid] : [];
    }
    if (to.everyone) {
      const all = await db.collection(`shops/${shopId}/members`).get();
      return all.docs.map((d) => d.id).filter((id) => id !== to.exceptUid);
    }
    const admins = await db
      .collection(`shops/${shopId}/members`)
      .where('role', '==', 'admin')
      .get();
    return admins.docs.map((d) => d.id).filter((id) => id !== to.exceptUid);
  }

  async function tokensOf(shopId, uids) {
    const out = [];
    for (let i = 0; i < uids.length; i += 30) {
      const q = await db
        .collection(`shops/${shopId}/pushTokens`)
        .where('uid', 'in', uids.slice(i, i + 30))
        .get();
      for (const d of q.docs) out.push({ ref: d.ref, token: d.data().token || d.id });
    }
    return out;
  }

  // Triggers can run more than once for one change: the first run claims the
  // news item, later runs find it taken and do nothing.
  async function claim(shopId, key) {
    try {
      await db
        .doc(`shops/${shopId}/pushLog/${encodeURIComponent(key)}`)
        .create({ at: serverTime() });
      return true;
    } catch (e) {
      if (e.code === 6 || /already exists/i.test(String(e.message))) return false;
      throw e;
    }
  }

  async function deliver(shopId, items) {
    if (items.length === 0) return;
    const lang = await shopLanguage(shopId);
    for (const item of items) {
      if (!(await claim(shopId, item.key))) continue;
      const uids = await recipients(shopId, item.to);
      if (uids.length === 0) continue;
      const targets = await tokensOf(shopId, uids);
      if (targets.length === 0) continue;
      const { title, body } = news.render(item, lang);
      const base = {
        notification: { title, body },
        data: { route: String(item.route || ''), kind: String(item.kind || '') },
        android: {
          priority: 'high',
          notification: { channelId: CHANNEL, tag: item.key },
        },
      };
      const messages = targets.map((t) => ({ ...base, ...targetOf(t.token) }));
      const res = { successCount: 0, failureCount: 0, responses: [] };
      for (let i = 0; i < messages.length; i += BATCH) {
        const part = await messaging.sendEach(messages.slice(i, i + BATCH));
        res.successCount += part.successCount;
        res.failureCount += part.failureCount;
        res.responses.push(...part.responses);
      }
      // A phone that is gone for good is dropped, so the list does not grow
      // for ever.
      const stale = [];
      res.responses.forEach((r, i) => {
        const code = r.error && r.error.code;
        if (GONE.has(code)) {
          stale.push(targets[i].ref.delete());
        } else if (r.error) {
          logger.warn('push failed', { shopId, kind: item.kind, code });
        }
      });
      await Promise.all(stale);
    // The phones read this to know push is working, and stop telling people
    // the same news themselves (lib/domain/reminders/push_status.dart).
    if (res.successCount > 0) {
      await db
        .doc(`shops/${shopId}/pushStatus/server`)
        .set({ lastSentAt: serverTime() }, { merge: true });
    }
      logger.info('push sent', {
        shopId,
        kind: item.kind,
        sent: res.successCount,
        failed: res.failureCount,
      });
    }
  }


  return { deliver, dataOf, recipients, tokensOf };
}

module.exports = { makeDeliver, CHANNEL, targetOf };
