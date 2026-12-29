import 'dart:async';

import 'package:flutter/services.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../../domain/printing/niimbot.dart';
import '../../domain/printing/sticker_commands.dart';
import 'sticker_render.dart';
import '../print_server.dart';
import 'label_printer_prefs.dart';

/// A printer this phone is paired with.
class PairedPrinter {
  const PairedPrinter({required this.name, required this.address});

  final String name;
  final String address;
}

/// The Bluetooth calls the label printer needs, behind an interface so the
/// printing rules can be tested without a radio.
abstract class BluetoothLink {
  Future<bool> get isOn;
  Future<bool> get hasPermission;
  Future<List<PairedPrinter>> paired();
  Future<bool> get isConnected;
  Future<bool> connect(String address);

  /// [settle]: after these bytes, give the printer time to finish the
  /// sticker before anything else is sent.
  Future<bool> write(List<int> bytes, {bool settle = true});
  Future<void> disconnect();

  /// The sticker height the printer measured (PSF-20), or null.
  Future<double?> labelHeightMm();
}

/// The real radio, through `print_bluetooth_thermal` (Bluetooth Classic on
/// Android, which is what these printers speak).
class PluginBluetoothLink implements BluetoothLink {
  @override
  Future<bool> get isOn => PrintBluetoothThermal.bluetoothEnabled;

  @override
  Future<bool> get hasPermission =>
      PrintBluetoothThermal.isPermissionBluetoothGranted;

  @override
  Future<List<PairedPrinter>> paired() async => [
    for (final d in await PrintBluetoothThermal.pairedBluetooths)
      PairedPrinter(name: d.name, address: d.macAdress),
  ];

  // Connecting and sending go through the app's own Android link
  // (MainActivity.kt): the plugin puts a line break in front of every write,
  // which fed the paper a line before each sticker and pushed it off its
  // label. The plugin still finds the paired printers and asks permission.
  static const _own = MethodChannel('fm_shop/label_link');

  @override
  Future<bool> get isConnected async =>
      await _own.invokeMethod<bool>('connected') ?? false;

  @override
  Future<bool> connect(String address) async =>
      await _own.invokeMethod<bool>('connect', {'address': address}) ?? false;

  @override
  Future<bool> write(List<int> bytes, {bool settle = true}) async =>
      await _own.invokeMethod<bool>('write', {
        'bytes': Uint8List.fromList(bytes),
        'settle': settle,
      }) ??
      false;

  @override
  Future<void> disconnect() => _own.invokeMethod<void>('disconnect');

  @override
  Future<double?> labelHeightMm() => _own.invokeMethod<double>('labelHeight');

  /// Asks the phone to turn Bluetooth on (its own question, or its Bluetooth
  /// settings where it will not ask). False when neither could be opened.
  static Future<bool> askToTurnOn() async {
    try {
      return await _own.invokeMethod<bool>('askBluetoothOn') ?? false;
    } catch (_) {
      return false;
    }
  }
}

/// A NIIMBOT printer (B1) over Bluetooth Low Energy: packets out, the
/// printer's answers back.
abstract class NiimbotLink {
  Future<bool> get isConnected;
  Future<bool> connect(String address);

  /// Sends [step]; gives back the answer's data when it waits for one, an
  /// empty list when it does not, and null when it failed or got no answer.
  Future<Uint8List?> send(NiimbotStep step, {Duration timeout});
  Future<void> disconnect();
}

class PluginNiimbotLink implements NiimbotLink {
  static const _ch = MethodChannel('fm_shop/niimbot');

  @override
  Future<bool> get isConnected async =>
      await _ch.invokeMethod<bool>('connected') ?? false;

  @override
  Future<bool> connect(String address) async =>
      await _ch.invokeMethod<bool>('connect', {'address': address}) ?? false;

  @override
  Future<Uint8List?> send(
    NiimbotStep step, {
    Duration timeout = const Duration(seconds: 3),
  }) => _ch.invokeMethod<Uint8List>('send', {
    'bytes': step.bytes,
    'reply': step.reply,
    'timeoutMs': timeout.inMilliseconds,
  });

