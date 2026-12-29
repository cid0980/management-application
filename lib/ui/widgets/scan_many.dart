import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../l10n/l10n.dart';
import 'scan_camera.dart';
import 'shop_sound.dart';

/// What one code did, said under the camera.
class ScanStep {
  const ScanStep(
    this.message, {
    this.added,
    this.problem = false,
    this.closes = false,
  });

  /// The sentence for the person: "Vivo Y21 is on the bill", "No more
  /// chargers on the shelf".
  final String message;

  /// The name of what went on, when something did; it joins the list under
  /// the camera.
  final String? added;

  /// Nothing went on: two buzzes instead of one click.
  final bool problem;

  /// The code needs steps of its own before it goes on (a repair's checks
  /// and costs, flow review #27): the camera closes, and the caller goes on
  /// once [scanMany] returns.
  final bool closes;
}

/// A test has no camera: these codes are handed over one after another, as
/// if each had been scanned, and the camera closes after the last.
@visibleForTesting
List<String>? debugScanManyCodes;

/// KEEP SCANNING (owner, 2026-12-24)
///
/// The camera stays open after a code: each one is handed to [onCode] at
/// once, what it put on is listed under the picture, and Done on the right
/// closes it. For a bill with several phones and products: scan, scan,
/// scan, Done.
///
/// [onCode] may have to ask the server (an old repair's sticker): the camera
/// says so and takes nothing else until it has the answer.
Future<void> scanMany(
  BuildContext context, {
  required FutureOr<ScanStep> Function(String code) onCode,
  String? title,
}) async {
  final codes = debugScanManyCodes;
  if (codes != null) {
    for (final c in codes) {
      if ((await onCode(c)).closes) break;
    }
    return;
  }
  await openScanCamera<void>(
    context,
    (_) => _ScanMany(onCode: onCode, title: title),
  );
}

class _ScanMany extends StatefulWidget {
  const _ScanMany({required this.onCode, this.title});

  final FutureOr<ScanStep> Function(String code) onCode;
  final String? title;

  @override
  State<_ScanMany> createState() => _ScanManyState();
}

class _ScanManyState extends State<_ScanMany> {
  final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.ean13,
      BarcodeFormat.qrCode,
    ],
  );

  /// What went on, the newest first.
  final _picked = <String>[];

  ScanStep? _last;

  /// The same code stays in the frame for many pictures: it counts again
  /// only after this long, so one product is not added ten times.
  static const _again = Duration(milliseconds: 2500);
  String? _lastCode;
  DateTime _lastAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// A code closed the camera; nothing more is taken.
  bool _closing = false;

  /// A code is being looked up on the server.
  bool _asking = false;

  Future<void> _take(String raw) async {
    if (_closing || _asking) return;
    var code = raw.trim();
    if (code.isEmpty) return;
    // A label's QR code is a link ending in the number; keep the number.
    if (code.contains('/scan/')) code = code.split('/scan/').last;
    final now = DateTime.now();
    if (code == _lastCode && now.difference(_lastAt) < _again) return;
    _lastCode = code;
    _lastAt = now;
    final answer = widget.onCode(code);
    final ScanStep step;
    if (answer is Future<ScanStep>) {
      setState(() => _asking = true);
      step = await answer;
      // Done was tapped before the answer came.
      if (!mounted) return;
      setState(() => _asking = false);
    } else {
      step = answer;
    }
    if (step.problem) {
      ShopSound.problem();
    } else {
      ShopSound.done();
    }
    if (step.closes) {
      _closing = true;
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _last = step;
      final name = step.added;
      if (name != null) _picked.insert(0, name);
    });
  }

  void _onDetect(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue ?? '';
      if (raw.trim().isEmpty) continue;
      _take(raw);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final last = _last;
    return ScanCamera(
      controller: _controller,
      onDetect: _onDetect,
      noCamera: l10n.scanNoCamera,
      title: widget.title,
      help: l10n.saleScanNext,
      read: _picked.length,
      panel: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_asking)
            Text(
              l10n.scanLookingUp,
              key: const Key('scan-many-asking'),
              style: theme.textTheme.bodyMedium,
            )
          else if (last != null)
            Row(
              children: [
                Icon(
                  last.problem
                      ? SolarIconsOutline.dangerCircle
                      : SolarIconsOutline.checkCircle,
                  size: 20,
                  color: last.problem
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    last.message,
                    key: const Key('scan-many-said'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: last.problem ? theme.colorScheme.error : null,
                    ),
                  ),
                ),
              ],
            ),
          if (_picked.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              l10n.saleScanCount(_picked.length),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            for (final name in _picked.take(5))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    const Icon(SolarIconsOutline.checkSquare, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            if (_picked.length > 5)
              Text('+${_picked.length - 5}', style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 14),
          // Done on the right, as on every camera here (owner, 2026-12-19).
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton(
              key: const Key('scan-many-done'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(120, 52),
                shape: const StadiumBorder(),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.imeiScanDone),
            ),
          ),
        ],
      ),
    );
  }
}
