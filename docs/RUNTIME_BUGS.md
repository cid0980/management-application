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

### R-98 to R-104 and R-107: the money bugs left from the hunt of 24 December 2026
- **Found:** 24 Dec 2026, by reading the code. **Fixed 30 December 2026.** Tested
  in memory and on the pages; not tried on two real phones at once.
- **R-98, card on a split bill:** "To pay" beside a card showed the whole bill.
  Now "On the card machine", with the card's part and its charge only, on the
  form and on the bill's page. Tested in `test/ui/sales_test.dart`.
- **R-99, two tills selling one phone:** nothing refused it inside the save. The
  save now refuses a phone sold on another bill meanwhile, says "already sold",
  and the second bill gives back what it had taken (products, wallet money).
  Tested in `test/data/bill_once_test.dart`.
- **R-100, a Complete that stopped half way, then cancelled:** the phone,
  products and wallet money it took stayed taken. Cancelling the draft now gives
  them back, after the app was closed too (`half_done_bill.dart`). Same test.
- **R-101, Keep as draft on a bill waiting for internet:** wrote paid 0, so money
  from the wallet, an advance or an old phone was owed again. Kept now. Tested in
  `test/ui/sales_test.dart`.
- **R-102, collecting on a bill cancelled a moment ago:** refused now.
- **R-103, cancelling a bill older than about 90 days:** its phone stayed Sold,
  as it was not loaded on this phone. It is fetched first now.
- **R-104, an advance paid in cash and UPI:** returned unrepaired, it went back
  one way only, so the cash book was off. The sheet now starts at "Same way" and
  shows the parts (Cash ₹300 · UPI ₹200); one way can still be picked. Tested in
  `test/ui/service_test.dart` and `test/domain/card_charge_later_test.dart`.
  An advance made smaller in the repair's edit form still asks for one way.
- **R-107, a closed job's bill refused for printing:** a Rs 0 job or an old one
  with gaps always prints now. Tested in `test/domain/order_validation_test.dart`.

### R-151: a kept draft bill opened on Cash though no way was tapped
- **Found:** 30 December 2026, checking the usual way to pay
- **Where:** New sale, a draft bill opened again, `sale_form_sheet.dart`
- **Steps:** make a bill, tap nothing under Paid by, Keep as draft, open it
- **Seen:** Cash is picked
- **Should be:** the shop's usual way, or nothing picked when none is set
- **Cause:** a bill with no way picked is stored as Cash, and the form took it
  as picked
- **Harm:** money (a UPI payment could be counted as cash)
- **Fixed:** 30 December 2026: a draft on Cash with nothing paid is asked again.
  Tested in `test/ui/sales_test.dart`

### R-150: the first advance added to a saved repair went in as Cash
- **Found:** 30 December 2026, checking the usual way to pay
- **Where:** Repair, Edit, Advance, `service_form_sheet.dart`
- **Steps:** save a repair with no advance, edit it, type an advance
- **Seen:** Cash is already picked, whatever the usual way is
- **Should be:** the shop's usual way, or it asks
- **Cause:** a repair with no advance stores Cash as its way
- **Harm:** money (a UPI advance could be counted as cash)
- **Fixed:** 30 December 2026. Tested in `test/ui/service_test.dart`

### R-149: the unlock pattern's pad jumped away under the finger
- **Found:** 29 December 2026, by the owner, drawing a pattern on the phone
- **Where:** the pattern form of Buy phone, Repair and "Fill in the missing",
  `lib/ui/widgets/pattern_lock.dart`
- **Seen:** the first touch made "Order" and "Draw again" appear under the pad,
  the sheet grew, and the pad moved up under the finger
- **Should be:** nothing moves while drawing
- **Harm:** confusing (a wrong dot was easily hit)
- **Fixed:** 29 December 2026: the order, Undo and Draw again have their room
  from the start. Tested in `test/ui/pattern_lock_test.dart` (run by GitHub,
  not on the Mac)

### R-148: the guided tour of Repair stops at the lock
- **Found:** 29 December 2026, by the GitHub tests (`tour_audit_test.dart`)
- **Where:** the Repair tour, step 9 to 19, `lib/ui/tour/app_tour.dart`
- **Seen:** the tour picks PIN, which now opens a small form for the code. It
  never tapped Done, so every step after it pointed at nothing
- **Should be:** each step lights up what it talks about
- **Harm:** confusing, and no new APK was made while the test failed
- **Fixed:** 29 December 2026: the tour taps Done. The same test on GitHub
  checks it (not run on the Mac)

### R-141 to R-147: found while fixing the flow review, 28 December 2026
- **Found:** 28 Dec 2026, reading the code while fixing the 50 flow review problems. Nothing tried on a phone.
- **R-141, Suppliers list:** it totalled only supplier bills, so a phone still to be paid for was on the supplier's page but not in the list, and a supplier who only ever sold the shop phones was not listed. **Fixed 30 December 2026:** the list adds the phones as the supplier's page does, says how much of it is for phones, and lists those suppliers. Home and Reports are unchanged (phones are under Owed to sellers there, so nothing counts twice). Tested in `test/ui/suppliers_test.dart`.
- **R-142, bill scan and old repair stickers:** the bill's scan found a repair sticker only when this phone kept that sticker (the newest ones); an older one said "Nothing in the shop has the code". **Fixed 30 December 2026:** the camera says "Looking it up" and asks the server, as the Repair button's own scan does. With no internet the job number and IMEI still work. Tested in `test/ui/sales_test.dart`.
- **R-143, Due Payments Collect for staff:** each person's card showed Collect to staff who may not collect, and refused only after the tap. **Fixed 30 December 2026:** the button shows only to people with the Collect switch. Tested in `test/ui/sales_test.dart`.
- **R-155, "No display" was not understood in the chat:** the button under "Does it switch on and work?" sent the saved word (`noDisplay`), which the reader does not know, so it said "I did not get that". **Fixed 31 Dec 2026.** Tested in `test/ui/assistant_chat_test.dart`.
- **R-154, the chat skipped the form's must-haves:** the front photo and the ID could be skipped, and the form then opened on the photo or seller step instead of the signature. **Fixed 31 Dec 2026:** they cannot be skipped and the chat saves by itself.
- **R-153, the exchange line ran off the printed bill:** a long phone name with its IMEI did not wrap and pushed the amount off the paper. **Fixed 30 Dec 2026** in the one total line every paper shares; the IMEI is on its own line.
- **R-152, the bill's bottom bar said Cash with nothing picked:** on New sale's payment step the line over Complete said "1 item · Cash" before any way to pay was tapped (Complete itself did ask). **Fixed 30 Dec 2026:** the way is said only once it is picked.
- **R-144, split with no internet:** a split that cleared a balance with no internet kept the first part and refused the second. **Fixed 30 Dec 2026:** the whole split is refused before anything is saved, on a bill, a repair, Collect all, a seller, a supplier and outside labour (`refuseHalfSplitOffline`). A split that leaves some owed is still taken offline. Test: `sales_test.dart`.
- **R-145, Outside labour Pay all:** asked the way in its own pick list and paid every job in full; it had no Split. **Fixed 30 December 2026:** it opens the one money sheet (`MoneySheet`): All, part of it, or Split, the oldest job first.
- **R-146, enquiry push:** `functions/matches.js` now opens the enquiry with the phone that came in. The function is live since 30 Dec 2026.
- **R-147, a repair on a kept bill:** a repair on a bill that was only kept was not said anywhere before Complete, so a second bill could be built for it and then refused. **Fixed 30 December 2026:** Make the bill on the repair opens the kept bill, and New sale's repair list says "On a kept bill, not finished" (it can still be picked). Tested in `test/ui/service_test.dart`.

