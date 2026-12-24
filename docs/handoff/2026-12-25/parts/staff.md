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
