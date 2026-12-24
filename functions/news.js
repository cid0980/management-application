'use strict';
// WHAT HAPPENED, WHO HEARS ABOUT IT, AND WHAT THE PHONE SAYS
//
// Pure functions, no Firebase: given a record before and after a change they
// say which pushes to send. index.js does the sending. Mirrors what the app
// itself works out on a running phone (lib/domain/reminders/team_news.dart),
// so a phone that is closed hears the same news.
//
//   to: { admins: true, exceptUid }  every owner/admin except the person who
//                                    did it
//   to: { uid }                      one person (the technician, the requester)
//   to: { everyone: true }           every member, owner and staff (a phone
//                                    came in that a customer asked for)

const READY = 'Ready';

const text = (v) => (v == null ? '' : String(v)).trim();

const device = (o) =>
  [text(o.brand), text(o.model)].filter(Boolean).join(' ') || text(o.orderNumber);

const customer = (o) => text(o.customerName) || text(o.customerPhone);

function lastEvent(order, kind, detail) {
  const history = Array.isArray(order.history) ? order.history : [];
  for (let i = history.length - 1; i >= 0; i--) {
    const e = history[i] || {};
    if (e.kind === kind && (detail === undefined || e.detail === detail)) return e;
  }
  return null;
}

// A repair was written. Covers: taken in by somebody else (owner hears), given
// to a technician by somebody else (the technician hears), made Ready by
// somebody else (owner hears).
function repairNews(before, after) {
  if (!after) return [];
  const out = [];
  const route = `/service/${after.id}`;
  const subject = device(after);
  const people = customer(after);

  if (!before) {
    const received = lastEvent(after, 'received');
    if (received && received.byUid) {
      out.push({
        key: `rep:${after.id}`,
        kind: 'repair',
        to: { admins: true, exceptUid: received.byUid },
        subject,
        detail: people,
        by: text(received.byName),
        route,
      });
    }
  }

  const tech = text(after.technicianUid);
  const techBefore = text(before && before.technicianUid);
  if (
    tech &&
    tech !== techBefore &&
    text(after.assignedBy) !== tech &&
    !['Completed', 'Returned'].includes(after.status)
  ) {
    out.push({
      key: `asg:${after.id}:${tech}`,
      kind: 'assigned',
      to: { uid: tech },
      subject,
      detail: people,
      by: '',
      due: after.expectedCompletionAt || '',
      route,
    });
  }

  const readyNow = after.status === READY;
  const readyBefore = !!before && before.status === READY;
  if (readyNow && !readyBefore) {
    const e = lastEvent(after, 'status', READY);
    if (e && e.byUid) {
      out.push({
        key: `rdy:${after.id}:${text(e.at)}`,
        kind: 'ready',
        to: { admins: true, exceptUid: e.byUid },
        subject,
        detail: people,
        by: text(e.byName),
        route,
      });
    }
  }
  return out;
}

// A bought phone was added.
function handsetNews(before, after) {
  if (before || !after || !text(after.addedByUid)) return [];
  const title = [text(after.brand), text(after.model)].filter(Boolean).join(' ');
  return [
    {
      key: `hs:${after.id}`,
      kind: 'handset',
      to: { admins: true, exceptUid: text(after.addedByUid) },
      subject: title,
      detail: text(after.sellerName),
      by: text(after.addedByName),
      route: `/inventory/second-hand/${after.id}`,
    },
  ];
}

// A bill was completed by somebody else.
function saleNews(before, after) {
  if (!after || after.status !== 'completed') return [];
  if (before && before.status === 'completed') return [];
  if (!text(after.soldByUid)) return [];
  return [
    {
      key: `bill:${after.id}`,
      kind: 'bill',
      to: { admins: true, exceptUid: text(after.soldByUid) },
      subject: text(after.invoiceNumber),
      detail: customer(after),
      by: text(after.soldBy),
      route: `/sales/${after.id}`,
    },
  ];
}

// A punch request was sent (the owner hears) or answered (the sender hears).
function requestNews(before, after) {
  if (!after) return [];
  const out = [];
  if (!before && after.status === 'pending') {
    out.push({
      key: `req:${after.id}`,
      kind: 'punchRequest',
      to: { admins: true, exceptUid: text(after.uid) },
      subject: text(after.name),
      detail: '',
      by: text(after.name),
      route: '/attendance',
    });
  }
  const wasPending = !before || before.status === 'pending';
  if (wasPending && ['approved', 'refused'].includes(after.status)) {
    out.push({
      key: `ans:${after.id}:${after.status}`,
      kind: after.status === 'approved' ? 'requestApproved' : 'requestRefused',
      to: { uid: text(after.uid) },
      subject: '',
      detail: '',
      by: '',
      route: '/attendance',
    });
  }
  return out;
}

// ---- the words, in the shop's language (Settings › Language) ----

