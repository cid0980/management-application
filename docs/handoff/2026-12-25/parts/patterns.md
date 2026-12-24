# Flow review: shared patterns, customers, drafts and offline

Read from the code on main at 5ab2911 (24 Dec 2026). Nothing was run or tried
on a phone. Nothing in the repo was changed.

## The shared pieces the app already has

- **Sheets:** `showInputSheet` and `InputSheet` (`widgets/input_sheet.dart`). One or two buttons stay pinned at the bottom (one-hand, 415d52b). `PickSheet` is for lists, and `confirmSheet` / `showMessageSheet` are for "are you sure" and errors. No screen uses a box in the middle of the screen any more. Every `*Sheet` / `*Dialog` state class checked is built on `InputSheet`, apart from 7 that are full forms or pickers.
- **Leaving a form:** the `DiscardGuard` mixin (`widgets/discard_guard.dart`). It gives "Leave this form?" (the work is kept as a draft) or "Discard changes?", Back and swipe-down handling, and a draft slot kept on the phone (`DraftStore`).
- **Money sheets:** `AmountWithAll` / `FillAllAction` ("All ₹X") and `PickError` (`widgets/pay_fields.dart`), plus `howPaidError`, `CardChargePicker` and `ChoiceRow`. There is **no shared "how was it paid" row.** The Cash / UPI / Card row is written out again in 13 places.
- **Customer box:** `CustomerPicker` with its inline `NewCustomerForm` (`widgets/customer_picker.dart`). It is used by the bill, the repair and the enquiry forms. `fileCustomer` / `newCustomerFor` (`data/customer_repository.dart`) files the people served by their number, hidden customers included.
- **Photos:** `pickPhotoSource` / `pickGalleryPhotos`, `PhotoStrip`, `ShotsCamera` and `ShopPhotos._send`. Every photo goes through one upload path, which has the offline queue (`photo_queue.dart`).
- **Buttons and layout:** `FormFooter` / `BarSafeArea` (the form's bottom bar), `WideButton` / `BoxAction` / `UnderBox` (`page_buttons.dart`), `StepBar` + `MoreAction` (a record's bottom step), the "layout B" detail widgets (`detail_layout.dart`), `TotalBox` (the black number box), and `SwipeToContact` / `SwipeCard`.
- **Words:** `PlainNotes` (one-line notes), `HelpButton` / `HelpAbove` (the (i)), and `guardSave` / `whileBusy` ("Saving…", errors said in plain words).
- **Offline:** `localWrite`, `onlineOrOffline` (`offline_write.dart`), `NeedsInternet`, `pending_bills.dart` and `PhotoQueue`.

## Findings

Severity: high = money or customer records go wrong without anyone noticing.
Medium = wrong figures or lost work that someone could notice. Low = it feels
inconsistent, or is extra taps.

---

### P1. Buy phone has its own customer box, and it makes a second customer for a hidden one

- **What is wrong:** The bill, the repair and the enquiry share one customer box (`CustomerPicker`). Buy phone's seller step has its own copy of it: its own search, its own card and its own "Add new customer" form. The 23 Dec fix for hidden customers (5c43fea) was only made in the shared box.
  - In the shared box, typing a hidden customer's number shows that customer to pick, and brings them back on the list.
  - In Buy phone, the search leaves hidden customers out, so "Add as new customer" is offered. The new-customer check also leaves hidden customers out. The seller is then saved straight to the customer book (`customers.save`, not `fileCustomer`).
  - The result is a second customer with the same number.

  A fourth customer box, `CustomerSearchField`, is used nowhere (dead code).
