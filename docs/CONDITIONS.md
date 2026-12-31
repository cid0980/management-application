# The owner's conditions

Last updated: 28 December 2026.

These are the conditions the owner gave for working on Shop Manager. Anyone who
works on this app, a person or an AI, must read this first and follow it.

**When the owner gives a new condition,** add it here the same day. If a new
condition changes an old one, change the old one too.

## 1. How to talk to the owner

- Use short, simple English. Anyone should understand it.
- Say clearly what was done, what was not done, and what was not tested.
- Say so when something was not tried on a real phone.

## 2. Never break what works

- **Changing how a page looks never changes how it works.** Every button, save,
  check, sum and page link stays the same.
- **Never hide or remove a button** while designing.
- Before changing a page, write down its buttons and what they do. Compare with
  the new page after.
- If a look change needs a change in how something works, stop and ask first.
  Put it in its own commit.

## 3. When you find a bug

- **While doing any work, if you find a bug, write it in
  [RUNTIME_BUGS.md](RUNTIME_BUGS.md) at once.** Do this even if the bug is small,
  old, or not part of the work you are doing.
- Tell the owner about it in your reply.
- Ask before fixing a bug that the owner did not ask you to fix.
- When it is fixed, change it to Fixed in that file. Do not delete it.
- Every fixed bug gets a test that would have caught it.
- If the bug teaches a lesson any app can use, add it to
  [AVOID_THESE_BUGS.md](ai/AVOID_THESE_BUGS.md) too.

## 4. Design

- **New design:** draw 2 or 3 options, and the owner picks one. Never choose
  alone.
- **Small corrections** the owner describes: just do them.
- The look is **green and white** on every page.
- Keep the app simple. Ask before adding anything the owner did not ask for.
- No emoji anywhere. Use real icons.
- Icons go with words, so people know what they mean.
- Buttons must look like buttons, and their words must fit.
- **Buttons sit in the same places on every page** (22 December): main
  button full width at the end; a second one full width under it or under
  the list it acts on; a box's own small act as a small green button at the
  box's right end, just under it, with clear space before the next box. No
  half-width pills floating on their own. Use
  `lib/ui/widgets/page_buttons.dart` (`WideButton`, `BoxAction`, `UnderBox`).
- **The app talks in short, friendly sentences** (22 December), built only
  from the shop's own numbers by fixed rules, never AI: "3 repairs are ready
  to hand over", "Puagl came in 12 min late today, so 5 rupees is cut".
  Buttons say what they do in a short verb.
- Forms, lists and questions open from the bottom of the screen, not in the
  middle. They slide in.
- **A form stays open while you finish something elsewhere** (24 December):
  making a repair ready from a new sale opens the repair over the sale, and
  the sale keeps everything that was filled in.
- Choices sit in one row that slides sideways. No drop-down lists.
- **Less green** (owner, 29 December): "I don't like the green. Because the
  app feels everywhere is green, green, green." What is picked, and the box
  you type in, is black. Green stays for the main button, the profit and small
  ticks. Buy phone, Repair and Sales have it (`GreenWhiteForm(calm: true)`);
  Enquiry and Customer follow one by one.
- **Extra boxes open as a small form on top of the form** (owner, 29
  December): "every subforms". Never more boxes growing down the page. The
  word tapped is the title, with Cancel and Done; Cancel changes nothing, and
  the × asks first when something was typed. The line left on the page says
  what is in it, with Edit. Buy phone, Repair and Sales have it, and the
  customer box of every form. Left: the ID card details on the Customer form.
- **What was left with the phone** is one line that opens a small form (owner,
  29 December). In it the choices are one row that slides sideways: all of them
  at once looked messy.
- **What the forms share looks the same in all of them** (owner, 29 December):
  "The details we are exactly used in the three forms." Buy phone, Repair and
  Sales draw these with one shared piece each: how it was paid (`PayTiles`,
  "Paid by" over it), Split (`SplitForm`), the picked person (`PersonCard`),
  the heading of a part (`StepTitle`), the lock choices, and the box typed in
  going to the top (`TypingToTop`). Change the shared piece, never one form.