## Open

### R-25: the address read off an ID card stays out of the customer's address
- **Found:** 22 Dec 2026, by the owner
- **Where:** customer form, Buy phone (seller and new customer)
- **Seen:** the card's address was kept only in the ID details, so Address,
  City and Pincode on the customer stayed empty. Where it was copied, an
  Aadhaar's state went into City and its pincode could be left out
- **Should be:** the customer's own address boxes are filled from the card
- **Harm:** confusing
- **Fixed:** 22 Dec 2026. Asked for by the owner. Tested by
  `test/domain/id_card_address_test.dart`, `test/ui/id_card_address_test.dart`
  and `test/data/file_customer_test.dart`. Not tried on a phone

### R-29: rating on this phone said "link is not valid" in the app tour
- **Found:** 22 Dec 2026, trying the new rating in the test app on the owner's phone
- **Where:** Ask for a rating, Customer rates on this phone, in the tour or with no server
- **Seen:** "This rating link is not valid"
- **Cause:** the practice data kept the request in one list and looked for it in another. Real shop data was never affected
- **Harm:** confusing
- **Fixed:** 22 Dec 2026, not pushed yet (`main.dart`). Tried on the phone; there is no test that starts the whole app

### R-28: the photo camera's buttons are white with no words
- **Found:** 22 Dec 2026, by the owner in the real app (build 260); seen there again
- **Where:** Buy phone, Photos, Take a photo, and every page that opens the same camera (`shots_camera.dart`)
- **Seen:** "Choose from gallery", "Skip" and "Done" are plain white boxes
- **Cause:** the green and white look makes such buttons white; the camera writes its words in white
- **Harm:** blocks work: nobody can tell which button is which
- **Fixed:** 22 Dec 2026, not pushed yet. The three buttons say their own dark background. Tested in `test/ui/shots_camera_test.dart` in the shop's look

### R-22: customer link, enquiry draft, parts list, and four test-build errors (B-1 to B-4, B-8, B-24, B-25)
- **Found:** 21 Dec 2026, by agy reading the code (its numbers B-1 to B-25; B-16 is R-17)
- **Seen:** A new number on a repair or bill kept the old customer's link; an enquiry draft lost its call-back time; the lower parts were under the keyboard; B-1 to B-4 were stops seen in test builds only
- **Harm:** confusing
- **Fixed:** 22 Dec 2026. All corrected. The parts list was tried on the owner's phone

### R-21: profit, GST and prints (B-13 to B-15, B-17, B-18; 18 Dec no. 21)
- **Found:** 21 Dec 2026, by agy reading the code (its numbers B-1 to B-25; B-16 is R-17)
- **Seen:** Costs of a returned job missing from Profit; GST ignored a whole-bill discount; paise errors refused the exact last payment; a visit's bill left out wallet, discount and advance given back; a cancelled bill's page and print still showed money due
- **Harm:** wrong money
- **Fixed:** 22 Dec 2026. All corrected. An old GST bill with a whole-bill discount **prints a smaller GST now than on its first print**. Tests: `gst_test.dart`, `profit_test.dart`, `documents_test.dart`, `due_payments_test.dart`

### R-20: without internet: payments, new bills, enquiries, shop details, photos and labels (B-10, B-11, B-19 to B-23)
- **Found:** 21 Dec 2026, by agy reading the code (its numbers B-1 to B-25; B-16 is R-17)
- **Seen:** Part payments overwrote each other's balance, first payment lines were lost, a new bill or enquiry could not be saved, shop and staff changes waited for ever, a photo could be lost, two stickers could get one number
- **Harm:** money / lost work
- **Fixed:** 22 Dec 2026. Amounts are sent as changes; new records save on the phone; shop and staff changes say at once that they need internet; a photo is deleted from the phone only when the server has it; labels are given one at a time. The rules are tested (`offline_write_test.dart`, `photo_queue_test.dart`); **two phones and no internet were not tried live**

### R-19: a bill pressed twice, or cancelled twice, moves money and stock twice (B-5, B-9, B-12)
- **Found:** 21 Dec 2026, by agy reading the code (its numbers B-1 to B-25; B-16 is R-17)
- **Seen:** A slow or half done try was run again: wallet taken twice, two invoice numbers, stock and refund given back twice, points twice; one bad waiting bill held up the others
- **Harm:** money
- **Fixed:** 22 Dec 2026. Each wallet and stock line of a bill has a fixed name and is written once; tried again, only a changed amount moves. A finished or cancelled bill is never overwritten. Cancelling a bill that earned points now needs internet. Tests: `bill_once_test.dart`

### R-18: a second-hand phone or repair edited on two phones loses the newer change (B-6, B-7)
- **Found:** 21 Dec 2026, by agy reading the code (its numbers B-1 to B-25; B-16 is R-17)
- **Seen:** A form left open wrote every field back over payments, sales, costs and ticks made meanwhile on another phone
- **Harm:** money / lost work
- **Fixed:** 22 Dec 2026. An edit now writes only what was changed in the form (`form_edit.dart`, `phoneEdit`, `repairEdit`). Photos are kept place by place. An edit no longer wipes a repair's card charge. An advance cannot be added to a job closed meanwhile. Tests: `form_edit_test.dart`, `service_test.dart`, `purchase_form_test.dart`

### R-17: cancelling an old bill makes the day's cash too low
- **Found:** 22 Dec 2026, on the owner's phone (sample bill INV-003)
- **Where:** cash book and Home's cash figure (`saleCashEntries`, `lib/domain/reports/cash_book.dart`)
- **Steps:** cancel a finished bill that was saved before 24 Nov 2026 (no `paidBy` on it) and give the money back
- **Seen:** the refund goes out, but what was paid at the counter is not counted in, so cash is too low by that much
- **Should be:** in and out both counted, leaving nothing
- **Cause:** the cancelled part reads only `paidBy`, which old bills do not have
- **Harm:** wrong money in the report, for old bills only
- **Fixed:** 22 Dec 2026, pushed 22 Dec (d243494). An old bill's counter money is worked out from what was paid (`_oldCounterMoney`). A financed old bill's down payment counts as cash: the bill never said how it was paid. Tested in `test/domain/cash_book_test.dart`

