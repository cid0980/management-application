import 'shop_sound.dart';
import '../../data/firestore_errors.dart';

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../domain/inventory/imei.dart';
import '../../data/text_reading/text_reader.dart';
import '../../domain/inventory/serial.dart';
import '../../domain/inventory/text_codes.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'busy.dart';
import 'input_sheet.dart';
import '../theme/app_theme.dart';

/// SCANNING AN IMEI
///
/// Ported from the French Mobiles Flutter port (`ui/widgets/imei_field.dart`)
/// into this app's languages.
///
/// An IMEI is fifteen digits nobody types right, so the IMEI box carries a
/// camera button. The camera stays open after the first barcode: a phone box
/// has two IMEIs printed one above the other, and closing the camera between
/// them meant opening it twice. Scan one, scan the other, done.
///
/// Only what looks like an IMEI is taken — a box also carries an EAN and a
/// serial barcode, and picking one of those up would fill the IMEI with the
/// wrong number.
/// Opens the camera sheet and returns the first IMEI, and the second when the
/// box had two. Null when closed without one. Shared by the small camera
/// button beside an IMEI box and the big "Scan IMEI" card at the top of a form.
Future<(String, String?)?> scanImeiPair(BuildContext context, {String? hint}) =>
    showInputSheet<(String, String?)>(
      context: context,
      builder: (_) => _ImeiScanDialog(hint: hint),
    );

class ImeiScanButton extends StatelessWidget {
  const ImeiScanButton({super.key, required this.onScanned, this.hint});

  /// The first IMEI, and the second if one was scanned in the same go.
  final void Function(String first, String? second) onScanned;

  /// Where to point the camera, when it is not the usual box or sticker —
  /// a repair's phone is in the hand and often switches on.
  final String? hint;

  Future<void> _scan(BuildContext context) async {
    final pair = await scanImeiPair(context, hint: hint);
    if (pair == null) return;
    onScanned(pair.$1, pair.$2);
  }

  @override
  Widget build(BuildContext context) {
    // A round forest button inside the box, the mark in lime (the boards).
    return Padding(
      padding: const EdgeInsets.only(right: 5),
      child: IconButton.filled(
        key: const Key('imei-scan'),
        tooltip: context.l10n.imeiScanTitle,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF102418),
          foregroundColor: const Color(0xFF9FE870),
          fixedSize: const Size(36, 36),
          minimumSize: const Size(36, 36),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: const Icon(SolarIconsOutline.qrCode, size: 20),
        onPressed: () => _scan(context),
      ),
    );
  }
}

class _ImeiScanDialog extends StatefulWidget {
  const _ImeiScanDialog({this.hint});

  final String? hint;

  @override
  State<_ImeiScanDialog> createState() => _ImeiScanDialogState();
}