  @override
  Future<void> disconnect() => _ch.invokeMethod<void>('disconnect');
}

/// What went wrong, as a code the screen turns into the shop's language.
abstract final class BluetoothPrintError {
  static const noPrinter = 'bt-no-printer';
  static const off = 'bt-off';
  static const permission = 'bt-permission';
  static const connect = 'bt-connect';
  static const write = 'bt-write';

  /// A NIIMBOT B1 with a roll that has no NIIMBOT chip: it prints on no other.
  static const niimbotNoChip = 'bt-niimbot-chip';

  /// No answer in [kBluetoothPrintTimeout]: said, never a box left spinning.
  static const timeout = 'bt-timeout';
}

/// How long a label may take before the app gives up and says so (fix
/// prompt 108, B1: the "Printing…" box must always end). Long enough for
/// [kPrinterBusyWait] while another phone lets go, then the label.
const Duration kBluetoothPrintTimeout = Duration(seconds: 45);

/// How long this phone keeps the printer after its last label. A Bluetooth
/// printer talks to one phone at a time, so it is let go soon after, for the
/// shop's other phones; a batch of labels still prints in one connection.
const Duration kPrinterHoldAfterPrint = Duration(seconds: 15);

/// How long a phone keeps trying when the printer will not connect: another
/// phone may still be holding it (up to [kPrinterHoldAfterPrint]).
const Duration kPrinterBusyWait = Duration(seconds: 20);

/// LABELS TO A BLUETOOTH PRINTER
///
/// Sends the TSPL program for the label (see `tspl.dart`) to the printer
/// chosen in Settings. Stays connected between labels — taking in a batch of
/// phones prints one after another — and lets go [holdFor] after the last
/// one, so another phone in the shop can print. When the printer will not
/// connect it keeps trying for [busyWait] (another phone may be holding it).
/// Reconnects once if the link has dropped (printer switched off and on,
/// phone walked away and back).
///
/// Never throws: a failed print is reported, and never undoes a save.
class BluetoothLabelPrinter implements PrintServer {
  BluetoothLabelPrinter({
    required this.prefs,
    BluetoothLink? link,
    NiimbotLink? niimbot,
    this.niimbotPoll = const Duration(milliseconds: 300),
    this.reconnectPause = const Duration(seconds: 1),
    this.psfHeaderPause = const Duration(milliseconds: 450),
    this.holdFor = kPrinterHoldAfterPrint,
    this.busyWait = kPrinterBusyWait,
    this.busyRetryPause = const Duration(seconds: 2),
    Future<List<int>> Function(LabelPrintJob job, LabelPrinterPrefs prefs)?
    encode,
    Future<List<NiimbotStep>> Function(LabelPrintJob job, NiimbotRoll? roll)?
    niimbotEncode,
  }) : link = link ?? PluginBluetoothLink(),
       niimbot = niimbot ?? PluginNiimbotLink(),
       encode = encode ?? stickerBytes,
       niimbotEncode = niimbotEncode ?? niimbotSteps;

  final LabelPrinterPrefs prefs;
  final BluetoothLink link;
  final NiimbotLink niimbot;

  /// How often a NIIMBOT is asked whether the sticker is done.
  final Duration niimbotPoll;

  /// The wait between dropping a failed link and connecting again.
  final Duration reconnectPause;

  /// The pause after a PSF-20 job header (its maker's app: ~0.4 s).
  final Duration psfHeaderPause;

  /// How long the printer is kept after the last label.
  final Duration holdFor;

  /// How long to keep trying a printer that will not connect.
  final Duration busyWait;

  /// The wait between those tries.
  final Duration busyRetryPause;

  Timer? _letGo;

  /// Labels still on their way: one stopped on the screen goes on behind it.
  /// The printer is never let go while this is above 0 (R-4, R-5).
  int _printing = 0;

