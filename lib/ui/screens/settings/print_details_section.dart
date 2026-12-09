/// SETTINGS > BILL AND PRINT DETAILS
///
/// What the shop's paper says besides its name and address: the logo, the
/// business hours, the watermark, the footer message, the technician's
/// title and the terms under a bill, on a job sheet and in the declaration
/// a seller signs. The French Mobiles web app has the same in its settings.
///
/// Nothing set means the standard wording, so a shop that never opens this
/// page prints what it always printed. A "Use the standard wording" button
/// puts the standard text back in a box; saving text equal to the standard
/// stores "standard", not a copy that would stop following the app.
library;

import 'package:solar_icons/solar_icons.dart';

import '../../../domain/printing/print_look.dart';
import '../../widgets/info_box.dart';

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/logo_picker.dart';
import '../../../data/printing/documents.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/sales/sale_item.dart';
import '../../../domain/settings/print_details.dart';
import '../../../l10n/l10n.dart';
import '../../printing/print_sheet.dart';
import '../../widgets/busy_button.dart';

class PrintDetailsSection extends StatefulWidget {
  const PrintDetailsSection({super.key});

  @override
  State<PrintDetailsSection> createState() => _PrintDetailsSectionState();
}

class _PrintDetailsSectionState extends State<PrintDetailsSection> {
  final _hours = TextEditingController();
  final _watermark = TextEditingController();
  final _footer = TextEditingController();
  final _tech = TextEditingController();
  final _warranty = TextEditingController();
  final _invoice = TextEditingController();
  final _service = TextEditingController();
  final _purchase = TextEditingController();
  bool _showWatermark = true;
  Uint8List? _logo;
  bool _logoLoading = true;
  bool _logoBusy = false;
  bool _saving = false;

  late final SettingsRepository _repo = context.read<SettingsRepository>();

