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

**Built**, rules in `lib/domain/assistant/talk/`:
`said.dart` plain words, `heard.dart` one fact and its doubt,
`phone_reader.dart` reads a sentence about a phone, `form_talk.dart` the engine
(asks one thing at a time; a turn says WHAT, the page words it in three
languages), `buy_phone_talk.dart` the Buy phone form with its photos (its
`draft()` opens in `openPurchaseSheet(draft:)`), `shop_memory.dart` what the
shop already knows, `shop_answers.dart` questions about the day and "find ...",
`word_help.dart` the words offered while typing.
The page: `lib/ui/screens/assistant/` (`assistant_chat.dart`, its words and
icons in `chat_words.dart`), route `/assistant`, opened from the assistant's
sheet. Only typing so far. The form does the saving: the chat opens it filled
in for the signature. Left half way it is a Buy phone draft on Mobiles.
Tests: `test/assistant/`, `test/ui/assistant_chat_test.dart`.

**Left, in this order**

1. The other forms, each as a `TalkForm`: repair, hand-over, bill, expense,
   enquiry, customer, product, supplier purchase, task.
2. Voice: listening, saying the questions aloud (can be switched off), the
   download warning and its Settings page. Not tried on a real phone.
3. Changing a saved phone: an edit keeps no draft, so `PurchaseForm` needs a
   way to take the changes.

**Voices that speak** (checked 30 December 2026): the engine's own list has
English and Hindi, about 67 MB each to download (`vits-piper-en_US-*`,
`vits-piper-hi_IN-*` on sherpa-onnx's `tts-models` release). It has no Tamil:
Tamil has to use the phone's own voice (`flutter_tts`), if the phone has one.
Not tried on a phone.
