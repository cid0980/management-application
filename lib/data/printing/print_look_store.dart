import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/printing/print_look.dart';
import '../../domain/printing/label_design.dart';
import '../../domain/printing/sticker_layout.dart';
import '../settings_repository.dart';

/// WHICH DESIGN EACH PAPER USES, AND WHAT WAS CHANGED — ONE FOR THE WHOLE SHOP
///
/// When the owner chooses a design or edits one, everybody in the shop prints
/// with it: the choice is kept with the shop's settings (see
/// [ShopSettings.printLooks]) and every phone follows it, so nobody makes
/// their own version. Only an owner can change it (firestore.rules).
///
/// The phone's own settings file stays as a copy for when the shop's cannot
/// be read (offline the first time, no shop) and for a phone that has not
/// heard from the shop yet. While the shop has nothing saved, a phone uses its
/// own copy — so what an owner set up before designs were shared is not lost,
/// and goes up to the shop with the owner's next change.
class PrintLookStore extends ChangeNotifier {
  /// With [prefs] given (a test) it is ready at once; otherwise call [load].
  PrintLookStore([SharedPreferences? prefs]) : _loaded = prefs;

  SharedPreferences? _loaded;

  SettingsRepository? _shop;

  /// The shop's copy, in the flat keys below with '.' written as '_' (a dot
  /// in a database field name is a path). Empty when the shop has none.
  Map<String, Object?> _shared = const {};

  static String _sk(String key) => key.replaceAll('.', '_');

  /// Follow the shop's settings: everything chosen there shows here, and an
  /// owner's change goes there. Call once, as soon as the shop is known.
  void attach(SettingsRepository shop) {
    _shop?.removeListener(_onShop);
    _shop = shop..addListener(_onShop);
    _onShop();
  }

  void _onShop() {
    final next = _shop?.settings.printLooks ?? const <String, Object?>{};
    if (jsonEncode(next) == jsonEncode(_shared)) return;
    _shared = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _shop?.removeListener(_onShop);
    super.dispose();
  }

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

  bool get _useShop => _shared.isNotEmpty;

  Object? _get(String key) => _useShop ? _shared[_sk(key)] : _loaded?.get(key);

  bool _has(String key) => _get(key) != null;

  int? _int(String key) {
    final v = _get(key);
    return v is num ? v.toInt() : null;
  }

  String? _str(String key) {
    final v = _get(key);
    return v is String ? v : null;
  }

  /// Everything now in force, flat: the shop's copy, or this phone's.
  Map<String, Object?> _current() {
    if (_useShop) return {..._shared};
    final prefs = _loaded;
    return {
      if (prefs != null)
        for (final k in prefs.getKeys())
          if (k.startsWith('print.')) _sk(k): prefs.get(k),
    };
  }

  /// Keep [value] under [key] (null removes it): on this phone, and — so
  /// every other phone follows — in the shop's settings. A phone that may
  /// not change the shop's settings (not an owner) keeps its own copy until
  /// the shop's arrives, which then wins.
  ///
  /// Only [key] is sent to the shop, never this phone's whole copy: a phone
  /// whose copy was old or not loaded yet (just opened, just updated) used
  /// to send everything it had, and put another phone's saved designs back
  /// as they were (owner, 28 Dec 2026: the sticker design reset after an
  /// update). The whole copy goes up only once, to a shop that has none.
  Future<void> _put(String key, Object? value) async {
    final shared = _current();
    if (value == null) {
      shared.remove(_sk(key));
    } else {
      shared[_sk(key)] = value;
    }
    final prefs = await _write();
    if (prefs != null) {
      if (value == null) {
        await prefs.remove(key);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is String) {
        await prefs.setString(key, value);
      }
    }
    final shop = _shop;
    if (shop != null) {
      final firstUpload =
          !_useShop && !shop.loading && shop.settings.printLooks.isEmpty;
      _shared = shared;
      final result = firstUpload
          ? await shop.setPrintLooks(shared)
          : await shop.setPrintLook(_sk(key), value);
      if (result.error != null) {
        // Not saved to the shop: back to what the shop last said.
        _shared = shop.settings.printLooks;
      }
    }
    notifyListeners();
  }

  String _chosenKey(PrintDoc d) => 'print.chosen.${d.name}';
  String _lookKey(PrintDoc d, int i) => 'print.look.${d.name}.$i';
  static const _labelChosen = 'print.label.chosen';
  String _labelKey(int i) => 'print.label.design.$i';

  /// The design number (0 to 3) this paper prints with.
  int chosen(PrintDoc d) {
    final v = _int(_chosenKey(d)) ?? 0;
    return v >= 0 && v < kTemplatesPerDoc ? v : 0;
  }

  Future<void> choose(PrintDoc d, int index) => _put(_chosenKey(d), index);

  /// Whether the owner changed this design from the ready one.
  bool isEdited(PrintDoc d, int index) => _has(_lookKey(d, index));

