import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/print_server.dart';
import 'package:fm_shop/data/printing/bluetooth_label_printer.dart';
import 'package:fm_shop/data/printing/label_printer_prefs.dart';
import 'package:fm_shop/data/printing/system_print_server.dart';
import 'package:fm_shop/domain/printing/sticker_commands.dart';
import 'package:fm_shop/domain/printing/sticker_layout.dart';

/// A radio that does what it is told, and remembers what it was sent.
class FakeLink implements BluetoothLink {
  bool on = true;
  bool permitted = true;
  bool connected = false;
  bool connectWorks = true;
  int failWrites = 0;
  final List<String> sent = [];
  int connects = 0;

  @override
  Future<bool> get isOn async => on;
  @override
  Future<bool> get hasPermission async => permitted;
  @override
  Future<List<PairedPrinter>> paired() async => const [
    PairedPrinter(name: 'XP-P323B', address: 'AA:BB'),
  ];
  @override
  Future<bool> get isConnected async => connected;
  @override
  Future<bool> connect(String address) async {
    connects++;
    connected = connectWorks;
    return connectWorks;
  }

  @override
  Future<double?> labelHeightMm() async => null;

  @override
  Future<bool> write(List<int> bytes, {bool settle = true}) async {
    if (failWrites > 0) {
      failWrites--;
      return false;
    }
    sent.add(String.fromCharCodes(bytes));
    return true;
  }

  @override
  Future<void> disconnect() async => connected = false;
}

Future<LabelPrinterPrefs> _bluetoothPrefs() async {
  final prefs = LabelPrinterPrefs();
  await prefs.setPrinter(address: 'AA:BB', name: 'XP-P323B');
  return prefs;
}

