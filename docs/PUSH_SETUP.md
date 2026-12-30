# Push notifications when the app is closed — setup

What this does: when something happens in the shop (a repair taken in, a phone
bought, a bill made, a punch request, a job marked Ready, a job given to a
technician, a phone came in that a customer asked for), the right phones buzz
**even if the app is closed**. The app
already did this while it was open; the server part adds the closed-app case.

It needs the Firebase **Blaze** plan (already on) and the one-time steps below.
Nothing here can be done from the app itself: the functions have to be
deployed from a computer signed in to your Firebase account.

## 1. Find your Firestore location (one minute)

Firebase console → project `fm-shop-dev-71842` → Firestore Database → Data →
the **Location** shown at the top (for example `asia-south1 (Mumbai)`).

The functions must be deployed to the same region. The default in the code is
`asia-south1`. If yours is different, create `functions/.env` containing:

```
FM_REGION=your-region-here
```

(example: `FM_REGION=asia-south1`; a multi-region such as `nam5` uses `us-central1`).

## 2. Deploy (a computer with Node 22 and the Firebase CLI)

```
npm install -g firebase-tools
firebase login
cd functions && npm install && cd ..
firebase deploy --only functions,firestore:rules --project fm-shop-dev-71842
```

The **rules must go out in the same deploy**: the app saves each phone's push
address in `pushTokens`, which the old rules refuse. If you deploy only the
functions, no phone can register.

## 3. On each phone

Install the new build, sign in, and allow notifications when asked. Open the
app once; that registers the phone. Phones that were already signed in
register the next time the app opens.

## 4. Check it works

1. Phone A (owner) signed in, then fully closed (swipe it away).
2. Phone B (staff) takes in a repair.
3. Phone A should buzz within a few seconds.

If not: Firebase console → Functions → Logs. Common causes:
- Function deployed to a different region than Firestore (deploy error or no
  trigger fires).
- Phone never opened the app after updating (no token saved yet).
- Phone battery saver on Realme / Oppo / Vivo / Xiaomi killing background
  apps: allow the app to run in the background / auto-start in phone settings.
- Notification permission denied on Android 13+.

## A phone came in for an enquiry (added 24 December)

`pushEnquiryMatches` watches new phones in Mobiles and tells **everybody in
the shop, owner and staff**, when one suits an open enquiry
(`functions/matches.js`). It is a new function: run the deploy in step 2
again (`firebase deploy --only functions --project fm-shop-dev-71842` is
enough; the rules did not change). Until then, each phone says it itself
while the app is open, and the assistant shows the card either way.

## What happens while push is not set up

Nothing breaks. The phone keeps telling the team itself while the app is open,
exactly as before. The phone stops doing so only after the server has proved it
sent something for your shop in the last 45 days, so you cannot end up with
neither.

## Cost

Cloud Functions on Blaze has a free monthly allowance (millions of calls);
a single shop's usage is far below it. Set a budget alert in Google Cloud
console → Billing as a safety net.

## The repair status page (added 30 December)

`repairStatusPage` and `repairStatusNumbers` (`functions/status.js`) keep one
small public copy of each repair that has a link, in `repairStatus/{code}`.
`hosting/status.html` shows it. The page needs all three parts live: the two
functions, the `repairStatus` rule in `firestore.rules`, and hosting. Until
then the app sends its messages without a link.

**Live since 30 December 2026**, on the owner's yes, and only this part: the
live rules were first the ones of 23 December plus `repairStatus` and
`callPhones`.

On 30 December, later the same day (owner: "Yes push new rule", "Deploy all the
rules necessary"), `firestore.rules` as in the repo went live: the role
switches, who may change an invite (R-128), asking for a rating on a bill and
the usual way to pay; and the `pushEnquiryMatches` function. Read back
afterwards: the live Firestore rules, storage rules and index are the same as
the repo's. Nothing in the rules or functions is waiting.
