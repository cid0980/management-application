# Handoff — start here

> **Read `NEXT_STEPS.md` first.** It lists what is not built yet (ratings
> wallet, forms in the details layout, signing key) and is newer than the
> rest of this file.

Written 7 December 2026 for whoever takes this repo over and works on it from
their own computer. `README.md` is the longer background (languages,
multi-tenant design, the rule table). Where the two disagree, **this file is
newer**.

## 1. What this is

**Shop Manager** (`fm_shop`): a Flutter app for mobile-phone shops — repairs,
second-hand phones, sales and bills, products and stock, customers, enquiries,
due payments, expenses, suppliers, attendance and salary, staff, tasks,
ratings, labels and scanner, reports, settings. English, Tamil and Hindi.
Data is in Firebase (Firestore + Auth + Storage + Cloud Functions), one shop
per `shops/{shopId}`.

- Repo: `https://github.com/cid0980/management-application`
- Main branch: `main`. Every push to `main` builds the Android app.
- Latest APK (always the newest build of `main`, no login needed):
  `https://github.com/cid0980/management-application/releases/download/latest/shop-manager.apk`

## 2. Set up your computer (once)

You need:

| Tool | Version | Why |
|---|---|---|
| Flutter | **3.47.x stable** (CI uses 3.47.9) | the app |
| JDK | 17 (Temurin) | Android build |
| Android SDK | platform 36, build-tools 36 | Android build |
| Node.js | 22 | Cloud Functions + rules tests |
| Firebase CLI | latest (`npm i -g firebase-tools`) | rules/functions deploy, emulator |
| Git | any | |

```bash
git clone https://github.com/cid0980/management-application.git
cd management-application
flutter pub get
flutter doctor -v          # Android toolchain must be green
```

Android Studio is the easiest way to get the SDK and an emulator. A real phone
over USB with "USB debugging" on works too (`flutter devices` lists it).

## 3. Run, check, build

```bash
flutter run                      # on the connected phone / emulator
flutter run -d linux             # desktop, no phone needed (Linux only)

flutter analyze                  # must say "No issues found!"
flutter test                     # 2,213 tests, all pass at handoff
flutter build apk --release      # local APK in build/app/outputs/flutter-apk/
```

**CI does the same**: `.github/workflows/build-apk.yml` runs analyze + test +
build on every push to `main`, and puts the APK on the `latest` release. If
analyze or any test fails, no new APK is published — so run both before you
push.

## 4. Firebase

- Project: **`fm-shop-dev-71842`** (config in `lib/firebase_options.dart` and
  `android/app/google-services.json`, both committed — these are client keys,
  not secrets; security is in the rules).
- You need to be added to that Firebase project (Firebase console → Project
  settings → Users and permissions) by the owner to deploy anything.
- Deploy after changing rules or functions:

```bash
firebase login
firebase use fm-shop-dev-71842
firebase deploy --only firestore:rules,storage      # after editing firestore.rules / storage.rules
firebase deploy --only firestore:indexes           # after editing firestore.indexes.json
cd functions && npm install && cd ..
firebase deploy --only functions                     # after editing functions/
firebase deploy --only hosting                       # once, and after editing hosting/
```

- **Customer rating page** (`hosting/rate.html`): a small web page, no app
  and no sign-in, served at `https://fm-shop-dev-71842.web.app/rate/<code>`.
  The app sends rating links there by itself when Settings has no web
  address, but only after checking the page answers — until
  `firebase deploy --only hosting` has been run once, "Send a link" says
  it is not set up and points staff to "Customer rates on this phone",
  which needs nothing. Tested against the rules in
  `test/rules/rate_page.test.mjs`.

