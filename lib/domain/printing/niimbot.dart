import 'dart:typed_data';

/// NIIMBOT B1 LABEL PRINTER
///
/// NIIMBOT printers do not speak ESC/POS or TSPL: they take small packets
/// over Bluetooth Low Energy, most of them answered by the printer. The
/// packets and the order the B1 wants them in follow NiimBlue's niimbluelib
/// (MIT licence, github.com/MultiMote/niimbluelib, B1PrintTask).
///
/// Packet: 55 55, command, data length, data, checksum (command ^ length ^
/// every data byte), AA AA.

/// The B1's print head: 384 dots (48 mm at 203 dpi).
const int kNiimbotHeadDots = 384;

/// The B1's own default darkness (1 to 5).
const int kNiimbotDensity = 3;

/// Label type 1: stickers with gaps between them (the B1's own rolls).
const int kNiimbotGapLabels = 1;

/// Whether [name] is a NIIMBOT B1 (it shows over Bluetooth as "B1-…").
bool isNiimbotPrinter(String name) =>
    RegExp(r'^B1([-_ ]|$)', caseSensitive: false).hasMatch(name.trim());

/// Commands sent to the printer.
abstract final class NiimbotCmd {
  static const connect = 0xC1;
  static const paperInfo = 0x59;
  static const rfidInfo = 0x1A;
  static const setDensity = 0x21;
  static const setLabelType = 0x23;
  static const printStart = 0x01;
  static const pageStart = 0x03;
  static const setPageSize = 0x13;
  static const bitmapRow = 0x85;
  static const emptyRow = 0x84;
  static const pageEnd = 0xE3;
  static const printStatus = 0xA3;
  static const printEnd = 0xF3;
}

/// The printer's answer to each command (its id + 1 for most).
abstract final class NiimbotReply {
  static const connect = 0xC2;
  static const paperInfo = 0x69;
  static const rfidInfo = 0x1B;
  static const setDensity = 0x31;
  static const setLabelType = 0x33;
  static const printStart = 0x02;
  static const pageStart = 0x04;
  static const setPageSize = 0x14;
  static const pageEnd = 0xE4;
  static const printStatus = 0xB3;
  static const printEnd = 0xF4;

  /// "Not supported" and "print error": a refusal, whatever was asked.
  static const notSupported = 0x00;
  static const printError = 0xDB;
}

/// One packet, and the answer to wait for (null: the printer says nothing).
class NiimbotStep {
  const NiimbotStep(this.bytes, this.reply);

  final Uint8List bytes;
  final int? reply;
}

int _hi(int n) => (n >> 8) & 0xFF;
int _lo(int n) => n & 0xFF;

/// One packet as bytes.
Uint8List niimbotPacket(int cmd, List<int> data) {
  if (data.length > 0xFF) {
    throw ArgumentError('NIIMBOT packet data too long (${data.length})');
  }
  var sum = cmd ^ data.length;
  for (final b in data) {
    sum ^= b;
  }
  return Uint8List.fromList([
    // The connect packet starts with an extra 3 (niimbluelib, toBytes).
    if (cmd == NiimbotCmd.connect) 0x03,
    0x55, 0x55, cmd, data.length, ...data, sum & 0xFF, 0xAA, 0xAA, //
  ]);
}

NiimbotStep _ask(int cmd, List<int> data, int reply) =>
    NiimbotStep(niimbotPacket(cmd, data), reply);

/// Hello: the printer answers with how it is connected.
NiimbotStep niimbotConnect() =>
    _ask(NiimbotCmd.connect, [1], NiimbotReply.connect);

/// Asks for the loaded roll's sticker size (the B1 reads it off the roll's
/// chip).
NiimbotStep niimbotPaperInfo() =>
    _ask(NiimbotCmd.paperInfo, [1], NiimbotReply.paperInfo);

/// Asks whether the roll has NIIMBOT's chip (the B1 prints on no other).
NiimbotStep niimbotRfidInfo() =>
    _ask(NiimbotCmd.rfidInfo, [1], NiimbotReply.rfidInfo);

/// The roll's chip, from a [niimbotRfidInfo] answer: one byte means none.
bool niimbotHasChip(List<int> data) => data.length > 1;

/// A roll's sticker, as the B1 reports it.
class NiimbotRoll {
  const NiimbotRoll(this.widthMm, this.heightMm, this.gapMm);

  final double widthMm;
  final double heightMm;
  final double gapMm;

  @override
  String toString() => '$widthMm x $heightMm mm (gap $gapMm)';
}

