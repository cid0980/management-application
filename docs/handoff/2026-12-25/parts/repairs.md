# Flow review: REPAIRS end to end

Read-only review of main at 5ab2911 (24 Dec 2026). Nothing was run on a phone;
every finding below was checked by reading the code. "Likely" means the code
path reads that way but depends on timing or something not run.

## Core repair flow as built

1. **Take in** (repair form, 3 steps): customer + phone, lock + problems, money + dates. Advance taken here (Cash / UPI / Card / Cash+UPI split, card charge %), outside person and costs (staff type costs on a new job, "Not known yet" tick for outside cost). After save: print job card / WhatsApp / open.
2. **Repair page**: one big next-step button (Start, Mark ready, Hand the phone back, Print final bill). More: change status, Edit, Set what is charged, Costs (owner), use/remove part, sticker, job card, Returned without repair, Buy this phone. Money card: Take advance, Pay outside person, Edit costs (anyone who sees costs).
3. **Mark ready** asks the price when none is set, then offers "tell the customer" on WhatsApp.
4. **Hand the phone back** (two steps): every check ticked, then raw material + outside labour (No cost chip = 0, both needed), never the profit. Then **Make the bill** opens a new bill with the repair as a line; advance shows as "paid before"; advance above the line's price is "change back in cash".
5. **Or from New sale**: Repair button -> picker (filters, search, scan). Ready job -> the same two hand-over steps -> line added. Not ready -> the repair page opens over the sale; Mark ready + hand over there -> back onto the sale.
6. **Completing the bill** closes each repair on it: `finalPrice` = the line after its share of a bill discount, `saleId`/`saleNumber` written, no money on the job. A bill waiting for internet does this later (`pending_bills.dart`). Cancelling the bill puts the job back to Ready.
7. **After**: rating button on the repair page AND on the bill page; wallet points on the bill's counter money only; repair page main button becomes "Print final bill" (the repair's own paper). Jobs handed back before 24 Dec keep their own money and are collected from the repair.

---

## Findings

### 1. One repair can be charged on two bills (HIGH)

- **What's wrong:** Only the New sale picker checks whether a repair is already on a bill waiting for internet. "Hand the phone back -> Make the bill" on the repair page does not check at all, the repair page never says the job sits on a waiting or kept (draft) bill, and when a waiting bill finally completes nothing re-checks its repair lines (phones and products are re-checked inside the save; repairs are skipped). A job "Returned without repair" while a waiting bill holds it is still charged on that bill, with its (refunded) advance still taken off as "paid before".
- **Where the user meets it:** Counter A bills the repair with no internet (bill waits). Counter B, or the same phone later, opens the repair, sees it still Ready, hands it over and makes a second bill. Both complete when the internet comes back. Also: a bill kept as draft holding the repair is invisible from the repair page.
- **Cost to the shop:** Customer charged twice for one repair; cash book shows the second bill's money, while Reports leave repair lines out of bill takings and count the job once, so cash and report disagree. A returned-unrepaired phone gets billed.
- **Fix (reuse the existing flow):** Put the same `repairBillBlock(...)` check the picker uses (`waiting` + `onThisBill`) in front of Make the bill on the hand-over page and on the repair page's Hand-over button, and show "On bill INV-x, waiting for internet" on the repair page like the bill side does. In `pending_bills.dart` run `repairLineProblem` for each repair line before `completeSale` (as the bill form already does at Complete), and treat a repair line in `firestore_sales_repository.dart` `completeSale` the way a phone line is treated (read the job inside the transaction, refuse if closed or on another bill).
- **Evidence:** picker checks waiting bills `lib/ui/screens/sales/sale_form_sheet.dart:2665-2673`, `2740-2744`; hand-over opens the bill with no check `lib/ui/screens/service/hand_over_page.dart:326-334` (the waiting check `_billWaiting` at 203-213 is only used after the bill closes, 338); bill Complete checks only closed/onBill `lib/domain/sales/repair_line.dart:56-65`, used at `sale_form_sheet.dart:1374-1386`; waiting bills complete with no repair check `lib/data/pending_bills.dart:80-110`; repair lines skipped in the completion transaction `lib/data/firestore_sales_repository.dart:299-301`; no "on a bill" state shown on the repair page for open jobs (only `order.onBill`, which is set at completion) `lib/ui/screens/service/service_detail_screen.dart:1752`.
- **Overlap:** same kind as R-99 (two tills sell the same phone) and R-105 (closed job acted on from a stale page), but for repairs; not covered by either.

