import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../app/nav.dart';
import '../../l10n/l10n.dart';
import 'scan_camera.dart';
import 'shop_sound.dart';

/// READ ONE BARCODE WITH THE CAMERA
///
/// Opens the full-screen camera, takes the first barcode it sees (or a number
/// typed, or a photo from the gallery), and closes — the caller decides what
/// the code means (a label, an IMEI), so nothing about meaning lives in the
/// camera path.
Future<String?> scanOneBarcode(BuildContext context) =>
    debugScanOneBarcode?.call() ??
    openScanCamera<String>(context, (_) => const _OneCode());

/// A test has no camera: it says here what one would have read.
@visibleForTesting
Future<String?> Function()? debugScanOneBarcode;

/// What the scan button of Home, Products and the tab pages does: the camera
/// at once, and what it reads looked up on the scanner's page. Closed without
/// a code, the page it was opened from is still there (owner, 2026-12-19).
Future<void> scanAndLookUp(BuildContext context) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final code = (await scanOneBarcode(context))?.trim() ?? '';
  if (code.isEmpty || !context.mounted) return;
  openPage(
    context,
    Uri(path: '/scanner', queryParameters: {'code': code}).toString(),
  );
}

class _OneCode extends StatefulWidget {
  const _OneCode();

  @override
  State<_OneCode> createState() => _OneCodeState();
}

class _OneCodeState extends State<_OneCode> {
  final _controller = MobileScannerController(
    formats: const [
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.ean13,
      BarcodeFormat.qrCode,
    ],
  );
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close(String value) {
    if (_done) return;
    _done = true;
    Navigator.of(context).pop(value);
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final barcode in capture.barcodes) {
      final raw = (barcode.rawValue ?? '').trim();
      if (raw.isEmpty) continue;
      ShopSound.done();
      // A label's QR code is a link ending in the number; keep the number.
      _close(raw.contains('/scan/') ? raw.split('/scan/').last : raw);
      return;
    }
  }

  @override
  Widget build(BuildContext context) => ScanCamera(
    controller: _controller,
    onDetect: _onDetect,
    noCamera: context.l10n.scanNoCamera,
    typed: _close,
  );
}
