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
