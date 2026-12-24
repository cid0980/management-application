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