/// The sticker size from a [niimbotPaperInfo] answer (niimbluelib
/// parsePaperInfoResponse: only the 18-byte answer holds sizes), or null.
NiimbotRoll? niimbotRoll(List<int> d) {
  if (d.length != 18) return null;
  int u16(int at) => (d[at] << 8) | d[at + 1];
  // gap px, total px, type, gap/10, total/10, width px, width/10, ...
  final gap = u16(5) / 10;
  final height = u16(7) / 10;
  final width = u16(11) / 10;
  if (width < 5 || height < 5) return null;
  return NiimbotRoll(width, height, gap);
}

/// Asks how far the job is: the answer's first two bytes are the pages done.
NiimbotStep niimbotStatus() =>
    _ask(NiimbotCmd.printStatus, [1], NiimbotReply.printStatus);

/// Ends the job (the printer moves the paper on to tear).
NiimbotStep niimbotEnd() =>
    _ask(NiimbotCmd.printEnd, [1], NiimbotReply.printEnd);

/// Pages printed so far, from a status answer's data.
int niimbotPagesDone(List<int> data) =>
    data.length < 2 ? 0 : (data[0] << 8) | data[1];

/// Black dots in each third of a row, as the B1 wants them with the row
/// (niimbluelib countPixelsForBitmapPacket, "auto").
List<int> _counts(List<int> row) {
  const chunk = kNiimbotHeadDots ~/ 8 ~/ 3; // 16 bytes
  final parts = [0, 0, 0];
  var total = 0;
  final split = row.length <= chunk * 3;
  for (var i = 0; i < row.length; i++) {
    var v = row[i];
    var n = 0;
    while (v != 0) {
      n += v & 1;
      v >>= 1;
    }
    total += n;
    if (split) parts[i ~/ chunk] += n;
  }
  return split ? parts : [0, _lo(total), _hi(total)];
}

/// One sticker for a NIIMBOT B1, as the packets for one job (after
/// [niimbotConnect]): the job's settings, the page (picture rows), and the
/// end of the page. After
/// these, ask [niimbotStatus] until [copies] pages are done, then send
/// [niimbotEnd].
///
/// [bits]: 1 = black, 8 dots a byte, most significant bit first,
/// [widthBytes] a row, [heightDots] rows. A picture wider than the head is
/// cut to the head, keeping its middle.
List<NiimbotStep> niimbotSticker({
  required Uint8List bits,
  required int widthBytes,
  required int heightDots,
  int copies = 1,
  int density = kNiimbotDensity,
  int labelType = kNiimbotGapLabels,
}) {
  final n = copies < 1 ? 1 : copies;
  const head = kNiimbotHeadDots ~/ 8;
  final take = widthBytes > head ? head : widthBytes;
  final from = (widthBytes - take) ~/ 2;
  final cols = take * 8;

  final rows = <NiimbotStep>[];
  List<int>? last;
  var lastAt = 0;
  var repeat = 0;
  void flush() {
    if (repeat == 0) return;
    final row = last!;
    final blank = row.every((b) => b == 0);
    rows.add(
      NiimbotStep(
        blank
            ? niimbotPacket(NiimbotCmd.emptyRow, [
                _hi(lastAt),
                _lo(lastAt),
                repeat,
              ])
            : niimbotPacket(NiimbotCmd.bitmapRow, [
                _hi(lastAt),
                _lo(lastAt),
                ..._counts(row),
                repeat,
                ...row,
              ]),
        null,
      ),
    );
  }

  for (var y = 0; y < heightDots; y++) {
    final at = y * widthBytes + from;
    final row = bits.sublist(at, at + take);
    final same = last != null && repeat < 255 && _equal(last, row);
    if (same) {
      repeat++;
    } else {
      flush();
      last = row;
      lastAt = y;
      repeat = 1;
    }
  }
  flush();

  return [
    _ask(NiimbotCmd.setDensity, [density], NiimbotReply.setDensity),
    _ask(NiimbotCmd.setLabelType, [labelType], NiimbotReply.setLabelType),
    // printStart7b: total pages, four zeros, one colour.
    _ask(NiimbotCmd.printStart, [
      _hi(n), _lo(n), 0, 0, 0, 0, 0, //
    ], NiimbotReply.printStart),
    _ask(NiimbotCmd.pageStart, [1], NiimbotReply.pageStart),
    // setPageSize6b: rows, columns, copies (the B1 prints a blank first
    // page or many copies with the shorter form).
    _ask(NiimbotCmd.setPageSize, [
      _hi(heightDots), _lo(heightDots), _hi(cols), _lo(cols), _hi(n), _lo(n), //
    ], NiimbotReply.setPageSize),
    ...rows,
    _ask(NiimbotCmd.pageEnd, [1], NiimbotReply.pageEnd),
  ];
}

bool _equal(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
