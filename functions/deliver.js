'use strict';
// Who to tell, with what, and the bookkeeping that makes it happen once.
// Takes its database and messenger so a test can give it an emulator and a
// fake.

const news = require('./news');

// The Android channel the app creates for team news (see
// phone_reminders_android.dart: 'repair-assigned').
const CHANNEL = 'repair-assigned';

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
  // are still a member.
  async function recipients(shopId, to) {
    if (to.uid) {
      const m = await db.doc(`shops/${shopId}/members/${to.uid}`).get();
      return m.exists ? [to.uid] : [];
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
      const res = await messaging.sendEachForMulticast({
        tokens: targets.map((t) => t.token),
        notification: { title, body },
        data: { route: item.route, kind: item.kind },
        android: {
          priority: 'high',
          notification: { channelId: CHANNEL, tag: item.key },
        },
      });
      // A token the phone no longer answers to is dropped, so the list does
      // not grow for ever.
      const stale = [];
      res.responses.forEach((r, i) => {
        const code = r.error && r.error.code;
        if (
          code === 'messaging/registration-token-not-registered' ||
          code === 'messaging/invalid-registration-token'
        ) {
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

module.exports = { makeDeliver, CHANNEL };
