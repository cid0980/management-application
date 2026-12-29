---
name: label-editor-2026-12
description: Sticker label editor redesign (Dec 2026) — user picked A as a mini canvas; boards in docs/design/forest-lime/Label-editor-*.html
metadata:
  type: project
---

2026-12-09: Bluetooth label printer (PSF-20, classic SPP) works from the app after fixing the
Uint8List->byte[] write bug. It printed our TSPL as plain text (ESC/POS printer).

User asked: labels never open the Android print dialog; one shop-wide design made by the owner
with a Save button; every phone prints exactly the owner's preview. Plan: render the label as a
bitmap in-app (bundled font, printer dots) and send it as TSPL BITMAP or ESC/POS raster (setting).

Editor: user picked **A** (sticker on top, parts list below) **turned into a mini canvas**: drag
parts anywhere, corner-drag to resize, Left/Middle/Right movable, floating bar on the picked part,
+ Add (QR code, barcode, line, box, own words, IMEI, date, logo…), barcode/QR switch.
Board: docs/design/forest-lime/Label-editor-A-canvas.html (4 states). User OK'd it (eye icons -> switches).
**Built 2026-12-09 (uncommitted, installed on phone):** sticker_layout.dart (model, mm units), sticker_render.dart
(one painter, printer dots, Inter, codes snapped to whole dots), sticker_commands.dart (ESC/POS raster GS v 0 +
ESC J gap feed; TSPL BITMAP inverted), StickerEditorPage (settings/sticker_editor.dart), shop-wide save via
PrintLookStore.saveSticker (key print.sticker). Labels never use the print dialog (SystemPrintServer removed).
Printer page: language (default ESC/POS) + gap; staff get /label-printer in More.
Printer is a **PSF20, 58 mm print width** -> ESC/POS. Not done: shop logo, shop phone, QR "link to this phone".

Open question to user: let phones release the printer after each print so several phones can share it.
See [[show-options-first]].

**Printer facts learned 2026-12-09 (POSIFLOW PSF20):** it knows its sticker size (gap sensing) and shows
"Size Overflow / Print? Feed=Y" (then "Discarding data") when picture + fixed ESC J feed is longer than the
sticker. Centred 44-byte rows + GS FF printed right (photo-confirmed); ESC J 2 mm overflowed. print_bluetooth_thermal prepends '\n' to every write (extra feed) ->
app now writes via its own channel fm_shop/label_link in MainActivity.kt. GS FF (gap 0 = "printer finds it",
now the default) lines each sticker up; a fixed ESC J feed drifted.
**Root cause found by Bluetooth HCI snoop (2026-12-09):** printer replies "BT_NACK: Buffer Overflow" when data
comes too fast, then "Invalid Command" for the rest (garbage prints). Its own app (POS Printer,
com.phucynwa...) sends ESC @ + GS v 0 bands of 48 bytes x 24 rows, ~8.7 KB/s, nothing after. App now: 24-row
full-width bands, native writer sends 1024-byte chunks with 120 ms pauses.
GS FF gets "BT_NACK: Invalid Command" on the PSF20 (snoop-confirmed): gap 0 now sends nothing after the picture. Roll is 40 x 30 mm (user).

