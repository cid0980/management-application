# Rules for Claude in this repository

- **Building UI never changes how a function works.** When building or
  restyling screens, change only how things look and where they sit. Keep
  every existing callback, save, validation, calculation, repository call and
  route as it is. If a UI change seems to need a behaviour change, or a bug
  turns up, stop and ask the owner first, and keep it as its own commit.
  (Owner, 2026-12-13. Details: `.claude/memory/ui-keep-behaviour.md`.)
- **Every field a form saves must show where it is used.** When you add or
  change a form field, follow it the whole way: the model's `toMap` and
  `fromMap`, the form's edit branch (it must load the value back), the
  details page, the list card, linked pages (customer, supplier, staff,
  outside labour), prints and reports. Then update its row in
  `docs/FIELD_MAP.md` in the same commit. A value picked in a form and shown
  as "Nobody" or blank elsewhere is a bug. (Owner, 2026-12-19.)
- **Saves merge.** Repositories write with `merge: true`. A key left out of
  `toMap` when it is empty is never cleared in Firestore, and a form that
  does not pass a field on edit writes its default over the stored value.
  To clear a value, write it (empty, 0, `false`) or delete it on purpose.
- **Commits:** author `Asen <asencid07@gmail.com>` (GitHub `cid0980`), with
  no Claude name, no `Co-Authored-By` and no "Generated with" line.
- **Old records must keep opening.** New fields need a safe default when the
  key is missing. No migrations that rewrite or delete stored data.
- **Every place that takes a photo offers the camera and the phone's
  gallery**, several at once where more than one photo fits, through the
  shared helper in `lib/ui/widgets/photo_source.dart` (`pickPhotoSource`,
  `pickGalleryPhotos`). In-app cameras put Skip on the left and Done on the
  right. (Owner, 2026-12-19.)
- **Changes the owner asks for are app-wide.** A fix asked for on one page
  (a camera button, an upload option, a picker choice) goes on every page
  that has the same thing. Grep for every use of the shared widget or field
  before calling it done, and fix the shared widget rather than one screen.
  (Owner, 2026-12-19.)
- **Outside labour can do a repair.** Wherever a repair's technician is
  picked, use `TechnicianPicker` with `outsideBy` and `onOutsidePicked`
  (it offers "Outside: <name>"). Wherever a repair's technician is shown,
  use `ServiceOrder.workedBy` / `outsideOnly`, never `technician` alone, so
  an outside job never reads "Nobody". The bill and enquiry "Taken by"
  pickers are staff only. Outside people's numbers are in settings
  (`labourPhones`, `setLabourPhone`).
- **Edit paths are tested like create paths.** Every saved field must load
  back into the form on edit, save when changed, and save when cleared,
  including fields edited from inside another form (a customer's ID from
  the repair, bill or phone form). (Owner, 2026-12-19.)

- **One job, one form.** A thing that is added or edited in more than one
  place (a supplier, an outside labour person, a customer, a repair cost)
  has one shared form, opened from every place, with the same boxes and the
  same save. Never write a second copy, and never a shorter "add by name
  only" beside a full form. When you meet two forms doing one job, tell the
  owner and ask before joining them. The supplier and outside labour form is
  `lib/ui/widgets/contact_person_form.dart`: adding asks for the name and
  the mobile number, the note shows only on edit (`addContactPerson` is the
  way to add one from inside a form). A new customer is `NewCustomerForm` in
  `customer_picker.dart` everywhere, Buy phone too: name, number, address
  and one line for the ID card that opens its own small form.
  (Owner, 2026-12-29.)
- **Every sub-part opens as its own small form on top** (`showInputSheet`),
  never as boxes or a list opening inside the page, so the main form stays
  light and the user does one job at a time. After Done the form shows one
  line or card with what was picked. (Owner, 2026-12-29.)
- **No explaining note sits on a page,** not a short one and not one that
  shows up after a tap. It goes behind the small "i" (`HelpButton`).
  Warnings, errors and the shop's own figures stay in view.
  (Owner, 2026-12-29.)
- **All forms follow one single style.** A change to a part one form shares
  with another goes on every form, by changing the shared widget.
  (Owner, 2026-12-29.)

- **Follow the owner's conditions** in `docs/CONDITIONS.md`. Read it before any
  work. Add each new condition the owner gives to it.
- **Found a bug while doing something else? Write it in
  `docs/RUNTIME_BUGS.md` at once** and tell the owner. Ask before fixing it,
  unless the owner asked for the fix. (Owner, 2026-12-19.)
- When a feature is added or changed, update `docs/FEATURES.md`.

The project's notes are in `.claude/memory/`. Read
`.claude/memory/MEMORY.md` first.

Start with `.claude/memory/handoff-2026-12-30.md`: what was built last, what is
open, how to test and push. `NEXT_STEPS.md` is from 14 December, only for its
history.

## Finding code: never read a whole file to look for something

Many files have 1,000 to 6,000 lines (owner, 2026-12-30: do not dump whole
files, know the structure first). Use the finder; it reads the code as it is
now, so it is never out of date:

```
python3 tools/where.py tick all          # which file and line (all the words)
python3 tools/where.py -o <file>         # a file's classes and methods, with lines
python3 tools/where.py -m lib/ui/screens/service   # what each file of a folder is
```

