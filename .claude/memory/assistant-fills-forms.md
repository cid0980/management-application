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
(sizes below); a Settings page downloads and
removes each. Typing needs no download.

**Built**, rules in `lib/domain/assistant/talk/`:
`said.dart` plain words, `heard.dart` one fact and its doubt,
`phone_reader.dart` reads a sentence about a phone, `form_talk.dart` the engine
(asks one thing at a time; a turn says WHAT, the page words it in three
languages), `buy_phone_talk.dart` the Buy phone form with its photos (its
`draft()` opens in `openPurchaseSheet(draft:)`), `shop_memory.dart` what the
shop already knows, `shop_answers.dart` questions about the day and "find ...",
`word_help.dart` the words offered while typing (told what is known, so a
brand already said is not offered), `chat_sense.dart` what a sentence is for,
`repair_talk.dart`, `expense_talk.dart`, `native_words.dart` (Tamil and Hindi
script to the plain words the reader knows).
The page: `lib/ui/screens/assistant/` (`assistant_chat.dart`, its words and
icons in `chat_words.dart`, small pieces in `chat_parts.dart`), route
`/assistant`. Settings page `chat_settings.dart`; this phone's choices in
`lib/data/chat_prefs.dart`; the shop's short words in `chatWords`.

**Saving:** the chat writes the form's draft and runs the REAL form unseen
(`lib/ui/widgets/unseen_form.dart`, `saveUnseen:` on `openPurchaseSheet`,
`openServiceSheet`, `openExpenseSheet`). It hears which fields are missing and
asks for them. Never write a second save.
Tests: `test/assistant/`, `test/ui/assistant_chat_test.dart`.

**Left, in this order**

1. Voice: listening is built in `lib/data/listening/` (`listen_models.dart`
   the files, `listen_store.dart` the download, `ear.dart` the microphone and
   the engine in its own isolate, `speech_end.dart` when somebody has
   finished), its row and list in `listen_languages.dart`. NOT tried on a
   phone. Models: English Parakeet CTC 110M (132 MB), Tamil IndicConformer (138 MB),
   Hindi IndicConformer (197 MB), all int8 for `sherpa_onnx`
   `OfflineRecognizer` NeMo CTC. Direct files on Hugging Face:
   `VocaHQ/sherpa-onnx-nemo-parakeet-tdt-ctc-110m-en-int8`,
   `csndhanasekar/sherpa-onnx-indicconformer-ta-int8`,
   `meetsync/indic-conformer-onnx-sherpa`. Pin the commit and check sha256.
   Warn with the size, never download by itself, Settings page to remove.
2. The other forms as a `TalkForm`: hand-over, bill, enquiry, customer,
   product, supplier purchase, task (their sheets open today).
3. Changing a saved record.
4. Speaking uses the phone's own voice (`PhoneVoice`), only to whoever spoke;
   not tried on a phone.