- **Where the user meets it:** Buy phone > Seller. The owner once hid a customer, and that person now comes in to sell a phone.
- **What it can cost:** Two records for one number. The person's repairs, bills, wallet credit and ID are split between the two. The hidden record keeps any wallet balance, and nobody sees it at the counter. It breaks the shop's "the number is the person" rule.
- **Severity:** medium
- **Fix (reuse):** Put `CustomerPicker` (with `NewCustomerForm` and the ID fields it already takes in the customer form) in Buy phone's seller step. If that is too big a change, at least make the Buy phone copy search and check against `withHidden`, and save through `fileCustomer`. Remove `customer_search_field.dart`.
- **Evidence:**
  - Buy phone search over `customers.customers` (no hidden ones): `lib/ui/screens/second_hand/second_hand_form_sheet.dart:2637`. "Is existing" uses the same list: `:2646`.
  - The new-customer check against non-hidden customers only: `:5303-5309`. The direct save: `:2566-2571`.
  - The shared box does it the other way, with the comment "Hidden customers too: the number is still theirs (C2)": `lib/ui/widgets/customer_picker.dart:162-166`, `:288` and `:684`. The customer form does the same: `lib/ui/screens/customers/customer_form_sheet.dart:250` and `:281`.
  - `customers` leaves hidden ones out: `lib/data/customer_repository.dart:81-85`.
  - `CustomerSearchField` has no users anywhere in lib/ or test/.

### P2. The customer page shows what a person owes the shop, but not what the shop owes them

- **What is wrong:** The customer page adds up what the person owes on their bills and repairs, and offers Collect. It lists the phones they sold to the shop, with the price and whether each is in stock or sold. It never says that the shop still owes them money for those phones (`owedToSeller`), and it offers no Pay seller. That figure appears only on the Owed to sellers page and on the phone's own page. More on the customer page offers bill, repair, enquiry and wallet actions, but not "Buy a phone from them".
- **Where the user meets it:** A seller who was paid in part comes back to buy something, or to ask about their money. Staff open the customer page and see nothing owed to them. Or staff "Collect" ₹2,000 from someone the shop owes ₹5,000.
- **What it can cost:** Money owed to a seller is forgotten, or the shop collects from a person instead of setting one amount against the other. Staff have to know to look on another page.
- **Severity:** medium
- **Fix (reuse):** Under "Sold to the shop", add a line "We still owe ₹X", built from `seller_dues.dart` (`owedToSeller`) the way Owed to sellers builds it, with the shared `paySeller` sheet behind it. Use the same owner-only rule that Owed to sellers has, and see money.md #7 for who may pay. Add "Buy a phone from them" to More, opening Buy phone with this seller picked.
- **Evidence:**
  - Only `records.history.totalOwed` (bills + repairs) is shown: `lib/ui/screens/customers/customer_detail_screen.dart:116` and `:150-192`.
  - The sold-to-shop list shows the price and state only: `:803-825`. The More actions: `:255-318`.
  - `owedToSeller` is at `lib/domain/inventory/second_hand_device.dart:319`, and is grouped per seller in `lib/domain/inventory/seller_dues.dart:31` and `:58`. Neither is read by the customer page.

### P3. The bill is the only big form that keeps nothing on the phone, and Back throws it away

- **What is wrong:** The repair, Buy phone, enquiry, product, task and expense forms write what was typed to the phone as it changes. Back on them asks "Leave this form?", and leaving keeps the work as a draft.
  - The New sale form never writes a draft on the phone. It only clears one. Back on a bill with items asks "Throw this bill away?", so the only choices are to keep editing or to lose it.
  - A bill is kept only if someone presses "Keep as draft" (saved to the server).
  - If the app is closed by the phone (a call, low memory, the camera on a small phone), the half-made bill is gone.

  This matters more since 24 Dec: a bill now stays open underneath while a repair is made ready on top of it ("A form stays open while you finish something elsewhere"). That is a longer time for the app to be put away.

  The words for leaving a form also differ by form: "Leave this form?", "Discard changes?" and "Throw this bill away?". A bill with only a typed customer name and no items closes with no question at all. The owner's rule is "Ask only one question when leaving a form".

  FEATURES.md says that "half-filled repair, sale and buy forms are kept as drafts".
