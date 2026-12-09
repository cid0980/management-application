import 'package:solar_icons/solar_icons.dart';

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../../data/printing/documents.dart';
import '../../../data/printing/print_look_store.dart';
import '../../../data/printing/print_samples.dart';
import '../../../domain/printing/label_design.dart';
import '../../../domain/printing/print_look.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../printing/pdf_preview.dart';
import '../../printing/print_sheet.dart';
import '../../theme/app_theme.dart';
import '../../widgets/info_box.dart';
import '../../widgets/shop_ui.dart';

/// PAPER DESIGNS (Settings > Printing)
///
/// Each paper the shop prints has four ready designs, each shown with
/// example details. The owner taps one to use it and may change it a little.
/// Everything chosen here stays on THIS phone (see [PrintLookStore]).

String paperName(AppLocalizations l10n, PrintDoc d) => switch (d) {
  PrintDoc.bill => l10n.paperBill,
  PrintDoc.jobCard => l10n.paperJobCard,
  PrintDoc.finalBill => l10n.paperFinalBill,
  PrintDoc.declaration => l10n.paperDeclaration,
  PrintDoc.payslip => l10n.paperPayslip,
};

String designName(AppLocalizations l10n, int i) => switch (i) {
  1 => l10n.designModern,
  2 => l10n.designCompact,
  3 => l10n.designPlain,
  _ => l10n.designClassic,
};

String labelDesignName(AppLocalizations l10n, int i) => switch (i) {
  1 => l10n.labelDesignBigPrice,
  2 => l10n.labelDesignBarcode,
  3 => l10n.labelDesignNamePrice,
  _ => l10n.labelDesignStandard,
};

String labelPartName(AppLocalizations l10n, LabelPart p) => switch (p) {
  LabelPart.shop => l10n.labelPartShop,
  LabelPart.title => l10n.labelPartTitle,
  LabelPart.subtitle => l10n.labelPartSubtitle,
  LabelPart.barcode => l10n.labelPartBarcode,
  LabelPart.number => l10n.labelPartNumber,
  LabelPart.price => l10n.labelPartPrice,
};

/// The store, or a private one when the app did not provide it (a test).
PrintLookStore _storeOf(BuildContext context, PrintLookStore? fallback) {
  try {
    return context.watch<PrintLookStore>();
  } on ProviderNotFoundException {
    return fallback!;
  }
}

/// A picture of page one of a PDF, or null when the phone cannot draw it.
/// Tried once per look; the picture is a preview only.
Future<Uint8List?> _pagePicture(Future<Uint8List> pdf, {int dpi = 110}) =>
    pagePictureOf(pdf, dpi);

/// How a PDF becomes a picture. The phone's own drawing in the app; a test
/// puts its own here (the test machine has no PDF drawing).
@visibleForTesting
Future<Uint8List?> Function(Future<Uint8List> pdf, int dpi) pagePictureOf =
    _rasterPage;

Future<Uint8List?> _rasterPage(Future<Uint8List> pdf, int dpi) async {
  try {
    final bytes = await pdf;
    await for (final page in Printing.raster(
      bytes,
      pages: [0],
      dpi: dpi.toDouble(),
    )) {
      return await page.toPng();
    }
  } catch (_) {
    // No preview on this phone: the card still works.
  }
  return null;
}

class _Picture extends StatelessWidget {
  const _Picture({
    required this.future,
    required this.aspect,
    this.onZoom,
    this.zoomKey,
  });

  final Future<Uint8List?> future;
  final double aspect;

  /// Opens the page full screen. Null: no zoom button.
  final VoidCallback? onZoom;
  final Key? zoomKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AspectRatio(
      aspectRatio: aspect,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            child: FutureBuilder<Uint8List?>(
              future: future,
              builder: (_, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }
                final png = snap.data;
                if (png == null) {
                  return Center(
                    child: Text(
                      l10n.designNoPreview,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }
                return Image.memory(
                  png,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                );
              },
            ),
          ),
          if (onZoom != null)
            Positioned(
              right: 2,
              bottom: 2,
              child: IconButton.filledTonal(
                key: zoomKey,
                tooltip: l10n.previewButton,
                visualDensity: VisualDensity.compact,
                onPressed: onZoom,
                icon: const Icon(SolarIconsOutline.magnifierZoomIn),
              ),
            ),
        ],
      ),
    );
  }
}

