---
name: git-does-the-testing
description: Do not run the full test suite or phone builds locally before a push; analyze, check it fits origin/main, push, and GitHub tests and builds
metadata:
  type: feedback
---

Owner, 23 Dec 2026 (voice): do not test everything locally. Build the code, check it fits the original code, push to Git; Git does the testing and builds the app.

**Why:** local full runs take time while the owner waits.
**How to apply:** after a build they asked for: `flutter analyze`, fetch and compare with origin/main, at most the small tests of the part changed, then push that work. Say plainly what was not tested here. Live rules/hosting still need their OK. Related: [[test-on-phone]], [[note-bugs-fix-later]].