### R-16: an advance taken by card with "Take advance" shows as Cash in Edit
- **Found:** 22 Dec 2026, on the owner's phone
- **Where:** repair page, Take advance, then Edit, step 3
- **Steps:** take an advance by Card on a repair that had none, then open Edit
- **Seen:** "How the advance was paid" says Cash. The payments list on the repair page says Card, which is right
- **Should be:** Card
- **Cause:** `addAdvance` writes the payment but not the job's `advanceMethod`
- **Harm:** confusing; "How did the advance go back?" also starts at Cash. The money records are right
- **Fixed:** 22 Dec 2026, pushed 22 Dec (d243494). The first advance now saves its method (`withAdvance`); one added to an earlier advance leaves it. Repairs saved before this keep what they have. Tested in `test/domain/repair_take_advance_test.dart`

### R-15: a message covers the page's own bottom buttons for a few seconds
- **Found:** 22 Dec 2026, trying message look A on the owner's phone
- **Where:** pages with buttons at the bottom and no tab bar (repair, bill, phone and product details)
- **Steps:** open a repair and tap "Start the repair" or "Mark ready"
- **Seen:** the message sits over "Hand the phone back" and "More" until it goes. The old white message sat there too.
- **Should be:** it stands on top of the buttons, as it stands on the tab bar on the list pages
- **Cause:** the message is drawn by the shell (`app_shell.dart`), which does not know the page inside it has buttons of its own
- **Harm:** confusing; the button cannot be tapped for about 4 seconds
- **Fixed:** 22 Dec 2026, on every page without a tab bar: the page's own buttons move up while a message shows and come down with it (`app_shell.dart`, `_LiftOverMessage`; test in `navigation_test.dart`)

### Owner's asks for Buy phone, noted 21 Dec 2026 (not bugs; do later)
- **Step 2, "Add more details":** it has only colour now. Needs a new design.
  **Picked 21 Dec: canvas page "Option B", one "Colour · optional" line that
  shows the colour picked and opens the colour box.** Built 21 Dec, not
  committed yet.
- **Step 3, check from the phone itself:** we can already read a phone over the
  USB cable from the laptop. We also built a phone app that checks a phone by
  itself. Bring that app's result into this step. **Do this on a new branch.**
- **Step 4, Money:** the repair cost and other cost lines feel out of place.
  **Picked 21 Dec: canvas page "Money costs B", Colour 1: the costs inside
  the profit card as a sum (selling price − paid − repairs − other costs =
  profit), white card, profit on the green bar.** Built 21 Dec, not committed
  yet. The profit card stays at the top of the step, as before.
- **Step 1, seller's ID after the seller (21 Dec):** the ID part shows once
  a seller is picked or added, so a customer's ID on file fills in. Scanning
  the card first to fill the name is gone (owner agreed). Done 21 Dec.
- **Swipe down to close (21 Dec, every form sheet):** a swipe down from the
  top of a form closes it through the same "Leave this form?" question as
  Back and ✕. Done 21 Dec.
- **Step 6, Sign:** "Add another ID proof" is not that important: take away the
  border around it (keep the button). Done 21 Dec.
