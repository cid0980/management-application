/// SETTINGS > BILL AND PRINT DETAILS: ONE CARD PER PAPER
///
/// Laid out like Settings › Sticker label design (owner, 2026-12-22: "a
/// redesign like this sticker ... each need preview, not everything at
/// once"). A card for the parts every paper shares (logo, business hours,
/// watermark), then one card for each paper the shop prints, each with a
/// small picture of its first page as it prints today. Tapping a card opens
/// that paper ([PaperEditorPage]): its words shown where they print, each
/// one changed in place, kept only on Save.
///
/// The words are stored exactly as before (`PrintDetails` in the shop's
/// settings), so wording saved on the old page carries over.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../data/printing/documents.dart';
import '../../../data/printing/print_look_store.dart';
import '../../../data/printing/print_samples.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/printing/print_look.dart';
import '../../../domain/settings/print_details.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../printing/print_sheet.dart';
import '../../theme/app_theme.dart';
import '../../theme/green_white.dart';
import '../../widgets/empty_state.dart';
import 'paper_editor.dart' show openPaperEditor;
import 'print_designs.dart' show paperName, paperPagePicture;

/// What a card on the list opens: the shared parts, or one paper.
enum PaperKind { shared, bill, jobCard, finalBill, declaration, payslip }

extension PaperKindDoc on PaperKind {
  /// The paper this is, or null for the shared parts.
  PrintDoc? get doc => switch (this) {
    PaperKind.shared => null,
    PaperKind.bill => PrintDoc.bill,
    PaperKind.jobCard => PrintDoc.jobCard,
    PaperKind.finalBill => PrintDoc.finalBill,
    PaperKind.declaration => PrintDoc.declaration,
    PaperKind.payslip => PrintDoc.payslip,
  };

  /// A5 for the job sheet and the payslip, A4 for the rest.
  String get size =>
      this == PaperKind.jobCard || this == PaperKind.payslip ? 'A5' : 'A4';
}

String paperKindName(AppLocalizations l10n, PaperKind kind) =>
    kind.doc == null ? l10n.pprShared : paperName(l10n, kind.doc!);

String paperKindSub(AppLocalizations l10n, PaperKind kind) => switch (kind) {
  PaperKind.shared => l10n.pprSharedSub,
  PaperKind.bill => l10n.pprBillSub,
  PaperKind.jobCard => l10n.pprJobCardSub,
  PaperKind.finalBill => l10n.pprFinalBillSub,
  PaperKind.declaration => l10n.pprDeclarationSub,
  PaperKind.payslip => l10n.pprPayslipSub,
};

/// Whether [kind]'s own words differ from the standard in [d].
bool paperHasOwnWording(PaperKind kind, PrintDetails d) => switch (kind) {
  PaperKind.shared =>
    d.hours.trim().isNotEmpty ||
        d.watermark.trim().isNotEmpty ||
        !d.showWatermark,
  PaperKind.bill =>
    d.invoiceTerms != null || d.footer.trim().isNotEmpty,
  PaperKind.jobCard =>
    d.serviceTerms != null || d.technicianLabel.trim().isNotEmpty,
  PaperKind.finalBill =>
    d.warrantyText.trim().isNotEmpty || d.footer.trim().isNotEmpty,
  PaperKind.declaration => d.purchaseTerms != null,
  PaperKind.payslip => false,
};

/// One plain sentence under a card, worked out from the shop's settings
/// (owner, 2026-12-22: the app talks to the shop in short sentences, made
/// from its own data by fixed rules).
String paperSays(
  AppLocalizations l10n,
  PaperKind kind,
  PrintDetails d, {
  required bool hasLogo,
}) {
  final own = paperHasOwnWording(kind, d);
  return switch (kind) {
    PaperKind.shared => hasLogo ? l10n.pprSaysShared : l10n.pprSaysNoLogo,
    PaperKind.bill => own ? l10n.pprSaysBillOwn : l10n.pprSaysBillStd,
    PaperKind.jobCard => own ? l10n.pprSaysJobOwn : l10n.pprSaysJobStd,
    PaperKind.finalBill => own ? l10n.pprSaysFinalOwn : l10n.pprSaysFinalStd,
    PaperKind.declaration => own ? l10n.pprSaysDeclOwn : l10n.pprSaysDeclStd,
    PaperKind.payslip => l10n.pprSaysPayslip,
  };
}

/// The shop's header for the list's pictures. Outside the app (a test)
/// there is no signed-in shop: a made-up name is enough for a picture.
Future<ShopHeader> paperHeader(BuildContext context, PrintDoc? doc) async {
  try {
    context.read<AuthState>();
  } on ProviderNotFoundException {
    PrintDetails details = const PrintDetails();
    try {
      details = context.read<SettingsRepository>().settings.printDetails;
    } on ProviderNotFoundException {
      details = const PrintDetails();
    }
    return ShopHeader(name: 'Your Shop', details: details);
  }
  return loadShopHeader(context, doc);
}

class PaperKindsPage extends StatefulWidget {
  const PaperKindsPage({super.key});

