/// ONE PAPER, ITS WORDS WHERE THEY PRINT
///
/// Opened from Settings › Bill and print details ([PaperKindsPage]). The
/// paper is drawn as it prints, in outline: the shop's name, the paper's
/// title and the parts filled in when it is printed are grey, and each part
/// the shop words itself (the logo, the business hours, the terms, the
/// warranty, the footer, the technician's title, the seller's declaration,
/// the watermark) sits in a green box where it prints. Tapping a box opens
/// it from the bottom to change it; the paper shows the new words at once.
///
/// Nothing is stored until Save. Back, the arrow at the top and the phone's
/// own Back ask "Leave without saving?" once something was changed, so a
/// slip of the thumb loses nothing (owner, 2026-12-22: "proper save and
/// don't accidentally close things").
///
/// Saving writes only what was changed here onto the shop's latest
/// settings, in the same fields the old one-page form wrote, so another
/// paper's wording (or another phone's change to it) is kept. The logo is
/// a picture of its own and, as before, is saved the moment it is chosen.
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../data/logo_picker.dart';
import '../../../data/printing/documents.dart';
import '../../../data/printing/print_samples.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/printing/print_look.dart';
import '../../../domain/settings/print_details.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../printing/print_sheet.dart';
import '../../theme/app_theme.dart';
import '../../theme/green_white.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/page_buttons.dart';
import 'paper_kinds.dart';
import 'print_designs.dart' show paperName;

/// Opens [kind]'s paper over the app, with its own Back that asks first.
Future<void> openPaperEditor(BuildContext context, PaperKind kind) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(builder: (_) => PaperEditorPage(kind: kind)),
    );

/// The words a paper can carry, as they are shown and typed.
@immutable
class PaperWords {
  const PaperWords({
    this.hours = '',
    this.watermark = '',
    this.showWatermark = true,
    this.footer = '',
    this.tech = '',
    this.warranty = kStandardRepairWarranty,
    this.invoice = '',
    this.service = '',
    this.purchase = '',
  });

  /// What [d] says. Lists and the warranty show their standard words when
  /// none of the shop's own are saved, as the old form's boxes did.
  factory PaperWords.of(PrintDetails d) => PaperWords(
    hours: d.hours,
    watermark: d.watermark,
    showWatermark: d.showWatermark,
    footer: d.footer,
    tech: d.technicianLabel,
    warranty: d.warranty,
    invoice: d.invoiceLines.join('\n'),
    service: d.serviceLines.join('\n'),
    purchase: d.purchaseLines.join('\n'),
  );

  final String hours;
  final String watermark;
  final bool showWatermark;
  final String footer;
  final String tech;
  final String warranty;
  final String invoice;
  final String service;
  final String purchase;

  PaperWords copyWith({
    String? hours,
    String? watermark,
    bool? showWatermark,
    String? footer,
    String? tech,
    String? warranty,
    String? invoice,
    String? service,
    String? purchase,
  }) => PaperWords(
    hours: hours ?? this.hours,
    watermark: watermark ?? this.watermark,
    showWatermark: showWatermark ?? this.showWatermark,
    footer: footer ?? this.footer,
    tech: tech ?? this.tech,
    warranty: warranty ?? this.warranty,
    invoice: invoice ?? this.invoice,
    service: service ?? this.service,
    purchase: purchase ?? this.purchase,
  );

  /// A terms box: equal to the standard lines is "standard" (null), anything
  /// else is the lines written (an empty box is "none").
  static List<String>? termsFrom(String text, List<String> standard) {
    final lines = PrintDetails.linesOf(text);
    if (lines.length == standard.length &&
        [for (var i = 0; i < lines.length; i++) lines[i] == standard[i]]
            .every((same) => same)) {
      return null;
    }
    return lines;
  }

