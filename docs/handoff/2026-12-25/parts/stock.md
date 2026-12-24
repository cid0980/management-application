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