- **"How is it locked?" has only three: PIN, Pattern, Password**, in Repair and
  Buy phone
  (owner, 29 December). No None, Other, Fingerprint, Face Unlock or New. The
  picked one tapped again comes off; nothing picked is no lock. (A dead phone
  also has "Can't check now"; the fingerprint and face checks of a phone stay.)
  The Lock types list is gone from Settings too.
- **A phone number and an IMEI count as they are typed** (owner, 29 December):
  0/10 and 0/15 beside the box's name, on every form (`typed_count.dart`).
- **One job, one form** (owner, 29 December): a supplier, an outside person or a
  customer is added in the same form wherever it is done. Two forms for one job
  are joined, after asking the owner. A new supplier needs only a name and a
  mobile number; the note is on Edit.
- **No explaining note on any page** (owner, 29 December), short or long, or one
  that shows up after a tap. It goes behind the small ⓘ. Errors, warnings and
  the shop's own numbers stay. The word "optional" is not written either: a box
  that is needed has a red star.
- **The bars at the top of a form are plain lines** (owner, 29 December), with no
  tick on them.
- **Buy phone, Money** (owner, 29 December): the profit is a ring, with no minus
  signs, under the prices and only once an amount is in (30 December); Add a
  repair and Add a cost are two big buttons at the top. The date and
  the supplier are two squares, and "Send to repair" is a card of its own.
  Turned on, it asks its questions right there, never after Save (owner, 30
  December).
- **The seller's address on the form is one line**, cut with dots (owner, 29
  December). An ID number is shown in full, because it is checked by eye.
- **How it was paid is square tiles, not round buttons**, with nothing picked
  at the start (owner, 29 December), or the shop's usual way to pay when the
  owner set one in Settings (owner: "Build it", 29 December). How much was
  paid now is one box under the price, with "All" inside it, not a choice of
  all or part.
- **Checks the checkup does by itself sit apart from the ones done by hand**
  (owner, 29 December).
- **Exchange on a sale** (owner, 29 December): after a mobile is on the bill, a
  button with its own icon opens the Buy phone form with the customer's name and
  number in it. The price paid for that phone comes off the mobile being sold.
  The button sits beside Add discount, in the items card, never out of sight
  under the add buttons (30 December).
- Do not put a box inside a box when it is not needed.
- Keep clear space between boxes, and between a box and its icons.
- Too much in one column is hard to read. Show only what is needed.
- **The app talks like an assistant, but it is pure sums** (22 December):
  "I want this app to feel like this app is talking to us like it's a ai
  assistant but it's just should be pure calculations and properly
  builded." Messages are friendly sentences built from the shop's own
  records by fixed rules, with no AI. Names in them can be tapped.
- **A remembered price is only a start.** A usual price (like what an outside
  person charges for a display change) fills the box, but it can always be
  changed on the job and on the person's card (owner, 22 December 2026).
- **Swipe a row:** right to call, left for WhatsApp. Every list with a phone
  number slides this way (owner, 22 December 2026). On Mobiles it is the
  seller while the phone is here, the buyer once it is sold. On Sales, right
  prints the bill and left sends it (finished bills only). Use `SwipeCard` or
  `SwipeToContact`. Filters sit in one white rounded box.
- **Tapping:** a soft green wave in round corners, never a grey square
  (`GreenWave`, set once in the theme). The bottom bar has no colour: the icon
  presses in and springs back.
- **Lists:** the newest is on top, also in the lists you pick a phone or a
  product from (`phonesNewestFirst`, `productsNewestFirst`) (people who owe or are owed: the most money
  on top; follow-ups due: the soonest on top). A list comes back where it was
  left, with its search and its filter. The search box stays put on top.
- **Opening a page** slides it in from the side, More too.
- **Due Payments:** the total sits in a black box, its note behind the ?.
  The person's part of a card (not the bills) slides right to call and left for one WhatsApp reminder that covers
  all the person's bills and repairs.
- **Reports** (look A, owner, 2026-12-30): one bar for the dates, all in
  sight, then tabs: Summary, Sales, Mobiles, Repairs, Products, Expenses,
  Money, Owed. Each tab is about one screen, starts with its black box and
  works out only its own figures. The talking card is the last on Summary.
  A figure on two tabs is always the same figure.
