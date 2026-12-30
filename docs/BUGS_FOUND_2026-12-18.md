# Bugs found 18 Dec 2026 (using the app like a shop worker)

Checked in the web preview with the practice data, phone size.

**Read again against the code on 30 December 2026.** Fixed before that day: 1,
2, 6, 7, 8 (and 9, 30, 32 with it), 15, 21, 26. Fixed on that day, with tests:
10 (UPI or card over the bill asks "Is the amount right?"), 17 (no "12:00
AM"), 22 (phones and products), 23 (the thank-you says what is still owed), 33
(Undo on the message), 34 (Go to Home), 24 (one count of items, by pieces, on
the form and the list). Gone with later changes: 3, 27 (Attendance is not in More
while it is off).

All looked at again on 30 December. Gone with later changes: 4, 11, 13, 18, 19,
25. Fixed: 12 (tapping "Where is it now?" opens the statuses), 20 (Search says
Repairs and Mobiles, and a status in the same words as its list), 28 (Search
and Label printer have their own names; a test checks every page), 29, 31 (the
status it has now is on top, ticked). Left as they are: 5 ("Waiting For Spare"
is only in the practice data, an old status word from another build), 14
(practice data), 16 (a call-back due today that is late is both).

## 1. Home lists the same repair twice
- **Where:** Home, Repairs card. Also the Repairs header ("2 late · 1 due today").
- **Steps:** have a repair promised for earlier today, now past.
- **Seen:** it shows under "Late" and again under "Due today".
- **Expected:** only under "Late".
- **Cause:** `serviceAlerts` in `lib/domain/service/order_list.dart` fills
  `dueToday` from the "Due Today" tab, which also matches late jobs.
- **Status:** a fix and a test are in the working copy, not committed
  (`dueToday` leaves out overdue jobs; test in `test/domain/order_list_test.dart`).

## 2. New sale: you can reach Payment with an empty bill
- **Where:** New sale, step 1.
- **Steps:** open New sale, press "Next: Payment" with no customer and no items.
- **Seen:** it goes to Payment. Only "Complete sale" sends you back with errors.
- **Expected:** step 1 is checked when you press Next.
- **Options drawn:** on the owner's Claude account (A / B / C).

## 3. New sale: "Nothing on the bill yet" shows under the wrong field
- **Where:** New sale, step 1, after the errors show.
- **Seen:** the error is under "Discount for".
- **Expected:** under "Items".

## 4. Home: the + button covers the Open enquiries count
- **Where:** Home, "Also on the board".
- **Seen:** the round + button sits over the "4 >" on Open enquiries.

## 5. Repairs: job labels don't match
- **Where:** Repairs list.
- **Seen:** "In progress", "Parts awaiting", "Waiting For Spare": mixed capitals,
  and the last two seem to mean the same thing.

## 6. Repair: an advance bigger than the estimate is taken silently (money)
- **Where:** Take in a repair, step 3 "Money and dates".
- **Steps:** Estimate quoted ₹500, Advance paid ₹1,000, Save.
- **Seen:** saves with no warning. The form says "Left to pay ₹0". The Repairs
  card says "Paid" and shows no price. The job's Money section shows
  Advance ₹1,000 against Estimate ₹500, and the ₹500 extra is not shown
  anywhere as owed back to the customer.
- **Expected:** a warning (or a block) when the advance is more than the
  estimate, or the extra shown as owed back.

## 7. Repair take-in: you can skip steps with required fields empty
- **Where:** Take in a repair, steps 1 and 2.
- **Steps:** open Take in, press Next twice with nothing filled in.
- **Seen:** you reach step 3. Only Save sends you back to step 1 with errors.
- **Expected:** each step is checked when you press Next (same as bug 2 in New sale).

## 8. The "bill done" popup never goes away
- **Where:** every page, after completing a sale.
- **Steps:** complete a sale, press "Not now" on the WhatsApp prompt, then
  use other pages for several minutes.
- **Seen:** the "INV-… ₹18,500 Open" popup stays at the bottom of every page,
  over the repair form (covers Photos and Device came in), the job page and
  the Customers list.
- **Expected:** it goes away after a few seconds or when you leave Sales.
- **Worse than it looks:** on a repair's page it sits exactly over the main
  button ("Mark ready", then the hand-over button). After any sale, staff
  can't move a repair along. The same happens after "Mark ready": the
  "Status: Ready for pickup / Tell the customer" popup stays and covers the
  hand-over button. Going back to the list doesn't clear it. In the browser
  preview, swiping it down or sideways didn't clear it either (a finger
  swipe on a phone may work); only reloading the app did.
- **Cause (likely):** every popup (SnackBar) with a button
  (`SnackBarAction`) stays until it is closed, unless the code sets
  `persist: false` or `duration` with `persist: false`. The app has 9 of them
  in 8 files (`grep -rn SnackBarAction lib`), e.g.
  `lib/ui/screens/sales/sale_form_sheet.dart` around line 787.