Maker's app (Shreyans Label Editor, user's notes at (on the Mac)
drives PSF-20 with: FS % 2 (1C 25 02, gap paper), ESC ) hDotsLE wLE(0.1mm) hLE(0.1mm) 1E, then per label
GS v 0 + ESC i (1B 69 next label). App sends these when printer name starts PSF20/SRS20 — TRIED 2026-12-10: FS % 2 + ESC ) printed SOLID BLACK stickers (one got Invalid Command). Reverted; do not send them.
ESC K (reverse feed) gets "Invalid Command" on PSF20; ESC J gap feed pushes prints onto next sticker.
Maker app default PSF-20 path (DirectBitmapPrintHelper/MediaPrintActivity): NO FS%/ESC ) unless a gap option is on;
picture printed 2 mm shorter than the sticker (30->28, 25->23, 50->48; effectivePrintHeightMm), then ESC i.
App now: ESC @ + 24-row GS v 0 bands, 16 rows short, + 1B 69 for PSF names (2026-12-10, awaiting print test).
PSF-20 never answers GET_LABEL_HEIGHT (removed). Testing 2026-12-10: no ESC @, 1A 0C FF (back to print pos) +
24-row bands + 1A 0C 00 (feed to tear) — maker SDK CAPrintCommon gap recipe. Native link now logs printer
replies to logcat tag fm_label ("printer: ..."), so no HCI snoop needed.
RESULT 2026-12-10: 1A 0C FF + 1A 0C 00 placed the print perfectly but each fed a whole blank sticker (2 blanks per print). Now testing picture only (no ESC @, nothing after).
RESULT 2026-12-12: 1A 0C FF alone -> print placed right but 1 blank sticker between labels. SHIPPED: back to the 9 Dec proven stream (ESC @ + 24-row bands, nothing after; 3 consecutive perfect stickers in photo) + 6 s settle between jobs. Untested on paper since user has no roll; only risk: start drifts if paper was fed out by hand (feed button).
ROOT CAUSE FOUND 2026-12-12: the maker app's connect showed printer answers GET_LABEL_HEIGHT with 'SRS20_HEIGHT:28' (INSTALLED LABEL SIZE 48 x 28 mm). Our 30 mm (240-row) picture overran each sticker. Fix: renderSticker(fitHeightMm) shrinks the design evenly to the printer's measured height (fallback sticker-2 mm for PSF names); native link asks GET_LABEL_HEIGHT on connect and waits up to 2.5 s. Stream = ESC @ + 24-row bands, 6 s settle. Not yet printed (user out of roll).
CHECK 2026-12-12 19:51: shop app got SRS20_HEIGHT:28 itself, sent 224-row picture (10834 bytes), no NACK/overflow. Paper result not yet seen.
2026-12-12 20:05 MAKER STREAM COPIED (capture of Shreyans app print): GET_LABEL_HEIGHT -> SRS20_HEIGHT:28; 1C 25 02 + 1B 29 C8 00 F4 01 FA 00 1E (printer NACKs it, harmless); ~0.45 s pause; ONE GS v 0 48 x 224; 1B 69. Shop app now sends identical structure (10792 bytes both, same head/tail/NACK/pause). kPsfHeader in sticker_commands.dart; _send splits header+pause; Kotlin write has settle flag.
SOLVED 2026-12-12 20:10: user photo — shop app prints perfectly (consecutive stickers, no blanks) with the copied maker stream. Added 48x28 preset (printer's measured size) and saved shop design as 48 x 28 for everyone (resized() scaled parts). Still uncommitted.
PAUSED 2026-12-12 by owner after commit 5d202bf (not pushed). Resume from conversation.md in the repo.
Pushed 5d202bf to origin/main 2026-12-12.

2026-12-15: owner asked for shop logo + shop phone on the sticker, and SEPARATE sticker designs for product /
second-hand / repair on the same settings page. Mock-up artifact (drawing on the owner's Claude account)
(file docs/design/forest-lime/Sticker-types-options.html): options A tabs / B list then editor / C swipe; logo
(from Settings > Printing logo, black and white) and shop phone boards; per-type Add sheets. Waiting for a pick.
Facts: shopPhone field exists in the model but is missing from the Add sheet and ShopPrintServer never fills it;
repairs print NO sticker today (needs owner's OK for a Print sticker button = behaviour change, own commit).
NIIMBOT B1 added 2026-12-15 (uncommitted): lib/domain/printing/niimbot.dart (packets per niimbluelib B1PrintTask: connect C1, density 21=3, label type 23=1, printStart7b 01, pageStart 03, setPageSize6b 13, rows 85/84, pageEnd E3, poll status A3 until pages done, printEnd F3), NiimbotLink.kt (classic SPP first — B1 pairs as BR/EDR SPP; BLE fallback timed out status 147), Dart _printNiimbot picks it by name "B1-…". Phone paired B1 ((address)), chosen in app. First test print: every packet answered, status page 1 at 100/100, printEnd OK. Paper result not yet seen. Design is 48x28; B1 roll is 50x30.
2026-12-15 BUILT (uncommitted): owner picked **B (list first)**. Settings > Sticker label design = StickerKindsPage
(sticker_kinds.dart, 3 cards with live preview); tap -> /admin/settings/sticker/<product|secondHand|repair> =
StickerEditorPage(use:). StickerUse enum + per-use fields (stickerFieldsFor), StickerKind.logo (shade -1/0/1,
invert), shop phone lead ('', 'Ph ', 'Call ') kept in item.text. Store keys: product = print.sticker (old key),
print.sticker.secondHand (falls back to product; product save freezes it), print.sticker.repair (standardRepair).
LabelPrintJob.use; ShopPrintServer.sticker(use), loadShopPhone/loadLogo (fetched only if shown, cached 5 min).
Job's own sticker now wins in withSticker (editor test print used to print the SAVED design: told owner).
2026-12-15 owner OKd: repair page More > "Print sticker" (key print-sticker) assigns/reprints a service label, prints StickerUse.repair with jobNumber=orderNumber (Job number part shows it; code holds label no.). Not on the new-repair form (owner asked only for the page).
2026-12-15 01:38: chip read works on B1 (RfidInfo 0x1A→0x1B: barcode (hidden), serial (hidden), 276 total/15 used, type 1). GetPaperInfo 0x59 → B1 answers 00 'not supported': B1 cannot report sticker size; app falls back to design as is (printed fine). Uncommitted: chip check + no-chip message + width fit.

**2026-12-15, shop feedback round (3 requests; built, NOT committed or pushed yet):**
- Border: only its line takes a tap, parts inside can be picked and dragged.
- All phone-page and repair-page details are sticker parts. Left out on purpose: shop costs and the seller's ID proof. Lock code, customer address and seller contact are offered with a "anyone can read this" note.
- Sharper print: small words get two-dot strokes, codes on whole dots at 28 mm. The 203 dpi head is the limit; PSF-20 byte stream unchanged. Not yet tried on the real PSF-20.
- Lines (shop, 15 Dec): line settings have "Add another line" (Across / Up and down); a new line never lands on an old one. Not committed yet.
- Repair sticker printed long problems on one tiny line (owner, 15 Dec): writing now wraps; text parts have "Rows of writing" 1-4 (row count is worked out from box height, no new saved field); long details start at 2. Parts already on a saved sticker stay 1 row until changed. Not committed yet.
2026-12-17 Seznik Josh LD0801 (BT name LD0801, addr (address), classic SPP + custom UUID e5b152ed-..., replies model DP27/DP27L_AT, app com.seznik.labelstudio 'Seznik Label Studio'). Protocol = framed '1F cmd len data cksum' (same family as PSF-20's 1F commands). App's 'Print a test label' asks paper type (Label/Receipt/Transparent/Black mark) then sends only ~1.3KB of 1F status/config frames, no raster seen (likely firmware self-test) — need a real design print from Label Studio to capture the picture command. Battery low (7.59V). No chip lock mentioned. Capture dir: scratchpad/snoop11 (may be cleared).
2026-12-17 Seznik Josh real print captured (RFCOMM, reassembled L2CAP incl. frames >127B): job = 1F status polls (80/84/77/70/9E) + settings 1F 20 08.., 1F 25 04.., 1F 43/44/42/45/27/26, then picture as compressed rows in 1F 2B/2C/2D/2E/3D/29 frames (custom entropy coding) separated by ESC J n (1B 4A) feeds, ends 1B 4A 14 then 1F 28 00. No GS v 0 seen. 60x12mm sample ~14KB. No docs found online. Test label printed OK on plain roll (no chip lock). Next: try plain ESC/POS GS v 0 once, or ask Seznik for protocol (support@seznik.in), or reverse compression.

2026-12-17 Josh corrections: GS v 0 WORKS on the Josh (shop app test printed whole, but sticker stopped half out). 1F frame check byte = (0x11E - sum of other bytes) & 0xFF. End of job = 1F 28 00 D7 (the ESC J before it is only blank rows of the picture). 1F 26 01 h = height in dots set by the app (120 = 15 mm, 96 = 12 mm); 1F 70 reply bytes 17-18 echo that height, so it is probably NOT a measurement (only one change seen). App code: isSeznikPrinter / kSeznikEnd in sticker_commands.dart, uncommitted, end-of-job not yet proven on paper. Capture decoders: the RFCOMM credit byte is not counted in the length.

2026-12-17 (Opus check): Josh settings decoded: 1F 43 = darkness (most 15), 1F 44 = speed (1-5), 1F 42 02 = gap labels, 1F 27 = head width in bytes, 1F 26 = height in dots. Seznik test label used 14/1, its everyday print 10/3. The shop app now sends 14/1 + size + end of job (seznikStart/seznikEnd, uncommitted, not yet proven on paper).
Phone install: the phone's app is now the GitHub build (205, signed with the shop's release key). A local build CANNOT install over it (debug key, version 1) and uninstalling would wipe its data: get test builds onto the phone through GitHub Actions.

2026-12-17 Josh PROVEN on paper (build 213, photo): darkness 14 / speed 1 print dark and clear, whole sticker comes out by itself. Left to do: print sits ~1-1.5 mm too far left on the 50 x 30 roll (also on the 40 x 30 repair design, so it is placement, plus a 50 mm design loses 1 mm each side on the 48 mm head). escposSticker has leftDots (whole bytes = 1 mm), unused.
Product and second-hand designs: since 1211ed2 (long words wrap) the tall name box wraps onto 2 lines and prints OVER the shop name and number. Owner to decide the fix.

2026-12-17 JOSH SETTLED: it is a Dothantech DP27; Seznik's app drives it with the maker's LPAPI library. The printer reports NO label height (0 until told, then repeats it); only head width 384 dots and a fixed 57 mm paper width. No measure/learn command exists for it in LPAPI.
Numbers (1F 26 height, 1F 27 width, 1F 45 gap in 0.01 mm) are 1 byte below 192, else C0|hi, lo. 30 mm = 1F 26 02 C0 F0 27 (seen in a real Seznik 50 x 30 print). Build 213/217 sent a lone F0: wrong. Seznik's app prints centred + 16 dots (2 mm) right. Fix: seznikNumber, kSeznikGap, kSeznikLeftDots; pushed 17 Dec in c65b370 (build 220); not yet proven on paper.