- **Charts on Reports** (look B, owner, 2026-12-22): a line for takings, steps for profit,
  money in above the line and out below it, a ring for how it was paid. Money
  in is green, money out is black. Every chart keeps its amounts in words.
  Days still to come are left empty, not drawn as zero.
- **Rating, part by part** (owner, 2026-12-22): the person who helped, the
  repair or what was bought, time and price, then everything together. Only
  the last one is needed; the rest can be skipped. It is sent once, at the
  end. 4 or 5 stars offer the good answers, 1 to 3 the others; changing the
  stars from one to the other drops what was tapped.
- **Who a rating counts for:** the repair's stars go to the technician (or the
  outside person), the "who helped" stars on a bill to the salesperson.
  Without that part, the rating for everything counts. On a repair the "who
  helped" stars count for no one person: a repair does not say who took it in.
- **Low ratings are never hidden**, and the customer never sees a staff name.
- **Which bills can be rated:** finished ones, not cancelled and not still
  waiting on the phone. The usual ready answers are in three places that must
  match: `rating_parts.dart`, `hosting/rate-core.js`, `firestore.rules`.
- **Page help:** nothing opens by itself. A page under More has one short
  line under its name and one question mark; that opens what the page is for
  and "Start the tour". Other pages: the question mark starts the tour at
  once (`page_intro.dart`; owner's pick B, 2026-12-22). A new page under More
  gets its line there, in all three languages.
- **Pages under More** (Expenses, Suppliers, Outside labour, Owed to sellers,
  Products, Labels, Customers, Enquiries, Tasks, Ratings): the search box on
  top, then the page's number in a black box, then white cards with a thin
  line (`total_box.dart`; owner, 2026-12-22). A search never changes the
  number in the black box, except on Products, where it counts what is listed.
- **What slides on them:** Outside labour (call, WhatsApp) and Owed to sellers
  (call), only the person's part; a label, right to print it again and left to
  open its record; customers and enquiries as before. The small grey bar shows
  only on a card that can slide.
- **Products:** what the stock cost is only for those who may see margins.
- **Tasks:** one row of filters. Whose tasks is the button in the search box;
  it opens the names from the bottom.
- **More:** the search box finds pages and settings. The My day card is on
  top; its name opens My profile.
- **Reward wallet** (owner, 2026-12-22): one wallet per person, for repairs
  and for bills. Paying it needs internet, and the payment and its expense are
  saved together or not at all. Every page takes its sums from
  `reward_wallets.dart`. A repair done only by outside labour earns nobody
  anything. Staff see their own under More, My wallet, with no customer name.
- **Bottom bar** (owner, 2026-12-24: "replace that settings buttons with the
  more options"): Home, Mobiles, Repairs, Sales and More, for the owner and
  staff. Settings is used only when needed, so it is the first row in More.
  The picture on Home opens the person's profile, not More.
- **Signing page:** Cancel and the name on top, white paper, undo and Done
  at the bottom for the thumb (owner, 29 December: "All as you suggest"; it
  was all on top from 22 December). No pens, colours or eraser.
- **Suppliers** (owner, 29 December: "All as you suggest"): the + starts a
  New purchase, the daily job; Add supplier is a button at the end of the (changed 30 Dec: both are buttons side by side at the top, no + there)
  list (from 22 December it was the other way round).
- **One hand** (24 December): every page must work with one thumb. The main
  buttons sit in the bottom half, nothing needs two hands, and small things
  to tap are at least 34 high. A sheet's one or two buttons stay at its
  bottom while the boxes scroll (`InputSheet`).
- **Who can do what** (28 December): the owner controls every permission,
  per role, on one page (More > Staff > Who can do what). A new owner-only
  or staff-only check is a switch in `permissions.dart` (`auth.can(Perm.x)`
  or `canDo(context, Perm.x)`), never `isAdmin`, and its rule in
  `firestore.rules` uses `can(shopId, 'x')`. The owner is never switched.
- **New screens look like the old ones** (28 December, for every task): the
  same cards, switches, colours, spacing and fonts as the screens there now.
- **The ⓘ help icon:** in Buy phone it is small, at the right end of the name
  line, outside the box. In other forms it stays inside the box until the owner
  says to change it.

- **Never rename a word the app already shows** (owner, 25 December): Due
  Payments, Expenses, Suppliers, Outside labour, Reports, Attendance, Import
  contacts and every other label stay as they are. "Don't change these words.
  It can be understandable by anyone." Simple words are only for new labels.
- **New screens look like the old ones** (owner, 28 December): "Keep the ui
  similar to the ui next things we build so it don't break the ui." Anything
  new uses the same cards, switches, chips, colours, spacing and fonts as the
  screens that are there now.
- **Show a new button or screen first** (owner, 25 December): the UI was
  built by the owner's friend, so a new button or screen is drawn as a before
  and after and shown before it is built. Moving, merging or removing is
  better than adding.

## 5. Forms

- Step 1 of Buy phone and of the repair form asks how the phone is first, then
  whose it is.
- **One repair photo is a must** (owner, 29 December; from 28 December none
  was): any one, front, back or other, on every new repair, with a red star.
  More are up to the person. An older repair without a photo still opens and
  saves; one that has photos keeps at least one.
- A box for a name or a number starts on letters, because the name is typed
  first (owner, 23 December; it was the number pad). ABC / 123 in it switches.
- New sale: the customer is not a must. The box says "Leave empty for walk-in";
  there is no Walk-in button. A name typed but not picked is still asked about.
  A bill with a phone or an IMEI, with money owed, from a wallet or on finance
  still needs a customer.
- New sale, Paid by: Cash, UPI, Card, Split, Finance in one short row. Finance
  opens one box with the company: type to search, or the arrow for the whole
  list (owner, 23 December).
- There is no "Nobody" to pick on any page. A new record starts with the person
  signed in. An old one with nobody on it stays so until somebody is picked
  (owner, 23 December).
- What a form has to say that does not stop a save is one plain line: no grey
  box, no dot, no "Worth a look" (owner, 23 December; `PlainNotes`).
- Do not ask again for details the customer already has.
- After "Change", the box is ready to type in.
- The box being typed in moves to the top, so the keyboard does not cover it.
  This is only in Buy phone now. The owner will say when to add it to others.
- In a search list, "Add new" comes first, and the matching letters are marked.
- Two customers can have the same name. Only the **phone number** shows that
  they are the same person.
- Ask only one question when leaving a form.
- A needed box that is empty stops the save, and the app goes to that box.
- Show errors in plain words, never in code words.
- Password boxes have a show / hide button.
- Show time as 12-hour, like 5:30 PM.
- **The box being typed in looks bigger than the others, in every form**
  (owner, 30 December: "for all fields in forms"). Put `BigBox` round every
  new text box; money boxes use `MoneyBoxController` and
  `commaMoneyInput()`. A small form whose first thing is a text box opens with the
  keyboard up; `InputSheet` does it by itself.
- **Nothing about money is picked or typed for them** (owner, 24 December):
  a pay or collect box starts empty with an "All ₹X" button, the way it was
  paid is tapped, a cost is typed or "No cost" tapped, and anything that
  could be skipped (an ID, a lock code, an IMEI, a loan number) is typed or
  ticked as not given. A main button never saves money boxes nobody saw.
  The bill no longer starts on the last bill's way of paying (this replaces
  the 14 December rule). Who is on a new job still starts as the person
  signed in (23 December), shown open on the form.
  Since 29 December the way of paying starts on the shop's "Usual way to
  pay" from Settings when the owner set one (owner: "Build it", 29 Dec
  2026): Cash, UPI, or Card with the debit or credit card where the card is
  asked. "Pick each time" keeps nothing picked. The amounts still start
  empty, a record being edited keeps its own way, and Split and Finance are
  never picked for them.
  Since 30 December no page falls back to Cash when none is set: Expenses,
  stock received and money going back start empty too (owner).

