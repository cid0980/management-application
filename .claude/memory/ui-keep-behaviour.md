---
name: ui-keep-behaviour
description: When building or restyling UI, never change how an existing function works
metadata:
  type: feedback
---

When building or changing UI, change only how things look and where they sit.
Do not change what an existing function, button, form, save, calculation,
repository call or route does.

**Why:** the owner said so on 2026-12-13: "Don't change a function works when
building ui". A UI change that quietly changes behaviour breaks things the
shop already relies on.

**How to apply:**
- Keep every existing callback, save, validation, calculation and route as it
  is. Restyle around them.
- If a UI change seems to need a behaviour change, or a real bug is found
  while doing UI work, stop and ask the owner first. Say what would change
  and why, and keep it as its own commit.
- Existing tests must keep passing unchanged. Only change a test when it
  checked layout details that moved, and say so.
- Still show a screenshot sample before big UI changes (see
  [[ui-direction]]).
