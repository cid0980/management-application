---
name: test-on-phone
description: "Every change must be tried on the owner's phone (Shop TEST), not only the web preview, before saying it works"
metadata:
  type: feedback
---

From 21 Dec 2026 the owner says: test every change on their mobile. "It should work in mobile perfectly." The web preview is not enough (no real keyboard, typing tools unreliable there).

**Why:** the app is used on phones in the shop; keyboard, camera and scrolling only show their real behaviour on a phone. The owner is short of time, so testing happens while design work goes on.
**How to apply:** after each change, hot reload Shop TEST on the phone and check it there (screenshot through adb). Use the preview only for a quick first look. See [[phone-live-test-app]], [[live-preview]].

**Never tap blind (22 Dec 2026):** a scripted "back" closed Shop TEST, and the next scripted taps opened the owner's old live "FrenchMobiles" web app from the home screen and landed on real repairs. Before every single input, check that `com.frenchmobiles.fm_shop.test/` is `topResumedActivity`; stop if not. Do not put `keyevent 4` in a chain right after `text`: take a picture first.

**Bottom bar has five tabs since 22 Dec 2026 (Settings for the owner):** tap points on the owner's phone (1080 wide), y 2140: Home 108, Mobiles 324, Repairs 540, Sales 756, Settings 972. The old four-tab points hit the wrong tab.
