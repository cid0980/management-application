# Field map: every form field, where it is saved, where it shows

Written 19 December 2026 from a read of the code at commit `703e4c5`.
Keep it up to date: **when you add or change a form field, change its row
here in the same commit**, and check every page in its "Shows on" column.

How to read a row:

- **Saved as** is the model field, which is also the Firestore key under
  `shops/{shopId}/<collection>` unless the model's `toMap` says otherwise.
  Check `toMap` before relying on an exact key.
- **Shows on** lists the pages that display the value.
- **Status** is `OK` when the field is saved, read back, loaded again when
  the form is edited, and shown where a shop owner would look. Anything else
  is `BROKEN` with a number. The numbers match the list at the end of this
  file.

Collections (see `lib/data/firestore_paths.dart`): `service_orders`,
`sales`, `second_hand_mobiles`, `customers`, `products`, `enquiries`,
`expenses`, `supplierPurchases`, `tasks`, `members`, `settings/options`,
`salaryAdvances`, `salaryMonths`, `punches`, `payRates`. Ratings are in the
top-level `ratings` collection.

Google picture (`members/<uid>.photoUrl`, no form): written by the app when a
person signs in with Google. Shows on Home (top corner), More, My profile,
Staff, Attendance, Tasks and Ratings, in place of the letters. `OK`; needs the
rule in `firestore.rules` to be live before the others in the shop see it.

## Repairs (`service_orders`)

Forms: `lib/ui/screens/service/service_form_sheet.dart` (new and edit),
`hand_over_page.dart`, and the Costs and Pay sheets on
`service_detail_screen.dart`. Model: `lib/domain/service/service_order.dart`.

