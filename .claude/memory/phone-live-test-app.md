---
name: phone-live-test-app
description: Shop TEST on the owner's phone with hot reload - how to start it, and what is uncommitted or parked (19 Dec 2026)
metadata:
  type: project
---

The owner wants changes shown live on their phone by hot reload, not by new APKs. "Shop TEST" (`com.frenchmobiles.fm_shop.test`, debug, sample data, no server) sits beside the real app.

**Why:** installing a build for each correction is too slow; the CI-signed real app cannot be replaced by a local build without an uninstall, which is never allowed.
**How to apply:** `flutter run --debug -d <adb mdns id> --dart-define=SAMPLE_HOME=true --dart-define=NO_SERVER=true --pid-file <file>`, then `kill -USR1` (reload) or `-USR2` (restart) that pid. Java 25 breaks the build: set `GRADLE_OPTS="-Dorg.gradle.java.home=<openjdk@17 home>"` and cap memory (8 GB Mac, little disk). The owner OK'd this local debug build; release APKs still come only from GitHub.

**Parked by the owner on 19 Dec ("later we will fix"):** CI run 242 (b580f43) failed on `overflow_sweep_test` "every step of the Home forms, hi" (repair form seemed to stay open); it passes 16/16 locally; CI uses Flutter 3.47.9, the Mac 3.47.7. Uncommitted: lower bottom bar (`app_shell.dart`), test-app setup (`android/app`, `main.dart`). See [[live-preview]], [[scan-camera-full-screen]].