const WORDS = {
  en: {
    someone: 'Someone',
    repair: (n, by) => [`New repair: ${n.subject}`, `${n.detail} · taken in by ${by}`],
    handset: (n, by) => [
      `Phone bought: ${n.subject}`,
      n.detail ? `${n.detail} · bought in by ${by}` : `Bought in by ${by}`,
    ],
    bill: (n, by) => [`New bill ${n.subject}`, `${n.detail} · billed by ${by}`],
    punchRequest: (n, by) => [
      `${by} sent a punch request`,
      'Open Attendance to approve or refuse',
    ],
    requestApproved: () => ['Your punch request was approved', 'Open Attendance to see it'],
    requestRefused: () => ['Your punch request was refused', 'Open Attendance to see it'],
    assigned: (n, by, when) => [
      `New repair for you: ${n.subject}`,
      `${n.detail} · due ${when}`,
    ],
    ready: (n, by) => [`Ready: ${n.subject}`, `${n.detail} · made ready by ${by}`],
    enquiryMatch: (n) => [
      `A phone came in for ${n.subject}`,
      `${n.detail} · they asked about a ${n.asked}. Give them a call.`,
    ],
    enquiryMaybe: (n) => [
      `A phone may suit ${n.subject}`,
      `${n.detail} · they asked about a ${n.asked}. Have a look first.`,
    ],
  },
  ta: {
    someone: 'ஒருவர்',
    repair: (n, by) => [`புதிய பழுது: ${n.subject}`, `${n.detail} · ${by} எடுத்துக்கொண்டார்`],
    handset: (n, by) => [
      `போன் வாங்கப்பட்டது: ${n.subject}`,
      n.detail ? `${n.detail} · ${by} வாங்கினார்` : `${by} வாங்கினார்`,
    ],
    bill: (n, by) => [`புதிய பில் ${n.subject}`, `${n.detail} · ${by} பில் போட்டார்`],
    punchRequest: (n, by) => [
      `${by} வருகைக் கோரிக்கை அனுப்பினார்`,
      'ஏற்க அல்லது மறுக்க வருகையைத் திறக்கவும்',
    ],
    requestApproved: () => ['உங்கள் வருகைக் கோரிக்கை ஏற்கப்பட்டது', 'பார்க்க வருகையைத் திறக்கவும்'],
    requestRefused: () => ['உங்கள் வருகைக் கோரிக்கை மறுக்கப்பட்டது', 'பார்க்க வருகையைத் திறக்கவும்'],
    assigned: (n, by, when) => [
      `உங்களுக்கு புதிய பழுது: ${n.subject}`,
      `${n.detail} · கொடுக்கும் நேரம் ${when}`,
    ],
    ready: (n, by) => [`தயார்: ${n.subject}`, `${n.detail} · ${by} தயார் செய்தார்`],
    enquiryMatch: (n) => [
      `${n.subject} அவர்களுக்கு ஒரு போன் வந்துள்ளது`,
      `${n.detail} · அவர்கள் ${n.asked} கேட்டார்கள். அவர்களை அழைக்கவும்.`,
    ],
    enquiryMaybe: (n) => [
      `${n.subject} அவர்களுக்கு ஒரு போன் பொருந்தலாம்`,
      `${n.detail} · அவர்கள் ${n.asked} கேட்டார்கள். முதலில் பார்க்கவும்.`,
    ],
  },
  hi: {
    someone: 'कोई',
    repair: (n, by) => [`नई मरम्मत: ${n.subject}`, `${n.detail} · ${by} ने लिया`],
    handset: (n, by) => [
      `फ़ोन ख़रीदा: ${n.subject}`,
      n.detail ? `${n.detail} · ${by} ने ख़रीदा` : `${by} ने ख़रीदा`,
    ],
    bill: (n, by) => [`नया बिल ${n.subject}`, `${n.detail} · ${by} ने बिल बनाया`],
    punchRequest: (n, by) => [
      `${by} ने पंच अनुरोध भेजा`,
      'मंज़ूर या मना करने के लिए हाज़िरी खोलें',
    ],
    requestApproved: () => ['आपका पंच अनुरोध मंज़ूर हुआ', 'देखने के लिए हाज़िरी खोलें'],
    requestRefused: () => ['आपका पंच अनुरोध नामंज़ूर हुआ', 'देखने के लिए हाज़िरी खोलें'],
    assigned: (n, by, when) => [
      `आपके लिए नई मरम्मत: ${n.subject}`,
      `${n.detail} · देना है ${when}`,
    ],
    ready: (n, by) => [`तैयार: ${n.subject}`, `${n.detail} · ${by} ने तैयार किया`],
    enquiryMatch: (n) => [
      `${n.subject} के लिए एक फ़ोन आया है`,
      `${n.detail} · उन्होंने ${n.asked} पूछा था। उन्हें फ़ोन करें।`,
    ],
    enquiryMaybe: (n) => [
      `${n.subject} के लिए एक फ़ोन शायद ठीक हो`,
      `${n.detail} · उन्होंने ${n.asked} पूछा था। पहले देख लें।`,
    ],
  },
};

// "03/12/2026, 4:30 PM" in the shop's own clock (India), the app's date style.
function formatWhen(iso) {
  if (!iso) return '';
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return '';
  const parts = new Intl.DateTimeFormat('en-GB', {
    timeZone: 'Asia/Kolkata',
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: 'numeric',
    minute: '2-digit',
    hour12: true,
  }).formatToParts(d);
  const get = (t) => parts.find((p) => p.type === t)?.value ?? '';
  return `${get('day')}/${get('month')}/${get('year')} ${get('hour')}:${get('minute')} ${get('dayPeriod').toUpperCase()}`;
}

// The notification's title and body for [news] in [lang] (en, ta or hi).
function render(news, lang) {
  const w = WORDS[lang] || WORDS.en;
  const by = text(news.by) || w.someone;
  const [title, body] = w[news.kind](news, by, formatWhen(news.due));
  return { title: title.trim(), body: body.replace(/^\s*·\s*/, '').trim() };
}

module.exports = {
  repairNews,
  handsetNews,
  saleNews,
  requestNews,
  render,
  formatWhen,
};