| Field | Saved as | Shows on | Status |
|---|---|---|---|
| Customer name, phone | `customerName`, `customerPhone` | repair details, repair list, customer page, job sheet, bill | OK |
| Customer link | `customerId` | customer page lists the repair; repair details (the customer's name opens their page) | OK |
| Customer address | `customerAddress` | repair details, job sheet, bill | OK (R4 fixed: loaded back on edit and from the same visit) |
| Brand, model, "model not sure" | `brand`, `model`, `modelNotSure` | details, list, job sheet | OK |
| IMEI | `imei` | details, job sheet, search | OK |
| RAM, storage, serial (laptop check) | `ram`, `storage`, `serial`, `checkupId` | repair details (device), job sheet, repair bill | OK (R5 fixed) |
| Condition, front/back photo, photos | `condition`, `frontPhoto`, `backPhoto`, `photos` | details | OK; at least one photo is a must on a new repair, any side (29 Dec 2026); camera or gallery (several at once), also from the gallery button inside the camera |
| Lock type and value | `lockType`, `lockValue` | details, job sheet | OK; only PIN, Pattern, Password are offered since 29 Dec; nothing picked is saved as None; an old repair keeps its own |
| Accessories, complaints, complaint notes | `accessories`, `complaints`, `complaintNotes` | details, list, job sheet | OK |
| Estimated price, advance, advance method | `estimatedPrice`, `advancePaid`, `advanceMethod`, `payments` | details, job sheet, cash book | OK; a later advance is taken from the details Money card ("Take advance", `addAdvance`): added to `advancePaid` and one more entry in `payments`. Split (new job only, 22 Dec): the form's `splitCash`/`splitUpi` boxes (kept in the draft, not on the job) save one `payments` entry each, `advancePaid` is their sum and `advanceMethod` is the bigger part (Cash or UPI, never "Split") |
| Technician (staff or outside) | `technician`, `technicianUid`, `assignedAt`, `assignedBy`; outside: `outsideLabourBy` | details Technician fold and card, list card, home, job sheet, repair bill, sticker, stock phone bench card (all through `workedBy`) | OK (R1 fixed: the Technician picker offers "Outside: <name>" on the repair form, details change sheet and send-to-repair; shown everywhere instead of "Nobody yet") |
| Outside labour person | `outsideLabourBy` (name only, no id) | Technician fold and card (everyone), Money card, Outside labour page, list, job sheet, search | OK (R1, R2, R6 fixed) |
| Outside labour cost | `outsideLabourCost` | details Money card, Outside labour page, cash book | OK |
| Outside labour payments | `outsideLabourPayments` | Outside labour page, cash book, Money out | OK |
| Raw material cost, parts used | `rawMaterialCost`, `partsUsed` | details Money card; product page links back | OK |
| Raw material suppliers (owner, 29 Dec) | `rawMaterialFrom` (list of supplier and amount), `rawMaterialSuppliers` (their names, to find the jobs by) | set in the repair form, the hand-over and the Costs sheet (`RawSuppliers`); details Money card (one line each), supplier page (Raw material for repairs), repair search | OK; the cost is their sum; both keys are always written, so taking them off clears them; a list that no longer adds up to the cost (an older app changed it) is not shown; a record only, not in what is owed nor the cash book |
| Status link code (owner, 29 Dec) | `statusToken`, given on the first save (or when a link is first sent for an older job), never changed by an edit | the link in the WhatsApp message after a new repair and in More > Send status link; `repairStatus/{code}`, the public copy the server writes (`functions/status.js`), read by `hosting/status.html` | OK; the shop's own phones have none |
| Why the price changed (30 Dec) | `priceNote` (written '' when empty or when the price is the estimate) | "What is being charged?" (loads back), details Money card, WhatsApp message, the customer's repair page (`priceWas`, `priceNow`, `priceWhy` in `repairStatus`) | OK; not on the printed bill |
| Final price, discount (reason, by), wallet used | `finalPrice`, `discount`, `discountReason`, `discountBy`, `walletUsed` | details, bill, reports (service revenue) | OK |
| Credit and later payments | `creditLeft`, `duePayments` | details, due payments, cash book | OK |
| Paid at pickup in two ways (owner, 22 Dec) | `pickupParts` (list of payments, written only when split) beside `pickupPayment` | hand-over page (Split under How paid: a Cash box, the rest shown as UPI), details Money card (one line per part), final bill (one "Paid at pickup" line per part), cash book, Reports and Home takings (each part under its own method) | OK; written once at the first hand-over; `pickupPayment` keeps the total with the bigger part's method (never "Split"); old jobs have none and read as before; Card is not part of a split, as on an advance |
| Card charge at hand-over (owner, 22 Dec) | `cardCharge`, `cardKind`, `cardChargePct` | hand-over page (Which card?, the charge line, and the amount on the button, only when paid by Card and a rate is set), details Money card (its own line), final bill and visit bill (line under Total Amount, then Total + Card Charge; no GST), cash book (in by Card with the pickup payment) | OK; written once at the first hand-over, 0 and empty when not by card; never in the charge, profit or what is owed; never on an advance |
| Card charge on a repair's advance and on a balance collected later (owner, 22 Dec) | on the payment itself, in `payments` and `duePayments`: `charge`, `cardKind`, `cardChargePct` (written only when there is a charge) | repair form (Which card?, on the advance taken now; on an edit only what was added), Take advance and Collect sheets, details Money card (its own line), job sheet (beside the advance), final and visit bill, cash book, Home takings; on a phone returned unrepaired it goes back with the advance when Settings says so | OK; `advancePaid` and what is owed never have it in; an advance typed lower gives its charge back at the rate it was taken at |
| Received and promised dates | `receivedAt`, `expectedCompletionAt` | details, list | OK |
| Checklist, warranty | `checklist`, `warrantyDays` | details, bill | OK |
| Handed back on a bill (owner, 24 Dec) | `saleId`, `saleNumber` (only when on a bill) | details Money card ("Handed back on bill ...", opens the bill); the bill's repair line opens the repair; the bill holds the money (Due payments, cash book) | OK; written by `complete(saleId:)` when the bill completes (`bill_repairs.dart`), with `finalPrice` = the line after its share of a bill discount and `discount` = what came off; no `pickupPayment`, `creditLeft` or wallet on the job; cleared when the bill is cancelled (`reopenFromBill`); old jobs have none |
| Scan checkup on the hand-over page (owner, 23 Dec) | the same `checklist` ticks; nothing new is saved | hand-over page: ticks the lines whose test passed, says what did not work or was not tested under the line | OK; only ever ticks, never unticks; not tested is never a pass |
| Repair profit | worked out (`realisedProfit`) | details Money card, Reports profit card | OK (R7 fixed: `lib/domain/reports/profit.dart`) |

## Sales and bills (`sales`)

Form: `lib/ui/screens/sales/sale_form_sheet.dart`. Details:
`sale_detail_screen.dart`. Model: `lib/domain/sales/sale.dart`.

| Field | Saved as | Shows on | Status |
|---|---|---|---|
| Customer name, phone | `customerName`, `customerPhone` | bill page, sales list, customer page, printed bill | OK |
| Customer link | `customerId` | customer page, due payments, bill page (name opens the customer) | OK (S5 fixed: a new walk-in is filed before the bill and the bill carries their id; S8: name taps to their page) |
| Walk-in (no customer) | `walkIn` (always written; false on old bills), with `customerName` and `customerPhone` empty | bill form (the customer box left empty; no button), bill page, sales list, printed bill ("Walk-in"), search ("walk"); on no customer page and never in due payments | OK: allowed only paid in full, no second-hand phone or IMEI line, no wallet, not financed (`walkInRefusal` in `sale.dart`) |
| Customer address | `customerAddress` | bill page, printed bill | OK (S3 fixed: loaded back when a draft is reopened; filled from the customer's record when the box is empty) |
| Notes | `notes` | bill page | OK (S4 fixed: Notes box on the payment step; edit keeps notes, collections and refund) |
| Items (description, price, qty, line discount, IMEI, source) | `items` | bill page, printed bill, product page, reports | OK (S8 fixed: rows open the product or second-hand phone) |
| Bill discount (amount, reason, who) | `discount`, `discountReason`, `discountBy` | bill page, printed bill | OK |
| Discount group (e.g. Family) | `discountGroup` | bill form (picked again on edit) | OK (S14 and R-41 fixed; '' when none) |
| Repair line (owner, 24 Dec) | `items[]` with `source: 'repair'`, `recordId` = the job, `paidBefore` = the job's advance | bill form (from the hand-over page's Make the bill, or the new sale's Repair button after the same checks and costs), bill page (row opens the repair; "Advance paid on the repair" in the Bill fold and the Paid list), printed bill (a minus line under the total) | OK; the line is in `total`; the advance (`repairAdvance`, each job's up to its line) is in `amountPaid`, never in `paidBy`; Reports' takings use `goodsTotal` (repair lines out), Home uses `takings` (advance out); profit counts the job, not the line |
| Line discount typed by hand while a group is on (23 Dec) | `items[].ownDiscount` (only while a group is on) | bill form (a kept draft: taking the group off gives exactly this back) | OK; old drafts fall back to the old guess |
| Whole-bill discount kind (23 Dec) | `billDiscountMode` ('', 'percent', 'finalPrice'), `billDiscountValue` | bill form (the % or agreed price follows the lines on a draft) | OK; always written; '' and 0 on old bills, read as rupees |
| Auto-complete problem (23 Dec) | `autoCompleteProblem` | bill list and bill page ("Not finished" tag and the reason) | OK; set when a waiting bill fails to complete by itself; always written, cleared by any save from the form |
| Payment method, amount paid, wallet used | `paymentMethod`, `amountPaid`, `walletUsed` | bill page, cash book | OK |
| Payment split | `paidBy` | bill page, cash book, printed bill | OK (S1: the field is replaced whole on save, {} when nothing paid; S6: bill page counter line is counter money less later collections; S7: printed bill says Credit / each split part / later collections) |
| Card charge (owner, 22 Dec) | `cardCharge`, `cardKind`, `cardChargePct` | bill form (Which card? under Paid by; charge line and To pay in the summary; bottom bar total), bill page (Bill fold and the Paid list), the Bill done box and thank-you message (the amount with it), printed bill (line under Net Total, no GST; the Card payment line includes it), cash book (in by Card, not another bill), cancel (given back when Settings says so) | OK; on the card money kept (`paidBy['Card']`), split too; always written; the rate is kept on the bill, so an edit with the same card keeps it; edit loads the card back; never in `total` or `balanceDue` |
| Card charge on a balance collected later (owner, 22 Dec) | on the payment, in `collections`: `charge`, `cardKind`, `cardChargePct` (only when there is one) | Collect on the bill page, Due payments and the customer page (Which card?), bill page Paid list, printed bill, cash book, the cancel sheet (what goes back) | OK; charged bill by bill when one payment clears several. The bill form's paid box takes the bill amount; "On the card machine" says it with the charge. A finance down payment by card is charged too (in `cardCharge`) |
| Taken by | `soldBy`, `soldByUid` | bill page, printed bill | OK (S2 fixed: always written) |
| Finance company | `paymentMethod` (the company's own name; "Finance" is only the form's word and is never saved) | bill form (Finance picked, the company in its small form and on the line that stays, also on a reopened draft), bill page, sales list, printed bill, reports | OK |
| Finance loan number | `financeRef` | bill page, printed bill, Due payments (Finance to receive) | OK (S2 fixed: always written). Typed, or "No number yet" ticked (24 Dec); the tick is not saved |
| Finance received (24 Dec) | `financeReceivedAt` (written only by Received on Due payments, never by a saved bill) | Due payments, Finance to receive (a bill leaves the list once set) | OK; null on older bills, which show as still to receive |
| Line discount reason (24 Dec) | `items[].discountReason` (only when there is one) | bill form line sheet (loads back) | Saved; not yet shown on the bill page or print |
| Balance due | `balanceDue` | due payments, customer page (each bill's due and the total owed) | OK (S11 and S13 fixed) |
| Old phone given in exchange (owner, 29 Dec) | `exchange` {`phoneId`, `title`, `imei`, `value`, `extraWay`, `onCancel`} (always written; null when there is none) | bill form (loads back on a draft, its price read again from the phone), bill page (Bill fold, Paid list, Open the old phone), printed bill, Reports "Paid with old phones", cancel sheet | OK; `amountPaid` holds the part it paid, `counterPaid` does not |
| Later collections | `collections` | bill page, cash book | OK |
| Cancel and refund | `notes`, `refund` | bill page, reports | OK |
| Product profit | `items[].costPrice` (cost per piece at the sale) | Reports (via `productProfitOf` in `lib/domain/sales/product_profit.dart`) | S12: cost saved on new product lines and filled at completion; old lines read 0 and count as an estimate |

## Second-hand phones (`second_hand_mobiles`)

Form: `lib/ui/screens/second_hand/second_hand_form_sheet.dart`. Details:
`second_hand_detail_screen.dart`. Model:
`lib/domain/inventory/second_hand_device.dart`.

| Field | Saved as | Shows on | Status |
|---|---|---|---|
| Brand, model, RAM, storage, colour, IMEI 1/2, serial | same names | details, list, label, declaration | OK |
| Battery, checklist, grade, warranty, accessories, condition | same names | details | OK |
| Scan checkup on the Condition step (owner, 23 Dec) | the same `conditionAnswers`; on the phone's draft only: `checkup`, `checkupChecks`, `handChecks` | the form's checks (From the checkup: closed lines; Check by hand: always open, 29 Dec), grade, details | OK; a check the checkup could not do moves to Check by hand; what a person tapped is never written over; checks it could not do are asked about on Next and Save |
| Purchase price, other costs, asking price | same names | details, list, reports (margin), bill picker | OK; only an admin sees the selling price box, and may leave it empty (21 Dec). With no price (`needsPrice`) the phone is not in In stock, is not sellable (bill picker, sale check) and the Mobiles list shows "N phones wait for a price" with Show. For an admin, a new purchase is started at the average this brand and model sold for before (`price_suggestion.dart`), never over a typed price; staff get no guess and no "add to the selling price". Repair done: staff keep the price as it is; a phone with no price is not given the repair cost as one. Old records with no price wait too; nothing stored is rewritten |
| Seller had no ID (24 Dec) | `sellerHadNoId` | details (ID proof line), Mobiles list ("No ID", only while no ID is on the phone) | OK; false on older records. Draft keeps it |
| Payments to the seller, amount owed | `sellerPayments` | details, owed to sellers, cash book, Money out | OK; "Amount paid now" is one box, empty at the start, with All inside it (29 Dec; a draft from before that with `paidChoice` all opens with the price in the box). It can be Split (owner, 2026-12-21): a Cash box and a UPI box in a small form, saved as two payments (one each way, same day), so each is counted in its own place. Draft keeps `payMethod`, `splitCash`, `splitUpi`. Card (owner, 2026-12-22) in Buy phone, Pay seller and the Sold box: saved as method `Card`, in the total paid and out of the cash figure |
| Seller name, phone, address, ID text | `sellerName`, `sellerPhone`, `sellerAddress`, `sellerIdProof` | details, declaration, seller's customer record (`idType`, `idNumber`, `idDetails`) | OK (C7: a picked seller brings their card details; an ID changed or emptied here, or with Edit, goes on their record as typed and the purchase no longer writes the old one back) |
| Seller link | `sellerCustomerId` | customer page, details (opens the customer) | OK P4: a typed seller filed as a customer is linked back (`linkSeller`); P5 is the customer page's |
| Seller second number | `sellerAltPhone` | details, customer record (`altPhone`) | OK P6: passed to `fileCustomer`, kept on a customer who has none |
| ID card photos, seller photo, signature | same names | details, declaration | OK; `idCardPhotos` is front, back and an optional third photo (22 Dec 2026), kept only when taken; the ID counts as photographed on front and back alone; card sides by camera or gallery (also the gallery button inside the camera); the seller photo is camera only (a live photo). A returning seller's card comes from their last purchase with both sides, else from their customer record's `idPhotos` (front, back) |
| Extra IDs (up to 2) | `extraIds` | details | OK; one photo each, camera or gallery; several chosen from the gallery at the ID card fill front, back, then the extra IDs |
| Photos added from the details page | `photos` | details | OK P1: into the first empty slot; photos past six kept by the form; count is photos, not slots |
| Repair lines | `repairs` | details | OK P2: a list; a line from a job opens `/service/<job>`. P9: every linked job is costed and shown, not only the newest |
| Laptop check locks | `locks` | details (red line) | OK P7 |
| Screen lock and code (28 Dec) | `lockType` (PIN, Pattern, Password; nothing picked is saved as None, 29 Dec; None on old records), `lockValue` (empty for None) | Condition step (loads back on edit, kept in the draft), details Lock row (code hidden until Show, owner and staff), the repair job made by Send to repair | OK; filled from the repair when a repair customer's phone is bought; never on the label, declaration, bill or search |
| Send to repair (asked at the switch, 30 Dec) | not on the phone: `sendToBench` and `benchRequest` in the draft; Save makes the job in `service_orders` (`complaints`, `technician`, `outsideLabourBy`, `expectedCompletionAt`) | The line under the switch (opens it again), the repair's page and list, the phone's page |
| Sold: buyer, bill, date | `soldAt`, `soldPrice`, `saleId`, `buyerName`, `buyerPhone`, `buyerCustomerId` (written by the bill) | details "Sold" (opens the customer and the bill) | OK P3, S9 |
| Paid by a bill in exchange (29 Dec) | `sellerPayments[]` with `method: 'Exchange'` and `saleId` (the extra above the bill has its own way and the same `saleId`) | details (payments, Open the bill), owed to sellers (nothing owed), never the cash book | OK; written by `settleExchange`, again by the waiting-bills step |
| Given back to the customer (29 Dec) | `givenBackAt`, with `status: 'sold'` and no `soldAt` or `soldPrice` | details, list, customer page, scan ("Given back"); no report counts it as sold | OK; only when an exchange's bill is cancelled |
| Bought in by | `addedByName` | details (seller section) | OK P11 |
| Supplier | `supplier` | details (opens `/suppliers/<name>`) | OK P10 |

## Customers (`customers`)

Form: `lib/ui/screens/customers/customer_form_sheet.dart`. Details:
`customer_detail_screen.dart`.

| Field | Saved as | Shows on | Status |
|---|---|---|---|
| Phone, name, second number, email, address | same names | customer page, list, pickers | OK |
| Address from the ID card | `address` (the card's words stay in `idDetails` too) | Address, City and Pincode boxes on the customer form, Buy phone's seller and new customer; customer page | OK (22 Dec: a scanned card fills an empty address and asks "Use the address from the ID card?" before replacing a different one; `fileCustomer` fills an empty address from the details it is given; older customers with an empty address are filled once from their ID details. Rules: `lib/domain/customers/id_card_address.dart`) |
| ID type, number, details text | `idType`, `idNumber`, `idDetails`; asked on the customer form and on New customer in every form (its ID card line, 29 Dec; not touched saves no kind) | customer page (Details, ID details, ID proof on file) | OK (C7: an edit saves a changed or emptied ID and details, from the customer page's Edit and every picker's Edit; the details can be typed with no scan; the customer page shows their own ID first under ID proof on file and every typed line; a phone keeps an edit on screen at once. An ID kind not in the list is kept as it was) |
| ID card photos | `idPhotos` (list of photo addresses; several at once from the gallery or the camera) | customer page, under ID proof on file, beside the photos from phones they sold; the purchase form's ID card when they sell a phone and no earlier purchase has one | OK (C3, C7: a photo still going up when Save is pressed goes onto the saved record). The card text can also be read from a gallery photo |
| Hidden | `hidden` | lists | OK (C1: an edit keeps it; the number check counts hidden customers too, C2) |
| Notes, wallet | `notes`, `walletBalance` | customer page | OK |
| Their repairs, bills, enquiries | linked by id/phone | customer page | OK |
| Phones they sold to the shop | `sellerCustomerId`, else seller number = their number or second number | customer page, state in the shop's words | OK (C4, P5) |
| What they owe | worked out from bills and handed-back repairs (`billOwed`, `repairOwed` in customer_history.dart) | customer page: total near the top, due on each bill and repair | OK (C5) |

## Enquiries (`enquiries`)

| Field | Saved as | Shows on | Status |
|---|---|---|---|
| Name, phone, about, question, brand, model, budget, quoted price, follow-up, notes, status | same names | enquiry page, list | OK |
| Taken by (staff) | `handledBy`, `handledByUid` | enquiry page | OK (E7) |
| Customer link after "Change" | `customerId` (old link kept only while the number is unchanged) | customer page | OK (E8) |
| Clearing max budget or extra models | `maxBudget`, `moreModels` (always written) | enquiry page | OK (E9) |
| Address | customer record only | enquiry form on edit (filled from the customer) | OK (E10) |
| Brand, model, quoted price into a bill or repair | `brand`, `model`, `quotedPrice` (read, not saved again) | "Make a bill": one typed-in line, brand + model at the quoted price (none when nothing was quoted); "Start a repair": the quoted price fills an empty estimate box (`IntakePrefill.estimate`, `enquiry_handoff.dart`) | OK |
| Who asked / what it became | `customerId` / `outcomeRef` (invoice or job number, or id) | enquiry page: open the customer, open the bill or repair when this phone has it; status pill in the shop's words (E12) | OK (E11). A hand-typed note has no link |

## Suppliers (`supplierPurchases`)

| Field | Saved as | Shows on | Status |
|---|---|---|---|
| Supplier, amount, paid now, method, invoice, product, qty, selling price | same names | supplier page, suppliers list, stock | OK |
| Note, purchase date | `note`, `boughtAt` (day picked, today by default) | supplier page, suppliers list (search) | OK (U14) |
| Edit or delete a purchase | - | - | BROKEN U15 |
| Supplier phone | settings (`supplierPhones`, by supplier name) | supplier page call buttons, suppliers list card (number, swipe to call); add or change it on the supplier page or with Add / Edit supplier; asked too when a supplier is added from Buy phone, a product, Receive or New purchase (29 Dec) | OK (U16; form 22 Dec) |
| Supplier name (Add supplier form) | settings list `suppliers` | suppliers list (also with no purchase yet), every supplier picker | OK (22 Dec); the name is not changed on Edit, so purchases keep matching |
| Supplier note | settings `supplierNotes` (by supplier name) | supplier page under the owed line, suppliers list card, suppliers search | OK (22 Dec) |
| Products and phones from a supplier | product `supplier` (text) | supplier page lists their products (tap to open); product page opens the supplier (owner only) | OK for products (U17); second-hand phones still P10 |

## Settings (`settings/options`)

| Form, field | Saved as | Shows on | Status |
|---|---|---|---|
| Pre-delivery checklist: which checkup test ticks a line (owner, 23 Dec) | `checklistTests`: by line (normalised), the name of a `HandOverTest` | Settings > Pre-delivery checklist (under each line), hand-over page after Scan checkup | OK; a line never set uses the usual test for the usual lines, else by hand; owner only (firestore.rules) |
| Shop Wi-Fi (owner, 30 Dec) | `attendanceRules/current`: `wifiCheck`, `shopWifi` [{name, id}] | Settings > Attendance (Wi-Fi card, black box on top), punching in and out, the "not on the shop Wi-Fi" sheet, "not set up" message; the Wi-Fi name is kept as the punch's `note` | OK; missing on old shops = off |
| Attendance late rule "Cut by the minute" and own amount a minute (owner, 22 Dec) | `attendanceRules/current`: `lateRule` "perMinute", `lateRulePicked`, `minuteAmount` | Settings > Attendance (late card), the person's month (Late by / Left early by on each day, Left early count), salary card (total line, ₹ a minute, each day with minutes and amount), printed pay slip (deduction line and a by-day panel); saved on the month as `minuteCuts`, `minuteRate`, `earlyMarks` | OK; nothing saved or "none" never picked reads as "perMinute"; a paid month keeps what it was |
| Usual way to pay (owner, 29 Dec) | `usualPay`: '' (pick each time), 'Cash', 'UPI', 'Debit' or 'Credit' | Settings menu row (first in Money, what is picked as its line), Settings > Usual way to pay (loads it back); read, never saved on a record, by every pay box as where it starts (`usualPayAt` in pay_row.dart, `PayChoice.usual`): New sale Paid by, card kind, down payment and change back, every MoneySheet, Buy phone, new repair advance, Expenses, suppliers, stock received, outside labour, wallet Add credit, finance received, sold elsewhere, salary, staff reward, refund ways | OK; never set or unknown reads as '' (nothing picked, as before); what a record saves is still the way tapped or started on; owner only (firestore.rules) |
| After saving (owner, 30 Dec) | `afterSaving`: step name to 'off', 'ask' or 'auto' (after_saving.dart) | Settings > The app > After saving (loads it back, kept as tapped); read by the sheet after a new repair, the Bill done sheet, the Buy phone form's Save and what follows it | OK; a step never set or unknown reads as before; owner only (firestore.rules) |
| Card charge: debit %, credit %, give back on cancel (owner, 22 Dec) | `cardDebitPct`, `cardCreditPct`, `cardChargeRefund` | Settings menu row, the bill form and hand-over (the rate on each card choice), the cancel sheet (what goes back) | OK; never set reads as 0, 0 and give back; at most 20%; owner only (firestore.rules) |
| Rating rewards: rupees per star count (owner, 22 Dec) | `ratingRewards`: a list of saves, each `{from, amounts[5]}` (index 0 = 1 star) | Settings menu row (the summary), the Rating rewards page (loads the latest save back), Ratings page (Rating rewards card, the reward on each rating), Staff page (Rating reward due, Pay rating reward) | OK; never set reads as nothing for every star; whole rupees 0 to 1,00,000; a save counts for ratings answered from then on; owner only (firestore.rules) |

## Ratings (`ratings`, top level) and rating reward payouts (`ratingRewardPayouts`)

| Form, field | Saved as | Shows on | Status |
|---|---|---|---|
| What the customer fills in | see "Ratings (top-level `ratings`)" below | | |
| Pay a rating reward (owner) | `ratingRewardPayouts/<id>`: `staffKey` (`uid:<account>` or `name:<name>`), `staffName`, `amount`, `at`, `method`, `by`, `expenseId`; plus a `payrollExpenses` "Staff reward" expense with `link` `ratingReward:<id>` | Ratings page, Staff page and the wallet page (paid, due, each payment, Paid before with Undo), My wallet and My day (staff, own only), Money out, cash book, Reports | OK; needs internet; the payout and its expense are saved or removed together; written by the owner only, staff read their own (firestore.rules); earned is never stored, it is worked out from the answered ratings |

## Products (`products`), expenses (`expenses`), tasks (`tasks`)

| Form, field | Saved as | Shows on | Status |
|---|---|---|---|
| Product: all fields | same names | product page, list | OK |
| Product: compatible models | `compatibleModels` (list; only a comma separates, never a space) | product page, form; the "Fits" line on the Products card, the main search, the bill's picker and the repair's parts picker; every product search (short and full maker names) | OK (30 Dec: one long text stays one model; the Fits line reads the phones out of it, `compatible_models.dart`) |
| Product: hidden | `hidden` | lists | OK (X1: an edit keeps hidden and deleted) |
| Product: supplier | `supplier` (text) | product page, opens the supplier page (owner only) | OK |
| Expense: amount, kind, method, note, date, paid by | same names | expenses, Money out, reports | OK |
| Expense: supplier / staff / repair | not in the model | - | BROKEN X3 |
| Task: title, description, assignee, frequency, priority, due | same names | tasks | OK (X5: the saved name shows, not "left", when the staff list cannot be read) |
| Task: linked repair or customer | not in the model | - | BROKEN X4 |
| Task: who ticked it | `lastCompletedBy` (login) | task row: "Done by" with the staff name when it is known | OK (X6) |

## Outside labour (no collection of its own)

An outside worker is a name in `settings/options` (`OptionKind.outsideLabour`).
Cost and payments live on each repair. Page: `outside_labour_screen.dart`.

| Field | Saved as | Shows on | Status |
|---|---|---|---|
| Name | settings list | Outside labour page, repair forms | OK |
| Phone number | settings `labourPhones` (by name) | Outside labour page (Call, WhatsApp, add or change, swipe to call), Add / Edit form, and wherever a new outside person is added while picking one (29 Dec) | OK (R3 fixed; form 22 Dec) |
| Call numbers (owner, 29 Dec) | `settings/options.callPhones`: `owner`, or a staff member's uid | Settings > Call numbers; the Call button on the repair status page | OK; empty takes it off |
| Short words (owner, 31 Dec) | `settings/options.chatWords`: short word to full | Settings > Assistant; read by the chat before it understands a sentence | OK; removing writes the list without it |
| Note | settings `labourNotes` (by name) | Outside labour card under the name, Add / Edit form | OK (22 Dec) |
| Usual price per problem | settings `labourPrices` (by name, then by problem key: `{problem, price}`) | Outside labour card (Usual prices), repair form Costs, job Costs sheet, hand-over ("Usual price", Use, Save as usual price tick) | OK (22 Dec); the job's own `outsideLabourCost` is still what is saved on the repair |
| Agreed, paid, owed | worked out from repairs | Outside labour page | OK (R2 fixed: jobs with a person but no amount show as "No amount yet") |

## Ratings (top-level `ratings`)

| Field | Saved as | Shown on | State |
|---|---|---|---|
| Rating for everything | `stars` (needed), `comment` | Ratings page, "Customer rated" on the repair and the bill | OK |
| Stars for each part | `partStars`: `who`, `repair` or `sale`, `time`; a skipped part has no key | Ratings page: "Which part is weak", each rating; `repair` counts for the technician, `who` on a bill for the salesperson | OK |
| Ready answers tapped | `picked`: `part/level/word` (`rating_parts.dart`) | Ratings page: under a weak part, each rating, search | OK |
| What is rated | `orderId`; or `kind: sale` and `saleId` | Ratings page (job or bill number, who sold it) | OK |
| Ready answers offered | `settings/options.ratingChoices`, copied to the request as `choices` only when changed | Settings > Ready answers; the customer's page, app and web | OK |

## Reports

`lib/ui/screens/reports/reports_screen.dart`, `report_parts.dart`,
`lib/domain/reports/`. Shows takings, service revenue (price charged, before
costs), second-hand margin, cash book, money out and what is not settled.
A **profit card** (today: "Today's profit") shows repairs + second-hand +
products − expenses, for those who see cost and profit (R7, S12 fixed).
"Left after money out" is cash flow, not profit.

## Broken list (19 December 2026)

Repairs: R1 outside labour cannot be the technician and details say
"Nobody yet"; R2 jobs with an outside person but no cost are missing from the
Outside labour page; R3 no phone for outside labour; R4 address wiped on edit;
R5 RAM/storage/serial never shown; R6 outside person missing from job sheet,
list card and search; R7 no repair profit in reports (R1 to R7 fixed 19 Dec; R8: the staff page now shows each member's open repairs count); R8 a staff member's page
does not list their jobs.

Sales: S1 payment split kept after re-save; S2 "Taken by" and loan number
cannot be cleared; S3 address lost when a draft is reopened; S4 no notes box,
edit wipes notes; S5 new walk-in customer not linked; S6 wallet counted twice
on the bill page; S7 printed bill payment method wrong; S8 customer and item
rows not tappable; S9 sold phone does not record the bill; S10 product sold
history not tappable; S11 customer page has no dues; S12 no product profit;
S13 stored balance due goes stale; S14 discount group not saved; S15 no
single-item return.

Sales fixed (fix-bills): S1, S2, S3, S4, S5, S6, S7, S8, S10 (Sold on rows
open the bill), S12 (cost per piece saved on product lines,
`productProfitOf`), S13, S14.

Second-hand: P1 photos from the details page lost; P2 repair lines merge;
P3 sold phone has no buyer or bill; P4 seller not linked to customer page;
P5 customer page matches by phone only; P6 seller second number lost; P7
laptop-check locks not saved; P8 no outside labour on the repair sheet; P9
finishing the repair job does not finish the phone; P10 supplier not a link;
P11 "bought in by" not shown.

Customers: C1 edit un-hides; C2 hidden customers missed by the duplicate
check; C3 ID photos not kept; C4 sold phones matched by phone only; C5 no
dues; C6 enquiry date and second number; C7 an existing customer's edited
ID (kind, number, details) not saved or not shown: written back over by the
purchase form, hidden behind an older purchase's ID, details untypeable
without a scan.

Enquiries: E7 to E13 as in the table. Suppliers: U14 to U18 (U18: totals
from the newest 500 purchases only, exact-name match). Products, expenses,
tasks: X1 to X8 (X5 task assignee list is logins only; X7 salary advance
expense dated today; X8 Reports hide failed expense loads as 0).

Photos everywhere (fix-camera): every photo place offers the camera and the
gallery through `lib/ui/widgets/photo_source.dart`; the app's own camera
(`shots_camera.dart`) has a gallery button and puts Skip left, Done right;
the IMEI and serial "read the numbers" photo can come from the gallery;
every photo is sent as a JPEG under the size limit. Camera only on purpose:
the seller's live photo on the Buy phone form.

Fixed (customers, enquiries, suppliers, products, tasks): C1 to C7, P5,
S11, E7 to E12, U14, U16, U17, U18 (supplier page matches names as the list
groups them; the 500 limit stays), X1, X5, X6, X8 (Reports names a failed
expense or supplier load in its warning). Still open here: U15, X3, X4, X7.

## Fields added by the flow review fixes (25 to 28 December 2026)

| Field | Saved as | Shows on | Status |
|---|---|---|---|
| Wallet money paid in | customer `walletPaidIn` (arrayUnion only) | wallet history, cash book "Paid into wallet" | OK (flow review 2) |
| How the finance company paid | sale `financeReceivedMethod`, `financeOpen` | bill page, Finance to receive, cash book, Reports "not settled" | OK (flow review 3) |
| Rating answered on the shop's phone | `shops/{shopId}/counterRatings/{token}` | ratings (earns no reward) | OK (flow review 8) |
| Day an offline bill was made | sale `pendingSince` | bill date, Reports, cash book | OK (flow review 21) |
| No cost on purpose | repair `rawCostNone`, `outsideCostNone` (missing reads as not known yet) | Costs sheet, hand-over costs step, Outside labour page | OK (flow review 16) |
| No code / IMEI not read ticks | repair `lockCodeNotGiven`, `imeiNotRead` | repair form (edit loads back), repair page lock and phone cards | OK (flow review 45) |
| Advance used on the rest of the bill | sale line `advancePaysBill`, `repairChangeMethod` | bill totals, change given back (Cash or UPI) | OK (flow review 38) |
| Split payments | one Cash and one UPI record per split, in each place's own payments list (`collections`, `payments`, `outsideLabourPayments`, seller payments, wallet moves, `paidBy` of a financed bill) | the same pages as one payment: cash book, Reports ring, due payments | OK (change A) |
| Payment note (owner, 29 December) | on the payment itself: `note` in `collections`, `payments`, `duePayments`, `outsideLabourPayments`, `sellerPayments`, supplier `payments`, wallet moves, `salaryAdvances`, `ratingRewardPayouts` (written only when typed); on a bill `paymentNote` (always written) and `financeReceivedNote`; on a phone sold elsewhere `soldNote`; a paid salary month: added to its expense's `note` | every pay box (`PayNoteBox`, `lib/ui/widgets/pay_note.dart`); beside the payment on the bill, repair, phone and supplier pages, the wallet history, the salary card, a reward's Paid before | OK; never printed or sent; old payments have none; a repair edit loads the last advance's note back (`lastAdvanceNote`), a changed or cleared one is written on that same payment |
| Kept new bill | the phone's draft store, key `sale` | New sale carries on, Start fresh clears | OK (flow review 37) |
| Wallet points on a repair's own money (owner, 29 Dec) | customer `walletMoves/repairpoints_<job id>` (credit, "Points on repair <job no>") and `walletMoves/repairpointsback_<job id>` (debit, "Points taken back: repair <job no>"), `reference` = the job; nothing new on the job | customer page wallet history (the job's number), wallet balance | OK (flow review 39); written by the repair store when the job's money moves (`giveRepairPoints`, bill_points.dart); money from 29 Dec only; one line each per job, rewritten with the new sum |
