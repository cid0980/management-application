/// CHOOSING THIS PHONE'S LABEL PRINTER
///
/// The list of printers this phone is paired with, as Settings › Label
/// printer has always shown it. The Print sticker sheet opens the same list
/// (owner, 28 Dec 2026: staff saw "No printer chosen, pick one in Settings"
/// and cannot open Settings), so there is one way to pick a printer.
library;

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../data/printing/bluetooth_label_printer.dart';
import '../../data/printing/label_printer_prefs.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'loading.dart';
import 'print_errors.dart';

/// The printers this phone is paired with. Pairing itself is done in the
/// phone's Bluetooth settings, once, like headphones. True when one was
/// picked.
Future<bool> choosePrinter(
  BuildContext context,
  LabelPrinterPrefs p, {
  BluetoothLink? link,
}) async {
  final l10n = context.l10n;
  final radio = link ?? PluginBluetoothLink();
  var picked = false;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: PrinterPicker(
        load: () async {
          if (!await radio.hasPermission) {
            throw BluetoothPrintError.permission;
          }
          if (!await radio.isOn) throw BluetoothPrintError.off;
          return radio.paired();
        },
        onPicked: (printer) {
          picked = true;
          p.setPrinter(address: printer.address, name: printer.name);
          Navigator.of(sheetContext).pop();
        },
        l10n: l10n,
      ),
    ),
  );
  return picked;
}

class PrinterPicker extends StatefulWidget {
  const PrinterPicker({
    super.key,
    required this.load,
    required this.onPicked,
    required this.l10n,
  });

  final Future<List<PairedPrinter>> Function() load;
  final ValueChanged<PairedPrinter> onPicked;
  final AppLocalizations l10n;

  @override
  State<PrinterPicker> createState() => _PrinterPickerState();
}

class _PrinterPickerState extends State<PrinterPicker> {
  late Future<List<PairedPrinter>> _printers = widget.load();

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: FutureBuilder<List<PairedPrinter>>(
          future: _printers,
          builder: (context, snap) {
            final Widget body;
            if (snap.connectionState != ConnectionState.done) {
              body = LoadingWords(first: l10n.loadingPrinters);
            } else if (snap.hasError) {
              body = Text(printErrorText(l10n, '${snap.error}'));
            } else if (snap.data!.isEmpty) {
              body = Text(l10n.lpPairFirst);
            } else {
              body = Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final printer in snap.data!)
                    ListTile(
                      leading: const Icon(SolarIconsOutline.printer),
                      title: Text(
                        printer.name.isEmpty ? printer.address : printer.name,
                      ),
                      subtitle: Text(printer.address),
                      onTap: () => widget.onPicked(printer),
                    ),
                ],
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.lpChoose,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _printers = widget.load()),
                      icon: const Icon(SolarIconsOutline.refresh),
                      label: Text(l10n.lpRefresh),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                body,
              ],
            );
          },
        ),
      ),
    );
  }
}