## 9. Customers: the Add button was hidden (only while bug 8's popup was up)
- **Where:** More › Customers.
- **Corrected later:** on a fresh start the page's own "Add" button shows,
  stacked next to the round + (same as bug 18). It was hidden only while the
  stuck "bill done" popup from bug 8 was on screen; then only the round + was
  reachable, and it opens the general menu (icons only, no "Add customer").
- **So:** fixing bug 8 and bug 18 fixes this.

## 10. UPI or card overpayment shows "Change to give back"
- **Where:** New sale, Payment, with UPI or Card.
- **Steps:** bill ₹18,500, pay by UPI, type ₹20,000.
- **Seen:** "Change to give back ₹1,500", the same as for cash.
- **Question:** with UPI or card, more than the bill is most likely a typo.
  Should it warn instead?

## 11. Repair take-in: the issue picked doesn't show above the search box
- **Where:** Take in a repair, step 2 "What is wrong?".
- **Seen:** after picking "Display broken" the space above the search box
  stays empty. Only the chip turns green, and it can scroll off to the side.

## 12. Repair page: tapping a step on "Where is it now?" does nothing
- **Where:** a repair's page, the Received / Working / Ready / Handed back line.
- **Seen:** tapping "Ready" or "Handed back" does nothing, with no message.
  It looks tappable. The real button is at the bottom (and was hidden by
  bug 8, so a worker has no way forward at all).
- **Question:** make the steps tappable, or make them look less like buttons?

## 13. The + menu stays open when you change page
- **Where:** any page with the round + button.
- **Steps:** open the + menu, then go to another page.
- **Seen:** the menu is still open on the new page.

## 14. Practice data: the phones' IMEIs are not valid
- **Where:** `lib/data/demo_stores.dart` (practice / tour data).
- **Seen:** 354879104523681 (Galaxy A54) and 861234509876543 (Redmi Note 12)
  fail the IMEI check digit, so the app's own Buy form would refuse them. Only
  practice data, but a tour shows phones the app itself calls wrong.

## 15. Enquiry: the name error says "Seller's name"
- **Where:** Enquiries › Record › Add new customer.
- **Steps:** leave Name empty, press "Save & select".
- **Seen:** the error under Name reads "Seller's name". This person is asking
  to buy, not selling. The wording looks copied from the Buy phone form.
- **Expected:** "Customer's name" (or the same words the other forms use).

## 16. Enquiries: an overdue call-back also shows under "Due today"
- **Where:** Enquiries, "Due today" filter.
- **Seen:** Priya's call-back at 4:00 PM today is marked Overdue and is also
  the one entry under "Due today". Same as bug 1, on another page. The Repairs
  "Due today" filter does the same.

## 17. Call-back times show "12:00 AM" when no time was picked
- **Where:** Enquiries list.
- **Seen:** "Ring back 16/12/2026, 12:00 AM", "Ring back 20/12/2026, 12:00 AM".
  Midnight is not a real call-back time; it means no time was set.
- **Expected:** show only the date when there is no time.

