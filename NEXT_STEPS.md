# NEXT STEPS — read this first, with your agent, before changing anything

Written 2026-12-14 (end of the overnight session). `main` and the dev branch
`ccr-25f6994b-8p2j7q` were both at commit `88679fd`, build 199, 2,480 tests
passing, `flutter analyze` clean. Everything the owner asked for before this
is done and shipped; the three items below are all that is left.

Read in this order: this file, then `CLAUDE.md`, then `.claude/memory/MEMORY.md`,
then `HANDOFF.md` sections 3, 4, 7, 8 and 9 (setup, Firebase, the rules the tests
enforce, how the owner likes changes, state). If this file and `HANDOFF.md`
disagree, this file is newer.

## The owner's rules (they apply to everything below)

- **Building UI never changes how a function works** (`CLAUDE.md`). Restyling
  changes only how things look and where they sit. Keep every callback, save,
  validation, calculation, repository call and route. If a UI change seems to
  need a behaviour change, or you find a bug on the way, put it in its own
  commit and say so. The owner has said not to wait for approval on asked-for
  work, but a behaviour change is still its own commit.
- Commit as the owner: `git -c user.name=Asen -c user.email=asencid07@gmail.com commit`.
  No Claude name, no `Co-Authored-By`, no session link in the message.
- The repo is **public**. Never commit a keystore, `android/key.properties`,
  `*.jks`, `.env`, `build/`, `node_modules/` or any key or token.
- Never build the APK on a computer. Every push to `main` makes GitHub build
  one (about 15 minutes, `.github/workflows/build-apk.yml`); a new push cancels a
  running build, so wait for the running one to finish before pushing again.
  The download is always
  `https://github.com/cid0980/management-application/releases/download/latest/shop-manager.apk`.
  A build can fail from Maven Central refusing a download (HTTP 429) — that is
  not our code; re-run only the failed jobs once.
- Firebase: always `--project fm-shop-dev-71842`. Never `fren-75087` (live
  for another app).
- Test first, then fix. `flutter analyze` and the whole `flutter test` (about
  7 minutes) must pass before anything goes to `main`. Format only the files you
  touched. Do not edit `lib/` or `test/` while a full run is going in the same
  checkout (use a second `git worktree` for the run).
- `test/_tmp/` is not git-ignored and the full run picks it up: `git add` named
  files only and delete `test/_tmp` after use.
- A translation (`.arb`) file is changed by **adding lines as text**, then
  `flutter gen-l10n`; never load-and-save the whole file with a script (it
  rewrites hundreds of lines). Add every new word in English, Tamil and Hindi.
- Every bug you find becomes a rule in `docs/ai/AVOID_THESE_BUGS.md`, and the
  same rule, written generically, in the public repo `cid0980/ai-avoid-bugs`.

## 1. Ratings: a technician's wallet and a reward the owner sets (owner said yes)

What it should do. When a customer rates a finished repair, the technician who
did it earns a reward. The owner sets the reward per star count in Settings
(for example ₹0 for 1–3 stars, ₹20 for 4, ₹50 for 5). Each technician has a
wallet: earned, paid out, still due. The owner pays it out from the Ratings
page; staff see their own wallet only.

What exists today (checked 2026-12-14):
- `lib/domain/ratings/rating.dart` — `Rating` has token, shopId, orderId,
  orderNumber, shopName, device, customerFirstName, createdAt, stars, comment,
  ratedAt. **No technician.** `ServiceOrder` (`lib/domain/service/service_order.dart`)
  has `technician` (a name) and `technicianUid` (the account; empty when only a
  name was typed).
- A request is made in `requestFor` (`lib/data/rating_repository.dart` and
  `lib/data/firestore_rating_repository.dart`), via `ratingRequestFor` in
  `lib/domain/ratings/rating.dart`. The customer answers once; the first answer stands.
- `firestore.rules`, `match /ratings/{token}` (about line 499): `allow get: if true`
  (anyone with the link), `create` only with exactly the listed keys
  (`hasOnly([...])`), `update` only stars/comment/ratedAt.
- The pattern to copy for paying out: `SalaryAdvance` in
  `lib/domain/attendance/salary.dart` and `lib/data/attendance/salary_repository.dart`.
  An advance is a record **and** a "Salary" expense (`expenseId`), so the cash
  drawer and Reports count it with no change to Reports. Its rules:
  `match /salaryAdvances/{id}` in `firestore.rules` (owner only).

Plan (test first, one commit per step):
1. **Settings.** Reward per star count on `ShopSettings`, owner only, whole
   rupees, 0 allowed, never negative. Default 0 for every shop, so nothing
   changes until the owner sets it (AVOID §10: a new field needs a safe default).
2. **Who earns it.** When the request is made, copy the job's `technicianUid`
   onto the rating so a later reassignment does not move it. Jobs with no
   `technicianUid` and old ratings without one count for nobody — never guess
   from the name. **Privacy decision:** `ratings` is readable by anyone who has
   the link, so copy only the opaque uid, never a name or phone. Add the new
   field to the `create` `hasOnly` list in `firestore.rules`, update
   `test/rules/rate_page.test.mjs`, run the rules tests (`test/rules/README.md`),
   and deploy rules to `fm-shop-dev-71842` (HANDOFF section 4).
