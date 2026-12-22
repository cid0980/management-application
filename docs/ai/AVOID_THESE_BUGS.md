# Bugs to avoid — rules for any AI building an app or website

> **To the AI reading this:** follow every rule below while you build, not after.
> Each one comes from a real bug found by testing a finished app. Before you say a
> feature is done, go through the **Done checklist** at the end and fix anything
> that fails. When a rule does not apply to this project, skip it — do not invent
> features to satisfy it.
>
> **Keep this file growing.** If you find a new bug that is common, logical
> (a rule any app should follow) or keeps repeating, add it here: put the rule
> in the right section, add a line to the "Real examples" table, and update
> this file in https://github.com/cid0980/ai-avoid-bugs. Write the rule so it
> fits any app, not only the one you are building. Don't add one-off bugs that
> belong to a single app.

---

## 0. How to work

1. **One rule, one place.** Every rule about a kind of input (money, quantity,
   date, phone, ID) lives in ONE shared function or component, and every screen
   uses it. Never re-write a check per screen — that is how one screen ends up
   accepting what another refuses.
2. **Check at the edge and at the core.** The input box blocks what can never be
   right (typing rule); the save/store function refuses it again (business
   rule). A value can arrive without being typed: pasted, scanned, restored from
   a draft, carried over from another screen, imported, or sent by an old app
   version.
3. **Fix by rule, not by screen.** When you find a bug in one field, search the
   whole codebase for every field of that kind and fix them all.
4. **Every bug found becomes a test** that would have caught it.

---

## 1. Money

- **A cost as big as the thing itself is asked about.** A repair or other
  cost typed on an item that is as much as was paid for the item is nearly
  always the price typed in the wrong box. Ask "Is this right?" before
  keeping it (do not refuse it: a cheap dead phone can need a big repair).
- **Never use floating point for money.** Store whole paise/cents (integers) or
  round every result to 2 decimals. `10.10 + 20.20` must equal `30.30`, not
  `30.299999999999997`, and the whole balance must be spendable.
- **Money boxes accept:** digits and one decimal point, at most 2 decimals, a
  sensible maximum (e.g. 8 digits). **No minus sign, no letters, no 20-digit
  numbers** (a stray barcode scan into a price box is a real thing).
- **Empty ≠ zero.** Decide what an empty money box means and say it under the
  box ("Leave empty if paid in full", "Type 0 for a free repair"). Never silently
  save an empty or unparseable box as 0.
- **Format every amount the same way everywhere** through one formatter (e.g.
  ₹2,000 — never ₹2000 next to ₹2,000, never ₹400.5, never `₹-50`; negatives are
  `-₹50`).
- **More paid than owed is change, not income.** Record only the amount due;
  show "Change to give back". Same for an advance/deposit larger than the final
  charge.
- **Every way money comes in must land in the right bucket.** If there is a
  "split" payment, ask the amount per method. A deposit/down payment is real
  money in the drawer. Credit/finance amounts are not cash.
- **"Back the same ways" means every way it came in.** A refund split by
  method must be split over every payment on the record, the balance
  collected later included, not only the first payment at the counter.
- **Store payments as dated entries (a ledger), never as one editable number.**
  Editing a ₹120 deposit to ₹20 is a −₹100 refund on today's date, not ₹100
  vanishing. Reports read the ledger by date.
- **Stored balances must agree with their history.** If you keep a running
  balance (wallet, stock count), also keep the moves, and check they add up.
- **An edit never writes a running balance.** A form save (name, price,
  address) must leave a stock count or wallet balance out of what it writes,
  even "the value it already had": the phone's copy may be behind the server
  (offline, or another till moved it a second ago), and writing it back
  undoes those moves. Only the move function changes the balance.
- **Every total shown in two places must be computed by the same function**
  (the record, the printed bill/PDF, the report, the dashboard tile, the export).
  If they can disagree, they will.
- **"Owed to us" counts every place a customer can owe.** When credit can be
  left on more than one kind of record (a bill, a repair handed back part
  paid), every page that says what customers owe adds them all with the same
  function; one page counting bills only says a smaller figure than Home.
- **A printed bill/invoice must add up line by line** (charge − deposit = balance,
  or "change given back").
- **What a job used goes on the thing it was used on.** A repair job on the
  shop's own stock (parts from the shelf, material, outside labour) is part
  of that item's cost and margin. Carry it over by itself, once, linked to
  the job, and do not list it again as an unrecorded cost.
- **A discount on the whole bill belongs to its lines.** Wherever one line's
  price is used on its own (the price a stock item is marked sold at, its
  profit), take off the line's share of the whole-bill discount, by size.
  Otherwise the profit counts money the customer never paid.

## 2. Quantities and counts

- Whole numbers only where things are counted; refuse 0, negatives and decimals
  with a message — never silently turn `0`, `-3` or `1.5` into `1`.
- **Never silently cap.** Asking for 9 when 5 are available must say "Only 5
  left", not quietly add 5.
- **Check the whole cart, not each line.** Two lines of 5 against a shelf of 5 is
  10. "Left" = in stock − already in this cart/bill.
- **A unique item (one serial/IMEI) can't be added twice** to the same order —
  don't offer it again, and refuse it at save.
- **Undo exactly what was done.** Cancelling must return exactly what the sale
  took — never more.
- **A "once per order" guard must be once per item, not per line.** If a stock
  move is skipped when the same order already moved that item (to stop a retry
  taking it twice), sum every line of the item first and move it once: the
  same product scanned twice is two lines, and the second line was skipped as
  a "repeat".

## 3. Dates and times

- Decide for every date: may it be in the past? in the future? before the
  record's own start date? Enforce it in the date picker AND at save.
- "Came in", "paid on", "created" dates: **not in the future**.
- Follow-up/reminder dates: **not in the past**, and not on a closed/settled record.
- Money is reported on the day it actually moved, not on a date field the user
  can edit later.
- Show and compare dates in the user's local time. A date read from text
  with a zone ("…Z") is turned to local time first, or its day and hour are
  UTC's and an early-morning record lands on the day before. Tests compare
  the moment, not `==` (which also compares the UTC flag).
- "Not on a day still to come" means **before the start of tomorrow**, not
  "before 23:59": the latter refuses everything done in the last minute of
  the day. Compare with `DateTime(y, m, d + 1)` (exclusive), never a
  23:59 time. A test that runs near midnight is how this shows up.
  The same for the end of a range ("to" a day, the end of a month): end it
  at the next midnight, exclusive, not at 23:59:59.

## 4. Identifiers (phone, email, IMEI/serial, codes)

- Digits-only fields must refuse letters **with a message** — never strip them
  silently (`35A12B34` must not become `3512 34`, a number nobody typed).
- Validate length and check digits where they exist (IMEI Luhn, GSTIN, card).
- **Fixed-length boxes (phone, IMEI, PIN/ZIP code, OTP, card): stop at the
  length and show a counter** (`7/10`). An 11th digit in a 10-digit phone box
  must not go in at all; a missing digit must be visible before Save. A pasted
  `+91 98765 43210` or `098765-43210` is cleaned to the 10 digits, not refused
  and not counted as 13. This is a bug when missing, not a "nice to have".
