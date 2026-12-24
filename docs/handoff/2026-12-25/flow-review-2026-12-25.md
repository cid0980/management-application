# Shop app flow review — 25 Dec 2026 (main 5ab2911, build 355)

Review only. No app code was changed, nothing pushed. Read from the code; nothing tried on a phone.
Visual page: before/after mockups (published as a private page; HTML copy in this folder: flow-review-visual.html).
Detail with file:line for every item is in parts/ (repairs.md, money.md, stock.md, staff.md, patterns.md, organize-onehand.md, plain-words.md).
R-98..R-135 (docs/RUNTIME_BUGS.md) are not repeated; overlaps are named.

## 1. Flow problems: 50, most harmful first

Root cause behind many: owner-only rules live only in buttons on some screens; the database rules let any staff write bills and customers. And the same job has two or three screens with different rules.

| # | Problem (shop words) | Sev | Fix that reuses the existing flow | Part / overlap |
|---|---|---|---|---|
| 1 | Staff can cancel a finished bill and refund money; phones go back to stock | High | Same owner check as Collect, in the save step and in the rules | money 1 |
| 2 | Anyone can add free wallet credit or take wallet money as cash; money paid into wallet never reaches the cash book | High | Owner only; write a cash book line through the existing expense/income path | money 2, R-121 |
| 3 | Finance company money counts as received on the bill day; "Received" changes nothing; list drops it after 90 days | High | Count it when Received is pressed; keep it on Finance to receive until received | money 3 |
| 4 | Enquiry "Make a bill" types the phone as a text line: the stock phone is never sold and can be sold twice; the alert never shows which phone came in; selling it normally doesn't close the enquiry | High | Match alert opens the phone; Make a bill adds the stock phone through From stock; a sale closes the enquiry | money 5, stock F1, R-99 |
| 5 | One repair can be charged on two bills (hand-over's Make the bill doesn't check waiting or kept bills) | High | Use the New sale picker's check in both places, and again when a waiting bill goes through | repairs 1, R-99/R-105 |
| 6 | After a repair is on a sale bill, the repair page's main button still prints "Final bill, FULLY PAID", even if the bill is part paid | High | Main button becomes Open the bill; repair print shows the bill number and what is due | repairs 2, money 4, R-107 |
| 7 | Salary can be "paid" from the Expense form; the salary card never knows, so it can be paid twice | High | Remove Salary from expense kinds; salary only from the salary card (already writes its expense) | staff 1 |
| 8 | Staff can rate their own job on the shop phone and earn the reward | High | Mark in-shop ratings and give no reward for them (owner to decide) | staff 2 |
| 9 | Scanning the shop's own phone offers "Start a repair" as a customer job; the phone stays sellable on the bench | High | Send it through the existing Send to repair step | stock F3, R-112/R-115 |
| 10 | Three ways to bring products in (product Stock in, supplier purchase, receive); none updates the cost price; same stock can come in twice | High | One flow: supplier purchase; Stock in opens it; it updates cost | stock F6, money 8 |
| 11 | In New sale a repair can go on another customer's bill with no question; their advance, due and points move | Med | Ask, or keep repairs to the bill's customer | repairs 4 |
| 12 | One repair visit gets two rating requests (repair and bill); reward can be paid twice; bill rating asks about "the phone you bought" | Med | One rating per visit, from the bill, with repair questions | repairs 6, staff 3 |
| 13 | The Ready step and its price question can be skipped from the checks card | Med | Checks card opens hand-over only when Ready | repairs 7 |
| 14 | Price is set in two places; a kept draft bill quietly puts back the old price | Med | Draft bill reloads the repair's price like it reloads the advance | repairs 8 |
| 15 | A visit with several phones is billed one phone at a time | Med | Make the bill offers the visit's other Ready phones | repairs 9 |
| 16 | Repair costs follow three rules on three screens (empty saved as 0; "No cost" shows as "No amount yet"; staff can Edit costs after the bill) | Med | One costs sheet (the hand-over step 2) everywhere | repairs 10, R-109 |
| 17 | Cancelling a bill keeps the repair's discount; reopening the repair can fail silently | Med | Clear the discount on cancel; reopen in the same save | repairs 5, money 15 |
| 18 | Hand-over, then New bill on the done sheet, closes the wrong screen; thank-you WhatsApp offered twice (likely) | Med | Close the hand-over page first; one thank-you | repairs 3 |
| 19 | "Sold elsewhere" sells a phone with none of the bill's checks; staff can use it, even on bench or no-price phones | Med | Owner only, same checks as a bill | money 6, R-114 |
| 20 | Staff see what's owed to a seller and can pay the seller from the phone page (owner-only elsewhere) | Med | Same owner check as Owed to sellers | money 7 |
| 21 | A bill saved offline is dated and numbered on the day the internet comes back | Med | Keep the day it was made | money 9 |
| 22 | Home "Today's sales", Reports and the cash book show three different numbers for one day | Med | One number with one name; others say what they count | money 10 |
| 23 | No discount limit for staff; the below-cost warning is hidden from staff (owner to decide) | Med | Warn staff without showing cost | money 11 |
| 24 | Money choices still pre-picked against the "tap it" rule: expense method, Stock in method, wallet Spend, cancel refund, bill Paid box, finance down payment and company | Med | Same tap-to-pick as the 24 Dec fix | money 12, patterns P4 |
| 25 | Enquiry "Call now" alert fires for phones not ready to sell | Med | Alert only when the phone can be sold | stock F2, R-116 |
| 26 | Four different IMEI rules; Buy phone can save a second record of the same phone | Med | One IMEI check used everywhere | stock F4 |
| 27 | The bill's main scan doesn't find repair stickers | Med | Use the scanner's lookup in the bill scan | stock F5 |
| 28 | Phones bought from a supplier are owed under Owed to sellers, not on the supplier's page | Med | Show on the supplier page | stock F7 |
| 29 | Labels row on More sends staff back to Home with no message (also Scanner's Open the registry) | Med | Hide it for staff, or let them in | stock F8, staff 4 |
| 30 | "Sticker out of date" never clears; no reprint ask after a price change | Med | Clear on reprint; offer reprint after Set the price | stock F9 |
| 31 | Offline, an older sticker reads "nothing printed under that number" | Med | Say it can't check offline | stock F10 |
| 32 | Staff can read buy and cost prices, and write bills and customers, straight through the database | Med | Rules match the screens | stock F11, money 16 |
| 33 | Assistant Pay buttons don't land on the payment (wrong month, stale amount, whole Ratings page) | Med | Open the right month / person's pay sheet | staff 5 |
| 34 | "Still to give" shows the whole reward unpaid until payments load | Med | Show "–" while loading, like My day | staff 6 |
| 35 | Buy phone has its own customer box; the hidden-customer fix missed it; duplicate customers | Med | Use the shared customer box | patterns P1 |
| 36 | Customer page never shows what the shop owes them for phones they sold | Med | Show it with the existing Pay seller | patterns P2 |
| 37 | New sale keeps no draft: lost if the app closes, worse now with the repair round trip | Med | Use the drafts store the repair form uses | patterns P3 |
| 38 | Advance bigger than price always goes back in cash, even when other items are on the bill or it was paid by UPI | Low | Take it off the bill total first | repairs 11, R-104 |
| 39 | Repair advance and later balances never earn wallet points (owner to decide) | Low | Owner choice | repairs 12, money 14 |
| 40 | Collect sheet has two copies; the Cash/UPI/Card row is written 13 times; no Cash+UPI split in Collect | Low | One shared pay row | money 13, patterns |
| 41 | Last payment method saved in four places, read by none | Low | Remove | money 16 |
| 42 | After closing time Home and My day still say "You're in" | Low | Read the auto punch-out | staff 7 |
| 43 | Salary and rating rewards are two pay flows; payslip has no reward (design) | Low | Show reward on payslip | staff 8 |
| 44 | Removing staff warns about open tasks, not open repairs | Low | Warn about repairs too | staff 9 |
| 45 | New repair's "No code" and "Can't read IMEI" ticks are never saved on the job | Low | Save like Buy phone's no-ID tick | patterns P5 |
| 46 | Staff see Collect on bill and customer pages and are refused after tapping | Low | Hide, as on the repair page | patterns P6, R-102 |
| 47 | Small money sheets close on a swipe and lose what was typed | Low | Same ask-first as New purchase | patterns P7 |
| 48 | Customers page lacks the black number box other More pages have | Low | Add the shared box | patterns P8 |
| 49 | First sticker from Buy phone differs from a reprint (blank subtitle) | Low | Use the shared print step | stock F12 |
| 50 | Labels list prints through its own copy of the print step | Low | Use the shared print step | stock F13 |

## 2. Organizing: bottom bar, More, Settings

Rule: daily in the bar, weekly on More in a few groups, set-once in Settings, owner-only hidden from staff.
- DECIDED by cid on the call (19:13Z) and being built in another thread: bar is Home, Mobiles, Repairs, Sales, More for owner and staff; Settings inside More (owner only).
- Bar, owner: Home, Mobiles, Repairs, Sales, **More** (Settings moves to a row at the bottom of More).
- Bar, staff: Home, Mobiles, Repairs, Sales, **More** (new 5th tab; More is already a tab in nav.dart, just filtered out).
- Remove the top-right ≡ on Mobiles, Repairs, Sales and Settings. Home's initials circle opens Profile.
- More: Money (Due payments, Expenses, Suppliers, Outside labour, Reports) · People (Customers, Enquiries, Staff, Attendance, Tasks, Ratings, My wallet; Work merged in) · Stock (Products, Labels; Scanner row removed, scan is in every search box) · Setup card (Settings / Label printer for staff, App tours).
- Settings: 9 groups to 5 (Shop, Printing, Money rules, Lists, Staff & setup), no row lost; Import contacts moves here.
- Duplicates (11): More from 3 places; Settings as tab + row + Profile; App tours in 3 places; Scanner from 5 places; Logout/Delete on More and Profile; two pages named Attendance; Suppliers and Outside labour each a page and a Settings list; "wallet" used for customer points and staff reward money.
Full tables: parts/organize-onehand.md.

## 3. One hand

Build 338 (415d52b) covered: sheet buttons pinned at the bottom (~70 sheets), bigger small taps, bigger Buy phone check and photo buttons, Import contacts Add at the foot.
Still left (moves): More only top-right; scan camera Torch and Gallery at the top; signing page Done top-right (cid's 22 Dec choice, ask first); hand-over step 1 Tick all near the top; New sale scan button 36 high; Scanner's big Scan button in the top third; Home scan 32x32; Suppliers New purchase near the top (cid's 22 Dec choice, ask first); plus the rest in parts/organize-onehand.md.
Fine already: date pickers, sticker design + copies sheet, repair picker, enquiry alerts, sticker and paper editors.

## 4. Plain words (Enquiries kept as is)

54 hard words (about 120 keys). Top: Expenses -> Money spent · Suppliers -> Where we buy · Due Payments -> Money to collect · Outside labour -> Work by outside people · Attendance -> Who came in · Labels -> Stickers · Take advance -> Take money now · Technician -> Repair person · Estimate quoted -> Price told · Parts awaiting -> Waiting for parts · Awaiting customer approval -> Waiting for customer OK · Pending Bills -> Bills not paid · Overdue -> Late · Seller's declaration -> Seller's promise form · Punch in/out -> I came / I am going. "Nobody is in yet" -> "No staff came yet". Two "Nobody" warnings are typed in code, English in every language. Tamil and Hindi have all keys; ~120 each to check, many already plain.
Full tables: parts/plain-words.md.

## 5. Changes that ADD a button or screen (judge on their own; friend built the UI)

1. More as a 5th tab for staff (decided by cid; being built).
2. An Owed to sellers row on More (today only a Home row when money is owed).
3. A torch button on the photo camera (none today).
4. A staff view of Labels (if opened to them instead of hidden).
5. Flow #4: the enquiry page shows the phone that came in (a card).
6. Flow #11: a question when a repair goes on another customer's bill.
7. Flow #36: a "Shop owes them" line + Pay seller on the customer page.
8. Flow #15: other Ready phones of the visit offered on Make the bill.
Everything else moves, merges, removes, or changes what an existing button does.

---
# Appendix: detailed parts

---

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

---

# Flow review: sales, bills and money

Read-only review of main at 5ab2911 (24 Dec 2026). Nothing was run on a phone; every finding below was checked in the code. Findings that overlap the open list R-98 to R-135 say so.

## Core bill and money flow as built

1. **New sale** (`sale_form_sheet.dart`): customer (empty means walk-in), lines (stock phone, product, typed item, repair), discounts (line, group, whole bill in rupees, % or agreed price), then Paid by: Cash, UPI, Card, Split or Finance. Also wallet, the repair's advance shown as already paid, and a card charge on the card part.
2. **Complete** (`FirestoreSalesStore.completeSale`): checks stock, takes the wallet part, marks phones sold, takes products off the shelf, takes an invoice number, writes `completed`. Afterwards the form, or the waiting-bills step, gives wallet points (`bill_points.dart`) and hands back the repairs on the bill (`bill_repairs.dart`).
3. **No internet**: the bill is kept as a draft with `pendingCompletion` and completes by itself later (`pending_bills.dart`).
4. **Money owed later**: Collect on the bill page (`_CollectDialog`), or Collect on Due payments and the customer page (`collectOldestFirst`). Both go through `collect()`, which is admin only in the app.
5. **Finance**: the bill counts as fully paid. The finance company's share shows on Due payments under "Finance to receive" until Received is pressed (`financeReceivedAt`).
6. **Cancel** (bill page): stock goes back, wallet money goes back, points are taken back, a refund is recorded by method, and the repairs on the bill are opened again from the screen.
7. **Reading the money**: the cash book (`cash_book.dart`) is built from bills, repairs, expenses, seller payments, "sold elsewhere" and supplier payments. Profit (`profit.dart`) is repairs + phones + products − expenses. Home's "Today's sales" (`board.dart`) is bill totals plus repair money. Position (`position.dart`) shows what is owed and held.
8. **Money out** comes from five places, each with its own sheet: expenses form, Pay seller, Suppliers page purchase, product page "Stock in" with a cost, and wallet Spend with cash back (which writes an expense).

---

## Findings

### 1. Staff can cancel a finished bill and give money back, but cannot collect ₹100 on it
- **What's wrong:** Collecting a balance is admin only (bill page, Due payments, customer page). But "Cancel this bill" on the bill page is shown to everyone. The cancel sheet then refunds up to everything paid (cash, UPI, card, or onto the wallet), puts the phones back in stock and takes the points back. The repository's `cancelSale` has no admin check, and the rules let any member write `sales`.
- **Where the user meets it:** Bill page > More > Cancel this bill, signed in as staff.
- **Cost to the shop:** Cash can leave the drawer as a "refund" with only a typed reason. A sold phone can quietly come back to "In stock". This is the riskiest money action in the app, and it has the weakest check.
- **Severity:** High.
- **Fix that reuses the flow:** Gate Cancel exactly like Collect, using the same `isAdmin` check and refusal message the bill page already uses in `_collect`. Pass `isAdmin` to `cancelSale` as `collect()` does. Staff can still cancel a draft.
- **Evidence:** `lib/ui/screens/sales/sale_detail_screen.dart:273-280` (Cancel shown whenever the bill is not cancelled; no `isAdmin`), `:347-410` (`_cancel` has no admin check), compared with `:288-303` (`_collect` refuses staff). `lib/data/firestore_sales_repository.dart:524` (`cancelSale` takes no `isAdmin`). `firestore.rules:270-283` (catch-all: any member creates or updates `sales`).

### 2. Wallet credit can be made from nothing, by anyone, and wallet money paid in never reaches the cash book
- **What's wrong:** On the customer page, "Add credit" and "Spend" are in More for everyone, with no owner check. "Add credit" takes any amount with a reason such as "Gift" or "Refund", and says "nothing here touches the till". The added credit can then pay a bill (the bill's wallet part) or be taken out as cash with Spend > "Cash back". That writes a "Wallet refund" expense.
  - There is no way to record a customer **paying money into** the wallet, so a real advance taken in cash or UPI is never money in on the cash book.
  - Spend starts on "Nothing back" already picked, which breaks the 24 Dec rule that how money moved is tapped.
- **Where the user meets it:** Customer page > More > Add credit / Spend.
- **Cost to the shop:** Free money can be given and then cashed out by staff. A customer's real wallet top-up is missing from takings and the drawer. When it is spent, it shows as goods paid "from the wallet", which the cash book does not count, so that money is never counted anywhere.
- **Severity:** High.
- **Fix that reuses the flow:**
  - Make Add credit and Spend owner only, like Collect (`collectOldestFirst` has the pattern).
  - Give Add credit the same "how did it come in" choice that Collect uses (`ChoiceRow` Cash/UPI/Card with nothing picked, plus `howPaidError`). Use "Free credit (no money)" as one of the choices, and write paid-in money as a cash book entry.
  - Start Spend with nothing picked.
- **Overlap:** R-121 (a wallet refund counts as an expense in Profit) is the other half of this.
- **Evidence:** `lib/ui/screens/customers/customer_detail_screen.dart:280-291` (both actions, no admin check), `:498-519` (Spend with cash back writes an expense; Add writes nothing), `:560` (`_how = 'none'` pre-picked), `:631-637` ("credit is free" text; there is no method choice for Add). `firestore.rules:270-283` (customers writable by any member).

### 3. Finance company money is counted as received on the bill day, and "Received" changes nothing else
- **What's wrong:** The cash book puts the finance company's share in as money in on the day of the bill (`CashSource.financed`, method = company name). "Received" on Due payments writes only `financeReceivedAt`, which no report reads. So:
  - **(a)** The cash book and Reports count money the finance company has not paid yet.
  - **(b)** The day it really arrives shows nothing, and there is no record of how it arrived (bank or cash).
  - **(c)** Position ("Owed to the shop") leaves finance money out entirely.
  - **(d)** "Finance to receive" reads only the live bill list: drafts, bills with `balanceDue > 0`, and bills changed in the last 90 days. A financed bill always has `balanceDue` 0, so after 90 days unpaid it drops off the list without anyone pressing Received.
  - **(e)** When a financed bill is cancelled, the cash book's cancelled branch keeps only the counter money. The bill day's finance share disappears from past cash books, which goes against the "a cancel does not rewrite last week" rule written right above it.
- **Where the user meets it:** Reports money in / cash book; Due payments > Finance to receive; Reports position card.
- **Cost to the shop:** The money-in total is too high on the bill day. A finance company's unpaid amount can be forgotten after 3 months. Last month's cash book changes when a financed bill is cancelled.
- **Severity:** High.
- **Fix that reuses the flow:**
  - Treat the finance share like a balance collected later. Received becomes a collection-style payment (amount, method, day) through the same sheet as Collect, and the cash book counts it on that day.
  - Until then, show it as "Owed to the shop by finance companies" in Position.
  - Add `financeOpen` (or a `financeReceivedAt == null` query on financed bills) to the live window, next to `balanceDue > 0`, as was done for owed bills.
- **Evidence:** `lib/domain/reports/cash_book.dart:225-233` (finance share in on the bill day), `:136-191` (cancelled branch has no finance entry). `lib/data/firestore_sales_repository.dart:508-521` (Received writes one field only), `:115-121` (live window queries). `lib/domain/sales/payment_methods.dart:53-58` (financed → balanceDue 0). `lib/ui/screens/sales/finance_to_receive.dart:21-28` (built from `repo.sales`). `lib/domain/reports/position.dart:55-56` ("financed bills are the finance company's", not listed). `grep financeReceivedAt` finds it only in sale.dart, the repository and the Due payments card.

### 4. A repair paid on a bill still prints its own "Final bill", which can say FULLY PAID while the sale bill says money is owed
- **What's wrong:** Since 24 Dec, a repair is paid on the sale bill and the job keeps no money of its own (no pickup payment, no credit). The repair page's main button after hand-over is still "Print final bill". It prints the job's own paper (`buildFinalBillPdf`) with its own GST lines and the job number.
  - Its balance is worked out from the job, which has `creditLeft` 0, so it prints "FULLY PAID" even when the sale bill was a credit or part-paid bill.
  - It does not show what was paid on the bill.
- **Where the user meets it:** Repair page of a job handed back on a bill > Print final bill (main button).
- **Cost to the shop:** Two papers for one job that disagree. The customer can hold a "fully paid" paper while owing on the sale bill. That means two tax invoices with GST for the same work.
- **Severity:** High.
- **Fix that reuses the flow:** When `order.onBill`, make the repair page's print step open the sale bill's print (`bill_print.dart`, the same as the bill page). The "Handed back on bill" row on the Money card already links there. Keep the repair final bill for jobs handed back before 24 Dec.
- **Evidence:** `lib/domain/service/next_step.dart:44` (closed → printBill), `lib/ui/screens/service/service_detail_screen.dart:748-753` and `:981` (prints `printRepairPaper`), `lib/ui/screens/service/repair_print.dart:43-64` (final bill for any closed job, no `onBill` check), `lib/data/printing/documents.dart:1551-1597` (GST rows; "FULLY PAID" when `billBalanceDue` is 0), `lib/domain/service/service_order.dart:872-877` (balance comes from `creditLeft` only), `docs/FIELD_MAP.md:54` (job holds no money when on a bill).

### 5. "Make a bill" from an enquiry sells the phone as a typed line, so the phone in stock stays for sale
- **What's wrong:** The enquiry's Make a bill opens the bill with a typed line (brand + model at the quoted price). A typed line moves no stock and links to no phone. The new "a phone came in that somebody asked for" alert points staff at a real stock phone, but finishing that sale from the enquiry:
  - never marks that phone sold, and records no buyer on it;
  - counts no phone profit (typed lines are left out of profit);
  - leaves the phone in In stock to be sold again.

  Also, a bill kept as a draft, or waiting for internet, returns nothing, so the enquiry stays open even though the customer bought.
- **Where the user meets it:** Enquiry page > Make a bill > Complete.
- **Cost to the shop:** Stock is wrong (a sold phone shows as available). Profit is low. The phone can be sold twice. There is no IMEI on the bill for a warranty claim.
- **Severity:** High.
- **Fix that reuses the flow:** When the enquiry names a brand and model, open the bill with the stock picker (`_addFromStock`, the same one New sale uses) filtered to that model, or pass the matched phone from the match alert as `handsetLine(device)`, as the phone page's "Make a bill" does. Keep the typed line only when nothing in stock matches. Mark the enquiry Won when a waiting bill completes, not only on the form's return.
- **Evidence:** `lib/domain/enquiries/enquiry_handoff.dart:13-28` (a typed line "touches no stock"), `lib/ui/screens/enquiries/enquiry_detail_screen.dart:316-334` (Won only when `openSaleSheet` returns a sale), `lib/domain/sales/product_profit.dart:9-11` (typed lines left out of profit), `lib/ui/screens/second_hand/second_hand_detail_screen.dart:566-573` (the phone page's correct way: `handsetLine(device)`).

### 6. "Sold elsewhere" is a second way to sell a phone, with none of the bill's checks
- **What's wrong:** The phone page's More > "Sold elsewhere" marks a phone sold with a price and Cash/UPI/Card. It is shown to everyone (staff too) and on any unsold phone, including:
  - a phone on the bench, and a phone still waiting for the owner's price, which the bill refuses to sell (`completeSale` checks);
  - with no customer, no invoice, no card charge on Card, nothing owed if paid less, no points and no GST.
- **Where the user meets it:** Phone page > More > Sold elsewhere.
- **Cost to the shop:** It goes around every rule the bill keeps, and staff can do it. A phone can be "sold" for any price with no paper trail.
- **Severity:** Medium.
- **Overlap:** R-114 (takes ₹0 and cannot be undone) is part of this.
- **Fix that reuses the flow:** Show it only to the owner, and only when the bill could sell the phone: the same `isSellable` test as the bill picker and `completeSale`. Ask the method with nothing picked, as elsewhere. Better still, run it as a bill with a "Dealer" customer, so it gets an invoice and the usual flow.
- **Evidence:** `lib/ui/screens/second_hand/second_hand_detail_screen.dart:619-629` (only `!device.isSold`; no admin, bench or price check), `:723-738` (`markSold` with price and method), compared with `lib/data/firestore_sales_repository.dart:254-276` (the bill refuses bench / no-price phones). `lib/domain/reports/cash_book.dart:486-495` (counted as money in with no bill).

### 7. Staff see what the seller is still owed, and can pay the seller, though the owner made that page owner only
- **What's wrong:** "Owed to sellers" is owner only (router: "What the shop paid for each phone"). Seller payments on the phone page are hidden from staff (`canSeeMargins`). But two things on the same phone page are shown to everyone:
  - the red "Owed to the seller ₹X" line, which opens Pay seller;
  - More > Pay seller.

  Staff can see part of the buying price and pay out money.
- **Where the user meets it:** Phone page of a phone bought with an advance.
- **Cost to the shop:** It shows what the phone cost, and staff can take money out of the drawer, which is a money-out step the owner keeps for himself everywhere else.
- **Severity:** Medium.
- **Fix that reuses the flow:** Wrap `_OwedLine` and the Pay seller action in the same `canSeeMargins` / owner check the Money card uses, as was done for "Set the price" (`isShopAdmin`) on the same page.
- **Evidence:** `lib/ui/screens/second_hand/second_hand_detail_screen.dart:118` (`_OwedLine` for everyone), `:476-499` (opens `paySeller`), `:583-590` (Pay seller in More, no check), compared with `:427-445` (seller ledger only with `canSeeMargins`). `lib/app/router.dart:72-78` (`/owed-to-sellers` admin only).

### 8. Buying stock from a supplier has two flows with different rules
- **What's wrong:** The Suppliers page purchase is two steps (what was bought, then what was paid). "Nothing / All / Part" is tapped and the method is tapped. The product page's "Stock in" with a cost does the same job (it writes a `supplierPurchases` record) in one box:
  - the Paid box can be left empty, which saves the whole amount as owed without asking;
  - the method starts on **Cash**, already picked;
  - there is no date, no invoice number, and no selling-price step.

  This is the exact problem the 24 Dec two-step change fixed on the Suppliers page.
- **Where the user meets it:** Product page > Stock in, with "What it cost" filled.
- **Cost to the shop:** A supplier can show as fully owed when it was paid, or a UPI payment can be recorded as cash, so the cash book and "you owe suppliers" are wrong.
- **Severity:** Medium.
- **Fix that reuses the flow:** Have the product page's Stock in open the Suppliers page's purchase sheet, with the product and supplier filled in, instead of its own cost and paid boxes. That way there is one purchase sheet.
- **Evidence:** `lib/ui/screens/products/product_detail_screen.dart:682` (`_method = 'Cash'`), `:796-831` (cost, paid and method boxes), `:904-922` (empty Paid = 0 paid), `:534-547` (writes the supplier purchase), compared with `lib/ui/screens/suppliers/suppliers_screen.dart:725-737` and `:1020-1078` (two steps, choices tapped).

### 9. A bill kept while offline is counted on the day the internet comes back, not the day it was paid
- **What's wrong:** A bill completed with no internet waits as a draft. When it completes by itself, `completeSale` stamps `completedAt: now` and takes the invoice number for today. So the money the customer handed over last evening:
  - moves to the next day in the cash book, Home's "Today's sales", Reports and profit;
  - is missing from the evening's drawer count;
  - gets an invoice dated the next day.
- **Where the user meets it:** Home and Reports after an evening without internet; the printed bill's date.
- **Cost to the shop:** The day's cash does not match the drawer, and the invoice date is wrong.
- **Severity:** Medium.
- **Overlap:** Related to the waiting-bill bugs R-99 and R-131, but not the same.
- **Fix that reuses the flow:** Keep the time Complete was pressed on the waiting bill (it already has `createdAt`, or add `completeTriedAt`). Let `completeSale` use it for `completedAt` and the invoice day when the bill is a waiting one. The number still comes off the counter.
- **Evidence:** `lib/data/firestore_sales_repository.dart:409-419` (`_now` for the invoice day; `completedAt: now`), `lib/ui/screens/sales/sale_form_sheet.dart:1435-1450` (queued as a draft), `lib/data/pending_bills.dart:85-90` (completed later with no original time).

### 10. "Sales today" on Home and "takings" in Reports mean different things
- **What's wrong:**
  - **Home "Today's sales":** bill totals completed today (credit not yet paid included, card charge left out, balances collected today left out, repair lines in less their advance), plus repair money actually taken today.
  - **Reports' takings:** bill totals without the repair lines (`goodsTotal`), with repairs counted separately at their charge.
  - **The cash book:** only money that really came in.

  So the same day shows three different numbers, and a credit bill counts as "sales" on Home on the day of the bill and never again.
- **Where the user meets it:** Home till card compared with Reports for "Today".
- **Cost to the shop:** Confusion, and "the app is wrong" reports.
- **Severity:** Medium.
- **Fix that reuses the flow:** Choose one meaning per word. Either Home reads money in from the same cash book function as Reports (`buildCashBook` for today), or both say "Billed" and "Money in" as two labelled numbers.
- **Evidence:** `lib/domain/dashboard/board.dart:271-275` (`s.takings`), `lib/domain/sales/sale.dart:265-271` (`goodsTotal` vs `takings`), `lib/domain/reports/shop_report.dart:221-223`, `lib/domain/reports/sales_breakdown.dart:49`, `lib/domain/service/service_order.dart:1212-1232` (repairs counted as cash).

### 11. A discount has no limit for staff, and the below-cost warning hides from the people most likely to need it
- **What's wrong:** A line discount, a group discount or a whole-bill discount (up to the whole bill) can be given by anyone, with no owner check or cap. The only guard is the "below cost" line, and it shows only to people who can see cost, so staff selling below cost see nothing. A ₹0 bill asks one question and goes through.
- **Where the user meets it:** New sale > discount on a line or on the whole bill, as staff.
- **Cost to the shop:** Money lost with no one noticing until Reports.
- **Severity:** Medium. Likely the owner's decision; no rule says otherwise.
- **Fix that reuses the flow:** Add an owner setting "Staff discount up to ₹ / %" next to the discount groups in Settings > Money. Without the cost figures, tell staff "This is under what the shop paid, ask the owner", reusing `_belowCost`.
- **Evidence:** `lib/ui/screens/sales/sale_form_sheet.dart:1181-1188` (`_belowCost`) and `:1205-1207` (`_costOf` returns null unless `canSeeMargins`). `grep maxDiscount|discountLimit` finds nothing. `lib/domain/sales/sale.dart:590-595` (an oversize discount is only a warning).

### 12. Money choices are still pre-picked in some sheets, against the 24 Dec "tap it, never assumed" rule
- **What's wrong:** Most pay and collect sheets start empty, with "All ₹X" and nothing picked. Several still assume:
  - the expense form starts on **Cash**;
  - product Stock in starts on **Cash** (finding 8);
  - wallet Spend starts on **Nothing back** (finding 2);
  - the bill cancel sheet starts on the bill's own method;
  - the bill's Paid box starts at **0**, with its own "exact" button instead of the shared "All ₹X" (`AmountWithAll`).
- **Where the user meets it:** Expenses > New; Product > Stock in; Customer > Spend; Bill > Cancel; New sale > Payment.
- **Cost to the shop:** A UPI expense saved as cash makes the drawer figure wrong. It also means each sheet behaves its own way.
- **Severity:** Low to medium.
- **Fix that reuses the flow:** Use `String? _method` with `PickError` / `howPaidError` (as `pay_seller.dart` and `collect_dues.dart` do) in each of these, and `AmountWithAll` for the bill's paid box.
- **Evidence:** `lib/ui/screens/expenses/expense_form_sheet.dart:126`, `lib/ui/screens/products/product_detail_screen.dart:682`, `lib/ui/screens/customers/customer_detail_screen.dart:560`, `lib/ui/screens/sales/sale_detail_screen.dart:576-579`, `lib/ui/screens/sales/sale_form_sheet.dart:294`, `:1061-1071`. `docs/CONDITIONS.md:178-183` (the rule).

### 13. Collecting and paying sheets are copied, and none of them offers Split
- **What's wrong:** "Collect from customer" exists twice, nearly line for line: `_CollectDialog` on the bill page and `CollectAllSheet` for Due payments and the customer page. Pay seller, the supplier payment, the expense form and wallet Spend each have their own method row as well. Cash + UPI split is in the bill, the repair advance and Buy phone, but not in any of these, so a customer who pays a balance half cash, half UPI needs two collections.
- **Where the user meets it:** Bill page Collect; Due payments; Pay seller; Supplier pay.
- **Cost to the shop:** Extra taps, and a fix to one copy misses the other, as happened with card charges.
- **Severity:** Low.
- **Fix that reuses the flow:** Make one "Money taken / money paid" sheet (amount with All ₹X, method, card kind, optional split) from `CollectAllSheet`, and use it in all of these places.
- **Evidence:** `lib/ui/screens/sales/sale_detail_screen.dart:415-540` and `lib/ui/screens/sales/collect_dues.dart:132-270` (the two copies), `lib/ui/screens/second_hand/pay_seller.dart:113-121`, `lib/ui/screens/suppliers/suppliers_screen.dart:470-480`, `lib/ui/screens/expenses/expense_form_sheet.dart:378-386`. `grep "'Split'" lib/ui` matches only the bill, the repair form and Buy phone.

### 14. Wallet points are earned only on what is paid at the bill, not on a balance paid later
- **What's wrong:** Points go on `counterPaid` once, when the bill completes. A credit bill paid off next week earns nothing: neither `collect()` nor `collectOldestFirst` gives points. The bill form says "this bill earns ₹X" from what is typed now.
- **Where the user meets it:** Credit customers' wallets; New sale's points line.
- **Cost to the shop:** Customers who pay later lose points, and there is an argument at the counter. Small money.
- **Severity:** Low. Owner to decide whether this is intended.
- **Fix that reuses the flow:** Call `givePoints` from the collect step, keyed per collection (the once-key pattern is already in `wallet.dart`), or say on the form "points on what is paid today".
- **Evidence:** `lib/data/bill_points.dart:17-37` (points on `done.counterPaid`), `lib/data/firestore_sales_repository.dart:428-505` (collect gives none), `lib/ui/screens/sales/sale_form_sheet.dart:2012-2024`.

### 15. Repairs on a cancelled bill are reopened only by the screen, and a failure is silent
- **What's wrong:** Cancelling a bill with repair lines reopens each job from the bill page after the cancel, not inside `cancelSale`, and errors are swallowed. If the app closes or the write fails in between, the job stays "handed back on bill X" with its charge, on a cancelled bill. It still counts in repair profit, and nothing tries again. (The waiting-bills step repairs only the opposite case: a completed bill with an open job.)
- **Where the user meets it:** Bill page > Cancel on a bill with a repair.
- **Cost to the shop:** Repair profit stays in Reports for money that was given back, and the job cannot go on a new bill.
- **Severity:** Low to medium.
- **Fix that reuses the flow:** Add the reverse case to `PendingBillCompleter._check`: cancelled bills whose job still has this `saleId` get `reopenRepairsOnBill`. This is the same self-healing pattern the bill already uses.
- **Evidence:** `lib/ui/screens/sales/sale_detail_screen.dart:398-401`, `lib/data/bill_repairs.dart:54-66` (`catch (_) {}`), `lib/data/pending_bills.dart:59-76` (only completed bills with open jobs).

### 16. Small leftovers
- **"Last payment method" is still saved in four places, but nothing reads it** since bills and advances start with nothing picked. Only the finance company is read back. This is dead code that suggests a behaviour the app no longer has. Evidence: `lib/data/last_payment_method.dart:60` (`of()` is never called; `grep LastPaymentMethod.of` finds nothing), `lib/ui/screens/sales/sale_form_sheet.dart:1505-1510`, `lib/ui/screens/service/service_detail_screen.dart:1116,1955`, `lib/ui/screens/service/service_form_sheet.dart:1520`. Low.
- **Staff can read cost prices through the database.** Each bill's product lines store `costPrice`, and `sales` is readable by every member (rules catch-all). Staff do not see cost on screen, but anyone with the app's database access does. Evidence: `lib/domain/sales/sale_item.dart:209`, `firestore.rules:270-274`. Low (needs a technical person).

---

## Not repeated here (already open)
R-98 (card "to pay" on split, wallet or credit bills), R-99 (the same phone sold twice), R-100, R-101, R-102 (collect on a just-cancelled bill), R-103, R-120, R-121, R-123, R-125 and R-126 all touch this area and still stand.

---

# Flow review: stock, scanning, enquiries, stickers

Read-only review of main at 5ab2911 (24 Dec 2026). Nothing was run on a phone;
every finding below was checked by reading the code (file:line given). R-98 to
R-135 are not repeated; overlaps are named.

## Core stock / scan / print flow as built

1. **Phones come in** through Buy phone only (6 steps, seller, ID, sign). Staff
   may leave the price empty (Needs price); a phone with no price or on the
   bench is not sellable (`isSellable` = stock state + price > 0).
2. **A stock phone goes to the bench** through one shared step,
   `sendStockToRepair` (phone page Repair, Buy phone's "Send to repair"
   switch). It makes a job with `stockDeviceId` and marks the phone repairing.
3. **Products come in** three ways: opening stock on the product form, Stock in
   on the product page (owner may add a cost, which writes a supplier
   purchase), and New purchase on Suppliers (writes the purchase, then moves
   stock in).
4. **Phones and products go out** only when a bill completes (sale store).
5. **Scanning** has four separate lookups: the Scanner page (label registry +
   server fetch + shop records by first 14 IMEI digits), the bill's camera that
   stays open (`findForBill`: phones and products only, exact digits, the
   record's own label number), the bill's Repair scan (registry + job number +
   14-digit IMEI), and the form IMEI boxes (fill brand and model only).
6. **Stickers**: one registry mints numbers (`LabelRepository.assign`). The
   repair page, phone page, product page and Buy phone's Save & print go
   through `sendRecordLabel` (record_label.dart) after the design/copies sheet
   (`pickLabelPrint`). The Labels list has its own copy of the print step.
7. **Enquiries**: a new phone in stock is matched to open enquiries (app:
   `stock_match.dart`; server push on create: `functions/matches.js`). The
   push and the assistant card open the enquiry; the enquiry's Make a bill and
   Start a repair mark it Won.

---

## F1. A customer called for a phone that came in is billed for a typed line, not that phone

- **What's wrong:** The enquiry alert says "Samsung M31 came in, call them". The
  alert and the Call card only open the enquiry; the enquiry page never shows
  which phone came in. On the enquiry, **Make a bill** starts the bill with a
  typed-in line (the phone they *asked* about, at the quoted price), not the
  stock phone. A typed line touches no stock. And when the phone is sold the
  normal way (From stock or a scan), nothing closes the enquiry.
- **Where the user meets it:** Push / assistant Call card, then the enquiry
  page, then Make a bill.
- **What it can cost:** If staff keep the pre-filled line, the phone stays "In
  stock" and can be sold a second time; the bill has no IMEI and no buy price,
  so the second-hand margin and profit for that phone never show; the phone's
  page never says Sold. If they sell it properly from stock, the enquiry stays
  open, keeps counting on Home's Open enquiries tile, and keeps getting match
  alerts for other phones.
- **Severity:** high
- **Fix that reuses the flow:** Carry the matched phone through: the card and
  push route to the enquiry with the phone id, the enquiry page shows "Came in:
  <phone>" with Open phone, and Make a bill puts `handsetLine(device)` (the same
  line From stock and the scan use) instead of the typed line when a match
  exists. When a bill with a second-hand line completes for a customer who has
  an open phone enquiry, mark that enquiry Won with the invoice number, the
  same `setStatus(..., 'Won', outcomeRef:)` call the enquiry page uses.
- **Evidence:** `lib/domain/enquiries/enquiry_handoff.dart:16-28` (a `SaleItem`
  with no source = `LineSource.manual`, "Typed in. Touches no stock",
  `lib/domain/sales/sale_item.dart:27-28,43`);
  `lib/ui/screens/enquiries/enquiry_detail_screen.dart:316-335`;
  `lib/domain/assistant/shop_messages.dart` (card `route: '/enquiries/${e.id}'`,
  from c9f004e); `functions/matches.js:177-189` (push `route` is the enquiry
  only); no enquiry code in `lib/ui/screens/sales/` or the sales stores (grep:
  the only mention is the bill's starting customer, `sale_form_sheet.dart:267`).

## F2. "Call now" for a phone that cannot be sold yet, and the push and the card can disagree

- **What's wrong:** The match takes every phone that is not sold, including one
  on the bench (bought with "Send to repair") and one waiting for the owner's
  price. The same model is always "call now", so a staff buy with no price, or
  a phone going straight to repair, rings the customer. The server checks only
  once, when the phone is created (price at that moment, often none), and uses
  every sold phone of the brand for "last sold at"; the app recomputes live and
  uses only the sold phones the phone has loaded. So the push can say "maybe"
  and the card "call now", or the other way round.
- **Where:** Push notification and assistant card right after Buy phone.
- **Cost:** Customer comes in, the bill refuses the phone ("on the bench" /
  "waits for a price"); staff stop trusting the alert.
- **Severity:** medium
- **Fix:** Match only phones that are `isSellable` (the bill's own rule), or
  show bench / no-price phones as "maybe, not ready yet". Run the server match
  again when a phone first becomes sellable (price set, repair done), keyed the
  same so nobody hears twice; until then the push waits.
- **Evidence:** `lib/domain/enquiries/stock_match.dart:270-276` (only `!d.isSold`),
  `:248-255` (`sameModel || inside`); `functions/index.js:60` (create only),
  `:62-73` (all sold phones of the brand); `functions/matches.js:150`
  (only `isSold` excluded); `lib/domain/inventory/second_hand_device.dart:342`
  (`isSellable`).

## F3. Scanning the shop's own phone offers "Start a repair" as a customer job

- **What's wrong:** The Scanner hides Buy when the phone is in stock, but still
  shows **Start a repair**, which opens the customer repair form. That form does
  not notice the IMEI belongs to a stock phone, so it saves a customer job with
  no `stockDeviceId`, the phone is not marked "being repaired" and stays
  sellable, and the repair cost never reaches the phone. The shared
  `sendStockToRepair` step ("the one way, from everywhere") is skipped. The
  same button also shows when an open repair on that IMEI is already listed,
  making a second job for the same phone. And for a phone in an **open customer
  repair**, Buy this handset is the main button, while the repair page refuses
  Buy until the job is closed and links seller and job (`fromRepair`).
- **Where:** Scan, an IMEI result card.
- **Cost:** A stock phone sold while it is on the bench; a repair that looks like
  money owed by "a customer" (FLOW.md section 5 warns about exactly this: Due
  payments and Reports); duplicate jobs; a customer's phone bought while still
  in for repair with no ID or seller filled.
- **Severity:** high
- **Fix:** On the IMEI card, when `match.inShop` is set, the second button is
  "Send to repair" calling `sendStockToRepair(context, here)`; when an open
  repair is in `match.repairs`, show "Open repair" instead of Start a repair;
  when that open repair is a customer's, Buy goes through the repair page's
  `_buyPhone` rule (close first, `fromRepair:`). In the repair form, warn when
  the typed or scanned IMEI is a stock phone (the form already runs
  `findInShop` for the model fill).
- **Evidence:** `lib/ui/screens/scanner/scanner_screen.dart:499-517` (Buy only
  `if (!inShop)`, Start a repair always); `lib/ui/screens/service/service_form_sheet.dart:571-588`
  (`findInShop` used only for brand/model), `:1172` (`stockDeviceId` only kept
  from an existing job); `lib/ui/screens/second_hand/send_stock_to_repair.dart:16-78`;
  `lib/ui/screens/service/service_detail_screen.dart:881-914` (Buy needs the job
  closed).

## F4. The same IMEI is "the same phone" on one page and "nothing" on the next

- **What's wrong:** Four places compare IMEIs four ways. Scanner and the
  bill's Repair scan: first 14 digits (so 14-, 15- and 16-digit forms match).
  The bill's camera: all digits must be equal. Buy phone's "already on a phone
  in stock" check: the text as typed, trimmed (spaces or dashes make a new
  phone). The repair page's "already in stock" check: one side normalised, the
  other not.
- **Where:** Scan an IMEISV or a *#06# 14-digit number: the Scanner says "in your
  shop", the bill says "Nothing in the shop has the code", and Buy phone lets a
  second record of the same phone be saved.
- **Cost:** Two records of one phone in stock (two stickers, double stock value),
  a phone that cannot be scanned onto a bill.
- **Severity:** medium
- **Fix:** Use `sameImei` / `phoneHasImei` from `shop_match.dart` in
  `findForBill`, `imeiStillInShop` and the repair page's `_buyPhone`, so there
  is one rule.
- **Evidence:** `lib/domain/labels/shop_match.dart:45-62`;
  `lib/domain/sales/scan_to_bill.dart:50-53`;
  `lib/domain/inventory/imei_reuse.dart:12-15,34-44`;
  `lib/ui/screens/service/service_detail_screen.dart:889-892`.

## F5. The bill's scan does not know repair stickers, though repairs now go on the bill

- **What's wrong:** Since f0f57ba a repair can go on a new sale, with its own
  scan inside the Repair list (registry, job number, IMEI). The bill's main
  "Scan to add items" camera (and the scan buttons in From stock and Product,
  which open the same camera) only knows phones and products, and labels only
  through the record's own `labelNumber`, which repairs do not have. A repair
  sticker scanned there says "Nothing in the shop has the code 26xxx".
- **Where:** New sale, Scan, a repair's sticker.
- **Cost:** Staff think the sticker is bad or the job is missing; they type a
  manual line for the repair instead, which skips the hand-over checks and
  costs and leaves the job open (R-105-like double billing later).
- **Severity:** medium
- **Fix:** In `_takeScan`, when `findForBill` finds nothing, try the registry
  entry (`labels.byNumber`) and `findRepairForBill`, and if it is a repair,
  run the same path the Repair list uses (`repairBillBlock`, then checks and
  costs). One resolver for the bill, not two.
- **Evidence:** `lib/ui/screens/sales/sale_form_sheet.dart:510-596` (`_takeScan`,
  no repair case), `:2387-2393, :2412-2418` (pop-up scans go to
  `_scanOntoBill`), `:2676-2720` (`_scanRepair`, the separate one);
  `lib/domain/sales/scan_to_bill.dart:42-75`; `lib/main.dart:655-660` (repairs
  keep no label number of their own).

## F6. Three ways to bring products in, and none of them updates the cost price

- **What's wrong:**
  - A supplier purchase for an **existing** product moves stock in but leaves
    the product's cost price as it was (only a new product gets
    `amount / quantity`). Stock in on the product page with a cost does the same.
    So the product page, the bill's profit (`items[].costPrice` is taken from
    the product) and "Products with no cost price" keep the old or zero cost
    while the supplier page shows the real price paid.
  - Stock in on the product page still has the old money boxes: an empty
    "Paid now" means nothing paid, the way is pre-set to Cash, and there is no
    day. The 24 Dec skip-field fix (Paid now? Nothing / All / Part, how tapped)
    was made only on Suppliers' New purchase.
  - The stock move is written first and the supplier purchase after; if the
    purchase fails, the stock is in with no bill behind it. Suppliers' New
    purchase does it in the other order.
  - Likely: staff can only do Stock in without a cost (owner-only cost box).
    When the owner later enters the supplier's bill on Suppliers and picks the
    product with its quantity, the same delivery goes into stock a second time.
    Nothing links the two.
- **Where:** Product page > Stock in; Suppliers > New purchase.
- **Cost:** Wrong product profit on every later bill; owed-to-supplier wrong
  (whole amount owed when cash was paid); doubled stock counts.
- **Severity:** high
- **Fix:** One stock-in step used by both pages: the Suppliers purchase sheet
  (two steps, Paid now tapped, day) opened from the product page with the
  product filled; on save it moves stock and sets the product's cost price to
  what one piece cost (ask "Use ₹X as the new cost price?" when it differs).
  For staff deliveries, save a "received, bill to come" note on the movement,
  and let the owner's purchase link to it instead of moving stock again.
- **Evidence:** `lib/ui/screens/suppliers/suppliers_screen.dart:553-611`
  (`costPrice: draft.unitCost` only for a new product, `:584`; existing product
  only `products.move`, `:590`); `lib/data/firestore_product_repository.dart:147-148`
  (move writes no cost); `lib/ui/screens/products/product_detail_screen.dart:515-548`
  (move, then `suppliers.add`), `:682` (`_method = 'Cash'`), `:797-835` (paid box),
  `:903-924` (empty paid = 0), `:685-690` (`_canCost` admin only);
  `lib/ui/screens/sales/sale_form_sheet.dart:571` (bill line takes
  `product.costPrice`).

## F7. A supplier who sells the shop phones is owed in two places

- **What's wrong:** A phone bought in Buy phone with a supplier picked records
  the money under Owed to sellers (`sellerPayments`). The supplier's page and
  the Suppliers list total only supplier purchases, and the supplier page lists
  only products. FIELD_MAP already marks this "second-hand phones still P10".
- **Where:** Suppliers > a supplier; Owed to sellers.
- **Cost:** The supplier's "we owe" is too low; the owner can pay the same
  dealer twice or forget a phone debt.
- **Severity:** medium
- **Fix:** On the supplier page, add a "Phones from them" part read from
  `second_hand_mobiles` by the same `sameSupplierName` match, with what is
  owed on each and the shared `pay_seller.dart` sheet; add that owed to the
  supplier's total.
- **Evidence:** `lib/ui/screens/suppliers/supplier_detail_screen.dart:70-90`;
  `docs/FIELD_MAP.md:156`; `lib/ui/screens/second_hand/second_hand_form_sheet.dart:3896-3921`.

## F8. Labels is in staff's menu but opens Home

- **What's wrong:** Labels has no owner-only mark in the menu, so staff see it
  under More > Stock, but its address starts with `/admin`, which sends staff
  back to Home. The Scanner's "Open the registry" button (unknown label) does
  the same. FEATURES.md lists Labels as "Everyone".
- **Where:** More > Labels; Scanner, unknown label.
- **Cost:** A dead end; staff cannot reprint a peeled sticker from the list.
- **Severity:** medium
- **Fix:** Decide once: either move the page to `/labels` (staff can already
  print from record pages, and the registry shows no cost), or mark the
  NavItem `adminOnly` and hide the Scanner button for staff.
- **Evidence:** `lib/app/nav.dart:87`; `lib/app/router.dart:72-73,117`;
  `lib/ui/shell/more_screen.dart:99`; `lib/ui/screens/scanner/scanner_screen.dart:315-320`;
  `docs/FEATURES.md:43`.

## F9. "Changed since the sticker was printed" never goes away, and record pages never say it

- **What's wrong:** A reprint keeps the registry's copy of what was printed
  first, on purpose, so after the owner changes a price and reprints, the Scanner
  and the Labels list keep saying the sticker is out of date. Meanwhile the
  phone and product pages, where the price is changed, say nothing about the
  sticker. A staff buy with no price prints a sticker with no price; after Set
  the price nothing asks to print it again.
- **Where:** Scanner result, Labels list, phone page after Set the price,
  product page after a price edit.
- **Cost:** Old prices on the shelf; staff learn to ignore the warning.
- **Severity:** medium
- **Fix:** Store the copy of the latest print on each reprint (keep the first
  as `firstSnapshot` if wanted), so the warning means what it says. After a
  price change on a phone or product that has a sticker, show "Sticker shows
  ₹X, print again?" calling the same `_label` step.
- **Evidence:** `lib/data/label_repository.dart:244-247` ("The copy is NOT
  refreshed"); `lib/data/firestore_label_repository.dart:394-418`;
  `lib/domain/labels/label_entry.dart:124-133,191`; stale shown only in
  `scanner_screen.dart:384-394` and `label_registry_screen.dart:204-210`;
  `lib/domain/printing/sticker_layout.dart:934-935` (price 0 prints blank).

## F10. Offline, an older sticker is "never printed": the mistake the Scanner was built to stop

- **What's wrong:** Only the latest labels are kept on the phone. Offline (or on
  a slow line past 8 s) the server fetch fails silently and the Scanner says
  "Label N is not in the registry. Nothing has been printed under that number."
- **Where:** Scanner, older sticker, no internet.
- **Cost:** Staff print a second sticker for a phone that has one (the page's own
  header says this is the bug it exists to stop).
- **Severity:** medium
- **Fix:** Remember whether the fetch failed; if so say "Could not check: no
  internet. The sticker may be older than what this phone keeps", and offer
  Try again, not the registry.
- **Evidence:** `lib/ui/screens/scanner/scanner_screen.dart:31-38,117-129`;
  `lib/l10n/app_en.arb:2142,2151`.

## F11. Staff can read buy prices and set selling prices straight in the database

- **What's wrong (likely, owner to decide):** The pages hide cost from staff and
  make a staff buy wait for the owner's price, but the rules let any member read
  every field of `second_hand_mobiles` and `products` (purchase price, seller
  payments, cost price) and write any of them, including `askingPrice`. Only
  `supplierPurchases` is owner-only.
- **Where:** Not on a page; any staff login with a tool or an old build.
- **Cost:** The "staff never see profit" and "waits for the owner's price" rules
  hold only as long as nobody goes round the app.
- **Severity:** medium (security-shaped, but needs a deliberate person)
- **Fix:** Keep buy price and seller payments in an owner-only sub-document (as
  pay is), and refuse staff writes that set `askingPrice` above 0 on a phone
  that had none, in `firestore.rules`, with a rules test.
- **Evidence:** `firestore.rules:264-285` (catch-all read and create/update),
  `:198-200` (only supplierPurchases locked).

## F12. The first sticker from Buy phone differs from every reprint

- **What's wrong:** Buy phone's Save & print builds the phone sticker without the
  registry's title and subtitle; the phone page and the Labels list pass them.
  A design that uses the Subtitle part ("Grade A · IMEI ...") prints it blank on
  the first sticker and filled on a reprint.
- **Where:** Buy phone > Save & print vs phone page > Print sticker.
- **Cost:** Small: a sticker missing a line; looks like the printer dropped it.
- **Severity:** low
- **Fix:** Pass `(entry, view) => LabelPrintJob.phone(stored, number:
  entry.number, title: view?.title, subtitle: view?.subtitle ?? '', price:
  view?.price)`, the same builder as the phone page (better: one shared
  `phoneStickerJob` function both call).
- **Evidence:** `lib/ui/screens/second_hand/second_hand_form_sheet.dart:2004-2012`;
  `lib/ui/screens/second_hand/second_hand_detail_screen.dart:767-778`.

## F13. The Labels list prints through its own copy of the print step

- **What's wrong:** Record pages print through the shared `sendRecordLabel`;
  the Labels list rebuilds the job itself, counts the reprint before the
  sticker goes out, and when the record cannot be read in 5 s (offline, older
  record) prints a bare sticker (number, title, price) without saying so.
- **Where:** Labels > swipe to print again.
- **Cost:** A thinner sticker than from the record's page; a reprint counted for
  a sticker that failed.
- **Severity:** low
- **Fix:** Make the Labels list call `sendRecordLabel` with the entry's kind
  and record id (it already keeps the number), and say when it fell back to
  the label's own copy.
- **Evidence:** `lib/ui/screens/labels/label_registry_screen.dart:245-330`
  (`unawaited(repo.markReprinted)` at `:261` before `printer.printLabel` at
  `:284`; fallback `:270-281`); `lib/ui/widgets/record_label.dart:63-112`.

---

## Checked and fine

- The design and copies sheet is used by every record print (repair page,
  phone page, product page, Buy phone Save & print, Labels list); the printer
  test and editor test stay one copy.
- Needs-price and bench phones cannot reach a bill by picker or scan
  (`isSellable` in `findForBill` and the From stock list).
- Buy phone and the phone page share one Send to repair step and one Pay seller
  sheet.
- A product cost asked on a bill is saved on the product (`missing_cost.dart`).

## Overlaps with R-98 to R-135

- F3 (second job / stock phone as a customer job) sits next to R-112 (a shop
  phone's job closed from hand-over stays "being repaired") and R-115 (stock
  repair cost not reaching the phone): all three are the stock-phone repair
  link breaking.
- F1 (stock phone left in stock after a typed line) can lead to the double sale
  of R-99.
- F2's "no price yet" phones are the same ones R-116 wrongly counts in the
  Mobiles header profit.

---

# Flow review: staff, roles, Home and the assistant

Read-only review of `main` at 5ab2911 (24 Dec 2026). Nothing was run on a phone; every finding was checked in the code. The earlier unfixed list R-98..R-135 is not repeated here. Where a finding touches one of those, the R-number is given.

## Core staff/roles flow as built

1. **Who is who:** the role comes from `members/{uid}.role`. The router sends staff away from `/admin/*`, `/reports`, `/suppliers`, `/outside-labour` and `/owed-to-sellers` (`router.dart:72-78, 117`). More and the page finder hide items marked `adminOnly` (`nav.dart`).
2. **Attendance:** a punch in or out is written by the person, at the server's time, only while online. Closing time is not stored as a punch: the app works out an "automatic" punch out (`day_sheet.dart:97-118`). A punch out added by hand replaces it.
3. **Salary:** the owner's Salary card under each person's month works the pay out live from the punches. **Mark paid** writes the month and a "Salary" expense into `payrollExpenses`, which only the owner can read. **Give advance** works the same way. **Reopen** takes both back.
4. **Rating rewards:** a closed repair, or a finished bill, has "Ask for a rating" (on this phone, or as a link). Each answered rating earns the repair's technician, or the person who made the bill, the rupees set for that many stars. The app works this out every time and never stores it. **Pay**, from the Ratings page, a wallet or the Staff page, opens one shared sheet. That sheet writes a payout and a "Staff reward" expense. It needs internet.
5. **Staff's own view:** the My day card on More shows the punch row, repairs done, phones sold, their rating and the reward still to collect. My wallet and My profile, which links to their payslips, sit behind it.
6. **Owner's view:** Home, the assistant (which sorts messages by fixed rules into Needs you, Money, Staff, and so on), the Staff page (pay, role, reward due) and Attendance (who is in, pay due, requests).
7. **Tasks:** the owner adds them (`/admin/tasks`, with its own +). Staff see and tick only their own (`/tasks`).

---

## Findings

### 1. Salary can be "paid" from the Expense form, which the Salary card never sees, and staff can read that pay
- **What's wrong:** "Salary" is one of the normal expense types, so anyone can choose it in the Expense form (owner and staff). That expense goes into the open `expenses` list. It is not linked to the person's month, so:
  - the Salary card still shows the month as unpaid;
  - the assistant keeps saying last month's pay is not marked paid;
  - a later **Mark paid** writes a second "Salary" expense for the same money.

  The open `expenses` list is readable by every staff member, so the amount and the note ("Salary Ravi Nov") are visible to the whole shop. The payroll collection exists to stop exactly that. More's search box sends the owner the wrong way too: typing "salary" finds only Expenses, because Attendance has no search words. The 23 Dec fix (20e5efa) already treats Salary, advances and Staff reward as "written by their own pages", but only took them out of "Again?". The type list itself was left alone.
- **Where the user meets it:** Home + > Expense, or More > Expenses > +, then pick "Salary". Or More's search box, typing "salary".
- **What it can cost:** a month's salary counted twice in Money out, the cash book and Reports. A reminder that never goes away. One person's pay seen by every colleague.
- **Severity:** high
- **Fix that reuses the flow:** drop "Salary" (and any other kind in `kWrittenElsewhereKinds`) from the kinds the Expense form offers. If someone types it, say "Pay salary from the person's Salary card" and open `/attendance/<uid>`. Old records keep their kind when edited, which `_kinds` already handles. Add "salary pay advance payslip" as search words for `/attendance` in the page finder.
- **Code:**
  - `lib/domain/expenses/expense.dart:20-29` ('Salary' in `kExpenseKinds`) and `:265-268` (`kWrittenElsewhereKinds`, used only by `usualExpenses` at `:253`);
  - `lib/ui/screens/expenses/expense_form_sheet.dart:139-153` (the kinds come straight from the settings list, which defaults to `kExpenseKinds`, `shop_settings.dart:160, 420-421`);
  - `firestore.rules:186-190` (any member creates an expense without a `link`);
  - `lib/data/firestore_expense_repository.dart:61-67` (only *linked* salary expenses are hidden from staff);
  - `lib/data/attendance/salary_repository.dart:464-490` (the real salary path writes to `payrollExpenses`);
  - `lib/domain/assistant/shop_messages.dart:344` (pay due is cleared only by a month marked paid);
  - `lib/ui/screens/search/page_finder.dart:49` (salary leads to `/expenses`) and `:47-62` (no words for `/attendance`).

### 2. Staff can rate their own job on the shop's phone and be paid for it
- **What's wrong:** "Ask for a rating > Customer rates on this phone" opens the customer's rating page full screen on the staff member's own phone. Anyone holding the phone can tap 5 stars. The answer is saved exactly like a customer's: nothing records that it was given at the counter. The rules let the answer through with no sign-in at all. Each answer earns the technician, or the person who made the bill, the reward for that many stars. The owner cannot tell these ratings apart, so he cannot catch it.
- **Where the user meets it:** Repair page (closed job) or Bill page, "Ask for a rating", then "On this phone".
- **What it can cost:** rewards paid for ratings no customer gave, every day and on every job. The Ratings page averages become untrustworthy. (R-129 is a different leak: several links for one job.)
- **Severity:** high
- **Fix that reuses the flow:** keep the one rating request. When it is answered on the shop's phone, stamp it (for example `source: 'counter'`, added to the allowed keys in `firestore.rules:586-600`). Then let the owner choose in Settings > Rating rewards whether counter ratings earn. Or count only link answers, and show "on this phone" on the Ratings page and in the wallet.
- **Code:**
  - `lib/ui/screens/ratings/rating_button.dart:162-183` (`_rateHere` opens `RateScreen(atCounter: true)`);
  - `lib/ui/screens/ratings/rate_screen.dart:68-90` (the same `answer()` as a link; `atCounter` only changes the Done button and the wording);
  - `firestore.rules:586-600` (an update needs no sign-in, and only stars, comment, ratedAt, partStars and picked may change);
  - `lib/domain/ratings/rating_rewards.dart:132-142` and `:146-172` (every answered rating earns).

### 3. One repair handed back on a bill can be rated, and rewarded, twice, and the bill's rating asks about "the phone you bought"
- **What's wrong:** since 24 Dec a repair can be handed back on a bill (from the hand-over page, or with Repair item in New sale). After that:
  - the closed repair has its own "Ask for a rating";
  - the finished bill has another one.

  These are two separate requests for one visit, and each earns a reward: the technician for the repair, the person who made the bill for the bill. A bill's rating page asks about the bill's "sale" part (product quality, "not as told", choice of products), not about the repair. Nobody connected the new hand-over bill to ratings.
- **Where the user meets it:** after a hand-over bill, on both the repair page and the bill page. The customer may get two WhatsApp links for one visit.
- **What it can cost:** two rewards for one visit. Customers are asked twice. A repair's quality is scored under the wrong questions.
- **Severity:** medium
- **Fix that reuses the flow:** a bill made only of repair lines (`LineSource.repair`) shows no rating button of its own: its button opens the repair's request (`requestFor(order)`). A bill that mixes repair and goods lines keeps one request, using the repair's parts. `canRateSale` is the one place to decide this.
- **Code:**
  - `lib/domain/ratings/rating.dart:182` and `:186` (`canRequestRating` = closed, `canRateSale` = completed, with nothing between them);
  - `lib/ui/screens/service/service_detail_screen.dart:772` and `lib/ui/screens/sales/sale_detail_screen.dart:283` (both buttons);
  - `lib/data/firestore_rating_repository.dart:90-147` (separate requests by `orderId` and `saleId`);
  - `lib/domain/ratings/rating_parts.dart:27-31` (a bill gets the `sale` part);
  - `lib/domain/sales/sale_item.dart:30-32` (repair lines).

### 4. "Labels" on More sends staff back to Home, and so does "Open the registry" in the scanner
- **What's wrong:** Labels is listed for everyone. It has no `adminOnly` flag, FEATURES says "Everyone", and the rules let every member read `label_registry`. But its path is `/admin/labels`, and the router sends every `/admin…` path back to `/dashboard` for staff. Three places offer it to staff:
  - the row on More (Stock group);
  - the page finder;
  - the scanner's "Open the registry" button for an unknown sticker number.

  The app tour's Labels chapter also opens it for staff, because its check asks the nav list. `/label-printer` was moved out of `/admin` for this exact reason; Labels was not.
- **Where the user meets it:** a staff member taps More > Labels, or scans a sticker the app doesn't know and taps "Open the registry". They land on Home with no message.
- **What it can cost:** staff can't look up a sticker number, and a dead end looks like a broken app.
- **Severity:** medium
- **Fix that reuses the flow:** give it a route outside `/admin` (for example `/labels`), as was done for `/label-printer`, and keep `/admin/labels` as a redirect. Or, if the owner wants Labels to be his alone, mark the NavItem `adminOnly`, and have the scanner hide the button for staff. That choice is the owner's.
- **Code:**
  - `lib/app/nav.dart:87` (no flag);
  - `lib/app/router.dart:72-74, 117` (`startsWith('/admin')`);
  - `lib/ui/shell/more_screen.dart:99`;
  - `lib/ui/screens/scanner/scanner_screen.dart:318`;
  - `lib/ui/tour/app_tour.dart:621, 639` and `more_screen.dart:136-141` (the tour's `canOpen` asks only the nav list);
  - compare `router.dart:268-273` (`/label-printer`, "not under /admin, so staff can open it").

### 5. The assistant's "Pay" for staff doesn't land on the payment
- **What's wrong:**
  - **"Pay Ravi for November":** the button opens `/attendance/<uid>`. That page always opens on the **current** month, because the route carries no month. So the owner lands on December and has to go back one month to find Mark paid.
  - **The amount** in that message is the month's last *saved* draft. If the month was saved mid-month it is too low. If it was never saved, no amount is shown, while the Salary card and payslip work it out live. The "to pay" chip at the top adds up these figures.
  - **"Give Ravi ₹70 rating reward":** the button opens the whole Ratings page, not Ravi's wallet or the pay sheet the other three doors use.
  - **Ravi's name** in the reward message carries no id, so "Their page" opens `/attendance/?name=Ravi`: the team list, or "Attendance is off".
  - **A staff member's small sheet** shows no money card at all, because `owedTo` is 0 for staff and the "nothing owed" card is skipped for them. The thing the message was about isn't there.
- **Where the user meets it:** the owner taps Pay, or the person's name, on a Staff-group message in the assistant. The same month problem hits staff opening "Payslips" from My profile, who also land on the current month.
- **What it can cost:** the owner closes the wrong month, or pays from the assistant's lower figure. Several extra taps on every pay.
- **Severity:** medium (R-124 is a separate assistant pay bug, about customers who owe)
- **Fix that reuses the flow:**
  - add `?month=YYYY-MM` to the `/attendance/:uid` route and start `MonthSheetScreen` there. Use it in the pay message, in My profile's payslip link (last month once the month is over) and in the late-staff message (today);
  - take the pay message's amount from `payslipsFor`, the same sum as the Attendance strip, not from the saved draft;
  - point the reward message at `/admin/ratings/<key>` (the wallet, with its Pay), or open `showRewardPaySheet` directly;
  - give the reward Mention its uid (`key` minus `uid:`);
  - give the staff kind of the person sheet the same reward or pay figure.
- **Code:**
  - `lib/domain/assistant/shop_messages.dart:979-1006` (pay message `amount: p.amount ?? 0`, route with no month; reward route `/admin/ratings`; reward Mention with no id) and `:351` (amount from the saved month);
  - `:160-161` (staff route);
  - `lib/ui/screens/attendance/attendance_screens.dart:1755` (`_month` = now);
  - `lib/app/router.dart:335-343` (no month parameter);
  - `lib/ui/shell/profile_screen.dart:170-180`;
  - `lib/ui/widgets/assistant/assistant_sheet.dart:771-774` (Pay just opens the route) and `:961-976` (no card for staff);
  - `lib/ui/widgets/assistant/assistant_data.dart:68-83` (`owedTo` returns 0 for staff).

### 6. "Still to give" shows the whole reward as unpaid on the Ratings page, Staff page and assistant until the payments load, while the wallet and My day show "–"
- **What's wrong:** the payments made are read on their own listener, and a read error is swallowed. My day and the wallet wait for that read (`payoutsRead`) and show "–" until it arrives. The Ratings page, the Staff page and the assistant don't wait. With no internet, a slow start, or a refused read, they show "Earned ₹500. ₹0 paid, so ₹500 is still to give", the assistant says "Give Ravi ₹500", and the "to pay" chip counts it.
- **Where the user meets it:** the owner opens the app or the Ratings page on a weak connection.
- **What it can cost:** the owner hands over cash the person was already paid, because the app said to. The app refuses the second payout only when he taps Pay in it, not when he pays by hand.
- **Severity:** medium
- **Fix that reuses the flow:** use the same rule as My day and the wallet everywhere. When `payoutsRead` is false, show "–" for paid and due, disable Pay, and leave reward messages out of the assistant. The simplest place is `RewardData.of`: return no wallets, or wallets marked unknown, until payouts are read.
- **Code:**
  - `lib/ui/shell/my_day_card.dart:182-187` and `lib/ui/screens/ratings/reward_wallet_screen.dart:88, 136-139, 244-246` (they wait);
  - `lib/ui/screens/ratings/ratings_screen.dart:167-171, 535-548`, `lib/ui/screens/shops/staff_screen.dart:641-645, 778-787` and `lib/ui/widgets/assistant/assistant_data.dart:187-193` (they don't);
  - `lib/data/firestore_rating_repository.dart:153-166` (the error is swallowed, so `payoutsRead` stays false).

### 7. After closing time, Home and My day still say "You're in", and the work clock keeps counting, while Attendance and the pay say "punched out at closing"
- **What's wrong:** the automatic punch out at closing is worked out, never stored. Only the owner's Attendance list asks for it (`&& auto == null`). These don't:
  - Home's punch card and the My day punch row (`isInNow`): "You're in since 10:04", with a Punch out button;
  - their work stopwatch (`workedToday`): 11 h at 9 PM;
  - the owner's My day row "2 of 3 are in now" (`whoIsIn`).

  The pay counts only up to closing.
- **Where the user meets it:** staff who forget to punch out see it on Home the same evening. The owner sees it on More's My day card, while Attendance says they left at 6:00.
- **What it can cost:** confusing figures that disagree on two pages, and a staff member who believes their extra hours count. A Punch out tapped late replaces the automatic one, so the day is then paid to that time. That is by design, but the card invites it.
- **Severity:** low
- **Fix that reuses the flow:** one helper, for example `inNowAt(punches, rules, now)`, built on `workDays(...).autoOut` and used by all four places. After closing, the punch row then says "Punched out at 6:00 (automatic)", as the Attendance list already does.
- **Code:**
  - `lib/domain/attendance/day_sheet.dart:97-118` (autoClose), `:442-447` (`isInNow`) and `:454` (`workedToday`);
  - `lib/ui/screens/attendance/attendance_screens.dart:497, 742` (Home and My day) against `:1304` (team list);
  - `lib/domain/dashboard/my_day.dart:107`;
  - `attendance_screens.dart:900` (the clock).

### 8. Salary and rating rewards are two separate pay flows for the same person, and the payslip shows only one
- **What's wrong:**
  - the Salary card, Mark paid and the printed payslip know nothing about rating rewards;
  - the reward pay sheet knows nothing about the month's salary;
  - My profile's "Payslips" shows salary only.

  When the shop pays both at month end, they are two sheets in two places. The person's payslip never says what reward was paid that month.
- **Where the user meets it:** at month end, from the person's month page and from the Ratings page.
- **What it can cost:** a reward forgotten, or paid in cash with the salary and never recorded, so the app later says it's still due. Arguments with staff over what was paid.
- **Severity:** low (a design point for the owner)
- **Fix that reuses the flow:** on the Salary card, under the net, show one line: "Rating reward still to give: ₹70", with the shared Pay sheet behind it. On the payslip, list "Rating reward paid this month", read from the payout records. The money stays separate, as the owner set it up.
- **Code:**
  - `lib/ui/screens/attendance/salary_card.dart` (no reference to rewards);
  - `lib/data/printing/documents.dart` and `lib/domain/attendance/salary.dart` (no reward in the payslip);
  - `lib/ui/screens/ratings/reward_pay_sheet.dart:38-214`.

### 9. Removing a staff member warns about their tasks but not their open repairs
- **What's wrong:** the Remove question counts the person's open tasks. It doesn't count the open repairs still on them, although the member card shows that count just above. After removal, those repairs keep a technician who can't sign in. Any rating on them still earns that person a reward, which then shows only on the Ratings page, not on the Staff page.
- **Where the user meets it:** Staff page > ⋮ > Remove.
- **What it can cost:** jobs nobody picks up, and rewards owed to someone who left.
- **Severity:** low
- **Fix that reuses the flow:** add "N repairs are still on them" to the same question, from the same `openJobs` count, with a link to Repairs filtered to them. A reward still due goes in the same question.
- **Code:** `lib/ui/screens/shops/staff_screen.dart:603-612, 654-659` (the count is there) and `:848-866` (the question counts tasks only).

---

## Looked at and found consistent

- **Paying a reward:** the Ratings page row, a wallet and the Staff page all open the same `showRewardPaySheet`, and Undo takes back the payout and its expense together.
- **Salary advance, Mark paid and Reopen:** all go through one repository, with the expense in the same batch.
- **Pay terms:** set from the Staff page or the Salary card through the same `showPayTermsSheet`.
- **The assistant's Hand over:** reuses the hand-over page (`handOverFromAssistant`).
- **Tasks:** only the owner's Tasks page gets a "New task" +, staff tick their own, and a new task starts with the person signed in.
- **Staff payouts:** staff read only their own (rules and `loadMyPayouts`), and the assistant loads payouts only for the owner.

## Touching earlier unfixed items (not repeated)

- **R-126:** staff who may see cost get today's profit without salaries. The same message's Open button routes to `/reports?period=today`, which sends staff back to Home (`shop_messages.dart:1123, 1161`).
- **R-123:** My day's "Phones sold" counts drafts and waiting bills.
- **R-129:** several rating links for one job (finding 3 is a different double: one visit, two records).
- **R-128:** invites; **R-132, R-134, R-133:** salary card.

---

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

---

# Organize + One hand (read-only review, main 5ab2911)

Read from the code only. Nothing was changed, nothing tried on a phone.
Rule used: daily = bottom bar, weekly = one More page in a few groups,
set-once = Settings, owner-only = fully hidden from staff. Moves, merges and
removals first; anything that ADDS a button or screen is listed on its own.

---

## Look (exact theme values, for mockups)

Font: **Inter** everywhere (`lib/ui/theme/app_theme.dart:143`). Sizes: body 14, bodyLarge 15, bodySmall 12, titles 20, page title on tab pages 22 bold (w700), Home shop name 22 w600, bottom-bar label 12 (w700 active / w500 not).

Colours, green-and-white look (`lib/ui/theme/green_white.dart`), worn by every page the shell shows (`form_look.dart` GreenWhitePage):

| Name | Hex | Used for |
|---|---|---|
| green | #3CC418 | main buttons, + button, active tab icon |
| onGreen | #FFFFFF | words on green |
| greenInk | #1F7A12 | green words on white, active tab label, row icons on More |
| page / surface | #FFFFFF | page and cards |
| surfaceMuted | #F2F3F2 | round buttons, quiet boxes |
| line | #E6E8E6 | card edges, bar top line |
| soft | #E9F9E4 | pale green behind pills/icons |
| ink | #111111 | text |
| inkMuted | #5F6461 | second text, inactive tab |
| mark | #FFE45C | search match highlight |
| waitInk / gradeC | #B45309 | due today, grade C |
| lossInk | #B91C1C | late, loss, errors |
| night | #111111 | Home "today's sales" black box |
| onNightMuted | #C9CDC9 | grey words on black box |
| nightRaised / nightLine | #2C2C2C / #333333 | inside black box |
| nightGreen | #6FE34F | green words on black |
| field edge | #C4C8C5 | outlined button / box edge |
| status soft | good #E9F9E4, wait #FEF3C7, stop #FEE2E2, info #1D4ED8 on #DBEAFE | pills |

Older "Forest" set still used by tab headers and some pieces (`forest.dart`): canvas #EFF2EC, forest900 #102418, lime #9FE870, ink900 #111713, ink600 #566159, late #FEE2E2/#991B1B, due #FEF3C7/#92400E, ready #DCFCE7/#166534.

Shapes and sizes (`app_theme.dart:189-196`, `form_look.dart`):
- Corner radius: boxes and buttons **14**, cards **16** (1px #E6E8E6 edge, no shadow, elevation 0), chips 17, bottom sheets 24 (top corners), tab-page header bottom corners 28, + button 16, search boxes pill (stadium).
- Buttons: Filled = green #3CC418, white words, min 64 x 46, radius 14. Outlined = white, ink words, #C4C8C5 edge, 64 x 46. Text button = soft tinted box (8% of the main colour), bold words, padding 14 x 8. All buttons "press dip" (shrink on press), no ripple colour.
- Bottom bar (`app_shell.dart:488-620`): white bar, 55 high (+ phone's own bar), 1px #E6E8E6 top line, shadow 0x0F000000 blur 16 y -4. Each tab = icon 24 in a 30 box + label 12 under it; active = green icon #3CC418 + greenInk bold label; others #5F6461. No pill/indicator, only a press-shrink (0.8).
- + button: 56 x 56, radius 16, green, shadow 0x24000000 blur 16 y 6, sits 12 above the bar at the right. Its menu fans five 50 round buttons on a quarter circle (radius 176) up and left.
- Round header buttons: 42 (tab header ? and More), 40 on Home; search box 46 high on tabs, 43 on Home, scan button inside it 36 (tabs) / 32 (Home).
- Lists on More/Settings: white cards (radius 16) with ListTile rows, divider indented 56, greenInk icons, grey group heading (titleSmall, #566159) above each card.

---

## Entry points now

### Bottom bar (`lib/app/nav.dart:160-172`, `app_shell.dart:496-499`)

| Who | Tabs (left to right) |
|---|---|
| Owner | Home, Mobiles, Repairs, Sales, **Settings** (5) |
| Staff | Home, Mobiles, Repairs, Sales (4) |

More is NOT in the bar. It opens from the top-right only: Home's initials circle (`dashboard_screen.dart:672`), the round ≡ on Mobiles/Repairs/Sales headers (`tab_header.dart:193`), and ≡ in the Settings title bar (`app_shell.dart:201`).

### + button (`action_dial.dart:89-109`, `app_shell.dart:308-332`)

| Where | What it does |
|---|---|
| Home, More, Settings, Reports, Due payments, etc. | Opens the fan menu: Enquiry, New repair, **New sale** (main), Buy phone, Expense. Everyone. |
| Mobiles / Repairs / Sales | Opens that page's own form directly (Buy phone / New repair / New sale) |
| Expenses, Enquiries, Products, Customers | New expense / enquiry / product / customer |
| Suppliers (owner) | Add supplier (New purchase is a separate button near the top of the list) |
| Outside labour (owner) | Add outside person |
| Tasks (owner) | Add task; staff My Tasks gets the fan menu |

Also: long-press app icon shortcuts (New repair, Buy phone, New bill, Scan) (`app_shortcuts.dart`).

### More page (`more_screen.dart:88-118`), top to bottom

| Group | Row | Owner | Staff |
|---|---|---|---|
| (top) | My day card -> Profile; inside: repairs, phones, rating, "To collect" -> My wallet, who is in -> Attendance | yes | yes |
| (top) | Search box "find a page or setting" | yes | yes |
| Money | Due Payments | yes | yes |
| Money | Expenses | yes | yes |
| Money | Suppliers | yes | - |
| Money | Outside labour | yes | - |
| Money | Reports | yes | - |
| Stock | Products | yes | yes |
| Stock | Labels (sticker registry, `/admin/labels`) | yes | **shown, but opening it throws staff back to Home** (`router.dart:72` blocks `/admin*`) |
| Stock | Scanner | yes | yes |
| Stock | Label printer | - (owner has it in Settings) | yes |
| People | Customers | yes | yes |
| People | Staff | yes | - |
| People | Attendance (only if switched on) | yes | yes |
| People | Import contacts | yes | - |
| Work | Enquiries | yes | yes |
| Work | Tasks / My Tasks | Tasks | My Tasks |
| Work | Ratings | yes | - |
| Work | My wallet (only once rewards set) | - | yes |
| (no heading) | Settings | yes (also a tab) | - |
| (card) | App tours | yes | yes |
| (card) | Logout, Delete my account | yes | yes |

Not in More at all: **Owed to sellers** (`/owed-to-sellers`, owner) — only from a Home row. Search (`/search`) — from Home search.

### Settings (owner only; `settings_screen.dart:166-436`) — 9 groups, ~33 rows

| Group | Rows |
|---|---|
| Help | App tour, Get your shop ready |
| Shop | Your shop (black box), Bill and print details, Language |
| Money | Discounts, Wallet points, Card charge, Rating rewards |
| Phones & stock lists | Brands & models, RAM & storage, Colours, Accessories, Categories, Suppliers (names list), Expense kinds, Outside labour (names list) |
| Repairs | Problems, Lock types, Pre-delivery checklist, Repair warranty |
| Reminders | Morning reminder |
| Printing | Paper designs, Sticker label design, Label printer |
| Staff & money | switch "Staff can see cost and profit", Attendance (setup) |
| Online | Customer links, Ready answers (rating replies) |
| (top / bottom) | Search box; build number line |

### Home (`dashboard_screen.dart`)

| Item | Who | Goes to |
|---|---|---|
| ? (tour) top right | all | tour |
| Initials circle top right | all | More |
| Search box + scan (32) | all | results in place / scanner |
| Today's sales black box: eye (hide money), Day book | eye all, Day book owner | Reports (today) |
| "Repairs" money / "Spent" | all / all | - / Expenses |
| Attendance punch card | all (if on) | - |
| Get your shop ready card | owner until done | setup steps |
| Repairs (late, due today) + All | all | Repairs list |
| Ready for pickup + All | all | Repairs ?tab=Ready |
| Call back today + All | all | Enquiries |
| Board rows: Enquiries, Due payments (owner/costs), Owed to sellers (owner), Owed to suppliers (owner), other tiles (low stock -> Products, draft bills -> Sales, customers) | mixed | each list |

### Record pages: bottom main step + "More" sheet

| Page | Main step at bottom | In its More sheet |
|---|---|---|
| Repair (`service_detail_screen.dart:680-870`) | Start / Mark ready / Resume / Hand the phone back (or Do checks) / Collect due / Print final bill; Rating button when closed | Change status, Edit, Set what is charged, Edit costs (owner), Use part from stock, Remove part, Open phone (stock), Print repair sticker, Print job card, Returned unrepaired, Buy this phone, Print final bill |
| Bill (`sale_detail_screen.dart:260-280`) | Finish this bill / Collect | Print invoice, Cancel this bill (owner) |
| Phone (`second_hand_detail_screen.dart:518-630`) | Sell (make bill) / Set the price / Waits for owner's price | Edit, Pay seller, Print declaration, Send to repair / Repair done, Print sticker, Sold elsewhere |
| Product (`product_detail_screen.dart:380-430`) | Receive / Stock take | Edit, Damaged, Message supplier, Print sticker, Remove (owner) |
| Customer (`customer_detail_screen.dart:255-305`) | Make a bill | New repair, New enquiry, Edit, Add credit / Spend (owner), Remove (owner) |
| Enquiry (`enquiry_detail_screen.dart:290-305`) | Make a bill / Start a repair / Follow up | Edit |

Top bars of these pages: Back (top left), ? help (top right). Task and Expense forms also have Delete (bin) top right.

### Floating assistant (`widgets/assistant/assistant_sheet.dart:750-775`)

Bubble over every page that has the bar. Opens "Today's messages" sheet; each message has one button: Hand over, Collect, Call, Pay, Set price, Open. Enquiry match alerts arrive as a phone notification + a "call" card here.

### Profile (`profile_screen.dart`)

Name, email, Shop (owner -> Settings/Your shop), Role, Language (owner -> Settings/Language), Payslips (staff), Logout, Delete my account.

**Count: 5 owner tabs / 4 staff tabs, 1 + button with 5 menu items + 10 page-specific forms, 21 More rows (+ tours, logout, delete), 33 Settings rows in 9 groups, ~16 Home tap targets, 6 record pages with ~40 More-sheet actions, 6 assistant action kinds.**

---

## Proposed home for each

### Bottom bar

| Who | Proposed tabs | Change |
|---|---|---|
| Owner | **Home, Mobiles, Repairs, Sales, More** | Settings tab -> becomes a row at the bottom of More. Settings is set-once, it should not take a daily slot. |
| Staff | **Home, Mobiles, Repairs, Sales, More** | More added as 5th tab (it already exists in `kBottomNav`, it is just filtered out at `app_shell.dart:497-498`). |

This is the earlier open idea, and it is mostly a MOVE: More is already a tab item in `nav.dart:171`; the bar just skips it. Same look, same tab style.
Then REMOVE the now-duplicate top-right ≡ on Mobiles/Repairs/Sales headers (`tab_header.dart:190-198`) and the ≡ in the Settings title bar (`app_shell.dart:196-205`). Home's initials circle can stay (it is part of the friend's Home design) but should open **Profile**, which is what an avatar means; More is then one thumb tap away in the bar.

### More: 3 groups + a setup card (weekly things only)

| Group | Rows (owner) | Rows (staff) | Change |
|---|---|---|---|
| **Money** | Due payments, Expenses, Owed to sellers*, Suppliers, Outside labour, Reports | Due payments, Expenses | *Owed to sellers is a new row (see "adds") |
| **People** | Customers, Enquiries, Staff, Attendance, Tasks, Ratings | Customers, Enquiries, Attendance, My tasks, My wallet | Enquiries moves from Work; Work group is merged into People (tasks/ratings/wallet are about people) |
| **Stock** | Products, Labels | Products, Labels (only if staff access is fixed; otherwise hide) | Scanner row REMOVED (it is in every search box, Home, and the app shortcut) |
| **Setup** (one card, bottom) | Settings, App tours | Label printer, App tours | Settings moves here from the bar; Label printer for staff stays (they have no Settings) |
| Bottom card | Logout, Delete my account | same | unchanged |

Set-once things on More now, to move out:
- **Import contacts** (owner) -> Settings > Help & setup (it is a one-time job; the Customers page's own menu is the other fit).
- **Label printer** (staff) -> keep, but in the Setup card, not under Stock.
- **App tours** -> keep one copy here; remove "App tour" from Settings > Help (same menu, `settings_screen.dart:171-180`).

Daily things on More: **Customers, Products, Enquiries** are used most days, but the bar has no 6th slot and each is already reachable from the + (new) and from Home rows (open/callbacks). They stay at the top of More's groups. Expenses daily entry is the + menu; the list is weekly, so it stays on More.

### Settings: 5 groups (set-once only)

| Group | Rows | From |
|---|---|---|
| **Shop** | Your shop, Bill and print details, Language, Customer links, Morning reminder | Shop + Online + Reminders merged |
| **Printing** | Label printer, Sticker label design, Paper designs | unchanged (printer first: it is the one people come for) |
| **Money rules** | Discounts, Wallet points, Card charge, Rating rewards, Staff can see cost and profit | Money + the switch from "Staff & money" |
| **Lists** | Brands & models, RAM & storage, Colours, Accessories, Categories, Problems, Lock types, Pre-delivery checklist, Repair warranty, Ready answers, Supplier names, Outside labour names, Expense kinds | "Phones & stock lists" + Repairs + Ready answers |
| **Staff & setup** | Attendance setup, Get your shop ready, Import contacts | Help + Attendance setup + Import contacts |

Nothing in Settings is really daily/weekly work today; the one mismatch is that Settings itself sits on a daily tab. "Morning reminder", "Ready answers" and "Customer links" each have a group to themselves now; merging cuts 9 groups to 5 with no row lost.

### Inside a page's own menu (no change needed)

Record-page More sheets are already in the right place (rare actions in the sheet, the main step at the bottom). Keep them.

### Duplicates found

| Same thing | Reachable from | Proposal |
|---|---|---|
| More | Home initials, ≡ on 3 tab headers, ≡ on Settings bar | One: the bottom-bar More tab. Initials -> Profile. |
| Settings | Owner tab + More row + Profile (shop/language) | More row only |
| App tour(s) | Settings > Help, More "App tours", ? on every page | ? on page + one row on More |
| Scanner | Home search scan, every tab search scan, app shortcut, More row, Sale form scan | Drop the More row |
| Logout / Delete account | More + Profile | Keep on Profile only (More's bottom card goes) — or keep on More and drop from Profile; pick one |
| Language | Settings > Shop + Profile | Profile row is fine as a shortcut; it opens the same page |
| "Attendance" (two different pages, same name) | More > People (daily punch list) and Settings > Staff & money (setup) | Rename the Settings one "Attendance rules" |
| "Suppliers" / "Outside labour" (two things each) | More (people + what is owed) and Settings lists (just names) | Rename Settings ones "Supplier names", "Outside labour names" — or drop the Settings lists if the More pages already add names |
| "Wallet" (two meanings) | Settings "Wallet points" (customer points) vs staff "My wallet" (rating money) | Rename one: "Customer points" |
| Get your shop ready | Home card + Settings > Help | fine (Home card hides when done) |
| Day book / Reports | Home black box + More > Reports | fine (one is today's shortcut) |

### Owner-only leaks / staff gets stuck

- **Labels row shows for staff** (`nav.dart:83`, no `adminOnly`) but `/admin/labels` is blocked for staff (`router.dart:71-73`), so a tap lands them on Home with no message. The Scanner's "Open the registry" button does the same (`scanner_screen.dart:318`). Either mark it owner-only or move its route out of `/admin`. This is a real "staff get stuck" spot.
- Everything else owner-only checked (Reports, Suppliers, Outside labour, Staff, Ratings, Tasks, Import contacts, Settings, Owed to sellers/suppliers Home rows, Edit costs, Cancel bill, Add credit) is hidden from staff.

### Things that would ADD a button or screen (separate, need a yes)

1. **More as a 5th staff tab** — adds one tab to the staff bar (owner bar stays at 5, it is a swap).
2. **Owed to sellers row on More > Money** (owner) — today only a Home row that appears when money is owed.
3. **Torch button on the photo camera** (`shots_camera.dart`) — the photo camera has no flash/torch at all; the scan camera has one.
4. If Labels is opened to staff: a staff view of the registry (route move, not a new screen, but staff would see a page they never saw).

---

## One hand: covered / still left

### Already covered by 415d52b (docs/ONE_HAND_REVIEW.md)

- Small sheets: Save/Pay/Add pinned at the bottom (about 70 sheets).
- Import contacts: Add stays at the foot.
- Buy phone checks: 28 -> 36 high. Small photo tile Retake/Remove: 28 -> 34.
- Home "See all", hide-money eye, Day book: -> 36 high.
- Already good: forms' Save/Next/Back at the bottom, record pages' main step + More at the bottom, + at bottom right, pick lists/"Are you sure?" from the bottom, swipe to call/WhatsApp, cameras' Skip/shutter/Done at the bottom, double-tap zoom, no long press.
- It left as-is (owner's rules): More only from top right, search at top, filters at top, Back top left, × on forms top right, signing page buttons on top, chips 36, ? top right, Suppliers' New purchase near the top. It did not check: Sale form add/scan, hand-over, scanner screens, sticker/paper editors.

### Still left (including features added after 415d52b)

| # | Page | Problem | Fix that moves, not adds | file:line |
|---|---|---|---|---|
| 1 | Every tab + Settings | More is only at the top-right corner (the hardest spot for a thumb), the way into ~20 pages | More tab in the bottom bar; remove the top ≡ | `nav.dart:171`, `app_shell.dart:497`, `tab_header.dart:193`, `app_shell.dart:201` |
| 2 | Scan camera (IMEI, sticker, Sale scan, pickers) | Close, Gallery and **Torch** are in the top row; only zoom is at the bottom. Torch is needed mid-scan with the phone in the other hand | Move Gallery + Torch into the bottom row next to the zoom pills; Close can stay top (Back does the same) | `scan_camera.dart:218-246`, zoom `:249` |
| 3 | Photo camera (Buy phone, repair photos, ID) | No torch/flash at all (dark counter, phone back) | Needs a new button -> listed under "adds" #3 | `shots_camera.dart:543-615` |
| 4 | Photo camera | "Choose from gallery" sits above the bottom row, mid-screen | Fine to reach; could sit in the Skip slot when Skip is not shown | `shots_camera.dart:517-541` |
| 5 | Signature page | Cancel, Undo, Done all on top (owner's rule 2026-12-22). Done is top right: worst corner, and the paper is under the thumb | Move Undo + Done to the bottom edge, keep Cancel top; same buttons | `signature_pad.dart:272`, `:330`, `:354` |
| 6 | Hand-over step 1 (new) | "Tick all" sits at the top right above the list; the bottom button only says "n checks left" | Move "Tick all" next to (left of) the bottom confirm button, or make the confirm press with checks left offer "Tick all" in its sheet | `hand_over_page.dart:458-472`, `:613-640` |
| 7 | Hand-over (new) | Close × top left; Back works too | leave (Back does it) | `hand_over_page.dart:389` |
| 8 | Sale form scan row (new) | Scan button 36 high, shrink-wrapped (smaller than the 44-48 used elsewhere) | Same button, min height 44 | `sale_form_sheet.dart:1584-1592` |
| 9 | Sale form > Repair picker (new) | Search + scan at the top of the sheet; Ready/Open filters under it | Sheet opens from the bottom, so the top is at mid-screen: acceptable. Put the scan button at the sheet's bottom edge if anything | `sale_form_sheet.dart:2641`, `:2971-2974` |
| 10 | Sticker print sheet (new: design + copies) | -/+ are 48, Print pinned at the bottom | covered, nothing to do | `label_print_sheet.dart:110-170` |
| 11 | Scanner page | Mode switch and the big Scan button are in the top third; results push down | Move Scan with camera to the bottom of the page (above the bar), keep the typed box above it | `scanner_screen.dart:211`, `:234` |
| 12 | Home search scan | Scan button inside the Home search box is 32 x 32 (tabs are 36) | Same button, 40 | `dashboard_screen.dart:758-766` |
| 13 | Lists (Mobiles/Repairs/Sales/More/Settings) | Search box + filters at top | Leave (owner's rule; keyboard comes up anyway). With More in the bar, More's own search box is less needed for finding pages | `tab_header.dart:200+`, `more_screen.dart:205` |
| 14 | Suppliers | New purchase button near the top, + adds a supplier | Swap: + = New purchase (daily), Add supplier into the page's list end (owner picked this on 22 Dec, so ask) | `app_shell.dart:322` |
| 15 | Task / Expense forms | Delete bin top right | Leave: a rare, destructive step is safer out of the thumb's way | `task_form_sheet.dart:289`, `expense_form_sheet.dart:291` |
| 16 | Date / time pickers | Bottom sheet, quick-answer chips, wheels, Done at the bottom | covered, nothing to do | `widgets/date_sheet.dart:58-170` |
| 17 | Enquiry match alerts (new) | Phone notification (system) + assistant card at the bottom | covered, nothing to do | `reminder_scheduler.dart:484` |
| 18 | Sticker / paper editors (Settings) | Long scroll to Save; Save bar at the bottom | owner-only, set-once: leave | `sticker_editor.dart:1896-1910`, `paper_editor.dart:564` |

Left-over counts: 18 checked, 10 need a move, 1 needs a new button (torch), 7 are fine.

---

# Plain words review (English labels)

Source: `lib/l10n/app_en.arb` on main 5ab2911 (3,626 keys). Read-only review, nothing changed.
"Enquiries" / "Enquiry" left as they are (owner's choice).

Good news first: the bottom bar is already plain (Home, Mobiles, Repairs, Sales, Settings, More), and most long lines are already written in simple sentences. The hard words sit mostly in the **More page row names**, **Settings**, **statuses** and a few **repair/bill words** (advance, estimate, technician, declaration, grade, bench, punch).

## 1. More page / Settings / page names

| Key(s) | Now | Simple word | Where it shows |
|---|---|---|---|
| navExpenses, navDialExpense | Expenses / Expense | Money spent / Spend | More > Money row, page title, + button |
| navSuppliers, supplier, fieldSupplier | Suppliers / Supplier | Where we buy / Seller shop | More > Money row, product form, stock receive |
| navDuePayments | Due Payments | Money to collect | More > Money row, page title |
| outsideLabour | Outside labour | Work by outside people | More > Money row, repair page |
| outsideLabourPayButton | Pay outside labour | Pay outside worker | Outside work page button |
| navReports | Reports | Shop numbers | More > Money row |
| navDashboard | Dashboard | Home | Drawer / More search (bottom bar already says Home) |
| navSecondHand | Second-Hand | Old phones | More search, page title (tab already says Mobiles) |
| navProducts | Products | Items for sale | More > Stock row |
| navLabels | Labels | Stickers | More > Stock row |
| labelPrinter | Label printer | Sticker printer | More > Stock row, Settings |
| navScanner | Scanner | Scan | More > Stock row (tab already says Scan) |
| navAttendance | Attendance | Who came in | More > People row |
| navImportContacts, importTitle | Import contacts | Add from phone contacts | More > People row |
| navRatings | Ratings | Customer stars | More > Work row |
| navMyWallet | My wallet | My points | More > Work row (staff) |
| navLogout | Logout | Sign out | More page bottom |
| settingsRepairAlarms | Repair alarms | Repair alerts (ring) | Settings row |
| setPapers / setPapersSub | Paper designs | Bill look | Settings > Printing |
| setLabelDesign | Sticker label design | Sticker look | Settings > Printing |
| preDeliveryChecklist | Pre-delivery checklist | Checks before giving back | Settings > Repairs |
| setRewards | Wallet points | Customer points | Settings > Money |
| ratingRewardsTitle | Rating rewards | Gift for good stars | Settings > Staff & money |
| setRatingAnswers | Ready answers | Quick answers | Settings |
| publicWebAddressTitle, publicWebAddress | Customer links / Public web address | Link for customers | Settings > Online |
| lpDarkness | Darkness | Print dark / light | Settings > Label printer |
| lpLanguage, lpLangTspl | Printer language / TSPL label printer | Printer type / Sticker printer (TSPL) | Settings > Label printer |
| notifExactButton | Allow exact alarms | Ring on time | Settings > notifications check |
| shopGstin | GSTIN | GST number | Settings > Your shop |
| openTheRegistry, registryCouldNotLoad, labelNotInRegistry | Open the registry / ...label registry... / not in the registry | Open sticker list / sticker list did not open / not in sticker list | Labels page, scan result |

## 2. Buttons

| Key(s) | Now | Simple word | Where it shows |
|---|---|---|---|
| repairsTakeAdvance | Take advance | Take money now | Repair form |
| salGiveAdvance | Give an advance | Give money early | Staff pay page |
| assignAndPrintLabel | Assign and print a label | Give sticker and print | Phone / product page |
| printDeclaration, printDeclarationTitle | Print declaration / Purchase declaration | Print seller form | Buy phone flow, phone page |
| sendToTheBench, movedToTheBench | Send to the bench / Moved to the bench | Send to repair / Sent to repair | Repair form, Home |
| takeInAHandset, buyThisHandset, scanModePurchase | Take in a handset / Buy this handset / Buy a handset | Take in a phone / Buy this phone / Buy a phone | Home, scan, Mobiles |
| collectDueButton, collectDueTitle | Collect {amount} due / Collect a due payment | Get {amount} / Get money owed | Customer page, Due page |
| billDiscountButton, discountAdd | Discount on the whole bill / Add discount | Less on the whole bill / Give less price | Bill form |
| changePrice | Change price or discount | Change price | Bill line |
| attPunchIn, attPunchOut, attAddPunch | Punch in / Punch out / Add a punch by hand | I came / I am going / Add time by hand | Attendance, My day |
| editPurchase | Edit purchase | Change buy details | Phone page |
| apply | Apply | Use / OK | Filters, discounts |
| idScanDiscardYes, idScanDiscardTitle | Discard / Discard the scanned details? | Throw away / Throw away the scan? | ID card scan |
| inviteSomebody, invite | Invite somebody / Invite | Add a person / Add | Staff page |

## 3. Statuses

| Key(s) | Now | Simple word | Where it shows |
|---|---|---|---|
| statusReceived | Received | Phone came in | Repair list, repair page chip |
| statusInProgress | In progress | Repairing | Repair status |
| statusPartsAwaiting | Parts awaiting | Waiting for parts | Repair status |
| statusAwaitingApproval | Awaiting customer approval | Waiting for customer OK | Repair status |
| statusCompleted | Completed | Done | Repair status |
| statusReady | Ready for pickup | Ready to give | Repair status |
| returnedUnrepaired, historyReturned | Returned unrepaired | Given back, not fixed | Repair status / history |
| stateBeingRepaired | Being repaired | In repair | Old phone status |
| tilePendingOrders, tilePendingBills, homeRowPendingBills | Pending Orders / Pending Bills | Repairs not done / Bills not paid | Home tiles |
| tileOverdue, tabOverdue, lifeOverdue, overdueServiceOrders | Overdue / Overdue service orders | Late / Late repairs | Home, repair tabs |
| homeDueCustomers, homeNoCredit | {n} customers pending / No pending credit | {n} people owe money / Nobody owes money | Home |
| supplierSettled, notSettledTitle, notSettledNothing | Settled / Not settled yet / Everything is settled. | Paid off / Not paid yet / All paid | Supplier page, Reports |
| draftStatus | Draft | Not finished | Bills |
| notGraded, gradeNamed, storedGrade | not graded / Grade {g} / Stored grade | no grade yet / Grade {g} (A best) / Saved grade | Phone page |

## 4. Lines and errors with hard words

| Key(s) | Now | Simple words | Where it shows |
|---|---|---|---|
| technician, benchNoTechnician, technicianChanged | Technician / No technician yet | Repair person / Nobody fixing it yet | Repair page, Home bench |
| estimateQuoted, useEstimateAmount, profitAtEstimate, estimateAndSchedule | Estimate quoted / Estimate {amount} / Profit at the estimate / Estimate & schedule | Price told / Told price {amount} / Profit at told price / Price and date | Repair form & page |
| advancePaid, repairAdvancePaid, advanceWhatHappened, advanceHowBack | Advance paid ... | Paid before / What happened to the {amount} paid before | Repair page, hand-over |
| declarationTitle, tileDeclaration, wizDeclaration, sellerSigned | Seller's declaration / Seller has signed the declaration | Seller's promise form / Seller has signed | Buy phone flow |
| condition, wizConditionTitle, describeCondition, conditionAndGrade | Condition / What condition is it in? | How is the phone? / Phone looks | Buy phone flow |
| criticalCapsGrade | Critical — caps the grade | Big problem — grade goes down | Phone check |
| warrantyExpiry, warrantyUntil, warrantyEnded, repairWarranty | Warranty ends on / Under warranty until | Free fix ends on / Free fix till {date} | Phone, repair bill |
| accessoriesIncluded, optionAccessories | Accessories included | Charger, box, cover given | Buy / repair form |
| device, deviceCameIn, leftWithTheDevice | Device / Device came in / Left with the device | Phone / Phone came in / Left with the phone | Repair form |
| handOverCard, tourRepair15T | Before hand-over | Before giving back | Repair page |
| quantity | Quantity | How many | Product / bill |
| category, notCategorised | Category / no category | Type / no type | Products |
| gross, widgetNet | Gross / Net {amount} | Total / Left after spend {amount} | Reports, widget |
| howMarginMadeUp, figMargin | How the handset margin is made up / Second-hand margin | How profit came / Old phone profit | Reports |
| attOvertime, attOvertimeTitle, salOvertime | Overtime | Extra hours | Attendance, pay |
| salDeduction, salAddLine | Deduction (−) / Bonus or deduction | Cut (−) / Add or cut | Staff pay |
| purchaseResumed | Carried on from an unfinished purchase | Started again from last time | Buy phone form |
| checklistEmpty | ...nothing to verify... | ...nothing to check... | Settings > checklist |
| idScanSavesCustomer, goesOnTheRecord, returnNeedReason | ...customer's record / Goes on the record | ...saved with this customer / Saved for later | Forms |
| offlineBanner | Offline — work is saved on this phone and uploads... | No internet — saved on this phone, sends later | Top of every page |
| enterValidNumber | Enter a valid mobile number | Type a correct 10-digit number | Customer forms |

## "Nobody" labels

| Key | Now | Where it shows | Note |
|---|---|---|---|
| myDayNobodyIn | Nobody is in yet | **More page, My day card** (who is in today; tapping opens Attendance) | This is the one the owner saw. Simpler: "No staff came yet" |
| ratingsNobody | Nobody named | Ratings page, rating with no staff picked | "No staff picked" |
| taskTabUnassigned | Nobody yet | Tasks tab name + task form | "Not given" |
| nobodyYet | nobody yet | Repair form / repair page (who is fixing) | "not given yet" |
| nobodyInBookYet | Nobody in the book yet | Customers page empty | "No customers yet" |
| nobodyWaitingToJoin | Nobody is waiting to join | Staff page | "No new staff waiting" |
| customerSearchNobody, nobodyOnThatNumber(Bill) | Nobody found / Nobody in the book on that number | Customer search, bill/repair form | "No customer with this number" |
| (not in arb) | 'Nobody is on this job yet' (domain/service/order_validation.dart:166), 'Nobody recorded as having taken this' (domain/enquiries/enquiry.dart:348) | Form warnings | Hard-coded English, not translated at all |

"Book" for the customer list ("in the book") is also a hard idea; "customer list" is plainer.

## Tamil / Hindi

- `app_ta.arb` and `app_hi.arb` both exist with the **same 3,626 keys** as English (0 missing either way).
- Keys in the tables above: **about 120 keys** (54 table rows). Each would need its Tamil and Hindi line checked to stay in step = ~120 Tamil + ~120 Hindi.
- Many Tamil/Hindi lines are **already plain** (Dashboard -> முகப்பு / होम, Second-Hand -> பழைய மொபைல்கள் / पुराने मोबाइल, Pending Bills -> முடிக்காத பில்கள் / अधूरे बिल), so for those only English changes; the translations just need a look, not a rewrite.
- The 2 hard-coded "Nobody..." warnings are English-only in every language today.
