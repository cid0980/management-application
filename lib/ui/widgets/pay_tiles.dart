import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../l10n/value_labels.dart';
import '../theme/app_theme.dart';
import '../theme/form_look.dart';

/// The picture of each way to pay, the same on every form and sheet.
const Map<String, IconData> kPayIcons = {
  'Cash': SolarIconsOutline.banknote2,
  'UPI': SolarIconsOutline.smartphone,
  'Card': SolarIconsOutline.card,
  'Split': SolarIconsOutline.pieChart2,
  'Finance': SolarIconsOutline.documentText,
  'Wallet': SolarIconsOutline.wallet,
  // Wallet credit nobody paid for.
  'free': SolarIconsOutline.gift,
  // An advance paid two ways, given back the same two ways.
  'Same way': SolarIconsOutline.restart,
};

/// The picture beside a word in a row of choices: a way to pay, a kind of
/// card, or null for a word that has none.
IconData? choiceIconOf(Object? value) =>
    kPayIcons[value] ??
    switch (value) {
      'Debit' || 'Credit' => SolarIconsOutline.card,
      _ => null,
    };

/// HOW IT WAS PAID: square tiles, a picture and a word each, all in sight
/// (owner, 2026-12-29: no round buttons here, and the same in Buy phone,
/// Repair and Sales). The picked one has a dark line round it.
///
/// Only for ways that have a picture ([kPayIcons]).
class PayTiles extends StatelessWidget {
  const PayTiles({
    super.key,
    required this.ways,
    required this.picked,
    required this.keyOf,
    required this.onPicked,
    this.labelOf,
  });

  final List<String> ways;

  /// Null: nothing is picked yet.
  final String? picked;
  final Key Function(String way) keyOf;
  final ValueChanged<String> onPicked;

  /// A way's words; the shop's word for it when not given.
  final String Function(String way)? labelOf;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (i, way) in ways.indexed) ...[
        if (i > 0) SizedBox(width: ways.length > 4 ? 6 : 8),
        Expanded(
          child: Semantics(
            button: true,
            selected: picked == way,
            child: Material(
              color: AppTheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: picked == way
                    ? BorderSide(color: context.look.ink, width: 2)
                    : BorderSide(color: context.look.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: keyOf(way),
                onTap: () => onPicked(way),
                child: SizedBox(
                  height: 70,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(kPayIcons[way], size: 22, color: context.look.ink),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            labelOf?.call(way) ?? shopValue(context, way),
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: context.look.ink,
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
        ),
      ],
    ],
  );
}
