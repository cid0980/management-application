# How the app looks

One page to read before you build or change a screen. Written 29 December 2026
from the code on `main`. The code is the real design: if this page and the code
disagree, the code is right, and this page needs a fix. The owner's own words
are in `docs/CONDITIONS.md`, parts 4 and 5; they win over everything here.

## The look in one line

**Green and white:** a white page, one bright green with white words on it,
black words everywhere else, and one black box for the page's big number.

## Before you start

1. New screens look like the old ones. Use the shared pieces below; do not
   draw your own card, chip or button.
2. A new button or screen is drawn as a before and after and shown to the
   owner first. Small corrections the owner describes are just done.
3. Changing the look never changes how a page works. Never hide, remove or
   rename a button, a field or a word that is there now.
4. Every new word goes in English, Tamil and Hindi.
5. It must fit a phone 360 wide, and work with one thumb.

## Colours (`lib/ui/theme/green_white.dart`)

Use the names, never a colour number in a page.

| Name | Colour | For |
|---|---|---|
| `green` | `#3CC418` | main buttons, the + button (and what is picked, on pages not yet calm: see below) |
| `greenInk` | `#1F7A12` | green words on white (the bright one is too pale to read) |
| `soft` | `#E9F9E4` | pale green behind an icon or a pill |
| `page`, `surface` | `#FFFFFF` | the page and its cards |
| `surfaceMuted` | `#F2F3F2` | a quiet grey ground |
| `line` | `#E6E8E6` | the thin line round a card or a box |
| `ink` | `#111111` | words |
| `inkMuted` | `#5F6461` | small, quiet words |
| `night` | `#111111` | the black box; `nightGreen` `#6FE34F` for green on it |
| `waitInk` | `#B45309` | due today, waiting |
| `lossInk` | `#B91C1C` | late, a loss, an error |
| `mark` | `#FFE45C` | behind the letters that match a search |

Inside a shared piece ask `context.look` (`form_look.dart`), so it takes the
right colours. `forest.dart` is the older dark green and lime look. Some shared
code still uses it; do not use it on anything new.

**Less green (owner, 29 December).** What is picked, and the box being typed
in, is black (`ink`). Green is for the main button, the profit and small
ticks. A form gets this with `GreenWhiteForm(calm: true)`; shared pieces ask
`context.look`, and `context.look.calm` where the calm look is drawn
differently. Buy phone, Repair and Sales have it; the other forms follow.

## Letters

Inter everywhere, set once in `app_theme.dart`. Never set another font.

| Use | Size |
|---|---|
| Page name | 19 |
| A name on a card or row, a card's title | 14, semi-bold (`kRowName`) |
| An amount on a card or row | 13, bold (`kRowPrice`) |
| Lines under a name | 12 (`kRowSmall`) |
| Filter and other buttons | 13, filters 34 high |
| Small words | 11, never under 10.5 |
| Big figures | 25, or 19 where there are two |

The Repairs page is the measure (owner, 30 and 31 Dec 2026).

## Shapes and space

- Cards: corners 16, a thin line, no shadow. Black box: corners 18.
- Typing boxes: corners 14, white, with the name above the box.
- Buttons: round ends. A sheet from the bottom: top corners 24.
- Between two buttons 8, after a group of buttons 16, between a box and its
  own small button 6 (`ButtonGap`).
- No box inside a box when it is not needed.

## Use these pieces

| Need | Use | File in `lib/ui/widgets/` |
|---|---|---|
| Top of Mobiles, Repairs, Sales | `TabHeader`, `ChipsWithHelp` | `tab_header.dart` |
| The page's number in a black box | `TotalBox` | `total_box.dart` |
| A white card with a line | `LinedCard` | `total_box.dart` |
| Green icon on pale green | `SoftIcon` | `total_box.dart` |
| Main or second button, full width | `WideButton` | `page_buttons.dart` |
| A box's own small button | `BoxAction` in `UnderBox` | `page_buttons.dart` |
| Foot of a details page | `StepBar`: one main button and More | `more_sheet.dart` |
| Top of a details page | `DetailHero`, `FoldRow` | `detail_layout.dart` |
| A form from the bottom | `InputSheet`, `PickSheet` | `input_sheet.dart` |
| Extra boxes of a form | a small form on top: `showInputSheet(askBeforeClose: true)` with `SmallForm`, and `SmallFormLine` for the line left on the page (`SplitForm`, `LockCodeForm`, `AddressForm` are ready) | `small_form.dart` |
| New customer | `NewCustomerForm` | `customer_picker.dart` |
| New or changed supplier, outside person | `addContactPerson` from a form, `addOrEditSupplier` / `addOrEditOutsidePerson` on their pages | `contact_person_form.dart` |
| Which supplier | `SupplierForm` | `supplier_form.dart` |
| Profit as a ring | `ProfitRing`, `RingLegendRow` | `profit_ring.dart` |
| A form in steps | `FormSheetHeader`, `FormStepBar`, `FormFooter` | `form_steps.dart` |
| Help | `HelpButton` | `field_help.dart` |
| A line that does not stop a save | `PlainNotes` | `plain_notes.dart` |
| How it was paid | `PayTiles`: square tiles, a picture and a word each; `PayRow` adds Split and the card's charge | `pay_tiles.dart`, `pay_row.dart` |
| The picked customer or seller | `PersonCard` with `PersonAction` marks | `person_card.dart` |
| Heading of a part of a form | `StepTitle`: a picture on a grey tile and the question | `step_title.dart` |
| A day or a time | `pickDateSheet`, `pickTimeSheet` | `date_sheet.dart` |
| A row that slides | `SwipeCard`, `SwipeToContact` | `contact_buttons.dart` |
| Scan | `ScanCamera` (full screen) | `scan_camera.dart` |
| Photos | `pickPhotoSource`, `pickGalleryPhotos` | `photo_source.dart` |

## How things behave

- **Bottom bar:** Home, Mobiles, Repairs, Sales, More. No colour behind the
  tab when it is tapped: the icon presses in and springs back.
- **Pages under More:** search on top, the number in a black box, then white
  cards. One short line under the page's name and one question mark.
- **Swipe:** right calls, left opens WhatsApp. On Sales, right prints and left
  sends. The card springs back. A small grey bar shows that a card can slide.
  Only the person's part slides, not a whole card of bills.
- **Tap:** a soft green wave in round corners (`GreenWave`, in the theme).
- **Help:** long words go behind the icon, never as a paragraph on the page.
  The bubble is only black and white.
- **Buttons:** the main one is full width at the end. Words are a short verb.
- **Icons:** Solar icons (`solar_icons`), always with words. No emoji. Some
  names in that package draw the wrong picture, so look at a new one first.
- **Lists:** newest on top.
- **Money:** nothing is picked or typed for the person. In is green, out is
  black. Boxes start empty with an "All" button.
- **Forms:** steps with a bar on top. The next step waits until this one is
  filled. Closing keeps what was typed as a draft.
- **Signing:** white paper, black pen; Cancel, undo and Done on top, nothing
  at the bottom.
- **Reports:** charts first, and every chart keeps its amounts in words.

## Drawings

`docs/design/README.md` lists every drawing, newest first, and says which are
old.
