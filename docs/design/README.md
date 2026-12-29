# Design drawings

The look of the app today is in `docs/DESIGN_GUIDE.md` and in the code. These
drawings show how it got there. Many show options that were **not** picked, and
some show things that were changed later. Never build from a drawing without
checking the app and `docs/CONDITIONS.md` first.

All names, phone numbers, IMEIs and amounts in them are practice data.

To look at one, download the repo and open the `.html` file in a browser (the
ones ending in `.dc.html` need the internet for the letters, and the folder
`forest-lime/_runtime` next to them).

## Green and white (the look today): `drawings/`

| Folder | What | Picked |
|---|---|---|
| `2026-12-28-usual-way-to-pay` | usual way to pay, before and after | not decided here: see `pay_row.dart` |
| `2026-12-28-printing-a-sticker` | printing a sticker, before and after | |
| `2026-12-28-phone-lock` | phone lock in Buy phone | |
| `2026-12-24-app-review-before-after` | the flow review | see `docs/handoff/2026-12-25/` |
| `2026-12-23-scan-the-checkup` | scan the checkup code | built |
| `2026-12-23-assistant` | the assistant, before and after | |
| `2026-12-23-settings` | Settings in one look | built |
| `2026-12-23-sale-bill-step` | New sale, step 1 and discount | built |
| `2026-12-23-paid-by` | Paid by, three looks | C |
| `2026-12-22-reports-charts` | Reports with charts | B, with card 5 from A |
| `2026-12-22-reports-before` | Reports before that change | old |
| `2026-12-22-staff-wallet` | reward wallet | built |
| `2026-12-22-help-button` | one help button on top | B |
| `2026-12-22-customer-rating` | rating page | A, part by part |
| `2026-12-22-scan-and-sign` | scan and signing | the signing tools were taken out later |
| `2026-12-22-pages-under-more` | the ten pages under More | built |
| `2026-12-22-due-payments` | Due Payments | B, the black box |
| `2026-12-22-tap-and-swipe` | tap and swipe effects | cards from B, bottom bar from C |
| `2026-12-21-forms-and-lists` | Buy phone, repair and sale forms, lists, colours, card charge (168 boards) | colour D |
| `2026-12-14-sticker-types` | the three stickers | |

## Older looks, for reference only

| Folder | What |
|---|---|
| `forest-lime/` | dark green and lime, 7 to 9 December. Replaced by green and white on 15 December. The form steps and card layouts began here |
| `board-vs-app-2026-12-09/` | those drawings next to the app of that day |
| `drawings/2026-11-24-first-ideas` | first ideas |
| `navy/`, `periwinkle/`, `counter-v2/`, `A-*`, `B-*`, `C-*`, `Main` | November looks, not used |
