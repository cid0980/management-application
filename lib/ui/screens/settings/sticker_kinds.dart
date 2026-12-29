/// THE SHOP'S THREE STICKERS
///
/// Settings › Sticker label design opens on a list: the product sticker, the
/// second-hand phone sticker and the repair sticker, each with a small
/// picture of how it prints now. Tapping one opens its own editor
/// (`sticker_editor.dart`); each is designed and saved on its own. Each has
/// four designs; the small picture is the primary one, the one every print
/// uses unless another is picked (`label_print_sheet.dart`).
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../widgets/field_help.dart';
import '../../../app/auth_state.dart';
import '../../../data/printing/print_look_store.dart';
import '../../../data/printing/sticker_render.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/printing/sticker_layout.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../theme/green_white.dart';

/// Where the editor for [use] lives.
String stickerEditorPath(StickerUse use) =>
    '/admin/settings/sticker/${use.name}';

/// The sticker an address names, or null.
StickerUse? stickerUseFromName(String? name) =>
    StickerUse.values.where((u) => u.name == name).firstOrNull;

String stickerUseName(AppLocalizations l10n, StickerUse use) => switch (use) {
  StickerUse.product => l10n.stkUseProduct,
  StickerUse.secondHand => l10n.stkUseSecondHand,
  StickerUse.repair => l10n.stkUseRepair,
};

String _useSub(AppLocalizations l10n, StickerUse use) => switch (use) {
  StickerUse.product => l10n.stkUseProductSub,
  StickerUse.secondHand => l10n.stkUseSecondHandSub,
  StickerUse.repair => l10n.stkUseRepairSub,
};

class StickerKindsPage extends StatefulWidget {
  const StickerKindsPage({super.key, this.store});

  /// Given in tests; otherwise the app's [PrintLookStore].
  final PrintLookStore? store;

  @override
  State<StickerKindsPage> createState() => _StickerKindsPageState();
}

class _StickerKindsPageState extends State<StickerKindsPage> {
  ui.Image? _logo;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    _loadLogo();
  }

  Future<void> _loadLogo() async {
    SettingsRepository? settings;
    try {
      settings = context.read<SettingsRepository>();
    } on ProviderNotFoundException {
      return;
    }
    ui.Image? image;
    try {
      image = await decodeStickerLogo(await settings.loadLogo());
    } catch (_) {
      image = null;
    }
    if (!mounted) {
      image?.dispose();
      return;
    }
    setState(() => _logo = image);
  }

  @override
  void dispose() {
    _logo?.dispose();
    super.dispose();
  }

  PrintLookStore? _store(BuildContext context) {
    if (widget.store != null) return widget.store;
    try {
      return context.watch<PrintLookStore>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  String _shopName(BuildContext context) {
    try {
      final n = context.read<AuthState>().shopName ?? '';
      return n.isEmpty ? 'Your Shop' : n;
    } on ProviderNotFoundException {
      return 'Your Shop';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = _store(context);
    if (widget.store != null) {
      // A test's store is not in the tree: follow it here.
      return ListenableBuilder(
        listenable: widget.store!,
        builder: (context, _) => _list(context, l10n, store),
      );
    }
    return _list(context, l10n, store);
  }

  Widget _list(
    BuildContext context,
    AppLocalizations l10n,
    PrintLookStore? store,
  ) => ListView(
    key: const Key('stk-kinds'),
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      for (final use in StickerUse.values) ...[
        _card(context, l10n, store, use),
        const SizedBox(height: 10),
      ],
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: HelpButton(
          title: l10n.setLabelDesign,
          body: l10n.stkKindsHint,
          size: 20,
        ),
      ),
    ],
  );

  Widget _card(
    BuildContext context,
    AppLocalizations l10n,
    PrintLookStore? store,
    StickerUse use,
  ) {
    final layout =
        store?.sticker(use) ??
        (use == StickerUse.repair
            ? StickerLayout.standardRepair()
            : StickerLayout.standard());
    final saved = store?.stickerSavedAt(use);
    final data = StickerData.sampleFor(use)
        .forShop(shop: _shopName(context), date: DateTime.now());
    final size = '${_mm(layout.widthMm)} × ${_mm(layout.heightMm)} mm';
    final when = saved == null
        ? l10n.stkReadyDesign
        : l10n.stkSavedOn(DateFormat.MMMd(l10n.localeName).format(saved));
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: Key('stk-kind-${use.name}'),
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(stickerEditorPath(use)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 132,
                child: AspectRatio(
                  aspectRatio: layout.widthMm / layout.heightMm,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFDDE3D8)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CustomPaint(
                        painter: StickerPreviewPainter(
                          layout: layout,
                          data: data,
                          logo: _logo,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stickerUseName(l10n, use),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_useSub(l10n, use)} · $size',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      when,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Which of the four designs every print uses.
                    Text(
                      l10n.stkPrintsWith(
                        '${(store?.stickerPrimary(use) ?? 0) + 1}',
                      ),
                      key: Key('stk-kind-primary-${use.name}'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: GreenWhite.greenInk,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                SolarIconsOutline.altArrowRight,
                size: 18,
                color: Color(0xFF9AA39C),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _mm(double v) {
  final r = (v * 10).roundToDouble() / 10;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
}

/// A sticker drawn to fill its box, as it prints.
class StickerPreviewPainter extends CustomPainter {
  StickerPreviewPainter({required this.layout, required this.data, this.logo});

  final StickerLayout layout;
  final StickerData data;
  final ui.Image? logo;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / (layout.widthMm * kDot));
    paintSticker(canvas, layout, data, logo: logo);
    canvas.restore();
  }

  @override
  bool shouldRepaint(StickerPreviewPainter old) =>
      old.layout != layout || old.logo != logo;
}
