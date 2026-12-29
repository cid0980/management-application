---
name: scan-camera-full-screen
description: Owner's pick (19 Dec 2026) for every scan button - full-screen camera, look B, opens at once
metadata:
  type: feedback
---

Every scan button opens the full-screen camera straight away (look B: picture fills the screen, green corners, 1×/2×, torch, white "Type the number" bar with gallery). Shared widget: `lib/ui/widgets/scan_camera.dart`.

**Why:** the owner wants scanning to feel like the phone's own camera, "very easy for them", and disliked a scan button that moved to another page first.
**How to apply:** new scan buttons use `scanOneBarcode` / `scanAndLookUp`, never a small camera box or a jump to `/scanner`. Keep MobileScanner beside its listener, not inside (red screen otherwise). 2× zoom is a guess until tried on the phone. See [[house-ui-patterns]], [[show-options-first]].
