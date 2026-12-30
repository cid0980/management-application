---
name: assistant-fills-forms
description: The assistant that fills forms by talking (30 Dec 2026). What the owner chose, what is built in lib/domain/assistant/talk, what is left
metadata:
  type: project
---

# The assistant that fills forms

The owner's words are in `docs/CONDITIONS.md`, "The assistant that fills forms".

**Chosen:** look V2 (a chat), with the app's own icons (the icon a thing has on
its own page). Listening with an engine inside the app (`sherpa_onnx`), no
online service. The app warns with the size before a language is downloaded
(English about 375 MB, Tamil about 660 MB); a Settings page downloads and
removes each. Typing needs no download.

**Built** (rules only, no page uses them yet), `lib/domain/assistant/talk/`:
`said.dart` plain words, `heard.dart` one fact and its doubt,
`phone_reader.dart` reads a sentence about a phone, `form_talk.dart` the engine
(asks one thing at a time; a turn says WHAT, the page words it in three
languages), `buy_phone_talk.dart` the Buy phone form (its `draft()` opens in
`openPurchaseSheet(draft:)`), `shop_memory.dart` what the shop already knows.
Tests: `test/assistant/form_talk_test.dart`.

**Left, in this order**

1. The chat page, opened from the assistant's sheet (`assistant_sheet.dart`).
2. Photos inside the chat: the phone, the seller (camera only), the ID card.
   Then the form opens on its Sign step for the declaration and signature.
3. Answers from the shop's own records: mobiles in today, repairs today.
   What was paid shows only to who may see it (`permissions.dart`).
4. The other forms, each as a `TalkForm`: repair, hand-over, bill, expense,
   enquiry, customer, product, supplier purchase, task.
5. Voice: listening, saying the questions aloud (can be switched off), the
   download warning and its Settings page. Not tried on a real phone.
6. Changing a saved phone: an edit keeps no draft, so `PurchaseForm` needs a
   way to take the changes.
