# What the owner found on the phone, 15 December 2026

From 8 photos of handwritten notes.

**State, 15 December evening:** all thirteen are built and every test passes
(2,552). The owner picked
1b, 10 and 11 on the design canvas (page "Phone test: pick 3"). "Today" below is
how the app was before.

- **Version tested:** build 205 (commit `341e2da`), the newest one on GitHub.
  It has the green and white forms.
- **Form:** the notes call it the "mobile" form. Every screen they name is in
  **Buy phone** (Mobiles > +), so the points below are about that form unless
  they say otherwise.
- "Today" is what the code does, read on 15 December. Points 1 and 1b were also
  seen on the phone.
- **Look** = only the design changes. **Behaviour** = the form works
  differently, so it gets its own commit (`CLAUDE.md`).

Code: `lib/ui/screens/second_hand/second_hand_form_sheet.dart`, unless another
file is named.

## Bugs

### 1. Tour: the keyboard covers the tour card and the bright frame is out of line
- **Owner:** opening the keyboard in the seller details, and in other forms,
  puts things out of line. It happens in the tour, not in normal use.
- **Today:** seen on the phone (Mobiles > "?", step 2 of 11, Seller).
  - The keyboard opens when the tour types, and it covers the lower part of the
    tour card: **Skip and Next cannot be seen or tapped**.
  - After the keyboard is closed, the bright frame stays where the box used to
    be. The seller box is then hidden behind the card.
- **Cause:** `lib/ui/tour/app_tour.dart`. `type()` opens the keyboard and
  leaves it open. The frame is measured once and not again when the page moves,
  and the card's place (`_CardPlacement`) does not allow for the keyboard.
- **To do:** close the keyboard when the tour has finished typing, and measure
  the frame after that. The seller list under the box shows only while the box
  has the cursor, so check that it still shows. Check every tour that types:
  Buy phone, Repair, Sale and the rest.
- **Kind:** behaviour of the tour only.

### 1b. Mobiles page: the money line under the search bar is cut off
- **Owner:** the cash below the search bar, with the + amount, overflows.
- **Today:** seen on the phone: the line ends "· +₹…", so the profit at the end is cut.
- **Cause:** `lib/ui/screens/second_hand/second_hand_list_screen.dart`,
  `mobiles-summary`: one line only, cut with "…" when it is too long.
- **Built (owner picked A):** two lines, on hand and selling for, then paid and
  profit. A very long line gets smaller instead of being cut. Repairs and Sales
  keep one line; it fits in Tamil.
- **Kind:** look.

### 2. "Paid now" can be more than the price, with no warning while typing
- **Owner:** Paid to seller 1,000 and Paid now 5,000 shows nothing. The warning
  comes only after tapping "Next: Photos".
- **Today:** confirmed. The check runs all the time, but its message ("Paid now
  cannot be more than the price") waits for Next.
- **To do:** show the message under the box as soon as the amount is too big.
- **Kind:** behaviour (when the message appears; the rule stays the same).

### 3. "Government photo ID checked" stays on after the photos are removed
- **Owner:** add the ID photos, turn the button on, remove the photos: the
  button is still on.
- **Today:** confirmed. Removing an ID photo does not turn it off. Saving is
  still stopped, because the form asks for the photos again.
- **To do:** turn it off when either ID photo is removed.
- **Kind:** behaviour.

### 4. "Send to repair after saving" shows nothing when turned on
- **Owner:** nothing appears when it is turned on. Only the "?" explains it.
- **Today:** confirmed. The switch has no line under it. The repair sheet opens
  after the phone is saved.
- **To do:** when it is on, show one short line under it saying what will happen
  after saving.
- **Kind:** look.

## Changes asked for

### 5. Use an (i) for field details, not a "?"
- **Owner:** "?" means the tour. In forms it shows details, so use (i) there.
- **Today:** both use a "?".
- **To do:** change the mark in forms to (i), and keep "?" for the tour. Keep it
  inside the box, as decided before. The new Technician mark on the Repair form
  changes too.
- **Where:** `lib/ui/widgets/field_help.dart` (one place for every form).
- **Kind:** look.

### 6. Move to the next box when a number is complete
- **Owner:** when a phone number or IMEI reaches its full count, go to the next
  box by itself. People can go back to correct it.
- **Owner's doubt:** if they come back to change only one digit, how do they
  move on from the number keyboard?
- **Today:** it stays in the box. The limits are already known: 10 digits for a
  phone number, 15 for an IMEI (`lib/ui/widgets/input_rules.dart`).
- **Built:** it moves on only the first time a number is completed. Somebody who
  comes back to correct any digit stays in the box. An IMEI whose check digit
  is wrong also stays, next to its warning.
- **Kind:** behaviour. Use the same rule in every form.

### 7. Two messages for a new brand, model, RAM or storage
- **Owner:** typing a new brand shows "New — it will be added..." and also
  "+ Add ... as a new brand". The same for model, RAM and storage.
- **Today:** confirmed. Colour and supplier do it too.
- **To do:** show only one. Suggestion: keep the "+ Add" button and drop the
  sentence.
- **Kind:** look. What is typed is still added to the list on save.

### 8. More space between "Special features / notes" and "Warranty ends on"
- **Today:** confirmed in the preview: the heading sits right on top of the
  field name.
- **Kind:** look.

### 9. Other costs: more than one, each with a name
- **Owner:** there is only one fixed box. When an amount is added, ask what it
  was for, so there can be several. The note ends with "Add a repair feature".
- **Today:** confirmed, one amount with no name.
- **Decided (owner, 15 December):** work like "Add a repair": tap Add, type
  what it was for and the amount, and add as many as needed.
- **Kind:** behaviour, and what is saved changes. Old phones with one amount
  must still open and add up the same.

### 10. A new repair does not show in a summary at the bottom
- **Owner:** after adding a repair, the summary at the bottom does not show it.
  The note also says the "Your profit" part will be removed in the future.
- **Today:** the repair total is added into the cost line of the profit card at
  the top of the step. There is no summary at the bottom.
- **Decided (owner, 15 December):** add a small summary at the bottom: price,
  each repair, other costs and the total. The "Your profit" card stays until the
  owner says to remove it.
- **Built (owner picked the third drawing):** "Total cost" sits above Next on
  the Money step; a tap opens the price, each repair, each other cost.
- **Kind:** look. The sums stay the same. Keep costs hidden from staff who
  cannot see them today.

### 11. Seller's declaration: show three points first
- **Owner:** show three points, then "See more details" for the rest.
- **Today:** all the points show (9 in the standard one; the shop can write its
  own in Settings).
- **Built (owner picked B):** three points, the fourth fades out, then "See more
  details (6 more)"; "Show less" closes it. A list of four or fewer shows whole.
- **Worth knowing:** the form tells staff to read every line to the seller, and
  the seller signs for all of them.
- **Kind:** look.

### 12. Tick boxes in place of the on/off buttons
- **Owner:** for "The seller has heard and agreed to all of this" and
  "Government photo ID checked".
- **Today:** both are switches.
- **Kind:** look.

## Also seen while checking

- The Buy phone tour said "Five short steps", but the form has 6. Fixed.
- A repair added on the Money step is not kept in an unfinished draft (other
  costs are). Not changed; ask the owner.

## Still to check

- On the phone: add and remove a real photo, the tour with the keyboard, moving to
  the next box, the ID tick after a photo is removed.
- The Hindi screens, and the product and customer pages, were not opened.

Also seen: on the Sales list in Tamil, the line saying how much customers owe is
very tiny. It was like that before.
