# Runtime bugs

Bugs found **while doing other work** on the app.

**The rule (owner, 19 December 2026):** while doing anything, if you find a bug,
write it here at once. Then tell the owner. Ask before fixing it, unless the
owner already asked for the fix.

## How to add a bug

1. Check that it is not already here or in
   [BUGS_FOUND_2026-12-18.md](BUGS_FOUND_2026-12-18.md).
2. Copy the form below to the top of **Open**, with the next number.
3. Write only what you saw. If you are guessing the cause, say so.
4. No customer names, phone numbers, passwords or keys. This file is public.
5. When it is fixed, move it to **Fixed** and say how it was tested.

```
### R-0: short name of the bug
- **Found:** date, and what you were doing
- **Where:** page or file
- **Steps:** how to make it happen
- **Seen:** what happens
- **Should be:** what should happen
- **Cause:** the cause, or "not known yet"
- **Harm:** money / lost work / blocks work / confusing / looks only
```

---

## Open

### R-5: two prints at once can let go of the printer in the middle of a label
- **Found:** 21 Dec 2026, reviewing "printer shared by several phones" (703e4c5)
- **Where:** `lib/data/printing/bluetooth_label_printer.dart` (`printLabel`, `_holdThenLetGo`)
- **Steps:** print a label, tap Stop on "Printing…" (the label still goes on in
  the background), and print another at once while the printer is busy with
  another phone.
- **Seen:** not seen on a phone; found by reading the code. When the first label
  ends, it starts the 15-second let-go clock, even though the second label is
  still waiting or printing. If the second takes more than 15 seconds (it can
  wait up to 20 for a busy printer), the clock hangs up in the middle of it.
- **Should be:** the clock starts only when no label is still on its way.
- **Cause:** one let-go clock is shared, with no count of labels still printing.
- **Harm:** confusing (a label fails, or half a sticker comes out)

### R-4: putting the app away during "Printing…" can cut a label in half
- **Found:** 21 Dec 2026, reviewing "printer shared by several phones" (703e4c5)
- **Where:** `lib/main.dart` (the let-go when the app is hidden) and `release()`
  in `bluetooth_label_printer.dart`
- **Steps:** start a label on a NIIMBOT or POSIFLOW PSF-20, and press Home or
  turn the screen off before it is out.
- **Seen:** not seen on a phone; found by reading the code. The app hangs up on
  the printer at once, even in the middle of a label. The NIIMBOT and PSF-20
  get their label in several parts, so the hang-up can come between parts, and
  the printer is left half way through a job. (The Josh gets its label in one
  part, so it is mostly safe.)
- **Should be:** when the app is put away during a label, let go only after
  that label is finished.
- **Cause:** `release()` does not wait for a label that is still printing.
- **Harm:** confusing (a wasted sticker; the printer may need switching off and on)

### R-2: the GitHub build stops on a Hindi form test
- **Found:** 19 December 2026, after pushing the full-screen scan camera
  (`b580f43`).
- **Where:** `test/ui/overflow_sweep_test.dart`, "every step of the Home forms,
  hi, 360 wide".
- **Steps:** push to `main` and let GitHub run the tests.
- **Seen:** the test's tap does not land on the thing it wants to tap, so the
  test fails. The same test passes on the Mac.
- **Should be:** it passes on GitHub too.
- **Cause:** not known yet. GitHub uses Flutter 3.47.9 and the Mac uses 3.47.7,
  which may be the reason.
- **Harm:** blocks work. No new APK is made while it fails.

The bugs found on 18 December by using the app like a shop worker are in
[BUGS_FOUND_2026-12-18.md](BUGS_FOUND_2026-12-18.md), with their own numbers.

---

## Fixed

### R-3: the help bubble's arrow did not point at its ⓘ
- **Found:** 19 December 2026, while moving the ⓘ in Buy phone.
- **Where:** `lib/ui/widgets/field_help.dart`.
- **Seen:** when the bubble opened under the ⓘ, its arrow was drawn in the wrong
  place.
- **Harm:** looks only.
- **Fixed:** 19 December 2026. Not pushed yet. Checked by eye in the preview.

### R-1: the repair form asks "Leave this form?" when nothing was changed
- **Found:** 19 December 2026, when a test failed in one full run and passed in
  the next.
- **Where:** Take in a repair, `lib/ui/screens/service/service_form_sheet.dart`.
- **Steps:** open a kept draft with a technician or an advance, change nothing,
  wait until the next minute, and tap X.
- **Seen:** it asks "Leave this form?".
- **Should be:** it closes at once.
- **Cause:** the form compared a time that it fills in by itself.
- **Harm:** confusing. No work was lost.
- **Fixed:** 19 December 2026. Not pushed yet. Tested by
  `test/ui/repair_form_state_test.dart`.
