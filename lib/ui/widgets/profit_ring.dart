import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../domain/common/money.dart';
import '../theme/app_theme.dart';
import '../theme/form_look.dart';
import '../theme/green_white.dart';
import 'field_help.dart' show HelpButton;

/// WHERE THE SELLING PRICE GOES, AS A RING (owner, 2026-12-29)
///
/// What was spent, part by part, and what is left: the profit, the only
/// green part. The same ring in Buy phone and in a repair. The share is in
/// the middle; the amounts are beside it. Until the prices are typed
/// ([known]) there is a dash, never a false 100%. A
/// price under the cost shows the loss in red, and the ring is the cost.
class ProfitRing extends StatelessWidget {
  const ProfitRing({
    super.key,
    required this.price,
    required this.priceName,
    required this.cost,
    required this.profit,
    required this.known,
    required this.parts,
    required this.help,
    this.amountKey,
    this.isLoss,
  });

  final num price;
  final String priceName;
  final num cost;
  final num profit;
  final bool known;

  /// The costs, amount and colour.
  final List<(num, Color)> parts;

  /// Behind the (i) beside the name.
  final String help;
  final Key? amountKey;

  /// The job's own rule for a loss; under zero when not given.
  final bool? isLoss;

  static const Color paid = Color(0xFF111111);
  static const Color repairs = Color(0xFF1F5A16);
  static const Color other = Color(0xFFA6DB98);
  static const Color empty = Color(0xFFE4F5DE);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final look = context.look;
    final loss = known && (isLoss ?? profit < 0);
    final margin = price > 0 ? profit / price : 0;
    final red = context.shopColors.stop;
    // [most]: the widest the amount may be; a big amount in a narrow box
    // gets smaller, never past the edge.
    Widget fact(String name, num amount, double most) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: TextStyle(fontSize: 13, color: look.inkMuted),
            ),
          ),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: most),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                amount > 0 ? rupees(amount) : '—',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: look.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 14),
      // A narrow box (a small phone, a repair's Costs fold) gets a smaller
      // ring, so the amounts beside it still fit (build 419 overflowed at
      // 320 wide).
      child: LayoutBuilder(
        builder: (context, box) {
          final ring = (box.maxWidth - 16 - 110).clamp(72.0, 124.0).toDouble();
          final most = (box.maxWidth - ring - 16 - 6)
              .clamp(24.0, 200.0)
              .toDouble();
          return Row(
            children: [
              SizedBox.square(
                dimension: ring,
                child: CustomPaint(
                  painter: _RingPainter([
                    if (known) ...[
                      ...parts,
                      if (!loss) (profit, GreenWhite.green),
                    ],
                  ]),
                  child: Center(
                    child: SizedBox(
                      width: ring * 0.65,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              !known
                                  ? '—'
                                  : loss
                                  ? l10n.lossWord
                                  : '${(margin * 100).round()}%',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                                color: loss ? red : look.ink,
                              ),
                            ),
                            if (!loss)
                              Text(
                                l10n.profitWord,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: look.inkMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            loss ? l10n.lossWord : l10n.profitTitle,
                            style: TextStyle(
                              fontSize: 13,
                              color: look.inkMuted,
                            ),
                          ),
                        ),
                        HelpButton(
                          title: l10n.profitTitle,
                          body: help,
                          size: 18,
                        ),
                      ],
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        !known
                            ? '—'
                            : '${loss ? '−' : ''}'
                                  '${rupees(profit.abs())}',
                        key: amountKey,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          color: loss
                              ? red
                              : known
                              ? context.shopColors.good
                              : look.ink,
                        ),
                      ),
                    ),
                    fact(priceName, price, most),
                    fact(l10n.totalCost, cost, most),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One line under the ring: its colour, its name, its amount.
class RingLegendRow extends StatelessWidget {
  const RingLegendRow({
    super.key,
    required this.name,
    this.colour,
    this.help,
    this.amount,
  });

  final String name;

  /// The part of the ring it is. Null where there is no ring.
  final Color? colour;
  final String? help;

  /// Null: not for this person to see.
  final num? amount;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 44),
    child: Row(
      children: [
        if (colour case final c?) ...[
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
        ],
        // Takes the whole rest, so every amount ends at the same edge.
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  name,
                  style: TextStyle(fontSize: 14, color: context.look.ink),
                ),
              ),
              if (help case final h?)
                HelpButton(title: name, body: h, size: 18),
            ],
          ),
        ),
        if (amount case final a?)
          Text(
            rupees(a),
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: context.look.ink,
            ),
          ),
      ],
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.parts);

  /// Amount and colour, clockwise from the top. None: an empty grey ring.
  final List<(num, Color)> parts;

  static const double _stroke = 16;
  static const double _gap = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.shortestSide - _stroke) / 2;
    final centre = size.center(Offset.zero);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;
    final shown = [
      for (final p in parts)
        if (p.$1 > 0) p,
    ];
    final whole = shown.fold<double>(0, (sum, p) => sum + p.$1);
    if (whole <= 0) {
      canvas.drawCircle(centre, radius, brush..color = ProfitRing.empty);
      return;
    }
    final box = Rect.fromCircle(center: centre, radius: radius);
    final gap = shown.length > 1 ? _gap / radius : 0.0;
    var from = -math.pi / 2;
    for (final (amount, colour) in shown) {
      final sweep = amount / whole * 2 * math.pi;
      canvas.drawArc(
        box,
        from,
        // A very small part is still seen.
        math.max(sweep - gap, 1 / radius),
        false,
        brush..color = colour,
      );
      from += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) {
    if (old.parts.length != parts.length) return true;
    for (var i = 0; i < parts.length; i++) {
      if (old.parts[i] != parts[i]) return true;
    }
    return false;
  }
}
