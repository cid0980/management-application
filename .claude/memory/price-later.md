---
name: price-later
description: 21 Dec owner rule — staff buy phones with no selling price; phone waits (not sellable) until admin sets it; designs A/B/C drawn, awaiting pick
metadata:
  type: project
---

Owner, 2026-12-21: staff fill only the buy price and "paid now" in Buy phone. The phone sits waiting; it can't go on a bill until an admin (or higher) sets the selling price, then it moves to In stock.

Owner's answers: admin sets it on the phone page, plus a "Needs price" chip/filter on Mobiles; admins still see the selling price box in Buy phone but it is optional; old phones with ₹0 price wait too (nothing stored is rewritten).

Designs drawn first on the canvas (pages priceA/B/C, boards Price-A1..C3): A = 4th tab "Needs price" + amber strip on the phone page; B = "Set price" button on the card, dashed amber edge; C = amber strip on the list + Bought/Repaired/Price/Sold steps. Owner picked only C's strip (comment, 21 Dec); the phone page stays as it is, an admin sets the price via Edit.

BUILT 21 Dec in mgmt-join, uncommitted (patch all-21dec-final5.patch in the old scratchpad): `isSellable` needs price>0, `needsPrice`, In stock tab excludes waiting, strip `waiting-for-price` on Mobiles, price box admin-only and optional (`isShopAdmin` in margins.dart), no guessed/added price for staff, repair-done keeps price for staff and invents none, bill refuses 'no selling price yet'. 3010 tests pass; walked on the phone. Must be its own commit, apart from the 21 Dec batch.

Owner then (21 Dec) asked to fix the phone page: it now shows 'Needs price' + 'No price yet'; main button admin 'Set the price' (Edit opens on Money, atPrice), staff 'Waits for the owner's price' (message only); staff repair message drops 'price'. Owner: the rule is for bought phones only, never customer repair jobs. Still open: R-13; 'Sold elsewhere (no bill)' still offered on a waiting phone.

After building: walk one phone on the owner's phone — buy (staff) → repair → set price → sell — and check the price at every step.

**How to apply:** this is a behaviour change (sellable rule), so keep it its own commit. See [[show-options-first]], [[test-on-phone]], [[phone-checkup-step4]].
