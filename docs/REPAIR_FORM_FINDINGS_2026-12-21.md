# Repair form: filled on the owner's phone, 21 Dec 2026

The owner wants the repair form to work like Buy phone. This is what was
seen when a repair was filled in on the phone (Shop TEST, admin), and the
Buy phone -> Send to repair path walked again. Nothing was changed.

## Already the same as Buy phone (shared pieces)

- Swipe down to close, asking first (DiscardGuard).
- The find box over long rows of choices.
- A second tap on a picked choice unpicks it (R-10 part 2).
- The customer box moves up while typing, and shows Add first.
- "Works / No display / Dead" folds to one line with Change.
- Step bar, green-white look, draft kept.
- The IMEI keyboard closes by itself after 15 digits.

## Missing in the repair form

1. **Typing does not move the box to the top.** Brand: the box stops just
   above the keyboard and the brand choices under it are hidden. Buy phone
   uses `TypingToTop`; the repair form does not.
2. **A pick does not move on.** Picking Vivo stays on Brand; picking PIN
   opens the Code box but the cursor does not go into it (R-10 part 1).
3. **Help (i) inside the boxes:** Buy phone has 14, repair has 3. Estimate
   quoted, Advance paid, IMEI, Promised date have none.
4. **No rupee sign** in Estimate quoted and Advance paid (Buy phone shows it).
5. **No Split** for how the advance was paid (only Cash, UPI, Card).
6. **Costs are plain boxes** (Raw material, Outside labour), not the cost
   card with the profit band that Buy phone has.
7. **Model box says "Search viv models"** while the brand is still being
   typed, before a brand is picked.
8. **Photos:** the 4 boxes do nothing when tapped in Shop TEST, with no
   message. They need the photo uploader set up; Buy phone's photos work in
   the same app because they go through the photo queue. Check on the real
   app; if it is the same there, it is a bug.

## Send to repair from Buy phone

- Works: with the switch on, after Save the Send to repair sheet opens, and
  the job is made in Repairs. (An earlier "it did not open" was a missed tap.)
- **Bug:** closing that sheet without sending says "not sent to repair", but
  the message shows behind the WhatsApp thank-you sheet and is gone before
  it can be read. The person never learns the phone was not sent.
- Long way to finish (seen earlier today): Repair done on the phone is
  refused -> open job -> Start -> Ready -> tick 13 checks -> back to the
  phone -> Repair done -> cost.
- The shop's own phone job shows Call and WhatsApp with no customer,
  "Estimate quoted Rs 0", and after the checks "Handed back" and "Print
  final bill".
