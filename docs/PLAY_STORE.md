# Launching on Google Play — checklist

Written 2026-11-22. Requirements change; check each against the Play Console
help pages on the day you submit.

## Already done in the code

| Requirement | Where |
|---|---|
| Target API 36 (Android 16) | Flutter 3.47.7 default (`targetSdkVersion = 36`) |
| Internet permission in the **release** manifest | `android/app/src/main/AndroidManifest.xml` |
| Label printing over the shop network (plain `http://192.168.x.x`) | `usesCleartextTraffic="true"` in the manifest |
| Camera optional, so camera-less devices can install | `uses-feature … required="false"` |
| App name in one place | `android/app/src/main/res/values/strings.xml` (now **Shop Manager**) |
| Release signing from an upload key kept out of git | `android/app/build.gradle.kts` reads `android/key.properties` |
| **In-app account deletion** | More → Delete my account (`AuthState.deleteAccount`) |
| Security rules: no cross-shop reads, staff cannot make themselves admin | `firestore.rules`, 48 emulator tests in `test/rules/` |
| Tamil, Hindi, English | `lib/l10n/*.arb` |
| **Delete my account works for Google logins** (they have no password: they confirm by picking their Google account) | `AuthState.deleteAccount`, `test/ui/delete_account_test.dart` (13 Dec 2026) |
| **App bundle (.aab) for Play**, signed with the upload key, built by CI on every push to main | `.github/workflows/build-apk.yml`; download: `releases/download/latest/shop-manager.aab` (13 Dec 2026) |
| Privacy policy and delete-account **web pages** | `hosting/privacy.html`, `hosting/delete-account.html`; online after `firebase deploy --only hosting` (13 Dec 2026) |
| Version code goes up by itself | CI uses the run number as the build number |
| App icon (all densities + adaptive) and 512×512 store icon | `android/app/src/main/res/mipmap-*`, `docs/store/` |
| 1024×500 feature graphic | `docs/store/feature-graphic-1024x500.png` |

## You have to do these (need your accounts)

1. **Decide the app's final name and application ID.**
   `applicationId = "com.frenchmobiles.fm_shop"` can never change after the
   first upload. If the app is sold to many shops, a neutral ID (for example
   `com.<yourcompany>.shopmanager`) is better than one shop's name. Change it
   in `android/app/build.gradle.kts` *and* re-run `flutterfire configure`,
   because `google-services.json` is tied to the ID.
2. **Point the app at the live Firebase project** and deploy the rules:
   ```bash
   firebase use fren-75087
   firebase deploy --only firestore:rules
   ```
3. **Create an upload key** (once; back it up — losing it is painful):
   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
   Then create `android/key.properties` (already in `.gitignore`):
   ```
   storePassword=…
   keyPassword=…
   keyAlias=upload
   storeFile=/home/you/upload-keystore.jks
   ```
4. **The .aab to upload:** CI builds it on every push to main, signed with
   the upload key from the repository secrets:
   `https://github.com/cid0980/management-application/releases/download/latest/shop-manager.aab`.
   Turn on **Play App Signing** when you create the app (Play keeps the final
   key; yours is the upload key). Then copy Play's **app signing SHA-1 and
   SHA-256** into Firebase (Project settings, your Android app), or Google
   sign-in will fail in the Play-installed app.
5. **Put the two public pages online** (Play needs a **web link** for
   deletion, not only the in-app button). They are ready as
   `hosting/privacy.html` and `hosting/delete-account.html` (publisher
   Vegrix, contact support.vegrix@gmail.com, filled in 13 Dec 2026); after
   any edit, `firebase deploy --only hosting`. The links for the Play Console are then
   `https://<project>.web.app/privacy.html` and
   `https://<project>.web.app/delete-account.html`.
6. **Closed test first.** A personal developer account made after
   13 Nov 2023 must run a closed test with at least **12 testers for 14
   continuous days** before production. Shop staff and friends with Android
   phones are enough; they must actually open the app.
7. **App access for reviewers.** The app needs a login, so give Play a
   demo email and password for a shop with some sample records in it.