- Repairs are paid on the bill (owner, 24 December). The hand-over page keeps
  the tick list: every check is ticked before the bill opens. The price,
  discount, wallet and payment are set on the bill, which can hold phones and
  products too. The advance shows as already paid. Repairs handed back
  before keep their own money.
- **Selling under cost, for staff** (owner, 29 December: "All as you
  suggest", flow review 23): anyone may give any discount, as before. When a
  line, or the whole bill after its discount, is under what the shop paid,
  someone who may not see cost reads "This price is too low. Ask the owner."
  with no amount and no cost; someone who may see cost keeps "₹X below
  cost". It is a warning only and never stops the sale. No discount limit.
- **Repair money earns wallet points** (owner, 29 December: "Yes, earn
  points", flow review 39): a repair's advance (new repair form, Take
  advance), what is paid at hand-over and a balance paid later earn by the
  bill's points rule. Money given back on the job (an advance brought down,
  change, a refund on a phone returned unrepaired) takes its points back,
  as a cancelled bill does: only while they are still on the wallet, and
  that waits for internet. A bill leaves the advance out of its own points,
  so it counts once. The shop's own phone and a job with no customer earn
  nothing. Money taken before 29 December earns nothing.
- Hand-over costs are their own step after the checks, for everyone, staff
  included (never the profit). Make the bill waits until raw material and
  outside labour are both filled; "No cost" sets 0 on purpose, and a second
  tap takes it back (box empty again). The owner can change costs later
  from the repair page (owner, 24 December).