- **Google sign-in inside the app** (the phone's own account sheet instead
  of Chrome, `lib/data/google_in_app.dart`) needs the app registered with
  Google. Until then the button opens the old browser page, so nothing
  breaks. To switch it on:
  1. The APK must be signed with the same key every time. CI signs with a
     fresh debug key on every run when the `ANDROID_KEYSTORE_*` secrets are
     not set (see `.github/workflows/build-apk.yml`), and its fingerprint
     changes each build. Set those secrets.
  2. Get the key's fingerprints: `keytool -list -v -keystore
     upload-keystore.jks -alias <alias>` (SHA1 and SHA256 lines). If the app
     is on Google Play with Play App Signing, also add the "App signing key"
     fingerprints from Play Console > Test and release > App integrity.
  3. Firebase console > Project settings > Your apps > Android app
     `com.frenchmobiles.fm_shop` > Add fingerprint: add each SHA1 and SHA256.
  4. Authentication > Sign-in method: Google must be on.
  5. Download the new `google-services.json` there and replace
     `android/app/google-services.json` (today's has no `oauth_client`
     entries; the new one must have them). Commit it; CI builds the APK.

  **Status 2026-12-13:** steps 1 to 5 are done. The release key (SHA-1
  `6b5dceb2…`, read from the signed APK) and one other key are registered,
  and `google-services.json` was replaced: it now has 3 `oauth_client`
  entries (two Android, one web). The sheet should replace Chrome from the
  next APK. When the app goes on Google Play with Play App Signing, add the
  "App signing key" fingerprints too and download the file again.

- **Push notifications when the app is closed** come only from the
  functions in `functions/`, so they must be deployed (`firebase deploy
  --only functions`); Cloud Functions need the Blaze (pay as you go) plan.
  The phones file their FCM **registration token** (`getToken` /
  `onTokenRefresh`, `lib/data/push/push_registrar.dart`), which the function
  sends as `token` (it has a colon; an ID without one goes as `fid`). Until
  2026-12-13 the app waited for an Installation ID (`register` /
  `onRegistered`) that never came, so no phone in any shop was filed and the
  server sent nothing. The ID route needs FID mode on in the manifest, and on
  Android sends to an FID came back "not registered" (firebase-android-sdk
  issue 8874, open in December 2026). Move to the ID only once that is
  fixed. After installing a new APK, open the app once on each phone so it
  files itself; then `shops/{shop}/pushTokens` should not be empty.
  The function's region (`asia-south1` in `functions/index.js`, or the
  `FM_REGION` variable) must match the Firestore database's location.
  Nobody is told about their own action: a punch request, repair, bought
  phone or bill goes to the *other* admins (`exceptUid` in
  `functions/news.js`, `myUid` in `lib/domain/reminders/team_news.dart`).
  To test, send it from a second account.

- **Last deployed 2026-12-13** (commit bb60f30): `firestore.rules`,
  `firestore.indexes.json`, the 4 functions (asia-south1), `storage.rules`
  and `hosting/`. Any later change to those files is not on the server until
  it is deployed again.
- Rules tests (need Java + Firebase CLI, run against the emulator):

```bash
cd test/rules && npm install && cd ../..
firebase emulators:exec --only firestore,storage --project fm-shop-rules-test "cd test/rules && npm test"
# exact commands: test/rules/README.md
```

- Functions tests (need the Firestore emulator, else most are skipped):
  `cd functions && npm install && cd .. && firebase emulators:exec --only firestore --project demo-fm-push "cd functions && npm test"`.

## 5. Signing (important before real users)

Without the four GitHub secrets `ANDROID_KEYSTORE_BASE64`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, each
CI build is signed with a throw-away key, so a new APK **cannot install over
the old one** (uninstall first). See `docs/SIGNING.md`. Never commit the
`.jks` file or `android/key.properties` (both are created only inside CI).

## 6. Where things are

```
lib/app/       sign-in state, router (every route), nav menu
lib/domain/    business rules, no Flutter — each has tests in test/domain
lib/data/      repositories: Firestore…Store (real) + InMemory…Store (tests)
lib/ui/
  shell/       app frame, drawer, bottom bar, page intro boxes
  screens/     one folder per area (service, sales, second_hand, …)
  widgets/     shared parts: shop_ui.dart (cards, fact grid), fact_icons.dart,
               empty_state.dart, floating_art.dart, loading.dart, info_box.dart
  theme/       app_theme.dart — all colours come from here
lib/l10n/      app_en.arb, app_ta.arb, app_hi.arb (all screen text)
functions/     Cloud Functions (push notifications, ratings)
firestore.rules, storage.rules
docs/          FLOW.md, SIGNING.md, PUSH_SETUP.md, PHOTOS_SETUP.md,
               PLAY_STORE.md, ATTENDANCE_DESIGN.md, ai/AVOID_THESE_BUGS.md