/// The list of papers on the Settings page.
class PapersSection extends StatefulWidget {
  const PapersSection({super.key});

  @override
  State<PapersSection> createState() => _PapersSectionState();
}

class _PapersSectionState extends State<PapersSection> {
  final _fallback = PrintLookStore();

  @override
  void dispose() {
    _fallback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = _storeOf(context, _fallback);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        InfoBox(
          title: l10n.setWhatIsThis,
          body: l10n.setPapersSubLong,
          extra: l10n.designThisPhone,
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              for (final d in PrintDoc.values)
                ListTile(
                  key: Key('paper-${d.name}'),
                  title: Text(paperName(l10n, d)),
                  subtitle: Text(
                    designName(l10n, store.chosen(d)) +
                        (store.isEdited(d, store.chosen(d))
                            ? ' (${l10n.designChanged})'
                            : ''),
                  ),
                  trailing: const Icon(SolarIconsOutline.altArrowRight),
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    useRootNavigator: true,
                    builder: (_) => _PaperDesigner(doc: d, store: store),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaperDesigner extends StatefulWidget {
  const _PaperDesigner({required this.doc, required this.store});

  final PrintDoc doc;
  final PrintLookStore store;

  @override
  State<_PaperDesigner> createState() => _PaperDesignerState();
}

class _PaperDesignerState extends State<_PaperDesigner> {
  ShopHeader? _header;
  final Map<String, Future<Uint8List?>> _pictures = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final header = await loadShopHeader(context, null);
      if (mounted) setState(() => _header = header);
    });
  }

  Future<Uint8List?> _picture(int index, PrintLook look) {
    final header = _header;
    // Still loading the shop's name: wait (the card shows its spinner).
    if (header == null) return Completer<Uint8List?>().future;
    return _pictures.putIfAbsent(
      '$index-${look.hashCode}',
      () =>
          _pagePicture(samplePaperPdf(widget.doc, header.copyWith(look: look))),
    );
  }

  /// The example paper of design [index], full screen.
  void _preview(int index, PrintLook look) {
    final header = _header;
    if (header == null) return;
    showPdfPreview(
      context,
      title:
          '${paperName(context.l10n, widget.doc)} - '
          '${designName(context.l10n, index)}',
      pdf: samplePaperPdf(widget.doc, header.copyWith(look: look)),
    );
  }

  PrintDoc get doc => widget.doc;
  PrintLookStore get store => widget.store;

  Future<void> _edit(PrintLook Function(PrintLook) change) async {
    final i = store.chosen(doc);
    await store.save(doc, i, change(store.lookOf(doc, i)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final chosen = store.chosen(doc);
        final look = store.lookOf(doc, chosen);
        final keepsTerms =
            doc == PrintDoc.bill ||
            doc == PrintDoc.jobCard ||
            doc == PrintDoc.finalBill;
        Widget card(int i) {
          final selected = i == chosen;
          final theirs = store.lookOf(doc, i);
          return Expanded(
            child: InkWell(
              key: Key('design-pick-$i'),
              onTap: () => store.choose(doc, i),
              child: Container(
                margin: const EdgeInsets.all(4),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: selected ? AppTheme.primary : AppTheme.borderSubtle,
                    width: selected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _Picture(
                      future: _picture(i, theirs),
                      aspect: 0.72,
                      zoomKey: Key('design-zoom-$i'),
                      onZoom: () => _preview(i, theirs),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (selected)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child: Icon(SolarIconsBold.checkCircle, size: 16),
                          ),
                        Flexible(
                          child: Text(
                            designName(l10n, i),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    if (selected)
                      Text(
                        l10n.designInUse,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ),
          );
        }

        Widget swatch(int rgb) {
          final on = look.accent == rgb;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: InkWell(
              key: Key('design-colour-${rgb.toRadixString(16)}'),
              customBorder: const CircleBorder(),
              onTap: () => _edit((l) => l.copyWith(accent: rgb)),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Color(0xFF000000 | rgb),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: on ? Colors.black : Colors.black26,
                    width: on ? 3 : 1,
                  ),
                ),
                child: on
                    ? const Icon(
                        SolarIconsOutline.checkCircle,
                        color: Colors.white,
                        size: 18,
                      )
                    : null,
              ),
            ),
          );
        }

        Widget toggle(
          String key,
          String label,
          bool value,
          PrintLook Function(PrintLook, bool) set,
        ) => SwitchListTile(
          key: Key(key),
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: value,
          onChanged: (v) => _edit((l) => set(l, v)),
        );

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                paperName(l10n, doc),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(l10n.designPick),
              const SizedBox(height: 8),
              Row(children: [card(0), card(1)]),
              Row(children: [card(2), card(3)]),
              const SizedBox(height: 16),
              Text(
                l10n.designChange,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                l10n.designThisPhone,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Text(l10n.designColour),
              const SizedBox(height: 6),
              Row(children: [for (final c in kPrintColours) swatch(c)]),
              const SizedBox(height: 14),
              Text(l10n.designTop),
              const SizedBox(height: 6),
              ChoiceRow<HeaderStyle>(
                values: HeaderStyle.values,
                selected: look.header,
                labelOf: (h) => switch (h) {
                  HeaderStyle.classic => l10n.designTopClassic,
                  HeaderStyle.band => l10n.designTopBand,
                  HeaderStyle.centered => l10n.designTopCentered,
                  HeaderStyle.simple => l10n.designTopSimple,
                },
                keyOf: (h) => Key('design-top-${h.name}'),
                onPicked: (h) => _edit((l) => l.copyWith(header: h)),
              ),
              const SizedBox(height: 14),
              Text(l10n.designMargin),
              const SizedBox(height: 6),
              ChoiceRow<PageMargin>(
                values: PageMargin.values,
                selected: look.margin,
                labelOf: (m) => switch (m) {
                  PageMargin.tight => l10n.marginTight,
                  PageMargin.normal => l10n.marginNormal,
                  PageMargin.wide => l10n.marginWide,
                },
                keyOf: (m) => Key('design-margin-${m.name}'),
                onPicked: (m) => _edit((l) => l.copyWith(margin: m)),
              ),
              const SizedBox(height: 8),
              toggle(
                'design-logo',
                l10n.designShowLogo,
                look.showLogo,
                (l, v) => l.copyWith(showLogo: v),
              ),
              if (keepsTerms)
                toggle(
                  'design-terms',
                  l10n.designShowTerms,
                  look.showTerms,
                  (l, v) => l.copyWith(showTerms: v),
                ),
              toggle(
                'design-watermark',
                l10n.designShowWatermark,
                look.showWatermark,
                (l, v) => l.copyWith(showWatermark: v),
              ),
              toggle(
                'design-shaded',
                l10n.designShaded,
                look.shaded,
                (l, v) => l.copyWith(shaded: v),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('design-preview'),
                onPressed: () => _preview(chosen, look),
                icon: const Icon(SolarIconsOutline.magnifierZoomIn),
                label: Text(l10n.previewButton),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('design-reset'),
                      onPressed: store.isEdited(doc, chosen)
                          ? () => store.reset(doc, chosen)
                          : null,
                      child: Text(l10n.designReset),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      key: const Key('design-sample'),
                      onPressed: () => showPrintSheet(
                        context,
                        paper: doc,
                        title: paperName(l10n, doc),
                        fileName: 'sample-${doc.name}',
                        build: (shop, _) => samplePaperPdf(doc, shop),
                      ),
                      child: Text(l10n.designSample),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// THE STICKER LABEL DESIGNER (Settings > Printing)
class LabelDesignSection extends StatefulWidget {
  const LabelDesignSection({super.key});

  @override
  State<LabelDesignSection> createState() => _LabelDesignSectionState();
}

class _LabelDesignSectionState extends State<LabelDesignSection> {
  final _fallback = PrintLookStore();
  final Map<String, Future<Uint8List?>> _pictures = {};

  @override
  void dispose() {
    _fallback.dispose();
    super.dispose();
  }

  Future<Uint8List> _sample(LabelDesign d, String shopName) => buildLabelPdf(
    number: 100245,
    title: 'Samsung A54 6/128',
    subtitle: 'Good condition',
    price: 18500,
    design: d,
    shopName: shopName.isEmpty ? 'Your Shop' : shopName,
  );

  Future<Uint8List?> _picture(LabelDesign d) =>
      _pictures.putIfAbsent(jsonKey(d), () => _pagePicture(_sample(d, '')));

  String jsonKey(LabelDesign d) => d.toMap().toString();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = _storeOf(context, _fallback);
    final chosen = store.labelChosen();
    final design = store.labelOf(chosen);
    final (w, h) = design.millimetres;

    Future<void> edit(LabelDesign Function(LabelDesign) change) =>
        store.saveLabel(chosen, change(design));

    Widget part(LabelPart p, int index) {
      final fixed = p == LabelPart.number;
      final on = fixed || design.shown.contains(p);
      return Row(
        key: Key('label-part-${p.name}'),
        children: [
          Expanded(
            child: SwitchListTile(
              key: Key('label-show-${p.name}'),
              contentPadding: EdgeInsets.zero,
              title: Text(labelPartName(l10n, p)),
              value: on,
              onChanged: fixed ? null : (_) => edit((d) => d.toggled(p)),
            ),
          ),
          IconButton(
            key: Key('label-up-${p.name}'),
            tooltip: l10n.labelMoveUp,
            onPressed: index == 0 ? null : () => edit((d) => d.moved(p, -1)),
            icon: const Icon(SolarIconsOutline.altArrowUp),
          ),
          IconButton(
            key: Key('label-down-${p.name}'),
            tooltip: l10n.labelMoveDown,
            onPressed: index == design.order.length - 1
                ? null
                : () => edit((d) => d.moved(p, 1)),
            icon: const Icon(SolarIconsOutline.altArrowDown),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        InfoBox(
          title: l10n.setWhatIsThis,
          body: l10n.setLabelDesignSubLong,
          extra: l10n.designThisPhone,
        ),
        const SizedBox(height: 16),
        ChoiceRow<int>(
          values: const [0, 1, 2, 3],
          selected: chosen,
          labelOf: (i) => labelDesignName(l10n, i),
          keyOf: (i) => Key('label-design-$i'),
          onPicked: store.chooseLabel,
        ),
        const SizedBox(height: 14),
        Center(
          child: SizedBox(
            width: 220,
            child: _Picture(
              future: _picture(design),
              aspect: w / h,
              zoomKey: const Key('label-zoom'),
              onZoom: () => showPdfPreview(
                context,
                title: l10n.setLabelDesign,
                pdf: _sample(design, ''),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(l10n.labelParts, style: Theme.of(context).textTheme.titleMedium),
        for (var i = 0; i < design.order.length; i++) part(design.order[i], i),
        const SizedBox(height: 8),
        SwitchListTile(
          key: const Key('label-big'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.labelBigText),
          value: design.bigText,
          onChanged: (v) => edit((d) => d.copyWith(bigText: v)),
        ),
        const SizedBox(height: 8),
        Text(l10n.labelSizeTitle),
        const SizedBox(height: 6),
        ChoiceRow<int>(
          values: [for (var i = 0; i < kLabelSizes.length; i++) i],
          selected: design.size,
          labelOf: (i) => '${kLabelSizes[i].$1} x ${kLabelSizes[i].$2} mm',
          keyOf: (i) => Key('label-size-$i'),
          onPicked: (i) => edit((d) => d.copyWith(size: i)),
        ),
        const SizedBox(height: 4),
        Text(l10n.labelSizeNote, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const Key('label-reset'),
                onPressed: store.labelEdited(chosen)
                    ? () => store.resetLabel(chosen)
                    : null,
                child: Text(l10n.designReset),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                key: const Key('label-sample'),
                onPressed: () => showPrintSheet(
                  context,
                  title: l10n.setLabelDesign,
                  fileName: 'sample-label',
                  build: (shop, _) => _sample(design, shop.name),
                ),
                child: Text(l10n.designSample),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