/// The printer with a stand-in for drawing (a test has no screen to draw
/// on) and no wait before reconnecting.
BluetoothLabelPrinter _printer(LabelPrinterPrefs prefs, FakeLink link) =>
    BluetoothLabelPrinter(
      prefs: prefs,
      link: link,
      reconnectPause: Duration.zero,
      busyWait: Duration.zero,
      encode: (job, _) async => 'LABEL ${job.number}'.codeUnits,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const job = LabelPrintJob(number: 26042, title: 'Galaxy A54', price: 18500);

  group('where a label goes', () {
    test(
      'always to the Bluetooth printer, never the phone print menu',
      () async {
        final bluetooth = RecordingPrintServer();
        final printer = ShopPrintServer(
          prefs: LabelPrinterPrefs(),
          bluetooth: bluetooth,
        );
        await printer.printLabel(job);
        expect(bluetooth.jobs.single.number, 26042);
      },
    );

    test("with the shop's canvas layout and name", () async {
      final bluetooth = RecordingPrintServer();
      final layout = StickerLayout.standard(50, 25);
      final printer = ShopPrintServer(
        prefs: await _bluetoothPrefs(),
        bluetooth: bluetooth,
        sticker: (_) => layout,
        shopName: () => 'French Mobiles',
      );
      await printer.printLabel(job);
      final sent = bluetooth.jobs.single;
      expect(sent.layout.widthMm, 50);
      expect(sent.shopName, 'French Mobiles');
    });
  });

  testWidgets('the label is a picture, in the language the printer speaks', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final prefs = await _bluetoothPrefs();
      final escpos = await stickerBytes(job, prefs);
      expect(escpos.sublist(0, 5), [0x1B, 0x40, 0x1D, 0x76, 0x30]);
      await prefs.setLanguage(PrinterLanguage.tspl);
      final tspl = String.fromCharCodes(await stickerBytes(job, prefs));
      expect(tspl, startsWith('SIZE 40 mm,30 mm'));
      expect(tspl, contains('BITMAP 0,0,40,240,0,'));
    });
  });

  group('the Bluetooth printer', () {
    test('sends the label, connecting first', () async {
      final link = FakeLink();
      final printer = _printer(await _bluetoothPrefs(), link);
      final result = await printer.printLabel(job);
      expect(result.sent, isTrue);
      expect(link.connects, 1);
      expect(link.sent.single, 'LABEL 26042');
    });

    test('stays connected for the next label', () async {
      final link = FakeLink();
      final printer = _printer(await _bluetoothPrefs(), link);
      await printer.printLabel(job);
      await printer.printLabel(job);
      expect(link.connects, 1);
      expect(link.sent, hasLength(2));
    });

    test('lets go of the printer a while after the last label', () async {
      final link = FakeLink();
      final printer = BluetoothLabelPrinter(
        prefs: await _bluetoothPrefs(),
        link: link,
        reconnectPause: Duration.zero,
        holdFor: const Duration(milliseconds: 50),
        encode: (job, _) async => 'LABEL ${job.number}'.codeUnits,
      );
      await printer.printLabel(job);
      expect(link.connected, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(link.connected, isFalse);
    });

    test('lets go at once when the app is put away', () async {
      final link = FakeLink();
      final printer = _printer(await _bluetoothPrefs(), link);
      await printer.printLabel(job);
      await printer.release();
      expect(link.connected, isFalse);
    });

    test('keeps trying while another phone holds the printer', () async {
      var refusals = 2;
      final link = FakeLink();
      final printer = BluetoothLabelPrinter(
        prefs: await _bluetoothPrefs(),
        link: _BusyLink(link, () => refusals-- > 0),
        reconnectPause: Duration.zero,
        busyWait: const Duration(seconds: 5),
        busyRetryPause: const Duration(milliseconds: 10),
        encode: (job, _) async => 'LABEL ${job.number}'.codeUnits,
      );
      final result = await printer.printLabel(job);
      expect(result.sent, isTrue);
      expect(link.sent.single, 'LABEL 26042');
    });

    test(
      'R-5: a label still printing is not let go of by an earlier one',
      () async {
        final link = FakeLink();
        final slow = Completer<void>();
        final printer = BluetoothLabelPrinter(
          prefs: await _bluetoothPrefs(),
          link: link,
          reconnectPause: Duration.zero,
          holdFor: const Duration(milliseconds: 30),
          encode: (job, _) async {
            if (job.number == 2) await slow.future;
            return 'LABEL ${job.number}'.codeUnits;
          },
        );
        final second = printer.printLabel(
          const LabelPrintJob(number: 2, title: 'Slow', price: 1),
        );
        await printer.printLabel(job);
        // The first is out; the second still goes on, past the hold time.
        await Future<void>.delayed(const Duration(milliseconds: 90));
        expect(link.connected, isTrue);
        slow.complete();
        expect((await second).sent, isTrue);
        expect(link.connected, isTrue);
        await Future<void>.delayed(const Duration(milliseconds: 90));
        expect(link.connected, isFalse);
      },
    );

    test(
      'R-4: put away during a label, it lets go once the label is out',
      () async {
        final link = FakeLink();
        final slow = Completer<void>();
        final printer = BluetoothLabelPrinter(
          prefs: await _bluetoothPrefs(),
          link: link,
          reconnectPause: Duration.zero,
          encode: (job, _) async {
            await slow.future;
            return 'LABEL ${job.number}'.codeUnits;
          },
        );
        final printing = printer.printLabel(job);
        await Future<void>.delayed(Duration.zero);
        await printer.release();
        expect(link.connected, isTrue);
        slow.complete();
        expect((await printing).sent, isTrue);
        await Future<void>.delayed(Duration.zero);
        expect(link.sent.single, 'LABEL 26042');
        expect(link.connected, isFalse);
      },
    );

    test('a dropped link is reconnected once', () async {
      final link = FakeLink()
        ..connected = true
        ..failWrites = 1;
      final printer = _printer(await _bluetoothPrefs(), link);
      expect((await printer.printLabel(job)).sent, isTrue);
      expect(link.connects, 1);
    });

    test('says why it could not print', () async {
      final prefs = await _bluetoothPrefs();
      Future<String?> errorWith(FakeLink link) async =>
          (await _printer(prefs, link).printLabel(job)).error;

      expect(await errorWith(FakeLink()..on = false), BluetoothPrintError.off);
      expect(
        await errorWith(FakeLink()..permitted = false),
        BluetoothPrintError.permission,
      );
      expect(
        await errorWith(FakeLink()..connectWorks = false),
        BluetoothPrintError.connect,
      );
      expect(
        await errorWith(
          FakeLink()
            ..connected = true
            ..failWrites = 2,
        ),
        BluetoothPrintError.write,
      );
    });

    test('with no printer chosen, says so', () async {
      final result = await _printer(
        LabelPrinterPrefs(),
        FakeLink(),
      ).printLabel(job);
      expect(result.error, BluetoothPrintError.noPrinter);
    });
  });
}

/// A printer another phone holds: refuses while [busy] says so.
class _BusyLink implements BluetoothLink {
  _BusyLink(this.inner, this.busy);
  final FakeLink inner;
  final bool Function() busy;

  @override
  Future<bool> connect(String address) async =>
      busy() ? false : inner.connect(address);
  @override
  Future<bool> get isOn => inner.isOn;
  @override
  Future<bool> get hasPermission => inner.hasPermission;
  @override
  Future<List<PairedPrinter>> paired() => inner.paired();
  @override
  Future<bool> get isConnected => inner.isConnected;
  @override
  Future<bool> write(List<int> bytes, {bool settle = true}) =>
      inner.write(bytes, settle: settle);
  @override
  Future<void> disconnect() => inner.disconnect();
  @override
  Future<double?> labelHeightMm() => inner.labelHeightMm();
}
