# Staff attendance and salary — design for review

Status: **approved and built** (phase 1 and phase 2, Dec 2026).

## Switching it on

`limits/{shopId}.attendance == true` (set by the app's owner in the Firebase
console; a shop cannot write `limits`). Off: no menu item, no Settings page,
no punch button, and the Firestore rules refuse writes to every collection
below. Every rule inside the module is also off by default, so a shop can use
plain punch in / punch out with no setup.

## Where things live (code)

- `lib/domain/attendance/` — rules and sums, no Flutter, no Firebase:
  `punch.dart`, `attendance_rules.dart`, `day_sheet.dart` (pair punches into
  days, hours, late marks, open days), `salary.dart` (Phase 2).
- `lib/data/attendance_repository.dart` (+ Firestore version) — punches,
  requests, rules; `lib/data/salary_repository.dart` (Phase 2).
- `lib/ui/screens/attendance/` — punch card, Who's in today, monthly sheet,
  requests, Settings page; Phase 2 adds pay and salary screens.

## Data (all under `shops/{shopId}/`)

### `attendanceRules/current` (one document)
| field | type | default | meaning |
|---|---|---|---|
| `locationCheck` | bool | false | refuse a punch outside the shop |
| `wifiCheck` | bool | false | a punch on the shop's Wi-Fi counts as made at the shop; with `locationCheck` on too, **either one is enough** (owner, 30 Dec 2026) |
| `shopWifi` | list of `{name, id}` | [] | the shop's routers: the name and the router's own number (BSSID), so a hotspot with the same name does not pass |
| `shopLat`, `shopLng` | number | — | set by the owner standing in the shop |
| `radiusM` | int | 100 | allowed distance in metres |
| `opensAt` | "HH:mm" | "" (off) | for late marks |
| `closesAt` | "HH:mm" | "" (off) | for overtime |
| `graceMin` | int | 0 | minutes after opening that are not late |
| `lateRule` | "perMinute" / "none" / "amount" / "halfDayAfter" | "perMinute" | what a late mark costs; a stored "none" without `lateRulePicked` reads as "perMinute" (owner, 22 Dec 2026) |
| `lateRulePicked` | bool | false | the owner picked the late rule in Settings |
| `minuteAmount` | number | 0 | ₹ a minute late or left early ("perMinute"); 0 = the day's pay over the working minutes |
| `lateAmount` | number | 0 | ₹ per late mark ("amount") |
| `lateCount` | int | 3 | every N late marks = half a day ("halfDayAfter") |
| `halfDayHours` | number | 0 (off) | a day with fewer hours is half a day |
| `weeklyOff` | list of weekday 1–7 | [] | days off |
| `overtimePerHour` | number | 0 (off) | ₹ per hour after `closesAt` |
| `payDays` | "26" / "30" / "month" | "30" | how a monthly salary is split per day (Phase 2) |

### `punches/{id}` — one punch, never edited by staff
`uid`, `kind` ("in"/"out"), `at` (**server time**), `source`
("self"/"owner"/"request"), `by` (uid who wrote it), `lat`, `lng`,
`accuracyM`, `distanceM`, `outsideShop` (bool), `note`, `void` (bool),
`voidReason`, `voidBy`.
A correction is never a delete: the owner voids a wrong punch (it stays, struck
out, with the reason) and adds the right one.

