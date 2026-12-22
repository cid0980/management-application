import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/common/money.dart';
import '../../../domain/reports/cash_book.dart';
import '../../theme/green_white.dart';

/// THE CHARTS ON REPORTS (look B, owner 2026-12-22)
///
/// Only drawing: every figure comes in from the cards, and each card still
/// says its amounts in words. Money in is green, money out is black.
const Color chartIn = Color(0xFF2EA80F);
const Color chartOut = GreenWhite.night;

/// A round number at or over [v], for the top of an axis: 7,600 → 8,000.
double niceTop(num v) {
  if (v <= 0) return 1;
  final step = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
  for (final m in const [1, 2, 4, 5, 8, 10]) {
    if (m * step >= v) return m * step;
  }
  return 10 * step;
}

TextPainter _words(
  String text, {
  double size = 11,
  Color color = GreenWhite.inkMuted,
  FontWeight weight = FontWeight.w500,
  double? maxWidth,
}) {
  TextPainter lay(double s) => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: s,
        color: color,
        fontWeight: weight,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  final p = lay(size);
  // A long amount is written smaller rather than over its neighbour.
  if (maxWidth == null || p.width <= maxWidth) return p;
  return lay(size * maxWidth / p.width);
}

/// Money over time as a line. One point per value, in the middle of its slot
/// of [slots], so days still to come are left empty on the right.
class TrendPainter extends CustomPainter {
  TrendPainter({
    required this.values,
    required this.slots,
    this.picked,
    this.axis = false,
    this.color = chartIn,
    this.surface = GreenWhite.surface,
  });

  final List<double> values;
  final int slots;

  /// The day tapped: a dot on it and a thin line down.
  final int? picked;