Then read only those lines (`sed -n 553,562p <file>`). For words seen on a
page: grep them in `lib/l10n/app_en.arb`, then grep the key in `lib/ui`. For a
saved field: its row in `docs/FIELD_MAP.md`. The docs are long too: grep them
for the area at hand, do not print them whole (`docs/CONDITIONS.md` is the one
to read before work).

## How the app is laid out

Flutter app (`fm_shop`, "Shop Manager") for mobile-phone shops. Firebase:
Firestore, Auth, Storage, Cloud Functions. One shop per `shops/{shopId}`;
every path goes through `lib/data/firestore_paths.dart` (a repository never
names a collection itself). Dev project: `fm-shop-dev-71842`.

- `lib/domain/<area>/` — models (`toMap` / `fromMap`) and pure rules, one
  area per folder: `service` (repairs, outside labour), `sales`,
  `inventory` (second-hand phones), `customers`, `products`, `enquiries`,
  `expenses`, `tasks`, `attendance`, `reports`, `settings`, `ratings`.
- `lib/data/` — repositories. `<area>_repository.dart` is the interface plus
  the in-memory demo store; `firestore_<area>_repository.dart` is the real
  one.
- `lib/ui/screens/<area>/` — pages. Each area has a form sheet
  (`*_form_sheet.dart`), a list and a details page (`*_detail_screen.dart`,
  "layout B" widgets in `lib/ui/widgets/detail_layout.dart`).
- `lib/ui/widgets/` — shared pieces: `customer_picker.dart`,
  `id_proof_field.dart` (ID number + text scan), `shots_camera.dart`
  (several photos in a row, Skip/Done), `scan_camera.dart`,
  `photo_strip.dart`.
- `lib/app/router.dart` — routes. `lib/l10n/` — English, Tamil, Hindi
  (`.arb` files, then `flutter gen-l10n`; add every new word in all three).
- `lib/data/printing/documents.dart` — job sheet, bill, declaration.
- `test/` — unit, widget and Firestore rules tests (`test/rules/`).

## Which page reads which data

| Collection | Written by | Read by |
|---|---|---|
| `service_orders` (repairs) | repair form, hand-over page, Costs/Pay sheets on repair details | repair list and details, customer page, Outside labour page, due payments, cash book, reports, job sheet and bill, product page (parts used), second-hand page (stock repairs) |
| `sales` (bills) | bill form, collect dialog, cancel | bill list and details, customer page, product page, due payments, cash book, reports, printed bill |
| `second_hand_mobiles` | second-hand form, details page actions, sale (marks sold) | stock list and details, customer page (phones sold to the shop), owed to sellers, reports, label, declaration |
| `customers` | customer form, pickers (new customer), auto-filed from repairs, bills, enquiries, phones | customer list and page, every customer picker, wallet |
| `products` | product form, supplier purchase (stock in), sales (stock out) | product list and page, bill form, supplier page |
| `enquiries` | enquiry form | enquiry list and page, customer page |
| `expenses` | expense form, salary advances and payslips | expenses, Money out, cash book, reports |
| `supplierPurchases` | new purchase sheet, pay supplier | suppliers list, supplier page, Money out, not settled |
| `tasks` | task form, tick | tasks pages |
| `members`, `invites` | staff page | technician picker, task assignee, attendance |
| `settings/options` | settings, "add" in pickers | every picker list, including outside labour names |
| `ratings` (top level) | repair hand-over, customer rating page | ratings page, wallet pages, staff page (rating rewards earned) |
| `ratingRewardPayouts` | Pay on the Ratings page, a wallet or the Staff page (with a "Staff reward" expense in `payrollExpenses`, both at once, online only) | ratings page, wallet pages, staff page, My day |
| `photoMoves` | the photo queue, once a photo taken offline is uploaded | any phone showing that photo's waiting address (`shop_photos.dart`) |

Outside labour has no collection of its own today: the names are in
`settings/options` and the cost and payments are on each repair
(`outsideLabourBy`, `outsideLabourCost`, `outsideLabourPayments`).

`docs/FIELD_MAP.md` lists every form field, where it is saved and every page
that shows it, with the known broken links. Read it before changing a form.

## Working without internet

- Plain saves use `localWrite` (`firestore_errors.dart`): on the phone at
  once, sent later.
- Buttons that used a transaction go through `onlineOrOffline`
  (`offline_write.dart`): offline, the same rule runs on the phone's copy
  and a grown list is written as `arrayUnion`, money and stock as
  `increment`. A new transaction needs the same treatment.
- Owner's rule (2026-12-19): a payment that clears what is owed, money out
  of a wallet and selling stock need internet (`NeedsInternet`). Bills wait
  on the phone and complete once online (`pending_bills.dart`).
- Photos that cannot go up are kept on the phone with a waiting address
  `fs://shops/<shop>/pending/<id>.jpg` and sent by `PhotoQueue`
  (`photo_queue.dart`); `photoMoves/<id>` says where each went. Records are
  not rewritten.
- Label numbers: each phone keeps 20 taken while online
  (`firestore_label_repository.dart`).
- Online only: invoice numbers, attendance punches, Look it up, rating
  links, contact import, creating or joining a shop.