  @override
  void initState() {
    super.initState();
    final d = _repo.settings.printDetails;
    _hours.text = d.hours;
    _watermark.text = d.watermark;
    _footer.text = d.footer;
    _tech.text = d.technicianLabel;
    _warranty.text = d.warrantyText;
    _invoice.text = d.invoiceLines.join('\n');
    _service.text = d.serviceLines.join('\n');
    _purchase.text = d.purchaseLines.join('\n');
    _showWatermark = d.showWatermark;
    _repo.loadLogo().then((bytes) {
      if (mounted) {
        setState(() {
          _logo = bytes;
          _logoLoading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    for (final c in [
      _hours,
      _watermark,
      _footer,
      _tech,
      _warranty,
      _invoice,
      _service,
      _purchase,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  LogoPicker get _picker {
    try {
      return context.read<LogoPicker>();
    } on ProviderNotFoundException {
      return const DeviceLogoPicker();
    }
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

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

  /// A terms box → what is stored: equal to the standard lines is "standard"
  /// (null), anything else is the lines written (an empty box is "none").
  List<String>? _termsFrom(TextEditingController c, List<String> standard) {
    final lines = PrintDetails.linesOf(c.text);
    if (lines.length == standard.length &&
        [for (var i = 0; i < lines.length; i++) lines[i] == standard[i]]
            .every((same) => same)) {
      return null;
    }
    return lines;
  }

  PrintDetails _draft() => PrintDetails(
    hours: _hours.text.trim(),
    watermark: _watermark.text.trim(),
    showWatermark: _showWatermark,
    footer: _footer.text.trim(),
    technicianLabel: _tech.text.trim(),
    warrantyText: _warranty.text.trim() == kStandardRepairWarranty
        ? ''
        : _warranty.text.trim(),
    invoiceTerms: _termsFrom(_invoice, kStandardInvoiceTerms),
    serviceTerms: _termsFrom(_service, kStandardServiceTerms),
    purchaseTerms: _termsFrom(_purchase, kStandardPurchaseTerms),
  );

  Future<void> _save() async {
    final l10n = context.l10n;
    setState(() => _saving = true);
    final result = await _repo.setPrintDetails(_draft());
    if (!mounted) return;
    setState(() => _saving = false);
    _say(result.ok ? l10n.printSaved : (result.error ?? ''));
  }

  void _preview() {
    final draft = _draft();
    final sample = Sale(
      id: 'sample',
      invoiceNumber: 'INV-SAMPLE-001',
      customerName: 'Sample Customer',
      customerPhone: '9876543210',
      paymentMethod: 'Cash',
      amountPaid: 12500,
      status: SaleStatus.completed,
      completedAt: DateTime.now(),
      items: const [
        SaleItem(description: 'Sample phone 6/128', unitPrice: 12000),
        SaleItem(description: 'Tempered glass', unitPrice: 250, quantity: 2),
      ],
    );
    showPrintSheet(
      context,
      paper: PrintDoc.bill,
      title: context.l10n.printPreview,
      fileName: 'sample-bill',
      build: (shop, _) => buildInvoicePdf(
        sale: sample,
        shop: shop.copyWith(details: draft, logo: _logo),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label,
    String key, {
    String? hint,
    int lines = 1,
    int? maxLength,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      key: Key('print-$key'),
      controller: c,
      minLines: lines,
      maxLines: lines == 1 ? 1 : lines + 4,
      maxLength: maxLength,
      textInputAction: lines == 1
          ? TextInputAction.next
          : TextInputAction.newline,
      keyboardType: lines == 1 ? TextInputType.text : TextInputType.multiline,
      decoration: InputDecoration(labelText: label, hintText: hint),
    ),
  );

  Widget _terms(
    TextEditingController c,
    String label,
    String key,
    List<String> standard,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _field(c, label, key, hint: context.l10n.printTermsHint, lines: 4),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          key: Key('print-$key-standard'),
          onPressed: () => setState(() => c.text = standard.join('\n')),
          child: Text(context.l10n.printUseStandard),
        ),
      ),
      const SizedBox(height: 4),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoBox(
            title: l10n.setWhatIsThis,
            body: l10n.printDetailsHint,
            extra: l10n.printEnglishNote,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.printLogoTitle, style: theme.textTheme.titleSmall),
                  Text(l10n.printLogoHint, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        key: const Key('print-logo-preview'),
                        width: 72,
                        height: 72,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: _logoLoading || _logoBusy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              )
                            : _logo == null
                            ? Padding(
                                padding: const EdgeInsets.all(6),
                                child: Text(
                                  l10n.printLogoNone,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodySmall,
                                ),
                              )
                            : Image.memory(_logo!, fit: BoxFit.contain),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            OutlinedButton.icon(
                              key: const Key('print-logo-gallery'),
                              onPressed: _logoBusy
                                  ? null
                                  : () => _pickLogo(false),
                              icon: const Icon(SolarIconsOutline.gallery),
                              label: Text(l10n.printLogoGallery),
                            ),
                            OutlinedButton.icon(
                              key: const Key('print-logo-camera'),
                              onPressed: _logoBusy
                                  ? null
                                  : () => _pickLogo(true),
                              icon: const Icon(SolarIconsOutline.camera),
                              label: Text(l10n.printLogoCamera),
                            ),
                            if (_logo != null)
                              TextButton.icon(
                                key: const Key('print-logo-remove'),
                                onPressed: _logoBusy ? null : _removeLogo,
                                icon: const Icon(
                                  SolarIconsOutline.trashBinMinimalistic,
                                ),
                                label: Text(l10n.printLogoRemove),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _field(_hours, l10n.printHours, 'hours', hint: l10n.printHoursHint),
          SwitchListTile(
            key: const Key('print-watermark-on'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.printWatermarkOn),
            value: _showWatermark,
            onChanged: (v) => setState(() => _showWatermark = v),
          ),
          if (_showWatermark)
            _field(
              _watermark,
              l10n.printWatermark,
              'watermark',
              hint: l10n.printWatermarkHint,
            ),
          _field(
            _footer,
            l10n.printFooter,
            'footer',
            hint: l10n.printFooterHint,
          ),
          _field(
            _tech,
            l10n.printTechLabel,
            'tech',
            hint: l10n.printTechLabelHint,
          ),
          _field(_warranty, l10n.printWarrantyText, 'warranty', lines: 3),
          _terms(
            _invoice,
            l10n.printInvoiceTerms,
            'invoice',
            kStandardInvoiceTerms,
          ),
          _terms(
            _service,
            l10n.printServiceTerms,
            'service',
            kStandardServiceTerms,
          ),
          _terms(
            _purchase,
            l10n.printPurchaseTerms,
            'purchase',
            kStandardPurchaseTerms,
          ),
          const SizedBox(height: 4),
          BusyButton(
            key: const Key('print-save'),
            busy: _saving,
            busyLabel: l10n.savingNow,
            onPressed: _save,
            icon: SolarIconsOutline.checkCircle,
            label: l10n.printSave,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('print-preview'),
            onPressed: _preview,
            icon: const Icon(SolarIconsOutline.printer),
            label: Text(l10n.printPreview),
          ),
        ],
      ),
    );
  }
}