- **Where the user meets it:** New sale with three items scanned, then a phone call, or the repair page opened from the sale, then the app is reopened.
- **What it can cost:** Lost work at the counter and re-scanning. Sometimes a missed sale, or a phone picked again on a second bill.
- **Severity:** medium
- **Fix (reuse):** Give `SaleForm` a `draftSlot` (`draftKey('sale')`, new bills only), with `draftValues` / `applyDraft` for the items, customer, discount and payment fields, as `ServiceIntakeForm` does. Then Back uses the same "Leave this form?" (kept) as the repair and Buy phone forms, and `_discard` keeps only its "completing was tried" path.
- **Evidence:**
  - `DraftStore` is used in the sale form only to clear: `lib/ui/screens/sales/sale_form_sheet.dart:1244-1255`, `:1442`, `:1469` and `:2443`. There is no `draftSlot` override (the mixin default is "keep none", `lib/ui/widgets/discard_guard.dart:43-44`).
  - The Back handler throws the bill away: `sale_form_sheet.dart:2427-2450`.
  - The repair form keeps a draft on Back: `lib/ui/screens/service/service_form_sheet.dart:1626-1629`. Buy phone does too: `lib/ui/screens/second_hand/second_hand_form_sheet.dart:2064-2081`.
  - The claim is at `docs/FEATURES.md:402`, and the owner's rule at `docs/CONDITIONS.md:172`.

### P4. Two money choices on a bill are still picked for the user: the down payment's way and the finance company

- **What is wrong:** Since 24 Dec, "Paid by" on a bill starts with nothing picked, and Complete waits for a tap. On a financed bill, however, "Down payment paid by" starts on **Cash** and Complete does not wait for a tap. A UPI or card down payment left on Cash is saved as cash, and a card down payment then also misses the card charge. The finance company also starts on the company used on the last bill (19300e4, 23 Dec). That is the "copy the last bill" behaviour the 24 Dec rule removed for Paid by.

  Money.md #12 lists the other screens that still pick for the user (expense, product Stock in, wallet Spend, bill cancel). These two bill ones are not on that list.
- **Where the user meets it:** New sale > Paid by Finance > a down payment typed.
- **What it can cost:** The drawer and bank figures in the cash book are off by the down payment. A card charge is not added. A bill can be put on the wrong finance company, which then shows under the wrong company on Finance to receive.
- **Severity:** medium (down payment); low and the owner's call (company)
- **Fix (reuse):** Make `_downMethod` a `String?` that starts as null, with `PickError` / `howPaidError` under the row, as the bill's own Paid by does (`_methodPicked`). Start the company box empty, using the type-to-search box the owner chose on 23 Dec. The real fix for all of money.md #12 and this finding is one shared `PayMethodRow` in `pay_fields.dart`, with nothing selected and `PickError` built in, used in all 13 places.
- **Evidence:**
  - `String _downMethod = 'Cash';`: `lib/ui/screens/sales/sale_form_sheet.dart:345`. The row is shown with it selected at `:1925-1937`, and it is saved as `downPaymentMethod` at `:1012`.
  - The company is taken from the last bill: `:315`. The 24 Dec rule is at `docs/CONDITIONS.md:178-185`.
  - The 13 copies of the Cash / UPI / Card row: `grep -rn "'Cash', 'UPI'" lib/ui`.

### P5. The repair form's "No code" and "Can't read the IMEI" ticks are thrown away; Buy phone's "No ID" tick is kept

- **What is wrong:** The 24 Dec skip-field fix made a new repair ask for the lock code or a "No code" tick, and the IMEI or a "Can't read the IMEI" tick. Both ticks are kept only in the phone's draft and are never saved on the job. Buy phone's matching tick, "Seller has no ID", is saved (`sellerHadNoId`) and shown on the phone's page and in the Mobiles list.
  - On the repair page, the job sheet and the hand-over, a job with no code looks the same as one where the code was forgotten.
  - An edit of the job does not ask again.