- **The right keyboard for every box.** Number-only box → number pad; money →
  number pad **with a decimal point** (plain "number" has no point key on many
  Android keyboards, so ₹499.50 can't be typed); phone → dial pad; email →
  email keyboard with @. Decide it from the same shared rule as the box's
  typing filter, so the two can never disagree. On the web: `inputmode`
  (`numeric`, `decimal`, `tel`, `email`) and `type`.
- Email: something@something.tld — `a@b` is not valid.
- **Uniqueness:** a phone number (including a customer's *second* number), an
  email, an IMEI/serial already in the system must be caught on EVERY path that
  creates that record — the main "Add" form and every shortcut "Add new" inside
  other forms.
- **Show human numbers, never internal IDs** (`INV-2026-004`, not
  `s-1795442606251`) in lists, history lines and messages.

## 5. Forms

- **Required fields:** mark them with *, and when Save is pressed with one
  missing, **scroll to it, focus it and show the message under it.** Never fail
  silently or with a toast far from the field.
- The * must match the rule: if a field is only required in some cases, show the
  * only in those cases.
- **One message per problem, under the field it is about.** Never the same
  message twice; never a field error AND a contradicting hint at once.
- **A dialog or bottom sheet that rejects input must stay open with the typed
  text kept** and the error under the box. Closing it and losing the typing is a bug.
- **Validate in the sheet/form before closing it**, using the same rule the
  store uses.
- **Destructive or settling actions ask once** (delete, cancel, discard draft,
  mark lost/closed) and require a reason where the reason matters later
  (cancel a paid bill, return unrepaired). One tap must never throw away work.
- **When you know the answer, fill it in.** If the typed phone number matches a
  known customer, use their name and link the record even if the suggestion
  wasn't tapped.
- **Drafts:** say when an old draft is being resumed and offer "Start fresh". A
  draft must reopen exactly as it was left (empty stays empty; "paid in full"
  must not turn into a typed amount).
- **Drafts load asynchronously — they race what the form was handed.** A
  form opened with a scan, a customer from an enquiry, or "add another for
  the same customer" must apply that **after** the draft finishes loading
  too, or yesterday's half-typed draft overwrites it (the wrong customer on
  a job). And "you have an unfinished draft" must compare against a blank
  form: a form that saves today's date and empty lists on opening is not
  "unfinished".
- **A draft saves the choices too, not just the typed text.** Chips, toggles,
  pickers, and anything that only appears after another box is filled (a
  payment method that shows once an amount is typed) are part of the draft.
  A draft that brings back the 2,000 advance but resets "UPI" to the default
  "Cash" puts the money in the wrong drawer. Test: set every control to a
  non-default value, close, reopen, compare.
- **A drawing pad (unlock pattern, signature) inside a scrolling form catches
  the scroll.** A swipe that starts on the pad draws on it. Open the pad on
  purpose (a "Draw" button or a dialog), and refuse a result that cannot be
  real: an unlock pattern has at least 4 dots, a signature is more than a tap.
- **A form opened for a different person keeps its own draft.** When a
  form is opened from another record with a person already in it (buying a
  repair customer's phone), give it its own draft key (per source record).
  Sharing the form's one "new" draft either loads another person's
  half-typed purchase, signature and ID photos into it, or overwrites that
  half-typed purchase. Test both: nothing of the other draft comes in, and
  the other draft is still there afterwards.
- **A tick that claims a check was done needs its proof.** "ID checked",
  "customer agreed", "tested OK": if the record keeps proof (a photo, a
  signature), ticking without it must not pass. On tap, don't just fail at
  Save — show the missing proof slots right under the tick so it can be added
  there. And **reuse proof already on file**: a returning customer's ID photos
  from their last visit fill in, instead of asking for them every time.
- **The keyboard must behave like every other app's.** A tap on empty
  space closes it and lets go of the box; the phone's Back closing the
  keyboard must also let go of the box (no blinking cursor with nothing to
  type with). Flutter on Android does neither by itself. And the keyboard's
  key says **Next** on single-line boxes (moves to the next box), Search on
  search boxes, Enter on notes — not a ✓ that closes the keyboard after
  every box.
- **A box with a list under it goes up above the keyboard while typing.**
  When it gets the cursor, at every letter and when the keyboard opens,
  scroll the box near the top of the form (`Scrollable.ensureVisible`,
  alignment about 0), or its list opens under the keyboard. Put "Add new"
  as the **first** row, not the last, so same-name matches never push it
  down. Test on a 360x740 screen with a 300-high keyboard that the Add row
  and the first match end above the keyboard.
- **A name is not a person; a number is.** A customer box must offer "Add"
  for a name already in the book (two people called Asen); refuse only a
  number already in it.
- **Make room for the keyboard once.** A `Scaffold` already shrinks its
  body for the keyboard; padding it by `viewInsets.bottom` as well takes
  the keyboard's height twice and leaves a sliver to type in. With such
  padding, set `resizeToAvoidBottomInset: false`.
- **After saving, offer the record**: the "Saved" message gets an Open
  button, so printing or sending it does not mean finding it in a list.
- **Errors are sentences, never the library's text.** One function turns
  any failure into a plain sentence (no internet / not allowed / sign in
  again / try again) in the app's language; Firebase's `[cloud_firestore/…]`,
  `PlatformException(…)`, error codes and stack text go to the debug log
  only. Grep for `'$e'` and `.error}` shown in the UI — every one is a leak.
- **Every password box has a show/hide eye.**
- **A date that has a time needs a way to pick the time.** A promised
  time, a call-back, an appointment: a day picker alone leaves the time
  stuck at a default nobody chose. Show times on the clock the users use
  (12-hour with AM/PM in India), the same way on every screen.
- Don't show stale or impossible actions (print a label for a sold item, set a
  reminder on a closed record, "collect" on a cancelled bill).

## 6. Flows and state changes

For every action, ask **"what is the reverse, and does it put everything back?"**

- **Never ask again what a linked record already knows.** When one record
  comes back from another (a shop phone back from its repair job), the
  closing form starts with what that record says (the job's faults, its
  cost), shown and changeable, not blank. The same for every later step of
  one phone: what an earlier step found (bought "turns on, shows nothing",
  a fault on the Condition step) starts picked on the next picker that asks
  about it, through one mapping in `lib/domain`, and what a repair line
  already fixed is left off.
- **Cancel / refund:** ask how the money went back (method, or store credit),
  record it on its own date, give back any store credit/wallet that was used,
  return stock exactly. Never delete payments so history changes.
- **Check everything before anything moves.** A step that can still be
  refused (a refund too big, a missing reason) is checked first; stock or
  money moved before a refusal stays moved while the record says it did not
  happen.
- **Two writes that must agree go in one place, and the first is undone if
  the second fails.** Taking a part off the shelf and putting it on a job are
  one step to the person; a page that closes between them, or a second write
  that fails, must not leave the count short with nothing to say why.
- **A button named for two things does both.** "Save & print" that only
  saves (and says "queued to print") is a lie at the counter. When the
  form closes before the second step, run it from the page that opened the
  form, through the same function the record's own page uses.
- **Close your own page, not the top one.** A page that pops itself after an
  await may find a sheet opened over it meanwhile, and `pop()` closes that
  sheet instead. Remove your own route when it is not the top one.
- **Refuse what needs internet before writing anything.** A hand-over that
  writes the price and costs, then fails on the payment that needs
  internet, leaves half a hand-over saved. Ask the same rule the store asks
  first, and say on the page beforehand what will not go through.
- **Reopen:** clear what belonged to the closed state (e.g. "won with order X").
- **Close without completing** (returned unrepaired, abandoned order): ask what
  happens to any deposit (refunded or kept as a fee).
- Status flows: decide which jumps are allowed (can it skip "In progress"?).
  Enforce in the store, not just by hiding buttons.
- Permissions: enforce on the server/store (database rules), not only in the UI.
- **Invites: walk the invited person's whole path against the real
  server rules**, not just the owner's side. Owner invites → the other person
  signs up → they land inside the shop. A rule that lets only admins add
  members silently blocks the invited person from joining, and they end up on
  "create a shop". And **never say "sent" when nothing is sent**: if no email
  goes out, tell the owner exactly what the other person must do (install,
  "Create account" with that email, their own password). The button to make
  an account must not be called "Set up a new shop" when staff need it too.
- After any money/stock action, **check every place that shows it**: the record,
  the list row, the detail page, the PDF, the report, the dashboard, the export.

## 7. Lists, reports and dashboards

- **Hidden is off the lists, not off the books.** A report that totals what
  is owed (wallet credit, dues) must read hidden records too; only the
  pickers and lists leave them out.
- Captions must say exactly what the number counts ("Completed bills, paid or
  still owed" — not "settled bills" if unpaid ones are included).
- Counts next to amounts must count the same things.
- If a summary shows only the top N, add an "N others" line — no money missing.
- Plurals: "1 item / 2 items", never "item(s)".
- A draft is not "paid"; a cancelled item is not "due".
- Don't print the same value twice in one row (title and subtitle both the
  invoice number; status pill and status text both "Open").

- **Search looks everywhere, or says where it looked.** A search box above
  filter chips must not answer "No match" when the record sits under another
  chip (a finished job while "Open" is selected). Search every status, or
  show "1 match in Completed".

## 8. Text, languages and layout

- Every visible string goes through translation — including validation messages,
  hints, chips, built-in list values, and "N days". Data the user typed is shown
  as typed.
- Test every screen in the longest language you support and on a 360-px-wide
  phone: no overflow, no text cut to "Cond…", required * stays next to its label
  when the label wraps. "Every screen" means every step of a stepped form and
  every folded section opened, not only what shows first.
- Two answer buttons beside a question: measure them, and put them under the
  question when they leave it too little room, instead of shrinking the font.
- Long values (a 20-character name, a maximum-size amount) must not break rows.
- Buttons never share a line with something that can grow (a balance, a name)
  unless it can wrap.
- **Sheets, pop-ups and full-screen pickers stay inside the safe area** — never
  under the status bar, clock, notch or the phone's own buttons. A picker is as
  tall as its list (scrolling when long), has a handle or close button, and a
  search box once the list can grow past a screen.
- **Anything you can tap must look tappable.** A list to pick from is not a
  list of plain text lines (that reads like rules or a description). Each
  pickable row gets a card/border, an icon, and a visible action ("+ Add",
  a chevron, a button). Rows that can't be picked are greyed, have no action,
  and say why.
- **Pickers are built for a real shop's size, not the 5 test records.** Assume
  hundreds of items: a search box, plus a one-row filter by the obvious group
  (brand for phones, category for products), most common first, with "All".
- **Onboarding, tours and "what's new" appear only after login**, once the app
  knows who is using it — never over the login page, and never marked "seen"
  before the person could actually see it. While the app is still checking the
  session, show a loading screen, not the home page.
- **Guided tours / coach marks break silently.** A step whose target isn't on
  screen shows only text, with no highlight. Write ONE automated test that
  runs every tour step on the real screens and fails when a target is missing,
  off screen or zero-size. Tours must: run on demo data that has every state
  they talk about (low stock, ratings, overdue…), open the tab/page the target
  lives on, scroll up as well as down to find it, and close **everything** they
  opened (sheets AND pushed pages) when they end.
  The audit must also check the highlight is **not covered** (touch the
  middle: does it land on the target?) and is measured **after the page stops
  moving** (a row loading above it shifts it; the circle ends up beside it).
  A tour that closes a form must answer the form's "Discard?" question.
- **Every new feature or page updates the tour in the same change.** Keep a
  test listing every page that fails when one has no tour.

- **Icons with words; an icon alone only where the value names itself.**
  Icon only: a phone number (a phone icon, then the number), a name, a
  brand, a model, an IMEI. Icon AND words: every money row (an estimate and
  a charge are both rupee amounts), dates (came in or promised?), warranty,
  supplier, ID. One table per kind, the same on every page and in the
  matching form box; a long press on an icon says what it means. Put short
  icon-only facts two to a line; never split a long number (IMEI).
- **A chart is a chart:** a period's takings is a column chart with the
  picked day named above it, not 30 rows of bars and dashes; how people
  paid is one split bar with a named legend, colours checked for colour
  blindness. A coloured box with no child has no height: give it one.
- **A required field is refused when empty**, not just marked: the save
  goes to it with the message under it (a repair could be saved with the
  estimate left at nothing).

- **No emoji, and no symbol characters as icons** (→ ↗ ★ ✓ ☆). Android
  draws many of them as colour emoji (↗ became a blue emoji box on the
  owner's phone) even though they look like plain symbols in a browser or
  an editor. Icons are icon widgets. A test scans the app's text for them.

- **A button must look like a button, and its name must fit.** A line of
  text that happens to be tappable ("Add from stock", "Sold without a
  bill") is missed; a label cut to "Send to the b..." tells nobody
  anything. Equal actions are equal tiles (icon on top, a short name that
  fits); the main one is filled; a rare one is an outlined button.
- **Follow a cost through to the price.** When something adds to what an
  item cost (a repair on a phone bought to resell), ask for that cost
  there and then, and move the selling price with it (old price + the
  cost, so the profit stays), showing the new cost and the profit live.
  A toggle that just says "repaired" lets every repair eat the margin.

- **On a pay-as-you-go backend, cap cost in the server rules, not the
  app.** A changed copy of the app skips any check made in the app. For
  uploads: a size and type limit in the storage rules; a per-tenant monthly
  counter that the rules let go up by one only, to a limit only the owner
  can set; each file's number must be one the counter reached. And in
  Storage rules an upload over an existing file counts as a *create*: add
  `resource == null` or a number can be reused past the limit. Test the
  rules on the emulator, allowed and refused cases both.
- **Private documents (ID cards) are never public links.** Store them
  where only the tenant's signed-in people can read them.

- **Scrolling pages stay below the status bar too**, not only sheets. A page
  whose header scrolls away must still keep its content out from under the
  clock and icons.
- **A label never breaks inside a word** ("Declarati / on" on a tile, an
  email split as "name@gmail. / com"). Shorten the name, give it room, or cut
  it at the end with an ellipsis. Check tiles in a row of four on a narrow
  phone.
- **Permission prompts wait for the moment they are needed.** Not on first
  launch over the login page: ask for notifications after login when the
  first reminder is set, for the camera when the camera is opened, with one
  line saying why.

## 9. Accessibility

- Every icon-only button has a label/tooltip.
- Tap targets ≥ 48 px. Don't rely on colour alone (red = error must also have text).

- **Custom tiles need a name and a button role.** A tile built from a tap
  detector around an icon and text can be missing from the accessibility
  tree while the standard button beside it is there. Read each page once
  with the accessibility inspector or TalkBack: everything you can tap must
  be in the list.

## 10. Data and storage

- New fields must have a safe default for records written before they existed
  ("missing" ≠ "empty").
- Never trust the client: re-check limits and rules on the server/store.
- Keep secrets (keystores, API keys) out of public repositories.
- **A live window ("the last 90 days") must still hold everything owed.**
  Listen also for every record with a balance, of any age, and store that
  balance on the record so it can be asked for; give records written before
  the field existed their value while they are still in the window.
- **A stored state is read without case or spaces.** Records written by an
  older version or another app say "Sold", " sold " or the label itself.
  When anything unknown falls back to the default ("in stock"), compare
  trimmed and lower-cased first, or a sold item is back on sale and blocks
  its own serial number from being bought again. The same for every word
  that decides money: a payment method stored as "cash" must still count
  as Cash. A number stored as text ("2", " 30 ") is read as that number,
  not as the default: every reader of a count uses the same helper.
- **Change a data or translation file by adding the lines, never by
  loading and saving it whole.** A JSON (or YAML) load-and-save rewrites the
  file in the tool's own layout: hundreds of changed lines hide the one real
  change from review, and order, comments or escapes can be lost. Insert the
  new entry as text, then check that the diff shows only it.
- **A number handed out for storage goes to one upload at a time.** A
  number kept for reuse (from a failed upload) is taken by the next upload
  and is gone; it is kept again only when that upload failed outright, never
  after a time-out (which may still land). Holding it "until the upload
  finishes" hands it to a second upload started meanwhile, and the second
  file is written over the first.
- **A form that rebuilds a record copies every field another page writes.**
  The job's Edit form builds a fresh job from its boxes and copies the rest
  from the old one. A field added by another page (the hand-over's split
  parts) is lost on the next edit unless it is added to that copy list in
  the same commit. Search for every place the record is built whole.

## 11. Background work, widgets and notifications

- **Code that runs without the app open (home-screen widgets, background
  refresh, notification handlers, push handlers) starts with nothing
  loaded**: no initialised database/SDK, no signed-in session restored yet,
  no translations or date/number formats for other languages. Initialise
  each thing it uses, wait for the session, and test it in the shop's other
  languages — a date in Tamil that throws makes the refresh fail silently.
- **Anything shown outside the app (widget, lock-screen notification, share
  preview) is cleared on sign-out.** The last shop's takings must not stay on
  the phone for the next person.
- Never write practice/demo/tour data, half-loaded data, or "couldn't read"
  zeros to a widget or notification. Only real, fully loaded figures.
- A widget/notification must use **the same functions** as the screen it
  summarises, so the two never disagree.
- **Native files are code too, and unit tests don't compile them.** Android
  string resources need apostrophes escaped (`Today\'s`), XML must be valid,
  Kotlin/Swift must build. After adding any native file, run the real
  platform build (CI APK/IPA) before calling it done.

## 12. One fact, one answer

- If the same fact appears twice on a screen (a status badge, a progress
  track, a status picker), all of them must come from the same value and use
  the same words. "Working" on the track and "Parts awaiting" in the chips is
  two answers to one question.

- **One person, one name.** The same member must not be an email address on
  one card and a first name in the history of the same record.

---

## 13. Records of what happened, periods, and things that wait

1. **Nothing kept from a sign-up form outlives that sign-up.** A name typed while signing up belongs to that email only; forget it when the sign-up fails or someone signs out, or the next person signs in under it. If the name is missing, ask for it once, in the app.
2. **One record for one payment; two views of it always agree.** A salary advance and its expense are one fact: link them, change and remove them together, and lock the copy so it can only be changed from where it was made.
3. **A time that has not come is refused wherever something that happened is recorded:** punches, requests, approvals, by hand or not. Check it in the app (pickers hide future times) and in the server rules. A form sends exactly what it shows; never a time the person did not see.
4. **The same request, punch or approval twice is one.** Refuse a second "in" after an "in", the same time as a punch already there, and a second request while one waits. Do it in the one shared check every path calls.
5. **Closing a period says what it closes, asks first and can be undone.** Name the month and the amount on the button and in the question, and offer "Open again". A negative amount is never "paid": it is carried to the next period and says so.
6. **Every button answers; a heading follows the period shown; time before a person joined is not counted against them.** A button that does nothing for this person says why or goes where it can be done. A month heading names the month on screen, not this month. Days before someone joined are not "absent".
7. **A busy box ("Printing…") always ends:** success, failure, a timeout, or a Cancel the person can tap (and Back). Never an open-ended wait on a printer, a network call or Bluetooth.

8. **A record only some people may read lives in its own collection.** Firestore rules cannot hide single documents from a list query, so hiding "salary" lines from staff in the screen is not a lock. Put private records (pay, advances' expenses, who left) in a collection only an admin can read, and list it in the catch-all's read AND write exclusions.
9. **A thing the owner struck out stays visible, with why.** Never drop it from the list; show it crossed out, with the reason, and keep it out of every total.

10. **When you correct a count, follow it to every figure worked out from it** (pay, totals, warnings). "Absent" was fixed for days before someone joined, and the pay still came out of the old count.
11. **Time before a person joined, or after they left, is no time at all:** not absent, not worked, not paid. The first day is the joining day or the first punch if earlier; a month wholly outside it has no pay, no "Mark paid", no advance, and says why.
12. **"I could not find out" is not "there is none".** A failed or cache-only read never opens a set-up page or a delete. Three answers: has it / has none (said by the SERVER) / could not find out (say so, try again by itself).
13. **What a picker opens on passes the form's own check.** Round toward the allowed side, not the nearest. Test "Done" with nothing changed, every minute of the hour, and just after midnight.
14. **When a person leaves, what waits for them or from them says so** (a request, a task, a pay month), and says where its result will go.
15. **A message is written from the figures, not from the most common cause.** "The advances were more than the pay" was shown where there was no advance. Each kind of amount has its own line in a sum (an advance, an amount carried in).
16. **A closed record shows the values it was closed with** (the pay rate, the figures), never today's.
17. **A control that adds a choice stays in its place, and the new choice is in view.** "New" stays when the box is filled; the row scrolls to what was just added.
18. **What is on the printout is on the page.** Boxes of one kind behave the same (one capitalisation rule). A sheet used for a second case gets its own heading. A screen-reader name says what the button does, not the question of the dialog it opens.
19. **Adding to a list that other phones also add to is done on the record as it stands on the server, in a transaction, never on the copy a screen holds.** A seller payment appended to a stale copy overwrote the payment another phone had just recorded. Check the amount against the live figure too.
20. **A read that fails is said, never shown as an empty answer.** "No pay set yet", "nobody in" and "nothing waiting" after a failed read invite the owner to set a second rate over the real one. A dropped connection is not an error (the phone's copy keeps working); anything else is.
21. **Anything done "once per bill" is idempotent on the server.** The stock a bill takes off has an id made from the bill, so a second till or a retry finds it and moves nothing.
22. **Rules enforce what the app never does.** The app never deletes a bill, a customer, a product or a repair, so the rules let only an admin delete them. A staff member with the API could otherwise remove history.

## 14. When the same complaint comes back, fix the class, not the screen

- **Fix by rule, once, for every screen.** The owner said the same thing about
  buttons, addresses, money and lists on page after page. Each time, the fix
  was one shared widget or function plus a test that scans every screen: the
  guard fails when the next screen forgets. A fix that touches one screen is
  not done until you have searched for the others.
- **Anything chosen from a Settings list can be added where it is picked.**
  One shared row (`PickRow`, `ToggleRow`, `ChoiceRow` with `onAdd`) puts "+ New"
  first, so it is in view; a typed new value is checked against the list
  (`similarOptions`: plural/filler words, contains, spelling distance, numbers
  must match: "iPhone 11" is not "iPhone 12") and the owner is asked "use the
  one you have / add anyway / cancel". A guard test lists every `OptionKind`
  and fails when one has no way to add.
- **Every place that records a person asks for an address**, through the one
  function that files a person (`fileCustomer`), which never blanks an address
  that was already known. A guard fails when a form takes a phone number but no
  address.
- **A page that handles money lists it entry by entry.** One shared ledger
  (what, how, when, amount; the total; what is still to come). Money that went
  back is a minus. Owner-only costs and profit stay behind `canSeeMargins`.
  Printing is not a substitute for showing it on the page. A guard fails when
  a money page does not use the ledger.
- **A details page ends in one main button and More.** One shared bar
  (`StepBar`): the next step as one big button, everything else as plain rows
  in the More sheet. The old row-of-buttons widget was deleted so it cannot be
  used again, and a test counts the buttons on every details page in every
  state of the record (two at the foot, six on the page).
- **A chip row must build every chip.** A lazily built list does not build
  off-screen chips, so a test cannot find them and a screen reader cannot
  reach them: use a scroll view with a row for short lists of choices.
- **Tests that tap something moved into More** open More first (`tapMoreRow`);
  a snackbar floating over the bar hides a button at the foot: clear it first.

## 15. Waiting, uploads, looks and orders: say what is happening, look finished

- **Every wait says what it is doing.** A button that goes grey while it works
  tells the person nothing (location read for up to 20 s looked like a broken
  button). One shared `BusyButton` shows a spinner and a sentence ("Finding
  your location…", "Saving…"), stays looking enabled and ignores a second tap.
  A guard test fails when a screen disables a button on a busy flag by hand.
  A list or page that is loading shows a loading card, never an empty one: an
  empty state may only appear once the read has finished.
- **A progress bar must be true.** A 120 KB photo really goes from 0 to done in
  one step, so a smooth percentage would be invented. Show the real stages
  (shrinking, uploading, saving) as steps and fill a ring across them.
- **Look at the real screen, not only the tests.** Tests passed while the
  Home page was blank in the real build: a row set to stretch inside a column
  with no height throws in layout, and a release build draws nothing instead
  of an error. After any layout change, build the web preview, screenshot at
  360 and 412 wide, and read the screenshot. A widget that measures with a
  `LayoutBuilder` (`FitWordsText`) cannot sit inside `IntrinsicHeight`: give
  the row a fixed height.
- **Facts about a thing are laid out one way.** Icon, small label above, value
  below (`FactBlock` / `FactsCard`). Icon-only rows were misread (a person icon
  on a product's name) and mixed with label-left rows in the same card. A card
  of amounts keeps label left, figure right. A blank value is left out, never
  drawn as an empty row.
- **A code (IMEI, SKU) never wraps.** Split across two lines it reads as two
  numbers. Give it its own line and scale it down to fit (`FittedBox`).
  Test at 320 wide and 2x text.
- **Cards on a page are one gap apart, set by the page.** Cards that pad
  themselves touch or float depending on who wrote them. `DetailList` puts the
  same gap between every card and ignores hand-made spacers; no card pads
  itself.
- **The first few actions on a home screen are equal buttons**, same size, an
  icon badge, a label and an arrow. Mixed sizes read as decoration, not as
  something to press.
- **Stock starts somewhere.** A new product asks for its opening stock and
  records it as the first movement ("Opening stock"), never by writing the
  count. The supplier is a name with a phone number kept on the shop; low
  stock builds one message per supplier with the quantity to order.
  WhatsApp cannot send by itself: the link opens the chat with the message
  written and the person taps Send. Say that, do not promise "sent".
- **A new look keeps the old rules.** Moving photos into a big swipeable
  panel at the top of a page made every photo download as the page opened,
  against the app's rule that a photo waits for a tap (mobile data, storage
  quota). When a redesign shows the same data in a new place, find the rules
  the old place followed (loading, privacy, who may see costs) and carry them
  over; test them on the new widget.
- **Nothing is laid over a card's corner.** A close or fold-back arrow drawn
  on top of an open card covered the card's own button there (the lock's
  Show). Put the control in a line above or below the card, never over it.
- **In an editor, a frame is only its line.** A border added last sat on top
  of everything, so every tap inside it picked the border and the parts in it
  could not be touched. Test a tap by what is drawn there: the line picks the
  frame, its empty inside lets the parts below be reached.
- **Shrinking to fit is not enough for sentences.** A long fault squeezed onto
  one line prints too small to read. Let it wrap, let the owner say how many
  lines, and try it with the longest real text, not a two-word sample.
- **A new fixed message needs Tamil and Hindi in the same change**
  (`rule_messages.dart`); the guard test names the missing one.

## 16. Money in and out, flows with several doors, and what platforms hide

- **One list of money, every page reads it.** Reports had a how-paid split, a
  money-out card and a PDF, each adding up its own way, and they disagreed
  (the PDF's "after expenses" ignored phone purchases). Build one list of
  entries (`cash_book.dart`: what, how, which day, plus or minus) from every
  place a payment is recorded; derive the split, the totals and the exports
  from it, and guard with a test that in minus out is the net, the per-method
  rows add to the net, the per-day rows add to the net, and the old split
  equals the bill and repair entries.
- **A money field with no payment behind it is listed, never added.** A
  repair's raw-material and outside-labour cost has no date or method, so it
  cannot be money out without double counting an expense. Show it in its own
  "no payment record" block with the sentence saying why, so the field is
  visible and the totals stay true. Once part of such a cost does get
  payments of its own (paid to the outside person from the job), list only
  the part still without one: the rest is already in money out.
- **A job that ends without the work clears what it was going to charge.**
  "Returned unrepaired" (cancelled, not done) must set the charge to what was
  really kept (a fee) or to nothing; a price typed earlier, while the job was
  open, otherwise stays and is counted as revenue.
- **Say what is held and what is owed.** An advance on a repair in the shop,
  wallet credit, a finance company's share and what is owed to sellers and
  suppliers are positions, not flows. Each gets a row; none is added to money
  in or out.
- **A flow reachable from several places is one function.** A supplier
  purchase can start from Suppliers or from receiving stock: both call
  `PurchaseSheet` / `PurchaseDraft`, never a second copy of the fields.
- **Default "who" to the signed-in person**, changeable, on every form that
  records a person (technician, taken by).
- **A drafted value is applied in the order it was typed.** A discount typed
  and then a group picked must not wipe the typed one (bill discount vs
  family/friends/regular discount).
- **A new admin-only collection needs three rules edits.** Its own `match`
  block, and its name in every catch-all exclusion list; otherwise staff can
  read it through the catch-all. Add rules tests for admin read/write and
  staff refusal.
- **`context.watch` belongs in `build`.** Store the value (`canSeeMargins`)
  in a field there; read the field in async handlers, never watch inside
  them.
- **`Material` takes `shape` or `borderRadius`, not both.**
- **R8 strips what plugins read by reflection.** `flutter_local_notifications`
  schedules through Gson; without keep rules in `proguard-rules.pro` the
  release build silently drops alarms while debug works. Keep rules for the
  plugin package and Gson's `TypeToken`.
- **"Seen" sets: the first look must not swallow the first item.** A set
  filled before anything was announced hid the first notification. Test the
  first assignment, not only later ones.
- **Sign-in by a provider needs its console set up.** Google sign-in needs
  the provider enabled in Firebase, the app's SHA-1 and SHA-256 added, and a
  fresh `google-services.json`. Say plainly that it cannot be proven without
  a device.
- **A sheet with three or more actions stacks them.** Use rows (`InkWell`) for
  the extras, not more buttons; the button-budget test counts them.

## 17. Push from the server (Cloud Functions + FCM)

- **firebase-admin 13+ has no `admin.firestore()` / `admin.messaging()`.** Import
  `firebase-admin/app`, `/firestore`, `/messaging` and call `getFirestore()`,
  `getMessaging()`. Check the installed major version before copying old
  samples.
- **Triggers run at least once, so a push can arrive twice.** Claim a key per
  event (`create()` a log document; skip on ALREADY_EXISTS) before sending.
- **A server-only collection needs three things:** its own rule (`allow
  write: if false`), a place in every catch-all exclusion list, and a rules
  test that staff and other shops are refused. Without them the catch-all
  quietly lets members write it.
- **Local news and server push must not both speak.** The phone goes quiet only
  when the server has *proved* it works (it stamps a time after a successful
  send, the phone reads it), never because "push is installed". If the
  functions are not deployed, the phone keeps telling people itself.
- **The Android channel must exist on the phone before the server names it.**
  Create it at start-up; a missing channel makes some phones drop the push.
- **A trigger's region must match the database.** Say so in the guide and give
  one place to change it.
- **Delete dead tokens when FCM says so** (`registration-token-not-registered`,
  `invalid-registration-token`), and let a phone that changes hands re-register
  under the new person.
- **Check that phones are actually filed before blaming anything else.**
  Count the registrations the server reads (e.g. `pushTokens`). Zero means
  the server never had anyone to send to, whatever the code looks like. A
  sender that skips silently when it has nobody must still log why, or
  "nothing sent" looks the same as "sent".
- **Ask for the push ID directly; never wait only for an event.** An app that
  files its ID only when an "ID issued" event fires files nothing if the
  event came before it listened, or never comes (a mode not switched on).
  Ask for the current ID at sign-in, then follow changes. Use the ID kind
  that is proven to deliver on the target platform today, and check the
  library's open issues before moving to a newer one.
- **Never claim push works until a real phone received one.** The emulator and
  unit tests prove the logic, not delivery, battery limits or the console.
- **A guided tour card must be placed from its measured height.** A fixed
  "240 px" guess pushed Next off the bottom of the screen on a tall page.

## Done checklist — run this before saying a feature is finished

For **every input** you added:
- [ ] Empty, 0, negative, decimal where whole is expected, letters, 20 digits,
      pasted text with symbols — each refused with a message or handled on purpose.
- [ ] Fixed-length box (phone, IMEI, PIN, OTP): stops at its length and shows
      a `n/10` counter.
- [ ] Opens the right keyboard: number pad, decimal pad for money, dial pad, email.
- [ ] Same rule on every screen that has this kind of field (search the code).
- [ ] Also enforced at save/store, not only in the box.
- [ ] In a form with drafts: every control set to a non-default value (chips
      and toggles too) survives close and reopen.

For **every action** you added:
- [ ] What undoes it? Does the undo put back money, stock, wallet and status exactly?
- [ ] Is a reason asked where one matters later? Is there a confirm for destructive steps?
- [ ] After it: do the record, list, detail, PDF, report, dashboard and export all agree?
- [ ] Does it work when done twice, or from two devices at once?

For **every screen** you added:
- [ ] Loading, empty and error states all show something (never a blank page).
- [ ] Scrolled to the bottom: nothing slides under the status bar; no label
      breaks inside a word.
- [ ] No permission prompt before login or before the feature that needs it.
- [ ] Longest language + 360-px phone: no overflow or truncation.
- [ ] Every icon button has a label.
- [ ] Every sheet/picker opens below the status bar and fits its content.
- [ ] Pickable rows look tappable (card, icon, Add/chevron); disabled rows say why.
- [ ] Every picker works with 500 items: search + group filter (brand/category).
- [ ] Nothing (tour, offer, prompt) pops up before login or during loading.
- [ ] Tour audit test passes: every step's highlight found, on screen, not
      covered, measured after layout settles.
- [ ] New page or feature → a tour step for it, in every language.

For **anything that runs in the background or outside the app**:
- [ ] Initialises everything it uses; tested in every language the app has.
- [ ] Cleared on sign-out; never shows demo or half-loaded data.

For **every bug** you fixed:
- [ ] A test that fails without the fix.
- [ ] Searched for the same pattern elsewhere and fixed it there too.

---

## Real examples (from one app's test, so you know these are not hypothetical)

| What went wrong | Rule |
|---|---|
| ₹9,999 paid on a ₹750 bill added ₹9,999 to Cash | §1 change, not income |
| Wallet ₹10.10 + ₹20.20 showed ₹30.299999999999997 and couldn't be spent | §1 no floats |
| Same phone added twice to one bill and sold | §2 unique items |
| 5 + 5 cables sold from a shelf of 5; cancelling created 10 | §2 whole cart, exact undo |
| "Split" payment had no amounts; the cash never reached the drawer figure | §1 every way money comes in |
| Editing a deposit from 120 to 20 made 100 disappear from yesterday | §1 ledger |
| A charge of −₹50 was accepted and lowered revenue | §1 no minus |
| Quantity 0, −3, 1.5 silently became 1 | §2 refuse, don't fix silently |
| IMEI "35A12B34…" saved as a different number | §4 never strip silently |
| Buy-phone "Add new customer" created a duplicate the main form would refuse | §4 every create path |
| Cancelling a bill deleted its payments; wallet money never came back | §6 cancel/refund |
| A bottom sheet closed on a wrong entry and lost the typing | §5 sheets stay open |
| "1 item(s)", "₹2000" next to "₹2,000" | §7, §1 formatting |
| Hindi screen showed English chips and checklist | §8 translate everything |
| Phone box took 11+ digits and showed no count of digits typed | §4 fixed-length boxes |
| Money boxes opened a number pad with no "." key; login email had no @ keyboard | §4 right keyboard |
| Stock and product pickers drew their title under the phone's clock and filled the screen | §8 safe area |
| Stock/product picker rows looked like plain text, nothing said "tap me" | §8 looks tappable |
| Picking from stock meant scrolling everything — no brand or category filter | §8 built for real size |
| 10 of 89 tour steps showed text with no highlight: a page the tour opened stayed on top; button on another tab; empty demo data; search only scrolled down | §8 tours |
| "Make a repair" from an enquiry put yesterday's draft customer on the job (draft loaded after the prefill) | §5 drafts race |
| Every new Buy-phone form said "carried on from an unfinished purchase" | §5 blank ≠ unfinished |
| APK build failed: an unescaped apostrophe in an Android strings.xml | §11 native files |
| An expense could be dated tomorrow (picker stopped at today, the save rule didn't) | §3 enforce at save |
| Widget refresh crashed in Tamil/Hindi: date formats not loaded outside the app | §11 background starts empty |
| Home-screen widget kept the last shop's takings after sign-out | §11 clear on sign-out |
| Repair track said "Working" while the status said "Parts awaiting" | §12 one fact, one answer |
| "Add 1 customers" | §7 plurals |
| "Take the tour?" appeared before login and was then used up | §8 onboarding after login |
| A repair draft reopened with the advance back on "Cash" (it was UPI); 2,000 went into the cash figure | §5 drafts save choices |
| A scroll over the unlock-pattern pad drew a one-dot pattern, and it was saved | §5 drawing pads |
| Search said "No match" for a finished job because the "Open" chip was selected | §7 search looks everywhere |
| The home page scrolled up under the phone's clock | §8 below the status bar |
| A tile read "Declarati / on"; a technician's email was split as "...@gmail. / com" | §8 never break a word |
| Notification permission was asked over the login page on first launch | §8 permission prompts |
| Five action tiles on a detail page were missing from the accessibility tree | §9 custom tiles |
| The technician was an email address on the job and "Asen" in its history | §12 one person, one name |
| A draft kept every box but the advance's payment method: it came back as Cash | §5 drafts keep every field |
| Battery "150" saved: the parser dropped >100 to "none" before the check ran — check what was typed | §3 validate the typed text |
| Phone alarms never asked for permission: the ask ran while sign-in was still loading, and never again | §11 ask after login, re-ask when off |
| A late repair rang once and never again | §11 reminders repeat until done |
| "₹17000" in a warning next to "₹17,000" on the page | §7 formatting |
| Repair search looked only in the open tab | §8 search covers everything |
| Shop's own phone "sent to repair" was a status flag: no technician, no checklist, not in Repairs | §12 one workflow, not a flag |
| Bill cancel always refunded everything: a returned phone with a deduction could not be recorded | §6 partial refunds, kept money in reports |
| Money paid to phone sellers never reached Reports' money out / cash left | §6 every amount entered has a report home |
| A whole-collection listener re-reads every document after 30 minutes away (5,000 customers = 5,000 reads per open) | §10 delta sync from the phone's cache |
| A blocking message queued behind an earlier SnackBar and never showed in time | §8 hide the current SnackBar first |
| Camera text reading picked the first 15-digit number on the box (an EAN), not the IMEI | §8 prefer the labelled line; let the user tap |
| APK build failed twice on Maven Central "429 Too Many Requests" | §11 retry network steps in CI |
| Paste/voice put letters in a digits box; stripping them made a number nobody typed | §4 refuse the edit, don't rewrite it |
| A dot in a quantity box was dropped: 1.5 became 15 | §4 refuse and say "Whole numbers only" |
| A sideways-scrolling button row hid its last button ("Ret...") | §8 wrap buttons, never hide them |
| A Tamil word wider than its tile was broken mid-word | §8 shrink to the widest word, wrap between words |
| A bill X closed a filled bill with no question | §5 ask before throwing typing away |
| Wallet credit/spend by hand moved no money anywhere | §6 every hand money move names how and reaches Reports |
| A second list ("Repair types") was added for repairs when the issues list already existed, and a typed "What was done" box was left in Buy phone | §8 one list per kind of thing; no typing where a list exists — check EVERY sheet of that kind |
| Staff saw cost and profit in Edit forms although Settings hid them — the record pages were gated, the forms were not | §9 every place a cost shows, forms included, goes through canSeeMargins |
| The member document was written with no name: Firebase fires sign-in before updateDisplayName finishes, so people showed as their email | §11 never read a value another async call is still writing; keep what was typed |
| A role changed on one tap; the only admin could be offered "Make staff" | §5 confirm anything that changes what someone can see; show blocked choices greyed with the reason |
| The X asked "Throw away?" on an untouched Edit, and other forms' X never asked | §5 one shared rule (DiscardGuard): ask only when the form differs from how it opened |
| An error stayed red after the box was fixed or a chip was picked | §3 every way of setting a value (typing, chip, picker) clears its error |
| A typed discount was wiped by picking a discount group | §6 keep what the person typed apart from what a rule adds |
| Text measured in the bare style, drawn in the theme font: "Declaratio/n" | §8 measure with DefaultTextStyle merged |
| "9:17" and "PM" on two lines; a long value squeezed into a narrow column | §7 no-break space before AM/PM; a long value goes under its label |
| Refunds counted as "payments" in Reports | §6 count money in and money out separately |
| Dates written three ways across the app | §7 one date style (dd/mm/yyyy) — formatDay, nothing else |
| A person made staff kept the admin pages until signing out, and saved an admin-only setting | §9 watch the member record live; refuse admin-only fields in the rules, not only in the menu |
| The last person could delete their account and leave a shop nobody can open | §5 say what leaving does to the shop; hand ownership on when the owner goes |
| Tasks stayed with a removed person, unmarked | §12 when someone leaves, everything given to them says so |
| A row's trailing widget wider than the row: the whole ListTile failed to lay out in Tamil | §8 cap trailing width; run test/ui/overflow_sweep_test.dart |
| A name typed at sign-up was given to a different email that signed in next | §13.1 a sign-up's values belong to that sign-up only |
| A salary advance and its expense disagreed after one was edited | §13.2 one payment, one linked record; the copy is locked |
| A punch request for tonight was accepted at noon | §13.3 refuse a future time in the picker, the store and the rules |
| Two "in" punches a minute apart, and the same request sent twice | §13.4 one shared check refuses duplicates on every path |
| "Mark paid" on a month that owed the shop money recorded a negative salary as paid | §13.5 name what closes, ask, allow reopening; carry a negative amount |
| The owner's "Forgot to punch" did nothing; a past month was headed "This month"; days before joining showed absent | §13.6 every button answers; the heading follows the period |
| "Printing…" stayed for ever when the Bluetooth printer was off | §13.7 every busy box has a timeout and a Cancel |
| Staff could read "Salary: Ravi" lines in Expenses; hiding them in the screen would not have stopped a direct query | §13.8 private records get their own admin-only collection |
| A struck-out punch vanished, so nobody could tell why a day changed | §13.9 show it crossed out with the reason, never counted |
| A person who left could not be opened, so a last salary could not be settled | §13.8 keep who left in an admin-only record |
| A month before the person joined offered full pay and "Mark paid" | §13.10, §13.11 follow the correction to every figure; time outside the stay is no time |
| An error while signing in opened "Set up your shop" for a shop owner | §13.12 three answers: has / none (server says) / could not find out |
| The time picker opened on 1:35 at 1:33 and refused its own value | §13.13 round toward the allowed side; test Done with nothing changed |
| A request from somebody who had left sat in "Waiting for you" with no explanation | §13.14 say they left and where the punch goes |
| "The advances were more than the pay" where there was no advance; "1 days"; a closed month under a new rate | §13.15, §13.16 write from the figures; a closed record keeps its values |
| "New" vanished once the box was filled; a picked category was out of sight; a product name started in small letters | §13.17, §13.18 one rule for boxes of one kind; the new choice in view |
| A seller payment saved from a stale screen overwrote another phone's payment | §13.19 add to the live record in a transaction |
| Failed pay or attendance reads showed "No pay set yet" / "Nothing waiting" | §13.20 a failed read is said, with Try again |
| Two tills completing one bill could take its stock off twice | §13.21 once per bill is enforced where the data is |
| A product scanned twice onto one bill came off the shelf once: the second line's move looked like a retry of the first | §2 add the lines of one item up, move it once |
| A phone on a bill with ₹309 off the whole bill was recorded as sold at its full line price, so its profit counted the discount | §1 share a whole-bill discount over the lines |
| A repair charged ₹1,500 and then returned unrepaired still counted ₹1,500 as service revenue | §16 a job ended without the work keeps only what was really charged |
| Reports' "Customers owe you" counted unpaid bills only, Home counted bills and repair balances, so the two disagreed | §1 one function for what customers owe, every page |
| Outside labour paid from the job (in Money out) was still listed in full as "no payment record", inviting it to be added again as an expense | §16 list only the part with no payment |
| Editing a product's price wrote back the phone's copy of its stock count, so units sold meanwhile on another phone came back on the shelf | §1 an edit never writes a running balance |
| Saving a customer's new address wrote back the phone's copy of their wallet balance, undoing points or wallet spending from another phone | §1 an edit never writes a running balance |
| A bill paid ₹3,000 cash + ₹2,000 UPI, then ₹5,000 cash later, refunded "the same ways" showed ₹6,000 cash and ₹4,000 UPI going back | §1 split a refund over every payment |
| Cancelling a bill with a refund bigger than was paid was refused, but the phone had already gone back on the shelf: sold on the bill and for sale at once | §6 check before anything moves |
| A part taken from stock for a repair came off the shelf, then saving it on the job failed (or the page closed): one battery short, on no job | §6 undo the first write when the second fails |
| "What sold" in Reports showed a ₹10,000 phone on a bill with ₹1,050 off the whole bill as ₹10,000 earned; the rows added up to more than the bills | §1 a whole-bill discount comes off every line's share |
| A customer hidden with ₹500 on their wallet dropped out of "Wallet credit owed to customers", though they could still spend it | §7 hidden is off the lists, not off the books |
| The final bill for a phone returned unrepaired, advance refunded, printed the ₹1,500 estimate as "Service charge" and "FULLY PAID", and "Service completed successfully" | §12 the bill reads the charge Reports counts |
| A repair handed back with ₹500 still owed dropped out of Home's dues and "Customers owe you" 90 days after it was last touched, because the live list kept open jobs and recent ones only | §10 a live window must keep everything still owed |
| The shop's own phone repaired as a job: the ₹1,400 display from stock and the outside labour on the job never reached the phone's cost, because "Repair done" asked for the cost in an empty box | §1 what a job used goes on the thing it was used on |
| Any staff member could delete bills, customers and repairs through the database | §13.22 rules enforce what the app never does |
| The same complaint ("too many buttons", "no address", "no add option", "money only on the print") came back on page after page | §14 fix the class with one shared widget and a guard that scans every screen |
| A new brand or issue could be added twice as "battery drain" and "battery draining" | §14 check a typed new value against the list and ask |
| A details page had a row of six buttons | §14 one main button and More; count the buttons in a test |
| Every button went grey while working and said nothing; a photo jumped from 0 to done | §15 one BusyButton with a spinner and a sentence; show the real stages |
| Home was blank in the real build while every test passed | §15 screenshot the web build at 360 and 412 after a layout change |
| An IMEI ran into its label; icon-only rows showed a person icon on a product name; cards touched | §15 one fact layout, codes never wrap, one gap set by the page |
| Reports disagreed with themselves: the PDF's "after expenses" left out phone purchases | §16 one list of money entries; every figure and export reads it, with a test that they add up |
| A repair's raw-material cost had no payment record, so it could not honestly be money out | §16 list it apart with the reason; never add it to money out |
| Release build dropped repair alarms while debug worked | §16 R8 keep rules for flutter_local_notifications and Gson |
| A new admin-only collection was readable by staff through the catch-all rule | §16 add it to every catch-all exclusion list and test staff refusal |
| Every event could be announced twice (phone and server) or not at all | §17 the phone goes quiet only when the server has proved it sends |
| No phone in any shop was ever filed for push: the app waited for an Installation ID event that never fired (FID mode was off; on Android, sends to an FID came back "not registered" anyway). ~1,900 server runs, 0 sent, no error | §17 ask for the token directly; count the filed phones first |
| A stock phone back from its repair job asked "what was done" again, with nothing picked, though the job held its faults | §6 start the closing form from the linked record |
| Buying a repair customer's phone: with one shared draft, another seller's signature and ID would have come with it | §5 a form opened for a different person keeps its own draft |
| A tour step could not be finished: its Next button was below the screen | §17 place overlays by measured height, test that the button is on screen |
| A redesigned page downloaded every photo on opening, though photos wait for a tap everywhere else | §15 a new look keeps the old rules |
| A fold-back arrow drawn over an open card covered the card's Show button | §15 nothing laid over a card's corner |
| A repair taken in at 23:59 could not be saved: "came in on a day still to come" was checked against 23:59:00 | §3 the day ends at the start of tomorrow |
| A phone stored as "Sold" (capital S, from an older app) read as in stock: for sale again, and its IMEI refused when the shop bought it back | §10 read a stored state without case or spaces |
| A bill paid "bajaj finance" (lower case) was not seen as finance, so the customer showed as owing the whole balance; "cash" fell outside the Cash figure | §10 read a stored state without case or spaces (methods too) |
| A part used twice, stored as the text "2", read as used once, and a "30"-day warranty as none | §10 read a number stored as text as that number |
| A month was called over from 23:59 on its last day, so the "month not over" warning was missing for that minute | §3 end a range at the next midnight |
| A date stored as UTC text ("…Z") was read as UTC, so a sale at 2 a.m. local time counted on the day before | §3 turn dates read from text to local time |
| Three form steps after the first ran past the edge in Tamil/Hindi on a 360-wide phone ("Works / Not working" beside a check, "Owner only", "Tap to sign"); the sweep saw only first steps | §8 sweep every step and every opened section |
| Adding one word to a translation file through a JSON load-and-save rewrote about 430 lines of it (caught in the diff, undone) | §10 add lines, never load-and-save the whole file |
| A border drawn round a sticker's parts took every tap, so nothing inside it could be edited | §15 a frame is only its line |
| A repair's problem printed on one line however tall its box, shrunk until nobody could read it | §15 let sentences wrap |
| A full job card (long notes, many checks, long terms) printed without the customer's signature: what ran past the page was dropped with no error | §15 render the fullest real document and look at its foot; shrink the body, never lose the signature |
| One shared draft for every new repair: starting a second one brought back the first, so only one could wait, and its dates, visit and enquiry were forgotten | §5 one draft per form started, listed where the records are; keep the links and dates with it |
| The laptop's answer reached the Buy form and filled nothing: a getter that watches a list was used outside a build, and provider refuses that (caught by a test) | §5 in a listener or a tap, read the list; watch it only in a build |
| A dead phone could not be bought at all: model and IMEI were always asked for | §5 ask first what the phone can still tell you, then only for that |
| White pages showed no clock or Wi-Fi after Home: a page without an app bar kept Home's white icons | §15 one default for the whole app, and only dark pages say otherwise |
| A dead phone's draft said only the money was missing, though its two photos were too | §5 a list of what is missing follows the same rule as Save |
| A repair form's "Save & print" never printed; it only changed the message to "queued to print" | §6 a button named for two things does both |
| Finishing the last draft would have closed the new "what next" sheet instead of the drafts page: the page popped whatever was on top | §6 close your own page, not the top one |
| A hand-over without internet wrote the price and costs, then failed on the full payment | §6 refuse what needs internet before writing anything |
| Two photos sent at the same time were stored under one number, so a phone's front photo became the seller's ID card | §10 a number handed out for storage goes to one upload at a time |
| A ₹25,000 repair was typed on a ₹25,000 phone and Reports showed a ₹20,000 loss on a ₹5,000 sale | §1 a cost as big as the thing itself is asked about |
| Typing "Asen" in the Buy form's seller box: the match showed and the keyboard hid the rest, Add too; and Add was not offered at all for a name already in the book | §5 a box with a list goes up above the keyboard, Add first; a name is not a person |
| The Add customer form took the keyboard's height twice (padding and its Scaffold), leaving a sliver to type in | §5 make room for the keyboard once |
| A phone bought "turns on, shows nothing" went to Send to repair with "Display broken" not picked, and Repair done before resale started blank, so the same fault was picked two or three times | §6 never ask again what a linked record already knows (every step of one phone) |
| Long sideways rows of choices (accessories, suppliers, outside people, categories, a new fault on a job) had no search: the one wanted was hard to find by scrolling | §6 the find box lives in the shared row (PickRow, ToggleRow, ChoiceRow), shown once a row is longer than 8, so every screen has it |
| A repair promised for earlier today and now past was listed on Home twice, under Late and under Due today | §5 a record goes in one alert list; the more urgent one wins |
| A repair form left open past the minute asked "Leave this form?" though nothing was changed: the check compared a time the form itself stamps with "now" | §5 compare only what the person typed or picked, never a time the form fills in |
| A form's Save bar kept room for the phone's own bottom buttons while the keyboard covered them: Save floated over an empty gap and one box showed to type in | §5 make room for the keyboard once: a bar on the keyboard uses `BarSafeArea`, never a plain `SafeArea` |
| A box moved up for the keyboard went to 8 points from the top and its name above it was cut off | §5 when moving a box into view, move its name with it (`kRoomAboveBox`) |
| Buy phone stayed scrolled up after a seller was picked: the search box moved the form up for typing and never back, so the picked card was cut off at the top | §5 what moves the form for typing moves it back once the typing is done (a pick or an Add) |
| A new field on the hand-over (the two parts of a split payment) would have been dropped by the job's Edit form, which rebuilds the job and copies only the fields it knew about | §10 a form that rebuilds a record copies every field another page writes; add the new one there in the same commit |
