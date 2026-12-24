/// PRINTING A STICKER: WHICH DESIGN, HOW MANY COPIES
///
/// Each sticker (product, second-hand phone, repair) has four designs, one
/// of them marked primary in Settings › Sticker label design (owner,
/// 2026-12-24: "default is primary one and we can choose the other three",
/// "need more than one print like copys"). Every page that prints a record's
/// sticker asks here first: the primary is already picked and one copy is
/// set, so Print straight away prints what it always did. Every copy carries
/// the same label number: copies never take new numbers.
///
/// [StickerDesignStrip] is the row of the four designs, shared with the
/// sticker editor so both show them the same way.
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../app/auth_state.dart';
import '../../data/print_server.dart';
import '../../data/printing/print_look_store.dart';
import '../../domain/printing/sticker_layout.dart';
import '../../l10n/l10n.dart';
import '../screens/settings/sticker_kinds.dart'
    show StickerPreviewPainter, stickerUseName;
import '../theme/app_theme.dart';
import '../theme/green_white.dart';
import 'input_sheet.dart';

/// The shop's name for the pictures, as the sticker pages show it.
String stickerShopName(BuildContext context) {
  try {
    final n = context.read<AuthState>().shopName ?? '';
    return n.isEmpty ? 'Your Shop' : n;
  } on ProviderNotFoundException {
    return 'Your Shop';
  }
}

/// Asks which design and how many copies before a record's sticker prints.
/// Null: the person closed the sheet, so nothing prints. A phone without the
/// shop's designs loaded (no [PrintLookStore]) prints the primary once,
/// without asking.
Future<LabelPrintChoice?> pickLabelPrint(
  BuildContext context,
  StickerUse use,
) async {
  PrintLookStore? store;
  try {
    store = context.read<PrintLookStore>();
  } on ProviderNotFoundException {
    return const LabelPrintChoice();
  }
  final shop = stickerShopName(context);
  return showInputSheet<LabelPrintChoice>(
    context: context,
    builder: (ctx) => LabelPrintSheet(store: store!, use: use, shopName: shop),
  );
}

/// The sheet [pickLabelPrint] opens.
class LabelPrintSheet extends StatefulWidget {
  const LabelPrintSheet({
    super.key,
    required this.store,
    required this.use,
    this.shopName = 'Your Shop',
  });

  final PrintLookStore store;
  final StickerUse use;
  final String shopName;

  @override
  State<LabelPrintSheet> createState() => _LabelPrintSheetState();
}

class _LabelPrintSheetState extends State<LabelPrintSheet> {
  late int _design = widget.store.stickerPrimary(widget.use);
  int _copies = 1;

  void _step(int by) => setState(
    () => _copies = (_copies + by).clamp(1, LabelPrintChoice.maxCopies),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.stkPrintSheetTitle),
      subtitle: stickerUseName(l10n, widget.use),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetHeading(l10n.stkDesigns),
          ListenableBuilder(
            listenable: widget.store,
            builder: (context, _) => StickerDesignStrip(
              store: widget.store,
              use: widget.use,
              picked: _design,
              shopName: widget.shopName,
              keyPrefix: 'lp-design',
              onPicked: (i) => setState(() => _design = i),
            ),
          ),
          const SizedBox(height: 18),
          _SheetHeading(l10n.stkCopies),
          Row(
            children: [
              _RoundStep(
                key: const Key('lp-copies-less'),
                icon: SolarIconsOutline.minusCircle,
                tip: l10n.stkOneLess,
                onTap: _copies > 1 ? () => _step(-1) : null,
              ),
              SizedBox(
                width: 56,
                child: Text(
                  '$_copies',
                  key: const Key('lp-copies'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _RoundStep(
                key: const Key('lp-copies-more'),
                icon: SolarIconsOutline.addCircle,
                tip: l10n.stkOneMore,
                onTap: _copies < LabelPrintChoice.maxCopies
                    ? () => _step(1)
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _copies == 1
                      ? l10n.stkOneCopy
                      : l10n.stkManyCopies('$_copies'),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('lp-cancel'),
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton.icon(
          key: const Key('lp-print'),
          onPressed: () => Navigator.pop(
            context,
            LabelPrintChoice(design: _design, copies: _copies),
          ),
          icon: const Icon(SolarIconsOutline.printer, size: 20),
          label: Text(l10n.stkPrintButton),
        ),
      ],
    );
  }
}

class _SheetHeading extends StatelessWidget {
  const _SheetHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
    child: Text(
      text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
  );
}

/// A round − or + of 48, an easy thumb target.
class _RoundStep extends StatelessWidget {
  const _RoundStep({
    super.key,
    required this.icon,
    required this.tip,
    required this.onTap,
  });

  final IconData icon;
  final String tip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IconButton.outlined(
    tooltip: tip,
    onPressed: onTap,
    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
    icon: Icon(icon, size: 22),
  );
}

/// The four designs of [use]'s sticker in one row that slides sideways,
/// each a small picture as it prints, the picked one outlined in green and
/// the primary marked.
class StickerDesignStrip extends StatelessWidget {
  const StickerDesignStrip({
    super.key,
    required this.store,
    required this.use,
    required this.picked,
    required this.onPicked,
    this.shopName = 'Your Shop',
    this.keyPrefix = 'stk-design',
    this.drafts = const {},
  });

  final PrintLookStore store;
  final StickerUse use;
  final int picked;
  final ValueChanged<int> onPicked;
  final String shopName;

  /// Each tile's key is '$keyPrefix-0' to '$keyPrefix-3'.
  final String keyPrefix;

  /// Pictures to show in place of the saved ones (the editor's unsaved
  /// changes), by design.
  final Map<int, StickerLayout> drafts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary = store.stickerPrimary(use);
    final data = StickerData.sampleFor(
      use,
    ).forShop(shop: shopName, date: DateTime.now());
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < kStickerDesigns; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _DesignTile(
              key: Key('$keyPrefix-$i'),
              layout: drafts[i] ?? store.stickerDesign(use, i),
              data: data,
              name: l10n.stkDesignN('${i + 1}'),
              primary: i == primary ? l10n.stkPrimary : null,
              on: i == picked,
              onTap: () => onPicked(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _DesignTile extends StatelessWidget {
  const _DesignTile({
    super.key,
    required this.layout,
    required this.data,
    required this.name,
    required this.primary,
    required this.on,
    required this.onTap,
  });

  final StickerLayout layout;
  final StickerData data;
  final String name;

  /// The "Primary" mark, on the primary design only.
  final String? primary;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    button: true,
    label: primary == null ? name : '$name, $primary',
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: on ? GreenWhite.green : GreenWhite.line,
          width: on ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: SizedBox(
            width: 92,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 56,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: layout.widthMm / layout.heightMm,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFDDE3D8)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: CustomPaint(
                            painter: StickerPreviewPainter(
                              layout: layout,
                              data: data,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                // Same height with or without the mark, so the row lines up.
                SizedBox(
                  height: 18,
                  child: primary == null
                      ? null
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: GreenWhite.soft,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            primary!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: GreenWhite.greenInk,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
