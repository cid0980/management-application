import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:provider/provider.dart';

import '../../domain/devices/tac_registry.dart';
import '../../domain/inventory/imei.dart';
import '../../l10n/l10n.dart';
import 'imei_scan.dart';
import '../theme/form_look.dart';
import '../theme/green_white.dart';
import '../theme/shop_icons.dart';

/// WHAT THE SCAN AT THE TOP OF A FORM FOUND
///
/// Kept by the form (not by the card) because the Buy phone form is steps: the
/// card is built again on each step, and what it found must survive that.
class ImeiScanStatus extends ChangeNotifier {
  String imei = '';
  bool looking = false;

  /// There is a model table to ask. False on a build without one.
  bool asked = true;

  /// What the table said. Null with [checked] true is "not in the table".
  TacEntry? entry;
  bool checked = true;

  /// A box already holds a different brand or model than the table says.
  bool differs = false;

  void _change(void Function() f) {
    f();
    notifyListeners();
  }
}

/// SCAN FIRST, THE FORM FILLS ITSELF
///
/// Every form that asks for an IMEI starts with this card. The person scans
/// the phone and the IMEI, brand and model are filled in below; they only type
/// what the scan could not tell (a model not in the table, a colour, a price).
///
/// The table only fills what is empty: something typed is never replaced
/// (see [planTacFill]); when it disagrees, the card says so and offers it.
class ImeiScanCard extends StatelessWidget {
  const ImeiScanCard({
    super.key,
    required this.status,
    required this.onImei,
    required this.onFill,
    required this.brand,
    required this.model,
    required this.shopBrands,
    this.hint,
    this.scan,
  });

  final ImeiScanStatus status;

  /// The camera step. Tests replace it; the app uses [scanImeiPair].
  final Future<(String, String?)?> Function(BuildContext context)? scan;

  /// Put the scanned numbers in the IMEI boxes.
  final void Function(String first, String? second) onImei;

  /// Put brand and/or model in their boxes; null leaves a box alone.
  final void Function(String? brand, String? model) onFill;

  /// What the boxes hold now, so a scan never replaces typed words.
  final String Function() brand;
  final String Function() model;
  final Iterable<String> Function() shopBrands;

  /// Where to point the camera when it is not a box or sticker.
  final String? hint;

  Future<void> _scan(BuildContext context) async {
    TacRegistry? tacs;
    try {
      tacs = context.read<TacRegistry>();
    } on ProviderNotFoundException {
      tacs = null;
    }
    final pair =
        await (scan?.call(context) ?? scanImeiPair(context, hint: hint));
    if (pair == null) return;
    final (first, second) = pair;
    // The numbers go in at once; the model follows when the table answers.
    onImei(first, second);
    status._change(() {
      status.imei = normalizeImei(first);
      status.asked = tacs != null;
      status.looking = tacs != null;
      status.entry = null;
      status.checked = true;
      status.differs = false;
    });
    if (tacs == null) return;
    final answer = await tacs.find(first);
    final entry = answer.entry;
    if (entry == null) {
      status._change(() {
        status.looking = false;
        status.entry = null;
        status.checked = answer.checked;
      });
      return;
    }
    final fill = planTacFill(
      entry,
      brand: brand(),
      model: model(),
      shopBrands: shopBrands(),
    );
    if (fill.brand != null || fill.model != null) {
      onFill(fill.brand, fill.model);
    }
    status._change(() {
      status.looking = false;
      status.entry = entry;
      status.checked = true;
      status.differs = fill.differs;
    });
  }

  void _useTable() {
    final entry = status.entry;
    if (entry == null) return;
    final all = planTacFill(
      entry,
      brand: '',
      model: '',
      shopBrands: shopBrands(),
    );
    onFill(all.brand, all.model);
    status._change(() => status.differs = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final look = context.look;
    return ListenableBuilder(
      listenable: status,
      builder: (context, _) {
        final scanned = status.imei.isNotEmpty;
        final entry = status.entry;
        Widget result;
        if (!scanned || !status.asked) {
          result = const SizedBox.shrink();
        } else if (status.looking) {
          result = Row(
            key: const Key('imei-top-result'),
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: look.brandMark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(l10n.imeiTopLooking)),
            ],
          );
        } else {
          final String text;
          final IconData icon;
          if (entry != null) {
            text = status.differs
                ? l10n.imeiTopDiffers(entry.device)
                : l10n.imeiTopFound(entry.device);
            icon = status.differs
                ? SolarIconsOutline.infoCircle
                : SolarIconsOutline.checkCircle;
          } else {
            text = status.checked ? l10n.imeiTopNotFound : l10n.imeiTopCouldNot;
            icon = SolarIconsOutline.pen;
          }
          result = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                key: const Key('imei-top-result'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(text)),
                ],
              ),
              if (status.differs)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    key: const Key('imei-top-use'),
                    style: TextButton.styleFrom(
                      foregroundColor: look.greenWhite
                          ? look.onBrandPill
                          : look.brandMark,
                    ),
                    onPressed: _useTable,
                    child: Text(l10n.imeiTopUse),
                  ),
                ),
            ],
          );
        }
        final badDigit =
            scanned && status.imei.length == 15 && !passesLuhn(status.imei);
        // Sheet 1 (owner's pick, 2026-12-08): a forest row at the top of
        // the form — the scanner mark, what it does, a lime Scan pill.
        // The calm look: a grey card with a black Scan pill (2026-12-29).
        final calm = look.calm;
        final onForest = calm ? look.ink : look.onBrand;
        final muted = calm ? look.inkMuted : look.onBrandMuted;
        return Container(
          key: const Key('imei-top-card'),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: BoxDecoration(
            color: calm ? look.track : look.brand,
            borderRadius: BorderRadius.circular(16),
            border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
          ),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: onForest),
            child: IconTheme.merge(
              data: IconThemeData(color: onForest),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        ShopIcons.scan,
                        size: 24,
                        color: calm ? look.ink : look.brandMark,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.imeiTopTitle,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              scanned
                                  ? 'IMEI   ${status.imei}'
                                  : l10n.imeiTopBody,
                              key: scanned
                                  ? const Key('imei-top-number')
                                  : null,
                              style: TextStyle(
                                fontSize: 11,
                                color: scanned ? onForest : muted,
                                fontWeight: scanned ? FontWeight.w600 : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        key: const Key('imei-scan-top'),
                        style: FilledButton.styleFrom(
                          backgroundColor: calm ? look.ink : look.brandPill,
                          foregroundColor: calm
                              ? look.onBrand
                              : look.onBrandPill,
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          minimumSize: const Size(0, 36),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          textStyle: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(fontSize: 12),
                        ),
                        onPressed: () => _scan(context),
                        child: Text(scanned ? l10n.imeiTopAgain : l10n.tabScan),
                      ),
                    ],
                  ),
                  if (scanned) ...[
                    const SizedBox(height: 10),
                    result,
                    if (badDigit) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.imeiTopCheckDigit,
                        key: const Key('imei-top-digit'),
                        style: TextStyle(
                          // Pale red cannot be read on the bright green.
                          color: calm
                              ? Theme.of(context).colorScheme.error
                              : look.greenWhite
                              ? look.onBrand
                              : const Color(0xFFFCA5A5),
                          fontWeight: look.greenWhite ? FontWeight.w700 : null,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
