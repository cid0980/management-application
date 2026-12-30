import 'package:solar_icons/solar_icons.dart';

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'settings_look.dart';
import '../../widgets/page_top.dart';

import '../../widgets/field_help.dart';
import '../../theme/green_white.dart';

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

/// A5 for the job sheet and the payslip, A4 for the rest.
String paperSizeOf(PrintDoc d) =>
    d == PrintDoc.jobCard || d == PrintDoc.payslip ? 'A5' : 'A4';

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

/// Page one of a PDF as a picture, for a card elsewhere in Settings (Bill
/// and print details); null when the phone cannot draw it.
Future<Uint8List?> paperPagePicture(Future<Uint8List> pdf, {int dpi = 90}) =>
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
    return TwoInARow(
      children: [
        for (final d in PrintDoc.values)
          Semantics(
            button: true,
            child: Material(
              color: GreenWhite.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: GreenWhite.edge),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: Key('paper-${d.name}'),
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  useSafeArea: true,
                  useRootNavigator: true,
                  builder: (_) => _PaperDesigner(doc: d, store: store),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
                  child: Column(
                    children: [
                      PaperSketch(paperSizeOf(d)),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 24,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(paperName(l10n, d), style: kRowName),
                        ),
                      ),
                      Text(
                        designName(l10n, store.chosen(d)) +
                            (store.isEdited(d, store.chosen(d))
                                ? ' (${l10n.designChanged})'
                                : ''),
                        textAlign: TextAlign.center,
                        style: kRowSmall,
                      ),
                    ],
                  ),
                ),
              ),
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
                    color: selected
                        ? GreenWhite.greenInk
                        : AppTheme.borderSubtle,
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
              HelpTitle(
                text: l10n.designChange,
                style: Theme.of(context).textTheme.titleMedium,
                help: l10n.designThisPhone,
                size: 18,
                beside: true,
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
