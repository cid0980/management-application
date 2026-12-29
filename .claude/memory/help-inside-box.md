---
name: help-inside-box
description: "The field \"?\" help button stays inside the white box at its right end, not up on the name line"
metadata:
  type: feedback
---

The "?" help button on form fields stays inside the white box, at its right end. On 2026-12-14 I moved every "?" up to the field's name line to match the boards. The owner disliked it ("i like the old style"), so it was put back.

**Why:** the owner prefers the old look, even where a board draws the "?" on the name line.

**How to apply:** when following a board, don't move the "?" out of the box. Names that start flush-left above the box are fine. See [[house-ui-patterns]] and [[ui-polish-2026-12]].

**Changed for Buy phone (owner, 2026-12-19: "i like the icon, change the icon in every field in this form like that"):** there every ⓘ is small (18) at the right end of the name line, outside the box (`HelpAbove` in `lib/ui/widgets/field_help.dart`); a scanner icon has its place inside the box. All other forms keep the ⓘ inside the box until the owner says so.