### 2. After a repair goes on a bill, the repair page and its printed "final bill" say the wrong money (HIGH)

- **What's wrong:** A repair handed back on a bill keeps no money of its own (by design). But the repair page and its paper still read only the job's own fields. The Money card shows "Paid: advance only, Still due ₹0". The repair page's main button after hand-back is "Print final bill", which prints the repair-only paper: service charge, advance, then **"FULLY PAID"** even when the bill was part-paid or on credit, with no bill number, no bill payment, no card charge. The visit print adds jobs of the same visit that may sit on different bills.
- **Where the user meets it:** Right after Make the bill the snackbar says "Handed back, final bill can be printed", and the big button on the repair page is "Print final bill". Staff print it and hand it to the customer.
- **Cost to the shop:** A paper saying FULLY PAID for a customer who still owes on the bill (hard to collect later); two different "final bills" for one visit with different totals; staff confusion about what was paid.
- **Fix:** For a job with `onBill`, make the repair page's printBill step and the snackbar open/print the real bill (`/sales/<saleId>`, `printBill`) instead of `printRepairPaper`; in the Money card replace the ledger's "Still due" with the bill's own balance (or "Paid on bill INV-x, ₹y still owed on the bill"). Keep the repair-only final bill for jobs handed back before 24 Dec.
- **Evidence:** main button for any closed job is print `lib/domain/service/next_step.dart:44`, `service_detail_screen.dart:748-753`; print path ignores `saleId` `lib/ui/screens/service/repair_print.dart:43-64`; final bill "FULLY PAID" when `billBalanceDue` is 0 `lib/data/printing/documents.dart:1531`, `1569-1590`, and `billBalanceDue` = `repairBalanceDue` = 0 for a billed job (`creditLeft` never written when billed) `lib/domain/service/service_order.dart:872-887`, `lib/data/firestore_service_repository.dart:544-546`; visit print `documents.dart:1629-1645`, `1722`; Money card "Still due" `service_detail_screen.dart:1774-1786`; snackbar `service_detail_screen.dart:647-648` (text `handedBackPrintBill`).
- **Overlap:** near R-107 (closed job's bill refused for printing), but that is a refusal; this one prints a wrong paper.

### 3. "Make the bill" then "New bill" closes the new bill straight away, and the customer is thanked twice (MEDIUM, likely)

- **What's wrong:** From the repair page, Make the bill opens the bill over the hand-over page. When the bill completes, the shared "Bill done" sheet appears; its "New bill" opens another empty bill without waiting. The hand-over page then sees the job closed and pops the top screen of the same navigator, which is that new empty bill, not itself. The hand-over page is left open on step 2 of a job already closed, and the repair page's own after-steps (thank-you WhatsApp) never run. If "New bill" is not pressed, the customer is offered a thank-you twice: once on the "Bill done" sheet (bill wording) and again by the repair page (repair wording).
- **Where the user meets it:** Repair page -> Hand the phone back -> Next -> Make the bill -> Complete -> New bill.
- **Cost to the shop:** Next customer's bill vanishes as it opens; a stale hand-over page; double WhatsApp messages.
- **Fix:** Let the hand-over page pop itself by route (`Navigator.removeRoute` of its own route, or pop before opening the bill and let the repair page open the bill), and drop the repair page's second thank-you when the job closed on a bill (the Bill done sheet already offers it). The New sale path already ends this way (`forBill` pops before any bill).
- **Evidence:** `lib/ui/screens/service/hand_over_page.dart:329-337` (`navigator.pop(true)` after `openSaleSheet` returns); "New bill" opens another sheet unawaited `lib/ui/screens/sales/sale_form_sheet.dart:223`, `249-255`; both sheets use the root navigator (`sale_form_sheet.dart:133`, `hand_over_page.dart:43`); second thank-you `service_detail_screen.dart:647-650`.

### 4. A repair can be added to another customer's bill without a word (MEDIUM)

- **What's wrong:** In New sale, the repair's customer is filled in only when the bill has nobody yet. If the bill already has customer A, a repair belonging to customer B goes on A's bill silently: B's advance is taken off A's bill, the bill's money, due and wallet points go to A, while the repair stays on B's page.
- **Where the user meets it:** New sale for one person, Repair button, scan or tap any Ready job (the picker lists every open job of every customer).
- **Cost to the shop:** Wrong customer owes the money (Due payments), wrong wallet credited, customer history split. Easy to do by a wrong scan.
- **Fix:** When the job's phone differs from the bill's customer, ask once ("This repair is Ravi's. Put it on Kumar's bill?") or list the bill customer's repairs first in the picker. The Make the bill path already fills the job's customer; use the same rule.
- **Evidence:** `lib/ui/screens/sales/sale_form_sheet.dart:2751-2766` (only `_isWalkIn` is handled), picker lists all open jobs `lib/domain/service/repair_for_bill.dart:73-83`.

### 5. Cancelling a bill leaves its discount on the repair, so the next bill starts discounted (MEDIUM)

- **What's wrong:** Completing the bill writes the job's `finalPrice` (after the bill discount), `discount`, `discountReason` "On bill INV-x" and `discountBy`. Cancelling the bill only resets status, completedAt and the bill link. When the job is billed again, the new line takes the old discount as its own line discount, with no reason asked.
- **Where the user meets it:** Bill with a whole-bill discount and a repair -> cancel -> hand over again -> Make the bill: the repair line is already cheaper.
- **Cost to the shop:** Money silently lost on the re-bill; "Discount (On bill <old cancelled bill>)" printed.
- **Fix:** In `reopenFromBill` also clear `discount`, `discountReason`, `discountBy` and put `finalPrice` back to what it was before the bill (or to the line's gross), so the job is exactly as it was when it went on the bill.
- **Evidence:** written at completion `lib/data/bill_repairs.dart:30-44`, `lib/data/firestore_service_repository.dart:583-587`; reopen clears only four fields `firestore_service_repository.dart:747-759`; new line takes `order.discount` `lib/domain/sales/repair_line.dart:35-40`. Also the reopen after a cancel is fire-and-forget with errors swallowed and no retry (`bill_repairs.dart:55-65`, `lib/ui/screens/sales/sale_detail_screen.dart:398-401`), unlike completion, which `pending_bills.dart:64-79` retries: a failed reopen leaves the job "handed back on a cancelled bill" with no way to bill it again (likely).
- **Overlap:** near R-100 / R-103 (cancel leaves things behind), different records.

### 6. One repair visit gets two rating requests, and the bill's rating asks shop questions (MEDIUM)

- **What's wrong:** A repair handed back on a bill shows "Ask for a rating" on the repair page and on the bill page. The bill rating uses the sale questions ("quality", "what I wanted", "choice") and rewards the bill's salesperson; the repair rating uses repair questions and rewards the technician. Nothing links the two, so one visit can be rated (and rewarded) twice, and a repair-only bill rated from the bill never reaches the technician.
- **Where the user meets it:** Bill done -> open bill -> Ask for a rating; and the repair page's own Ask for a rating.
- **Cost to the shop:** Staff rewards paid twice for one job, or to the wrong person; ratings page mixes repair feedback into shop-sale answers.
- **Fix:** For a bill whose lines are all repairs, show only the repair's button (or have the bill's button make the repair's request); for a mixed bill, ask once with both parts (who, repair, sale). Reuse `RatingButton(order:)`.
- **Evidence:** `lib/ui/screens/sales/sale_detail_screen.dart:283`, `lib/ui/screens/service/service_detail_screen.dart:772`, `lib/domain/ratings/rating.dart:182-186`, `lib/domain/ratings/rating_parts.dart:27-31`, reward key `lib/domain/ratings/rating_rewards.dart:136-143`.
- **Overlap:** R-129 is one job rewarded more than once through several links on the same job; this is a second request for the same visit through the bill.

### 7. The Ready step and its price question can be skipped (MEDIUM)

- **What's wrong:** On 24 Dec "Mark ready" was made to ask the price. But the checklist card on the repair page opens the hand-over at any open status (Received, In Progress, Waiting for parts), and Make the bill / Add to the bill then puts the job on a bill at the estimate, because the bill line uses the estimate when no price was set. The page opened from New sale for a "not ready" job has the same card, so "make it ready first" is not enforced there either.
- **Where the user meets it:** Repair page, tap the checks card (not the big button) on an In Progress job -> tick -> costs -> bill.
- **Cost to the shop:** Billed at the estimate instead of the real price; job history never shows Ready; the "ready, please pay" message never sent.
- **Fix:** Make the hand-over page (one place, both paths) ask the price the same way `_setRepairStatus` does when `finalPrice == null`, or only open it for Ready jobs as the big button does.
- **Evidence:** checklist card opens hand-over for any open job `lib/ui/screens/service/service_detail_screen.dart:561`; price asked only in `_setRepairStatus` `service_detail_screen.dart:391-411`; hand-over has no status or price check `lib/ui/screens/service/hand_over_page.dart:215-345`; line falls back to estimate `lib/domain/service/service_order.dart:275-276`, `lib/domain/sales/repair_line.dart:35`.

### 8. The price is set in two places and the bill quietly wins (MEDIUM)

- **What's wrong:** "Set what is charged" (repair page) and Mark ready set the job's price; the bill line's price is a copy taken when the line was added. A kept bill refreshes only the advance, not the price, so a price changed on the repair page afterwards is ignored and overwritten when the bill completes. The repair page never says the job is on a bill being made.
- **Where the user meets it:** Owner corrects the price on the repair page while a bill holding the repair is kept as draft.
- **Cost to the shop:** Customer billed the old price; the WhatsApp "please pay ₹X" figure and the bill disagree.
- **Fix:** When a kept bill is opened, refresh the repair line's price from the job as it already does for the advance (`withPaidBefore`), or once a job is on a bill, send "Set what is charged" to that bill line.
- **Evidence:** draft refresh only of `paidBefore` `lib/ui/screens/sales/sale_form_sheet.dart:687-699`; price on repair page `service_detail_screen.dart:796-804`, `1119-1145`; overwritten at completion `lib/data/bill_repairs.dart:30-34`.

### 9. "One visit, three phones" is billed one phone at a time (MEDIUM)

- **What's wrong:** The intake supports several phones per visit and prints one job card / one final bill for the visit, but Make the bill puts only the phone being handed over on the new bill. The other Ready phones of the same visit are not offered; the counter must find each one with the Repair button. Meanwhile the old visit "final bill" print still merges all closed jobs of the visit, whatever bills they went on.
- **Where the user meets it:** Customer collects two phones: two hand-overs, two separate bills unless staff know to use the Repair button on the first bill.
- **Cost to the shop:** Two bills, two card charges, two thank-yous for one visit; the visit print disagrees with the bills.
- **Fix:** On Make the bill, offer "2 more phones from this visit are ready: add them" and run each through the same hand-over steps (the `forBill` path that New sale already uses).
- **Evidence:** visit is known `service_detail_screen.dart:159` (`_VisitCard`), `lib/ui/screens/service/repair_print.dart:56-64`; Make the bill passes one line `lib/ui/screens/service/hand_over_page.dart:328-334`.

### 10. Costs follow three different rules on three screens (MEDIUM)

- **What's wrong:** The same two costs are typed on the repair form ("Not known yet" tick, outside cost only), the hand-over ("No cost" chip, empty refused) and the Costs sheet (no chip, an empty box quietly saves 0, both always written). 0 means both "no cost on purpose" and "not known yet", so: the hand-over shows a deliberate 0 as empty and makes staff tap No cost again; a job with an outside person and "No cost" stays on the Outside labour page as "No amount yet" forever. Also the Money card's Edit costs is open to any staff allowed to see costs, on handed-back billed jobs too, while the More menu keeps it to the owner (the database does not enforce either).
- **Where the user meets it:** Owner fixes costs from More; staff hand over a job whose costs were already 0; Outside labour page.
- **Cost to the shop:** Skipped costs saved as 0 (wrong profit, the exact skip fixed on 24 Dec); outside people listed as unpriced; staff changing profit after the bill.
- **Fix:** Use the hand-over's cost boxes (with No cost) in the Costs sheet too, and store "no cost" vs "not known" apart (for example a `costsSet` flag or null for not known), so the prefill and Outside labour page can tell them apart. Gate the Money card's Edit costs with the same `isAdmin` (or "open job only" for staff) as More.
- **Evidence:** Costs sheet `lib/ui/screens/service/service_detail_screen.dart:2189-2287` (empty -> `asAmount` 0 at 2283-2284, writes both at 2099-2106); hand-over prefill hides 0 `lib/ui/screens/service/hand_over_page.dart:168-177`; form tick `lib/ui/screens/service/service_form_sheet.dart:2480-2493`; Outside labour "not costed" when 0 `lib/domain/service/outside_labour.dart:29-32`; Money card button not owner-gated `service_detail_screen.dart:1817`, `1877`; More gated `service_detail_screen.dart:807`; rules open to every member `firestore.rules:267-280`.
- **Overlap:** R-109 is about the hand-over writing back old costs; this is about the sheets disagreeing on empty / 0.

### 11. An advance bigger than the repair is handed back in cash even when the customer is buying more on the same bill (LOW)

- **What's wrong:** Each repair's advance is used only against its own line; anything above it is "change back in cash", written as a Cash refund on the job, whatever way the advance came in and whatever else is on the bill. Elsewhere (lower an advance, return unrepaired) the way it goes back is asked.
- **Where the user meets it:** ₹2,000 advance, repair ₹1,500, plus a ₹800 cover: the bill says give back ₹500 cash and take ₹800.
- **Cost to the shop:** Drawer handling for no reason; a UPI advance refunded as cash in the cash book (as R-104 for split advances).
- **Fix:** Let the extra advance pay the rest of the bill first, and only the remainder be change, asked Cash/UPI like the other refunds.
- **Evidence:** `lib/domain/sales/sale.dart:868-897`, `lib/data/bill_repairs.dart:40-41`.

### 12. A paid advance earns no wallet points (LOW)

- **What's wrong:** Points are given on the bill's counter money, which leaves the repair advance out, and the advance itself never earns points when taken. Two customers paying the same repair price earn different points depending on whether they paid an advance.
- **Where the user meets it:** "This bill earns ₹X" on a repair bill with an advance.
- **Cost to the shop:** Customer complaint / confusion; points rule not the same for repairs and goods.
- **Fix:** Owner to decide: either count the repair's advance in `givePoints` for repair lines, or say on the bill that points are on what is paid today.
- **Evidence:** `lib/data/bill_points.dart:22`, `lib/domain/sales/sale.dart:229-232`.

---

## Count

12 findings: 2 high, 8 medium (one marked likely), 2 low.