  /// The app was put away during a label: let go as soon as the last one is
  /// out, without the [holdFor] wait.
  bool _letGoWhenDone = false;

  /// Lets go of the printer (the app was put away), so another phone can
  /// have it: now, or when the labels still printing are out (hanging up
  /// between the parts of a label left the printer half way through a job).
  Future<void> release() async {
    _letGo?.cancel();
    _letGo = null;
    if (_printing > 0) {
      _letGoWhenDone = true;
      return;
    }
    await _hangUp();
  }

  Future<void> _hangUp() async {
    try {
      if (isNiimbotPrinter(prefs.name)) {
        await niimbot.disconnect();
      } else {
        await link.disconnect();
      }
    } catch (_) {}
  }

  /// Keeps the printer for the next label, then lets it go.
  void _holdThenLetGo() {
    _letGo?.cancel();
    _letGo = Timer(holdFor, () {
      _letGo = null;
      release();
    });
  }

  /// One label is out (or gave up): with none left on their way, the
  /// printer is kept [holdFor] for the next, or let go now if the app was
  /// put away meanwhile.
  void _done() {
    _printing--;
    if (_printing > 0) return;
    if (_letGoWhenDone) {
      _letGoWhenDone = false;
      unawaited(_hangUp());
    } else {
      _holdThenLetGo();
    }
  }

  /// Connects, trying again for [busyWait]: the printer may still be held by
  /// another phone, which lets go within [kPrinterHoldAfterPrint].
  Future<bool> _connect(Future<bool> Function() once) async {
    final until = DateTime.now().add(busyWait);
    while (true) {
      if (await once()) return true;
      if (!DateTime.now().isBefore(until)) return false;
      await Future<void>.delayed(busyRetryPause);
    }
  }

  /// The bytes for one label (a test gives its own: drawing needs a screen).
  final Future<List<int>> Function(LabelPrintJob job, LabelPrinterPrefs prefs)
  encode;

  /// The packets for one label on a NIIMBOT (a test gives its own).
  final Future<List<NiimbotStep>> Function(LabelPrintJob job, NiimbotRoll? roll)
  niimbotEncode;

  /// The roll in the NIIMBOT printer, as it last reported it (null: not
  /// asked yet, or the printer did not say).
  NiimbotRoll? niimbotRollNow;

  @override
  Future<PrintResult> printLabel(LabelPrintJob job) {
    // Not let go in the middle of this label, nor of any other still going.
    _letGo?.cancel();
    _letGo = null;
    _printing++;
    var counted = true;
    void out() {
      if (!counted) return;
      counted = false;
      _done();
    }

    var gaveUp = false;
    final work = _print(job, () => gaveUp);
    // Counted until the label itself ends, not when the screen stops waiting
    // for it: it goes on after Stop.
    work.whenComplete(out).ignore();
    return work.timeout(
      kBluetoothPrintTimeout,
      onTimeout: () {
        // Nothing more is sent for this label: it was said not to print,
        // and a late copy would come out after the shop printed it again.
        gaveUp = true;
        // A connect or a write the printer never answered is cut off, or the
        // next print would wait behind it on the phone's one printer line:
        // now, or once another label still going is out (R-5).
        _letGoWhenDone = true;
        out();
        return const PrintResult.failed(BluetoothPrintError.timeout);
      },
    );
  }

  /// The bytes to the printer. A PSF-20 job starts with its maker's header,
  /// then the maker's app waits before the picture: done the same here.
  Future<bool> _send(List<int> bytes) async {
    final h = kPsfHeader.length;
    if (bytes.length > h && _startsWith(bytes, kPsfHeader)) {
      if (!await link.write(bytes.sublist(0, h), settle: false)) return false;
      await Future<void>.delayed(psfHeaderPause);
      return link.write(bytes.sublist(h));
    }
    return link.write(bytes);
  }

