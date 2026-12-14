import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/data/printing/bluetooth_label_printer.dart';
import 'package:fm_shop/data/printing/label_printer_prefs.dart';
import 'package:fm_shop/domain/printing/niimbot.dart';

/// A B1 that answers every question, and remembers what it was sent.
class FakeNiimbot implements NiimbotLink {
  bool connected = false;
  int pagesDone = 0;
  int refuseCmd = -1;
  bool chip = true;

  /// The 18-byte paper answer: 50 x 30 mm, gap 3 mm.
  List<int> paper = [
    0, 24, 0, 240, 1, 0, 30, 1, 44, 1, 144, 1, 244, 0, 0, 0, 0, 0, //
  ];
  final List<int> sent = [];

  @override
  Future<bool> get isConnected async => connected;
  @override
  Future<bool> connect(String address) async => connected = true;
  @override
  Future<void> disconnect() async => connected = false;

  @override
  Future<Uint8List?> send(
    NiimbotStep step, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final b = step.bytes;
    final cmd = b[0] == 0x03 ? b[3] : b[2];
    sent.add(cmd);
    if (cmd == refuseCmd) return null;
    if (cmd == NiimbotCmd.rfidInfo) {
      return Uint8List.fromList(chip ? List.filled(30, 1) : [0]);
    }
    if (cmd == NiimbotCmd.paperInfo) return Uint8List.fromList(paper);
    if (cmd == NiimbotCmd.printStatus) {
      pagesDone++;
      return Uint8List.fromList([0, pagesDone, 100, 100]);
    }
    return Uint8List(step.reply == null ? 0 : 1);
  }
}

/// Bluetooth on and allowed; the ESC/POS link itself is never used.
class _Radio implements BluetoothLink {
  @override
  Future<bool> get isOn async => true;
  @override
  Future<bool> get hasPermission async => true;
  @override
  dynamic noSuchMethod(Invocation i) => throw StateError('ESC/POS link used');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('B1 names', () {
    expect(isNiimbotPrinter('B1-H123456789'), isTrue);
    expect(isNiimbotPrinter('b1_abc'), isTrue);
    expect(isNiimbotPrinter('B1'), isTrue);
    expect(isNiimbotPrinter('B18-123'), isFalse);
    expect(isNiimbotPrinter('PSF-20-951c35'), isFalse);
  });

  test('packets: head, length, xor checksum, tail; connect gets its 3', () {
    expect(niimbotPacket(NiimbotCmd.setDensity, [3]), [
      0x55, 0x55, 0x21, 0x01, 0x03, 0x21 ^ 0x01 ^ 0x03, 0xAA, 0xAA, //
    ]);
    expect(niimbotConnect().bytes, [
      0x03, 0x55, 0x55, 0xC1, 0x01, 0x01, 0xC1, 0xAA, 0xAA, //
    ]);
    expect(niimbotConnect().reply, NiimbotReply.connect);
    expect(niimbotPagesDone([0x00, 0x02, 0, 0]), 2);
  });

  test('a sticker: settings, page size, rows packed, page end', () {
    // 48 bytes wide (the head), 4 rows: 2 the same, 1 blank, 1 different.
    final bits = Uint8List(48 * 4);
    bits.fillRange(0, 48, 0xFF);
    bits.fillRange(48, 96, 0xFF);
    bits[3 * 48] = 0x80;
    final steps = niimbotSticker(
      bits: bits,
      widthBytes: 48,
      heightDots: 4,
      copies: 2,
    );
    final cmds = [for (final s in steps) s.bytes[s.bytes[0] == 3 ? 3 : 2]];
    expect(cmds, [
      NiimbotCmd.setDensity,
      NiimbotCmd.setLabelType,
      NiimbotCmd.printStart,
      NiimbotCmd.pageStart,
      NiimbotCmd.setPageSize,
      NiimbotCmd.bitmapRow, // rows 0-1
      NiimbotCmd.emptyRow, // row 2
      NiimbotCmd.bitmapRow, // row 3
      NiimbotCmd.pageEnd,
    ]);
    // printStart: 2 pages, four zeros, one colour.
    expect(steps[2].bytes.sublist(4, 11), [0, 2, 0, 0, 0, 0, 0]);
    // Page size: 4 rows, 384 columns, 2 copies.
    expect(steps[4].bytes.sublist(4, 10), [0, 4, 1, 128, 0, 2]);
    // Rows 0-1: row 0, 128 black dots in each third, repeated twice.
    expect(steps[5].bytes.sublist(4, 10), [0, 0, 128, 128, 128, 2]);
    expect(steps[5].bytes.length, 4 + 6 + 48 + 3);
    expect(steps[5].reply, isNull);
    // Row 2 blank: position 2, once.
    expect(steps[6].bytes.sublist(4, 7), [0, 2, 1]);
    // Row 3: one dot in the first third.
    expect(steps[7].bytes.sublist(4, 10), [0, 3, 1, 0, 0, 1]);
  });

