import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// THE WORDS ON A BUTTON STAY ON ONE LINE
///
/// The owner's rule (30 Dec 2026: "always only one line in button, no two
/// line. For all buttons"). What is inside a button is laid out as wide as
/// it is on one line; when the button is narrower than that, all of it is
/// drawn smaller until it fits. Words are never cut and never wrap.
///
/// The app's theme puts it inside every Material button
/// (AppTheme.pressDip), so no button has to ask for it.
class OneLine extends SingleChildRenderObjectWidget {
  const OneLine({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => RenderOneLine();
}

class RenderOneLine extends RenderProxyBox {
  double _scale = 1;

  /// How much smaller the inside is drawn; 1 when it fits as it is.
  double get scale => _scale;

  /// How wide the inside is laid out, and how big it is then drawn.
  (BoxConstraints, double) _plan(BoxConstraints c) {
    final wide = child!.getMaxIntrinsicWidth(double.infinity);
    if (!c.hasBoundedWidth || wide <= c.maxWidth || wide == 0) return (c, 1);
    final s = c.maxWidth / wide;
    return (BoxConstraints(maxWidth: wide.ceilToDouble()), s);
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    final (inner, s) = _plan(constraints);
    c.layout(inner, parentUsesSize: true);
    _scale = s == 1 ? 1 : math.min(1, constraints.maxWidth / c.size.width);
    size = constraints.constrain(c.size * _scale);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.smallest;
    final (inner, s) = _plan(constraints);
    final dry = c.getDryLayout(inner);
    final by = s == 1 ? 1.0 : math.min(1.0, constraints.maxWidth / dry.width);
    return constraints.constrain(dry * by);
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final c = child;
    if (c == null) return null;
    final (inner, s) = _plan(constraints);
    final at = c.getDryBaseline(inner, baseline);
    return at == null ? null : at * s;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final at = child?.getDistanceToActualBaseline(baseline);
    return at == null ? null : at * _scale;
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.scaleByDouble(_scale, _scale, 1, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: Matrix4.diagonal3Values(_scale, _scale, 1),
        position: position,
        hitTest: (result, at) => super.hitTestChildren(result, position: at),
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.diagonal3Values(_scale, _scale, 1),
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }
}