## 18. Pages with their own add button show two stacked add buttons
- **Where:** Customers ("Add"), Enquiries ("Record"), Expenses ("Add
  expense"), Products ("Add"), Tasks ("Add task").
- **Seen:** the page's dark button and the app-wide round + sit on top of each
  other at the bottom right, and the dark one covers the amount or badge of
  the row behind it (e.g. the 17/12 expense amount, and on Tasks the second
  task's "Done" button).

## 19. Pages under More highlight "Repairs" in the bottom bar
- **Where:** Expenses, Due Payments, Products, Attendance, Tasks.
- **Seen:** the bottom bar shows Repairs as the current tab.
- **Expected:** no tab highlighted (as on other More pages) or the right one.

## 20. One thing, three names
- **Seen:** the bottom tabs say "Repairs" and "Mobiles", but Home search groups
  results as "Service" and "Second-Hand". Search also writes "In Progress"
  where the Repairs list says "In progress". The Home link "Daybook" opens a
  page called "Reports".

## 21. A cancelled bill still shows money due
- **Where:** a sale's page after "Cancel this bill".
- **Steps:** bill ₹798, pay ₹300, Complete; open it; More › Cancel this bill,
  give ₹300 back.
- **Seen:** the bill says "Cancelled" but still shows "₹498 due" in red and
  "Balance ₹498".
- **Expected:** nothing due on a cancelled bill. (Due Payments does leave it
  out, so only the bill's own page is wrong.)

## 22. Cancel bill: says only handsets go back on the shelf (wording only)
- **Where:** Cancel this bill sheet, and the message after it.
- **Seen:** "Any handsets on this bill go back on the shelf" / "the handsets
  are back on the shelf", even when the bill had only products.
- **Checked:** products do go back. Car phone holders went 3 → 2 after a
  sale and 2 → 3 after cancelling it. Only the words are wrong.
- **Expected:** "Everything on this bill goes back on the shelf" (or name
  phones and products).

## 23. The thank-you WhatsApp hides money still owed
- **Where:** after completing a sale that is not fully paid.
- **Seen:** the message reads "Bill INV-…: ₹798" with nothing about the ₹498
  still owed (the popup after it does say "₹498 still owed").
- **Question:** should the message mention the balance?

## 24. New sale: "Items 1" and "2 items" on the same screen
- **Where:** New sale, Payment step.
- **Seen:** the summary says "Items 1" (lines) and the bottom bar says
  "2 items" (pieces) for one line of 2 holders.

## 25. Tasks: the selected filter can't be read
- **Where:** Tasks, the filter row.
- **Seen:** the selected "To do" chip is black text on a black chip.

## 26. Tasks: "Done" has no undo
- **Where:** Tasks.
- **Seen:** tapping Done removes the task from To do at once, with no
  "Undo" and no message. A wrong tap is easy to miss.

## 27. Attendance: dead end
- **Where:** More › Attendance.
- **Seen:** "Attendance is not switched on for this shop." and nothing else.
- **Found later:** the switch is in Settings (search "attendance" finds
  Settings › Attendance). The page should say so, or link to it.

## 28. Two pages titled "Shop Manager"
- **Where:** Home search, and the money-owed-to-sellers page
  (`/owed-to-sellers`, "You owe no seller anything").
- **Seen:** the title bar says "Shop Manager" (the app's name) instead of
  the page's name, e.g. "Search" and "Owed to sellers".

## 29. New purchase: Supplier is required but has no *
- **Where:** Suppliers › New purchase.
- **Seen:** saving without one says "Pick the supplier", but the "Supplier"
  label has no * like the other required boxes.

## 30. The stuck popup: tapping its "Open" is the only way out
- Adds to bug 8. On the bill's page the "bill done" popup covered "More"
  (where Cancel is). Tapping the popup's own "Open" closed it. Staff would
  have to guess that.

## 31. "Change status" doesn't show where the job is now
- **Where:** a repair › More › Change status.
- **Seen:** no choice is ticked. The job's own status ("In progress",
  "Waiting For Spare") isn't in the list; the list says "Parts awaiting"
  instead (see bug 5). Staff can't tell which one is current.
- **Expected:** the current status ticked, with the same names as the badge.

## 32. After "Ready for pickup" the hand-over button is hidden again
- **Where:** a repair, after Change status › Ready for pickup.
- **Seen:** the "Status: Ready for pickup / Tell the customer" popup sits
  over the bottom buttons and stays (bug 8). The only other way to the
  hand-over is tapping the "Before hand-over" card, which isn't obvious.

## 33. "Use a part from stock" takes it with one tap
- **Where:** a repair › More › Use a part from stock.
- **Seen:** tapping "Add" on the Spigen A54 screen guard (for a Vivo
  phone) took it off stock at once (48 → 47): no "how many", no "are you
  sure", no Undo in the message. A wrong tap quietly changes stock.
- **Expected:** a quantity and a confirm, or at least Undo.

## 34. "Not found" page is a dead end
- **Where:** any wrong address, e.g. `/#/inventory`.
- **Seen:** "No screen for /inventory" with no back button, no bottom bar
  and no Home link.
- **Expected:** a "Go to Home" button.

## Checked and working
- New sale with a customer and a phone from stock: completed, stock went to
  Sold, Home "Today's sales" updated, the same phone can't be added twice,
  cash overpayment shows change.
- Repair take-in with a customer, brand, model and issue: saved, shows in
  Repairs with the customer's earlier repair noted.
- Repair "Mark ready": status changes, the job stops showing as late.
- Buy phone: checks each step on Next (the way New sale and Repairs should);
  refuses a wrong IMEI check digit and battery over 100%; refuses "Paid now"
  above the price; warns in red "You will lose ₹5,000" when the selling price
  is below the cost. Photos could not be tried (needs the camera).
- Not tried: the hand-over itself (blocked by bug 8 in the preview).
- Enquiry: a new customer with a short number is refused ("not a ten-digit
  mobile number"); a number already in the book is caught ("Already in the
  book as Ramesh K").
- Expense: ₹0 is refused; ₹100 saved, and the Expenses totals, Home "spent"
  and Reports "Money out" (cash and UPI split) all went up by ₹100.
- Home search: finds by model ("13C") and by a spaced phone number
  ("98765 43210") across repairs, phones, customers and enquiries.
- Products: unit and cost totals add up; "To order" matches Home "Low stock".
- Customer page: "Make a bill" opens New sale with the customer filled in.
- New sale: asking for more pieces than on the shelf is refused ("Only 3
  left"); a part-paid bill shows "₹498 due" and "Collect ₹498".
- Collect: more than is owed is refused ("put the extra in the wallet").
- Cancelled bill: left out of Due Payments.
- Cancelling a bill puts products back on the shelf (3 → 2 → 3).
- Settings search finds Attendance.
- New purchase: refuses no supplier and "Paid now" above the total.
- Not tried: Settings › Your shop (needs the real shop account; the offline
  preview says "Could not open the shop's details", which is expected).
- Hand-over: Tick all, then one press; status Completed, "Paid at pickup
  ₹2,600", "Nothing more is owed on it"; the thank-you message offered.
- Labels page and Staff page open (Staff says it needs the internet, which
  is expected offline).
- A phone marked "Being repaired" has no Sell button; it offers "Make the
  repair job" and "Repair done" instead.
- Sell from a phone's page opens New sale with the phone already on the bill.