- **When a phone a customer asked for comes in, the assistant offers WhatsApp
  beside Call**, with the message already written (owner, 30 December).
- **A phone came in that somebody asked for** (24 December): match on brand
  and series, never brand alone. About ₹2,000 either side of the budget; no
  budget, the last price that model sold at; never sold, only "maybe". Inside
  the window "call now", outside it "maybe". The same model is always "call
  now". Owner and staff both hear. A closed enquiry gets nothing, and nobody
  is told twice about the same enquiry and phone.

- **Next checks its own step** (25 December): a form in steps does not move
  on while a needed box on the step on screen is empty. It stays, goes to the
  first box missing and says what it needs, with the same rules and words as
  Save. Back is never stopped.
- **Glass from the old app** (30 December): its phone models were typed with no
  commas, so each list is stored as one model, as it was typed. The app never
  cuts a stored model at a space.

## 6. Languages

- Every new word on the screen goes in **English, Tamil and Hindi**.
- Add new lines to the language files by hand. Never rewrite the whole file
  with a script.

## 7. Building and testing

- Do not build the app for every small correction. Use the live preview, or the
  **Shop TEST** app on the phone, which show a change in seconds.
- Never build the real APK on a computer. GitHub builds it when work is pushed
  to `main`.
- **GitHub does the testing** (owner, 29 December): "Your job is only doing the
  coding change and push it to Git. Git will handle the testing." No test
  runs, emulator or builds on the computer. `flutter analyze` is run before a
  push, and the tests are changed together with the code.
- **The app updates itself** (owner, 28 December): "It should be reliable.
  Not like it have a download button." It looks for a new build by itself,
  downloads it inside the app and opens the phone's install screen, for the
  owner and for staff. "Check for update" is the last row of Settings. It
  must not leave downloaded files or grow the app's storage: one file at
  most, in the app's cache, deleted once the new build is installed
  (`lib/data/app_update.dart`).
- **Payment note** (owner, 29 December): wherever it is asked how something was
  paid, a note box stands under Cash, UPI and Card. It is never needed. It is
  kept with that payment and shown beside it, for the shop only.
- **Raw material names its suppliers** (owner, 29 December): where a repair's
  raw material cost is typed, one or more of the shop's suppliers can be
  picked, with what was paid to each. It is a record only and is never added
  to what the shop owes a supplier.
- **The customer can see their repair's status** (owner, 29 December): a link
  goes with the message after a new repair, and the page follows the status
  set in the app. Its Call button rings the technician on the job; for
  outside labour it rings the owner. The admin types those numbers in
  Settings. Nothing private is on the page.
- **Every button feels like a button** (owner, 29 December): a light buzz on
  each tap, a firmer one when the next page, form or step opens, and it
  presses in. A switch in Settings turns the buzz off. Anything that can be
  tapped has a padded shape round it, never bare words (`BoxAction`,
  `TapPill` in `page_buttons.dart`). This replaces "plain words, no border"
  of 19 and 22 December.