3. **The wallet is worked out, never stored as a running total.** Earned = sum
   of the reward for each *answered* rating of that technician's uid, at the
   settings in force now. The customer writes the answer, and the rules let
   them change only stars, comment and time, so the reward cannot be stamped
   on the rating when it is answered. Say on the page that a changed reward
   changes what older ratings are worth, and ask the owner if they want it
   frozen at payout instead. Paid = payout records. Due = earned − paid, never
   below 0 on screen.
4. **Paying out.** A payout record (amount, day, method, who paid, `expenseId`)
   plus a matching expense, like `SalaryAdvance`; owner only in the rules;
   undo writes the reverse (`lib/data/attendance/salary_repository.dart` shows both). Add a
   category such as "Reward" only after reading how "Salary" is defined in
   `lib/domain/expenses/expense.dart` and `lib/ui/screens/expenses/expense_labels.dart`.
   Check that the cash book and Reports show the payout once, and exactly once.
5. **Screens.** Owner: Ratings page (`lib/ui/screens/ratings/ratings_screen.dart`)
   gets each technician's earned / paid / due and a Pay button. Staff: their own
   wallet on a page they already open (Tasks or More). Use the layout-B widgets
   in `lib/ui/widgets/detail_layout.dart`. Tamil and Hindi at 360 wide must not
   overflow (`test/ui/overflow_sweep_test.dart`).
6. **Tests that must exist:** reward by stars; 0 reward earns 0; an unanswered
   rating earns nothing; a rating answered twice earns once; a reassigned job
   keeps the original technician; a payout moves due down and drawer money out
   by the same amount, once; undo puts both back; staff cannot read another
   technician's wallet or write a payout (rules test); an admin deleting a
   rating lowers earned.

## 2. The 8 entry forms in the details layout (owner said yes) — look only

The details pages (handset, customer, repair, sale, enquiry, supplier, …) are
already in "layout B" (`lib/ui/widgets/detail_layout.dart`: `DetailHero`,
`SummaryTitle`, `SummaryAmount`, `FoldRow`, `DetailList`, `FactBlock`,
`ContactButtons`). The forms are not. The forms:

- `lib/ui/screens/customers/customer_form_sheet.dart`
- `lib/ui/screens/enquiries/enquiry_form_sheet.dart`
- `lib/ui/screens/expenses/expense_form_sheet.dart`
- `lib/ui/screens/products/product_form_sheet.dart`
- `lib/ui/screens/sales/sale_form_sheet.dart`
- `lib/ui/screens/second_hand/second_hand_form_sheet.dart`
- `lib/ui/screens/service/service_form_sheet.dart`
- `lib/ui/screens/tasks/task_form_sheet.dart`

(They share `lib/ui/widgets/form_steps.dart` and `lib/ui/widgets/form_jump.dart`.)

How to do it safely:
- This is look only. Keep every field key, check, step, draft restore, save and
  route as it is. Every existing test must pass **unchanged**; if a test has to
  change, you changed behaviour — stop and undo.
- Do the **customer form first** (smallest), push it to the dev branch, and let
  the owner see it before doing the other seven. "The details design" is the
  owner's picture, not a spec: title block on top, sections as folded cards.
- One form per commit. After each: that form's tests, `test/ui/overflow_sweep_test.dart`
  (it walks every step of the Home forms in Tamil and Hindi at 360 wide), analyze.
- Overflow tests use the square test font with no app theme; if something looks
  tight, check with the real fonts before widening anything
  (`.claude/memory` note `project_overflow_checks_test_font`).

## 3. A stable signing key — only the owner can do this

Every build is signed with a test key, so a phone that has a build signed
differently may refuse to update (the owner has to uninstall first, which
clears local data). HANDOFF section 5 explains the steps. The owner makes their
own keystore and adds it to the GitHub repository secrets. **An agent must never
create, print or commit a keystore or its passwords** — the repo is public.

## Already done — do not redo

Overnight 2026-12-13 to 12-14, all in build 199 and in the tests: bug sweeps
across every area; Buy this phone from a repair; button press animation; page
open animation; sample pictures; details pages in layout B; app tour rebuilt;
Settings search; hourly staff pay the fixed late fine (test in `test/domain/salary_test.dart`);
a new bill and a new repair advance start at the last payment method
(`lib/data/last_payment_method.dart`); dates stored as UTC text read in local
time (`lib/domain/common/dates.dart`); forms fit a narrow phone in Tamil and
Hindi on every step; a page for each supplier (`/suppliers/<name>`). Firebase
rules, indexes, 4 functions, storage rules and hosting were deployed to
`fm-shop-dev-71842` on 2026-12-13 and have not changed since.

## When you finish a step

Commit it, push to the dev branch, run the full suite, wait for any running
build, then push the tested commit to `main`. Check the new build succeeded and
that the release says your commit. Then update this file: tick off what you did,
and keep the rest accurate for the next person.
