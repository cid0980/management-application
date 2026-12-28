/// WHERE A LABEL GOES
///
/// No shop PC, no print server: a label is printed from the phone, straight
/// to the Bluetooth label printer chosen on that phone, drawn as a picture
/// from the shop's one sticker layout (`sticker_render.dart`). Never the
/// phone's print menu: a sticker that went through it came out a different
/// size on every phone.
///
/// The printer and layout are read at print time, so a change takes effect
/// on the next label.
library;

import 'dart:typed_data';

import '../../domain/printing/label_design.dart';
import '../print_server.dart';
import 'bluetooth_label_printer.dart';
import 'label_printer_prefs.dart';
import '../../domain/printing/sticker_layout.dart';

/// How long a sticker waits for the shop's phone number or logo before it
/// prints with what it last had (or without them).
const Duration kShopBitsWait = Duration(seconds: 4);

class ShopPrintServer implements PrintServer {
  ShopPrintServer({
    required this.prefs,
    PrintServer? bluetooth,
    this.design,
    this.sticker,
    this.stickerDesign,
    this.shopName,
    this.shopPhone,
    this.loadShopPhone,
    this.loadLogo,
    DateTime Function()? clock,
  }) : _bluetooth = bluetooth ?? BluetoothLabelPrinter(prefs: prefs),
       _clock = clock ?? DateTime.now;

  final LabelPrinterPrefs prefs;

  /// The older column design (used only while the shop has no canvas
  /// layout), and the shop's layout for each kind of sticker, read at print
  /// time.
  final LabelDesign Function()? design;
  final StickerLayout Function(StickerUse use)? sticker;

  /// One of a kind's four designs, for a print that picked one other than
  /// the primary ([LabelPrintJob.stickerDesign]).
  final StickerLayout Function(StickerUse use, int design)? stickerDesign;
  final String Function()? shopName;
  final String Function()? shopPhone;

  /// The shop's phone number and logo, fetched only for a sticker that shows
  /// them, and kept a few minutes so a run of labels asks once.
  final Future<String> Function()? loadShopPhone;
  final Future<Uint8List?> Function()? loadLogo;
  final DateTime Function() _clock;
  final PrintServer _bluetooth;

  /// Lets go of the Bluetooth printer now (the app was put away), so another
  /// phone in the shop can print.
  Future<void> release() async {
    final b = _bluetooth;
    if (b is BluetoothLabelPrinter) await b.release();
  }

  static const _keep = Duration(minutes: 5);
  (DateTime, String)? _phone;
  (DateTime, Uint8List?)? _logo;

  bool _fresh(DateTime? at) => at != null && _clock().difference(at) < _keep;

  Future<String> _shopPhone() async {
    final now = shopPhone?.call() ?? '';
    if (now.isNotEmpty || loadShopPhone == null) return now;
    if (_fresh(_phone?.$1)) return _phone!.$2;
    try {
      // Never long: a test print does not ask, and a page print must not
      // sit on "Printing…" over a slow line for a phone number.
      final v = await loadShopPhone!().timeout(kShopBitsWait);
      _phone = (_clock(), v);
      return v;
    } catch (_) {
      // Offline: the sticker prints without it rather than not at all, and
      // the next labels in the next few minutes do not wait for it again.
      final had = _phone?.$2 ?? '';
      _phone = (_clock(), had);
      return had;
    }
  }

  Future<Uint8List?> _shopLogo() async {
    if (loadLogo == null) return null;
    if (_fresh(_logo?.$1)) return _logo!.$2;
    try {
      final v = await loadLogo!().timeout(kShopBitsWait);
      _logo = (_clock(), v);
      return v;
    } catch (_) {
      final had = _logo?.$2;
      _logo = (_clock(), had);
      return had;
    }
  }

  /// Labels always go to the Bluetooth printer chosen on this phone, never
  /// the phone's print menu; with none chosen the printer says so.
  @override
  Future<PrintResult> printLabel(LabelPrintJob job) async {
    var shaped = job;
    final d = design?.call();
    if (d != null) shaped = shaped.withDesign(d, shopName?.call() ?? '');
    final picked = job.stickerDesign;
    final s = picked != null && stickerDesign != null
        ? stickerDesign!(job.use, picked)
        : sticker?.call(job.use);
    if (s != null) {
      shaped = shaped.withSticker(s, shopName: shopName?.call() ?? '');
    }
    final layout = shaped.layout;
    bool shows(bool Function(StickerItem) test) => layout.drawn.any(test);
    final phone =
        shaped.shopPhone.isEmpty &&
            shows(
              (i) =>
                  i.kind == StickerKind.field &&
                  i.field == StickerField.shopPhone,
            )
        ? await _shopPhone()
        : '';
    final logo = shaped.logo == null && shows((i) => i.isLogo)
        ? await _shopLogo()
        : null;
    if (phone.isNotEmpty || logo != null) {
      shaped = shaped.withSticker(layout, shopPhone: phone, logo: logo);
    }
    return _bluetooth.printLabel(shaped);
  }
}