```

## 7. Rules the tests enforce (they will fail your build)

1. **All screen text goes in the .arb files**, never typed in Dart. Add the key
   to `app_en.arb`, `app_ta.arb` **and** `app_hi.arb` (before the final `}`),
   then run `flutter gen-l10n`. The Tamil/Hindi text must not be the English
   text copied. (`test/ui/language_test.dart`)
2. **No symbols as words on screen** (`⋯`, `→` and similar) — write the word.
   (`no_symbol_icons_test`)
3. Salary text must not say "this month" (`salary_words_test`).
4. Colours only from `AppTheme` — don't hard-code new colours.
5. Screens talk to a repository in `lib/data/`, never to Firestore directly.
6. Animations must stop when the phone has "remove animations" on
   (`MediaQuery.disableAnimations`) and must finish, so `pumpAndSettle` works in
   tests.
7. `dart format lib` may change `lib/data/logo_picker.dart`; undo that one with
   `git checkout lib/data/logo_picker.dart`.

Read `docs/ai/AVOID_THESE_BUGS.md` before adding forms — it lists bugs that
were already found and fixed once.

## 8. How the owner likes changes

- Show a sample (screenshot) before big UI changes.
- **Don't change the structure of existing forms/pages** unless asked —
  polish alignment, spacing and labels only.
- Simple words, nothing broken, every page easy to use.
- Searching a customer is **by name** (phone-number lookup was rejected).

## 9. State at handoff

Done and pushed (newest first):

- A phone stored as "Sold", "SOLD" or " sold " reads as sold
  (2026-12-14). The status was compared exactly, so any other spelling (the
  web app wrote ones this build did not know) read as "In stock": for sale
  again, and its IMEI refused the same phone when bought back. Read trimmed
  and lower-cased in `stockStateOf` (`lib/domain/inventory/stock_state.dart`);
  "Being repaired" reads as repairing. This was the one way found that a
  sold phone still counts as in stock; the live list, the IMEI check and the
  "Buy this phone" check all go through it.
- The same for repairs, bills and enquiries (2026-12-14): a repair stored
  as "completed" read as open (and went overdue), a bill stored as
  "Completed" read as a draft (out of the takings, and could be completed
  again). Each now reads its status without case or spaces and keeps this
  build's spelling; a status nobody knows stays as written (a bill: draft).
  Tests: `test/domain/stored_status_test.dart`.
- Payment methods too (2026-12-14): a method stored as "cash", " UPI " or
  "bajaj finance" fell outside the Cash/UPI figures, and a financed bill
  read as owed by the customer (Due Payments). `canonicalMethod`
  (`lib/domain/sales/payment_methods.dart`) reads every stored method in
  this build's spelling: bills and their payments, repair advances,
  expenses, payments to sellers and suppliers, salary advances and months
  ("carried" stays Carried). A method the shop added is kept as written.
  Tests: `test/domain/stored_method_test.dart`.
- A repair part stored as quantity "2" and a warranty stored as "30"
  (text, not a number) read as 2 and 30 (2026-12-14); they read as 1 and
  no warranty, so the job's parts cost and its warranty end were wrong.
  `_whole` in `lib/domain/service/service_order.dart`, as a bill's line
  already did. Test in `test/domain/stored_status_test.dart`.
- A date stored as text with a zone ("2026-12-13T20:30:00Z", as
  JavaScript writes it, e.g. from the web app) is read in local time
  (2026-12-14, owner said yes). It was read as UTC, so a record from
  0:00–5:30 a.m. in India counted on the day before. `normalizeDate` in
  `lib/domain/common/dates.dart`. Round-trip tests compare the moment
  (`?.toUtc()`), not the UTC flag. Test in `test/domain/end_of_day_test.dart`.
- A day ends at the next midnight (2026-12-14): report ranges stopped at
  23:59:59.999, and the pay card called a month over from 23:59 on its last
  day (`monthIsOver` in `lib/domain/attendance/salary.dart`). Test:
  `test/domain/end_of_day_test.dart`.
- A salary month stored as "Paid" reads as paid (it read as unpaid, so
  it could be paid again), and a punch request stored as "Approved" reads
  as approved (2026-12-14). Tests in `test/domain/stored_status_test.dart`.
- "Returned" has one door (2026-12-14): the repair store refuses
  `setStatus(…, 'Returned')`, and a save cannot turn an open job Returned,
  in both the phone store and the Firestore store. Only `markReturned`
  (asks why, gives the advance back or keeps it as the fee, sets the
  closing date) closes a job that way. An edit of a job already Returned
  keeps it Returned. The screen already hid the option; this locks it.
- A repair taken in at 23:59 can be saved (2026-12-14): "came in on a day
  still to come" was checked against 23:59:00, so the day's last minute
  refused every new repair. It is now "before the start of tomorrow".
- "Buy this phone" needs the seller's ID at save (owner, 2026-12-13): see
  the Buy-a-repair-customer's-phone entry below.
- Every details page in the handset page's layout B (owner, 2026-12-13:
  "do the same design pattern for all other details page"): photos (or a
  short panel with an icon or the person's initials) on top, a summary card
  over their edge with the answer people came for, the cards people work
  from left open, and every other section folded to one line with a short
  answer (`lib/ui/widgets/detail_layout.dart`: `DetailHero`, `SummaryTitle`,
  `SummaryAmount`, `FoldRow`). Handset, repair, bill, customer, product and
  enquiry pages. Keys: `fold-<name>` on a folded line, `fold-<name>-close`
  on it while open. Tests that reach into a section open them all first
  (`test/folds.dart`, `openFolds`); each page has a "starts folded" test.
  Photos on top follow the photo rule: "Tap to view" until opened once.
- Pages come in row by row as they open (owner, 2026-12-13): rows on list,
  detail and home pages rise and fade in one after another for the first
  450 ms (`lib/ui/widgets/rise_in.dart`, `PageEntrance` in the router).
  Rows added later just appear; less-motion turns it off.
- The shop's own pictures (owner, 2026-12-13), only where needed: the
  sign-in page (a shop front, on a phone 720 dp tall or more and not while
  typing), the cannot-reach page, and after a sale (the sale-complete
  picture on the Say thank you sheet and beside the bill number in the
  message). Empty pages keep their moving icons: the owner said pictures
  there were not needed. Vector files in `assets/pictures/`, drawn by
  `ShopPicture` (`lib/ui/widgets/shop_picture.dart`, flutter_svg). Plain
  shapes only: no `<text>`, `<pattern>` or `url(#…)` (a test checks).
- Buttons dip when pressed and spring back (owner, 2026-12-14): from the
  theme for filled, outlined, text and icon buttons
  (`AppTheme.pressDip`), and `PressDip` for the dock tabs and the + button.
  Off when the phone asks for less motion. The tap is unchanged.
- Buy a repair customer's phone (owner, 2026-12-13): repair page, More,
  "Buy this phone". Only on a closed customer job (handed back, or returned
  unrepaired), so the repair bill is settled first; an open job says to
  finish it first. Refused at once if a phone with that IMEI is already in
  stock (not sold); a phone the shop sold before can come back as a new
  record. It opens the normal purchase form with the brand, model, IMEI and
  the customer as the seller (a customer on the books comes linked, with
  their other number, ID and earlier ID photos) and "Bought from repair job
  …" in the notes. Price, paid now and method, the seller's signature
  (required) and ID photos are the purchase form's own, unchanged. The
  seller's ID is required at save for this kind of purchase only (owner,
  2026-12-13): its number, or photos of both sides (the same rule as
  printing the declaration). A normal purchase keeps the ID optional at
  save. Its draft is kept per job
  (`draft:second_hand:repair-<job id>`), apart from the normal purchase
  draft. Nothing new is stored on the server and no rules changed.
