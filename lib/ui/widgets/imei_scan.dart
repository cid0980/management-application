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
import 'photo_source.dart';
import 'scan_camera.dart';
import '../theme/app_theme.dart';
import '../theme/form_look.dart';
import '../theme/shop_icons.dart';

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
    openScanCamera<(String, String?)>(
      context,
      (_) => _ImeiScanDialog(hint: hint),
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
    // The same plain scanner mark as the Serial box: one look for every
    // scan button inside a field (owner, 2026-12-14).
    return IconButton(
      key: const Key('imei-scan'),
      tooltip: context.l10n.imeiScanTitle,
      icon: Icon(ShopIcons.scan, color: Theme.of(context).colorScheme.primary),
      onPressed: () => _scan(context),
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
    final read = [?_first, ?_second].length;

    // Full screen like every scan (owner, 2026-12-19), the two numbers and
    // the buttons on white under the picture. Where to point it is behind
    // the (i) (owner, 2026-12-29).
    return ScanCamera(
      controller: _controller,
      onDetect: _onDetect,
      noCamera: l10n.imeiScanNoCamera,
      title: switch (read) {
        0 => l10n.imeiScanWaiting,
        1 => l10n.imeiScanOneRead,
        _ => l10n.imeiScanBoth,
      },
      help: '${widget.hint ?? l10n.imeiScanPoint}\n\n${l10n.imeiScanSecond}',
      read: read,
      wide: true,
      panel: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The two numbers a phone can have, each with a tick once read.
          _ReadRow(
            key: const Key('imei-slot-1'),
            label: 'IMEI 1',
            value: _first,
          ),
          const SizedBox(height: 8),
          _ReadRow(
            key: const Key('imei-slot-2'),
            label: 'IMEI 2',
            value: _second,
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
          if (_note != null) ...[
            const SizedBox(height: 8),
            Text(
              _note!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 14),
          _ScanButtons(
            onReadText: _readText,
            onDone: _first == null
                ? null
                : () => Navigator.of(context).pop((_first!, _second)),
          ),
        ],
      ),
    );
  }
}

/// Read numbers and Done, side by side under every number scan.
class _ScanButtons extends StatelessWidget {
  const _ScanButtons({required this.onReadText, required this.onDone});

  final VoidCallback onReadText;

  /// Null until there is something to take.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        if (canReadText) ...[
          Expanded(
            child: OutlinedButton(
              key: const Key('read-text'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: const StadiumBorder(),
              ),
              onPressed: onReadText,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.readNumbersButton, maxLines: 1),
              ),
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
            onPressed: onDone,
            child: Text(l10n.imeiScanDone),
          ),
        ),
      ],
    );
  }
}

/// One number under the camera: its name, the number (a dash until it is
/// read) and a small tick.
class _ReadRow extends StatelessWidget {
  const _ReadRow({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
  });

  final String label;
  final String? value;

  /// After the tick (Scan again).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final v = value;
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: v == null ? context.look.line : context.look.ink,
        ),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: context.look.inkMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                v ?? '—',
                maxLines: 1,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.look.ink,
                ),
              ),
            ),
          ),
          if (v != null)
            Icon(
              SolarIconsBold.checkCircle,
              size: 20,
              color: context.shopColors.good,
            ),
          ?trailing,
        ],
      ),
    );
  }
}

/// SCANNING A SERIAL NUMBER
///
/// The serial is printed as a barcode on the box label (next to "Serial No."
/// on an iPhone box), so it is scanned like the IMEI rather than typed. Only
/// a code that reads as a serial is taken (see `serialFromBarcode`).
/// The serial number off the box or the phone's own screen; null when none
/// was read. [apple]: its barcode carries a leading S.
Future<String?> scanSerial(BuildContext context, {bool apple = false}) =>
    openScanCamera<String>(context, (_) => _SerialScanDialog(apple: apple));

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
    final serial = await scanSerial(context, apple: apple);
    if (serial == null) return;
    onScanned(serial);
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('serial-scan'),
      tooltip: context.l10n.serialScanTitle,
      icon: Icon(ShopIcons.scan, color: Theme.of(context).colorScheme.primary),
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
    return ScanCamera(
      controller: _controller,
      onDetect: _onDetect,
      noCamera: l10n.serialScanNoCamera,
      title: _serial == null ? l10n.imeiScanWaiting : l10n.serialScanTitle,
      help: l10n.serialScanPoint,
      read: _serial == null ? 0 : 1,
      wide: true,
      panel: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          _ReadRow(
            label: l10n.serial,
            value: _serial,
            trailing: _serial == null
                ? null
                : TextButton(
                    onPressed: () => setState(() => _serial = null),
                    child: Text(l10n.serialScanAgain),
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
          const SizedBox(height: 14),
          _ScanButtons(
            onReadText: _readText,
            onDone: _serial == null
                ? null
                : () => Navigator.of(context).pop(_serial),
          ),
        ],
      ),
    );
  }
}

/// A photo taken now or one already in the gallery (a screenshot of
/// *#06#, a sticker photographed earlier): the camera is handed from the
/// barcode scanner to it, the photo's words are read ("Reading the
/// numbers…" while they are), and the scanner gets the camera back. Null
/// when the photo was cancelled; a failure is thrown, for the sheet to say
/// in red under the camera.
Future<TextCodes?> _readCodes(
  BuildContext context,
  MobileScannerController scanner,
  AppLocalizations l10n,
) async {
  final camera = await pickPhotoSource(context);
  if (camera == null || !context.mounted) return null;
  try {
    await scanner.stop();
  } catch (_) {
    // Already stopped.
  }
  if (!context.mounted) return null;
  try {
    final text = await whileBusy(
      context,
      camera ? readTextWithCamera() : readTextFromGallery(),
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
