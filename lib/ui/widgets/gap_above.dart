import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// [gap] over [child], and nothing at all while the child draws nothing
/// (owner, 2026-12-30: no space for nothing). A part of a page that hides
/// itself used to leave its gap behind, and four of them made a hole.
class GapAbove extends SingleChildRenderObjectWidget {
  const GapAbove({super.key, required this.gap, required Widget super.child});

  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderGapAbove(gap);

  @override
  void updateRenderObject(BuildContext context, RenderGapAbove renderObject) =>
      renderObject.gap = gap;
}

class RenderGapAbove extends RenderShiftedBox {
  RenderGapAbove(this._gap) : super(null);

  double _gap;
  set gap(double v) {
    if (v == _gap) return;
    _gap = v;
    markNeedsLayout();
  }

  double _with(double height) => height == 0 ? 0 : height + _gap;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _with(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _with(super.computeMaxIntrinsicHeight(width));

  BoxConstraints _inner(BoxConstraints c) =>
      c.copyWith(minHeight: 0, maxHeight: double.infinity);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final s = child!.getDryLayout(_inner(constraints));
    return constraints.constrain(Size(s.width, _with(s.height)));
  }

  @override
  void performLayout() {
    child!.layout(_inner(constraints), parentUsesSize: true);
    final s = child!.size;
    size = constraints.constrain(Size(s.width, _with(s.height)));
    (child!.parentData! as BoxParentData).offset = Offset(
      0,
      s.height == 0 ? 0 : _gap,
    );
  }
}
