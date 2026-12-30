/// THE STICKER EDITOR: A SMALL CANVAS FOR THE SHOP'S LABEL
///
/// The owner drags parts anywhere on the sticker, drags a corner to make one
/// bigger or smaller, and lines up writing left, middle or right from the
/// dark bar over the picked part. "+ Add" brings text filled in at printing,
/// the owner's own words, a barcode or QR code, lines and boxes.
///
/// Each sticker has four designs (owner, 2026-12-24): the row on top opens
/// one, each is saved on its own, and "Make this the primary" sets the one
/// every print uses unless another is picked when printing
/// (`label_print_sheet.dart`). The page opens on the primary.
///
/// Nothing reaches the other phones until "Save for everyone". The picture
/// here is drawn by the same code as the printed sticker
/// (`sticker_render.dart`), so it is exactly what every printer prints.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';

import '../../widgets/field_help.dart' show HelpButton, HelpTitle;

import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../data/print_server.dart';
import '../../../data/printing/print_look_store.dart';
import '../../../data/printing/sticker_render.dart';
import '../../../data/settings_repository.dart';
import '../../../data/shop_repository.dart';
import '../../../domain/printing/sticker_layout.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/busy.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/print_errors.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/label_print_sheet.dart' show StickerDesignStrip;

const _sel = Color(0xFF3D9A1F);
const _guide = Color(0xFFE0457B);
const _stage = Color(0xFFCDE6C4);
const _line = Color(0xFFCDE6C4);

/// How close (mm) a part must come to a line-up point to snap to it.
const double _snapMm = 0.8;

/// Finger room around a corner handle, in screen pixels.
const double _handleHit = 22;

class StickerEditorPage extends StatefulWidget {
  const StickerEditorPage({
    super.key,
    this.store,
    this.use = StickerUse.product,
  });

  /// Given in tests; otherwise the app's [PrintLookStore].
  final PrintLookStore? store;

  /// Which of the shop's stickers this edits.
  final StickerUse use;

  @override
  State<StickerEditorPage> createState() => _StickerEditorPageState();
}

enum _Drag { none, move, resize }

/// Height kept free above the sticker for the dark bar.
const double _barRoom = 42;

class _StickerEditorPageState extends State<StickerEditorPage> {
  PrintLookStore? _store;
  late StickerLayout _saved;
  late StickerLayout _draft;
  final List<StickerLayout> _undo = [];
  final List<StickerLayout> _redo = [];
  String? _selId;
  bool _saving = false;
  bool _ready = false;

  /// Which of the sticker's four designs is open (0 to 3); the primary at
  /// first.
  int _design = 0;
  bool _designSet = false;

  // A drag in progress.
  _Drag _drag = _Drag.none;
  StickerItem? _dragStart;
  Offset _dragTotal = Offset.zero;
  int _corner = 0; // 0 top-left, 1 top-right, 2 bottom-left, 3 bottom-right
  List<double> _guidesX = const [];
  List<double> _guidesY = const [];

  /// The parts lying over each other where the sticker was last tapped.
  List<String> _stack = const [];

  final _scroll = ScrollController();
  final _canvasKey = GlobalKey();

  /// The sticker has scrolled off the top: a small one shows there instead.
  bool _away = false;

  bool get _dirty => _ready && _draft.encode() != _saved.encode();

  /// The shop's logo and phone, for the picture (loaded once).
  Uint8List? _logoBytes;
  ui.Image? _logoImage;
  bool _logoAsked = false;
  bool? _hasLogo;
  String _shopPhone = '';

  /// The layout being edited, for tests.
  @visibleForTesting
  StickerLayout get draftForTest => _draft;

  /// The id of the picked part, for tests.
  @visibleForTesting
  String? get pickedForTest => _selId;

