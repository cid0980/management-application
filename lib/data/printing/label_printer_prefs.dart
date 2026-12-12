import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/printing/sticker_commands.dart';
import '../../domain/printing/tspl.dart';

/// The paper between two stickers on most rolls.
/// 0: nothing is fed after the picture; the label printer moves to the next
/// sticker by itself (PSF20, seen in its own app's Bluetooth traffic). A
/// fixed feed made it say "Size Overflow".
const double kDefaultGapMm = 0;

/// How this phone prints labels.
enum LabelPrintMode {
  /// A 2-inch TSPL label printer paired with this phone over Bluetooth.
  bluetooth,

  /// The sticker as a PDF to the phone's own print menu.
  phoneMenu,
}

/// WHICH PRINTER THIS PHONE USES
///
/// Kept on the phone, not in the shop's settings: a Bluetooth printer pairs
/// with one phone, and the counter phone and the owner's phone can each have
/// their own (or none). Read at print time, so a change takes effect on the
/// next label.
class LabelPrinterPrefs extends ChangeNotifier {
  LabelPrinterPrefs({SharedPreferencesAsync? store}) : _given = store;

  final SharedPreferencesAsync? _given;
  SharedPreferencesAsync? _made;

  /// Made on first use, inside the try blocks below: without a platform
  /// (a test) it throws, and the choices simply live for the session.
  SharedPreferencesAsync get _store =>
      _given ?? (_made ??= SharedPreferencesAsync());

  static const _kMode = 'labelPrinter.mode';
  static const _kAddress = 'labelPrinter.address';
  static const _kName = 'labelPrinter.name';
  static const _kSize = 'labelPrinter.size';
  static const _kDarkness = 'labelPrinter.darkness';
  static const _kLanguage = 'labelPrinter.language';
  static const _kGap = 'labelPrinter.gapMm';

  LabelPrintMode _mode = LabelPrintMode.phoneMenu;
  String _address = '';
  String _name = '';
  LabelSize _size = LabelSize.mm50x25;
  int _darkness = kDefaultDarkness;
  PrinterLanguage _language = PrinterLanguage.escpos;
  double _gapMm = kDefaultGapMm;

  /// The sticker height the printer measured itself (PSF-20 answers
  /// GET_LABEL_HEIGHT), for this session; null when it has not said.
  double? measuredHeightMm;

  LabelPrintMode get mode => _mode;
  String get address => _address;
  String get name => _name;
  LabelSize get size => _size;
  int get darkness => _darkness;

  /// The printer's own language (most portable printers: ESC/POS).
  PrinterLanguage get language => _language;

  /// The paper between two stickers, fed after each one (ESC/POS).
  double get gapMm => _gapMm;

  /// Whether a Bluetooth printer has been chosen. Labels always go to it;
  /// none chosen is said, never the phone's print menu.
  bool get usesBluetooth => _address.isNotEmpty;

  Future<void> load() async {
    try {
      final mode = await _store.getString(_kMode);
      _mode = mode == LabelPrintMode.bluetooth.name
          ? LabelPrintMode.bluetooth
          : LabelPrintMode.phoneMenu;
      _address = await _store.getString(_kAddress) ?? '';
      _name = await _store.getString(_kName) ?? '';
      _size = LabelSize.fromName(await _store.getString(_kSize));
      _darkness = (await _store.getInt(_kDarkness) ?? kDefaultDarkness).clamp(
        kMinDarkness,
        kMaxDarkness,
      );
      _language = PrinterLanguage.fromName(await _store.getString(_kLanguage));
      _gapMm = ((await _store.getDouble(_kGap)) ?? kDefaultGapMm).clamp(0, 10);
    } catch (_) {
      // No stored choice (or no storage in a test): the defaults stand.
    }
    notifyListeners();
  }

  Future<void> setMode(LabelPrintMode mode) async {
    _mode = mode;
    notifyListeners();
    await _save(() => _store.setString(_kMode, mode.name));
  }

  Future<void> setPrinter({
    required String address,
    required String name,
  }) async {
    _address = address;
    _name = name;
    _mode = LabelPrintMode.bluetooth;
    notifyListeners();
    await _save(() async {
      await _store.setString(_kAddress, address);
      await _store.setString(_kName, name);
      await _store.setString(_kMode, LabelPrintMode.bluetooth.name);
    });
  }

  Future<void> setSize(LabelSize size) async {
    _size = size;
    notifyListeners();
    await _save(() => _store.setString(_kSize, size.name));
  }

  Future<void> setDarkness(int darkness) async {
    _darkness = darkness.clamp(kMinDarkness, kMaxDarkness);
    notifyListeners();
    await _save(() => _store.setInt(_kDarkness, _darkness));
  }

  Future<void> setLanguage(PrinterLanguage language) async {
    _language = language;
    notifyListeners();
    await _save(() => _store.setString(_kLanguage, language.name));
  }

  Future<void> setGap(double mm) async {
    _gapMm = mm.clamp(0, 10);
    notifyListeners();
    await _save(() => _store.setDouble(_kGap, _gapMm));
  }

  Future<void> _save(Future<void> Function() write) async {
    try {
      await write();
    } catch (_) {
      // The choice still holds for this session.
    }
  }
}