### `punchRequests/{id}` — what the owner approves
`uid`, `kind`, `claimedAt` (the phone's time, only a claim), `reason`
("offline" / "forgot" / "noLocation" / "outsideShop" / "notOnWifi"), `note`, `createdAt`
(server time), `status` ("pending" / "approved" / "refused"), `decidedBy`,
`decidedAt`. Approving writes a punch with `source: "request"` at the time the
owner confirms (they can adjust it).

### Phase 2
- `payRates/{uid}`: `basis` ("monthly"/"daily"/"hourly"), `rate`, `from`
  (date), `by`.
- `salaryAdvances/{id}`: `uid`, `amount`, `method`, `at`, `note`, `by`.
- `salaryMonths/{uid}_{yyyymm}`: the month **as calculated and frozen**:
  `rate`, `basis`, `payDays` and a copy of every rule used, `days`,
  `halfDays`, `hours`, `lateMarks`, `overtimeHours`, `openDays`, `gross`,
  `advances`, `lateDeduction`, `earlyMarks`, `minuteRate`, `minuteCuts`
  [{`day`, `lateMin`, `earlyMin`, `amount`}] (each day "Cut by the minute"
  took money for), `lines` [{`label`, `amount` (+/−)}], `net`, `status`
  ("draft"/"paid"), `paidAt`, `method`, `expenseId`. Marking it paid writes an
  expense in the existing "Salary" kind, so Reports and Cash left stay right.

## How a punch is made (Phase 1)

1. Staff taps **Punch in** on Home (their own phone, signed in as themselves).
2. If `wifiCheck` is on, the Wi-Fi the phone is on is read once
   (`wifi_reader.dart`, `ShopWifiLink.kt`; Android gives the name only with
   location allowed and Location on). The shop's own: the punch passes, with
   "Wi-Fi: name" as its `note`, and the location is not read. Otherwise, if
   `locationCheck` is on: ask for location **while in use only** (no
   background location), read one fix now, refuse a mock location
   (`isMocked`), work out the distance to the shop.
3. The punch is written in a **transaction** with `at: serverTimestamp()`.
   A transaction fails offline instead of queueing, so a punch is never
   stamped with the time it later synced. Offline, location refused, or
   outside the shop → the app offers "Send to the owner" (a punch request)
   instead.
4. Forgot to punch out: the day stays **open** (no hours counted for it) and
   is flagged on the owner's sheet until a request is approved or the owner
   adds the punch.

## Sums (Phase 1, unit-tested)
- A day = first "in" to last "out" (punches voided are ignored; several
  in/out pairs in a day are added up).
- Late mark: first "in" after `opensAt + graceMin` (only when `opensAt` set).
- Left early: the day's last "out" more than `graceMin` before `closesAt`
  (not on a weekly off, a day left open, or today before closing time).
- Cut by the minute: (minutes late + minutes left early) × (a day's pay ÷
  the person's working minutes), or × `minuteAmount`; at most a day's pay;
  not on a half day; not for hourly pay (it already stops for those minutes).
- No punch out (owner, 22 Dec 2026): at closing time the app punches out by
  itself (`WorkDay.autoOut`, not stored; a punch out added by hand replaces
  it) when the punch in was on a working day, opening and closing are set,
  and it was no earlier than 2 hours before opening and before closing; the
  hours count from opening at the earliest. Otherwise the day stays open and
  is not paid (not in days worked; a monthly salary misses it like an absent
  day; a weekly off left open adds no day) until the punch out is added.
- Half day: closed day with hours < `halfDayHours` (only when set).
- Overtime: hours after `closesAt` (only when set and the rate is > 0).
- Weekly off days are never late or absent.
- Edge cases tested: punch across midnight, out without in, two "in"s, an
  open day at month end, a voided punch, a day with only a request pending,
  shop opening time unset, weekly off worked.

## Salary (Phase 2, unit-tested)
- Monthly (as built): a day's pay = rate ÷ 26, 30 or the days in the month
  (setting); the month's pay = the full rate − a day's pay for each working
  day missed (a half day: half) + a day's pay for each weekly off worked.
  So a full month is always the full salary, whatever the month's number of
  Sundays (the first version, "day's pay × days worked", paid 25/26 in a
  month with five Sundays; the test caught it).
- Daily: rate × days worked. Hourly: rate × hours (open days not counted).
- Then − late deduction (per the rule), + overtime, − advances in the month,
  ± the owner's lines. Amounts through the existing money helpers.
- An advance is money out on the day it is given (a "Salary" expense then);
  marking the month paid writes the rest (the net) as another "Salary"
  expense. Together they are the month's pay in Reports.
- A month is frozen when the owner saves it: changing a rate later never
  changes a saved month.

## Firestore rules (exact text to be added; emulator tests for each line)

```
function attendanceOn(shopId) {
  return exists(/databases/$(database)/documents/limits/$(shopId))
    && get(/databases/$(database)/documents/limits/$(shopId))
         .data.get('attendance', false) == true;
}

match /attendanceRules/{doc} {
  allow read: if isMember(shopId);                 // staff need the shop spot
  allow write: if isAdminOf(shopId) && attendanceOn(shopId);
}

match /punches/{id} {
  allow read: if isAdminOf(shopId)
    || (isMember(shopId) && resource.data.uid == request.auth.uid);
  // Staff: only their own, only now (server time), only as themselves.
  allow create: if attendanceOn(shopId) && isMember(shopId) && (
      isAdminOf(shopId)
      || (request.resource.data.uid == request.auth.uid
          && request.resource.data.by == request.auth.uid
          && request.resource.data.source == 'self'
          && request.resource.data.at == request.time
          && request.resource.data.get('void', false) == false
          && request.resource.data.keys().hasOnly([
               'uid','kind','at','source','by','lat','lng','accuracyM',
               'distanceM','outsideShop','note','void'])));
  allow update: if isAdminOf(shopId);              // voiding is an update
  allow delete: if false;                          // never; void instead
}

match /punchRequests/{id} {
  allow read: if isAdminOf(shopId)
    || (isMember(shopId) && resource.data.uid == request.auth.uid);
  allow create: if attendanceOn(shopId) && isMember(shopId)
    && request.resource.data.uid == request.auth.uid
    && request.resource.data.status == 'pending'
    && request.resource.data.createdAt == request.time;
  allow update: if isAdminOf(shopId);
  allow delete: if false;
}

// Phase 2: owner writes; staff read only their own.
match /payRates/{uid} {
  allow read: if isAdminOf(shopId) || (isMember(shopId) && uid == request.auth.uid);
  allow write: if isAdminOf(shopId) && attendanceOn(shopId);
}
match /salaryAdvances/{id} {
  allow read: if isAdminOf(shopId)
    || (isMember(shopId) && resource.data.uid == request.auth.uid);
  allow write: if isAdminOf(shopId) && attendanceOn(shopId);
}
match /salaryMonths/{id} {
  allow read: if isAdminOf(shopId)
    || (isMember(shopId) && resource.data.uid == request.auth.uid);
  allow write: if isAdminOf(shopId) && attendanceOn(shopId);
}
```

**The catch-all.** Today `match /{collection}/{document=**}` lets every
member READ every collection and only excludes some from WRITE. Firestore ORs
matches, so the blocks above alone would leak pay to all staff. The catch-all
changes to:

```
match /{collection}/{document=**} {
  allow read: if isMember(shopId) && !(collection in kPrivate);
  allow write: if isMember(shopId) && !(collection in kTight);
}
// kPrivate = ['punches','punchRequests','payRates','salaryAdvances','salaryMonths']
// kTight   = kPrivate + ['members','invites','expenses','usage','attendanceRules']
```
(written out as literal lists in the rules file). Emulator tests: staff
cannot read another person's punch, rate, advance or month; cannot write a
punch for someone else, with a phone time, as "owner", or after the flag is
off; cannot update or delete any punch; the owner can.

Note: the salary expense keeps using the existing `expenses` rule (members
create, admins change) — the owner is the one marking a month paid.

## What a rule cannot stop (said plainly)
- A rooted phone or a modified app can report a false location; the app
  refuses Android's "mock location" flag, and the rules can only check the
  numbers it sends. Server time cannot be faked.
- Staff on a shared phone signed in as someone else: out of scope.

## Packages and store
- `geolocator` (current version checked at build time) for one location fix
  and `isMocked`. Android permissions: `ACCESS_FINE_LOCATION`,
  `ACCESS_COARSE_LOCATION` only — **no** `ACCESS_BACKGROUND_LOCATION`.
- `docs/privacy-policy.md`: precise location read only at the moment of a
  punch, stored with the punch, seen by the shop's owner, never shared.
- `docs/PLAY_STORE.md`: Data safety → Location (precise), collected, not
  shared, purpose "App functionality"; foreground only.

## Not in this work
PF, ESI, official payslips, incentives from star ratings.