  /// [base] with what was changed since [opened] put in: the fields left
  /// alone keep [base]'s value, so a change saved meanwhile (another paper,
  /// another phone) is not written over.
  PrintDetails onto(PrintDetails base, PaperWords opened) {
    final warrantyTyped = warranty.trim() == kStandardRepairWarranty
        ? ''
        : warranty.trim();
    return PrintDetails(
      hours: hours != opened.hours ? hours.trim() : base.hours,
      watermark: watermark != opened.watermark
          ? watermark.trim()
          : base.watermark,
      showWatermark: showWatermark != opened.showWatermark
          ? showWatermark
          : base.showWatermark,
      footer: footer != opened.footer ? footer.trim() : base.footer,
      technicianLabel: tech != opened.tech ? tech.trim() : base.technicianLabel,
      warrantyText: warranty != opened.warranty
          ? warrantyTyped
          : base.warrantyText,
      invoiceTerms: invoice != opened.invoice
          ? termsFrom(invoice, kStandardInvoiceTerms)
          : base.invoiceTerms,
      serviceTerms: service != opened.service
          ? termsFrom(service, kStandardServiceTerms)
          : base.serviceTerms,
      purchaseTerms: purchase != opened.purchase
          ? termsFrom(purchase, kStandardPurchaseTerms)
          : base.purchaseTerms,
    );
  }

  List<Object> get _all => [
    hours,
    watermark,
    showWatermark,
    footer,
    tech,
    warranty,
    invoice,
    service,
    purchase,
  ];

  @override
  bool operator ==(Object other) {
    if (other is! PaperWords) return false;
    final a = _all, b = other._all;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_all);
}

class PaperEditorPage extends StatefulWidget {
  const PaperEditorPage({super.key, required this.kind});

  final PaperKind kind;

  @override
  State<PaperEditorPage> createState() => _PaperEditorPageState();
}

class _PaperEditorPageState extends State<PaperEditorPage> {
  late final SettingsRepository _repo = context.read<SettingsRepository>();
  late PaperWords _opened;
  late PaperWords _words;
  ShopHeader? _header;
  Uint8List? _logo;
  bool _logoLoading = true;
  bool _logoBusy = false;
  bool _saving = false;

  /// Set once the owner chose to throw the changes away: Back may go.
  bool _leaving = false;

  PaperKind get kind => widget.kind;
  bool get _dirty => _words != _opened;

