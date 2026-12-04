# How the APK is signed, and why it matters

Android and Google sign-in both go by the key an APK is signed with.

- **Without a key supplied:** the build machine makes a throw-away debug key on
  every run. Every APK then has a different fingerprint, so a new build cannot
  be installed over the last one (the old app has to be uninstalled first), and
  anything registered against a fingerprint (Google sign-in) stops working
  after each update. The build prints a warning when this happens.
- **With the shop's key supplied as four GitHub secrets:** every build is
  signed with the same key, so updates install over each other and a
  fingerprint registered once keeps working.

## The four secrets

GitHub → the repo → Settings → Secrets and variables → Actions → New
repository secret. Names exactly:

| Name | What it is |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | the key file, as one long line of text |
| `ANDROID_KEYSTORE_PASSWORD` | the key file's password |
| `ANDROID_KEY_ALIAS` | `shop` |
| `ANDROID_KEY_PASSWORD` | the same password |

The key itself is never committed to the repository. **Keep a copy of it
somewhere safe (a password manager, your own drive).** If it is lost, the next
build gets a new fingerprint and every phone must uninstall once.

## Firebase

Register the key's fingerprints once: Firebase console → Project settings →
Your apps → the Android app → Add fingerprint (SHA-1 and SHA-256). They are
printed by `keytool -list -v -keystore <file>`.

## Play Store

A store build needs its own upload key (see PLAY_STORE.md): put that key in the
same four secrets instead. Its fingerprints must be added in Firebase too.

## Changing keys costs one uninstall

A phone that has an APK signed with a different key must uninstall it before the
new one installs.