- **Where the user meets it:** A technician opens a locked phone with no code and has no note of why. At hand-over, nobody can tell whether the IMEI was never read.
- **What it can cost:** Calls to the customer to ask again. Arguments about a phone whose IMEI was never written down, for example a warranty or "this is not my phone". The tick checks it was not skipped, but nobody can later see that it was answered.
- **Severity:** low
- **Fix (reuse):** Save both ticks on the order (`lockCodeNotGiven` and `imeiNotRead`, false on old jobs) the way `sellerHadNoId` is saved. Show them as one plain line on the repair page's lock card and on the job sheet (`PlainNotes` style). Add the rows to FIELD_MAP.md, as CLAUDE.md asks.
- **Evidence:**
  - The ticks: `lib/ui/screens/service/service_form_sheet.dart:612-613`. They are written only in `draftValues` (`:1064-1065`) and checked only for a new job (`:1351-1358`).
  - No field for them exists in `lib/domain/service/` (`grep -rn "noLockCode\|imeiUnreadable" lib/domain` finds nothing).
  - The kept equivalent: `lib/domain/inventory/second_hand_device.dart:236`, shown in `lib/ui/screens/second_hand/second_hand_detail_screen.dart:236` and `second_hand_list_screen.dart:574`.

### P6. "Collect" shows to staff on the bill and customer pages, then refuses; on the repair page it is hidden

- **What is wrong:** Only the owner may collect a balance. The three pages that offer Collect each handle staff differently:
  - The repair page hides the button from staff.
  - The bill page shows staff "Collect ₹X" as its main bottom step, and refuses with a message only after the tap.
  - The customer page shows staff the red "owes ₹X" card with a Collect button, and refuses after the tap.

  There are also three separate copies of the collect sheet (bill page, repair page, Due payments / customer). They match today only because the 24 Dec fix was made three times. Money.md #13 covers the copies.
- **Where the user meets it:** Staff on a bill or customer page with money owed.
- **What it can cost:** A wasted tap and confusion. Staff may tell the customer "it won't let me", or take the cash anyway and not record it.
- **Severity:** low
- **Fix (reuse):** Use the repair page's rule (`&& isAdmin`) on the bill page's `StepAction` and the customer page's Collect button. For staff, show the amount owed with no button, or "Ask the owner to collect". Then make the three collect sheets one sheet (`CollectAllSheet`, as money.md #13 says).
- **Evidence:**
  - Repair page: `collecting = ... && isAdmin` at `lib/ui/screens/service/service_detail_screen.dart:706`.
  - Bill page: the step is shown to anyone at `lib/ui/screens/sales/sale_detail_screen.dart:239-246`, with the refusal after the tap at `:288-298`.
  - Customer page: there is no admin check on the button (`lib/ui/screens/customers/customer_detail_screen.dart:150-190`), and the refusal is inside `collectOldestFirst` (`lib/ui/screens/sales/collect_dues.dart:43-58`).
  - The three sheets: `sale_detail_screen.dart:418` (`_CollectDialog`), `service_detail_screen.dart:1502` (`_CollectDueSheet`) and `collect_dues.dart:134` (`CollectAllSheet`).

### P7. Small sheets full of money boxes close with a swipe or a tap outside, and lose what was typed

- **What is wrong:** `showInputSheet` lets the sheet be dragged down and closed by a tap outside, with no question. That is fine for one box, but some sheets now hold five or six boxes. The 23 Dec review fixed this for the supplier's New purchase only: it turned the sheet's drag off and asks before closing (bug review 40). The owner's rule is that changes are app-wide, but the same kind of sheet elsewhere still closes silently. Examples:
  - product Stock in (quantity, supplier, cost, paid, way, reason);
  - the repair Costs sheet;
  - Pay outside labour;
  - Take advance.
- **Where the user meets it:** Typing a delivery's cost and a thumb brushes above the sheet, or the sheet is pulled while scrolling.
- **What it can cost:** Typing lost. This is low in money terms, but it is the "different rule on every sheet" problem.
- **Severity:** low
- **Fix (reuse):** Add an `askBeforeClose` option to `showInputSheet` that does what the supplier sheet does (`enableDrag: false` plus a `PopScope` that uses `confirmSheet` when something was typed). Turn it on for sheets with three or more boxes.
- **Evidence:**
  - `showInputSheet` leaves drag on: `lib/ui/widgets/input_sheet.dart:16-30`.
  - The one sheet that was fixed: `lib/ui/screens/suppliers/suppliers_screen.dart:536-549` and `:785-800`.
  - Product Stock in opens through `showInputSheet`: `lib/ui/screens/products/product_detail_screen.dart:493`.