  @override
  void initState() {
    super.initState();
    _opened = PaperWords.of(_repo.settings.printDetails);
    _words = _opened;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadShop());
  }

  Future<void> _loadShop() async {
    if (!mounted) return;
    ShopHeader header;
    try {
      header = await paperHeader(context, kind.doc);
    } catch (_) {
      header = const ShopHeader(name: 'Your Shop');
    }
    Uint8List? logo = header.logo;
    if (logo == null) {
      try {
        logo = await _repo.loadLogo();
      } catch (_) {
        logo = null;
      }
    }
    if (!mounted) return;
    setState(() {
      _header = header;
      _logo = logo;
      _logoLoading = false;
    });
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void _set(PaperWords next) => setState(() => _words = next);

  String get _shopName {
    final n = _header?.name.trim() ?? '';
    return n.isEmpty ? 'Your Shop' : n;
  }

  /// What the paper prints with the words on screen, saved or not.
  PrintDetails get _draft => _words.onto(_repo.settings.printDetails, _opened);

  // ------------------------------------------------------------------ save

  Future<void> _save() async {
    if (_saving || !_dirty) return;
    final l10n = context.l10n;
    setState(() => _saving = true);
    final next = _draft;
    final result = await _repo.setPrintDetails(next);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (result.ok) {
        _opened = PaperWords.of(next);
        _words = _opened;
      }
    });
    _say(result.ok ? l10n.pprSavedNote : (result.error ?? ''));
  }

  void _undoAll() => setState(() => _words = _opened);

  Future<bool> _confirmLeave() {
    final l10n = context.l10n;
    return confirmSheet(
      context,
      title: l10n.stkLeaveTitle,
      body: l10n.pprLeaveBody,
      yes: l10n.stkThrowAway,
      no: l10n.stkKeepEditing,
      yesKey: const Key('ppr-leave-yes'),
    );
  }

  /// The arrow at the top: the same question as the phone's Back.
  void _back() => Navigator.of(context).maybePop();

  Future<void> _onBlockedPop() async {
    final nav = Navigator.of(context);
    if (!await _confirmLeave() || !mounted) return;
    setState(() {
      _leaving = true;
      _words = _opened;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) nav.maybePop();
    });
  }

  // ---------------------------------------------------------------- sheets

  Future<void> _editText({
    required String id,
    required String title,
    required String value,
    required void Function(String) onDone,
    String? hint,
    String? standard,
    bool everyPaper = false,
    bool many = false,
  }) async {
    final typed = await showInputSheet<String>(
      context: context,
      builder: (_) => _TextSheet(
        id: id,
        title: title,
        value: value,
        hint: hint,
        standard: standard,
        everyPaper: everyPaper,
        many: many,
      ),
    );
    if (typed == null || !mounted) return;
    onDone(typed);
  }

  void _editHours() {
    final l10n = context.l10n;
    _editText(
      id: 'hours',
      title: l10n.printHours,
      value: _words.hours,
      hint: l10n.printHoursHint,
      everyPaper: true,
      onDone: (t) => _set(_words.copyWith(hours: t)),
    );
  }

  void _editFooter() {
    final l10n = context.l10n;
    _editText(
      id: 'footer',
      title: l10n.printFooter,
      value: _words.footer,
      hint: l10n.printFooterHint,
      onDone: (t) => _set(_words.copyWith(footer: t)),
    );
  }

  void _editTech() {
    final l10n = context.l10n;
    _editText(
      id: 'tech',
      title: l10n.printTechLabel,
      value: _words.tech,
      hint: l10n.printTechLabelHint,
      onDone: (t) => _set(_words.copyWith(tech: t)),
    );
  }

  void _editWarranty() {
    final l10n = context.l10n;
    _editText(
      id: 'warranty',
      title: l10n.printWarrantyText,
      value: _words.warranty,
      standard: kStandardRepairWarranty,
      many: true,
      onDone: (t) => _set(_words.copyWith(warranty: t)),
    );
  }

  void _editInvoice() {
    final l10n = context.l10n;
    _editText(
      id: 'invoice',
      title: l10n.printInvoiceTerms,
      value: _words.invoice,
      hint: l10n.printTermsHint,
      standard: kStandardInvoiceTerms.join('\n'),
      many: true,
      onDone: (t) => _set(_words.copyWith(invoice: t)),
    );
  }

  void _editService() {
    final l10n = context.l10n;
    _editText(
      id: 'service',
      title: l10n.printServiceTerms,
      value: _words.service,
      hint: l10n.printTermsHint,
      standard: kStandardServiceTerms.join('\n'),
      many: true,
      onDone: (t) => _set(_words.copyWith(service: t)),
    );
  }

  void _editPurchase() {
    final l10n = context.l10n;
    _editText(
      id: 'purchase',
      title: l10n.printPurchaseTerms,
      value: _words.purchase,
      hint: l10n.printTermsHint,
      standard: kStandardPurchaseTerms.join('\n'),
      many: true,
      onDone: (t) => _set(_words.copyWith(purchase: t)),
    );
  }

  Future<void> _editWatermark() async {
    final result = await showInputSheet<(bool, String)>(
      context: context,
      builder: (_) =>
          _WatermarkSheet(on: _words.showWatermark, text: _words.watermark),
    );
    if (result == null || !mounted) return;
    _set(_words.copyWith(showWatermark: result.$1, watermark: result.$2));
  }

  // ------------------------------------------------------------------ logo

  LogoPicker get _picker {
    try {
      return context.read<LogoPicker>();
    } on ProviderNotFoundException {
      return const DeviceLogoPicker();
    }
  }

  Future<void> _pickLogo(bool camera) async {
    final l10n = context.l10n;
    setState(() => _logoBusy = true);
    try {
      final bytes = await _picker.pick(camera: camera);
      if (bytes == null) return;
      final result = await _repo.setLogo(bytes);
      if (!mounted) return;
      if (result.ok) {
        setState(() => _logo = bytes);
        _say(l10n.printLogoSaved);
      } else {
        _say(l10n.printLogoFailed(result.error ?? ''));
      }
    } catch (e) {
      if (mounted) _say(l10n.printLogoFailed(e.toString()));
    } finally {
      if (mounted) setState(() => _logoBusy = false);
    }
  }

  Future<void> _removeLogo() async {
    final l10n = context.l10n;
    setState(() => _logoBusy = true);
    final result = await _repo.setLogo(null);
    if (!mounted) return;
    setState(() => _logoBusy = false);
    if (result.ok) {
      setState(() => _logo = null);
      _say(l10n.printLogoRemoved);
    } else {
      _say(l10n.printLogoFailed(result.error ?? ''));
    }
  }

  Future<void> _editLogo() async {
    final l10n = context.l10n;
    final pick = await showInputSheet<String>(
      context: context,
      builder: (sheet) => InputSheet(
        title: Text(l10n.printLogoTitle),
        help: l10n.printLogoHint,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l10n.pprEveryPaper} ${l10n.pprLogoAtOnce}',
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            WideButton(
              key: const Key('print-logo-gallery'),
              compact: true,
              onPressed: () => Navigator.of(sheet).pop('gallery'),
              icon: SolarIconsOutline.gallery,
              label: l10n.printLogoGallery,
            ),
            const SizedBox(height: ButtonGap.between),
            WideButton(
              key: const Key('print-logo-camera'),
              compact: true,
              onPressed: () => Navigator.of(sheet).pop('camera'),
              icon: SolarIconsOutline.camera,
              label: l10n.printLogoCamera,
            ),
            if (_logo != null) ...[
              const SizedBox(height: ButtonGap.section),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: BoxAction(
                  key: const Key('print-logo-remove'),
                  danger: true,
                  onPressed: () => Navigator.of(sheet).pop('remove'),
                  icon: SolarIconsOutline.trashBinMinimalistic,
                  label: l10n.printLogoRemove,
                ),
              ),
            ],
          ],
        ),
      ),
    );
    if (pick == null || !mounted) return;
    switch (pick) {
      case 'gallery':
        await _pickLogo(false);
      case 'camera':
        await _pickLogo(true);
      case 'remove':
        await _removeLogo();
    }
  }

  // -------------------------------------------------------------- preview

  void _seeRealPrint() {
    final doc = kind.doc ?? PrintDoc.bill;
    final draft = _draft;
    final logo = _logo;
    showPrintSheet(
      context,
      paper: doc,
      title: paperName(context.l10n, doc),
      fileName: 'sample-${doc.name}',
      build: (shop, _) =>
          samplePaperPdf(doc, shop.copyWith(details: draft, logo: logo)),
    );
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: !_dirty || _leaving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBlockedPop();
      },
      child: Scaffold(
        backgroundColor: GreenWhite.surfaceMuted,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: BackButton(key: const Key('ppr-back'), onPressed: _back),
          title: Text(paperKindName(l10n, kind)),
        ),
        // The Save bar where a "saved" message cannot cover it: the
        // message comes up above it.
        bottomNavigationBar: _footer(l10n),
        body: ListView(
          key: const Key('ppr-scroll'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(
              kind == PaperKind.payslip
                  ? '${l10n.pprSharedOnly}. ${l10n.pprTapHint}'
                  : l10n.pprTapHint,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            _paper(l10n),
            const SizedBox(height: 12),
            Text(
              l10n.printEnglishNote,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            WideButton(
              key: const Key('ppr-real-print'),
              onPressed: _seeRealPrint,
              icon: SolarIconsOutline.printer,
              label: l10n.pprSeeRealPrint,
            ),
          ],
        ),
      ),
    );
  }

  Widget _footer(AppLocalizations l10n) => Container(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: GreenWhite.line)),
    ),
    child: SafeArea(
      top: false,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              key: const Key('ppr-undo-all'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
              onPressed: _dirty && !_saving ? _undoAll : null,
              child: Text(l10n.stkUndoAll),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              key: const Key('ppr-save'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 46),
                backgroundColor: GreenWhite.green,
                foregroundColor: GreenWhite.onGreen,
              ),
              onPressed: _dirty && !_saving ? _save : null,
              icon: const Icon(SolarIconsOutline.checkCircle, size: 18),
              label: Text(_saving ? l10n.savingNow : l10n.save),
            ),
          ),
        ],
      ),
    ),
  );

  // ----------------------------------------------------------------- paper

  /// The paper, drawn at a set width and scaled to the screen, so it keeps
  /// its shape on every phone.
  Widget _paper(AppLocalizations l10n) {
    const width = 340.0;
    final watermark = _words.watermark.trim().isEmpty
        ? _shopName
        : _words.watermark.trim();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFCDE6C4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: width,
          child: ConstrainedBox(
            // A4 and A5 are the same shape: never shorter than a page.
            constraints: const BoxConstraints(minHeight: width * 1.414),
            child: Stack(
              children: [
                if (_words.showWatermark)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: Transform.rotate(
                          angle: -0.785,
                          child: SizedBox(
                            width: 240,
                            child: FittedBox(
                              child: Text(
                                watermark.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 60,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0x10000000),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: DefaultTextStyle(
                    style: const TextStyle(
                      fontSize: 7.5,
                      color: Color(0xFF1E3D18),
                      height: 1.3,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _head(_paperTitle),
                        const SizedBox(height: 8),
                        ..._body(l10n),
                        const SizedBox(height: 14),
                        _Spot(
                          id: 'watermark',
                          onTap: _editWatermark,
                          child: Text(
                            _words.showWatermark
                                ? 'Watermark: ${watermark.toUpperCase()}'
                                : l10n.pprNoWatermark,
                            style: const TextStyle(
                              fontSize: 7,
                              color: Color(0xFF6FA862),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The title printed at the top right, as on the real paper.
  String get _paperTitle => switch (kind) {
    PaperKind.shared || PaperKind.bill => 'BILL',
    PaperKind.jobCard => 'Receipt / Job Sheet',
    PaperKind.finalBill => 'FINAL SERVICE BILL',
    PaperKind.declaration => 'Mobile Purchase & Seller Declaration',
    PaperKind.payslip => 'PAYSLIP',
  };

  Widget _head(String title) {
    final header = _header;
    final contact = [
      if ((header?.phone ?? '').isNotEmpty) 'Ph: ${header!.phone}',
      if ((header?.gstin ?? '').isNotEmpty) 'GSTIN: ${header!.gstin}',
    ].join('  |  ');
    final hours = _words.hours.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Spot(
              id: 'logo',
              onTap: _logoBusy ? null : _editLogo,
              child: SizedBox(
                width: 44,
                height: 44,
                child: _logoLoading || _logoBusy
                    ? const Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : _logo == null
                    ? const Center(
                        child: Text(
                          'LOGO',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6FA862),
                          ),
                        ),
                      )
                    : Image.memory(
                        _logo!,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _shopName.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: GreenWhite.greenInk,
                    ),
                  ),
                  if ((header?.address ?? '').isNotEmpty)
                    Text(
                      header!.address,
                      style: const TextStyle(
                        fontSize: 6.5,
                        color: Color(0xFF2F5A28),
                      ),
                    ),
                  if (contact.isNotEmpty)
                    Text(
                      contact,
                      style: const TextStyle(
                        fontSize: 6.5,
                        color: Color(0xFF2F5A28),
                      ),
                    ),
                  const SizedBox(height: 2),
                  _Spot(
                    id: 'hours',
                    onTap: _editHours,
                    child: Text(
                      hours.isEmpty
                          ? context.l10n.pprAddHours
                          : 'Hours: $hours',
                      style: TextStyle(
                        fontSize: 6.5,
                        color: hours.isEmpty
                            ? const Color(0xFF6FA862)
                            : const Color(0xFF2F5A28),
                        fontStyle: hours.isEmpty
                            ? FontStyle.italic
                            : FontStyle.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: Text(
                title,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: GreenWhite.greenInk,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Container(height: 2, color: GreenWhite.greenInk),
      ],
    );
  }

  List<Widget> _body(AppLocalizations l10n) {
    switch (kind) {
      case PaperKind.shared:
        return [_Filled(l10n.pprFilledIn), const SizedBox(height: 8), _bars(6)];
      case PaperKind.bill:
        return [
          const _Small('Invoice No: INV-0001      Date: 22/12/2026'),
          const SizedBox(height: 6),
          _panel('BILLED TO', [_Filled(l10n.pprFilledIn), _bars(2)]),
          const SizedBox(height: 6),
          const _Table(
            rows: [
              ('Sample phone 6/128', '1', '12,000'),
              ('Tempered glass', '2', '500'),
            ],
            total: 'Total  Rs 12,500',
          ),
          const SizedBox(height: 8),
          _Spot(
            id: 'invoice',
            onTap: _editInvoice,
            child: _Terms(
              title: 'WARRANTY TERMS & CONDITIONS',
              lines: PrintDetails.linesOf(_words.invoice),
              empty: l10n.pprNothingPrinted,
            ),
          ),
          const SizedBox(height: 10),
          const _Signatures(
            left: "Customer's Signature",
            right: 'Authorised Signature',
          ),
          const SizedBox(height: 6),
          _footerSpot(),
        ];
      case PaperKind.jobCard:
        final title = _words.tech.trim().isEmpty
            ? kStandardTechnicianLabel
            : _words.tech.trim();
        return [
          const _Small('Job No: 1042      Date: 22/12/2026'),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _panel('CUSTOMER', [
                  _Filled(l10n.pprFilledIn),
                  _bars(2),
                ]),
              ),
              const SizedBox(width: 6),
              Expanded(child: _panel('DEVICE', [_bars(3)])),
            ],
          ),
          const SizedBox(height: 6),
          _panel('ISSUES REPORTED', [_bars(2)]),
          const SizedBox(height: 8),
          _Spot(
            id: 'service',
            onTap: _editService,
            child: _Terms(
              title: 'Terms, Conditions & Privacy Policy',
              lines: PrintDetails.linesOf(_words.service),
              empty: l10n.pprNothingPrinted,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(child: _SignLine("Customer Signature")),
              const SizedBox(width: 12),
              _Spot(
                id: 'tech',
                onTap: _editTech,
                child: Text(
                  '$title: Arun',
                  style: const TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ];
      case PaperKind.finalBill:
        return [
          const _Small('Job No: 1042      Handed back: 22/12/2026'),
          const SizedBox(height: 6),
          _panel('BILLED TO', [_Filled(l10n.pprFilledIn), _bars(2)]),
          const SizedBox(height: 6),
          const _Table(
            rows: [('Screen replacement', '1', '4,200')],
            total: 'Total  Rs 4,200',
          ),
          const SizedBox(height: 8),
          _Spot(
            id: 'warranty',
            onTap: _editWarranty,
            child: _Terms(
              title: 'WARRANTY TERMS & CONDITIONS',
              lines: [
                if (_words.warranty.trim().isNotEmpty)
                  _words.warranty.trim()
                else
                  kStandardRepairWarranty,
              ],
              empty: l10n.pprNothingPrinted,
            ),
          ),
          const SizedBox(height: 10),
          const _Signatures(
            left: 'Customer Signature',
            right: 'Technician: Arun',
          ),
          const SizedBox(height: 6),
          _footerSpot(),
        ];
      case PaperKind.declaration:
        final lines = PrintDetails.linesOf(_words.purchase);
        return [
          _panel('SELLER DETAILS', [_Filled(l10n.pprFilledIn), _bars(3)]),
          const SizedBox(height: 6),
          _panel('DEVICE DETAILS', [_bars(2)]),
          const SizedBox(height: 6),
          _panel('FINAL SALE - NO RETURN, NO BUY-BACK', [_bars(2)]),
          const SizedBox(height: 6),
          _Spot(
            id: 'purchase',
            onTap: _editPurchase,
            child: _panel("SELLER'S DECLARATION", [
              if (lines.isEmpty)
                Text(
                  l10n.pprNothingPrinted,
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF6FA862),
                  ),
                ),
              for (var i = 0; i < lines.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text('${i + 1}. ${lines[i]}'),
                ),
            ]),
          ),
          const SizedBox(height: 6),
          _panel('IMPORTANT NOTICE', [_bars(2)]),
          const SizedBox(height: 10),
          const _Signatures(
            left: "Seller's Signature",
            right: 'Authorised Signature',
          ),
        ];
      case PaperKind.payslip:
        return [
          _panel('STAFF', [_Filled(l10n.pprFilledIn), _bars(2)]),
          const SizedBox(height: 6),
          _panel('THIS MONTH', [_bars(5)]),
          const SizedBox(height: 6),
          _panel('PAY', [_bars(3)]),
        ];
    }
  }

  Widget _footerSpot() {
    final footer = _words.footer.trim().isEmpty
        ? kStandardFooter
        : _words.footer.trim();
    return Align(
      alignment: Alignment.centerLeft,
      child: _Spot(
        id: 'footer',
        onTap: _editFooter,
        child: Text(footer, style: const TextStyle(fontSize: 7)),
      ),
    );
  }

  Widget _panel(String title, List<Widget> children) => Container(
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFFCDE6C4), width: 0.7),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 6.5,
            fontWeight: FontWeight.w700,
            color: GreenWhite.greenInk,
          ),
        ),
        const SizedBox(height: 4),
        ...children,
      ],
    ),
  );

  Widget _bars(int n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < n; i++)
        FractionallySizedBox(
          widthFactor: i.isEven ? 0.8 : 0.55,
          child: Container(
            height: 4,
            margin: const EdgeInsets.only(top: 3),
            color: GreenWhite.line,
          ),
        ),
    ],
  );
}

// ------------------------------------------------------------------ pieces

/// A part the shop words itself: a green box with a pen, tapped to change.
class _Spot extends StatelessWidget {
  const _Spot({required this.id, required this.onTap, required this.child});

  final String id;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      key: Key('ppr-spot-$id'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(4, 3, 12, 3),
            decoration: BoxDecoration(
              color: const Color(0x0F3CC418),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: GreenWhite.green, width: 1),
            ),
            child: child,
          ),
          Positioned(
            top: -5,
            right: -5,
            child: Container(
              width: 13,
              height: 13,
              decoration: const BoxDecoration(
                color: GreenWhite.green,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                SolarIconsOutline.pen,
                size: 8,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Small extends StatelessWidget {
  const _Small(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 6.5, color: Color(0xFF2F5A28)),
  );
}

/// "Filled in when you print", over the grey lines of a panel.
class _Filled extends StatelessWidget {
  const _Filled(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 6.5,
      fontStyle: FontStyle.italic,
      color: Color(0xFF6FA862),
    ),
  );
}

class _Terms extends StatelessWidget {
  const _Terms({required this.title, required this.lines, required this.empty});

  final String title;
  final List<String> lines;
  final String empty;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 7,
          fontWeight: FontWeight.w700,
          color: GreenWhite.greenInk,
        ),
      ),
      Container(
        height: 0.5,
        margin: const EdgeInsets.only(top: 2, bottom: 3),
        color: const Color(0xFFCDE6C4),
      ),
      if (lines.isEmpty)
        Text(
          empty,
          style: const TextStyle(
            fontStyle: FontStyle.italic,
            color: Color(0xFF6FA862),
          ),
        ),
      for (final line in lines)
        Padding(
          padding: const EdgeInsets.only(bottom: 1.5),
          child: Text(
            '•  $line',
            style: const TextStyle(fontSize: 6.5, color: Color(0xFF2F5A28)),
          ),
        ),
    ],
  );
}