  static bool _startsWith(List<int> a, List<int> b) {
    for (var i = 0; i < b.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Future<PrintResult> _print(LabelPrintJob job, bool Function() gaveUp) async {
    if (prefs.address.isEmpty) {
      return const PrintResult.failed(BluetoothPrintError.noPrinter);
    }
    try {
      if (!await link.hasPermission) {
        return const PrintResult.failed(BluetoothPrintError.permission);
      }
      if (!await link.isOn) {
        return const PrintResult.failed(BluetoothPrintError.off);
      }
      if (isNiimbotPrinter(prefs.name)) return await _printNiimbot(job);
      if (!await link.isConnected &&
          !await _connect(() => link.connect(prefs.address))) {
        return const PrintResult.failed(BluetoothPrintError.connect);
      }
      prefs.measuredHeightMm = await link.labelHeightMm();
      final bytes = await encode(job, prefs);
      if (gaveUp()) return const PrintResult.failed(BluetoothPrintError.timeout);
      if (await _send(bytes)) return const PrintResult.sent();
      if (gaveUp()) return const PrintResult.failed(BluetoothPrintError.timeout);
      // The link said it was up but the write did not go: drop it and try
      // once more from a fresh connection.
      await link.disconnect();
      // Printers refuse a reconnect that comes straight after a hang-up
      // ("peer connection failed"): give it a moment.
      await Future<void>.delayed(reconnectPause);
      if (gaveUp() || !await link.connect(prefs.address)) {
        return const PrintResult.failed(BluetoothPrintError.connect);
      }
      if (gaveUp()) return const PrintResult.failed(BluetoothPrintError.timeout);
      return await _send(bytes)
          ? const PrintResult.sent()
          : const PrintResult.failed(BluetoothPrintError.write);
    } catch (_) {
      return const PrintResult.failed(BluetoothPrintError.connect);
    }
  }

  /// A NIIMBOT B1: the packets one by one, each answered; then asks until
  /// the stickers are out, and ends the job (niimbluelib's B1PrintTask).
  Future<PrintResult> _printNiimbot(LabelPrintJob job) async {
    if (!await niimbot.isConnected &&
        !await _connect(() => niimbot.connect(prefs.address))) {
      return const PrintResult.failed(BluetoothPrintError.connect);
    }
    if (await niimbot.send(niimbotConnect()) == null) {
      await niimbot.disconnect();
      return const PrintResult.failed(BluetoothPrintError.connect);
    }
    // The roll's chip first: without one the B1 refuses the job ("RFID
    // write failed", 0x14), so say so before anything is sent. No answer at
    // all: carry on, the printer decides.
    final chip = await niimbot.send(
      niimbotRfidInfo(),
      timeout: const Duration(seconds: 6),
    );
    if (chip != null && !niimbotHasChip(chip)) {
      return const PrintResult.failed(BluetoothPrintError.niimbotNoChip);
    }
    // The sticker size, off the chip: the design is fitted to it.
    final paper = await niimbot.send(niimbotPaperInfo());
    niimbotRollNow = paper == null ? null : niimbotRoll(paper);
    final steps = await niimbotEncode(job, niimbotRollNow);
    for (final step in steps) {
      if (await niimbot.send(step) == null) {
        // A refusal or no answer: end the job so the printer is not left
        // half way, and start clean next time.
        await niimbot.send(niimbotEnd());
        await niimbot.disconnect();
        return const PrintResult.failed(BluetoothPrintError.write);
      }
    }
    final copies = job.copies < 1 ? 1 : job.copies;
    // A few more seconds for each extra copy, so the job is not ended
    // while copies are still coming out (kept inside the print's wait).
    final until = DateTime.now().add(
      Duration(seconds: 20 + 2 * (copies.clamp(1, 10) - 1)),
    );
    while (DateTime.now().isBefore(until)) {
      final status = await niimbot.send(niimbotStatus());
      if (status != null && niimbotPagesDone(status) >= copies) break;
      await Future<void>.delayed(niimbotPoll);
    }
    await niimbot.send(niimbotEnd());
    return const PrintResult.sent();
  }
}

/// How tall the picture may be on this printer. A PSF-20 measures its
/// stickers (GET_LABEL_HEIGHT: "SRS20_HEIGHT:28" on the shop's 40 x 30 mm
/// roll); when it has not answered, its maker's rule: 2 mm less than the
/// sticker. Other printers: the sticker's own height.
double printableHeightMm(String printer, double stickerMm, double? measured) {
  if (!isPsfLabelPrinter(printer)) return stickerMm;
  if (measured != null && measured > 5) return measured;
  return stickerMm > 4 ? stickerMm - 2 : stickerMm;
}

/// The label drawn as a picture (`sticker_render.dart`) in the printer's
/// language.
Future<List<int>> stickerBytes(
  LabelPrintJob job,
  LabelPrinterPrefs prefs,
) async {
  final layout = job.layout;
  final escpos = prefs.language == PrinterLanguage.escpos;
  final seznik = escpos && isSeznikPrinter(prefs.name);
  final bmp = await renderSticker(
    layout,
    job.data(),
    fitHeightMm: escpos
        ? printableHeightMm(prefs.name, layout.heightMm, prefs.measuredHeightMm)
        : null,
    // The Seznik Josh is told how wide each row is, and prints a 50 mm
    // sticker whole (owner, 28 Dec 2026): it gets the design at its real
    // size. Other ESC/POS heads print 48 mm (the PSF-20's included): a
    // wider design is shrunk to it, never cut at the right. Every one but
    // the PSF-20 goes by the picture's height to find the next sticker, so
    // it keeps the design's full height.
    headMm: escpos && !seznik ? kHeadBytes.toDouble() : null,
    keepHeight: escpos && !isPsfLabelPrinter(prefs.name),
  );
  return switch (prefs.language) {
    PrinterLanguage.tspl => tsplSticker(
      bits: bmp.bits,
      widthBytes: bmp.widthBytes,
      heightDots: bmp.heightDots,
      widthMm: layout.widthMm,
      heightMm: layout.heightMm,
      darkness: prefs.darkness,
      copies: job.copies,
      // TSPL needs a real gap (0 there means plain, gapless paper).
      gapMm: prefs.gapMm == 0 ? 2 : prefs.gapMm,
    ),
    PrinterLanguage.escpos => escposSticker(
      bits: bmp.bits,
      widthBytes: bmp.widthBytes,
      heightDots: bmp.heightDots,
      copies: job.copies,
      // The PSF-20 gets exactly what its maker's app sends (Bluetooth
      // capture, 12 Dec): header, pause, one picture block, ESC i.
      psf: isPsfLabelPrinter(prefs.name),
      seznik: seznik,
      // The Josh: rows as wide as the picture, from the left edge, no move
      // right (it cut 3 mm off a 50 mm sticker's right side, 28 Dec).
      headBytes: !seznik
          ? kHeadBytes
          : bmp.widthBytes > kSeznikHeadBytes
          ? bmp.widthBytes
          : kSeznikHeadBytes,
      upDots: seznik ? kSeznikUpDots : 0,
    ),
  };
}

/// The label as NIIMBOT B1 packets. The design keeps its shape and is
/// shrunk evenly to fit the roll's sticker, when the roll said its size (a
/// 48 mm head prints at most 48 mm of it); centred across.
Future<List<NiimbotStep>> niimbotSteps(
  LabelPrintJob job,
  NiimbotRoll? roll,
) async {
  const headMm = kNiimbotHeadDots / 8;
  final bmp = await renderSticker(
    job.layout,
    job.data(),
    fitHeightMm: roll?.heightMm,
    fitWidthMm: roll == null
        ? null
        : (roll.widthMm < headMm ? roll.widthMm : headMm),
  );
  return niimbotSticker(
    bits: bmp.bits,
    widthBytes: bmp.widthBytes,
    heightDots: bmp.heightDots,
    copies: job.copies,
  );
}
