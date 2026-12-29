---
name: house-ui-patterns
description: "Owner-approved reusable UI patterns (swipe-to-contact style, filter chips in a white rounded container) to use everywhere"
metadata:
  type: feedback
---

Owner said "perfect, note this style, we will use it whenever we want" (2026-12-09).

1. Swipe to call / WhatsApp: the card's rounded shape belongs to the still swipe area (ClipRRect 16); only the inside slides, as a flat strip with straight edges. Right = green (Forest.stepOk) "Call", left = dark forest (Forest.forest900) "WhatsApp", colour fills the shape and fades in, max 140 dp, acts past 100 dp, one buzz, springs back (easeOutBack). A small grey grip bar at the card's end instead of a Call button. Code: `SwipeToContact` in lib/ui/widgets/contact_buttons.dart; Home rows use SwipeContactRow (same feel).
2. Filter chips: sit inside one rounded white container, as on the Mobiles (phone) page — not loose chips on the canvas.

**Why:** owner tried them in the preview and approved; a full-size colour behind a separately rounded card "felt like a separate container".
**How to apply:** any new list with swipe or tab filters uses these as-is; don't invent new variants. Related: [[ui-polish-2026-12]], [[show-options-first]].