class _Table extends StatelessWidget {
  const _Table({required this.rows, required this.total});

  final List<(String, String, String)> rows;
  final String total;

  @override
  Widget build(BuildContext context) {
    Widget row(String a, String b, String c, {bool head = false}) => Container(
      decoration: head
          ? const BoxDecoration(
              border: Border(bottom: BorderSide(color: GreenWhite.edge)),
            )
          : null,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(a)),
          SizedBox(width: 30, child: Text(b, textAlign: TextAlign.center)),
          SizedBox(width: 50, child: Text(c, textAlign: TextAlign.right)),
        ],
      ),
    );
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCDE6C4), width: 0.7),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontSize: 6.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row('Item', 'Qty', 'Amount', head: true),
            for (final r in rows) row(r.$1, r.$2, r.$3),
            Container(
              padding: const EdgeInsets.all(4),
              alignment: Alignment.centerRight,
              child: Text(
                total,
                style: const TextStyle(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignLine extends StatelessWidget {
  const _SignLine(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 16),
      Container(width: 110, height: 0.7, color: Colors.black),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 6.5)),
    ],
  );
}

class _Signatures extends StatelessWidget {
  const _Signatures({required this.left, required this.right});

  final String left;
  final String right;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      _SignLine(left),
      Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const SizedBox(height: 16),
          Container(width: 90, height: 0.7, color: Colors.black),
          const SizedBox(height: 2),
          Text(right, style: const TextStyle(fontSize: 6.5)),
        ],
      ),
    ],
  );
}