### P8. Customers is the one page under More without the black number box

- **What is wrong:** The owner's rule for pages under More is: search on top, then the page's number in a black box, then white cards. Customers is named in that rule. Expenses, Suppliers, Outside labour, Owed to sellers, Products, Labels, Enquiries, Tasks and Ratings all use `TotalBox`. Customers goes straight from the search box to the list.
- **Where the user meets it:** More > Customers.
- **What it can cost:** Looks only. It is the "each page its own way" feeling.
- **Severity:** low
- **Fix (reuse):** Add `TotalBox` with the customer count (or "₹X owed by N people", if the owner prefers) under `NavySearchBlock`, as the Enquiries page does.
- **Evidence:**
  - The customer list has no `TotalBox`: `lib/ui/screens/customers/customer_list_screen.dart:56-91`.
  - The rule: `docs/CONDITIONS.md:117-121`. Other users of the box: `grep -rln "TotalBox(" lib/ui`.

---

## Found here too, but already written up by the other parts (not counted again)

- **Stock in from the product page is a second supplier-purchase flow**, with Cash picked for the user and an empty Paid box saved as all owed. See money.md #8 and stock.md F6. Confirmed here at `product_detail_screen.dart:682`, `:811-831` and `:904-922`.
- **Expense, wallet Spend and bill cancel still pick the way paid.** See money.md #12. Confirmed: `expense_form_sheet.dart:126` and `customer_detail_screen.dart:560`. The bill-cancel refund starting on the bill's own way was an owner ask on 30 Nov (#26, commit 2ad19ad), so it may be meant to stay.
- **The repair costs follow three rules on three screens**, and staff who may see costs can edit them after the bill. See repairs.md #10. Confirmed at `service_detail_screen.dart:2189-2287` and `:1817`/`:1877`.
- **The collect and pay sheets are copies, with no Split.** See money.md #13.

## Checked and fine

- **One hand (415d52b):** every `*Sheet` / `*Dialog` class except seven is built on `InputSheet`, so the pinned buttons reached them. The seven are full forms with their own bottom bar, pickers and print sheets. There is no `showDialog` / `AlertDialog` left in lib/ui.
- **Photos:** every upload goes through `ShopPhotos._send` and the offline queue. Buy phone's own photo grid uses the same `pickPhotoSource` and upload calls. The settings logo is the only picture with its own two buttons (owner only, once).
- **Search:** every result opens the record's own page (`/service/:id`, `/sales/:id`, ...), the same pages the lists and the scanner open. Searching for an older record by number asks the server once. Suppliers, outside labour and expenses are not in the search, which looks deliberate (More's page finder covers the pages).
- **Offline:** plain saves use `localWrite`. The money and stock steps use `onlineOrOffline` or say `NeedsInternet`, in every Firestore repository read (customers, enquiries, labels, products, sales, phones, repairs, suppliers). A new repair offline gets an offline job number (`firestore_service_repository.dart:361-371`). Signatures are saved on the record first and moved later. Nothing new was found here beyond R-130 and R-131.
- **Customers filed from repairs, bills, enquiries and typed Buy phone sellers** all go through `fileCustomer` with hidden customers included. Only Buy phone's "Add new customer" does not (P1).

## Overlaps with R-98 to R-135

- P2 touches the same money as the Owed to sellers page, but no R-number covers the customer page.
- P6 is next to R-102 (collecting on a bill cancelled a moment ago) but is a different problem.
- The wallet Spend "way" (money.md #12) touches R-121 (a wallet refund counts as an expense in Profit, owner to decide).
- No finding here repeats an R-number.

Count: 8 findings (P1 to P8): 0 high, 4 medium (P1, P2, P3, P4), 4 low (P5, P6, P7, P8).
