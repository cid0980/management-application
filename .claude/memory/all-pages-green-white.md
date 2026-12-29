---
name: all-pages-green-white
description: "19 Dec 2026 owner asked to put the Mobiles/Sales/Repairs green-white look on every screen at once; done via GreenWhitePage theme, Home included"
metadata:
  type: project
---

On 2026-12-19 the owner said they liked the Mobiles, Sales and Repairs look and were tired of designing each screen, so: do all screens at once, note each screen's functions and buttons first and compare after, and build less often.

Done the same day (uncommitted at first): `GreenWhitePage` theme in lib/ui/theme/form_look.dart wraps every shell page (app_shell `_pageLook`) and the pages outside the shell (router.dart); NavySearchBlock restyled; hard-coded forest colours swapped on ~20 pages. Note in docs/UI_ALL_SCREENS_2026-12-19.md. `tools/ui_inventory/inventory.py` lists keys/buttons/routes/data calls/words per file: run before and after a restyle and diff (it was the same).

**Why:** per-screen canvas rounds were too slow for the owner.
**How to apply:** for a look-only change across many pages, change shared theme and widgets and prove nothing moved with the inventory diff, instead of drawing a board per page. Home went green and white too, the same day (owner: "we need it in new style"); no forest page is left. Not pushed until the owner says so. Build the web preview once per batch, run the full tests once. See [[design-in-artifacts]], [[ui-polish-2026-12]].

Home's today's sales box is black (owner picked C of green / pale green / black, 2026-12-19): the main figures must stand out from the white cards.