// ------------------------------------------------------------------ sheets

/// One box of words, from the bottom: Done keeps it on the paper (not yet
/// saved), Cancel leaves the paper as it was.
class _TextSheet extends StatefulWidget {
  const _TextSheet({
    required this.id,
    required this.title,
    required this.value,
    this.hint,
    this.standard,
    this.everyPaper = false,
    this.many = false,
  });

  final String id;
  final String title;
  final String value;
  final String? hint;
  final String? standard;
  final bool everyPaper;
  final bool many;

  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  late final TextEditingController _c = TextEditingController(
    text: widget.value,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final standard = widget.standard;
    return InputSheet(
      title: Text(widget.title),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.everyPaper)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                l10n.pprEveryPaper,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          UnderBox(
            after: 0,
            action: standard == null
                ? null
                : BoxAction(
                    key: Key('print-${widget.id}-standard'),
                    onPressed: () => setState(() => _c.text = standard),
                    label: l10n.printUseStandard,
                  ),
            child: TextField(
              key: Key('print-${widget.id}'),
              controller: _c,
              autofocus: true,
              minLines: widget.many ? 4 : 1,
              maxLines: widget.many ? 10 : 1,
              keyboardType: widget.many
                  ? TextInputType.multiline
                  : TextInputType.text,
              textInputAction: widget.many
                  ? TextInputAction.newline
                  : TextInputAction.done,
              onSubmitted: widget.many
                  ? null
                  : (_) => Navigator.of(context).pop(_c.text),
              decoration: InputDecoration(hintText: widget.hint),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('ppr-sheet-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('ppr-sheet-done'),
          onPressed: () => Navigator.of(context).pop(_c.text),
          child: Text(l10n.done),
        ),
      ],
    );
  }
}

/// The watermark: on or off, and its word.
class _WatermarkSheet extends StatefulWidget {
  const _WatermarkSheet({required this.on, required this.text});

  final bool on;
  final String text;

  @override
  State<_WatermarkSheet> createState() => _WatermarkSheetState();
}

class _WatermarkSheetState extends State<_WatermarkSheet> {
  late bool _on = widget.on;
  late final TextEditingController _c = TextEditingController(
    text: widget.text,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.printWatermarkOn),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.pprEveryPaper,
            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          SwitchListTile(
            key: const Key('print-watermark-on'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.printWatermarkOn),
            value: _on,
            onChanged: (v) => setState(() => _on = v),
          ),
          if (_on)
            TextField(
              key: const Key('print-watermark'),
              controller: _c,
              decoration: InputDecoration(
                labelText: l10n.printWatermark,
                hintText: l10n.printWatermarkHint,
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('ppr-sheet-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('ppr-sheet-done'),
          onPressed: () => Navigator.of(context).pop((_on, _c.text)),
          child: Text(l10n.done),
        ),
      ],
    );
  }
}