  /// The frame round [i] in millimetres, for tests.
  @visibleForTesting
  Rect seenForTest(StickerItem i) => _rectOf(i);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    PrintLookStore? store = widget.store;
    if (store == null) {
      try {
        store = context.read<PrintLookStore>();
      } on ProviderNotFoundException {
        store = null;
      }
    }
    if (!identical(store, _store)) {
      _store?.removeListener(_onStore);
      _store = store?..addListener(_onStore);
      _load();
    }
    if (!_logoAsked) {
      _logoAsked = true;
      _loadShopBits();
    }
  }

  /// The shop's logo and phone number, so the picture shows them as they
  /// will print. Offline, the picture shows the sample number and no logo.
  Future<void> _loadShopBits() async {
    SettingsRepository? settings;
    ShopRepository? shops;
    String? shopId;
    try {
      settings = context.read<SettingsRepository>();
    } on ProviderNotFoundException {
      settings = null;
    }
    try {
      shops = context.read<ShopRepository>();
      shopId = context.read<AuthState>().shopId;
    } on ProviderNotFoundException {
      shops = null;
    }
    Uint8List? bytes;
    try {
      bytes = await settings?.loadLogo();
    } catch (_) {
      bytes = null;
    }
    final image = await decodeStickerLogo(bytes);
    var phone = '';
    if (shops != null && shopId != null && shopId.isNotEmpty) {
      try {
        phone = (await shops.load(shopId))?.phone ?? '';
      } catch (_) {
        phone = '';
      }
    }
    if (!mounted) {
      image?.dispose();
      return;
    }
    setState(() {
      _logoImage?.dispose();
      _logoBytes = bytes;
      _logoImage = image;
      _hasLogo = settings == null ? null : image != null;
      _shopPhone = phone;
    });
  }

  @override
  void dispose() {
    _store?.removeListener(_onStore);
    _logoImage?.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _load() {
    final store = _store;
    if (!_designSet && store != null) {
      _designSet = true;
      _design = store.stickerPrimary(widget.use);
    }
    final layout =
        store?.stickerDesign(widget.use, _design) ??
        (widget.use == StickerUse.repair
            ? StickerLayout.standardRepair()
            : StickerLayout.standard());
    _saved = layout;
    _draft = layout;
    _ready = true;
  }

  /// The shop's layout changed (saved from here, or by another phone):
  /// followed unless the owner is in the middle of changes.
  void _onStore() {
    if (!mounted || _dirty || _saving) return;
    setState(_load);
  }

  StickerItem? get _picked => _selId == null ? null : _draft.byId(_selId!);

  void _change(StickerLayout next, {bool record = true}) {
    setState(() {
      if (record) {
        _undo.add(_draft);
        if (_undo.length > 60) _undo.removeAt(0);
        _redo.clear();
      }
      _draft = next;
    });
  }

  void _update(StickerItem item, {bool record = true}) =>
      _change(_draft.replaced(item), record: record);

  void _undoOne() {
    if (_undo.isEmpty) return;
    setState(() {
      _redo.add(_draft);
      _draft = _undo.removeLast();
      if (_picked == null) _selId = null;
    });
  }

  void _redoOne() {
    if (_redo.isEmpty) return;
    setState(() {
      _undo.add(_draft);
      _draft = _redo.removeLast();
    });
  }

  void _undoAll() => setState(() {
    _draft = _saved;
    _undo.clear();
    _redo.clear();
    if (_picked == null) _selId = null;
  });

  Future<void> _save() async {
    final store = _store;
    if (store == null || _saving) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await store.saveSticker(_draft, use: widget.use, design: _design);
      if (!mounted) return;
      setState(() {
        _saved = _draft;
        _undo.clear();
        _redo.clear();
      });
      messenger.showSnackBar(
        SnackBar(content: Text(_isPrimary ? l10n.stkSaved : l10n.stkSavedPick)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  bool get _isPrimary =>
      _store == null || _store!.stickerPrimary(widget.use) == _design;

  /// Opens design [i]; unsaved changes to the open one are thrown away only
  /// when the owner says so.
  Future<void> _openDesign(int i) async {
    if (i == _design || _saving) return;
    if (_dirty) {
      final l10n = context.l10n;
      final go = await confirmSheet(
        context,
        title: l10n.stkSwitchTitle,
        body: l10n.stkLeaveBody,
        yes: l10n.stkThrowAway,
        no: l10n.stkKeepEditing,
      );
      if (!go || !mounted) return;
    }
    setState(() {
      _design = i;
      _undo.clear();
      _redo.clear();
      _selId = null;
      _load();
    });
  }

  /// Every print uses the open design from now on, on every phone.
  Future<void> _makePrimary() async {
    final store = _store;
    if (store == null || _saving) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await store.setStickerPrimary(widget.use, _design);
    if (!mounted) return;
    setState(() {});
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.stkMadePrimary('${_design + 1}'))),
    );
  }

  /// The four designs on top, the open one outlined, and what the open one
  /// is for: the primary prints every time, the others when picked.
  List<Widget> _designs(AppLocalizations l10n) {
    final store = _store;
    if (store == null) return const [];
    return [
      StickerDesignStrip(
        key: const Key('stk-designs'),
        store: store,
        use: widget.use,
        picked: _design,
        onPicked: _openDesign,
        shopName: _shopName(),
        drafts: _dirty ? {_design: _draft} : const {},
        compact: true,
      ),
      const SizedBox(height: 8),
    ];
  }

  /// What the open design is for, and "Make this the primary": under the
  /// sticker, at the top of what scrolls.
  List<Widget> _designNote(AppLocalizations l10n) {
    final store = _store;
    if (store == null) return const [];
    final primary = store.stickerPrimary(widget.use);
    return [
      const SizedBox(height: 4),
      UnderBox(
        after: 8,
        action: _isPrimary
            ? null
            : BoxAction(
                key: const Key('stk-make-primary'),
                icon: SolarIconsOutline.checkCircle,
                label: l10n.stkMakePrimary,
                onPressed: _makePrimary,
              ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(
            _isPrimary
                ? l10n.stkPrimaryNote
                : l10n.stkNotPrimaryNote('${primary + 1}'),
            key: const Key('stk-design-note'),
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ),
      ),
    ];
  }

  Future<void> _printTest() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    PrintServer? printer;
    try {
      printer = context.read<PrintServer>();
    } on ProviderNotFoundException {
      return;
    }
    final d = _data;
    final result = await whileBusy(
      context,
      printer.printLabel(
        LabelPrintJob(
          number: d.number,
          title: d.title,
          subtitle: d.subtitle,
          price: d.price,
          imei: d.imei,
          grade: d.grade,
          shopName: d.shop,
          shopPhone: d.shopPhone,
          customer: d.customer,
          customerPhone: d.customerPhone,
          device: d.device,
          problem: d.problem,
          due: d.due,
          more: d.more,
          logo: _logoBytes,
          use: widget.use,
          // The picture on screen, saved or not.
          sticker: _draft,
        ),
      ),
      label: l10n.printingNow,
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.sent ? l10n.lpTestSent : printErrorText(l10n, result.error!),
        ),
      ),
    );
  }

  String _shopName() {
    try {
      final n = context.read<AuthState>().shopName ?? '';
      return n.isEmpty ? 'Your Shop' : n;
    } on ProviderNotFoundException {
      return 'Your Shop';
    }
  }

  StickerData get _data {
    return StickerData.sampleFor(
      widget.use,
    ).forShop(shop: _shopName(), date: DateTime.now(), shopPhone: _shopPhone);
  }

  // ---------------------------------------------------------------- canvas

  /// Whether a finger put down at [mm] takes hold of something: the
  /// picked part, or one of its corners. Nothing else (owner, 2026-12-28:
  /// after opening Design 2 or 3 the page would not scroll). The ready
  /// designs fill the whole sticker with parts, so when any part took the
  /// finger, a swipe on the sticker moved a part instead of the page. Now
  /// a part is tapped first, then dragged; anywhere else scrolls.
  bool _grabs(Offset mm, double pxPerMm) {
    final picked = _picked;
    if (picked == null) return false;
    for (final c in _cornersOf(picked)) {
      if ((_cornerPoint(picked, c) - mm).distance * pxPerMm <= _handleHit) {
        return true;
      }
    }
    return _onPicked(picked, mm);
  }

  /// The finger is on the picked part, also where another lies over it.
  bool _onPicked(StickerItem picked, Offset mm) =>
      _hit(mm)?.id == picked.id ||
      (picked.visible &&
          picked.kind != StickerKind.box &&
          _rectOf(picked).contains(mm));

  /// The part under [mm] (top layer first), or null.
  ///
  /// A border is only its line: a finger inside it reaches the parts it
  /// goes round, whichever was added last. Its empty inside picks it on a
  /// tap ([inside]), and drags it only when it is already the picked part.
  StickerItem? _hit(Offset mm, {bool inside = false}) {
    const reach = 1.2;
    final shown = _draft.items.reversed.where((i) => i.visible).toList();
    final parts = shown.where((i) => i.kind != StickerKind.box);
    final boxes = shown.where((i) => i.kind == StickerKind.box);
    bool onLine(StickerItem i, double near) {
      final r = _rectOf(i);
      final hole = r.deflate(i.thickMm + near);
      return r.inflate(near).contains(mm) &&
          !(hole.width > 0 && hole.height > 0 && hole.contains(mm));
    }

    // Right on a border's line, then a part, then close to either.
    for (final i in boxes) {
      if (onLine(i, 0.5)) return i;
    }
    for (final i in parts) {
      if (_rectOf(i).contains(mm)) return i;
    }
    for (final i in boxes) {
      if (onLine(i, reach)) return i;
    }
    for (final i in parts) {
      if (_rectOf(i).inflate(reach).contains(mm)) return i;
    }
    // The smallest border round the finger.
    StickerItem? around;
    for (final i in boxes) {
      if (!_rectOf(i).contains(mm)) continue;
      if (!inside && i.id != _selId) continue;
      if (around == null || i.w * i.h < around.w * around.h) around = i;
    }
    return around;
  }

  /// The part as it is seen: writing on one line is only as wide as its
  /// letters (owner, 2026-12-30: "₹1,299" had a frame across the whole
  /// sticker, over everything beside it). The room it may use is kept on the
  /// part, so a longer price still prints at its full size.
  Rect _rectOf(StickerItem i) {
    final room = Rect.fromLTWH(i.x, i.y, i.w, i.h);
    if (!i.isText || stickerLinesOf(i) > 1) return room;
    final painter = stickerText(i, _data.textOf(i));
    final wide = painter.width / kDot;
    painter.dispose();
    if (wide <= 0 || wide >= i.w) return room;
    final left = switch (i.align) {
      StickerAlign.left => i.x,
      StickerAlign.center => i.x + (i.w - wide) / 2,
      StickerAlign.right => i.x + i.w - wide,
    };
    return Rect.fromLTWH(left, i.y, wide, i.h);
  }

  /// Every part under the finger, the one a tap means first. A border counts
  /// only by its line.
  List<StickerItem> _under(Offset mm) {
    final first = _hit(mm, inside: true);
    return [
      ?first,
      for (final i in _draft.items.reversed)
        if (i.visible &&
            i.id != first?.id &&
            i.kind != StickerKind.box &&
            _rectOf(i).contains(mm))
          i,
    ];
  }

  /// A tap picks the part under the finger. Where parts lie over each other,
  /// the next tap on the same place picks the one below, and their names
  /// show under the sticker to pick from (owner, 2026-12-30: the price under
  /// the barcode could not be reached).
  void _tap(Offset mm) {
    final under = _under(mm);
    final now = under.indexWhere((i) => i.id == _selId);
    setState(() {
      _stack = under.length > 1 ? [for (final i in under) i.id] : const [];
      _selId = under.isEmpty ? null : under[(now + 1) % under.length].id;
    });
  }

  /// Corners a part can be resized from (a line only at its two ends).
  List<int> _cornersOf(StickerItem i) {
    if (i.kind == StickerKind.line) return i.across ? [0, 3] : [0, 3];
    return [0, 1, 2, 3];
  }

  Offset _cornerPoint(StickerItem i, int c) {
    final r = _rectOf(i);
    if (i.kind == StickerKind.line) {
      return i.across
          ? (c == 0 ? r.centerLeft : r.centerRight)
          : (c == 0 ? r.topCenter : r.bottomCenter);
    }
    return switch (c) {
      0 => r.topLeft,
      1 => r.topRight,
      2 => r.bottomLeft,
      _ => r.bottomRight,
    };
  }

  void _panStart(Offset mm, double pxPerMm) {
    final picked = _picked;
    if (picked != null) {
      for (final c in _cornersOf(picked)) {
        final p = _cornerPoint(picked, c);
        if ((p - mm).distance * pxPerMm <= _handleHit) {
          _undo.add(_draft);
          _redo.clear();
          _drag = _Drag.resize;
          _corner = c;
          _dragStart = picked;
          _dragTotal = Offset.zero;
          return;
        }
      }
    }
    // Only the picked part moves (see [_grabs]).
    if (picked == null || !_onPicked(picked, mm)) {
      _drag = _Drag.none;
      return;
    }
    _undo.add(_draft);
    _redo.clear();
    _drag = _Drag.move;
    _dragStart = picked;
    _dragTotal = Offset.zero;
  }

  void _panUpdate(Offset deltaMm) {
    final start = _dragStart;
    if (start == null || _drag == _Drag.none) return;
    _dragTotal += deltaMm;
    if (_drag == _Drag.move) {
      _moveTo(start, start.x + _dragTotal.dx, start.y + _dragTotal.dy);
    } else {
      _resize(start);
    }
  }

  void _panEnd() {
    _drag = _Drag.none;
    _dragStart = null;
    setState(() {
      _guidesX = const [];
      _guidesY = const [];
      // A drag that changed nothing leaves no undo step behind.
      if (_undo.isNotEmpty && _undo.last.encode() == _draft.encode()) {
        _undo.removeLast();
      }
    });
  }

  /// Line-up points: the sticker's edges and middle, and every other part's
  /// edges and middle.
  (List<double>, List<double>) _targets(String exceptId) {
    final xs = <double>[0, _draft.widthMm / 2, _draft.widthMm];
    final ys = <double>[0, _draft.heightMm / 2, _draft.heightMm];
    for (final o in _draft.drawn) {
      if (o.id == exceptId) continue;
      final r = _rectOf(o);
      xs.addAll([r.left, r.center.dx, r.right]);
      ys.addAll([r.top, r.center.dy, r.bottom]);
    }
    return (xs, ys);
  }

  /// The nearest snap for any of [edges] (offsets from [pos]), or null.
  (double, double)? _snap(
    double pos,
    List<double> edges,
    List<double> targets,
  ) {
    double? best;
    double line = 0;
    for (final e in edges) {
      for (final t in targets) {
        final d = t - (pos + e);
        if (d.abs() <= _snapMm && (best == null || d.abs() < best.abs())) {
          best = d;
          line = t;
        }
      }
    }
    return best == null ? null : (best, line);
  }

  /// [x] with at least 2 mm of what is seen of [i] left on the sticker.
  double _keepX(StickerItem i, double x) {
    final seen = _rectOf(i);
    final from = seen.left - i.x;
    return x.clamp(
      math.min(2 - from - seen.width, _draft.widthMm - 2 - from),
      _draft.widthMm - 2 - from,
    );
  }

  /// A corner of one-line writing, whose frame is round the letters: dragged
  /// out it grows, dragged in it gets smaller or narrower. Its free room
  /// stays unless the frame is made narrower than the letters.
  StickerItem _resizeWriting(StickerItem s, Rect seen) {
    final d = _dragTotal;
    final onLeft = _corner == 0 || _corner == 2;
    final onTop = _corner == 0 || _corner == 1;
    final w = seen.width + (onLeft ? -d.dx : d.dx);
    final h = seen.height + (onTop ? -d.dy : d.dy);
    final wide = w / seen.width;
    var grow = math.max(kMinItemMm / s.h, h / s.h);
    if (wide > 1) grow = math.max(grow, wide);
    // Never past the biggest and smallest writing.
    grow = grow.clamp(4 / s.fontPt, 96 / s.fontPt);
    final seenW = math.max(kMinItemMm, seen.width * math.min(grow, wide));
    final width = wide < 1 ? seenW : math.max(s.w, seen.width * grow * 1.01);
    final height = s.h * grow;
    // The corner across from the finger stays where it is.
    final x = switch (s.align) {
      _ when wide < 1 => onLeft ? seen.right - width : seen.left,
      StickerAlign.left => onLeft ? seen.right - seen.width * grow : s.x,
      StickerAlign.center => s.x + (s.w - width) / 2,
      StickerAlign.right =>
        (onLeft ? seen.right : seen.left + seen.width * grow) - width,
    };
    return s.copyWith(
      x: x,
      y: onTop ? seen.bottom - height : s.y,
      w: width,
      h: height,
      fontPt: s.fontPt * grow,
    );
  }

  void _moveTo(StickerItem start, double x, double y) {
    final (xs, ys) = _targets(start.id);
    final gx = <double>[], gy = <double>[];
    // Lined up by what is seen of it.
    final seen = _rectOf(start);
    final from = seen.left - start.x;
    final sx = _snap(x, [from, from + seen.width / 2, from + seen.width], xs);
    if (sx != null) {
      x += sx.$1;
      gx.add(sx.$2);
    }
    final sy = _snap(y, [0, start.h / 2, start.h], ys);
    if (sy != null) {
      y += sy.$1;
      gy.add(sy.$2);
    }
    // At least a corner of it stays on the sticker.
    x = _keepX(start, x);
    y = y.clamp(-start.h + 2, _draft.heightMm - 2);
    _guidesX = gx;
    _guidesY = gy;
    _update(start.copyWith(x: x, y: y), record: false);
  }

  void _resize(StickerItem s) {
    final seen = _rectOf(s);
    if (seen.width < s.w) {
      _update(_resizeWriting(s, seen), record: false);
      return;
    }
    final d = _dragTotal;
    var l = s.x, t = s.y, r = s.x + s.w, b = s.y + s.h;
    if (s.kind == StickerKind.line) {
      if (s.across) {
        if (_corner == 0) {
          l = (l + d.dx).clamp(-50, r - kMinItemMm);
        } else {
          r = (r + d.dx).clamp(l + kMinItemMm, 500);
        }
      } else {
        if (_corner == 0) {
          t = (t + d.dy).clamp(-50, b - kMinItemMm);
        } else {
          b = (b + d.dy).clamp(t + kMinItemMm, 500);
        }
      }
      _update(s.copyWith(x: l, y: t, w: r - l, h: b - t), record: false);
      return;
    }
    if (_corner == 0 || _corner == 2) l = (l + d.dx).clamp(-50, r - kMinItemMm);
    if (_corner == 1 || _corner == 3) r = (r + d.dx).clamp(l + kMinItemMm, 500);
    if (_corner == 0 || _corner == 1) t = (t + d.dy).clamp(-50, b - kMinItemMm);
    if (_corner == 2 || _corner == 3) b = (b + d.dy).clamp(t + kMinItemMm, 500);
    var w = r - l, h = b - t;
    if (s.kind == StickerKind.qr) {
      // Always square, grown from the far corner.
      final side = w > h ? w : h;
      if (_corner == 0 || _corner == 2) l = r - side;
      if (_corner == 0 || _corner == 1) t = b - side;
      w = h = side;
    }
    var next = s.copyWith(x: l, y: t, w: w, h: h);
    if (s.isText) {
      // The writing grows and shrinks with the height of its box.
      next = next.copyWith(fontPt: (s.fontPt * h / s.h).clamp(4, 96));
    }
    _update(next, record: false);
  }

  // ------------------------------------------------------------- the parts

  /// How far one tap on an arrow moves the picked part.
  static const double _nudgeMm = 0.5;

  /// Moves the picked part a little, as a drag would, kept on the sticker
  /// the same way (owner, 28 Dec 2026: a small part was hard to move
  /// exactly with a finger over it).
  void _nudge(StickerItem i, double dx, double dy) {
    final x = _keepX(i, i.x + dx);
    final y = (i.y + dy).clamp(-i.h + 2, _draft.heightMm - 2).toDouble();
    _update(i.copyWith(x: x, y: y));
  }

  /// The four arrows under the sticker for the picked part.
  Widget _nudgeRow(AppLocalizations l10n, StickerItem i) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Center(
      child: Material(
        key: const Key('stk-nudge'),
        color: GreenWhite.green,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (key, tip, icon, dx, dy) in [
                (
                  'stk-nudge-left',
                  l10n.stkNudgeLeft,
                  Icons.arrow_back,
                  -_nudgeMm,
                  0.0,
                ),
                (
                  'stk-nudge-up',
                  l10n.stkNudgeUp,
                  Icons.arrow_upward,
                  0.0,
                  -_nudgeMm,
                ),
                (
                  'stk-nudge-down',
                  l10n.stkNudgeDown,
                  Icons.arrow_downward,
                  0.0,
                  _nudgeMm,
                ),
                (
                  'stk-nudge-right',
                  l10n.stkNudgeRight,
                  Icons.arrow_forward,
                  _nudgeMm,
                  0.0,
                ),
              ])
                Tooltip(
                  message: tip,
                  child: InkWell(
                    key: Key(key),
                    borderRadius: BorderRadius.circular(9),
                    onTap: () => _nudge(i, dx, dy),
                    child: SizedBox(
                      width: 48,
                      height: 44,
                      child: Icon(icon, size: 22, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );

  void _setFont(StickerItem i, double pt) {
    pt = pt.clamp(4, 96).roundToDouble();
    _update(i.copyWith(fontPt: pt, h: i.h * pt / i.fontPt));
  }

  /// Room for [lines] lines at the same size of writing, kept on the sticker.
  void _setLines(StickerItem i, int lines) {
    final h = stickerLinesMm(i.fontPt, lines);
    final lowest = math.max(0.0, _draft.heightMm - h);
    _update(i.copyWith(h: h, y: math.min(i.y, lowest)));
  }

  void _copy(StickerItem i) {
    final c = i.copyWith(id: _draft.freshId(), x: i.x + 1.5, y: i.y + 1.5);
    _change(_draft.added(c));
    setState(() => _selId = c.id);
  }

  void _delete(StickerItem i) {
    _change(_draft.removed(i.id));
    setState(() => _selId = null);
  }

  /// A line where there is none yet: the middle, then the thirds, so a second
  /// one never lands on the first and looks lost.
  StickerItem _newLine(String id, {required bool across, StickerItem? like}) {
    final w = _draft.widthMm, h = _draft.heightMm;
    final span = across ? h : w;
    final taken = [
      for (final i in _draft.items)
        if (i.kind == StickerKind.line && i.across == across)
          across ? i.y + i.h / 2 : i.x + i.w / 2,
    ];
    double room(double at) => taken.fold(
      double.infinity,
      (near, t) => (t - at).abs() < near ? (t - at).abs() : near,
    );
    const places = [1 / 2, 1 / 3, 2 / 3, 1 / 4, 3 / 4, 1 / 6, 5 / 6];
    var at = span * places.first;
    for (final p in places) {
      if (room(span * p) >= 1.5) {
        at = span * p;
        break;
      }
      // Every place has a line: the roomiest of them.
      if (room(span * p) > room(at)) at = span * p;
    }
    return StickerItem(
      id: id,
      kind: StickerKind.line,
      x: across ? w * 0.1 : at - 0.5,
      y: across ? at - 0.5 : h * 0.1,
      w: across ? w * 0.8 : 1,
      h: across ? 1 : h * 0.8,
      thickMm: like?.thickMm ?? 0.4,
      dashed: like?.dashed ?? false,
    );
  }

  /// Another line beside [like], as thick and as dashed; [like] stays.
  void _addLine(StickerItem like, {required bool across}) {
    final line = _newLine(_draft.freshId(), across: across, like: like);
    _change(_draft.added(line));
    setState(() => _selId = line.id);
  }

  Future<void> _add() async {
    final l10n = context.l10n;
    final picked = await showModalBottomSheet<_AddChoice>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      // As tall as the phone now: below the clock, not under it.
      useSafeArea: true,
      backgroundColor: GreenWhite.surfaceMuted,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddSheet(l10n: l10n, use: widget.use),
    );
    if (picked == null || !mounted) return;
    if (picked.kind == StickerKind.logo && _hasLogo == false) {
      await _noLogo(l10n);
      return;
    }
    var words = '';
    if (picked.kind == StickerKind.text) {
      words = await _askWords(l10n, '') ?? '';
      if (words.isEmpty || !mounted) return;
    }
    final field = picked.field;
    // "RAM 8GB" says what it is; "Show as" turns the word off. The IMEI is
    // added bare, as it always was.
    if (field != null && field != StickerField.imei) {
      words = stickerLeadOf(field);
    }
    final w = _draft.widthMm, h = _draft.heightMm;
    final id = _draft.freshId();
    final StickerItem item;
    switch (picked.kind) {
      case StickerKind.field:
      case StickerKind.text:
        const pt = 9.0;
        final bh = stickerLinesMm(
          pt,
          field != null && stickerFieldIsLong(field) ? 2 : 1,
        );
        item = StickerItem(
          id: id,
          kind: picked.kind,
          field: picked.field ?? StickerField.title,
          text: words,
          x: w * 0.1,
          y: (h - bh) / 2,
          w: w * 0.8,
          h: bh,
          fontPt: pt,
        );
      case StickerKind.barcode:
        item = StickerItem(
          id: id,
          kind: StickerKind.barcode,
          x: w * 0.1,
          y: h * 0.35,
          w: w * 0.8,
          h: h * 0.3,
        );
      case StickerKind.qr:
        final side = (h * 0.45).clamp(8.0, 20.0);
        item = StickerItem(
          id: id,
          kind: StickerKind.qr,
          x: (w - side) / 2,
          y: (h - side) / 2,
          w: side,
          h: side,
        );
      case StickerKind.line:
        item = _newLine(id, across: true);
      case StickerKind.box:
        item = StickerItem(
          id: id,
          kind: StickerKind.box,
          x: w * 0.2,
          y: h * 0.25,
          w: w * 0.6,
          h: h * 0.5,
          thickMm: 0.4,
        );
      case StickerKind.logo:
        final side = (h * 0.4).clamp(6.0, 16.0);
        item = StickerItem(
          id: id,
          kind: StickerKind.logo,
          x: (w - side) / 2,
          y: (h - side) / 2,
          w: side,
          h: side,
        );
    }
    _change(_draft.added(item));
    setState(() => _selId = item.id);
  }

  /// The shop has no logo yet: say where it is added, and go there.
  Future<void> _noLogo(AppLocalizations l10n) async {
    final add = await confirmSheet(
      context,
      title: l10n.stkNoLogoTitle,
      body: l10n.stkNoLogoBody,
      yes: l10n.stkAddLogo,
      no: l10n.stkNotNow,
      destructive: false,
    );
    if (!add || !mounted) return;
    GoRouter.of(context).push('/admin/settings/printing');
  }

  Future<String?> _askWords(AppLocalizations l10n, String start) {
    final c = TextEditingController(text: start);
    return showInputSheet<String>(
      context: context,
      builder: (ctx) => InputSheet(
        title: Text(l10n.stkOwnWords),
        content: TextField(
          key: const Key('stk-words'),
          controller: c,
          autofocus: true,
          maxLength: 40,
          decoration: InputDecoration(hintText: l10n.stkOwnWordsHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
          ),
        ],
      ),
    );
  }

  Future<void> _otherSize(AppLocalizations l10n) async {
    String fmt(double v) =>
        v == v.roundToDouble() ? v.toInt().toString() : v.toString();
    final wc = TextEditingController(text: fmt(_draft.widthMm));
    final hc = TextEditingController(text: fmt(_draft.heightMm));
    final ok = await showInputSheet<bool>(
      context: context,
      builder: (ctx) => InputSheet(
        title: Text(l10n.stkOtherSize),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('stk-w'),
                controller: wc,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.stkWide),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                key: const Key('stk-h'),
                controller: hc,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.stkTall),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final w = double.tryParse(wc.text.replaceAll(',', '.'));
    final h = double.tryParse(hc.text.replaceAll(',', '.'));
    // 48 mm is as wide as a 2-inch head prints.
    if (w == null || h == null || w < 15 || w > 72 || h < 10 || h > 150) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.stkSizeRange)));
      }
      return;
    }
    _change(_draft.resized(w, h));
  }

  Future<bool> _confirmLeave() {
    final l10n = context.l10n;
    return confirmSheet(
      context,
      title: l10n.stkLeaveTitle,
      body: l10n.stkLeaveBody,
      yes: l10n.stkThrowAway,
      no: l10n.stkKeepEditing,
    );
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!_ready) return const SizedBox.shrink();
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmLeave()) {
          _undoAll();
          // After the frame, once the page no longer counts as changed:
          // straight away it still did, and Back asked a second time.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) nav.maybePop();
          });
        }
      },
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(builder: (context, box) => _tall(l10n, box)),
          ),
          _footer(l10n),
        ],
      ),
    );
  }

  /// Dragging on the sticker must not scroll the page.
  ScrollPhysics? get _scrollPhysics =>
      _drag == _Drag.none ? null : const NeverScrollableScrollPhysics();

  /// Everything under the sticker: the picked part's settings, the size,
  /// the parts list, + Add and the test print.
  List<Widget> _controls(AppLocalizations l10n) {
    final picked = _picked;
    return [
      if (picked != null) ...[
        const SizedBox(height: 10),
        ..._details(l10n, picked),
      ],
      _heading(l10n.stkSize),
      _sizes(l10n),
      _heading(l10n.stkOnSticker, trailing: l10n.stkTopFirst),
      _layers(l10n),
      const SizedBox(height: 10),
      _AddButton(label: l10n.stkAdd, onTap: _add),
      const SizedBox(height: 10),
      WideButton(
        key: const Key('stk-test'),
        onPressed: _printTest,
        icon: SolarIconsOutline.printer,
        label: l10n.stkPrintTest,
      ),
    ];
  }

  /// One page that scrolls as a whole (owner, 2026-12-30: the sticker stayed
  /// on top and the settings hid under it, two lines at a time). Once the
  /// sticker is off the top a small one shows there, so a change can still be
  /// seen while it is made (owner, 2026-12-28); a tap on it goes back up.
  Widget _tall(AppLocalizations l10n, BoxConstraints box) {
    final picked = _picked;
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (n) {
            // After the frame: a scroll is also told while the page is laid out.
            if (n.depth == 0) {
              WidgetsBinding.instance
                ..addPostFrameCallback((_) => _seeAway())
                ..ensureVisualUpdate();
            }
            return false;
          },
          child: ListView(
            key: const Key('stk-scroll'),
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            physics: _scrollPhysics,
            children: [
              ..._designs(l10n),
              KeyedSubtree(
                key: _canvasKey,
                child: _canvas(
                  l10n,
                  maxStickerH: (box.maxHeight * 0.36).clamp(140, 320),
                ),
              ),
              if (picked != null) ...[_underRow(l10n), _nudgeRow(l10n, picked)],
              ..._designNote(l10n),
              _hint(),
              ..._controls(l10n),
            ],
          ),
        ),
        if (_away) Positioned(top: 0, left: 0, right: 0, child: _small(l10n)),
      ],
    );
  }

  void _seeAway() {
    if (!mounted || !_scroll.hasClients) return;
    final canvas = _canvasKey.currentContext?.findRenderObject();
    final page = _scroll.position.context.storageContext.findRenderObject();
    // Far off, the list has let go of it.
    var away = _scroll.position.pixels > 0;
    if (canvas is RenderBox && canvas.attached && page is RenderBox) {
      final foot = canvas.localToGlobal(
        Offset(0, canvas.size.height),
        ancestor: page,
      );
      away = foot.dy < 24;
    }
    if (away != _away) setState(() => _away = away);
  }

  /// The sticker, small, while the page is scrolled down.
  Widget _small(AppLocalizations l10n) {
    final scale = math.min(64 / _draft.heightMm, 200 / _draft.widthMm);
    return Material(
      key: const Key('stk-small'),
      color: _stage,
      elevation: 2,
      child: InkWell(
        onTap: () => _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Center(
            child: Container(
              width: _draft.widthMm * scale,
              height: _draft.heightMm * scale,
              color: Colors.white,
              child: ClipRect(
                child: CustomPaint(
                  painter: _StickerPainter(
                    layout: _draft,
                    data: _data,
                    logo: _logoImage,
                    pxPerMm: scale,
                    guidesX: const [],
                    guidesY: const [],
                    dots: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The parts that lie over each other where the sticker was tapped, by
  /// name, the picked one filled.
  Widget _underRow(AppLocalizations l10n) {
    final parts = [for (final id in _stack) ?_draft.byId(id)];
    if (parts.length < 2 || !_stack.contains(_selId)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        key: const Key('stk-under'),
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final i in parts)
            // As wide as its word, so they sit side by side.
            IntrinsicWidth(
              child: _Chip(
                key: Key('stk-under-${i.id}'),
                label: _name(l10n, i),
                on: i.id == _selId,
                onTap: () => setState(() => _selId = i.id),
              ),
            ),
        ],
      ),
    );
  }

  /// How the picture is worked, behind the (i) (owner, 2026-12-29).
  Widget _hint() => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: HelpButton(
      title: context.l10n.setLabelDesign,
      body: context.l10n.stkCanvasHint,
      size: 20,
    ),
  );

  Widget _heading(String text, {String? trailing}) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 16, 2, 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        if (trailing != null)
          Text(
            trailing,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
      ],
    ),
  );

  /// Saved or not, the sticker's size, undo and redo: one line over the
  /// sticker.
  Widget _topRow(AppLocalizations l10n, String size) => Row(
    children: [
      Expanded(
        child: _dirty
            ? Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  key: const Key('stk-unsaved'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3DC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    l10n.stkNotSaved,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF9A5B00),
                    ),
                  ),
                ),
              )
            : Text(
                _isPrimary ? l10n.stkForEveryone : l10n.stkForEveryoneToPick,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
      ),
      const SizedBox(width: 6),
      Text(
        size,
        style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
      ),
      IconButton(
        key: const Key('stk-undo'),
        tooltip: l10n.stkUndo,
        onPressed: _undo.isEmpty ? null : _undoOne,
        icon: const Icon(SolarIconsOutline.undoLeft, size: 20),
      ),
      IconButton(
        key: const Key('stk-redo'),
        tooltip: l10n.stkRedo,
        onPressed: _redo.isEmpty ? null : _redoOne,
        icon: const Icon(SolarIconsOutline.undoRight, size: 20),
      ),
    ],
  );

  Widget _canvas(AppLocalizations l10n, {double maxStickerH = 320}) {
    final layout = _draft;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: _stage,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _topRow(l10n, '${_mm(layout.widthMm)} × ${_mm(layout.heightMm)} mm'),
          const SizedBox(height: 2),
          LayoutBuilder(
            builder: (context, box) {
              // Room for the handles around the sticker.
              final maxW = box.maxWidth - 16;
              var pxPerMm = maxW / layout.widthMm;
              if (layout.heightMm * pxPerMm > maxStickerH) {
                pxPerMm = maxStickerH / layout.heightMm;
              }
              final w = layout.widthMm * pxPerMm;
              final h = layout.heightMm * pxPerMm;
              return SizedBox(
                width: box.maxWidth,
                height: h + 16 + _barRoom,
                child: _canvasStack(l10n, layout, pxPerMm, w, h, box.maxWidth),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _canvasStack(
    AppLocalizations l10n,
    StickerLayout layout,
    double pxPerMm,
    double w,
    double h,
    double stageW,
  ) {
    const pad = 8.0;
    // The sticker sits centred, with a band above it for the dark bar so
    // the bar is always inside the drawing area (and so can be tapped).
    final o = Offset((stageW - w) / 2, _barRoom + pad);
    final picked = _picked;
    Offset toMm(Offset local) => (local - o) / pxPerMm;
    final children = <Widget>[
      Positioned(
        left: o.dx,
        top: o.dy,
        width: w,
        height: h,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CustomPaint(
              key: const Key('stk-canvas'),
              painter: _StickerPainter(
                layout: layout,
                data: _data,
                logo: _logoImage,
                pxPerMm: pxPerMm,
                guidesX: _guidesX,
                guidesY: _guidesY,
              ),
            ),
          ),
        ),
      ),
    ];
    if (picked != null && picked.visible) {
      final seen = _rectOf(picked);
      final r = Rect.fromLTWH(
        o.dx + seen.left * pxPerMm,
        o.dy + seen.top * pxPerMm,
        seen.width * pxPerMm,
        seen.height * pxPerMm,
      );
      children.add(
        Positioned.fromRect(
          rect: r.inflate(3),
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: _sel, width: 2),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      );
      for (final c in _cornersOf(picked)) {
        final p = _cornerPoint(picked, c) * pxPerMm + o;
        children.add(
          Positioned(
            left: p.dx - 7,
            top: p.dy - 7,
            width: 14,
            height: 14,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: _sel, width: 2),
                  borderRadius: BorderRadius.circular(
                    picked.kind == StickerKind.line ? 7 : 3,
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ...children,
        // One finger on the sticker: tap picks, drag moves or resizes.
        // A touch that lands on the picked part (or one of its corners) is
        // the sticker's, in any direction; anywhere else scrolls the page,
        // other parts too, until they are tapped.
        Positioned.fill(
          child: RawGestureDetector(
            key: const Key('stk-gestures'),
            behavior: HitTestBehavior.opaque,
            gestures: {
              TapGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                    TapGestureRecognizer.new,
                    (t) => t.onTapUp = (d) => _tap(toMm(d.localPosition)),
                  ),
              _PartDrag: GestureRecognizerFactoryWithHandlers<_PartDrag>(
                _PartDrag.new,
                (p) {
                  p.onPart = (local) => _grabs(toMm(local), pxPerMm);
                  p.onStart = (d) {
                    _panStart(toMm(d.localPosition), pxPerMm);
                    setState(() {});
                  };
                  p.onUpdate = (d) => _panUpdate(d.delta / pxPerMm);
                  p.onEnd = (_) => _panEnd();
                  p.onCancel = _panEnd;
                },
              ),
            },
          ),
        ),
        if (picked != null && picked.visible)
          _floatingBar(l10n, picked, stageW),
      ],
    );
  }

  Widget _floatingBar(AppLocalizations l10n, StickerItem i, double stageW) {
    final buttons = <Widget>[
      if (i.isText) ...[
        _barBtn(
          const Key('stk-left'),
          l10n.stkAlignLeft,
          const Icon(SolarIconsOutline.alignLeft, size: 18),
          i.align == StickerAlign.left,
          () => _update(i.copyWith(align: StickerAlign.left)),
        ),
        _barBtn(
          const Key('stk-center'),
          l10n.stkAlignMiddle,
          const Icon(SolarIconsOutline.alignHorizontalCenter, size: 18),
          i.align == StickerAlign.center,
          () => _update(i.copyWith(align: StickerAlign.center)),
        ),
        _barBtn(
          const Key('stk-right'),
          l10n.stkAlignRight,
          const Icon(SolarIconsOutline.alignRight, size: 18),
          i.align == StickerAlign.right,
          () => _update(i.copyWith(align: StickerAlign.right)),
        ),
        _barSep(),
        _barBtn(
          const Key('stk-bold'),
          l10n.stkBold,
          const Icon(SolarIconsOutline.textBold, size: 18),
          i.bold,
          () => _update(i.copyWith(bold: !i.bold)),
        ),
        _barBtn(
          const Key('stk-smaller'),
          l10n.stkSmaller,
          const Text(
            'A−',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          false,
          () => _setFont(i, i.fontPt - 1),
        ),
        _barBtn(
          const Key('stk-bigger'),
          l10n.stkBigger,
          const Text(
            'A+',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          false,
          () => _setFont(i, i.fontPt + 1),
        ),
        _barSep(),
      ],
      _barBtn(
        const Key('stk-copy'),
        l10n.stkCopy,
        const Icon(SolarIconsOutline.copy, size: 18),
        false,
        () => _copy(i),
      ),
      _barBtn(
        const Key('stk-delete'),
        l10n.stkDelete,
        const Icon(SolarIconsOutline.trashBinMinimalistic, size: 18),
        false,
        () => _delete(i),
      ),
    ];
    // In the band above the sticker, never over it (owner, 2026-12-30: it
    // hid the line above the picked part).
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      child: Center(
        child: Material(
          key: const Key('stk-bar'),
          color: GreenWhite.green,
          elevation: 4,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(mainAxisSize: MainAxisSize.min, children: buttons),
            ),
          ),
        ),
      ),
    );
  }

  Widget _barBtn(Key key, String tip, Widget icon, bool on, VoidCallback tap) =>
      Tooltip(
        message: tip,
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(9),
          onTap: tap,
          child: Container(
            width: 34,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? const Color(0x409EE66E) : null,
              borderRadius: BorderRadius.circular(9),
            ),
            child: IconTheme(
              data: IconThemeData(
                color: on ? GreenWhite.onGreen : Colors.white,
              ),
              child: DefaultTextStyle(
                style: TextStyle(color: on ? GreenWhite.onGreen : Colors.white),
                child: icon,
              ),
            ),
          ),
        ),
      );

  Widget _barSep() => Container(
    width: 1,
    height: 22,
    margin: const EdgeInsets.symmetric(horizontal: 1),
    color: GreenWhite.nightLine,
  );

  /// The settings for the picked part, under the sticker.
  List<Widget> _details(AppLocalizations l10n, StickerItem i) {
    Widget card(List<Widget> children) => Container(
      key: const Key('stk-details'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    Widget label(String t, {String help = ''}) => Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: HelpTitle(
        text: t,
        help: help,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        size: 18,
        beside: true,
      ),
    );
    List<Widget> lines() => [
      label(l10n.stkRows, help: l10n.stkRowsNote),
      _Seg<int>(
        keyPrefix: 'stk-lines',
        values: [for (var n = 1; n <= kStickerMaxLines; n++) n],
        selected: stickerLinesOf(i),
        labelOf: (n) => '$n',
        onPicked: (n) => _setLines(i, n),
      ),
    ];
    switch (i.kind) {
      case StickerKind.text:
        return [
          card([
            Row(
              children: [
                Expanded(
                  child: Text(
                    '“${i.text}”',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                OutlinedButton(
                  key: const Key('stk-edit-words'),
                  onPressed: () async {
                    final w = await _askWords(l10n, i.text);
                    if (w != null && w.isNotEmpty) _update(i.copyWith(text: w));
                  },
                  child: Text(l10n.stkChangeWords),
                ),
              ],
            ),
            ...lines(),
          ]),
        ];
      case StickerKind.field:
        if (i.field != StickerField.shopPhone) {
          final lead = stickerLeadOf(i.field);
          final private = stickerFieldIsPrivate(i.field);
          final bare = _data.textOf(i.copyWith(text: ''));
          return [
            card([
              label(fieldName(l10n, i.field, widget.use)),
              Text(
                private
                    ? '${l10n.stkPrivateNote} ${l10n.stkFromRecord}'
                    : l10n.stkFromRecord,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              if (lead.isNotEmpty) ...[
                label(l10n.stkShowAs),
                _Seg<String>(
                  keyPrefix: 'stk-lead',
                  values: ['', lead],
                  selected: i.text == lead ? lead : '',
                  labelOf: (v) => '$v$bare',
                  onPicked: (v) => _update(i.copyWith(text: v)),
                ),
              ],
              ...lines(),
            ]),
          ];
        }
        final phone = _data.shopPhone;
        return [
          card([
            label(l10n.stkShopPhone, help: l10n.stkFromShopDetails),
            label(l10n.stkShowAs),
            _Seg<String>(
              keyPrefix: 'stk-phone-as',
              values: kShopPhoneLeads,
              selected: kShopPhoneLeads.contains(i.text) ? i.text : '',
              labelOf: (lead) => '$lead$phone',
              onPicked: (lead) => _update(i.copyWith(text: lead)),
            ),
            ...lines(),
          ]),
        ];
      case StickerKind.logo:
        return [
          card([
            label(l10n.stkShopLogo),
            Text(
              _hasLogo == false ? l10n.stkNoLogoBody : l10n.stkLogoFrom,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            label(l10n.stkHowDark),
            _Seg<int>(
              keyPrefix: 'stk-shade',
              values: const [-1, 0, 1],
              selected: i.shade,
              labelOf: (v) => v < 0
                  ? l10n.stkLighter
                  : v > 0
                  ? l10n.stkDarker
                  : l10n.stkNormal,
              onPicked: (v) => _update(i.copyWith(shade: v)),
            ),
            label(l10n.stkColours),
            _Seg<bool>(
              keyPrefix: 'stk-invert',
              values: const [false, true],
              selected: i.invert,
              labelOf: (v) => v ? l10n.stkWhiteOnBlack : l10n.stkBlackOnWhite,
              onPicked: (v) => _update(i.copyWith(invert: v)),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.stkDragCorner,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          ]),
        ];
      case StickerKind.barcode:
      case StickerKind.qr:
        final qr = i.kind == StickerKind.qr;
        return [
          card([
            label(l10n.stkCodeType),
            _Seg<StickerKind>(
              keyPrefix: 'stk-code',
              values: const [StickerKind.barcode, StickerKind.qr],
              selected: i.kind,
              labelOf: (k) =>
                  k == StickerKind.qr ? l10n.stkQr : l10n.stkBarcode,
              onPicked: (k) {
                if (k == i.kind) return;
                if (k == StickerKind.qr) {
                  final side = (i.h > 8 ? i.h : 10.0).clamp(8.0, 30.0);
                  _update(i.copyWith(kind: k, w: side, h: side));
                } else {
                  _update(
                    i.copyWith(
                      kind: k,
                      x: 2,
                      w: _draft.widthMm - 4,
                      h: i.h.clamp(5.0, 15.0),
                    ),
                  );
                }
              },
            ),
            if (i.holds == CodeHolds.imei)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: HelpTitle(
                  text: l10n.stkHolds,
                  help: l10n.stkImeiNote,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  size: 20,
                  beside: true,
                ),
              )
            else
              label(l10n.stkHolds),
            _Seg<CodeHolds>(
              keyPrefix: 'stk-holds',
              values: CodeHolds.values,
              selected: i.holds,
              labelOf: (h) => h == CodeHolds.imei
                  ? l10n.stkImei
                  : fieldName(l10n, StickerField.number, widget.use),
              onPicked: (h) => _update(i.copyWith(holds: h)),
            ),
            if (qr) ...[
              label(l10n.stkQrSize(_mm(i.w))),
              _Seg<double>(
                keyPrefix: 'stk-qrsize',
                values: const [8, 12, 16],
                selected: [8.0, 12.0, 16.0].contains(i.w.roundToDouble())
                    ? i.w.roundToDouble()
                    : -1,
                labelOf: (v) => v == 8
                    ? l10n.stkSmall
                    : v == 12
                    ? l10n.stkMedium
                    : l10n.stkLarge,
                onPicked: (v) => _update(i.copyWith(w: v, h: v)),
              ),
            ],
          ]),
        ];
      case StickerKind.line:
        return [
          card([
            label(l10n.stkTurnLine),
            _Seg<bool>(
              keyPrefix: 'stk-dir',
              values: const [true, false],
              selected: i.across,
              labelOf: (a) => a ? l10n.stkAcross : l10n.stkUpDown,
              onPicked: (a) {
                if (a == i.across) return;
                final cx = i.x + i.w / 2, cy = i.y + i.h / 2;
                final len = i.w > i.h ? i.w : i.h;
                final len2 = a
                    ? len.clamp(2.0, _draft.widthMm)
                    : len.clamp(2.0, _draft.heightMm);
                _update(
                  a
                      ? i.copyWith(x: cx - len2 / 2, y: cy - 0.5, w: len2, h: 1)
                      : i.copyWith(
                          x: cx - 0.5,
                          y: cy - len2 / 2,
                          w: 1,
                          h: len2,
                        ),
                );
              },
            ),
            ..._thickness(l10n, i, label),
            label(l10n.stkStyle),
            _Seg<bool>(
              keyPrefix: 'stk-dash',
              values: const [false, true],
              selected: i.dashed,
              labelOf: (d) => d ? l10n.stkDashed : l10n.stkSolid,
              onPicked: (d) => _update(i.copyWith(dashed: d)),
            ),
            label(l10n.stkAnotherLine),
            Row(
              children: [
                for (final across in [true, false]) ...[
                  if (!across) const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: Key('stk-line-${across ? 'across' : 'down'}'),
                      onPressed: () => _addLine(i, across: across),
                      icon: const Icon(SolarIconsOutline.addCircle, size: 18),
                      label: Text(
                        across ? l10n.stkAcross : l10n.stkUpDown,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ]),
        ];
      case StickerKind.box:
        return [card(_thickness(l10n, i, label))];
    }
  }

  List<Widget> _thickness(
    AppLocalizations l10n,
    StickerItem i,
    Widget Function(String) label,
  ) => [
    label(l10n.stkThickness),
    _Seg<double>(
      keyPrefix: 'stk-thick',
      values: const [0.25, 0.4, 0.8],
      selected: [0.25, 0.4, 0.8].contains(i.thickMm) ? i.thickMm : -1,
      labelOf: (v) => v == 0.25
          ? l10n.stkThin
          : v == 0.4
          ? l10n.stkMedium
          : l10n.stkThick,
      onPicked: (v) => _update(i.copyWith(thickMm: v)),
    ),
  ];

  Widget _sizes(AppLocalizations l10n) {
    bool isNow((double, double) s) =>
        (s.$1 - _draft.widthMm).abs() < 0.01 &&
        (s.$2 - _draft.heightMm).abs() < 0.01;
    final known = kStickerSizes.any(isNow);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final s in kStickerSizes)
            _Chip(
              key: Key('stk-size-${_mm(s.$1)}x${_mm(s.$2)}'),
              label: '${_mm(s.$1)} × ${_mm(s.$2)}',
              on: isNow(s),
              onTap: () {
                if (!isNow(s)) _change(_draft.resized(s.$1, s.$2));
              },
            ),
          _Chip(
            key: const Key('stk-size-other'),
            label: known
                ? l10n.stkOther
                : '${_mm(_draft.widthMm)} × ${_mm(_draft.heightMm)}',
            on: !known,
            onTap: () => _otherSize(l10n),
          ),
        ].expand((w) => [w, const SizedBox(width: 6)]).toList(),
      ),
    );
  }

  String _name(AppLocalizations l10n, StickerItem i) => switch (i.kind) {
    StickerKind.text => l10n.stkOwnWords,
    StickerKind.barcode => l10n.stkBarcode,
    StickerKind.qr => l10n.stkQr,
    StickerKind.line => l10n.stkLine,
    StickerKind.box => l10n.stkBox,
    StickerKind.logo => l10n.stkShopLogo,
    StickerKind.field => fieldName(l10n, i.field, widget.use),
  };

  String _summary(AppLocalizations l10n, StickerItem i) {
    final align = switch (i.align) {
      StickerAlign.left => l10n.stkAlignLeft,
      StickerAlign.center => l10n.stkAlignMiddle,
      StickerAlign.right => l10n.stkAlignRight,
    };
    return switch (i.kind) {
      StickerKind.field || StickerKind.text => [
        if (i.kind == StickerKind.text) '“${i.text}”',
        '${i.fontPt.round()}',
        if (i.bold) l10n.stkBold.toLowerCase(),
        align.toLowerCase(),
      ].join(' · '),
      StickerKind.barcode || StickerKind.qr =>
        i.holds == CodeHolds.imei
            ? l10n.stkImei
            : fieldName(l10n, StickerField.number, widget.use),
      StickerKind.line => [
        i.across ? l10n.stkAcross : l10n.stkUpDown,
        i.dashed ? l10n.stkDashed : l10n.stkSolid,
      ].join(' · '),
      StickerKind.box => '${_mm(i.w)} × ${_mm(i.h)} mm',
      StickerKind.logo => [
        i.invert ? l10n.stkWhiteOnBlack : l10n.stkBlackOnWhite,
        if (i.shade != 0) i.shade < 0 ? l10n.stkLighter : l10n.stkDarker,
      ].join(' · '),
    };
  }

  Widget _layers(AppLocalizations l10n) {
    final rows = _draft.items.reversed.toList();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: ReorderableListView.builder(
        key: const Key('stk-layers'),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: rows.length,
        onReorderItem: (from, to) {
          final list = [...rows];
          final moved = list.removeAt(from);
          list.insert(to, moved);
          _change(_draft.copyWith(items: list.reversed.toList()));
        },
        itemBuilder: (context, n) {
          final i = rows[n];
          final on = i.id == _selId;
          return Material(
            key: ValueKey(i.id),
            color: Colors.white,
            // The picked part: a green line round it.
            shape: on
                ? const RoundedRectangleBorder(
                    side: BorderSide(color: GreenWhite.greenInk, width: 2),
                  )
                : null,
            child: InkWell(
              onTap: () => setState(() => _selId = i.id),
              child: Container(
                padding: const EdgeInsets.fromLTRB(4, 6, 10, 6),
                decoration: BoxDecoration(
                  border: n == rows.length - 1
                      ? null
                      : const Border(
                          bottom: BorderSide(color: GreenWhite.line),
                        ),
                ),
                child: Row(
                  children: [
                    ReorderableDragStartListener(
                      index: n,
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          SolarIconsOutline.hamburgerMenu,
                          size: 16,
                          color: Color(0xFF6FA862),
                        ),
                      ),
                    ),
                    _KindIcon(item: i),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _name(l10n, i),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: i.visible ? null : const Color(0xFF6FA862),
                            ),
                          ),
                          Text(
                            _summary(l10n, i),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      label: l10n.stkShowOnSticker(_name(l10n, i)),
                      child: Switch(
                        key: Key('stk-show-${i.id}'),
                        value: i.visible,
                        onChanged: (v) => _update(i.copyWith(visible: v)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _footer(AppLocalizations l10n) => Container(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
    decoration: const BoxDecoration(
      color: GreenWhite.surfaceMuted,
      border: Border(top: BorderSide(color: _line)),
    ),
    child: SafeArea(
      top: false,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: const Key('stk-undo-all'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
              onPressed: _dirty && !_saving ? _undoAll : null,
              child: Text(l10n.stkUndoAll),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              key: const Key('stk-save'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 46),
                backgroundColor: GreenWhite.green,
                foregroundColor: GreenWhite.onGreen,
              ),
              onPressed: _dirty && !_saving ? _save : null,
              child: Text(l10n.stkSave, textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    ),
  );
}

String _mm(double v) {
  final r = (v * 10).roundToDouble() / 10;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
}

/// What a part filled in at printing is called, on [use]'s sticker.
String fieldName(
  AppLocalizations l10n,
  StickerField f, [
  StickerUse use = StickerUse.secondHand,
]) => switch (f) {
  StickerField.title =>
    use == StickerUse.product ? l10n.stkProductName : l10n.stkPhoneName,
  StickerField.subtitle => l10n.stkDetails,
  StickerField.price => l10n.stkPrice,
  StickerField.number =>
    use == StickerUse.repair ? l10n.stkJobNumber : l10n.stkLabelNumber,
  StickerField.imei => l10n.stkImei,
  StickerField.shop => l10n.stkShopName,
  StickerField.grade => l10n.stkGrade,
  StickerField.date => l10n.stkDate,
  StickerField.shopPhone => l10n.stkShopPhone,
  StickerField.customer => l10n.stkCustomer,
  StickerField.customerPhone => l10n.stkCustomerPhone,
  StickerField.device => l10n.stkPhoneModel,
  StickerField.problem => l10n.stkProblem,
  StickerField.due => l10n.stkDueDate,
  StickerField.ram => l10n.optionRam,
  StickerField.storage => l10n.stkStorage,
  StickerField.memory => l10n.stkMemory,
  StickerField.brand => l10n.brand,
  StickerField.model => l10n.model,
  StickerField.colour => l10n.colour,
  StickerField.imei2 => l10n.imei2,
  StickerField.serial => l10n.serial,
  StickerField.battery => l10n.stkBattery,
  StickerField.faults => l10n.stkFaults,
  StickerField.repairsDone => l10n.stkRepairsDone,
  StickerField.warranty => l10n.stkWarranty,
  StickerField.accessories => l10n.stkAccessories,
  StickerField.features => l10n.stkFeatures,
  StickerField.notes => l10n.notes,
  StickerField.seller => l10n.stkSeller,
  StickerField.sellerPhone => l10n.stkSellerPhone,
  StickerField.sellerAltPhone => l10n.stkSellerAltPhone,
  StickerField.sellerAddress => l10n.stkSellerAddress,
  StickerField.supplier => l10n.stkSupplier,
  StickerField.boughtOn => l10n.stkBoughtOn,
  StickerField.customerAddress => l10n.stkCustomerAddress,
  StickerField.lock => l10n.stkLock,
  StickerField.problemNotes => l10n.stkProblemNotes,
  StickerField.technician => l10n.technician,
  StickerField.status => l10n.status,
  StickerField.estimate => l10n.stkEstimate,
  StickerField.advance => l10n.advancePaid,
  StickerField.charged => l10n.charged,
  StickerField.balance => l10n.stkBalance,
  StickerField.cameIn => l10n.cameIn,
  StickerField.handedBack => l10n.handedBack,
};

class _StickerPainter extends CustomPainter {
  _StickerPainter({
    required this.layout,
    required this.data,
    required this.pxPerMm,
    required this.guidesX,
    required this.guidesY,
    this.logo,
    this.dots = true,
  });

  /// The dots to place things by: not on the small picture.
  final bool dots;

  final StickerLayout layout;
  final StickerData data;
  final ui.Image? logo;
  final double pxPerMm;
  final List<double> guidesX;
  final List<double> guidesY;

  @override
  void paint(Canvas canvas, Size size) {
    // Dots every 2 mm, to place things by.
    final dot = Paint()..color = const Color(0xFFCDE6C4);
    for (var x = 2.0; dots && x < layout.widthMm; x += 2) {
      for (var y = 2.0; y < layout.heightMm; y += 2) {
        canvas.drawCircle(Offset(x * pxPerMm, y * pxPerMm), 0.8, dot);
      }
    }
    canvas.save();
    canvas.scale(pxPerMm / kDot);
    paintSticker(canvas, layout, data, logo: logo);
    canvas.restore();
    final g = Paint()
      ..color = _guide
      ..strokeWidth = 1.2;
    for (final x in guidesX) {
      _dashed(
        canvas,
        Offset(x * pxPerMm, 0),
        Offset(x * pxPerMm, size.height),
        g,
      );
    }
    for (final y in guidesY) {
      _dashed(
        canvas,
        Offset(0, y * pxPerMm),
        Offset(size.width, y * pxPerMm),
        g,
      );
    }
  }

  void _dashed(Canvas c, Offset a, Offset b, Paint p) {
    final len = (b - a).distance;
    for (var d = 0.0; d < len; d += 7) {
      final e = (d + 4).clamp(0.0, len);
      c.drawLine(Offset.lerp(a, b, d / len)!, Offset.lerp(a, b, e / len)!, p);
    }
  }

  @override
  bool shouldRepaint(_StickerPainter old) =>
      old.layout != layout ||
      old.logo != logo ||
      old.data.shopPhone != data.shopPhone ||
      old.pxPerMm != pxPerMm ||
      old.guidesX != guidesX ||
      old.guidesY != guidesY;
}

class _KindIcon extends StatelessWidget {
  const _KindIcon({required this.item});

  final StickerItem item;

  @override
  Widget build(BuildContext context) {
    final Widget glyph = switch (item.kind) {
      StickerKind.barcode => const Text(
        '|||',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
        ),
      ),
      StickerKind.qr => const Icon(SolarIconsOutline.qrCode, size: 16),
      StickerKind.line => Container(
        width: 14,
        height: 2,
        color: GreenWhite.green,
      ),
      StickerKind.box => Container(
        width: 13,
        height: 11,
        decoration: BoxDecoration(
          border: Border.all(color: GreenWhite.greenInk, width: 1.6),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      StickerKind.text => const Icon(SolarIconsOutline.text, size: 16),
      StickerKind.logo => const Icon(SolarIconsOutline.gallery, size: 16),
      StickerKind.field => Icon(_fieldIcon(item.field), size: 16),
    };
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: GreenWhite.soft,
        borderRadius: BorderRadius.circular(8),
        border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
      ),
      child: glyph,
    );
  }
}

IconData _fieldIcon(StickerField f) => switch (f) {
  StickerField.title => SolarIconsOutline.smartphone,
  StickerField.subtitle => SolarIconsOutline.textSquare,
  StickerField.price => SolarIconsOutline.tagPrice,
  StickerField.number => SolarIconsOutline.hashtag,
  StickerField.imei => SolarIconsOutline.smartphone2,
  StickerField.shop => SolarIconsOutline.shop_2,
  StickerField.grade => SolarIconsOutline.star,
  StickerField.date => SolarIconsOutline.calendar,
  StickerField.shopPhone => SolarIconsOutline.phone,
  StickerField.customer => SolarIconsOutline.user,
  StickerField.customerPhone => SolarIconsOutline.phoneCalling,
  StickerField.device => SolarIconsOutline.smartphone,
  StickerField.problem => SolarIconsOutline.sledgehammer,
  StickerField.due => SolarIconsOutline.clockCircle,
  StickerField.ram => SolarIconsOutline.cpu,
  StickerField.storage => SolarIconsOutline.sdCard,
  StickerField.memory => SolarIconsOutline.sdCard,
  StickerField.brand => SolarIconsOutline.tag,
  StickerField.model => SolarIconsOutline.smartphone,
  StickerField.colour => SolarIconsOutline.palette,
  StickerField.imei2 => SolarIconsOutline.smartphone2,
  StickerField.serial => SolarIconsOutline.hashtag,
  StickerField.battery => SolarIconsOutline.batteryHalf,
  StickerField.faults => SolarIconsOutline.dangerTriangle,
  StickerField.repairsDone => SolarIconsOutline.sledgehammer,
  StickerField.warranty => SolarIconsOutline.shieldCheck,
  StickerField.accessories => SolarIconsOutline.headphonesRound,
  StickerField.features => SolarIconsOutline.stars,
  StickerField.notes => SolarIconsOutline.document,
  StickerField.seller => SolarIconsOutline.user,
  StickerField.sellerPhone => SolarIconsOutline.phone,
  StickerField.sellerAltPhone => SolarIconsOutline.phone,
  StickerField.sellerAddress => SolarIconsOutline.mapPoint,
  StickerField.supplier => SolarIconsOutline.shop_2,
  StickerField.boughtOn => SolarIconsOutline.calendar,
  StickerField.customerAddress => SolarIconsOutline.mapPoint,
  StickerField.lock => SolarIconsOutline.lock,
  StickerField.problemNotes => SolarIconsOutline.document,
  StickerField.technician => SolarIconsOutline.userCircle,
  StickerField.status => SolarIconsOutline.infoCircle,
  StickerField.estimate => SolarIconsOutline.calculator,
  StickerField.advance => SolarIconsOutline.banknote,
  StickerField.charged => SolarIconsOutline.banknote,
  StickerField.balance => SolarIconsOutline.wallet,
  StickerField.cameIn => SolarIconsOutline.calendar,
  StickerField.handedBack => SolarIconsOutline.checkCircle,
};

class _AddChoice {
  const _AddChoice(this.kind, [this.field]);
  final StickerKind kind;
  final StickerField? field;
}

class _AddSheet extends StatelessWidget {
  const _AddSheet({required this.l10n, required this.use});

  final AppLocalizations l10n;
  final StickerUse use;

  @override
  Widget build(BuildContext context) {
    Widget tile(String key, String name, Widget glyph, _AddChoice c) =>
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            key: Key('stk-add-$key'),
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.pop(context, c),
            child: SizedBox(
              height: 78,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 24, child: Center(child: glyph)),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    Widget grid(List<Widget> tiles) => GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.35,
      children: tiles,
    );
    Widget sub(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 14, 2, 8),
      child: Text(
        t,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.textSecondary,
        ),
      ),
    );
    final fields = stickerFieldsFor(use);
    final more = stickerMoreFieldsFor(use);
    Widget field(StickerField f) => tile(
      f.name,
      fieldName(l10n, f, use),
      Icon(_fieldIcon(f), size: 20),
      _AddChoice(StickerKind.field, f),
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFA6DB98),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.stkAddTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(SolarIconsOutline.closeCircle),
                  ),
                ],
              ),
              sub(l10n.stkFilledIn),
              grid([for (final f in fields) field(f)]),
              sub(l10n.stkCodesShapes),
              grid([
                tile(
                  'barcode',
                  l10n.stkBarcode,
                  const Text(
                    '|||',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const _AddChoice(StickerKind.barcode),
                ),
                tile(
                  'qr',
                  l10n.stkQr,
                  const Icon(SolarIconsOutline.qrCode, size: 20),
                  const _AddChoice(StickerKind.qr),
                ),
                tile(
                  'text',
                  l10n.stkOwnWords,
                  const Icon(SolarIconsOutline.text, size: 20),
                  const _AddChoice(StickerKind.text),
                ),
                tile(
                  'line',
                  l10n.stkLine,
                  Container(width: 22, height: 2.5, color: GreenWhite.greenInk),
                  const _AddChoice(StickerKind.line),
                ),
                tile(
                  'box',
                  l10n.stkBox,
                  Container(
                    width: 22,
                    height: 16,
                    decoration: BoxDecoration(
                      border: Border.all(color: GreenWhite.greenInk, width: 2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const _AddChoice(StickerKind.box),
                ),
                tile(
                  'logo',
                  l10n.stkShopLogo,
                  const Icon(SolarIconsOutline.gallery, size: 20),
                  const _AddChoice(StickerKind.logo),
                ),
              ]),
              if (more.isNotEmpty) ...[
                sub(l10n.stkMoreDetails),
                grid([for (final f in more) field(f)]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: GreenWhite.soft,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: Color(0xFF9FB39A), width: 1.5),
    ),
    child: InkWell(
      key: const Key('stk-add'),
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: SizedBox(
        height: 44,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(SolarIconsOutline.addCircle, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.on,
    required this.onTap,
  });

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: on ? GreenWhite.green : Colors.white,
    shape: StadiumBorder(
      side: BorderSide(color: on ? GreenWhite.greenInk : _line),
    ),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 13),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: on ? FontWeight.w600 : FontWeight.w500,
            color: on ? Colors.white : null,
          ),
        ),
      ),
    ),
  );
}

class _Seg<T> extends StatelessWidget {
  const _Seg({
    required this.keyPrefix,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onPicked,
  });

  final String keyPrefix;
  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onPicked;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(17),
    ),
    clipBehavior: Clip.antiAlias,
    child: Row(
      children: [
        for (var n = 0; n < values.length; n++)
          Expanded(
            child: Material(
              color: values[n] == selected ? GreenWhite.green : Colors.white,
              child: InkWell(
                key: Key('$keyPrefix-$n'),
                onTap: () => onPicked(values[n]),
                child: Container(
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: n == values.length - 1
                        ? null
                        : const Border(right: BorderSide(color: _line)),
                  ),
                  child: Text(
                    labelOf(values[n]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: values[n] == selected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: values[n] == selected ? Colors.white : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// A drag that only starts on a part of the sticker, and wins against the
/// page's scrolling: it takes hold after a few pixels in any direction,
/// before an up-and-down move could become a scroll.
class _PartDrag extends PanGestureRecognizer {
  _PartDrag() {
    gestureSettings = const DeviceGestureSettings(touchSlop: 3);
  }

  bool Function(Offset local) onPart = _never;

  static bool _never(Offset _) => false;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      super.isPointerAllowed(event) && onPart(event.localPosition);
}
