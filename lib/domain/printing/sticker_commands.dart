/// THE STICKER PICTURE IN THE PRINTER'S OWN LANGUAGE
///
/// Two languages cover the Bluetooth printers shops buy:
///
/// - **ESC/POS** (most small portable printers, the PSF20 included): the
///   picture as a raster image, then a feed to the next sticker.
/// - **TSPL** (label printers that say so on the box): the sticker size, the
///   picture as a BITMAP, PRINT.
///
/// The picture is the same in both, so the sticker looks the same on either.
library;

import 'dart:convert';
import 'dart:typed_data';

/// Which language this phone's printer speaks.
enum PrinterLanguage {
  escpos,
  tspl;

  static PrinterLanguage fromName(String? name) =>
      name == tspl.name ? tspl : escpos;
}

/// Whether a printer is the PSF20 / SRS20 label family, by its Bluetooth
/// name (the maker's app checks the name the same way).
bool isPsfLabelPrinter(String name) {
  final n = name.toUpperCase().replaceAll('-', '');
  return n.startsWith('PSF20') || n.startsWith('SRS20');
}

/// Whether a printer is a Seznik Josh (LD0801-...), by its Bluetooth name.
bool isSeznikPrinter(String name) => name.toUpperCase().startsWith('LD0801');

/// One Seznik message: `1F`, command, length, data, check byte (0x11E less
/// the sum of the others; Bluetooth capture, 17 Dec).
List<int> seznikMessage(int cmd, [List<int> data = const []]) {
  final m = [0x1F, cmd, data.length, ...data];
  return [...m, (0x11E - m.fold<int>(0, (a, b) => a + b)) & 0xFF];
}

/// Darkness (the Josh says its most is 15) and speed (1 slowest, 5 fastest)
/// of the test label in Seznik's own app. Slow and dark prints sharpest; its
/// everyday prints are 10 and 3.
const int kSeznikDarkness = 14;
const int kSeznikSpeed = 1;

/// A length as the Josh's maker packs it (Dothantech LPAPI): one byte below
/// 192, else two with the top bits set. 240 is C0 F0; a lone F0 is half a
/// number.
List<int> seznikNumber(int n) => n < 192 ? [n] : [0xC0 | (n >> 8), n & 0xFF];

/// The gap between stickers Seznik's app sends, in 0.01 mm: 3 mm.
const int kSeznikGap = 300;

/// How far right of the middle, and how far up, Seznik's app prints, in dots:
/// 2 mm and 1 mm. Both are constants in its code, and its recorded 50 x 30 mm
/// print measures the same against its design. Without them ours came out too
/// far left and low (17 Dec).
const int kSeznikLeftDots = 16;
const int kSeznikUpDots = 8;

/// The Seznik Josh prints 50 mm across (owner, 28 Dec 2026), and is told the
/// row width (see [seznikStart]). Its rows are 50 bytes, or the picture's
/// width when that is wider; a narrower picture sits in their middle. The
/// 2 mm move right ([kSeznikLeftDots]) is no longer made: on 48-byte rows it
/// cut 3 mm off a 50 mm sticker's right side.
const int kSeznikHeadBytes = 50;

/// The start of a Seznik job: darkness, speed, gap labels, the gap, the
/// head's width in bytes and the picture's height in dots. The printer does
/// not measure its stickers; it only goes by what it is told here.
List<int> seznikStart(int heightDots, {int headBytes = kHeadBytes}) => [
  ...seznikMessage(0x43, [kSeznikDarkness]),
  ...seznikMessage(0x44, [kSeznikSpeed]),
  ...seznikMessage(0x42, [2]),
  ...seznikMessage(0x45, seznikNumber(kSeznikGap)),
  ...seznikMessage(0x27, seznikNumber(headBytes)),
  ...seznikMessage(0x26, seznikNumber(heightDots)),
];

/// The end of a Seznik job. Without it the sticker stopped half out.
List<int> seznikEnd() => seznikMessage(0x28);

/// Print head width of a 58 mm printer: 48 mm, 384 dots, 48 bytes a row.
const int kHeadBytes = 48;

/// The start of every PSF-20 job in its maker's app (Bluetooth capture, 12
/// Dec): FS % 2 (gap labels) and ESC ) for 50 x 25 mm (the maker's app
/// always sends 50 x 25; the printer answers "Invalid Command" to it and
/// goes by its own measured sticker). The maker's app then waits ~0.4 s.
const List<int> kPsfHeader = [
  0x1C, 0x25, 0x02, //
  0x1B, 0x29, 0xC8, 0x00, 0xF4, 0x01, 0xFA, 0x00, 0x1E,
];

/// Rows in one GS v 0 band (what the PSF20's own app sends).
const int kBandRows = 24;