- **Step 4, Split payment (owner's comment "what if split?"):** "How you
  paid" has Cash, UPI and Split. Split shows a Cash box and a UPI box; saved
  as two payments. Built 21 Dec, not committed yet.

The bugs found on 18 December by using the app like a shop worker are in
[BUGS_FOUND_2026-12-18.md](BUGS_FOUND_2026-12-18.md), with their own numbers.

---

## Fixed

### R-105, R-106, R-108 to R-135: the rest of the bug hunt of 24 December 2026 (owner: "Yes, do the 39 bugs", 28 Dec)
- **Fixed:** 29 Dec 2026. Each has a unit or widget test; checked by the
  GitHub build (flutter analyze and flutter test). **Not tried on a phone.**
- **Repairs:** R-105 a closed job refuses return, status change, new price and
  parts (inside the save); R-106 the outside person cannot be changed once
  something was paid to them; R-108 the warranty check also looks up older jobs
  by IMEI; R-109 the hand-over writes only what was changed on it; R-110 Remove
  part finds the part itself, not its place; R-111 a bill that could not hand
  back a repair says so; R-112 a shop phone's job closes with Repair done on the
  phone; R-115 Edit costs on a stock repair updates the phone's repair line.
- **Buy phone:** R-113 only the same visit joins one declaration; R-114 Back on
  the shelf undoes Sold elsewhere (owner's pick, owner switch only); R-116 phones
  with no price are left out of the header profit; R-117 the thank-you names
  every phone of the visit; R-118 Save again writes the same phone; R-119 a new
  signature is kept when the old file cannot be replaced.
- **Reports and assistant:** R-120 Kept on returns is in Profit (owner's pick);
  R-121 wallet refunds are left out of Profit, still money out in the cash book
  (owner's pick); R-122 Reports and the assistant use one rule for "most of it
  came from"; R-123 My day counts finished bills only; R-124 a person who owes
  the shop gets Open, not Pay; R-125 the widget's owed includes repairs; R-126
  today's profit only for those who may open Reports and see costs (owner's
  pick); R-127 "1 more customer owes".
- **Security, offline, staff:** R-128 the invite rule checks the stored shop
  (needs `firebase deploy --only firestore:rules`); R-129 one rating reward per
  job; R-130 a photo whose number comes late is not sent; R-131 waiting bills
  wait for stock and products to load; R-132 bonus and cut lines have a bin
  button (owner's pick); R-133 no late cut on a day with no punch out (owner's
  pick); R-134 the salary card waits for the month's lines; R-135 a failed
  fetch of an old job is tried again.
- **Also (owner, 29 Dec):** repair papers (job card, final bill) no longer print
  the outside labour person's name.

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
- **Fixed:** 29 Dec 2026. The app counts the labels still on their way and lets go of the printer only when the last one is out, or gave up. Tested in `shop_print_server_test.dart` with a pretend printer; not yet tried on a real one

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
- **Fixed:** 29 Dec 2026. The app counts the labels still on their way and lets go of the printer only when the last one is out, or gave up. Tested in `shop_print_server_test.dart` with a pretend printer; not yet tried on a real one

### R-137: the sticker editor would not scroll after opening Design 2 or 3
- **Found:** 28 December 2026, by the owner, on the repair sticker.
- **Where:** Settings › Sticker label design, the editor
  (`lib/ui/screens/settings/sticker_editor.dart`).
- **Steps:** open the repair sticker, tap Design 2 or Design 3, swipe up on the
  sticker to see the rest of the page.
- **Seen:** the page did not move; the part under the finger (the barcode)
  moved instead, onto the fault text, and the design showed "Not saved".
- **Should be:** the page scrolls; a part moves only after it is tapped.
- **Cause:** any part under the finger took the swipe. The ready designs fill
  the whole sticker with parts, so the sticker had no place left to scroll
  from.
- **Harm:** blocks work (the rest of the editor could not be reached).
- **Fixed:** 28 December 2026. Only the picked part (or its corners) takes a
  swipe; any other part scrolls the page until it is tapped. Tested by
  `test/ui/sticker_editor_test.dart` ("a swipe on a part that is not picked
  scrolls the page"); `test/data/sticker_kinds_test.dart` checks no part of a
  ready design sits on another.

### R-136: the sticker printed from the test buttons but not from the record pages
- **Found:** 24 Dec 2026, reported by the shop through the owner ("works in test print", not from the repair page or Buy phone's Save & print)
- **Where:** repair page and phone page (Print sticker), Buy phone (Save & print label), product page, labels list (`lib/ui/widgets/record_label.dart`, `firestore_label_repository.dart`, `firestore_second_hand_repository.dart` `attachLabel`, `system_print_server.dart`)
- **Seen:** "Printing…" and then nothing came out and nothing was said. The printer code had not changed since 19 Dec. A test print needs no sticker number; a page print first gets one from the label registry, and on the repair page and in Buy phone a failure there was thrown away. Buy phone also stayed open on a phone that was already saved.
- **Cause (from the code; the phone's own screen was not seen):** any of these stopped the page print without a word: no internet and no numbers kept on the phone; Save & print on a slow line, where the phone just saved was not on the server yet so the step that puts the number on it found nothing; a reprint whose label the server did not have yet. A slow counter step, or a slow ask for the shop's phone number or logo, also kept "Printing…" up for a long time.
- **Fixed:** 24 Dec 2026. All five pages print a record's sticker through one shared step that never fails silently: what went wrong is said. The reprint count no longer holds up or stops the sticker. A phone saved a moment ago gets its number on the phone's own copy. After 6 seconds waiting for the counter a number kept on the phone is used. The shop's phone number and logo are waited for 4 seconds at most. Tests: `service_test.dart` (a number that cannot be given is said; a failed reprint count still prints), `purchase_form_test.dart` (Save & print with no number), `server_within_test.dart`, `sticker_kinds_test.dart` (phone number and logo that never come). **Not tried on a phone.**
- **Again 28 Dec 2026** (owner: test print works, printing from a phone's page does not, on the newest build; the phone's message was not seen): nothing in printing had changed since build 355. A page print still asked the server things a test print never does. Now a phone, product or repair that already has its sticker number prints it at once with nothing asked of the server (the reprint is counted after); putting a new number on a phone or product waits 6 seconds at most for the server, then goes on the phone's copy; looking for an old label waits 6 seconds at most, then the phone's copy is asked. A sticker that did not print is said until it is closed (X), on every page that prints one. Tests: `service_test.dart` (a job with its number prints again with no number asked; a failed sticker's message stays). **Not tried on a phone.**
- **Again 28 Dec 2026, build 363** (owner's picture: a phone's page, "Printing…" spinning with no end, Bluetooth on, mobile data at 0 KB/s; Cancel said nothing): a phone with no sticker number yet waits for the shop's counter, and with no number kept on the phone and no working internet that wait had no end. Now: the counter is waited for 15 seconds at most, then the page says the phone needs internet for a new sticker number; the number step as a whole is cut at 30 seconds and the printer at 60, so "Printing…" always ends with a reason that stays on screen; Cancel says "Printing stopped" on every page; numbers for printing offline are taken again each time the phone comes back online, not only when the app opens. Tests: `service_test.dart` (a number that never comes; Cancel says it stopped). **Not tried on a phone.**
- **Again 28 Dec 2026, a 50 x 30 sticker** (owner's photo: the right side cut off, "speaker lo" and "17/12/202", with blank room on the left; the owner: the printer prints 50 mm): the Seznik Josh was sent rows 48 mm wide and the picture moved 2 mm right, so 3 mm fell off the right. Now the Josh gets the design at its real width: rows of 50 mm (or the picture's width when wider), told so in its start, from the left edge, no move right. Other ESC/POS printers have a 48 mm head (the PSF-20 included): a design wider than that is shrunk evenly to fit, never cut. Test print and page prints alike. Tests: `sticker_render_test.dart`, `shop_print_server_test.dart`. **Not tried on a phone.**
- **Again 28 Dec 2026, build 372** (owner on a call: a record with a sticker number prints at once; one with no number keeps spinning; Cancel, then print again, and it prints): a first print still asked the server three things before the sticker (the counter, the number on the phone's record, the label list), and on the shop's line each could take seconds. Now a first print uses a number this phone keeps (asking the counter only when it keeps none), puts it on the phone or product's own copy and in the label list at once, and sends both to the server afterwards; a phone or product is not looked up on the server first (its own number says whether it has one). A shop phone number or logo that could not be fetched is not waited for again for 5 minutes. Tests: `mint_label_number_test.dart`. **Not tried on a phone.**

- **Again 28 Dec 2026, build 374** (owner: still stuck on a first print; "sometimes print and sometimes don't", a sticker with a number prints fine; Bluetooth off or no printer chosen is said on the pages): three causes, from the code (the phone's own screen and log were not seen). (1) The numbers each phone keeps for first prints were fetched once when the app opened, by a server step with no time limit; on a slow line it could hang, and a "busy" flag then stopped every later fetch until the app was closed. With none kept, every first print waited up to 15 s for the shop's counter and printed or not depending on the line. (2) A printer that dropped the Bluetooth link (asleep, switched off) still looked connected, so the sticker went into a dead link. (3) A connect or write the printer never answered held the phone's one printer line, so the next print waited behind it after the 45 s limit. **Fixed:** the fetch has a 20 s limit and is tried again every 30 s until the phone holds 20 numbers (`label_reserve.dart`); a dropped link is noticed and the next print connects again; a print past its limit cuts the link at once and sends nothing more, so no late copy comes out (`MainActivity.kt`, `bluetooth_label_printer.dart`). Tests: `label_reserve_test.dart`, `shop_print_server_test.dart`. Not tried on a phone.

### R-138: a sticker or paper design saved on one phone came back as it was
- **Found:** 28 Dec 2026, the owner ("the design reset after updating")
- **Where:** Settings, sticker label design and paper designs (`print_look_store.dart`, `setPrintLooks`)
- **Cause (from the code):** every change to any design sent that phone's whole copy of every design to the shop, replacing what was there. A phone whose copy was old or not loaded yet (just opened, just updated, slow line) put back the designs as it last knew them, wiping another phone's saved ones.
- **Fixed:** 28 Dec 2026. A change sends only the design it changed; the shop keeps every other one as it is. The whole copy goes up only once, to a shop that has none. Test: `print_look_merge_test.dart`. Not tried on a phone.
- **Not checked:** the shop's saved designs on the server (no access from here).

### R-139: staff cannot pick a label printer (found while fixing R-136)
- **Found:** 28 Dec 2026
- **Where:** a record page's Print sticker on a phone with no printer chosen says "Pick one in Settings"; since 25 Dec Settings is for the owner only, so a staff phone cannot pick one.
- **Fixed:** 28 Dec 2026 (owner saw the Before/After and said "All of them"): a printer row on top of the Print sticker sheet opens the same paired-printer list as Settings, or asks the phone to turn Bluetooth on. Test: `print_sheet_printer_test.dart`. Not tried on a phone.

### R-140: a phone's first kept numbers may start below labels already filed
- **Found:** 28 Dec 2026, reading the code
- **Where:** `firestore_label_repository.dart`, the first fetch of kept numbers when the app opens
- **Cause:** it runs before the label list has loaded, so the lowest allowed number is 26001 and not "above every filed label". Harmless while the shop's counter is above every filed label (the usual case); a shop whose registry was imported with no counter could be given numbers already used.
- **Fixed:** 30 Dec 2026: before a phone takes its numbers it asks the server for the highest label filed and starts above it. No test of its own (the step needs the real server); the tests of the kept numbers pass.

### R-42 to R-97: the form-by-form bug review of 23 December 2026 (owner: "Fix all 56")
- **Found:** 23 Dec 2026, a review of every form, the owner asked for the fixes
- **Tested:** analyze and every test in CI; new tests for each money and data fix. Not tried on a phone yet.
- **Every form:** a bill's Complete is no longer cut off at 20 s while it still goes on (it could make the bill twice); a repair saved again after "Not confirmed" is the same job with the same advance; a double tap on product Save, Give advance or Mark paid writes once.
- **Bill:** Keep as draft keeps a bill waiting for internet in the queue; a hand-typed line discount and a changed or deleted group come back right on a kept draft (R-41 rest); a whole-bill % or agreed price follows the lines, rupees are capped and said, a ₹0 bill is asked about; Other item needs a name and a price; the wallet amount empties when the customer changes; a scanned phone that cannot be sold says why; a draft prints the phone's IMEI as it is now; a waiting bill that failed shows "Not finished" with the reason; Finance starts at the company used last; a Card draft keeps its card; the line editor changes the quantity; ₹/% switch empties the number; the group line shows only the group's part; one rating request per tap.
- **Repair:** Edit closed with Back comes back when Edit is opened again; changing only Cash to UPI moves the money; the hand-over writes the price with its discount, and checks the outside cost first; the Cash/UPI split boxes are money boxes; a lowered advance asks how it went back; paying another outside person does not move the job; costs are no longer written back from an old copy; another lock type clears the code; a warranty return may have a ₹0 estimate; picking a technician clears "Nobody on this job"; every phone of a visit gets the print/WhatsApp sheet.
- **Buy phone:** "Buy another from this seller" on a later day is dated today and signed again; Change seller clears the first seller's ID photos, tick and signature; "Add to selling price" only with a price set, and not for staff; Next says what is wrong on the seller card; an ID kind with no number is not an ID; Start fresh clears the last seller's card text and pay way; a price emptied on purpose stays empty; Set the price works on old phones; a cleared repair-customer link stays cleared; on edit a price below what was paid is refused; the drafts list needs no selling price; a failed new-customer save does not stay on "Saving…"; the thank-you says what is still owed; an edit writes no draft.
- **Expense:** Again? leaves out salary, advances, staff rewards and wallet refunds.
- **Suppliers:** paid now is dated with the purchase; the new purchase sheet asks before closing; pay errors in the shop's language.
- **Customers:** a hidden customer's number is offered (and brought back) instead of a dead end; Import contacts skips second numbers and hidden customers, and a failed save is said; a pre-filled customer or enquiry form no longer writes over another kept draft; a new customer half typed on the bill comes back after a step change.
- **Tasks:** a new task starts with the person signed in, no "Unassigned".
- **Attendance and salary:** per-minute cut, late fine and overtime save as typed and on leaving; bonus/deduction lines are kept when added; advance, month and their expenses are written together.
- **Settings:** Wallet points, Card charge and discounts say a failed save; a discount cannot take another's name; those pages wait for the settings before filling.
- **Ratings:** two phones paying a reward at the same moment cannot pay it twice; old ratings keep earning after many reward changes.
- **Reports:** the line and Day by day cover the whole range; a day still to come cannot be picked; money given back shows under the payment ring.
- **Owner decided (23 Dec):** "Seller agreed to the declaration" stays not required to save ("Leave it as it is").

### R-41: on a kept draft, taking the group discount off leaves its money off the items
- **Found:** 23 Dec 2026, building the new discount line; shown by a trial test
- **Where:** New sale, a draft kept with Family, Friends or Regular on, opened again (`_ownDiscount` in `sale_form_sheet.dart`)
- **Steps:** keep a ₹1,000 item with Family 10% as a draft, open it, take Family off
- **Seen:** the total stays ₹900. Changing to a smaller group also keeps the old amount
- **Should be:** ₹1,000 again
- **Cause:** opening the draft takes the group's money for a discount typed by hand on each item, which a group change never wipes. Older than the new look: "None" did the same
- **Harm:** money (the item sells for less than meant); the lower price is in sight on the item
- **Fixed:** 23 Dec 2026. A line that holds just the group's percent is no longer taken for one typed by hand, on opening a draft or when only an item's price is changed. A draft whose group percent was changed in Settings since keeps its old amount. Two tests in `sales_test.dart`

### R-39: hide the phone's own three buttons while the app is open (owner's ask, not a bug)
- **Asked:** 23 Dec 2026, by the owner
- **Where:** every page, the grey bar at the very bottom (recent apps, home, back)
- **Should be (owner):** hidden while the app is used
- **How:** Android lets an app hide them (`SystemUiMode.manual`, only the top bar kept). A swipe up from the bottom edge brings them back; the app hides them again after
- **When building, check:** the app's own bottom bar and buttons sit right at the new bottom; the keyboard, dialogs, the camera and coming back from another app do not bring the bar back for good; every page and form can still be left with its own arrow or ✕, as there is no Back button in sight; phones that use swipes instead of the buttons
- **Harm:** looks only
- **Done:** 23 Dec 2026, in `MainActivity.kt`, each time the app comes to the front. Not tried on a phone yet

### R-38: two yellow lines under the number on the message button
- **Found:** 23 Dec 2026, looking at the owner's phone (build 320)
- **Where:** the round green message button over the pages with the bottom bar (`assistant_bubble.dart`, the red number)
- **Seen:** the number has two small yellow lines under it. On the right side the button also covers the end of a phone's name on the list
- **Should be:** a plain white number. Where the button should sit is the owner's to say
- **Cause:** the number is drawn with no `Material` over it, so Flutter's "no style" yellow underline shows
- **Harm:** looks only
- **Fixed:** 23 Dec 2026. Where the button sits is unchanged

### R-37: a tap effect flashes when a step at the top of a form is tapped
- **Found:** 23 Dec 2026, by the owner (build 320)
- **Where:** the steps bar at the top of Buy phone, the repair form and New sale (`FormStepBar`, `form_steps.dart`)
- **Steps:** tap Phone, Condition, Money or any other step
- **Seen:** the step opens, which is right, but a tapping effect shows on it
- **Should be (owner):** no such effect. Moving to any step by a tap stays as it is
- **Cause:** the step is an `InkWell`, which draws the app's green wave (`green_wave.dart`, set for every tap in `app_theme.dart`). The owner liked the wave on cards; only the steps bar loses it
- **Harm:** looks only
- **Fixed:** 23 Dec 2026, on every form with the steps bar

### R-30: taking back an old salary payment may leave its expense behind
- **Found:** 22 Dec 2026, joining the staff reward wallet; found by reading the code
- **Where:** Salary card, removing an advance or a paid month (`delete` in `firestore_expense_repository.dart`)
- **Steps:** remove a salary payment whose expense is too old to be in the loaded list
- **Seen:** not seen on a phone. The app looks in the loaded list to know which folder the expense is in. When it is not there, it deletes from the wrong folder, and nothing says so
- **Should be:** the expense goes too
- **Cause:** as above. The reward payments do not have this: they are removed by their id
- **Harm:** money (Money out stays too high)
- **Fixed:** 23 Dec 2026. The expense of a payment is deleted from both places it can be. No test: there is no Firestore in the tests

### R-40: the bill step had three discounts in three places (owner's ask, not a bug)
- **Asked:** 23 Dec 2026, by the owner: small marks for Edit and Change on the customer, the item's pencil over its bin, and a better discount
- **Done:** one "Add discount" line closes the items card. It opens one box: the shop's groups, each with what comes off and the new total, and "Your own amount" in rupees, percent or as the final price. The price before is struck through on the item and in the bottom bar. ✕ takes the discount off. The person allowed to see cost is told the profit left
- **Tested:** `sales_test.dart` (each kind and changing between them, closing without a pick, final price empty / too high / right, profit hidden from staff and with an unknown cost, an old bill with both kinds, 360 px in three languages)

### R-36: "Paid by" mixes ways to pay with finance companies
- **Found:** 23 Dec 2026, by the owner (build 320)
- **Where:** New sale > Payment > Paid by
- **Seen:** Cash, UPI, Card and Split sit in one row with the finance companies, and the companies run off the edge of the screen
- **Picked by the owner, 23 Dec 2026: look C, "It's perfect"** (artifact "Paid by, three looks"):
  - The row is Cash, UPI, Card, Split, Finance
  - Finance shows one "Finance company" box under it. Typing in the box searches the companies; the arrow on its right opens the whole list (owner, 23 Dec)
  - A normal sale shows only the row, no company box
  - The drawing also has a new line in the price box, "<company> pays ₹...": shown to the owner, not answered yet
  - What is saved on the bill stays the same (the company's name as the method); old bills and drafts on finance open with Finance and their company picked
- **Harm:** confusing
- **Fixed:** 23 Dec 2026 (owner: "we can build it now"), not pushed yet: New sale has look C (`search_dropdown.dart`). Finance starts at the first company, or the one picked before on the same form. The line "<company> pays" is in the price box. Tests: `sales_test.dart`

### R-35: a finance sale with the whole bill typed as the down payment says nothing
- **Found:** 23 Dec 2026, with the owner (build 320)
- **Where:** New sale > Payment, Paid by a finance company, Down payment at the counter
- **Steps:** type the full amount of the bill as the down payment
- **Seen:** the finance company's part becomes ₹0, and the bill can still be completed as a finance sale with nothing said
- **Should be (owner: "maybe we can add something like that"; the exact way is not decided):** idea: say under the box that the company pays ₹0 and offer to change Paid by to how the customer paid. Tell, do not block
- **Harm:** confusing; the bill says finance when there is none
- **Fixed:** 23 Dec 2026 (owner: "we can build it now"), not pushed yet: a line under the box says the company pays ₹0 and to change Paid by. The sale is not stopped. Tests: `sales_test.dart`

### R-34: "Worth a look" on the Payment step reads like a warning
- **Found:** 23 Dec 2026, by the owner (build 320)
- **Where:** New sale > Payment, the grey box over Notes, "Financed through ...: recorded as fully paid, and it will not appear in Due Payments"
- **Should be (owner):** it is a note, not a warning, so it should look and read like one. The same box also shows money left on a bill and money to give back
- **Decided by the owner, 23 Dec 2026:**
  - No grey box and no dot in front, no "Worth a look" heading
  - The words "<company> pays the rest. The customer owes nothing." as one plain line under the Down payment box
  - "Empty means no down payment — the financier pays it all" leaves the page and goes behind an ⓘ right after the name "Down payment at the counter", not inside the box (owner, 23 Dec, after seeing the drawing)
  - Still to place when fixing: the same grey box also says money left on a bill, and money to give back, on other sales. Keep those words, in the same plain look
- **Harm:** looks only
- **Fixed:** 23 Dec 2026 (owner: "we can build it now"), not pushed yet: no grey box, dot or heading. The line is under the down payment, the ⓘ right after its name. The other forms and pages with the same box have plain lines too (`plain_notes.dart`). Tests: `sales_test.dart`

### R-33: a bill can be saved with "Nobody" under Taken by, so its rating belongs to no one
- **Found:** 23 Dec 2026, asked by the owner (build 320)
- **Where:** New sale > Payment > Taken by; the same choice is on a repair's technician
- **Seen:** the link still works and the shop's average counts the stars, but they sit under nobody on the Ratings page and nobody earns a reward
- **Also (read in the code, not tried):** a draft kept with "Nobody" opens again with the signed-in person picked
- **Should be (owner, 23 Dec 2026: "just remove it from each page"):** no "Nobody" to pick anywhere: sale, repair form, changing the technician on a repair, sending a phone to repair, enquiry. All five use one picker (`technician_picker.dart`). A new record starts with the person signed in; check each of the five does
- **When fixing:** an old record with nobody on it must still open, with nobody picked, and must not be given a name by itself. An outside person can still be picked, and changed to a staff member
- **Harm:** confusing; a staff member can miss a reward
- **Fixed:** 23 Dec 2026 (owner: "we can build it now"), not pushed yet: "Nobody" is gone from the shared picker, so from all five pages. Tests: `service_test.dart`

### R-32: the finance part of a sale's Payment step is cramped and uneven
- **Found:** 23 Dec 2026, looking at the real app with the owner (build 320)
- **Where:** New sale > Payment, Paid by a finance company
- **Seen:**
  - "Loan / App No" sits tight under "Financed by ...: amount", with no space
  - "Loan / App No" starts further right than the other headings
  - "This bill puts ₹0 on their wallet" shows though nothing goes to the wallet
- **Should be:** even space, headings on one line down the left (owner, 23 Dec: fix the look). The wallet line only when there is an amount
- **Cause:** not known yet
- **Harm:** looks only
- **Fixed:** 23 Dec 2026 (owner: "we can build it now"), not pushed yet: even spaces, all names start on one line down the left; the wallet line is hidden at ₹0. Also: what the company pays now takes off money used from the wallet, which it did not before. Tests: `sales_test.dart`

### R-31: the sale form listed the oldest phone first
- **Found:** 23 Dec 2026, by the owner, on the real app
- **Where:** New sale > Phone; also the products there, the parts list of a repair, and phones on a customer's page
- **Seen:** the newest phone was at the bottom. On the Mobiles page it is on top
- **Should be:** the newest on top wherever phones are listed
- **Cause:** those lists showed the order the server sent, with no sorting
- **Harm:** confusing
- **Fixed:** 23 Dec 2026, asked for by the owner. One shared order for all of them (`phonesNewestFirst`, `productsNewestFirst`). Tests: `stock_list_test.dart`, `sales_test.dart`, `export_csv_test.dart`

### R-27: the arrow at the top of the sticker editor may close it without asking
- **Found:** 22 Dec 2026, while making Bill and print details ask before leaving
- **Where:** Settings > Sticker label design > a sticker; the shell's back arrow (`app_shell.dart`, `_back`)
- **Steps:** change a sticker, do not save, tap the arrow at the top left (not the phone's own Back)
- **Seen:** not tried on a phone. Read in the code: the arrow calls `context.pop()` or `context.go(...)`, which do not ask the page's `PopScope`, so "Leave without saving?" is skipped. The phone's own Back does ask
- **Should be:** the arrow asks the same question as Back
- **Cause:** a guess: go_router's `pop` and `go` close the page directly, without the page's guard
- **Harm:** lost work
- **Fixed:** 22 Dec 2026 (owner: "Fix it"). The arrow now asks the page on top first when that page holds Back for itself, so the sticker editor asks "Leave without saving?"; every other page goes where the arrow always took it. Throw away now closes after one question (it could ask twice). Test: `navigation_test.dart`, "the arrow at the top asks before closing a sticker". Not tried on a phone

### R-26: a day with only a punch in counts as a full day worked, and on a weekly off as an extra paid day
- **Found:** 22 Dec 2026, redesigning the month page (owner's screenshot, 8 Dec)
- **Where:** `day_sheet.dart` (`monthSummary`), `salary.dart` (`calculateSalary`, `offsWorked`)
- **Steps:** a request for a punch in at 1:07 AM is approved on a weekly off; no punch out is ever added
- **Seen:** the day shows 0.0 h and "Open: no punch out", but Days worked counts it as 1, and a monthly salary adds a day's pay for a weekly off worked
- **Should be:** the owner's choice (not changed yet): count it only once a punch out is added, or count it and keep the warning
- **Cause:** an open day counts as present by design ("an open day counts as a day, flagged", salary_test); a weekly off that is present is paid as an extra day
- **Harm:** money (a day paid for no hours until the owner settles it; the salary card does say to settle open days first)
- **Fixed:** 22 Dec 2026, owner's choice: a day left open is not paid until its punch out is added, and at closing time the app punches out by itself when the punch in was part of the shop's day (a working day, not more than 2 hours before opening, before closing). Tested in test/domain/auto_out_test.dart.

### R-24: two Add buttons on the owner's Tasks page
- **Found:** 22 Dec 2026, owner's screenshot (app 26x)
- **Where:** Tasks (`/admin/tasks`), `task_list_screen.dart`, `app_shell.dart`
- **Steps:** open More > Tasks with at least one task
- **Seen:** the page's own "Add task" stood right over the green +, and covered the Done button of the last job. The + opened the menu.
- **Should be:** one Add, as on Expenses, Products, Customers and the rest: the + adds a task
- **Cause:** Tasks was left off the list of pages whose + is their own Add (20 Dec)
- **Harm:** confusing; the last job's Done was hard to press
- **Fixed:** 22 Dec 2026. On the owner's Tasks page the + opens a new task and the page's own Add task is gone. A staff member's My Tasks keeps the menu (staff do not add tasks). Tests in `navigation_test.dart`. Not tried on a phone yet.

### R-23: an empty band over the bottom bar on pages under More
- **Found:** 22 Dec 2026, owner's screenshot of More
- **Where:** every page with the + and a title bar (More, Expenses, Tasks, Reports, Settings…), `app_shell.dart`
- **Steps:** open More
- **Seen:** the list stopped at Labels with a white strip under it, the height of the +, down to the bar
- **Should be:** the page goes down to the bar and scrolls under the +
- **Cause:** the shell kept a band as tall as the + clear at the foot of the page, so the page ended above it
- **Harm:** looks only (the page looked cut off)
- **Fixed:** 22 Dec 2026. The page goes down to the bar; each list adds the +'s room after its last row (`plus_room.dart`), so that row can still be scrolled clear of the +. A sheet opened from the page does not get that room. Tests in `navigation_test.dart`. Not tried on a phone yet. The Ratings page (built at the same time) still needs the same one line.

### R-14: the seller box jumps when tapped, and the keyboard shuts on "Add as a new customer"
- **Found:** 22 Dec 2026, owner filling Buy phone on the phone (app 259)
- **Where:** every search box inside Buy phone and the repair form (seller, customer, brand); `typing_to_top.dart`, `smart_autocomplete.dart`
- **Steps:** tap the Seller box; type a name and pick it; or type a new name and tap "Add ... as a new customer"
- **Seen:** on a tap the form went up, came back down, and went up again (seen frame by frame in a screen recording). On "Add", the keyboard closed and opened again, and sometimes stayed shut with the cursor nowhere.
- **Should be:** the box goes up once and stays; on Add the keyboard changes to numbers and the cursor stays in the number box
- **Cause:** three things moved the same form: the form's own helper, the search box's helper, and Flutter's text box. The helper also made its empty room at the bottom smaller for a frame. On Add, the search box let go of the cursor one frame before the number box took it.
- **Harm:** confusing (looks broken), and lost typing on Add
- **Fixed 22 Dec 2026 (not committed yet):** inside a form with the helper, only the helper moves it; the room only grows while the keyboard is up; a keyboard swap keeps the room a moment; the search box lets go of the cursor only if nothing took it. Test "tapping the seller box moves the form one way only" fails on the old code (it went to 396, then back to 199). Tried on the owner's phone (Shop TEST) by screen recording: one move up, picking goes down once, Add keeps the keyboard and the cursor.

### R-13: a message with "Open" never goes away and covers the bottom buttons
- **Found:** 21 Dec 2026, trying the selling-price-later rule on the owner's phone
- **Where:** after Buy phone with "Send to repair" ("Saved ...", "Sent to Repairs"), Repair done ("Tick the checklist on its repair first")
- **Steps:** buy a phone with "Send to repair after saving" on, then open the phone's page
- **Seen:** the message with an "Open" button stays on screen and sits over the page's main button (Repair done / More). Tapping that spot taps the message. It only goes when swiped down or when Open is tapped.
- **Should be:** it goes away by itself after a few seconds, as other messages do
- **Cause:** Flutter keeps a message that has a button (`persist` is true when there is an action) until it is closed
- **Harm:** blocks work
- **Fixed 21 Dec 2026:** all 8 messages with a button in the app say `persist: false`. `test/ui/snack_bar_goes_away_test.dart` fails if a new one forgets, and checks the message goes. Tried on the owner's phone: "Saved ... Open" goes by itself.

### R-9: Buy phone step 1: the ID card details box cannot be opened again
- **Found:** 21 Dec 2026, owner trying Buy phone on the phone
- **Where:** Buy phone, step 1 (Seller), the box with the details read from the ID card
- **Steps:** read an ID card, then tap the box's close (into) button.
- **Seen:** the box closes and there is no way to open it again. The "12/12"
  count stays on screen even after the box is closed.
- **Should be:** a way to open the box again. The count hides (or matches) when
  the box is closed.
- **Cause:** not known yet
- **Harm:** blocks work (the read details can't be checked again)
- **Fixed (21 Dec, not committed yet):** the card's title is a fold button
  (arrow down/up), and in Buy phone the ✕ only folds it (owner's pick), so it
  can always be opened again. The customer form's ✕ still clears saved ID
  details from the record. The "12/12" count shows only while the number is typed
  and not full (`id_details_editor.dart`, `id_proof_field.dart`; the customer
  form gets the same). Tests in `id_details_and_close_test.dart` and
  `id_proof_field_test.dart`.

### R-10: picking an option does not move on, and tapping it again does not unpick it
- **Found:** 21 Dec 2026, owner trying Buy phone on the phone
- **Where:** Buy phone, step 2 (Phone), the brand list; the same in every box
  that has a row of options
- **Steps:** tap a brand in the list under the brand box. Then tap the same brand again.
- **Seen:** the cursor stays; it does not go to the next box. Tapping the same
  brand again leaves it picked.
- **Should be:** a pick moves on to the next box, as typing and pressing Next
  does. Tapping the picked option again unpicks it. Same rule for every box with
  options, app-wide.
- **Cause:** not known yet
- **Harm:** confusing (slower filling)
- **Fixed (21 Dec, not committed yet):** in the shared `PickRow` (every form):
  a tap on the picked one empties it; a pick made while typing in the box
  above moves to the next box below on the same page. Rows with their own
  find box (lock, supplier, outside person) do not move the cursor. Test in
  `purchase_form_test.dart` (brand → model).

### R-11: Sign step: "Tap to sign" opens an old-style screen, and two buttons do the same thing
- **Found:** 21 Dec 2026, owner trying Buy phone on the phone
- **Where:** Buy phone, step 6 (Sign)
- **Steps:** tap "Tap to sign", then go back and tap "Sign full screen".
- **Seen:** "Tap to sign" opens a new screen that still has the old look. Both
  buttons open the same signing.
- **Should be:** one way to sign, in the new look. (Which button stays: ask the
  owner. Never remove a button without the owner's word.)
- **Cause:** not known yet
- **Harm:** confusing
- **Fixed (21 Dec, not committed yet):** the owner picked canvas "Sign A":
  the box is the one way in ("Sign full screen" is gone), and the signing
  page has the new look: title and close button on top, green Done at the
  bottom. Tests in `signature_field_test.dart`.

### R-12: step 3 has two boxes for "Accessories included"
- **Found:** 21 Dec 2026, owner trying Buy phone on the phone
- **Where:** Buy phone, step 3 (Condition), accessories
- **Steps:** open step 3 and look at accessories.
- **Seen:** a separate "type to find" box above the accessories box.
- **Should be:** no separate find box; the accessories box itself narrows the
  choices as you type, like the other boxes.
- **Cause:** the find box over long rows (7f59508) adds its own box here
  (a guess)
- **Harm:** looks only
- **Fixed (21 Dec, not committed yet):** the accessories row has no find box
  of its own; the word typed after the last comma narrows the row, and a tap
  on a match finishes that word ("cha" → Charger). Other typed words stay.

### R-8: after picking a seller, Buy phone stayed scrolled up
- **Found:** 21 December 2026, by the owner on their phone.
- **Where:** `lib/ui/widgets/smart_autocomplete.dart` (the shared search box
  used by every customer, supplier and product search).
- **Steps:** Buy phone, tap the seller box, type a name, pick it.
- **Seen:** the form stayed where typing had moved it: the seller card's top
  was cut off, and "Who sold it to you?" was out of sight.
- **Should be:** after the pick the form goes back to where it was.
- **Cause:** the box moved the form up for typing and never moved it back.
- **Fixed:** 21 December 2026, on the owner's word: the box remembers where
  the form was and goes back there after a pick or an Add. Tested by "buy
  form, seller step: after a pick the form goes back…" in
  `test/ui/keyboard_lists_test.dart`, and on the owner's phone.

### R-7: the name over a box moved up for the keyboard was cut off
- **Found:** 21 December 2026, on the owner's phone: Buy phone, typing in the
  seller box, "Seller *" was half hidden at the top.
- **Where:** `lib/ui/widgets/typing_to_top.dart` and
  `lib/ui/widgets/smart_autocomplete.dart`: both moved the box itself to 8
  points from the top, with no room for its name line.
- **Fixed:** 21 December 2026, on the owner's word: both leave
  `kRoomAboveBox` (40) above the box. Tested by "buy form, seller step: the box
  moved up for the keyboard still shows its name above it" in
  `test/ui/keyboard_lists_test.dart`, and on the owner's phone (Buy phone and
  New repair).

### R-6: an empty gap between Save and the keyboard in form sheets
- **Found:** 21 December 2026, on the owner's phone (Shop TEST), after the
  join with GitHub.
- **Where:** `lib/ui/screens/customers/customer_form_sheet.dart` (the Save
  bar). The same setup is in `task_form_sheet.dart`, `product_form_sheet.dart`,
  `enquiry_form_sheet.dart` and `hand_over_page.dart`, not tried yet.
- **Steps:** Buy phone, pick a seller, tap Edit, tap Address and type.
- **Seen:** Save floats up with an empty white gap under it, above the
  keyboard. Only one box shows to type in.
- **Should be:** Save sits right on the keyboard, so more boxes show.
- **Cause:** the Save bar keeps room for the phone's own bottom buttons even
  while the keyboard covers them. Tried on the phone: telling it to leave that
  room only when the keyboard is down puts Save right on the keyboard.
- **Harm:** looks wrong; less room to see what is typed.
- **Fixed:** 21 December 2026, on the owner's word, in every form at once:
  the shared `BarSafeArea` (`lib/ui/widgets/bar_safe_area.dart`) is used by
  the customer, task, product, enquiry, expense and hand-over Save bars and by
  `FormFooter` (repair, sale, Buy phone). Tested by "add a customer form: with
  the keyboard up, Save sits right on it…" in `test/ui/keyboard_lists_test.dart`,
  and on the owner's phone.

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
- **Fixed:** not seen since. The GitHub builds on 20 and 21 December passed
  (the last one on 21 December, for `4d29a9e`). Fixed by later work on
  GitHub; the exact change is not known.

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