  /// Two light lines with their amounts.
  final bool axis;
  final Color color;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || slots == 0) return;
    final top = niceTop(values.fold<double>(0, math.max));
    final base = size.height - 1;
    final high = base - (axis ? 18 : 6);
    double y(double v) => base - math.max(v, 0) / top * high;
    final slot = size.width / slots;
    double x(int i) => slot * i + slot / 2;
    final thin = Paint()
      ..color = GreenWhite.line
      ..strokeWidth = 1;
    if (axis) {
      for (final v in [0.0, top / 2, top]) {
        canvas.drawLine(Offset(0, y(v)), Offset(size.width, y(v)), thin);
      }
    }
    final line = Path()..moveTo(x(0), y(values[0]));
    for (var i = 1; i < values.length; i++) {
      line.lineTo(x(i), y(values[i]));
    }
    final last = values.length - 1;
    canvas.drawPath(
      Path.from(line)
        ..lineTo(x(last), base)
        ..lineTo(x(0), base)
        ..close(),
      Paint()..color = color.withValues(alpha: 0.12),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    if (axis) {
      for (final v in [top / 2, top]) {
        final t = _words(rupees(v));
        t.paint(canvas, Offset(size.width - t.width, y(v) - t.height - 1));
      }
    }
    final at = picked ?? last;
    if (at > last) return;
    final dot = Offset(x(at), y(values[at]));
    if (picked != null) {
      canvas.drawLine(
        Offset(dot.dx, base),
        dot,
        Paint()
          ..color = GreenWhite.inkMuted
          ..strokeWidth = 1,
      );
    }
    canvas.drawCircle(dot, 6, Paint()..color = surface);
    canvas.drawCircle(dot, 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(TrendPainter old) =>
      old.values != values || old.picked != picked || old.slots != slots;
}

/// How the profit adds up: each part stands on the one before it, what is
/// taken off hangs down, and the last column is what is left.
class ProfitSteps extends StatelessWidget {
  const ProfitSteps({super.key, required this.parts, required this.totalLabel});

  /// Each part and its amount, below zero for what is taken off.
  final List<(String, num)> parts;
  final String totalLabel;

  @override
  Widget build(BuildContext context) {
    final names = [for (final p in parts) p.$1, totalLabel];
    return Column(
      children: [
        CustomPaint(
          size: const Size(double.infinity, 140),
          painter: _StepsPainter([for (final p in parts) p.$2.toDouble()]),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final n in names)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      n,
                      style: const TextStyle(
                        fontSize: 11,
                        color: GreenWhite.inkMuted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _StepsPainter extends CustomPainter {
  _StepsPainter(this.parts);

  final List<double> parts;

  @override
  void paint(Canvas canvas, Size size) {
    // Where each column starts and ends, the total last from zero.
    final spans = <(double, double)>[];
    var run = 0.0;
    for (final p in parts) {
      spans.add((run, run + p));
      run += p;
    }
    spans.add((0, run));
    var low = 0.0;
    var high = 0.0;
    for (final (a, b) in spans) {
      low = math.min(low, math.min(a, b));
      high = math.max(high, math.max(a, b));
    }
    if (high == low) return;
    const head = 18.0;
    final room = size.height - head - 1;
    double y(double v) => head + (high - v) / (high - low) * room;
    final slot = size.width / spans.length;
    final w = math.min(24.0, slot * 0.6);
    final thin = Paint()
      ..color = const Color(0xFFC9D1CB)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, y(0)), Offset(size.width, y(0)), thin);
    for (final (i, (a, b)) in spans.indexed) {
      final x = slot * i + (slot - w) / 2;
      if (i < spans.length - 1) {
        canvas.drawLine(Offset(x + w, y(b)), Offset(x + slot, y(b)), thin);
      }
      final up = y(math.max(a, b));
      final down = math.max(y(math.min(a, b)), up + 2);
      // Nothing made: the amount says 0, no bar.
      if (a != b) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(x, up, x + w, down),
            const Radius.circular(3),
          ),
          Paint()..color = b < a ? chartOut : chartIn,
        );
      }
      final t = _words(
        rupees(b - a),
        color: GreenWhite.ink,
        weight: FontWeight.w600,
        maxWidth: slot - 4,
      );
      t.paint(canvas, Offset(x + w / 2 - t.width / 2, up - t.height - 2));
    }
  }

  @override
  bool shouldRepaint(_StepsPainter old) => old.parts != parts;
}

/// Money in above the line and money out under it, a pair for each day of the
/// period. A long period puts several days in one pair, so all of it shows.
class InOutChart extends StatelessWidget {
  const InOutChart({super.key, required this.book});

  final CashBook book;

  static const _most = 31;

  List<DayFlow> get _pairs {
    final from = book.range.start;
    // Counted in UTC: no day is an hour short.
    int at(DateTime d) => DateTime.utc(
      d.year,
      d.month,
      d.day,
    ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
    final days = at(book.range.end) + 1;
    final each = (days / _most).ceil();
    final inn = List<num>.filled((days / each).ceil(), 0);
    final out = List<num>.filled(inn.length, 0);
    for (final d in book.byDay) {
      final i = (at(d.day) ~/ each).clamp(0, inn.length - 1);
      inn[i] += d.moneyIn;
      out[i] += d.moneyOut;
    }
    return [
      for (var i = 0; i < inn.length; i++)
        DayFlow(
          DateTime(from.year, from.month, from.day + i * each),
          inn[i],
          out[i],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pairs = _pairs;
    return Column(
      children: [
        CustomPaint(
          key: const Key('cashbook-chart'),
          size: const Size(double.infinity, 130),
          painter: _InOutPainter(pairs),
        ),
        const SizedBox(height: 6),
        ChartDays([for (final p in pairs) p.day]),
      ],
    );
  }
}

class _InOutPainter extends CustomPainter {
  _InOutPainter(this.pairs);

  final List<DayFlow> pairs;

  @override
  void paint(Canvas canvas, Size size) {
    final mostIn = pairs.fold<num>(0, (m, d) => math.max(m, d.moneyIn));
    final mostOut = pairs.fold<num>(0, (m, d) => math.max(m, d.moneyOut));
    if (mostIn + mostOut <= 0) return;
    // One scale for both, so a tall black bar really is as much money.
    final scale = (size.height - 2) / (mostIn + mostOut);
    final zero = 1 + mostIn * scale;
    final slot = size.width / pairs.length;
    final w = math.max(1.5, math.min(24.0, slot - 3));
    void bar(double x, num amount, {required bool up}) {
      if (amount <= 0) return;
      final h = math.max(2.0, amount * scale);
      final r = Radius.circular(math.min(3, w / 2));
      canvas.drawRRect(
        up
            ? RRect.fromRectAndCorners(
                Rect.fromLTWH(x, zero - h, w, h),
                topLeft: r,
                topRight: r,
              )
            : RRect.fromRectAndCorners(
                Rect.fromLTWH(x, zero, w, h),
                bottomLeft: r,
                bottomRight: r,
              ),
        Paint()..color = up ? chartIn : chartOut,
      );
    }

    for (final (i, d) in pairs.indexed) {
      final x = slot * i + (slot - w) / 2;
      bar(x, d.moneyIn, up: true);
      bar(x, d.moneyOut, up: false);
    }
    canvas.drawLine(
      Offset(0, zero),
      Offset(size.width, zero),
      Paint()
        ..color = const Color(0xFFC9D1CB)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_InOutPainter old) => old.pairs != pairs;
}

/// The first, middle and last day under a chart.
class ChartDays extends StatelessWidget {
  const ChartDays(this.days, {super.key});

  final List<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    String label(DateTime d) => '${d.day}/${d.month}';
    if (days.isEmpty) return const SizedBox.shrink();
    if (days.length == 1) {
      return Center(child: Text(label(days.single), style: style));
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label(days.first), style: style),
        if (days.length > 2) Text(label(days[days.length ~/ 2]), style: style),
        Text(label(days.last), style: style),
      ],
    );
  }
}

/// Parts of one whole as a ring, a small gap between them.
class RingPainter extends CustomPainter {
  RingPainter(this.parts);

  final List<(num, Color)> parts;

  @override
  void paint(Canvas canvas, Size size) {
    final some = [
      for (final p in parts)
        if (p.$1 > 0) p,
    ];
    final total = some.fold<num>(0, (t, p) => t + p.$1);
    if (total <= 0) return;
    const thick = 18.0;
    final r = (size.shortestSide - thick) / 2;
    final box = Rect.fromCircle(center: size.center(Offset.zero), radius: r);
    final gap = some.length > 1 ? 2 / r : 0.0;
    var from = -math.pi / 2;
    for (final (amount, color) in some) {
      final sweep = amount / total * math.pi * 2;
      canvas.drawArc(
        box,
        from + gap / 2,
        math.max(sweep - gap, 0.01),
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = thick,
      );
      from += sweep;
    }
  }

  @override
  bool shouldRepaint(RingPainter old) => old.parts != parts;
}

/// What a colour on a chart means.
class ChartKey extends StatelessWidget {
  const ChartKey(this.items, {super.key});

  final List<(Color, String)> items;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 14,
    runSpacing: 4,
    children: [
      for (final (color, text) in items)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ChartSwatch(color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(text, style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ),
    ],
  );
}

class ChartSwatch extends StatelessWidget {
  const ChartSwatch(this.color, {super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(3),
    ),
  );
}

/// One thin bar, [share] of the width (0 to 1).
class ShareBar extends StatelessWidget {
  const ShareBar({super.key, required this.share, this.color = chartIn});

  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: LinearProgressIndicator(
      value: share.clamp(0, 1),
      minHeight: 8,
      backgroundColor: GreenWhite.surfaceMuted,
      color: color,
    ),
  );
}