/// [bits]: rows top to bottom, [widthBytes] a row, most significant bit
/// leftmost, 1 = black.
///
/// The roll sits in the middle of the printer, so the picture is centred on
/// the head ([headBytes] wide); a sticker wider than the head keeps its
/// middle. [leftDots] moves it further right (negative: left), whole bytes.
/// [upDots] moves it up: that many top rows go, and blank ones end it.
/// (The PSF20 counts a fixed feed after the picture as part of the sticker
/// and says "Size Overflow": send nothing after the picture, feedDots 0.)
/// [psf]: the PSF20 / SRS20 family (see [isPsfLabelPrinter]), driven as its
/// maker's SDK does for gap labels, less its "feed to tear": no ESC @, then
/// 1A 0C FF (back to print position) and the picture. (Tried on the PSF-20:
/// the picture alone printed ~1 cm low; ESC i unclear; the
/// maker's paper commands FS % / ESC ) printed solid black stickers here.)

List<int> escposSticker({
  required Uint8List bits,
  required int widthBytes,
  required int heightDots,
  int copies = 1,
  int feedDots = 0,
  int leftDots = 0,
  int upDots = 0,
  int headBytes = kHeadBytes,
  bool psf = false,
  bool seznik = false,
}) {
  final out = BytesBuilder();
  // Where the sticker's first byte column lands on the head (may be < 0).
  // A picture that fits the head is moved by [leftDots] only as far as the
  // room beside it allows, so its edge is never pushed off the head (owner,
  // 28 Dec 2026: the Seznik's 2 mm cut a 50 mm sticker's right side).
  final middle = (headBytes - widthBytes) ~/ 2;
  final at = widthBytes <= headBytes
      ? (middle + leftDots ~/ 8).clamp(0, headBytes - widthBytes)
      : middle;
  // Columns of the picture that fall on the head, and the blank around them.
  final from = at < 0 ? -at : 0;
  final pad = at > 0 ? at : 0;
  final take = (widthBytes - from).clamp(0, headBytes - pad);
  // Every row is the full head width, as the PSF20's own apps send it.
  final rest = headBytes - pad - take;
  final wb = headBytes;
  // The PSF-20 gets its maker's job header (see [kPsfHeader]); the caller
  // pauses after it, as the maker's app does.
  if (psf) out.add(kPsfHeader);
  for (var c = 0; c < (copies < 1 ? 1 : copies); c++) {
    if (!psf) out.add([0x1B, 0x40]); // ESC @: start clean
    if (seznik) out.add(seznikStart(heightDots, headBytes: headBytes));
    // GS v 0: the PSF-20 gets the whole picture in one block, as its maker's
    // app sends it; others in bands of [kBandRows] rows (an ESC/POS printer
    // with a small memory answered "Buffer Overflow" to big ones).
    final band = psf ? heightDots : kBandRows;
    for (var y0 = 0; y0 < heightDots; y0 += band) {
      final rows = (heightDots - y0).clamp(0, band);
      out.add([
        0x1D,
        0x76,
        0x30,
        0x00,
        wb & 0xFF,
        wb >> 8,
        rows & 0xFF,
        rows >> 8,
      ]);
      for (var y = y0 + upDots; y < y0 + upDots + rows; y++) {
        if (y >= heightDots) {
          out.add(Uint8List(wb));
          continue;
        }
        if (pad > 0) out.add(Uint8List(pad));
        final row = y * widthBytes + from;
        out.add(bits.sublist(row, row + take));
        if (rest > 0) out.add(Uint8List(rest));
      }
    }
    // To the next sticker: a plain feed of [feedDots] if asked for.
    if (feedDots > 0) {
      var left = feedDots;
      while (left > 0) {
        final n = left.clamp(0, 255);
        out.add([0x1B, 0x4A, n]); // ESC J n: feed n dots
        left -= n;
      }
    }
    // PSF-20: ESC i after every sticker, its maker's "go to next label".
    if (psf) out.add([0x1B, 0x69]);
    // Seznik Josh: its app's end of job.
    if (seznik) out.add(seznikEnd());
  }
  return out.toBytes();
}

/// [bits] as above; TSPL's BITMAP wants 0 = black, so it is inverted here.
List<int> tsplSticker({
  required Uint8List bits,
  required int widthBytes,
  required int heightDots,
  required double widthMm,
  required double heightMm,
  int darkness = 8,
  int copies = 1,
  double gapMm = 2,
}) {
  String mm(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
  final head = [
    'SIZE ${mm(widthMm)} mm,${mm(heightMm)} mm',
    'GAP ${mm(gapMm)} mm,0 mm',
    'DENSITY $darkness',
    'SPEED 4',
    'DIRECTION 1',
    'REFERENCE 0,0',
    'CLS',
    'BITMAP 0,0,$widthBytes,$heightDots,0,',
  ].join('\r\n');
  final out = BytesBuilder()..add(ascii.encode(head));
  out.add([for (final b in bits) (~b) & 0xFF]);
  out.add(ascii.encode('\r\nPRINT 1,${copies < 1 ? 1 : copies}\r\n'));
  return out.toBytes();
}
