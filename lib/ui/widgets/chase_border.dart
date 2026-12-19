import 'package:flutter/material.dart';

import '../theme/green_white.dart';

/// A short green light that runs round the edge of a box, over and over, so
/// the eye finds it (owner, 2026-12-19: Home's "Get your shop ready"). It is
/// drawn on top of [child] and takes no taps and no room. On a phone set to
/// show no motion there is no light, only the box's own thin line.
class ChaseBorder extends StatefulWidget {
  const ChaseBorder({super.key, required this.child, this.radius = 18});

  final Widget child;
  final double radius;

  /// Tests turn this off: the light goes round once and stops, because a
  /// test that waits for the page to be still would wait for ever.
  @visibleForTesting
  static bool loops = true;

  @override
  State<ChaseBorder> createState() => _ChaseBorderState();
}

class _ChaseBorderState extends State<ChaseBorder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4000),
  );
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_still) {
      _c.stop();
    } else if (ChaseBorder.loops) {
      if (!_c.isAnimating) _c.repeat();
    } else if (_c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      if (!_still)
        Positioned.fill(
          child: IgnorePointer(
            // Only the light is drawn again each frame, not the box.
            child: RepaintBoundary(
              child: CustomPaint(painter: _ChasePainter(_c, widget.radius)),
            ),
          ),
        ),
    ],
  );
}

class _ChasePainter extends CustomPainter {
  _ChasePainter(this.turn, this.radius) : super(repaint: turn);

  final Animation<double> turn;
  final double radius;

  /// How much of the way round the light and its tail cover.
  static const double _length = 0.22;
  static const int _pieces = 28;
  static const double _width = 2;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.shortestSide <= _width) return;
    final edge = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(_width / 2),
          Radius.circular(radius - _width / 2),
        ),
      );
    final way = edge.computeMetrics().first;
    final total = way.length;
    final step = total * _length / _pieces;
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width;
    // From the faint end of the tail to the bright front.
    for (var i = 0; i < _pieces; i++) {
      final from = (turn.value * total - (_pieces - i) * step) % total;
      final to = from + step;
      brush.color = GreenWhite.green.withValues(alpha: (i + 1) / _pieces);
      canvas.drawPath(way.extractPath(from, to), brush);
      // Past the start of the path: the rest is drawn from there.
      if (to > total) canvas.drawPath(way.extractPath(0, to - total), brush);
    }
  }

  @override
  bool shouldRepaint(_ChasePainter old) =>
      old.turn != turn || old.radius != radius;
}
