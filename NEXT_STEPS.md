> **Old (14 December).** Start with `.claude/memory/handoff-2026-12-30.md`.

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

## 1. Ratings: a technician's wallet and a reward the owner sets — DONE (22 Dec 2026)

Joined on 22 Dec with the part-by-part rating page (that page replaced the
yes/no questions, which never went live). What differs from the old plan, and
why:

- The seller of a bill earns too (`salespersonKey`), by the "who helped"
  stars. Outside labour earns nothing. One helper, `reward_wallets.dart`,
  gives every page its sums.
- The technician is still read from the repair (`technicianKey`), not copied
  onto the rating, so old ratings count and the public page carries no staff
  id. A job reassigned after it was rated moves its reward with it.
- The amounts are a history (`ratingRewards`, `settings/rating_reward_rates.dart`):
  a rating earns the amounts in force when it was answered, so setting
  rewards for the first time does not make old ratings worth money.
- Earned is worked out from the ratings, never stored; payouts are
  `ratingRewardPayouts` plus a "Staff reward" expense (`link`
  `ratingReward:<id>`, so it goes to `payrollExpenses`, owner only).
- Staff see their own wallet under More (My wallet), with no customer name.
- Not built: a switch for "ratings given on the shop's own phone earn too".
  Today they all earn.
- `firestore.rules` (`ratingRewards`, `ratingRewardPayouts`) and the rating page
  in `hosting/` are live on `fm-shop-dev-71842` since 22 December 2026.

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
(`lib/data/last_payment_method.dart`, removed 29 Dec: flow review 41; since
then the shop's Usual way to pay in Settings); dates stored as UTC text read in local
time (`lib/domain/common/dates.dart`); forms fit a narrow phone in Tamil and
Hindi on every step; a page for each supplier (`/suppliers/<name>`). Firebase
rules, indexes, 4 functions, storage rules and hosting were deployed to
`fm-shop-dev-71842` on 2026-12-13 and have not changed since.

## When you finish a step

Commit it, push to the dev branch, run the full suite, wait for any running
build, then push the tested commit to `main`. Check the new build succeeded and
that the release says your commit. Then update this file: tick off what you did,
and keep the rest accurate for the next person.
