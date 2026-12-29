---
name: design-in-artifacts
description: "Design each page as an artifact mock-up first, the owner comments on it, then build it in Flutter; never hide or remove a button"
metadata:
  type: feedback
---

From 2026-12-14, UI work goes in two steps. First, design the whole page as an HTML artifact mock-up. The owner views it, comments on it or edits it, and I change it quickly. Only once the page is agreed do I build it in the Flutter app.

**Why:** rebuilding the app, running tests and reloading the preview for every small change was too slow for the owner.

**How to apply:**
- Each mock-up shows every button and action the real screen has today. Read the screen's code first and list them.
- Never hide, fold away or remove a button in a design, and point this out in each mock-up.
- Keep the Forest & Lime tokens.
- See [[show-options-first]], [[help-inside-box]] and [[ui-polish-2026-12]].

The Buy phone canvas is at (drawing on the owner's Claude account) . The script that generates it is in the session scratchpad and may be gone.

Decisions so far (2026-12-14):
- Sign step buttons, option B: "Save & print label" across the full width on top; underneath, one row with Back, Save and "Buy another".
- Condition step: one "?" only, on the grade card. The heading's help words merge into it.
- The "Send to repair after saving" switch has no explanation text under it; its "?" holds the words.

Colours (2026-12-15): the owner shared a black/green/white advert. Canvas page "Colour options" holds A (today), B, C, D. The owner picked **D (exactly like the picture: white page, green #3CC418 with white words)** for the **Mobiles page only** for now; built via `TabHeaderLook.greenWhite` and `lib/ui/theme/green_white.dart`. Other pages and the shared dock stay Forest until the owner says otherwise.

Bottom bar (2026-12-15): the user edited board "Dock 1 · White" on the canvas personally and approved it: full-width white bar on every page, no + inside it; a floating green button bottom-right instead (Buy phone with its name on Mobiles, + elsewhere). Built in app_shell.dart / action_dial.dart. The user can edit boards in the page, so always re-read the canvas before building.

**2026-12-15:** Repairs follows Mobiles in green and white (owner picked board Repairs-1, "build 1"): the + is New repair, no button at the top. Bar and + slide away on scroll on the four tab pages. Owner wants to approve each new page on the canvas BEFORE it is built ("show them artifact screen i will approve"). Home and Sales are still forest.

**2026-12-15 (later):** Sales built from board Sales-2: Paid / "₹X owed" tag at the card's bottom right, time after the payment method; drafts, cancelled and financed bills keep their own words. No coloured dots on the tabs of Repairs and Sales. Mobiles + Repairs installed on the owner's Samsung (SM-S166V) by adb from the GitHub build 44aa43d; Sales not pushed at that point. Only Home, the forms and the other pages are still forest.

**2026-12-15 (forms):** owner approved ("Yes, build them") Buy phone, Repair and Sale forms in green and white; built as `GreenWhiteForm` + `context.look` in `lib/ui/theme/form_look.dart` (the pop-ups a form opens inherit it; pages without it stay forest). Owner's choice for the "?": one thin line inside a thin round outline, no filled background; white on the green profit card. Home, Settings, record pages and the other pages are still forest.
