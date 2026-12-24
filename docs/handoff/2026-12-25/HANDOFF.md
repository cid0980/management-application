# Handoff: flow review fixes and split payment (25 Dec 2026)

Paused by the owner on 25 Dec, about 01:10 IST, to save usage. Start here to carry on.

## Files in this folder
- `flow-review-2026-12-25.md`: the full review. Section 1 is the 50 flow problems, most harmful first, each with the fix that reuses the app's own flow.
- `parts/`: the detail behind each problem, with file and line numbers (as of main 5ab2911, build 355).
- `before-after.html`: the before and after page (open it in a browser). Its "New on screen: show your friend first" section holds A to I.

## Where the code is
- Fixes 1 to 10: commit 66a3236 "Flow review high fixes 1-10", on branch `fix50-check`. If CI passed, they are also on main (see the commit history on main).
- Fixes 11 to 14: commit 80b078f on branch `handoff/flow-fixes`, on top of 66a3236. Not checked by CI yet: run flutter analyze and flutter test before it goes to main.
- Both branches start at 5ab2911. Main has moved on since (Next checks, Settings under More). Rebase onto main before merging.

## Done (code written)
1. Cancelling a finished bill is owner only: hidden for staff, and `cancelSale` refuses without `isAdmin`. A draft can still be cancelled by anyone.
2. Wallet Add credit and Spend are owner only. Add credit asks how the money came: Free (no money), Cash, UPI or Card. Paid-in money is saved on the customer as `walletPaidIn` (written only with arrayUnion, never by a form save) and counted in the cash book as "Paid into wallet". Spend starts with nothing picked.
3. A finance company's share counts as money in on the day Received is pressed, by the way it came (Received asks Cash, UPI or Card). It is saved as `financeReceivedMethod`. Bills not yet received carry `financeOpen: true`, so the live list keeps them after 90 days. Reports' "not settled" card shows what finance companies still owe.
4. Make a bill on an enquiry puts the matching stock phone on the bill (`stockPhoneFor` in enquiry_handoff.dart), so it leaves stock. The typed line is used only when nothing in stock fits.
5. Bill completion reads each repair line's job fresh and refuses one that is handed back or on another bill. That also covers bills that waited for internet. Make the bill on the hand-over page refuses a job that is on a waiting bill.
6. A repair handed back on a sale bill: the main button is "Open the bill", printing prints the sale bill, and the Money card shows that bill's balance.
7. Salary, Staff reward and Wallet refund are not offered as expense kinds (salary is paid from the salary card).
8. Ratings answered on the shop's own phone are marked in `shops/{shopId}/counterRatings/{token}` and earn no reward.
9. Scanning the shop's own phone offers "Make the repair job" (Send to repair), or "Open the repair job" when one is open. It no longer offers a customer job.
10. The owner's Stock in on a product opens the Suppliers purchase sheet with the product picked. A purchase for an existing product sets its cost price to what one piece cost. Staff Stock in is unchanged (no cost).
11. Before another customer's repair goes on a bill, the app asks "This repair is X's. Put it on Y's bill?"
12. A bill with a repair on it uses the repair's rating request: one rating per visit, and it rewards the technician.
13. The checks card on a job that is not Ready says "Mark it Ready first, with its price", so a job is never billed at the estimate.
14. A kept draft bill takes the repair's current price as well as its advance.
25. Enquiry matches, in the app and in the push (functions/), use only phones the bill could sell now. The push is sent when a phone first becomes sellable. Needs `firebase deploy --only functions`.

## Left to do
- 15 to 24 and 26 to 50 from the list. Item 25 is done.
- Database rules for 1 and 32: the rules still let any member write `sales` and `customers`.
- Item 9: the repair form does not yet warn when a typed IMEI belongs to a stock phone.
- Item 4: selling the matched phone another way does not close the enquiry.
- Docs: FIELD_MAP.md rows for `walletPaidIn`, `financeReceivedMethod`, `financeOpen`, `counterRatings`. FEATURES.md, RUNTIME_BUGS.md (mark fixed), and CONDITIONS.md (the no-rename rule below).
- Split payment, everywhere money is taken (plan below).

## Split payment plan (owner, 25 Dec)
"Cash, UPI and credit" in every place that takes money. Credit means due: whatever is not entered stays due.
- Reuse the repair advance's split exactly: `service_form_sheet.dart` (`_split`, `_advancePayments`, `splitCash` and `splitUpi`). Buy phone has the same in `second_hand_form_sheet.dart`.
- Add a Split chip after Card in each pay row. It opens a Cash box and a UPI box. Save each part as its own payment record, and keep the unpaid rest as due, as bills already do.
- Places: Collect on a bill (`sale_detail_screen.dart` `_CollectDialog`), Collect all (`collect_dues.dart`), the finance down payment (`sale_form_sheet.dart`), the repair advance on edit, collecting a repair's due (`service_detail_screen.dart`), Pay seller (`pay_seller.dart`), supplier payments (`suppliers_screen.dart`), Expenses, Sold elsewhere, and finance Received.
- New sale already has Split (Cash, UPI and Card boxes). Leave it as it is.
- Item 40 says to make one shared pay row widget for all of these.

## Owner's decisions (keep to these)
- A to I on the before and after page: all approved ("All of them", 25 Dec 01:04 IST). H means staff can open Labels to reprint stickers, with no prices shown.
- Still the owner's call: 23 (a discount limit for staff), 39 (points on advances), and the two one-hand moves that undo his 22 Dec picks (Done on the signing page, New purchase on Suppliers).
- Never rename an existing label (Due Payments, Expenses, Suppliers, Outside labour, Reports, Attendance, Import contacts and the rest). The 54-word rename pass is dropped. Simple words are only for new labels. Tamil and Hindi stay in step.
- His friend built the UI: show any new button or screen as a before and after first. Prefer move, merge or remove over adding.
- Think through what each change touches (pages, bills, stock, reports, wallet, offline, owner and staff). Reuse the existing screens and patterns, and invent no new flows.
- Other work running on 25 Dec: Next checks on step forms, and the bottom bar with More and Settings. Both are on main now.
- Commits are authored by Asen <asencid07@gmail.com>, with no AI name.
- No Flutter in the cloud session: check a branch by running the "Build APK" workflow on it (workflow_dispatch). Publishing happens from main only.
- Step forms (Next checks its step): done for Take in a repair and New sale (main 6722934); Buy phone, hand-over, supplier purchase already checked; nothing left. Not tried on a phone.