  /// The look of design [index]: the owner's change, else the ready design.
  PrintLook lookOf(PrintDoc d, int index) {
    final base = presetLook(d, index);
    final raw = _str(_lookKey(d, index));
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

  Future<void> save(PrintDoc d, int index, PrintLook look) =>
      _put(_lookKey(d, index), jsonEncode(look.toMap()));

  Future<void> reset(PrintDoc d, int index) => _put(_lookKey(d, index), null);

  int labelChosen() {
    final v = _int(_labelChosen) ?? 0;
    return v >= 0 && v < kLabelTemplates ? v : 0;
  }

  Future<void> chooseLabel(int index) => _put(_labelChosen, index);

  bool labelEdited(int index) => _has(_labelKey(index));

  LabelDesign labelOf(int index) {
    final base = presetLabel(index);
    final raw = _str(_labelKey(index));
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

  Future<void> saveLabel(int index, LabelDesign design) =>
      _put(_labelKey(index), jsonEncode(design.toMap()));

  Future<void> resetLabel(int index) => _put(_labelKey(index), null);

  static const _stickerKey = 'print.sticker';
  static const _stickerSavedKey = 'print.sticker.saved';

  /// Where each kind's layout is kept. The product sticker keeps the key the
  /// shop's one sticker always had, so a shop's saved design stays put.
  static String _keyFor(StickerUse use) => switch (use) {
    StickerUse.product => _stickerKey,
    StickerUse.secondHand => 'print.sticker.secondHand',
    StickerUse.repair => 'print.sticker.repair',
  };

  static String _savedKeyFor(StickerUse use) =>
      use == StickerUse.product ? _stickerSavedKey : '${_keyFor(use)}.saved';

  /// Where design [design] of [use]'s sticker is kept. Design 1 (index 0)
  /// keeps the key the sticker always had, so a shop's saved sticker became
  /// its first design with nothing moved.
  static String _designKey(StickerUse use, int design) =>
      design == 0 ? _keyFor(use) : '${_keyFor(use)}.d$design';

  static String _designSavedKey(StickerUse use, int design) => design == 0
      ? _savedKeyFor(use)
      : '${_designKey(use, design)}.saved';

  static String _primaryKey(StickerUse use) => '${_keyFor(use)}.primary';

  /// Design 1 of [use], as each sticker always had it: the owner's layout
  /// once saved. Before that a second-hand phone prints what the shop's one
  /// sticker was (so nothing changes until the owner changes it), a repair
  /// its ready layout, and a product the older column design.
  StickerLayout _first(StickerUse use) {
    final own = StickerLayout.decode(_str(_keyFor(use)));
    if (own != null) return own;
    return switch (use) {
      StickerUse.repair => StickerLayout.standardRepair(),
      StickerUse.secondHand => _first(StickerUse.product),
      StickerUse.product => StickerLayout.fromDesign(labelCurrent()),
    };
  }

  /// Which of [use]'s four designs prints unless another is picked (0 to
  /// 3; design 1 until the owner marks another).
  int stickerPrimary(StickerUse use) {
    final v = _int(_primaryKey(use)) ?? 0;
    return v >= 0 && v < kStickerDesigns ? v : 0;
  }

  /// Marks design [design] of [use] as the one every print uses.
  Future<void> setStickerPrimary(StickerUse use, int design) =>
      _put(_primaryKey(use), design.clamp(0, kStickerDesigns - 1));

  /// Design [design] (0 to 3) of [use]'s sticker: the owner's layout once
  /// saved, else a ready one the size of design 1.
  StickerLayout stickerDesign(StickerUse use, int design) {
    if (design <= 0 || design >= kStickerDesigns) return _first(use);
    final own = StickerLayout.decode(_str(_designKey(use, design)));
    if (own != null) return own;
    final first = _first(use);
    return readyStickerDesign(use, design, first.widthMm, first.heightMm);
  }

  /// THE STICKER EVERY PHONE PRINTS for [use] when nothing else is picked:
  /// its primary design.
  StickerLayout sticker([StickerUse use = StickerUse.product]) =>
      stickerDesign(use, stickerPrimary(use));

  /// Whether the owner has saved design [design] of [use].
  bool stickerSavedFor(StickerUse use, {int design = 0}) =>
      _has(_designKey(use, design));

  /// Whether the owner has saved a canvas layout (the product sticker).
  bool get stickerSaved => stickerSavedFor(StickerUse.product);

  /// When design [design] of [use] was saved (null: never). Left out, the
  /// primary design.
  DateTime? stickerSavedAt([StickerUse use = StickerUse.product, int? design]) {
    final ms = _int(_designSavedKey(use, design ?? stickerPrimary(use)));
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Saves [layout] for the whole shop, as design [design] of the [use]
  /// sticker.
  Future<void> saveSticker(
    StickerLayout layout, {
    StickerUse use = StickerUse.product,
    int design = 0,
    DateTime? now,
  }) async {
    final d = design.clamp(0, kStickerDesigns - 1);
    // The second-hand sticker follows the product one only until either is
    // changed: it keeps today's design when the product one moves on.
    if (use == StickerUse.product &&
        d == 0 &&
        !stickerSavedFor(StickerUse.secondHand)) {
      await _put(_keyFor(StickerUse.secondHand), _first(use).encode());
    }
    await _put(_designKey(use, d), layout.encode());
    await _put(
      _designSavedKey(use, d),
      (now ?? DateTime.now()).millisecondsSinceEpoch,
    );
  }
}
