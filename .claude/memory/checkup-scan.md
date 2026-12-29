---
name: checkup-scan
description: "23 Dec 2026: marketplace app's checkup result comes into our app by scanning a code (Buy phone Condition + repair hand-over); design drawn, waiting for approval"
metadata:
  type: project
---

Owner's idea (23 Dec 2026): the marketplace app (`french_mobiles`, a phone reseller app) finishes its auto checkup and shows a code; our app scans it and fills the Condition step in Buy phone, and the pre-delivery checklist in repair hand-over.

- Newest code: `the Mac`, branch `refactor/structure` = its own private repo (6075ec4). Main is older. The build on the phone is from 18 Sep.
- Way: idea 1, a scanned code, no internet (typed number and start-from-our-app were the other two).
- Drawing: artifact (id) "Scan the checkup", 12 screens. Building in either app waits for the owner's yes.
- The owner said the marketplace app is also still in development with test data, to be wiped later. That is not leave to touch its live Firebase projects: ask.
- Rules drawn: not checked is never a pass; staff can change any answer; never overwrite what staff tapped; a line's own test is picked in Settings.

**Why:** checking a phone by hand takes too long.
**How to apply:** propose first, wait for the owner's yes, then draw, then build ([[design-in-artifacts]]). The laptop check ([[phone-checkup-step4]]) stays.

**Built and PUSHED 23 Dec 2026** (owner said "Push both now"): ours c643bd5 on main, marketplace 5faf5bb on `refactor/structure`. `lib/.../checkup_code.dart` in the two apps are a pair: a change in one needs the other and the shared sample in both tests. `checklistTests` in `firestore.rules` is LIVE since 23 Dec (owner said yes).

On the phone: Shop TEST and "French Mobiles TEST" (`com.example.french_mobiles.test`, built from a throwaway copy with only the id, name and google-services package changed). The old `com.example.french_mobiles` is signed with another computer's key, so it can never be updated from this Mac; never uninstall it.

**Why one at a time:** the Mac (8 GB) restarted on 23 Dec with two test suites and an emulator running together. Run big suites one after another, `--concurrency=3`.
