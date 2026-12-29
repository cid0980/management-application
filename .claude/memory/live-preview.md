---
name: live-preview
description: Small UI changes show in about 1 second with the app-live preview (hot reload); no web build per correction
metadata:
  type: project
---

Since 2026-12-19, launch config `app-live` (.claude/launch.json, untracked, port 8815) runs `flutter run -d web-server` in debug with SAMPLE_HOME. First start takes about 70 seconds. After an edit: `kill -USR1 $(cat <pid file>)` hot reloads in about 0.6 s and the page keeps its place. The pid file path is in the config's `--pid-file` (a session scratchpad; change it if the folder is gone).

**Why:** the owner asked whether every small correction needs a build; waiting annoyed them.
**How to apply:** use app-live for colour, text and position changes. Run the tests once at the end of a batch, push once for one APK. Don't edit lib/ while a full test run is going. See [[all-pages-green-white]], [[simple-english]].