  @override
  State<PaperKindsPage> createState() => _PaperKindsPageState();
}

class _PaperKindsPageState extends State<PaperKindsPage> {
  /// The pictures, drawn once per set of words (and redrawn when the words
  /// or a paper's design change).
  final Map<String, Future<Uint8List?>> _pictures = {};
  ShopHeader? _header;
  Uint8List? _logo;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadHeader());
  }

  Future<void> _loadHeader() async {
    if (!mounted) return;
    ShopHeader header;
    try {
      header = await paperHeader(context, null);
    } catch (_) {
      header = const ShopHeader(name: 'Your Shop');
    }
    if (!mounted) return;
    setState(() {
      _header = header;
      _logo = header.logo;
    });
  }

  PrintLookStore? _store(BuildContext context) {
    try {
      return context.watch<PrintLookStore>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<Uint8List?> _picture(PrintDoc doc, PrintDetails details, PrintLook look) {
    final header = _header;
    // Still loading the shop's name: the card shows its spinner.
    if (header == null) return Completer<Uint8List?>().future;
    final key = '${doc.name}-${details.toMap()}-${look.hashCode}-${_logo?.length}';
    return _pictures.putIfAbsent(
      key,
      () => paperPagePicture(
        samplePaperPdf(
          doc,
          header.copyWith(details: details, look: look, logo: _logo),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repo = context.watch<SettingsRepository>();
    if (repo.error != null) {
      return ErrorState(
        title: l10n.settingsCouldNotLoad,
        detail: repo.error!,
        onRetry: repo.load,
      );
    }
    final details = repo.settings.printDetails;
    final store = _store(context);
    return ListView(
      key: const Key('ppr-kinds'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        for (final kind in PaperKind.values) ...[
          _card(context, l10n, kind, details, store),
          const SizedBox(height: 10),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 2, 4, 0),
          child: Text(
            '${l10n.pprListHint} ${l10n.printEnglishNote}',
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
        ),
      ],
    );
  }

  Widget _card(
    BuildContext context,
    AppLocalizations l10n,
    PaperKind kind,
    PrintDetails details,
    PrintLookStore? store,
  ) {
    final doc = kind.doc;
    final status = paperSays(
      l10n,
      kind,
      details,
      hasLogo: _logo != null,
    );
    final sub = doc == null
        ? paperKindSub(l10n, kind)
        : '${paperKindSub(l10n, kind)} · ${kind.size}';
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        key: Key('ppr-kind-${kind.name}'),
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await openPaperEditor(context, kind);
          // The logo may have changed there.
          _loadHeader();
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 96,
                child: doc == null
                    ? _SharedThumb(logo: _logo, details: details)
                    : _PageThumb(
                        future: _picture(
                          doc,
                          details,
                          store?.current(doc) ?? const PrintLook(),
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      paperKindName(l10n, kind),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      sub,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status,
                      key: Key('ppr-status-${kind.name}'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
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

/// The first page of a paper, small, as it prints.
class _PageThumb extends StatelessWidget {
  const _PageThumb({required this.future});

  final Future<Uint8List?> future;

  @override
  Widget build(BuildContext context) => AspectRatio(
    // A4 and A5 are the same shape.
    aspectRatio: 1 / 1.414,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFDDE3D8)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: FutureBuilder<Uint8List?>(
          future: future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            }
            final png = snap.data;
            if (png == null) return const _MiniPage();
            return Image.memory(
              png,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            );
          },
        ),
      ),
    ),
  );
}

/// A plain drawing of a page, for a phone that cannot draw the real one.
class _MiniPage extends StatelessWidget {
  const _MiniPage();

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, {double h = 3, Color c = const Color(0xFFE3E6E3)}) =>
        Container(
          width: w,
          height: h,
          margin: const EdgeInsets.only(bottom: 4),
          color: c,
        );
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          bar(44, h: 5, c: GreenWhite.greenInk),
          bar(60),
          const SizedBox(height: 6),
          for (var i = 0; i < 6; i++) bar(i.isEven ? 70 : 56),
        ],
      ),
    );
  }
}

/// The shared parts: the top of a page with the logo and the hours.
class _SharedThumb extends StatelessWidget {
  const _SharedThumb({required this.logo, required this.details});

  final Uint8List? logo;
  final PrintDetails details;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1 / 1.414,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFDDE3D8)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (details.showWatermark)
              Center(
                child: Transform.rotate(
                  angle: -0.785,
                  child: const Text(
                    'SHOP',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0x14000000),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFDDE3D8)),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: logo == null
                            ? const Icon(
                                SolarIconsOutline.gallery,
                                size: 12,
                                color: Color(0xFF9AA39C),
                              )
                            : Image.memory(
                                logo!,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 4,
                              color: GreenWhite.greenInk,
                            ),
                            const SizedBox(height: 3),
                            Container(
                              height: 2.5,
                              width: 30,
                              color: const Color(0xFFE3E6E3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Container(height: 1.5, color: GreenWhite.greenInk),
                  const SizedBox(height: 4),
                  Text(
                    details.hours.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 7,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