- **Few buttons on a form's last page** (owner, 29 December): Back, one big
  Save, and "..." for the other ways to save (`FormSaveRow`).
- **As few touches as possible** (owner, 29 December): what the app can fill
  in or work out by itself, it does.
- **The build should not waste time** (owner, 29 December). Every test still
  runs, because a fix on one page can break another, but in 4 parts at the same
  time, with the APK built beside them. Nothing is published unless all pass.
- Never uninstall an app from the owner's phone.

## 8. Saving and sharing the work

- **Commit or push only when the owner says so.**
- Commit in the owner's name, with no AI name and no "Co-Authored-By" line. The
  exact command is in [NEXT_STEPS.md](../NEXT_STEPS.md).
- The code is public. **Never** put in passwords, keys, signing files or private
  details.
- Firebase: use only the project `fm-shop-dev-71842`. Never `fren-75087`: that
  one is live for another app.
- Leave another person's or session's unfinished work alone.

## 9. Documents

- When a feature is added or changed, update [FEATURES.md](FEATURES.md) too.
- When a bug is found, update [RUNTIME_BUGS.md](RUNTIME_BUGS.md).
- When the owner gives a condition, update this file.

## 30 December 2026

- **A price that is not the estimate has room for why.** "What is being
  charged?" shows the box only then; it may stay empty. The reason goes in the
  WhatsApp message and on the customer's repair page, with the old and new price.
- **Tick all ticks all at once,** in one save.
- **Sticker page:** the bar of the picked part sits above the sticker, never on
  it. A second tap on the same place reaches the part below, and the names of
  the parts there show under the sticker. The frame of one-line writing is as
  wide as its letters. The page scrolls as a whole; a small sticker shows once
  the big one is off the top (in place of the pinned sticker of 28 December).
- **Attendance: the shop Wi-Fi or the location, either one is enough** to punch
  in and out. All attendance settings stay on one page; hours, late, days off
  and pay are not removed.
- **No grey anywhere in the app:** black, or a suitable green. Only the dot of a
  silver or grey phone's own colour stays. Printed paper is not changed.
  `test/ui/no_grey_test.dart` holds this.
