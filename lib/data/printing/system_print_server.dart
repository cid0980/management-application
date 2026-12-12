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

import '../../domain/printing/label_design.dart';
import '../print_server.dart';
import 'bluetooth_label_printer.dart';
import 'label_printer_prefs.dart';
import '../../domain/printing/sticker_layout.dart';

class ShopPrintServer implements PrintServer {
  ShopPrintServer({
    required this.prefs,
    PrintServer? bluetooth,
    this.design,
    this.sticker,
    this.shopName,
    this.shopPhone,
  }) : _bluetooth = bluetooth ?? BluetoothLabelPrinter(prefs: prefs);

  final LabelPrinterPrefs prefs;

  /// The older column design (used only while the shop has no canvas
  /// layout), and the shop's canvas layout, read at print time.
  final LabelDesign Function()? design;
  final StickerLayout Function()? sticker;
  final String Function()? shopName;
  final String Function()? shopPhone;
  final PrintServer _bluetooth;

  /// Labels always go to the Bluetooth printer chosen on this phone, never
  /// the phone's print menu; with none chosen the printer says so.
  @override
  Future<PrintResult> printLabel(LabelPrintJob job) {
    var shaped = job;
    final d = design?.call();
    if (d != null) shaped = shaped.withDesign(d, shopName?.call() ?? '');
    final s = sticker?.call();
    if (s != null) {
      shaped = shaped.withSticker(
        s,
        shopName: shopName?.call() ?? '',
        shopPhone: shopPhone?.call() ?? '',
      );
    }
    return _bluetooth.printLabel(shaped);
  }
}
