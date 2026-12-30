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
import '../../data/printing/bluetooth_label_printer.dart';
import '../../data/printing/label_printer_prefs.dart';
import '../../data/printing/print_look_store.dart';
import '../../domain/printing/sticker_layout.dart';
import '../../l10n/l10n.dart';
import '../screens/settings/sticker_kinds.dart'
    show StickerPreviewPainter, stickerUseName;
import '../theme/app_theme.dart';
import '../theme/green_white.dart';
import 'input_sheet.dart';
import 'printer_picker.dart';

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
  LabelPrinterPrefs? printer;
  try {
    printer = context.read<LabelPrinterPrefs>();
  } on ProviderNotFoundException {
    printer = null;
  }
  final shop = stickerShopName(context);
  return showInputSheet<LabelPrintChoice>(
    context: context,
    builder: (ctx) => LabelPrintSheet(
      store: store!,
      use: use,
      shopName: shop,
      printer: printer,
    ),
  );
}

/// The sheet [pickLabelPrint] opens.
class LabelPrintSheet extends StatefulWidget {
  const LabelPrintSheet({
    super.key,
    required this.store,
    required this.use,
    this.shopName = 'Your Shop',
    this.printer,
    this.bluetoothOn,
    this.askBluetoothOn,
    this.pickPrinter,
  });

  final PrintLookStore store;
  final StickerUse use;
  final String shopName;

  /// This phone's label printer; null shows no printer row.
  final LabelPrinterPrefs? printer;

  /// Whether Bluetooth is on (null: cannot tell). A test gives its own.
  final Future<bool?> Function()? bluetoothOn;

  /// Asks the phone to turn Bluetooth on. A test gives its own.
  final Future<void> Function()? askBluetoothOn;

  /// Opens the paired-printer list. A test gives its own.
  final Future<void> Function(BuildContext context)? pickPrinter;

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
          if (widget.printer case final printer?) ...[
            _SheetHeading(l10n.labelPrinter),
            PrinterRow(
              prefs: printer,
              bluetoothOn: widget.bluetoothOn,
              askBluetoothOn: widget.askBluetoothOn,
              pickPrinter: widget.pickPrinter,
            ),
            const SizedBox(height: 18),
          ],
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
                    fontSize: 19,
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
                    fontSize: 12,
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

/// THE PRINTER, WHERE THE STICKER IS PRINTED
///
/// One row on top of the Print sticker sheet (owner, 28 Dec 2026): staff saw
/// "No label printer chosen. Pick one in Settings." or "Bluetooth is off"
/// and could do nothing, since Settings is for the owner. The row picks the
/// printer from the same list Settings shows, or asks the phone to turn
/// Bluetooth on.
class PrinterRow extends StatefulWidget {
  const PrinterRow({
    super.key,
    required this.prefs,
    this.bluetoothOn,
    this.askBluetoothOn,
    this.pickPrinter,
  });

  final LabelPrinterPrefs prefs;
  final Future<bool?> Function()? bluetoothOn;
  final Future<void> Function()? askBluetoothOn;
  final Future<void> Function(BuildContext context)? pickPrinter;

  @override
  State<PrinterRow> createState() => _PrinterRowState();
}

class _PrinterRowState extends State<PrinterRow> {
  /// Null: not known (yet), shown as on.
  bool? _on;
  late final AppLifecycleListener _back;

  @override
  void initState() {
    super.initState();
    // Back from the phone's Bluetooth question or settings.
    _back = AppLifecycleListener(onResume: _check);
    _check();
  }

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    bool? on;
    try {
      on = await (widget.bluetoothOn ?? _phoneBluetoothOn)();
    } catch (_) {
      on = null;
    }
    if (mounted) setState(() => _on = on);
  }

  static Future<bool?> _phoneBluetoothOn() => PluginBluetoothLink().isOn;

  Future<void> _turnOn() async {
    await (widget.askBluetoothOn ??
        () async => PluginBluetoothLink.askToTurnOn())();
    await _check();
  }

  Future<void> _pick() async {
    final pick = widget.pickPrinter;
    if (pick != null) {
      await pick(context);
    } else {
      await choosePrinter(context, widget.prefs);
    }
    await _check();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: widget.prefs,
      builder: (context, _) {
        final p = widget.prefs;
        final off = _on == false;
        final none = p.address.isEmpty;
        final needs = off || none;
        final String title;
        final String? sub;
        final String action;
        final IconData icon;
        final VoidCallback onTap;
        if (off) {
          title = l10n.lpSheetBtOff;
          sub = none
              ? l10n.lpSheetNoPrinter
              : (p.name.isEmpty ? p.address : p.name);
          action = l10n.lpSheetTurnOn;
          icon = Icons.bluetooth_disabled;
          onTap = _turnOn;
        } else if (none) {
          title = l10n.lpChoose;
          sub = l10n.lpSheetNoPrinter;
          action = l10n.lpSheetPick;
          icon = SolarIconsOutline.printer;
          onTap = _pick;
        } else {
          title = p.name.isEmpty ? p.address : p.name;
          sub = null;
          action = l10n.change;
          icon = SolarIconsOutline.printer;
          onTap = _pick;
        }
        return Material(
          key: Key(
            off ? 'lp-printer-off' : (none ? 'lp-printer-none' : 'lp-printer'),
          ),
          color: needs ? GreenWhite.soft : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: needs ? GreenWhite.green : GreenWhite.line,
              width: needs ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                child: Row(
                  children: [
                    Icon(icon, size: 24, color: GreenWhite.greenInk),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (sub != null)
                            Text(
                              sub,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    TextButton(
                      key: const Key('lp-printer-action'),
                      onPressed: onTap,
                      child: Text(action),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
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
    this.compact = false,
  });

  /// Smaller pictures (the sticker editor, where the sticker itself needs
  /// the room: owner, 28 Dec 2026).
  final bool compact;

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
    final data = StickerData.sampleFor(use)
        .forShop(shop: shopName, date: DateTime.now());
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
              compact: compact,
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
    this.compact = false,
  });

  final bool compact;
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
          padding: EdgeInsets.all(compact ? 6 : 8),
          child: SizedBox(
            width: compact ? 76 : 92,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: compact ? 34 : 56,
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: layout.widthMm / layout.heightMm,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0xFFCDE6C4)),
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
                SizedBox(height: compact ? 3 : 6),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 11 : 12,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                SizedBox(height: compact ? 2 : 3),
                // Same height with or without the mark, so the row lines up.
                SizedBox(
                  height: compact ? 16 : 18,
                  child: primary == null
                      ? null
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: GreenWhite.soft,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.fromBorderSide(
                              BorderSide(color: GreenWhite.edge),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            primary!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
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