- **No total of asking prices on the Mobiles page** (30 Dec 2026: "just
  useless"). Each phone's own profit stays. The slide to call and to write on
  WhatsApp stays on every card.
- **No pale green behind anything** (30 Dec 2026: "that don't look good in
  white background"): boxes, pills, round buttons and icons are white with a
  green line (`GreenWhite.edge`). What is picked is full green or black. Pale
  red and amber stay for late and waiting. `test/ui/no_grey_test.dart` holds
  this.
- **Settings is eight colour tiles** with a large solid icon (look A3), **More**
  is look M1, and **every page's search box** is white with a green
  line (look K1), from one shared widget: `lib/ui/widgets/search_box.dart`.
- **Voice announcements** are for one phone, spoken by the phone itself (look
  B). No computer or 6-digit code part.
- **Repair alarms open full screen** (look N2), over the lock screen, and late
  jobs ring as one alarm, not one each.
- **Details pages show what matters without a tap** (look F1): the phone
  number with Call, RAM and storage, the money, a big photo. White page with a
  little colour: not all green, not all plain.
- **A button that opens WhatsApp shows the WhatsApp logo**, never a message
  icon.
- **What happens after saving is the owner's choice** (look T2): Settings >
  The app > After saving, each step Off, Ask me or By itself.
- **The scan icon is a barcode in a frame** (B1), everywhere something is
  scanned.
- **No small button loose at one side under a box.** One on its own takes the
  full width of its box (`BoxAction(wide: true)`); in a small form, "Clear"
  sits beside Done.
- **Never a black block right over another black block** (owner, 30 Dec): the
  search box over the sales card did that when it was black.
- **Search results are white cards** (look R1, owner, 30 Dec): what it is on
  the left, its money and state on the right; the one whose number was typed
  in full has a thick green line. Never the shop's cost.
- **No stock total on the Mobiles page** (owner, 30 Dec, asked twice): no "on
  hand", selling, paid or profit line over the list.
- **The first photo on a details page loads by itself** (owner, 30 Dec); the
  others, and every other photo, wait for a tap.
- **The repair alarm's page opens by itself while this app is on the screen**
  (owner, 30 Dec). Over other apps it stays Android's banner.
- **A button inside a text box is a small box** with clear space to the box's
  line ("123" / "ABC"), never a circle over it (owner, 30 Dec).
- **Two actions on one card are two buttons the same size, side by side**
  (Drafts: Throw away, Finish). Bare words are not a button, and a red button
  has a red line, not a green one (owner, 30 Dec).
- **The words on a button are one line, always, on every button** (owner, 30
  Dec). `OneLine`, in the theme, draws them smaller when there is no room.
- **No space for nothing** (owner, 30 Dec): the name line over a box
  (`HelpAbove`) already brings its room, so no gap is added before it.
- **No box in a box, and no pill round a sentence or a name** (owner, 30 Dec).
- **"How it is worked out" sits behind the mark**, in Reports too. Only a
  warning that a figure is an estimate stays in view (owner, 30 Dec).
- **A person's number on a details page has a copy button** beside it (owner,
  30 Dec).
- **A main button that cannot be pressed yet is white with a thin line**, not
  pale green (owner's rule against pale green, 30 Dec).
- **The sticker page is look L1** (owner, 30 Dec): the sticker, then On the
  sticker / Size / Designs, with Test print under all three.
- **Every button with words has an icon, and the same word has the same icon
  everywhere** (owner, 2026-12-30). A new word on a button gets its line in
  `lib/ui/theme/button_icons.dart`; `test/ui/button_icons_test.dart` fails
  without it.
- **A phone's card in the Mobiles list has three rows, never more** (owner,
  2026-12-30, look U2): name; RAM, storage and colour; price with the profit
  beside it. Days or Sold stand in the top corner, warnings over the photo.
- **What opens on a details page lines up** (owner, 2026-12-30): it opens as
  a stretch of the same card (`OpenedPart`), never as a box in a box, and a
  fact with a button is an `OpenedFact`.
- **Settings pages are grouped like the phone's own settings** (owner,
  2026-12-30): rows that belong together in one card, 20 px of room, then the
  next card. Never one long joined card (`cards:` in `settings_screen.dart`).
- **Pages under More and Settings get a new look, three at a time** (owner,
  2026-12-30, "Yeah it looks good. Do it while next three"): the page's name
  in big letters with one line of the shop's own figures (`PageTop`), no box
  round every row, only a line under it. Done: Tasks, Suppliers, and the plain
  lists in Settings (Colours and the ones built like it). Draw the next three
  first and wait for a yes. Buttons and logic stay the same.
  Customers, Expenses and Due payments were the next three ("Yep", the same
  day). Customers goes A to Z. Then Outside labour, Owed to sellers and
  Products ("Sure"): one Edit for an outside person's number and note, and
  their usual prices behind a button. Then Enquiries, Staff and Ratings
  ("Good go head"): the ring-back day as a calendar leaf, red when late;
  people first and Invite at the top on Staff; stars are green, red for
  what customers marked low. Then Labels, Attendance, Import contacts, My
  wallet and My profile ("Looks good"): that is every page on More. Then
  the 21 option pages of Settings, drawn in three groups ("Go head"): no
  boxes, a line under each row, the page's one figure big (`settings_look.dart`).
  RAM and storage, and Ready answers, have tabs. Buttons and saves are as before.
- **A person is shown by their Google picture**, not their letters, wherever
  the shop's own people are listed (`PersonPhoto`). The letters stay for
  somebody with no picture, and without internet. (Owner, 2026-12-30.)
- **Every way to pay has its picture** (Cash, UPI, Card, debit, credit, wallet),
  and so does the note box under it, on every form and sheet: `PayTiles`, and
  `ChoiceRow` draws it by itself (`choiceIconOf`). (Owner, 2026-12-30.)
- **After an update a card says what is new** (look W2), once on each phone, and
  again from Settings > The app. Each update with something to tell sets
  `kNewsDay` and its lines in `lib/ui/shell/whats_new.dart`. (Owner, 2026-12-30.)
