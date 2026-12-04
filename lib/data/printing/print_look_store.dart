import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/printing/print_look.dart';
import '../../domain/printing/label_design.dart';

/// WHICH DESIGN EACH PAPER USES, AND WHAT WAS CHANGED, ON THIS PHONE ONLY
///
/// Kept in the phone's own settings file (not the database): the choice and
/// every change show up on this phone only, and a new phone starts with the
/// ready designs.
class PrintLookStore extends ChangeNotifier {
  /// With [prefs] given (a test) it is ready at once; otherwise call [load].
  PrintLookStore([SharedPreferences? prefs]) : _loaded = prefs;

  SharedPreferences? _loaded;

  /// Until the phone's file is read, every paper has its ready design.
  Future<void> load() async {
    if (_loaded != null) return;
    try {
      _loaded = await SharedPreferences.getInstance();
      notifyListeners();
    } catch (_) {
      // No settings file: the ready designs stay in use.
    }
  }

  Future<SharedPreferences?> _write() async {
    await load();
    return _loaded;
  }

  String _chosenKey(PrintDoc d) => 'print.chosen.${d.name}';
  String _lookKey(PrintDoc d, int i) => 'print.look.${d.name}.$i';
  static const _labelChosen = 'print.label.chosen';
  String _labelKey(int i) => 'print.label.design.$i';

  /// The design number (0 to 3) this paper prints with.
  int chosen(PrintDoc d) {
    final v = _loaded?.getInt(_chosenKey(d)) ?? 0;
    return v >= 0 && v < kTemplatesPerDoc ? v : 0;
  }

  Future<void> choose(PrintDoc d, int index) async {
    await (await _write())?.setInt(_chosenKey(d), index);
    notifyListeners();
  }

  /// Whether the owner changed this design from the ready one.
  bool isEdited(PrintDoc d, int index) =>
      (_loaded?.containsKey(_lookKey(d, index)) ?? false);

  /// The look of design [index]: the owner's change, else the ready design.
  PrintLook lookOf(PrintDoc d, int index) {
    final base = presetLook(d, index);
    final raw = _loaded?.getString(_lookKey(d, index));
    if (raw == null) return base;
    try {
      final m = jsonDecode(raw);
      if (m is Map) return PrintLook.fromMap(m.cast<String, Object?>(), base);
    } catch (_) {
      // A damaged value: the ready design is used.
    }
    return base;
  }

  /// The look this paper prints with now.
  PrintLook current(PrintDoc d) => lookOf(d, chosen(d));

  Future<void> save(PrintDoc d, int index, PrintLook look) async {
    await (await _write())?.setString(
      _lookKey(d, index),
      jsonEncode(look.toMap()),
    );
    notifyListeners();
  }

  Future<void> reset(PrintDoc d, int index) async {
    await (await _write())?.remove(_lookKey(d, index));
    notifyListeners();
  }

  // The sticker label has its own designs (see label_design.dart).

  int labelChosen() {
    final v = _loaded?.getInt(_labelChosen) ?? 0;
    return v >= 0 && v < kLabelTemplates ? v : 0;
  }

  Future<void> chooseLabel(int index) async {
    await (await _write())?.setInt(_labelChosen, index);
    notifyListeners();
  }

  bool labelEdited(int index) =>
      (_loaded?.containsKey(_labelKey(index)) ?? false);

  LabelDesign labelOf(int index) {
    final base = presetLabel(index);
    final raw = _loaded?.getString(_labelKey(index));
    if (raw == null) return base;
    try {
      final m = jsonDecode(raw);
      if (m is Map) return LabelDesign.fromMap(m.cast<String, Object?>(), base);
    } catch (_) {
      // A damaged value: the ready design is used.
    }
    return base;
  }

  LabelDesign labelCurrent() => labelOf(labelChosen());

  Future<void> saveLabel(int index, LabelDesign design) async {
    await (await _write())?.setString(
      _labelKey(index),
      jsonEncode(design.toMap()),
    );
    notifyListeners();
  }

  Future<void> resetLabel(int index) async {
    await (await _write())?.remove(_labelKey(index));
    notifyListeners();
  }
}
