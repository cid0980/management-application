---
name: card-charge
description: "Owner's card charge decisions (22 Dec 2026) — debit/credit %, bill look A, start 0%, no GST, refund is a setting; built uncommitted in mgmt-join"
metadata:
  type: project
---

Card charge, decided by the owner on 2026-12-22:
- The customer pays it, as its own line on the bill (bill look **A**: "Which card?" chips under Paid by, the charge a line in the summary).
- Debit and Credit each have a % in Settings. Both **start at 0%** until the owner types them. At most 20%.
- **No GST** on the charge.
- Whether a cancelled bill gives the charge back is **a Settings switch** (owner: "include this as a option in setting so they decide"). On by default.
- On **every** card payment taken from a customer (owner, 22 Dec, "fix these"): bill, hand-over, repair advance, balance collected later, finance down payment. Card in Buy phone, Pay seller and the Sold box gets no charge.
- The paid box takes the **bill amount**; the app adds the charge and shows "On the card machine".

**Why:** the shop pays the bank a fee on card payments and passes it on to the customer.

**How to apply:** the charge is never owed (`cardCharge`, `cardKind`, `cardChargePct` sit apart from `total` and `balanceDue`), and the rate is stamped on each record. The Firestore rule (only an admin changes the %) went live 22 Dec. Code built and tested, uncommitted. Related: [[price-later]], [[test-on-phone]].

**22 Dec 2026:** all of it pushed to main, d243494, CI build 260. The staff rule for the % is live.