class _ImeiScanDialogState extends State<_ImeiScanDialog> {
  final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.ean13,
      BarcodeFormat.qrCode,
    ],
  );

  String? _first;
  String? _second;

  /// More numbers read than a phone has IMEIs: the person taps the right
  /// ones instead of the app guessing.
  List<String> _choices = const [];

  /// Said after a photo that had no IMEI in it.
  String? _note;

  /// No barcode on the screen or sticker: a photo, and the digits read.
  Future<void> _readText() async {
    final l10n = context.l10n;
    final TextCodes? found;
    try {
      found = await _readCodes(context, _controller, l10n);
    } catch (e) {
      if (mounted) setState(() => _note = l10n.readFailed(plainError(e)));
      return;
    }
    if (!mounted || found == null) return;
    final codes = found;
    setState(() {
      if (codes.imeis.isEmpty) {
        _note = l10n.readNoImei;
        _choices = const [];
      } else if (codes.imeis.length > 2) {
        _note = l10n.readTapTheRight;
        _choices = codes.imeis;
        _first = null;
        _second = null;
      } else {
        _note = null;
        _choices = const [];
        _first = codes.imeis.first;
        _second = codes.imeis.length > 1 ? codes.imeis[1] : null;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final raw = (barcode.rawValue ?? '').replaceAll(RegExp(r'\s'), '');
      if (!looksLikeImei(raw)) continue;
      // The same barcode stays in frame for several frames: ignoring a repeat
      // is what lets the second scan be a different number.
      if (raw == _first || raw == _second) continue;
      ShopSound.done();
      setState(() {
        if (_first == null) {
          _first = raw;
        } else {
          _second ??= raw;
        }
      });
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final message = _first == null
        ? widget.hint ?? l10n.imeiScanPoint
        : _second == null
        ? l10n.imeiScanSecond
        : l10n.imeiScanBoth;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(title: Text(l10n.imeiScanTitle)),
          const SizedBox(height: 14),
          // Scan B (owner's pick, 2026-12-08): the camera framed in lime
          // corners with a line across, the torch in its corner.
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 240,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MobileScanner(
                    controller: _controller,
                    onDetect: _onDetect,
                    errorBuilder: (context, error) => ColoredBox(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            l10n.imeiScanNoCamera,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const IgnorePointer(child: _ScanFrame()),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: IconButton.filled(
                      key: const Key('imei-torch'),
                      tooltip: l10n.scanTorch,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _controller.toggleTorch(),
                      icon: const Icon(SolarIconsOutline.flashlightOn),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // The two numbers a phone can have: green when read, dashed while
          // still to come.
          Row(
            children: [
              Expanded(
                child: _ImeiSlot(
                  key: const Key('imei-slot-1'),
                  label: 'IMEI 1',
                  value: _first,
                  waiting: l10n.imeiScanWaiting,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ImeiSlot(
                  key: const Key('imei-slot-2'),
                  label: 'IMEI 2',
                  value: _second,
                  waiting: l10n.imeiScanNextOrSkip,
                ),
              ),
            ],
          ),
          for (final c in _choices)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: OutlinedButton(
                key: Key('imei-choice-$c'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                ),
                onPressed: () => setState(() {
                  if (_first == null || _first == c) {
                    _first = c;
                  } else {
                    _second = c;
                  }
                  _choices = [
                    for (final x in _choices)
                      if (x != _first && x != _second) x,
                  ];
                  if (_second != null) _choices = const [];
                }),
                child: Text(c, style: theme.textTheme.titleSmall),
              ),
            ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(SolarIconsOutline.infoCircle, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          if (_note != null) ...[
            const SizedBox(height: 8),
            Text(
              _note!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              if (canReadText) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('read-text'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: _readText,
                    icon: const Icon(SolarIconsOutline.text),
                    label: Text(l10n.readNumbersButton),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: _first == null
                      ? null
                      : () => Navigator.of(context).pop((_first!, _second)),
                  child: Text(l10n.imeiScanDone),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One IMEI box under the camera.
class _ImeiSlot extends StatelessWidget {
  const _ImeiSlot({
    super.key,
    required this.label,
    required this.value,
    required this.waiting,
  });

  final String label;
  final String? value;
  final String waiting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.shopColors;
    final v = value;
    final filled = v != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: BoxDecoration(
        color: filled ? c.goodSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: filled
            ? null
            : Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(
            filled ? SolarIconsOutline.checkCircle : SolarIconsOutline.qrCode,
            size: 20,
            color: filled ? c.good : theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: filled ? c.good : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    v ?? waiting,
                    maxLines: 1,
                    style: filled
                        ? const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          )
                        : TextStyle(
                            fontSize: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lime corners round the middle of the camera, and the line across.
class _ScanFrame extends StatelessWidget {
  const _ScanFrame();

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _ScanFramePainter());
}

class _ScanFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const lime = Color(0xFF9FE870);
    final r = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width * 0.82,
      height: size.height * 0.56,
    );
    final p = Paint()
      ..color = lime
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const k = 24.0;
    for (final (corner, dx, dy) in [
      (r.topLeft, 1.0, 1.0),
      (r.topRight, -1.0, 1.0),
      (r.bottomLeft, 1.0, -1.0),
      (r.bottomRight, -1.0, -1.0),
    ]) {
      canvas.drawLine(corner, corner + Offset(k * dx, 0), p);
      canvas.drawLine(corner, corner + Offset(0, k * dy), p);
    }
    canvas.drawLine(
      Offset(r.left - 8, r.center.dy),
      Offset(r.right + 8, r.center.dy),
      Paint()
        ..color = lime
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_ScanFramePainter old) => false;
}

/// SCANNING A SERIAL NUMBER
///
/// The serial is printed as a barcode on the box label (next to "Serial No."
/// on an iPhone box), so it is scanned like the IMEI rather than typed. Only
/// a code that reads as a serial is taken (see `serialFromBarcode`).
class SerialScanButton extends StatelessWidget {
  const SerialScanButton({
    super.key,
    required this.onScanned,
    this.apple = false,
  });

  final ValueChanged<String> onScanned;

  /// An Apple box: its serial barcode carries a leading S.
  final bool apple;

  Future<void> _scan(BuildContext context) async {
    final serial = await showInputSheet<String>(
      context: context,
      builder: (_) => _SerialScanDialog(apple: apple),
    );
    if (serial == null) return;
    onScanned(serial);
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('serial-scan'),
      tooltip: context.l10n.serialScanTitle,
      icon: Icon(
        SolarIconsOutline.scanner,
        color: Theme.of(context).colorScheme.primary,
      ),
      onPressed: () => _scan(context),
    );
  }
}

class _SerialScanDialog extends StatefulWidget {
  const _SerialScanDialog({required this.apple});

  final bool apple;

  @override
  State<_SerialScanDialog> createState() => _SerialScanDialogState();
}

class _SerialScanDialogState extends State<_SerialScanDialog> {
  final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.dataMatrix,
      BarcodeFormat.qrCode,
    ],
  );

  String? _serial;

  /// Several serial-looking words read: tapped, not guessed.
  List<String> _choices = const [];

  /// Said after a photo that had no serial in it.
  String? _note;

  /// No barcode (an iPhone's Settings › About): a photo, and the serial read.
  Future<void> _readText() async {
    final l10n = context.l10n;
    final TextCodes? found;
    try {
      found = await _readCodes(context, _controller, l10n);
    } catch (e) {
      if (mounted) setState(() => _note = l10n.readFailed(plainError(e)));
      return;
    }
    if (!mounted || found == null) return;
    final codes = found;
    setState(() {
      if (codes.serials.isEmpty) {
        _note = l10n.readNoSerial;
        _choices = const [];
      } else if (codes.serials.length > 1) {
        _note = l10n.readTapTheRight;
        _choices = codes.serials.take(6).toList();
        _serial = null;
      } else {
        _note = null;
        _choices = const [];
        _serial = codes.serials.first;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    // The first serial-looking code is kept, so a second barcode in frame
    // does not swap it; "Scan again" clears it.
    if (_serial != null) return;
    for (final barcode in capture.barcodes) {
      final serial = serialFromBarcode(
        barcode.rawValue ?? '',
        apple: widget.apple,
      );
      if (serial == null) continue;
      setState(() => _serial = serial);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.serialScanTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.cancel,
                  icon: const Icon(SolarIconsOutline.closeCircle),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 240,
                child: MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) => ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          l10n.serialScanNoCamera,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final c in _choices)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: OutlinedButton(
                  key: Key('serial-choice-$c'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                  ),
                  onPressed: () => setState(() {
                    _serial = c;
                    _choices = const [];
                    _note = null;
                  }),
                  child: Text(c, style: theme.textTheme.titleSmall),
                ),
              ),
            if (_serial == null)
              Text(l10n.serialScanPoint, style: theme.textTheme.bodyMedium)
            else
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l10n.serial}   $_serial',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _serial = null),
                    child: Text(l10n.serialScanAgain),
                  ),
                ],
              ),
            if (_note != null) ...[
              const SizedBox(height: 8),
              Text(
                _note!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            if (canReadText)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const Key('read-text'),
                  onPressed: _readText,
                  icon: const Icon(SolarIconsOutline.text),
                  label: Text(l10n.readNumbersButton),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: const StadiumBorder(),
              ),
              onPressed: _serial == null
                  ? null
                  : () => Navigator.of(context).pop(_serial),
              icon: const Icon(SolarIconsOutline.checkCircle),
              label: Text(l10n.imeiScanDone),
            ),
          ],
        ),
      ),
    );
  }
}

/// The camera is handed from the barcode scanner to a photo, the photo's
/// words are read ("Reading the numbers…" while they are), and the scanner
/// gets the camera back. Null when the photo was cancelled; a failure is
/// thrown, for the sheet to say in red under the camera.
Future<TextCodes?> _readCodes(
  BuildContext context,
  MobileScannerController scanner,
  AppLocalizations l10n,
) async {
  try {
    await scanner.stop();
  } catch (_) {
    // Already stopped.
  }
  if (!context.mounted) return null;
  try {
    final text = await whileBusy(
      context,
      readTextWithCamera(),
      label: l10n.readingNumbers,
    );
    return text == null ? null : codesInText(text);
  } finally {
    try {
      await scanner.start();
    } catch (_) {
      // The sheet was closed meanwhile.
    }
  }
}
