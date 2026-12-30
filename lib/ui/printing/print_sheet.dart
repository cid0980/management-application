import 'package:solar_icons/solar_icons.dart';

import '../widgets/field_help.dart';
import '../widgets/busy_button.dart';
import '../../data/firestore_errors.dart';

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../app/auth_state.dart';
import '../../data/printing/documents.dart';
import '../../data/printing/print_look_store.dart';
import '../../domain/printing/print_look.dart';
import '../../data/settings_repository.dart';
import '../../data/shop_repository.dart';
import '../../domain/settings/print_details.dart';
import '../../l10n/l10n.dart';
import 'pdf_preview.dart';

/// PRINT OR SEND
///
/// Every printed document goes through here: one sheet, two big buttons.
/// "Print" opens the phone's own print dialog (a Bluetooth or Wi-Fi printer);
/// "Send" opens the share sheet, which is how most bills actually reach a
/// customer — on WhatsApp.
///
/// The shop's name, address and GSTIN at the top of the page come from this
/// shop's own record, so two shops never print each other's header.
Future<void> showPrintSheet(
  BuildContext context, {
  required String title,
  required String fileName,
  required Future<Uint8List> Function(ShopHeader shop, bool includeLock) build,
  bool offerLockChoice = false,

  /// Which paper this is, so it prints in the design chosen for it on this
  /// phone. Null: the standard design.
  PrintDoc? paper,

  /// Straight to the phone's print page, without this app's sheet first
  /// (Settings > After saving, By itself). The lock code is never on it.
  bool straight = false,
}) async {
  if (straight) {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      final header = await loadShopHeader(context, paper);
      final bytes = await build(header, false);
      await Printing.layoutPdf(name: fileName, onLayout: (_) async => bytes);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.printFailed(plainError(e)))),
      );
    }
    return;
  }
  final header = await loadShopHeader(context, paper);
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) => SafeArea(
      top: false,
      child: _PrintSheet(
        title: title,
        fileName: fileName,
        header: header,
        build: build,
        offerLockChoice: offerLockChoice,
      ),
    ),
  );
}

/// The shop's header for [paper], in the design chosen for it on this phone.
Future<ShopHeader> loadShopHeader(BuildContext context, PrintDoc? paper) async {
  PrintLook look = const PrintLook();
  if (paper != null) {
    try {
      look = context.read<PrintLookStore>().current(paper);
    } on ProviderNotFoundException {
      look = const PrintLook();
    }
  }
  final auth = context.read<AuthState>();
  ShopRepository? shops;
  SettingsRepository? settings;
  try {
    shops = context.read<ShopRepository?>();
  } on ProviderNotFoundException {
    shops = null;
  }
  try {
    settings = context.read<SettingsRepository>();
  } on ProviderNotFoundException {
    settings = null;
  }
  // What the shop chose for its paper, and its logo. Offline the logo may
  // not load: the paper prints without it rather than not at all.
  final details = settings?.settings.printDetails ?? const PrintDetails();
  Uint8List? logo;
  try {
    logo = await settings?.loadLogo();
  } catch (_) {
    logo = null;
  }
  final id = auth.shopId;
  if (shops != null && id != null && id.isNotEmpty) {
    try {
      final shop = await shops.load(id);
      if (shop != null) {
        return ShopHeader.fromShop(
          shop,
          details: details,
          logo: logo,
          look: look,
        );
      }
    } catch (_) {
      // Offline: the name is enough to print with.
    }
  }
  return ShopHeader(
    name: auth.shopName ?? '',
    details: details,
    logo: logo,
    look: look,
  );
}

class _PrintSheet extends StatefulWidget {
  const _PrintSheet({
    required this.title,
    required this.fileName,
    required this.header,
    required this.build,
    required this.offerLockChoice,
  });

  final String title;
  final String fileName;
  final ShopHeader header;
  final Future<Uint8List> Function(ShopHeader shop, bool includeLock) build;
  final bool offerLockChoice;

  @override
  State<_PrintSheet> createState() => _PrintSheetState();
}

class _PrintSheetState extends State<_PrintSheet> {
  /// Off by default: a job card can be left lying on the counter.
  bool _includeLock = false;
  bool _busy = false;

  /// Which of the two buttons was tapped, so only it shows the spinner.
  bool _sharing = false;

  Future<void> _go({required bool share}) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _sharing = share;
    });
    try {
      final bytes = await widget.build(widget.header, _includeLock);
      if (share) {
        await Printing.sharePdf(
          bytes: bytes,
          filename: '${widget.fileName}.pdf',
        );
      } else {
        await Printing.layoutPdf(
          name: widget.fileName,
          onLayout: (_) async => bytes,
        );
      }
      // Only this sheet: if it was swiped away while the phone's print
      // dialog was up, a late answer must not close the page under it.
      if (mounted) navigator.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.printFailed(plainError(e)))),
      );
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HelpTitle(
              text: widget.title,
              help: l10n.printEnglishNote,
              style: theme.textTheme.titleLarge,
              size: 18,
              beside: true,
            ),
            if (widget.offerLockChoice)
              SwitchListTile(
                key: const Key('print-include-lock'),
                contentPadding: EdgeInsets.zero,
                value: _includeLock,
                title: HelpTitle(
                  text: l10n.printLockCode,
                  help: l10n.printLockCodeHint,
                  style: theme.textTheme.bodyLarge,
                  size: 18,
                  beside: true,
                ),
                onChanged: (v) => setState(() => _includeLock = v),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('print-preview'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _busy
                  ? null
                  : () => showPdfPreview(
                      context,
                      title: widget.title,
                      pdf: widget.build(widget.header, _includeLock),
                    ),
              icon: const Icon(SolarIconsOutline.magnifierZoomIn),
              label: Text(l10n.previewButton),
            ),
            const SizedBox(height: 10),
            BusyButton(
              key: const Key('print-now'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              busy: _busy && !_sharing,
              busyLabel: l10n.printingNow,
              onPressed: _busy ? null : () => _go(share: false),
              icon: SolarIconsOutline.printer,
              label: l10n.printNow,
            ),
            const SizedBox(height: 10),
            BusyButton(
              key: const Key('print-share'),
              outlined: true,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              busy: _busy && _sharing,
              busyLabel: l10n.printingNow,
              onPressed: _busy ? null : () => _go(share: true),
              icon: SolarIconsOutline.share,
              label: l10n.printShare,
            ),
          ],
        ),
      ),
    );
  }
}