- Reports leave no money out of an older period. Bills, repairs, phones
  bought and supplier purchases now keep `moneyMonths` (e.g.
  `['2026-03','2026-05']`, see `lib/domain/common/money_months.dart`), and
  Reports asks the server for the records with money in the period's months
  (`fetchMoneyBetween`; Firestore's automatic array index, nothing to
  deploy). Expenses older than the newest 400 are asked for by date
  (`fetchBetween`). Records last saved before this update have no
  `moneyMonths`: for them a balance collected in another month than the bill
  is still only found while the bill is in the 90-day live list.
- Fewer reads: products load like customers (one full download, then the
  phone's own copy and only what changed; `lib/data/delta_sync.dart`), and
  a staff phone reads its own punches of the last month and this one, not
  every punch ever. The punch question needs the index in
  `firestore.indexes.json` (`firebase deploy --only firestore:indexes`);
  until it is deployed the app falls back to the old, larger read.
- "Sold elsewhere" (a second-hand phone sold without a bill) now asks Cash
  or UPI and is money in on Reports (`soldMethod` on the phone). Phones
  marked sold elsewhere before this have no method and stay out, as before.
- Forms & details polish: ₹ sign always shown in every money box (was hidden
  until you typed), short facts like "Redmi Note 13" no longer wrap in the
  2-column grid, the repair page's technician card now has a "Technician"
  label.
- Moving pictures on every empty screen; a different turning-ring picture on
  every loading screen.
- "What is this for?" box on every Settings page and on 12 More-menu pages
  (Got it hides it, the ⓘ button brings it back).
- Staff page explains Admin vs Staff; salary card step-by-step help;
  attendance settings explained with worked examples.

Open / not started:

1. Done 2026-12-14 (owner said yes): each supplier has a page of their own (tap the name on
   the Suppliers list, route `/suppliers/<name>`,
   `lib/ui/screens/suppliers/supplier_detail_screen.dart`): what is owed,
   call/WhatsApp when a number is saved in Settings, bought/paid/owed, every
   purchase (tap to pay, as on the list) and New purchase for that supplier.
- Decided 2026-12-14 (owner said yes): hourly staff pay the fixed late fine
  per late mark, as the app already did; the half-day-per-N-marks rule skips
  them. Locked by a test in `test/domain/salary_test.dart`.
2. Done 2026-12-14 (owner said yes): a new bill and a new repair's advance
   start at the method this phone used last (`lib/data/last_payment_method.dart`).
   Only Cash, UPI and Card are remembered; Split and finance never are.
3. Ratings: technician wallet and admin-set reward amount — not built. The
   owner said yes on 2026-12-14; next session builds it test-first. Plan:
   - A rating (`lib/domain/ratings/rating.dart`) has no technician yet. When
     the link is made, copy the job's `technician` and `technicianUid`
     (`ServiceOrder`) onto it, so a later reassignment does not move it.
     Old ratings without them count for nobody (no guessing by name).
   - Settings (owner only): reward per rating, by stars (e.g. ₹0 for 1–3,
     ₹20 for 4, ₹50 for 5); whole rupees, 0 allowed, no minus (§1).
   - The wallet is worked out from the answered ratings, not stored as a
     running sum: earned = sum of rewards for that technician's answered
     ratings; paid = rewards paid out (a record like a salary advance:
     amount, day, method, who paid); due = earned − paid. Paying out is
     money out on its day (Reports counts it, like supplier payments).
   - Staff see their own wallet on their Tasks/More page; the owner sees
     every technician's on the Ratings page with "Pay". Update
     `firestore.rules` for any new collection (owner writes, staff read
     own) and deploy to fm-shop-dev-71842 only.
4. Forms in the details layout (owner said yes 2026-12-14), look only: the
   eight `*_form_sheet.dart` files (customer, enquiry, expense, product,
   sale, second_hand, service, task). Keep every field key, check, save and
   step as it is; change only the frame (title block on top, sections as
   cards like `FoldRow`). Check each one with the overflow sweep in ta/hi at
   360 wide (`test/ui/overflow_sweep_test.dart` already walks every step).
5. Done 2026-12-13: rules, indexes, the four functions, storage rules and
   hosting deployed to fm-shop-dev-71842; none of them changed since. Deploy
   again after any change to those files (section 4).
6. Signing secrets for a stable install key (section 5). Only the owner can
   do this (their own keystore; never commit it, the repo is public).

## 10. Git habits used so far

- Work on a branch, push it, then merge/push to `main` when tests pass
  (pushing `main` = new APK for the shop).
- One commit per finished change, message says what the shop owner will see.
- Never commit: `.jks`, `key.properties`, `.env`, `build/`, `node_modules/`.