- **The assistant uses no online AI service** ("No real service").
  (Owner, 2026-12-30.)

## The assistant that fills forms (owner, 2026-12-30)

- It fills any form from what somebody says or types plainly, and asks for
  what is still missing, one question at a time. It must feel like talking,
  not like a form.
- No online AI service. Our own rules on the phone (`lib/domain/assistant/talk/`).
- The chat searches the shop: "search samsung a15", "samsung a15 available?",
  "find", "do we have" (owner, 31 Dec 2026).
- While typing, words are offered over the box ("sam" offers Samsung), and a
  misspelt one gets the right spelling (owner, 31 Dec 2026).
- The photos are taken inside the chat too: the phone, the seller, the ID card.
- The chat follows the form's own rules: what is a must there cannot be
  skipped here (owner, 31 Dec 2026).
- The chat saves by itself; it does not open the form. The signature is taken
  in the chat (owner, 31 Dec 2026).
- A form that was started can be cancelled at any time (owner, 31 Dec 2026).
- Answers must not pop up suddenly (owner, 31 Dec 2026).
- What was told already (brand, model) is not suggested again
  (owner, 31 Dec 2026).
- A name or number being typed shows the matching customers, with "Add new
  customer", as the customer box of a form does (owner, 31 Dec 2026).
- The ID question offers Aadhaar, PAN, licence and voter ID
  (owner, 31 Dec 2026).
- The gallery gives several photos at once, wherever more than one fits
  (owner, 31 Dec 2026).
- A spelling mistake ("samsug") is never put in silently: it asks "Did you
  mean Samsung?" and adds it only after a yes.
- Anything can be changed by saying so: "change IMEI", "change colour",
  "change model", "change customer name", or with the new value in it.
- It finds mistakes: a size no phone has ("56 gb ram", "rom 44") is refused and
  the real sizes offered; storage said as RAM, a wrong IMEI, a phone still in
  the shop, more paid than the price, selling below cost, and a price or size
  far from what the shop has seen for that model are all asked about.
- It uses what the app already holds: the lists in Settings, and the phones
  bought, sold and repaired (`shop_memory.dart`).
- It takes the supplier, send to repair and costs (raw material too), and can
  change a saved record.
- It says its questions aloud (can be switched off). Listening uses an engine
  inside the app, not the phone's own.
- Listening needs a file downloaded once for each language (English about
  132 MB, Tamil 138 MB, Hindi 197 MB). The app warns and says the size before it
  downloads, never by itself. A Settings page downloads and removes each
  language. Typing needs no download.
- Its look is V2, the chat, with the app's own icons (the same icon for a
  thing as on its page).
- It takes the photos too: the phone, the seller and the ID card. No box of a
  form is skipped.
- It answers questions about the shop: how many mobiles came in today, how
  many repairs today.

## Finding a product (owner, 2026-12-30)

- The card says which phones a product fits, always, and only the ones asked
  for in a search ("13": iPhone 13, iPhone 13 pro). On every page that finds
  products.
- The short names of the lists are the makers: RLME and RLM Realme, SAM
  Samsung, RM and RMI Redmi, VO and VI Vivo, OP Oppo, 1+ OnePlus, POCO.
  Typed short or in full, both are found, and the full name is shown. The
  stored list stays as the shop wrote it.
- A letter or two wrong still finds it. The very phone asked for comes first.

## Memory sizes (owner, 2026-12-30)

- A size no phone has (56GB RAM, 44GB storage) is refused in Buy phone and
  in a repair. A saved record that has one still opens, saves and prints.

## Text size (owner, 2026-12-30, look T2)

- One set of sizes on every page: page name 19, names and main words 14,
  lines under them 12 to 13, small words 11 (10.5 the smallest), big figures
  25, or 19 where there are two. Nothing in between.
- Not counted: the sticker and print editors (sizes on paper) and the
  full-screen alarm.
- The Repairs page is the measure for every list, not only for its words:
  amounts on a card 13 (`kRowPrice`), filter buttons 34 high, a phone's card
  as high as a repair's (owner, 31 Dec: "the card is still same old size").
