/// THE BILL'S DISCOUNT, ALL OF IT IN ONE BOX (owner, 2026-12-23)
///
/// First the shop's own groups (Family, Friends, Regular), each with what it
/// takes off and what the bill comes to: one tap gives it. Last "Your own
/// amount": rupees, a percent or the price agreed, with why. A shop with no
/// groups starts on its own amount.
///
/// Pops a group's name (String), or the amount, the reason, how it was typed
/// and the number typed (rupees, reason, DiscountTyped, number). Closed
/// without a pick it pops nothing, and the bill stays as it was.
library;

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../domain/common/money.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../theme/form_look.dart';
import '../../widgets/discount_sheet.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/shop_ui.dart' show kFindOver;

/// One group: its percent, what comes off this bill and what is left to pay.
typedef DiscountGroup = ({String name, num percent, num off, num total});

class SaleDiscountSheet extends StatefulWidget {
  const SaleDiscountSheet({
    super.key,
    required this.groups,
    required this.max,
    this.picked,
    this.amount = 0,
    this.reason = '',
    this.cost,
    this.tooLow,
    this.kind = DiscountTyped.rupees,
    this.typed = 0,
  });

  /// How the own amount on now was given: rupees, a percent (with [typed]
  /// the percent) or the price agreed (with [typed] the price).
  final DiscountTyped kind;
  final num typed;

  final List<DiscountGroup> groups;

  /// The group on the bill now.
  final String? picked;

  /// The most an own amount can be, and the own amount on the bill now.
  final num max;
  final num amount;
  final String reason;
  final num? cost;

  /// For a person who may not see [cost]: whether a total is under what
  /// the shop paid, said with no amount (flow review 23).
  final bool Function(num after)? tooLow;

  @override
  State<SaleDiscountSheet> createState() => _SaleDiscountSheetState();
}

class _SaleDiscountSheetState extends State<SaleDiscountSheet> {
  late bool _own = widget.groups.isEmpty || widget.amount > 0;
  String _find = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_own) {
      return DiscountSheet(
        max: widget.max,
        title: l10n.discountOwnAmount,
        finalPrice: true,
        cost: widget.cost,
        tooLow: widget.tooLow,
        amount: widget.amount,
        reason: widget.reason,
        kind: widget.kind,
        typed: widget.typed,
        reportKind: true,
        onBack: widget.groups.isEmpty
            ? null
            : () => setState(() => _own = false),
      );
    }
    final wanted = _find.trim().toLowerCase();
    return InputSheet(
      title: Text(l10n.discount),
      closable: true,
      content: Column(
        key: const Key('sale-discount-type'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          // The shop's own groups: a find box once there are many.
          if (widget.groups.length > kFindOver)
            TextField(
              key: const Key('sale-discount-find'),
              decoration: const InputDecoration(
                prefixIcon: Icon(SolarIconsOutline.magnifier, size: 20),
              ),
              onChanged: (v) => setState(() => _find = v),
            ),
          for (final g in widget.groups)
            if (g.name == widget.picked ||
                g.name.toLowerCase().contains(wanted))
              _Choice(
                key: Key('discount-type-${g.name}'),
                picked: g.name == widget.picked,
                name: g.name,
                note: '${g.percent}%',
                off: '− ${rupees(g.off)}',
                end: Text(
                  rupees(g.total),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                onTap: () => Navigator.of(context).pop(g.name),
              ),
          _Choice(
            key: const Key('bill-discount-own'),
            picked: false,
            name: l10n.discountOwnAmount,
            end: const Icon(SolarIconsOutline.altArrowRight, size: 18),
            onTap: () => setState(() => _own = true),
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.picked,
    required this.name,
    required this.end,
    required this.onTap,
    this.note = '',
    this.off = '',
  });

  final bool picked;
  final String name;
  final String note;
  final String off;
  final Widget end;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return Semantics(
      selected: picked,
      button: true,
      child: Material(
        color: picked ? look.soft : AppTheme.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: picked ? look.brand : look.stepOff),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: name,
                        children: [
                          if (note.isNotEmpty)
                            TextSpan(
                              text: '  $note',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (off.isNotEmpty)
                    Text(
                      off,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: look.accentInk,
                      ),
                    ),
                  end,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