  test('a picture wider than the head keeps its middle 48 mm', () {
    final bits = Uint8List(50);
    bits[0] = 0xFF; // cut away
    bits[1] = 0x01; // first byte kept
    final steps = niimbotSticker(bits: bits, widthBytes: 50, heightDots: 1);
    expect(steps[4].bytes.sublist(6, 8), [1, 128]); // 384 columns
    expect(steps[5].bytes[10], 0x01);
  });

  test('the roll size, from the 18-byte paper answer only', () {
    final roll = niimbotRoll([
      0, 24, 0, 240, 1, 0, 30, 1, 44, 1, 144, 1, 244, 0, 0, 0, 0, 0, //
    ])!;
    expect(roll.widthMm, 50);
    expect(roll.heightMm, 30);
    expect(roll.gapMm, 3);
    expect(niimbotRoll([0, 0, 0, 0]), isNull);
    expect(niimbotHasChip([0]), isFalse);
    expect(niimbotHasChip(List.filled(30, 1)), isTrue);
  });

  group('printing to a B1', () {
    NiimbotRoll? given;
    Future<(BluetoothLabelPrinter, FakeNiimbot)> make() async {
      final prefs = LabelPrinterPrefs();
      await prefs.setPrinter(address: 'B1:AD', name: 'B1-H1234');
      final b1 = FakeNiimbot();
      return (
        BluetoothLabelPrinter(
          prefs: prefs,
          link: _Radio(),
          niimbot: b1,
          niimbotPoll: Duration.zero,
          niimbotEncode: (job, roll) async {
            given = roll;
            return niimbotSticker(
              bits: Uint8List(48),
              widthBytes: 48,
              heightDots: 1,
              copies: job.copies,
            );
          },
        ),
        b1,
      );
    }

    test('sends the job, waits until both copies are out, then ends', () async {
      final (printer, b1) = await make();
      final r = await printer.printLabel(
        const LabelPrintJob(number: 1, title: 'A54', copies: 2),
      );
      expect(r.sent, isTrue);
      expect(b1.sent.take(3), [
        NiimbotCmd.connect,
        NiimbotCmd.rfidInfo,
        NiimbotCmd.paperInfo,
      ]);
      expect(given?.widthMm, 50);
      expect(given?.heightMm, 30);
      expect(b1.sent.where((c) => c == NiimbotCmd.printStatus).length, 2);
      expect(b1.sent.last, NiimbotCmd.printEnd);
    });

    test('a roll with no chip is said before anything prints', () async {
      final (printer, b1) = await make();
      b1.chip = false;
      final r = await printer.printLabel(
        const LabelPrintJob(number: 1, title: 'A54'),
      );
      expect(r.error, BluetoothPrintError.niimbotNoChip);
      expect(b1.sent, [NiimbotCmd.connect, NiimbotCmd.rfidInfo]);
    });

    test(
      'a printer that does not say the size prints the design as is',
      () async {
        final (printer, b1) = await make();
        b1.paper = [0, 0, 0, 0];
        final r = await printer.printLabel(
          const LabelPrintJob(number: 1, title: 'A54'),
        );
        expect(r.sent, isTrue);
        expect(given, isNull);
      },
    );

    test('a refusal ends the job and says so', () async {
      final (printer, b1) = await make();
      b1.refuseCmd = NiimbotCmd.setPageSize;
      final r = await printer.printLabel(
        const LabelPrintJob(number: 1, title: 'A54'),
      );
      expect(r.error, BluetoothPrintError.write);
      expect(b1.sent.last, NiimbotCmd.printEnd);
      expect(b1.connected, isFalse);
    });
  });
}