8. **Store listing:** short description and full description (drafted
   below), the icon and feature graphic (in `docs/store/`), and at least two
   phone screenshots — take those after the new design is built.

## Location permission (attendance)

The manifest asks for ACCESS_FINE_LOCATION and ACCESS_COARSE_LOCATION only.
Play shows no extra declaration for foreground location; if the review asks,
the reason is: "Staff punch in and out of the shop; the shop may require the
punch to be made at the shop, so the location is read once at that moment."
The app's privacy policy (docs/privacy-policy.md) says the same.

## Data safety form — suggested answers

Check every answer against what you actually do before submitting.

| Question | Answer |
|---|---|
| Does the app collect or share user data? | Collects. Does not share with third parties (Firebase is a service provider acting for you). |
| Encrypted in transit? | Yes (Firebase uses HTTPS). The label printer link is on the shop's own network only. |
| Can users request deletion? | Yes — in the app (More → Delete my account) and at the web link. |
| Personal info: email address | Collected, required, for account management. |
| Personal info: name, phone number | Collected (staff name; the shop's customers' names and numbers typed in by staff), for app functionality. |
| Photos | Collected, optional (handset photos, ID cards on purchases), for app functionality. |
| Financial info | Purchase history (bills the shop makes), for app functionality. No card numbers are stored. |
| Location | **Precise location: collected, optional, not shared,** for App functionality (staff attendance). Read only in the foreground at the moment of a punch, and only in shops that turn on the location check. No background location: the app does not request ACCESS_BACKGROUND_LOCATION, and the location package's tracking service is removed from the manifest. |
| Contacts | **Collected, optional,** for App functionality: Import Contacts reads the phone's contacts (READ_CONTACTS, asked at that moment) and saves only the ones the user ticks as the shop's customers. Not shared. |
| Messages, health | Not collected. |
| App info and performance: crash logs, diagnostics | Collected (Firebase Crashlytics), for app stability: where the app crashed, build, phone model, Android version, account id. Not shared. |
| Device or other IDs (the app's notification token) | Collected, for App functionality (team news and reminders). Removed on sign-out. Not shared. |
| Name, email, profile picture from Google | Only for people who choose "Continue with Google", for account management. |
| Financial info: salary | Pay rates, advances and salary records the shop owner enters (attendance module), for App functionality; seen only by the owner and that staff member. |
| IMEIs | Belong to the customers' handsets being repaired or sold, not to the app's user. |

## Store listing draft (English)

**Short description (≤ 80 chars):**
Run your mobile shop: repairs, second-hand phones, sales, bills and stock.

**Full description:**
Shop Manager is built for mobile phone shops.

• Repairs — take in a phone with its IMEI, lock and complaints, print a job
  card, and hand it back only after the pre-delivery checklist.
• Second-hand phones — buy with a condition checklist and grade, print a
  label, and know what is in stock, on the bench or sold.
• Sales — scan a label, take Cash, UPI, card or finance, and print the bill.
• Customers — everyone you have served, with their repairs, bills and
  wallet balance; call or WhatsApp in one tap.
• Stock, enquiries, due payments, tasks for staff and daily reports.
• Works in English, தமிழ் and हिन्दी. Staff share one shop with their own
  logins; owners decide who is admin.

Sources used for the requirements above (check them again on the day):
Google Play Console Help, "Understanding Google Play's app account deletion
requirements" (answer 13327111); third-party 2026 guides on API 36 and the
12-testers / 14-days closed test.

## In-app update (28 Dec 2026)

The APK from GitHub updates itself (`lib/data/app_update.dart`). The Play
bundle is built with `SELF_UPDATE=off`, so the feature never runs there, but
the manifest still asks for `REQUEST_INSTALL_PACKAGES`. Play allows that
permission only for apps whose main job is installing apps: **take it out of
the manifest for the Play build before the first upload.**


## Full-screen alarms

The manifest asks for `USE_FULL_SCREEN_INTENT`, for the repair alarm over the
lock screen. Play asks what it is for when the app is submitted, and gives it by
default only to alarm and calling apps. Without it the alarm still rings, as a
banner; Settings › Reminders shows the button to allow it.
