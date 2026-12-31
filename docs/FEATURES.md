# Shop Manager: everything the app does

Last updated: 19 December 2026.

This one file lists every feature we added, what changed lately, what is not
finished, and the bugs we know about. It is written in simple English.

**Keep it up to date:** when a feature is added, changed or fixed, change it
here in the same commit.

## What is in this file

1. [What the app is](#1-what-the-app-is)
2. [Who can see what](#2-who-can-see-what)
3. [Features, page by page](#3-features-page-by-page)
4. [Things that work on every page](#4-things-that-work-on-every-page)
5. [Newest changes (not on GitHub yet)](#5-newest-changes-not-on-github-yet)
6. [When each big thing was added](#6-when-each-big-thing-was-added)
7. [Not finished](#7-not-finished)
8. [Bugs we know about](#8-bugs-we-know-about)
9. [Other documents](#9-other-documents)

---

## 1. What the app is

An app to run a mobile phone shop: buy and sell used phones, take in repairs,
make bills, keep stock, and see the money.

- It works in **English, Tamil and Hindi**. The shop picks the language.
- **Many shops** can use it. One shop can never see another shop's data.
- It keeps working when the **internet is off**. Work is saved on the phone
  and sent when the internet is back. Only some things need internet, like
  staff invites.

## 2. Who can see what

There are four roles (owner, 28 December 2026): **Owner**, **Admin**,
**Staff** and **Technician**. The owner can do everything, always. For the
other three the owner turns each of 31 permissions on or off: More > Staff,
the "Who can do what" card, tap a role. Only the owner opens the switches.

- **Admin** starts with everything on, as before.
- **Staff** starts as before: bills, discounts, repairs, buying phones,
  products, expenses, Labels. "See cost and profit" starts as the old
  Settings switch "Staff can see cost and profit", which is gone from
  Settings. Cancelling a finished bill and the customer wallet start off.
- **Technician** (new): repairs, adding expenses, Labels.

The switches are kept in `shops/{shop}/roles/current`
(`lib/domain/shops/permissions.dart`). `firestore.rules` checks the same
switches for: shop details and Settings, people and invites, expenses (change
and delete), suppliers, salary, attendance, ratings, deleting records,
deleting tasks and cancelling a finished bill. The rest are checked on the
phone only, as before. Cost prices are still inside bills and phones, so the
database cannot hide them yet (flow review F11).

| Page | Switch |
|---|---|
| Home, Mobiles, Repairs, Sales, Customers, Enquiries, Due payments, Expenses, Scanner | Everyone |
| Labels | Labels |
| Reports, Suppliers, Outside labour, Owed to sellers | Their own switches |
| Staff | Add or remove people |
| Ratings, Tasks, Settings, Import contacts | Their own switches |
| My Tasks, My wallet, Label printer | Whoever does not have Give tasks, Ratings or Settings |

---

## 3. Features, page by page

### Sign in and shop setup

- Sign in with email and password, or with Google.
- "Forgotten password" and show / hide password.
- The first person to sign up makes the shop and is its owner.
- The owner invites staff by email. They join when they sign in.
- Delete my account, inside the app.

### Home

- Today's sales in a black box. The numbers count up on each visit.
- An eye button hides the amounts.
- Repairs that are late or due today.
- Phones ready for pickup, and customers to call back today.
- Swipe a customer, a repair or a used phone right to **call**, left for
  **WhatsApp**. Swipe a finished bill right to **print**, left to **send** it.
- Open enquiries, low stock, money customers owe, and for the owner, money
  owed to sellers and suppliers.
- **Search everything** from Home: customers, phones, repairs, bills. The
  results show under the box, each on its own card with its price or total
  and where it stands (in stock, ready, paid, owed). An IMEI, bill or job
  number typed in full gets a thick green line.
- A scan button in the search box.
- The round **+** button: New sale, New repair, Buy phone, New enquiry.
- "Get your shop ready": a list of first steps for a new owner.

### Mobiles (used phones)

- A list with photo, grade, price, profit and battery health.
- Tabs for In stock, Sold and All.

**Buy phone** has 6 steps: Seller, Phone, Condition, Money, Photos, Sign.

- **First question:** does the phone work, is the display gone, or is it dead?
  A dead phone needs no IMEI.
- **Check with the laptop:** a laptop reads the phone's locks, IMEI, model,
  storage and battery while you fill in the form. It warns about a locked
  phone.
- **Seller:** find a saved customer by name or number, or add a new one.
- **Seller's ID** (shows once the seller is chosen; an ID already on the
  customer fills in): Aadhaar, PAN, voter ID or licence. The phone can read the
  card with its camera. Photos of both sides and of the seller.
- **IMEI:** scan it, read it from the screen, or type it. The app finds the
  model from the IMEI.
- **Condition:** a checklist. The grade comes from it.
- **Phone lock** (28 Dec), on the Condition step above "Check the phone":
  PIN, Pattern or Password. Tap the picked one again to take it off; nothing
  picked is no lock. A PIN or password is typed (number keys
  for a PIN), a pattern is drawn. The code can stay empty. The phone's page
  has a Lock row; the code stays hidden until Show. It goes to the repair
  job when the phone is sent to repair, comes from the repair when a repair
  customer's phone is bought, and is never printed.
- **Money:** price, paid now (cash, UPI, or split between the two), pay the
  rest later. The profit is a ring over what it is made of: paid to the
  seller, repairs and other costs. It also shows what the same model was bought and sold for before.
- **Sign:** the seller reads the declaration, taps the box and signs on a
  full page.
- **Several drafts:** leave a form half done and finish it later.
- **Buy another** phone from the same seller in one go.

**After buying:**

- Sell the phone from its own page. That makes a bill.
- Send a stock phone to repair. The repair's cost is added to the phone.
- Take back a sold phone, with all or part of the money returned.
- Mark a phone as sold elsewhere, with how it was paid.
- Sold elsewhere by mistake: "Back on the shelf" in the phone's More puts it
  in stock again (asked first; the same people who may mark it so). Not for a
  phone sold on a bill: cancelling the bill brings that one back.
- Buy a repair customer's phone into stock, after the repair is closed. The
  seller's ID is needed for this.

### Repairs

**Take in a repair** has 3 steps: customer and phone, lock and problems, money
and dates.

- Asks first if the phone works, has no display, or is dead.
- The laptop check works here too.
- Pick the problems from a list, and add your own.
- Save the PIN or draw the pattern lock.
- Photos, and what was left with the phone. One photo is a must on a
  new repair, any side (owner, 29 December): Next and Save wait for it. The
  rest are up to the person.
- Estimate, advance paid, and the day it is promised.
- The advance, more advance later and a balance paid later earn wallet
  points for a customer in the book, by the same rule as a bill; money
  given back takes them back (29 Dec, flow review 39).
- Pick the technician.
- Several phones from one customer in one visit.
- **Repeat repair:** see a customer's old repairs, and fill in the same phone
  again.
- Several drafts.

**On the repair's page:**

- A track shows where the repair is now, with one button for the next step.
  Tapping the track opens every status it can go to, with the one it has now
  ticked (30 December).
- Use a part from stock on the repair. The stock goes down.
- Write down work done outside the shop, who did it, and what was paid.
- Message the customer on WhatsApp when it is ready.
- **Repair status page** (30 December): the WhatsApp message after a new
  repair carries a link. The customer opens it at any time, with no app and
  no sign-in, and sees the phone, the repair number, where it is now
  (received, being repaired, waiting for a part, ready, given back or
  returned) with the time of each step, and the promised date. It follows the
  status set in the app. It is in English, Tamil or Hindi. It never shows the
  customer's name, their number, the lock code or any money.
  More > **Send status link** sends it again. The link is added only while the
  page answers; without it the message goes as before.
- **Call button on that page:** it rings the technician on the repair. For
  outside labour, when nobody is picked, or when that technician has no
  number, it rings the owner, else the shop. Numbers: Settings > Call numbers.
- The shop's repair warranty is printed on the bill.

**Give the phone back (24 December: paid on the bill):**

- A checklist must be done first. Tick all and Untick all are there, and
  Scan checkup ticks what passed.
- Step 2 (own screen, after Next): what the job cost, raw material and
  outside labour, typed by whoever hands it back, staff too (never the
  profit). Both boxes are needed; "No cost" sets one to 0 on purpose, and
  tapped again it clears the box. Back goes back to the checks.
- **Which supplier the raw material came from** (30 December): under the raw
  material cost, in the repair form, at the hand-over and in Add or change
  costs. Pick a supplier, type what it cost there, and **Done, add another**
  for a second shop. The cost becomes their sum. The repair's Money card has
  a line for each supplier. It is a record only: it adds nothing to what the
  shop owes them.
- The owner can change a job's costs from More > Add or change costs at any
  time, after the bill too.
- A repair can also be added from a new sale (Sales > New sale > Repair):
  the same two steps, then **Add to the bill** puts it on that sale.
- Then **Make the bill**: the bill opens with the repair as a line and the
  customer filled in. The price, a discount, the wallet and how it was paid
  are set on the bill, and phones or products can go on the same bill. The
  advance shows under the total as already paid.
- Completing the bill hands the phone back. The repair page shows "Handed
  back on bill ..." and opens the bill; the bill's repair line opens the
  repair. Money still owed is on the bill (Due payments).
- Cancelling that bill opens the repair again, to bill again.
- The shop's own phone is not billed: the checks are all it needs. Its job
  is closed by **Repair done** on the phone's page, which takes the phone off
  the bench and puts the job's cost on it (R-112). Costs put right on that
  job later change the job's line on the phone too; its price stays (R-115).
- A bill that saved but could not hand a repair back says so: "Bill saved,
  but repair ... is not marked handed back" (R-111).
- A job already handed back or returned cannot be returned again, moved to
  another status, re-priced, or have parts put on or taken off from an old
  page or a second phone (R-105). Remove part takes off the part picked, not
  the one at its place in the list (R-110).
- The outside person of a job cannot be changed once they were paid on it
  (R-106). The hand-over page writes only the costs and person changed on it
  (R-109).
- The warranty note at intake also finds a job on the same IMEI older than
  the 90 days the list keeps (R-108).
- Repairs handed back before 24 December keep their money on the repair,
  and what they still owe is collected from the repair as before.
- Give it back unrepaired: return the advance, or keep some as a fee.
  An advance paid two ways (cash and UPI) goes back the same two ways unless
  another way is picked.

### Sales

**New sale** has 2 steps: Bill and Payment.

- Sell a phone from stock, a product, a repair, or anything else you type.
- **Repair** (24 Dec): the repairs still in the shop, newest first, with a
  search, the repair list's filters (Open, Ready, Late, each status) and a
  scan (the repair's sticker, its job number or the phone's IMEI). A Ready
  one says Hand over: its checks, then its costs, then it is on the bill.
  One not ready says Make ready: its page opens over the sale, which stays
  as it was filled; Mark ready, Hand the phone back, the same checks and
  costs, then it comes back onto the same sale. The customer is filled in
  when the bill had nobody yet. A repair already on a bill, handed back, on
  a bill waiting for the internet, or the shop's own phone is listed greyed
  with the reason. Completing the bill hands the phone back, as from the
  hand-over page.
- Once the bill has a line, the small add buttons keep their own icons
  (Phone, Product, Repair, Other item), two to a row.
- Scan to add items: the camera stays open, every phone or product scanned
  goes onto the bill (the same product again is one more piece, never past
  the shelf), what was added is listed under the camera, and Done on the
  right closes it. The From stock and Product lists have a scan button in
  their search box too (24 Dec).
- One discount line on the bill: Family / Friends / Regular, or an own amount in
  rupees, percent or as the final price agreed, with the profit left for those who
  may see it. An item can have its own discount too.
- Under cost (29 Dec, flow review 23): a line, or the whole bill after its
  discount, priced under what the shop paid says "₹X below cost" to those who
  may see cost, and "This price is too low. Ask the owner." (no amount) to
  everyone else. A warning only: the sale still goes through.
- Pay by Cash, UPI, Card or Split.
- Pay by Finance: Bajaj Finance, IDFC Finance, Samsung Finance, Poonawalla, TVS
  Credit. Type to find the company, or open the list with the arrow. The form
  and the bill's sum say how much the company pays.
- Pay from the customer's wallet, and earn points: on what is paid at the
  counter when the bill completes (a repair's advance is left out, as it
  earned its own points when it was taken).
- GST, with IGST for a customer in another state.
- Keep a bill as a draft.
- Cancel a bill. Stock goes back, and the money goes back the way it was paid.
- Send a thank-you on WhatsApp.
- It asks before saving a bill with nothing paid.
- **Exchange a phone** (29 Dec): once a phone is on the bill, "Exchange a phone"
  opens the Buy phone form with the bill's customer as the seller. What the shop
  pays for the old phone comes off what the customer pays. The bill's total and
  its profit stay: it is a payment, not a discount.
  - The old phone goes into Mobiles. It says "not paid yet" until the bill is
    finished, then the bill has paid for it.
  - Worth more than the bill: how the rest goes to the customer is tapped (Cash,
    UPI or their wallet).
  - The ✕ takes it off the bill; the phone stays in Mobiles, not paid for. A
    phone of this customer that is not paid for yet can be picked again.
  - Cancelling the bill asks what happens to the old phone: give it back, or the
    shop keeps it and owes its price. One sold on already can only be kept.
  - It is on the bill page, the printed bill, the old phone's page (with a
    button to the bill) and in Reports as "Paid with old phones". It is never
    cash in or out. Finishing the bill needs internet for this part; a bill made
    offline does it by itself later.

### Customers
- **The customer list** is A to Z, a letter over its people, those with no
  name last; a search puts the best match first (30 December 2026).

- A list with search. The same number cannot be saved twice.
- A customer's page shows their repairs, bills, enquiries, ID and wallet.
- Add or take off wallet credit, with a reason.
- Import contacts from the phone, or from a CSV or VCF file.

### Products (parts and accessories)

- **Fits line** (30 December 2026): each card says which phones it fits, for
  example "Fits iPhone 13 · 13 pro". A search shows only the phones it
  found, the very phone first. "rlm", "sam", "1+" and small spelling mistakes
  are understood. Also in the main search, on the bill and in a repair's parts.

- Stock goes down with each sale or repair, and every change is listed.
- A low stock warning for each product.
- Which phone models a product fits. A space makes the comma while typing;
  a list stored as one text (the glass from the old app) stays one model.
- Send the order list to the supplier on WhatsApp.

### Enquiries

- Write down what a customer asked for: model, budget, and when to call back.
- Turn an enquiry into a repair in one tap.
- **A phone came in that somebody asked for** (24 December): when a phone is
  added to Mobiles, every open enquiry it may suit is checked. Same brand and
  series (an M30 enquiry matches other Samsung M phones, not an S24). Within
  ₹2,000 of the budget, or of the last price the shop sold that model at when
  no budget was written: "call now". Outside that, no price yet, or nothing to
  check against: "maybe". The same model is always "call now". Owner and staff
  get a notification, and the assistant shows a card with Call; the model in
  the sentence opens the enquiry. Each enquiry hears about each phone once,
  only for phones that came in after it was asked and in the last 14 days.
  Closed, repair, accessory and trade-in enquiries are left out. Rules:
  `lib/domain/enquiries/stock_match.dart`, and `functions/matches.js` for
  the push when the app is closed.

### Money

- **Due payments:** what customers owe. Collect it in parts. The bar at the
  top splits it by age: up to 7 days, 8 to 30, over 30 (30 December 2026).
- **Expenses:** this month's total with a bar of what it went on (at most four
  kinds, the smaller ones together as Other), and today's on the line above.
- **Owed to sellers:** what is left to pay for phones we bought, each phone
  with a bar of what is paid.
- **Suppliers:** a page for each one, with what we bought, paid and owe.
  What you owe is the big figure at the top, with a paid and owed bar; each
  supplier has a bar too, and each unpaid purchase its own **Pay**. **New
  purchase** and **Add supplier** (a form: name and mobile number) are at the
  top; **Edit** on
  their page changes the number and a note. The same form opens wherever a new
  supplier is added: Buy phone, a product, Receive and New purchase. A supplier added this way shows on
  the list before anything is bought from them. New purchase is a button on
  the list and on each supplier's page (22 December).
- **Raw material for repairs** on a supplier's page (30 December): the total,
  and each repair it was bought for, which opens on a tap.
- **Outside labour:** what each outside worker earned, got paid and is still
  owed. Pay one job or all. The + adds a person with the same form, and
  **Edit** on their card changes the number and note. The name stays as it
  is once added, so old repairs still find the person (22 December).
- **Usual prices for outside work (22 December):** each outside person's
  card has a list like "Display change ₹1,500". Add, change or take off a
  price there. On the repair form, the job's Costs sheet and the hand-over,
  picking that person for a job with that problem shows the usual price and
  fills an empty box with it; **Use** puts it in a box that has another
  number. The price on the job can always be changed. When a new price is
  typed, a tick asks to save it as the usual price: ticked the first time,
  unticked when another usual price is already kept.
- **Expenses:** write down money going out. The amount box has a calculator.
- **Reports:** the charts first (takings, profit, cash book, how paid,
  activity, what sold, money out, not settled), each with a ? that says what
  it shows. Then a card that talks, in short sentences made from the
  numbers by fixed rules ("You made ₹5,000 profit today. Most of it came from
  Samsung Galaxy A14."; a phone named opens its page), then the few numbers
  that matter, in plain words:
  money customers paid you, money you paid out, profit you made, what
  customers owe you and what you owe sellers (and suppliers). Each has a
  one-line note, and a tap shows where it comes from (how it was paid, what
  it was for, each phone sold) with how it is worked out and an example. Share it as a PDF, or export bills, repairs or stock as a
  spreadsheet. Profit is repairs, second-hand phones, products and what was
  kept on returned bills ("Kept on returns", shown only when there is some),
  less expenses; a wallet refund is money out in the cash book but not taken
  off the profit. "Most of it came from" names a part only when it made more
  than half of what made money, and the assistant uses the same rule.

### Staff

- **Staff page:** invite people, set their role, pay and work hours. Each
  person shows their pay, open repairs and reward due; "Who can do what" has
  a bar of how much each role is allowed.
- **Attendance:** punch in and out at the shop, on the shop's Wi-Fi or within
  the distance set (either one is enough). One settings page: Wi-Fi, location,
  then opening hours, late, days off and pay as small forms. Staff can
  ask to fix a missed punch, and the owner says yes or no.
- **Month calendar:** a tick for present, a cross for absent, and an empty day
  for leave.
- **Salary:** monthly, daily or hourly pay, with overtime, late rules,
  advances, bonus and deductions. A bonus or deduction line can be taken
  off again with its bin, until the month is paid. A late mark on a day with
  no punch out costs nothing until the punch out is added. Save the month,
  mark it paid, and print a pay slip.
- **Cut by the minute (default late rule):** each minute late, and each
  minute left before closing time, comes off the day's pay, split over the
  person's working minutes (10 to 6 at ₹200 a day: about ₹0.42 a minute), or
  at the owner's own amount a minute. Grace minutes cost nothing; a half day
  and hourly pay are not cut again; a day never loses more than its pay. The
  salary card and the printed pay slip list each day with its minutes and
  amount. A month already marked paid keeps what it was.
- **Punched out at closing:** a punch in with no punch out is closed by the
  app at closing time and marked "automatic"; adding a punch out by hand
  replaces it. A punch in outside the shop's day (at night, after closing,
  on a day off) stays open and is not paid until the punch out is added.
- **Tasks:** the owner gives a task, and staff see only their own. They stand
  under Late, Today, This week, This month and Later, and a ring shows how
  many are done.
- **Ratings:** a customer rates a repair or a bill, on this phone or from a
  link, in English, Tamil or Hindi. Part by part: the person, the work, time
  and price, each with stars and ready answers to tap. The Ratings page shows
  which part is weak and each person's stars. The owner changes the ready
  answers in Settings.
- **Rating rewards:** the owner sets rupees per star count in Settings >
  Rating rewards (for example 5 stars ₹50, 4 stars ₹20). Each rating adds
  that amount to the person who did the repair or made the bill, stars alone
  are enough. A change counts for ratings given after it is saved. The Ratings
  page and the Staff page show each person's earned, paid and due, with Pay;
  a payment is also a "Staff reward" expense, so Money out, the cash book and
  Reports count it once. Undo takes back both. A tap on a name
  opens that wallet: to pay, earned, paid, each rating and each payment.
  Staff see their own under More, My wallet. Paying needs internet. Outside labour and jobs with
  nobody named earn for nobody (owner, 22 Dec).
- **My day card (top of More, 22 Dec):** staff see a punch row (the same
  punch as Home: "You're in since 10:04", how late, time worked, Punch in or out),
  then today's repairs done, phones sold, their rating and the rating reward
  still to collect (earned less paid; staff read only their own payouts). The owner sees who
  is in now ("2 of 3 are in now", a letter for each person, green when in), which
  opens Attendance. Tapping the name opens **My profile**: shop, role, the
  shop's language, payslips, Logout and Delete my account (also still on
  More).

### Labels and scanning

- **Scan** opens a full-screen camera at once, with torch, zoom, a photo from
  the gallery, and a box to type the number.
- **A scanned IMEI asks the shop first (24 Dec):** a phone in stock shows and
  opens its own page, and Buy is not offered; a phone the shop sold before and
  repairs on that IMEI are listed and open; only a phone the shop does not have
  gets Buy as the main button. Both IMEI slots count. A product's barcode
  opens the product. The model table's guess comes after, and the brand and
  model sent to the form come from the shop's own record first.
- **Scanning an IMEI in a form fills brand and model:** on Take in a repair and
  in Buy phone's IMEI box, from the shop's own records first, then the model
  table, into empty boxes only.
- **Sticker page, look L1 (30 Dec):** the sticker on top with the open design,
  undo and redo; under it three keys: On the sticker (its parts, Add), Size and
  Designs. Test print is under each. A tap on a part of the sticker opens its
  settings.
- **Copy a number (30 Dec):** the customer's or seller's number has a copy
  button on the repair, phone, bill, enquiry, supplier and customer pages.
- **Sticker editor:** four designs each for products, used phones and repairs. Add
  text, barcode, QR code, lines, boxes and the shop's logo. A part is tapped
  to pick it, then dragged. The sticker stays on top while its settings
  scroll under it, and four arrows under it move the picked part half a
  millimetre a tap; a screen too short for that scrolls as one page (28 Dec).
- **The printer is picked where the sticker is printed (28 Dec):** the Print
  sticker sheet shows this phone's printer on top. With none picked it opens
  the same paired-printer list as Settings, and with Bluetooth off it asks
  the phone to turn it on, so staff no longer need Settings.
- **Label printers:** Bluetooth printers, including Seznik PSF-20, Seznik Josh
  and NIIMBOT B1.
- **One printer, several phones (19 Dec):** a phone keeps the printer for 15
  seconds after its last label, then lets it go, and at once when the app is
  put away. A phone that finds the printer busy keeps trying for about 20
  seconds, then says another phone may be using it.
- A list of all labels made, with print again.
- **A sticker from a record's page always says what happened (24 Dec):** the
  repair page, phone page, product page, Buy phone's Save & print and the
  labels list print through one step. If no sticker number could be given it
  says why; a failed reprint count never stops the sticker; on a slow line a
  number kept on the phone is used after 6 seconds, and the shop's phone
  number and logo are waited for 4 seconds at most.
- **A record that already has its sticker number prints it at once (28 Dec)**,
  with nothing asked of the server, as Test print does. A sticker that did not
  print is said until it is closed.
- **Kept sticker numbers refill by themselves (28 Dec):** each phone keeps 20
  numbers for first prints; a fetch that fails or takes over 20 seconds is
  tried again every 30 seconds until the phone has them again.
- **A printer that dropped the link is connected again (28 Dec)**, and a print
  the printer never answered is cut off after its limit, so the next print is
  not stuck behind it and no late copy comes out.
- **Designs change one at a time for the whole shop (28 Dec):** saving a
  sticker or paper design sends only that design, so a phone with an old copy
  cannot put other designs back as they were.
- **Stickers print whole across (28 Dec)**: the Seznik Josh prints a 50 mm
  design at its real width; on a 48 mm head (PSF-20 and others) a wider
  design is shrunk to fit, nothing cut at the sides.
- **Four designs for each sticker, and copies (24 Dec):** the product,
  second-hand phone and repair stickers each have four designs. Design 1 is
  the sticker the shop already had; designs 2 to 4 start as ready layouts the
  same size, and each is changed and saved on its own in Settings › Sticker
  label design (the row of four on top of the editor). One is marked
  Primary ("Make this the primary"); the list shows "Prints design N of 4".
  Every place that prints a record's sticker (repair page, phone page,
  product page, Buy phone's Save & print, the labels list) first opens a
  sheet: the four designs with the primary already picked, and Copies (1 to
  10, with − and +). Print straight away prints the primary once, as before.
  Every copy has the same sticker number. Closing the sheet prints nothing
  (on Save & print the phone is still saved). The printer test and the
  editor's test print stay one copy of what is shown.

### Printing

- Bill, job card, final repair bill, seller's declaration and pay slip.
- Several designs to pick from, with the shop's logo, timings and terms.
- **Bill and print details (22 Dec):** a card for each paper (bill, job
  sheet, final repair bill, phone purchase form, pay slip) and one for what
  every paper shares (logo, hours, watermark), each with a picture of its
  first page. Tapping one opens that paper with its own words in green boxes
  where they print; a box opens from the bottom to change it. Kept only on
  Save; Back asks first when something is not saved.
- Full-screen preview with zoom before printing.

### Settings

- Shop details, language, GST, printing and label printer.
- Lists the shop can change: brands and models, RAM and storage, colours,
  accessories, product types, suppliers, problems, locks, expense types and
  outside workers.
- Hand-over checklist, repair warranty, discounts, wallet points, reminders
  and attendance rules.
- **Usual way to pay** (owner, 29 Dec), first in Money: Pick each time, Cash,
  UPI, Debit card or Credit card, with Save. Every pay box in the app starts
  on it (see "The usual way to pay" below). Owner only.
- A search box at the top.
- Eight colour tiles under the shop's name (30 Dec): Money, Lists, Repairs,
  Printing, Attendance, Reminders, Customers, App. Each opens its own page of
  settings, and says one thing as it is now.

### Outside the app's pages

- **Home-screen widget:** today's sales, repairs waiting and money owed (bills and repairs, the same figure as Home's Due payments).
- **Icon shortcuts:** press and hold the app icon.
- **Reminders:** a morning summary and repair alarms.
- **Notifications:** a new repair, phone, bill or punch request by someone
  else, also when the app is closed.

---

## 4. Things that work on every page

- **Every tap answers the finger** (30 December): a light buzz on a tap, a
  firmer one when a page, a form or the next step opens. **Settings >
  Notifications > Vibrate on every tap** switches it off for that phone. It
  needs the phone's own touch vibration to be on. Clicks for a scan or a save
  keep their own switch.
- **Words that open something are soft pills** (30 December): a customer's
  name on a bill or repair, See all, Every entry, the seller still owed.
- **A form's last page** (30 December) has Back, one big Save and "...":
  New sale (Keep as draft), Take in a repair (Save & print, Save & add
  another phone), Buy phone (Save without printing, Save, print & buy
  another).

- **The app updates itself** (28 December): a few seconds after it opens,
  each time it comes back to the front (at most every 30 minutes) and when
  the phone is back online, it looks on GitHub for a newer build
  (`version.json` on the "latest" release, put there by every build from
  main). A newer build is downloaded inside the app; a dropped line goes on
  from where it stopped (four tries, every wait capped at 30 seconds). The
  file's size and fingerprint (SHA-256) are checked, then a sheet asks
  Later or Install; Install opens the phone's own install screen. The first
  time, Android asks to allow installs from Shop Manager; the sheet says
  which switch, and the install goes on once the person comes back. Later
  waits 3 hours. Owner and staff both get it. **Settings, last row:** Check
  for update, with the build on the phone, the download's progress or a
  problem in plain words. **No files left behind:** one file at most, in
  the app's cache folder `app_update/`; on every start and before every
  download everything else there is deleted, the file of a build that is
  now installed is deleted on the next start, and a file nobody installed
  goes after 3 days. Off in test builds and in the Play Store bundle.
- **One look:** green and white, with the same cards, boxes and buttons.
- **Buttons in the same places** (22 December): the main button is full
  width at the end, a second one full width under it or under the list it
  acts on, and a box's own small act (Tick all, Clear the hours, Change
  number) is a small green button at the box's right end, just under it.
- **One hand** (24 December): a sheet's one or two buttons (Save, Pay, Add)
  stay at the bottom of the sheet and only the boxes above them scroll, so a
  long sheet or the keyboard never pushes Save out of reach. Import contacts
  keeps "Add" at the foot of the page. Buy phone's check answers, the photo
  tiles' small Retake and Remove, and Home's small links are bigger to tap.
  The page-by-page check is in [ONE_HAND_REVIEW.md](ONE_HAND_REVIEW.md).
- **App tour:** shows how each page works. Skip it, or start it again later.
- **The small ⓘ:** explains a box in simple words.
- **Forms remember:** half-filled repair, sale and buy forms are kept as drafts.
- **"Leave this form?"** is asked only when something would be lost or was
  changed.
- **Save goes to the missing box** and says what is wrong.
- **Calls and WhatsApp** from customers, repairs and dues.
- **Photos** open only when tapped, to save mobile data.
- **Due Payments:** swipe a person right to call, left to send one WhatsApp
  reminder for everything they owe.
- **Details pages, look F1** (30 Dec): mobile, repair, bill, customer, product,
  enquiry and supplier. A big photo on top (a small mark when there is none);
  the first one loads by itself, the others wait for a tap,
  the first facts in white boxes with a green line (RAM, storage, colour; a repair's problem and
  promised time), one black card with the money (a tap opens all of it), who
  to ring with Call and WhatsApp beside the number, the IMEI with a copy
  button, and the rest folded to lines. Parts: `detail_layout.dart`.
- **Mobiles page, look U2** (30 Dec): each phone has a big photo with its
  grade, then three rows only: the name; RAM, storage and colour in boxes; the
  price with the profit beside it. The days in stock (amber when long), or a
  red Sold, stand in the top corner. Low battery, being repaired and no ID
  stand over the foot of the photo. Swipe still calls or writes.
- **Settings option pages, new look** (30 Dec): every page has its big name and
  its own picture: the bill's top (Your shop), a drawn page for each paper, what
  a Rs 10,000 bill becomes by debit and credit card, tiles for the usual way to
  pay, the punch circle round the shop (Attendance), a bar beside each RAM and
  storage size. RAM and storage, Ready answers and After saving have tabs. How
  to find a phone setting by hand is behind the "?".
- **Settings pages** (30 Dec): the rows inside Money, Lists, Repairs,
  Printing, Reminders, Customers and App stand in small cards with room
  between them, as on the phone's own settings.
- **What opens on a details page** (lock, technician, condition, dates) opens
  inside the same card, on the same edges as the lines above it.
- **Every button with words has an icon**, the same one for the same word.
- **Scan icon** (30 Dec, B1): a barcode in a scan frame, on everything that
  scans a barcode or QR code (`ShopIcons.scan`).
- **WhatsApp logo** (30 Dec) on every button that opens WhatsApp
  (`ShopIcons.whatsapp`); the message icon means an enquiry or a chat.
- **Full-screen repair alarm** (30 Dec): an hour before a repair is promised,
  at the time, and while it is late, the phone of the technician it is given to
  (or the owner's, when given to nobody with an account) rings and shows the
  job over the lock screen, with the app closed too. It is ready, 10 minutes,
  Call, Stop the sound. All late jobs ring as one alarm. On a phone in use it
  comes as a banner over other apps; with this app open on the screen the page
  opens by itself, over a half-filled form. Settings › Reminders says if the phone lets it open full
  screen, and has a test alarm.
- **Voice announcements** (30 Dec), Settings › Reminders: this phone says new
  jobs (given to you, or for the owner taken in by somebody else) and jobs due
  in 10, 15, 30 or 60 minutes aloud, in Tamil, English or Hindi, slow, normal
  or fast. Off until turned on, for this phone only, while the app is open. It
  is the phone's own voice; without one for that language the page offers to
  get it. Each thing is said once. Play it shows "Getting the voice ready"
  until the sound really comes out, then "Playing".
- **Search:** one white box with a green line on every page, the scan button
  inside it where the page scans (30 Dec).
- **More** (30 Dec): your name in black, with who is in; four large tiles, Due
  payments, Reports, Expenses (each with its figure, hidden while Home's eye
  hides amounts) and Settings; then every other page as a small icon; Logout
  and Delete my account last. A search box finds any page or setting. The profile card opens
  Shop details.
- **Bottom bar:** Home, Mobiles, Repairs, Sales and More, for the owner and
  staff (2026-12-24). Settings is the first row in More (owner only). A page
  opened from More keeps More lit in the bar.
- **Your picture** at the top right of Home opens your profile (2026-12-24).
- **Lists come back as you left them:** same place, same search, same filter.
  The search box stays on top. The newest is first.
- **ABC / 123** in the customer and seller boxes switches the keyboard. It
  starts on letters.
- **Add new** from where you pick: a new brand, model, colour or problem is
  saved to the shop's list. The app asks if it looks like one you already have.
- **The + button** stands above the bottom bar. On Mobiles, Repairs, Sales,
  Expenses, Enquiries, Products, Customers, Suppliers and the owner's Tasks it
  is that page's own Add; elsewhere it opens the menu. Every page scrolls on
  under it to the bar, and the last row can still be scrolled up clear of it
  (22 December). On Suppliers and Outside labour it adds a supplier or a
  person (22 December).
- **Swipe a row to call:** right to call, left for WhatsApp, on every list
  that has a phone number: Repairs, Customers, Enquiries, Mobiles (the
  seller), Sales (the customer), Suppliers, Outside labour, Owed to sellers
  and Due payments. A row with no number does not slide (22 December).
- **Talk to the assistant** (31 December): "Ask or tell me anything" in the
  assistant's sheet opens a chat. Tell it what came in ("samsung a12 is coming
  in, 4gb 64gb, black") and it fills Buy phone, asking for what is missing, one
  thing at a time, with the scan button for the IMEI and serial number, places
  for the photos, the selling price others went for, and a known seller's
  details to confirm. A wrong spelling is asked first; "change the colour"
  changes a thing, and so does its pen.
  - **It saves here.** The seller signs in the chat and Save saves, through
    the form itself, unseen, so the form's checks and the steps after saving
    are the same. What the form will not do without (the front photo, the ID,
    one photo of a repair) cannot be skipped. "Open the form" is still there.
  - **Forms it fills:** Buy phone, repair, expense. "New bill", "new customer
    Ramesh 98765 43210", enquiry, product and task open their form.
  - **Cancel** is at the top while a form is being filled ("stop" does the
    same); what was said waits as that form's draft. "Undo" takes back one
    thing, "details" shows what is in so far.
  - **People while typing:** a name or part of a number shows the customers,
    and "Add new customer" opens the shop's one form for it.
  - **The ID:** Aadhaar, PAN, Driving License, Voter ID or Other, each opening
    the ID's small form (number or scan); or photos of the card, or no ID.
  - **It answers:** money taken and profit (today, yesterday, this week, this
    month), who owes, phones in and sold, repairs in, ready and open, stock;
    each only for those who may see it. "Open customers" opens a page. "Find
    iPhone 13" or "do we have a Y21?" searches.
  - **Settings > Assistant:** the quick buttons (this phone), saying the
    answers aloud to whoever speaks (this phone), and the shop's short words
    ("sam means Samsung", which can be told to the chat too).
  - Answers come after three dots and rise in. Words offered while typing stop
    offering a brand or model already told.
  - **Speaking to it:** the microphone stands where Send is while nothing is
    typed. It stops by itself after a good second of quiet, writes down what
    was said and answers it as if it were typed. Whoever speaks is answered
    aloud with the phone's own voice, and while a form is being filled the
    microphone opens again for the next answer.
  - **Languages:** English (132 MB), Tamil (138 MB) and Hindi (197 MB), each
    downloaded once after a warning with its size; a download cut off goes on
    from where it stopped. Settings > Assistant downloads, picks and removes
    them. After that it needs no internet. The sound is never kept.
    Nothing leaves the phone. (Owner, 2026-12-31.)
- **Several photos at once into named places** (31 December): "Choose photos
  from gallery" on Front, Back and the other named places takes several; the
  first goes where it was tapped, the rest into the empty places after it.
- **The assistant** (22 December): a round green button with a number,
  floating over every page that has the bottom bar. It starts bottom left,
  in line with the +; drag it anywhere and it goes to the nearer side, and
  the phone remembers where. It never sits over the bar, the + or a message
  at the bottom, and it goes away while the keyboard is up. Tap it for
  today's messages, one plain sentence each, worked out from the shop's own
  records by fixed rules (no AI): repairs late, ready to hand over, waiting
  for the customer's yes, waiting for parts or with an outside person,
  promised for today; call-backs due; what customers owe; what you owe
  sellers, outside labour and suppliers; last month's pay not marked paid;
  rating rewards still to give; staff late today and the cut; phones waiting for a price; low stock;
  unfinished bills; today's profit and where most of it came from (only for
  those who may open Reports and see cost and profit there). Each has
  its own button (Hand over, Collect, Pay, Call, Set price, Open). Names in
  a sentence open a small sheet with Call, WhatsApp, what they owe and
  Collect; a repair or phone opens its page. Staff see the work, not the
  money. The numbers come from the same sums as Home, Due payments, Owed to
  sellers, Outside labour, Suppliers, the payslip and Reports.
  New look (23 December): the button has a white ring, and when something
  new needs you (and once when the app opens) its message shows in one line
  above the button for about 5 seconds; tap the line to open. The sheet
  starts with the assistant's mark, a greeting, how many things need you
  and small chips (late, ready, to collect, to pay), then the messages in
  groups: Needs you now, Money, Staff, Stock and bills, and Today so far
  (the profit on a black card). Each message is a white card with a round
  picture of what it is about (red when late), the record's number and
  date, and full-width buttons with their icons (look A, 30 December). A name opens that person
  inside the same sheet (back arrow to return): what they owe or are owed,
  Call, WhatsApp, their page and their other open things. Swipe a message
  left to hide it on this phone until tomorrow, with Undo.

---

### Bug fixes of 23 December (form-by-form review)

All 56 fixes are listed in `docs/RUNTIME_BUGS.md` (R-42 to R-97). What a
worker will notice: the bill's line editor changes the quantity; a whole-bill
% or agreed price follows the lines; a ₹0 bill is asked about; a scanned
phone that cannot be sold says why; a waiting bill that failed shows "Not
finished"; Finance starts at the company used last; an Edit of a repair
closed with Back comes back; a lowered advance asks how it went back; a
warranty return may have a ₹0 estimate; "Buy another from this seller" on a
later day is signed again; the Buy phone thank-you says what is still owed;
Again? never offers salary, advance, staff reward or wallet refund; a new
task starts with the person signed in; Reports' line covers the whole range.

### Money is tapped, never assumed (24 December 2026)

The owner found the repair hand-over's cost boxes under the button, so a bill
was made without them. The same kind of skip was closed everywhere:

- **Pay and collect sheets** (customer dues, a bill's or a repair's balance,
  pay seller, pay supplier, pay outside labour, staff reward, salary advance,
  salary Mark paid): the amount starts empty with an "All ₹X" button under
  it, and Cash, UPI or Card has to be tapped. By card, which card too.
- **Buy phone:** "How" is tapped and "Amount paid now" is typed, or filled
  with "All ₹X" inside the box; an empty box is no longer paid in full. "Seller has no ID" is ticked when
  there is no ID; the phone's page and the Mobiles list say "No ID". An edit
  that raises the price asks "Was it paid to the seller?" (Paid now with how,
  or Still owed).
- **New supplier purchase:** two steps; step 2 asks Paid now? Nothing / All
  of it / Part, how, and the day.
- **Repair done on a shop phone** (from the phone's page): the cost is typed
  or "No cost" tapped when the job carried none.
- **Sold elsewhere:** the price must be above 0 and how it was paid tapped.
- **New bill:** Paid by starts with nothing picked (it no longer copies the
  last bill), by card which card, a financed bill's loan number or "No number
  yet", a part payment of any kind asks "₹X stays owed", a product with no
  cost asks the owner for it, and a line made cheaper asks why.
- **Due payments:** "Finance to receive" lists what finance companies still
  owe the shop, with the loan number; Received marks it (admins).
- **Products:** "Products with no cost price" for those who see cost; each
  one tapped asks its cost.
- **New repair:** a lock with no code, or no IMEI, is typed or ticked (No
  code / Can't read the IMEI); the advance's way of paying is tapped; who is
  on the job is shown open; picking an outside person opens the costs, and
  what they charge is typed or "Not known yet" ticked.
- **Repair page:** Set what is charged opens empty with an "Estimate ₹X"
  button; Mark Ready asks the price when none is set, so the message to the
  customer has the real figure; Returned without repair asks whether the
  advance was given back or kept.
- **Salary:** Mark paid waits until days without a punch out are settled.

### Next checks the step first (25 December 2026)

The owner found that Take in a repair let Next go on with no customer, and
said only at Save. Now Next checks the boxes of the step on screen the way
Save does, stays on the step, scrolls to the first box missing and says what
it needs under it. Back always goes back. The step names at the top still
open any step to look at, as in Buy phone; Save still checks every step.

- **Take in a repair:** Whose phone (customer, works or not, brand, model,
  IMEI) and Lock & issues (lock code, an issue, one photo).
- **New sale:** the Bill step (a customer, something on the bill).
- Buy phone, the repair hand-over and a supplier purchase already checked at
  Next; a rating's Next already waits for the stars.

## 5. Newest changes (not on GitHub yet)

These are finished on the computer but **not pushed**. They are not in the APK
people download.

On 21 December they were joined with GitHub's newest work. Where both sides
built the same thing, GitHub's way was kept:

- Adding a customer with the same name and another number: GitHub's way.
- The box you type in moving up above the keyboard: GitHub's way.
- The customer form keeps GitHub's ID details box and ID photos, inside our
  sliding sheet.

### Buy phone: the seller

- Saved names show inside the seller box's own list. "Add new customer" is at
  the top.
- The letters you typed are marked in yellow in the names.
- You can add a new customer with the **same name** as an old one, if the
  number is different.
- The picked seller is one tidy card: name, number, how many phones they sold
  you, **Change** and **Edit**.
- **Change** opens the box ready to type.
- **Edit** opens a form that slides up from the bottom.
- The second number and address are not asked again when the customer already
  has them. They are still saved with the phone.

### The address on an ID card (22 December)

- Scanning an ID card (customer form, Buy phone's seller, Buy phone's new
  customer) fills the customer's Address, City and Pincode when they are
  empty. The town or district goes in City, the pincode in Pincode, and the
  state is left out.
- When the customer already has a different address, the app asks
  **"Use the address from the ID card?"**, showing both. Nothing is replaced
  without a yes.
- The card's words are still kept in the ID details, as before.
- Once, on each phone, older customers with an empty address and an address
  in their ID details get it as their address. Addresses already filled are
  not changed.

### Buy phone: the ID and the boxes

- ID type and number are in one box, with the card scanner inside it.
- Every ⓘ is small and sits on the name line, away from the box.
- More space between boxes.
- The box you type in moves up, so the keyboard does not cover it (GitHub's
  way, see above).

### Closing a form

- One question, "Leave this form?", in place of two different ones.
- "Throw away" is now on the draft's own card, on the drafts page.

### Other

- The customer form is now a sheet in the new look, on the Customers page too.
- The bottom bar is a little shorter. Its icons and words are the same size.
- A repair that is late no longer shows again under "Due today" on Home.
- **Bug fixed:** a repair form left open for over a minute asked "Leave this
  form?" even when nothing was changed.

### Typing with the keyboard up (21 December)

- In every form, Save sits right on the keyboard, with no empty gap under it.
- When a box moves up for the keyboard, its name stays in sight above it.
- After picking a name in a search box, the form goes back to where it was.

### Buy phone: the last four steps (21 December)

These follow the boards the owner picked on 17 December.

- **Phone:** once the laptop has read the phone, its name and details show in
  one card with Edit. Only the colour is left to pick. Any problem, or Edit,
  brings the boxes back.
- **Condition:** one closed line for each part of the phone (Display,
  Physical, SIM, Camera, Audio, Connectivity, Security). Each line says
  "3 to check", "All fine" or "1 not working". A new phone opens on Display.
  All fine (or Done) closes the line and opens the next. A phone being edited
  opens with every line closed.
- **Money:** two questions, "What did you pay?" and "What will you sell it
  for?". The price history sits just above the selling price. Supplier is a
  closed line that says "None, walk-in seller" until it is tapped. The profit
  card stays on top.
- **Photos:** a big card for the next photo, "Photo 2 of 6", with Take a photo
  and Choose from gallery. The six small boxes sit under it.

### Buy phone: calmer, with small forms on top (29 December)

- **Less green.** What is picked is black. Green is left for the main button,
  the profit and small ticks. Every part has the same heading, with a thin
  line between parts. A finished step's tick sits on its line at the top (in
  Repair and Sales too).
- **Condition** is in two parts. **From the checkup:** Scan checkup and one
  closed line for each part of the phone, which can also be opened and checked
  by hand. **Check by hand:** what only a person can see (display clarity,
  white spots, display replaced, damage, Face Unlock, SD card slot), always
  open, with one All fine button. All fine never takes back a fault. A check
  the checkup could not do moves down to Check by hand.
- **Money:** "Amount paid now" is one box right under the price, with
  "All ₹X" inside it, and "To pay the seller later" under it. Cash, UPI, Card
  and Split are four square tiles. The date, the supplier and "Send to repair
  after saving" are one list.
- **Small forms on top:** Split, Add new customer, the seller's second number
  and address, the PIN or password, and the details from the ID card open over
  the form, with Cancel and Done. The line on the page says what was filled
  in, with Edit.

### Easier typing: Buy phone, Repair and Sales (30 December)

- **The box being typed in is bigger** than the others, with bigger words and
  a bigger name. It goes back when the next box is tapped. In the small forms
  they open too. A long number is drawn a little smaller, so all of it
  shows.
- **Money** gets its commas while it is typed (1,25,000). **An IMEI** is shown
  as 35 487910 452368 1 and **a phone number** as 98765 43210. The gaps are
  only shown: the plain number is saved.
- **A wrong amount shakes** when Next or Save is refused because of it.
- **Calculator** in the cost box of Add a repair and Add a cost, as in
  Expenses. In Repair it is the button "Add up: Raw material" under the costs.
- **Undo** for a few seconds after a repair or a cost is taken off, and after
  a line is taken off a bill. The bill's discount comes back with it.
- **Split** on a bill has Card on a row of its own, so ₹1,00,000 shows whole.

### Sales, and one look for what the forms share (29 December)

- **Sales, less green:** what is picked is black, and the scan box is grey with
  a black Scan button. The box being typed in moves to the top.
- **Sales, Paid by:** five square tiles: Cash, UPI, Card, Split and Finance.
- **Sales, Split** opens a small form with Cash, UPI and Card. **Finance** opens
  one with the company, the down payment and how it was paid, and the loan
  number. The bill keeps one line with Edit. Cancel changes nothing. What is
  missing is said on that line when Complete is tapped.
- **The same in Buy phone, Repair and Sales:** the payment tiles, Split, the
  card of the picked customer or seller, and a small picture before each
  question. Other places that ask how it was paid have the tiles too.
- **Buy phone, lock:** only PIN, Pattern and Password, as in Repair.

### Repair and the customer box: small forms on top (29 December)

- **Repair, less green:** what is picked is black, as in Buy phone. Green is
  left for the main button, the profit and small ticks. The profit card is
  white; only the amount is green, or red for a loss.
- **Repair, lock types:** only PIN, Pattern and Password. Tap the picked one
  again to take it off; nothing picked is no lock. A dead phone also has
  "Can't check now". An old repair with another lock still shows it. The Lock
  types list is gone from Settings, as no form used it.
- **Repair, left with the device:** one line says what was left. Tap it and a
  small form has the shop's list in one row that slides sideways, what is picked
  first, with a find box once it is long and "+ New". Pick as many as needed, then Done.
- **Repair:** picking PIN or Password opens a small
  form for the code. Split opens one with Cash and UPI. The line on the page
  says the code, or both amounts, with Edit. Cancel keeps what was there.
- **Repair, Sales and Enquiry:** Add new customer and the customer's address
  open as a small form too. Once there is an address, its line shows it.
- **Every phone number and IMEI box:** how much is typed (0/10, 0/15) is
  beside the name and counts by itself, as in Buy phone.

### After saving (30 December)

- **Settings > The app > After saving** (owner only, for the whole shop, look
  T2). Four tabs: Repair, Bill, Phone bought, Given back. Each step is
  **Off** (no button after the save; still on the record's page), **Ask me**
  (a button, as before) or **By itself**.
- Repair: print job card, WhatsApp the customer, and what is in that message
  (status link, repair terms: on or off). Bill: print, thank on WhatsApp,
  share. Phone bought: label, WhatsApp the seller, declaration. Given back:
  print the bill (a bill with a repair on it follows this one), ask for a
  rating.
- A shop that never chose works as before. By itself: a paper goes straight to
  the phone's print page (never with the lock code), a label prints in the
  first design, one copy, and WhatsApp opens with the message ready; the
  person presses send. Two in a row wait for the person to come back.
- Several phones in one visit: which one to message is still asked. A bill
  waiting for the internet does nothing by itself.

### The usual way to pay (29 December)

- **Settings > Money > Usual way to pay** (owner only): Pick each time (how
  every shop starts, today's way), Cash, UPI, Debit card or Credit card. The
  row says what is picked. Kept with the shop, the same on every phone.
- **Every pay box starts on it:** New sale's Paid by, the finance down
  payment, the change given back from a repair's advance, Collect on a bill
  and Collect all, a repair's balance, Take advance, the new repair's
  advance, Pay seller, Buy phone's Paid by (and "Was it paid to the
  seller?"), Pay supplier and a new purchase's paid now, stock received with
  a cost, Pay outside labour, Expenses, Wallet Add credit, Received from the
  finance company, Sold elsewhere, salary advance and Mark paid, staff reward,
  and how money goes back (cancel a bill, a repair returned unrepaired or its
  advance made smaller) when the record's own way is not one of them.
- **Debit card or Credit card** picks Card, and also the card where the
  shop has a card charge and the box asks which card. Elsewhere Card alone.
- **What stays the same:** the amount boxes start empty with "All ₹X"; a
  record being edited keeps its own way; Split and Finance are never picked;
  a place that takes only Cash and UPI (change given back) starts on nothing
  when the usual way is a card. Anyone can tap another way.
- **Not on it:** spending from a wallet (nothing back, cash back or UPI back:
  whether money goes back is the question, so nothing is picked).
- **With "Pick each time", nothing starts on Cash** (owner, 30 December):
  Expenses, stock received with a cost, and how money goes back start empty
  and the save asks, as every other pay box did.
- **The last way this phone used** is no longer kept (flow review 41): it was
  not read since 24 December.

### The payment note (29 December)

- **Under Cash, UPI and Card, a "Payment note" box:** what to remember about
  that payment, such as who paid and from whose phone. It can be left empty.
- **Where it is typed:** New sale, Collect on a bill and Collect all, a new
  repair's advance, Take advance, a repair's balance, Buy phone (and the extra
  paid on an edit), Pay seller, Pay supplier, a new purchase's paid now, stock
  received with a cost, Pay outside labour and Pay all, Wallet Add credit, Received from the finance company,
  Sold elsewhere, salary advance, Mark paid and staff reward. Expenses already
  had its own note.
- **Where it shows:** beside that payment on the bill, repair, phone and
  supplier pages, in the wallet's history, on the salary card and in a reward's
  "Paid before". A salary's note is on its expense.
- **Never shown to the customer:** not on a bill, job sheet or message.
- **Editing:** a repair's form opens with the last advance's note, and it can be
  changed or cleared. A bill's note opens with its draft.

### For testing only

- **Shop TEST:** a second app on the phone with practice data. Changes show in
  seconds. It sits beside the real app and does not touch it.

---

## 6. When each big thing was added

| When (2026) | What |
|---|---|
| 21 Nov | First version. Customer ratings, repair warranty, Tamil and Hindi words, account delete |
| 22 Nov | Search everything, GST, parts used on repairs, Bluetooth labels, works offline, app tour |
| 23 Nov | Expenses, spreadsheet export, shortcuts, morning reminder, many phones in one visit |
| 24 Nov | Home-screen widget, import contacts, 58 bug fixes |
| 25–26 Nov | Pick a technician, repair alarms, private photo storage, new Reports page |
| 27 Nov | Pay a seller in parts, return a sold phone, wallet points |
| 30 Nov – 1 Dec | Attendance and salary |
| 2–4 Dec | Suppliers, cash book, repairs on credit, outside labour, notifications, print designs, ID card reading |
| 6–7 Dec | Scan the IMEI first, help boxes, moving pictures on empty pages |
| 8–9 Dec | New icons, new Home, the + button |
| 12 Dec | Sticker editor, printing labels from the app, several photos at once |
| 13–14 Dec | Buy a repair customer's phone, new detail pages, supplier pages, Google sign-in inside the app |
| 15 Dec | Green and white look starts, NIIMBOT printer |
| 16–17 Dec | Laptop check, dead phones, several drafts, repeat repair, outside labour page, calculator, month calendar, wallet and discount at hand-over |
| 19 Dec | Green and white on every page, full-screen scan camera, search on Home, Buy phone polish |
| 22 Dec | Simpler Reports page: top card with plain names, tap a number to see where it comes from, the rest under More details (since then: the charts first, that card last) |
| 22 Dec | My day card on More, My profile page |
| 22 Dec | The assistant: a movable round button with today's messages in plain sentences, tappable names, and a button on each |
| 23 Dec | The assistant's new look: line above the button, grouped chat-bubble messages, the person inside the same sheet, swipe to hide until tomorrow |
| 24 Dec | A phone that came in for an enquiry: notification to owner and staff, and a Call card in the assistant |
| 28 Dec | Buy phone asks how the phone is locked (None, PIN, Pattern, Password) and keeps the code |
| 29 Dec | Buy phone calmer (less green), checks in two parts, Amount paid now, small forms on top |
| 29 Dec | Repair: less green, black for what is picked; left with the device as a small form; only PIN, Pattern and Password as lock types; lock code and split advance as small forms; new customer and address too, in Repair, Sales and Enquiry |
| 29 Dec | Sales: less green, Split and Finance as small forms; the payment tiles, person card and headings are the same in Buy phone, Repair and Sales |
| 29 Dec | Settings: Usual way to pay; every pay box starts on it |

Every change, with its date: `git log`.

---

## 7. Not finished

**To build**

- The small ⓘ outside the box, and "the box moves to the top", in the other
  forms. They are only in Buy phone now. The owner will decide.

**To try on a real phone**

- The full-screen scan camera: a real sticker, torch, gallery and zoom.
- Reading a real ID card from the new ID box.

**Only the owner can do**

- A permanent signing key, so that updates always install over the old app.

---

## 8. Bugs we know about

Found on 18 December 2026 by using the app like a shop worker, and read again
against the code on 30 December. Steps for each one are in
[BUGS_FOUND_2026-12-18.md](BUGS_FOUND_2026-12-18.md).

**Fixed:** 1, 2, 6, 7, 8, 9, 10, 15, 17, 21, 22, 23, 26, 30, 32, 33, 34.

**Small things not looked at again (words and looks)**

- **3, 29.** An error is in the wrong place, or the star for a needed box is
  missing.
- **4.** The + button covers a number on Home.
- **5, 20, 28.** The same thing has different names.
- **11, 12, 31.** Repair: the picked problem, the track and the present status
  are not clear.
- **13, 18.** The + menu stays open when you change page, or two add buttons
  show at once.
- **14.** The practice phones have wrong IMEIs.
- **16.** Enquiries: late calls show twice.
- **19.** Pages under More light up "Repairs" in the bottom bar.
- **24, 25, 27.** Two item counts, a filter that is hard to read, and an
  Attendance page with nowhere to go.

## 8b. Flow review fixes (25 to 28 December 2026)

From the flow review of 25 December (`docs/handoff/2026-12-25/`). Checked by analyze and the tests in GitHub; not tried on a phone yet.

- **04**: the enquiry page shows the phone that came in and opens it, the match alert and push open the enquiry with that phone, Make a bill sells it, and any finished bill that sells a customer the phone they asked for marks their enquiry Won
- **09**: the repair form says in one plain line when the typed or scanned IMEI is the shop's own phone, so it goes to repair from its page and not as a customer job
- **F**: Owed to sellers has its own row on More, under Money, for the owner only (the page was only a Home row while money was owed)
- **G**: the photo camera (several photos in a row, used by every page that takes photos) has a torch button, the scan camera's round button, low on the left above Skip; a camera with no torch shows none
- **16**: repair costs follow one rule: the Costs sheet has the hand-over's No cost, a job keeps No cost apart from not known yet (rawCostNone, outsideCostNone; old jobs read as not known), the hand-over and Outside labour page read it, and Edit costs on the Money card is the owner's, or staff's only while the job is open
- **17**: cancelling a bill takes its discount off the repair and puts the price back; a repair that could not be opened again is said on the bill page and tried again by the waiting-bills step
- **18**: the hand-over page closes its own screen after Make the bill, so New bill on the Bill done sheet is no longer closed; a repair closed on a bill is not offered the thank-you a second time
- **19 and 20**: Sold elsewhere and paying the seller are owner only; Sold elsewhere only for a phone a bill could sell
- **21**: a bill kept while offline is dated and counted on the day it was made
- **22**: Home, Reports and the cash book each say what their number counts
- **24**: bill Paid box, finance company, cancel refund and wallet Spend start empty
- **26**: one IMEI rule (imeiKey / sameImeiNumber in imei.dart) for the Scanner, the bill's scans, Buy phone's in-stock check and the repair page's Buy, so a 14, 15 or 16 digit IMEI is the same phone everywhere and Buy phone refuses a second record of it
- **27**: the bill's main scan finds a repair by its sticker, job number or IMEI with the Repair button's own lookup; the camera closes and the repair goes through the same checks and costs before it goes on the bill
- **28**: a supplier's page lists the phones bought from them that are still owed, with the same Pay seller row as Owed to sellers, and counts them in what is owed to them; Owed to sellers is unchanged
- **29 and H**: staff can open Labels (from More and the Scanner's Open the registry) to print a sticker again, and the page shows them no prices; every other /admin page still sends staff home; printing is unchanged
- **33**: the assistant's 'Pay <name> for <month>' opens that person's month page on that month, with the pay worked out now (the Salary card's sum, not the last saved figure); a rating reward's Pay opens the person's wallet with its Pay, and their name opens their own page
- **34**: until the reward payments made are read, the Ratings page and the Staff page say '–' for paid and still to give and Pay waits, and the assistant gives no reward message, as My day and the wallet already do
- **36**: the customer page says what the shop still owes them, with Pay seller (change D)
- **37**: a new bill is kept on the phone as it is filled, like the repair and Buy phone forms: closing asks Leave this form? and keeps it, the next New sale carries on with it (Start fresh clears it), and it is cleared once the bill is made or kept as a draft bill
- **38**: on a new bill a repair's advance pays the rest of the bill first; only what is left over is change, and the bill asks Cash or UPI for it (nothing picked); each job records only its share as given back; bills from before keep their old sums
- **40**: a financed bill's down payment way is tapped, not assumed to be cash
- **40 and A**: one pay row and one collect / pay sheet for every payment, with Split in cash and UPI
- **42**: after closing time, Home, My day and the owner's who-is-in read the app's punch out at closing the way Attendance does: 'Out at 6:00 PM (automatic)', the work clock stops at closing; the button still punches out by hand
- **43**: the month's pay card (the payslip on screen) says the rating reward paid to the person that month, apart from the salary; the printed payslip is unchanged (printing code)
- **44**: removing a staff member also warns about the open repairs still on them, in the same question as their tasks
- **45**: a new repair's No code and Can't read the IMEI ticks are saved on the job, come back on edit, and show on the repair page's lock and phone cards
- **46**: Collect is shown to the owner only on the bill and customer pages
- **47**: small money sheets ask before closing when something was typed
- **48**: Customers page has the black number box (customers in the book) under the search, like the other pages under More
- **39** (owner, 29 Dec): a repair's own money earns wallet points by the bill's rule: the advance when it is taken (new repair form, Take advance), money paid at an old-style hand-over and a balance paid later; one "Points on repair" line per job on the customer's wallet, so the sum is by the whole job (₹150 + ₹150 earns as ₹300). Money given back on the job (advance brought down, change from the advance on a bill or at hand-over, refund on a phone returned unrepaired) takes its points back on a "Points taken back: repair" line, as a cancelled bill does: only while still on the wallet, and it waits for internet. A bill still leaves the advance out of its own points, so it counts once. Nothing for the shop's own phone, a job with no customer in the book, money from before 29 Dec, or with points off. A new customer typed on the repair form gets the advance's points once the form has filed them
- **23** (owner, 29 Dec): staff selling a line, or the whole bill after its discount, under what the shop paid read "This price is too low. Ask the owner." on the line and in the discount box, with no amount; the cost is never handed to a widget they see; the owner keeps "₹X below cost"; a warning only, no discount limit
- **high fixes 1-10**: owner-only bill cancel and wallet, finance share counted when received, enquiry bill sells the stock phone, repair checked at bill completion, repair page opens its bill, no salary from expenses, counter ratings earn nothing, shop phone to repair from scan, product stock-in through the purchase sheet
- **medium fixes 11-14 (not yet checked by CI)**: ask before another customer's repair goes on a bill, one rating per repair visit, Ready before hand-over from the checks card, kept bill takes the repair's new price

Split payment (change A) is on: Collect on a bill, Collect all, a repair's
balance, Take advance on the repair page, Pay seller, Pay supplier, New
purchase (part paid now), Pay outside labour, wallet Add credit and a
financed bill's down payment. Each part is its own Cash or UPI payment; what
is not typed stays due. Not on Expenses, Sold elsewhere or Finance Received,
which keep one way per record. New sale's own Paid by row is unchanged.

- **15 (E)**: a visit with more phones Ready: the hand-over's costs step on
  Make the bill offers them with one chip ("Add them to the bill"); each one
  then gets its own checks and costs, the same steps as the bill's Repair
  button. Nothing is added without the tap.

Not done yet: 32, the rest (the role switches of 28 Dec already check a
finished bill's cancel and more in the database rules; staff can still read
cost prices kept on bills), 30, 31, 49, 50 (printing, being changed elsewhere), 41
(waits on the "usual way to pay" decision), and the two one-hand moves
(the owner's call).

---

## 9. Other documents

| File | What it is for |
|---|---|
| [CONDITIONS.md](CONDITIONS.md) | The owner's conditions. Read this first |
| [RUNTIME_BUGS.md](RUNTIME_BUGS.md) | Bugs found while doing other work |
| [NEXT_STEPS.md](../NEXT_STEPS.md) | What to build next, and the rules |
| [HANDOFF.md](../HANDOFF.md) | Set up a computer, run, test and build |
| [README.md](../README.md) | How the code is arranged |
| [FLOW.md](FLOW.md) | Every rule, and why it is that way |
| [BUGS_FOUND_2026-12-18.md](BUGS_FOUND_2026-12-18.md) | Steps for each open bug |
| [PHONE_FINDINGS_2026-12-15.md](PHONE_FINDINGS_2026-12-15.md) | What the owner found on the phone |
| [UI_ALL_SCREENS_2026-12-19.md](UI_ALL_SCREENS_2026-12-19.md) | Every button on every screen |
| [ATTENDANCE_DESIGN.md](ATTENDANCE_DESIGN.md) | How attendance and salary work |
| [AVOID_THESE_BUGS.md](ai/AVOID_THESE_BUGS.md) | Lessons from old bugs |
| [PLAY_STORE.md](PLAY_STORE.md), [SIGNING.md](SIGNING.md) | Putting the app on the Play Store |
| [PHOTOS_SETUP.md](PHOTOS_SETUP.md), [PUSH_SETUP.md](PUSH_SETUP.md) | Setting up photos and notifications |

### Buy phone: all six pages again (29 December)

- **Top of every form:** plain lines, no tick. The step on screen is thicker.
- **Seller:** "Seller has no ID" comes first and hides the ID boxes. The second
  number and address open from the seller's card.
- **New customer:** one form in Buy phone, Repair, Sales and Enquiry: name,
  number, address, and an ID card line that opens its own small form. A number
  that is a customer's already, a hidden one too, offers to pick them.
- **Condition:** the grade is one line; a tap opens A, B, C and D with what
  each means. The unlock pattern is one line with its picture, and Undo takes
  back the last dot.
- **Money:** the profit is a ring under the prices, shown once an amount is in
  (a dash until both prices are typed, a loss in red). Add a repair and Add a cost are two big buttons, and each thing
  added has its own line with a bin. Purchase date and Supplier are two
  squares. Supplier opens a small form: find one, or type a new name and add
  it with its number. "Send to repair" is a switch on its own card: turned
  on, it asks at once what is wrong, who fixes it and by when (30 December),
  shows that on one line, and Save makes the repair without asking. The total
  cost above Next opens what it is made of.
- **Photos:** "2 of 6" beside the heading; the next box has the black line.
- **Sign:** three points and "Read all"; each extra ID has its own small form.
- **Cameras:** every scan and photo camera looks the same: the picture on top,
  white below, how-to words behind the ⓘ.
- **A new outside person** is added with a mobile number too, wherever one is
  picked.
- Explaining words are behind the ⓘ on all of these pages, and in the other
  forms and sheets too: Repair, Sales, Enquiry, Customer, Product, Receive and
  Count, Staff, attendance and pay, Print. "(optional)" is gone from the names
  of boxes. Home, Reports and the cash book still say what a number counts.
- A repair's profit is the same ring as Buy phone's. Photo boxes on every page
  have the same small black button and a black line on the next empty box.
- Settings > Suppliers and Outside labour add a person with the same form as
  everywhere else (name and mobile number).
- Paying outside labour uses the one shared money form, with the person on top.

## Price reason, Tick all and the sticker page (30 December 2026)

- **Why the price changed:** `priceNote` on the repair, typed in "What is being
  charged?" when the price is not the estimate. `ServiceOrder.priceChangeToTell`
  says when the customer hears it; `functions/status.js` has the same rule.
  After Set, "Tell the customer" opens WhatsApp with the reason and their link.
- **Tick all:** `ServiceRepository.setChecks` writes every tick in one save.
- **Sticker page** (`sticker_editor.dart`): `_rectOf` is the frame as it is
  seen, `_under` the parts under a finger, `_small` the small sticker.
- **Finding code:** `python3 tools/where.py <words>` (see CLAUDE.md).
- **Pay all on Outside labour** opens the one money sheet (R-145): "All",
  a part, or Split. It goes on the oldest job first, each job its own payment.
- **WhatsApp when a phone they asked for comes in** (owner, 30 December): the
  assistant's message has WhatsApp beside Call, and takes the place of "ring
  them back" about the same enquiry. The message is already
  written: what they asked for, the phone that came in and its price
  (`cameInMessage`). The enquiry page's WhatsApp and the person's WhatsApp in
  the assistant send the same one.
- **"More" is small tiles** (look A, owner, 30 December): on repairs, mobiles,
  sales, customers, products, enquiries, salary and beside Save on the forms,
  every option is one tap in a grid, not a long list. Repairs has three
  groups: This job, Money and parts, Print. A step that closes or undoes
  something is a red button at the foot. Picking a status stays a list.
- **Reports in tabs** (look A, owner, 30 December): Today, 7 days, 30 days,
  Month and Dates in one bar; Share and Export beside the dates; then
  Summary (takings, money in, out, profit, customers owe), Sales (profit,
  day by day, what sold best), Mobiles (each phone sold, its cost and
  profit), Repairs (charged, cost, profit, biggest jobs), Products, Expenses
  (by kind, opens Expenses), Money (left over, chart, how it was paid, day by
  day and every entry as their own sheets) and Owed (a tap on a line opens
  how it is worked out and the list).
- **Colours list in Settings:** each name beside its real colour; the box to
  add one is at the foot of the page (30 December).
- **What's new** (30 December): a card once after an update, with a few lines on
  what changed; a new install does not see it. Settings > The app opens it again.
