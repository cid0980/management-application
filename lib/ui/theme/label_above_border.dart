import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// THE FIELD OF THE DESIGN: ITS NAME ABOVE A WHITE BOX (boards, 2026-12-08)
///
/// Material puts a field's name inside its box, or on its border line. The
/// owner's boards put it above the box, bold, with the box plain white
/// underneath. This border draws the white box [labelSpace] below the top of
/// the field and [belowSpace] above its bottom, so the floating name (always
/// floating, see the theme) sits in the strip above it. Material centres the
/// typed words on the whole field, so the two strips are near the same size
/// and the words land in the middle of the box; the strip under it is the
/// gap before the next field.
class LabelAboveBorder extends InputBorder {
  const LabelAboveBorder({
    super.borderSide = const BorderSide(color: Color(0xFFDDE3D8)),
    this.radius = 14,
    this.fill = Colors.white,
  });

  /// The strip above the box the field's name sits in.
  static const double labelSpace = 13;

  /// The strip under the box.
  static const double belowSpace = 9;

  final double radius;
  final Color fill;

  @override
  bool get isOutline => true;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(borderSide.width);

  @override
  LabelAboveBorder copyWith({BorderSide? borderSide}) => LabelAboveBorder(
    borderSide: borderSide ?? this.borderSide,
    radius: radius,
    fill: fill,
  );

  @override
  ShapeBorder scale(double t) => LabelAboveBorder(
    borderSide: borderSide.scale(t),
    radius: radius * t,
    fill: fill,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is LabelAboveBorder) {
      return LabelAboveBorder(
        borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
        radius: lerpDouble(a.radius, radius, t)!,
        fill: Color.lerp(a.fill, fill, t)!,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is LabelAboveBorder) {
      return LabelAboveBorder(
        borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
        radius: lerpDouble(radius, b.radius, t)!,
        fill: Color.lerp(fill, b.fill, t)!,
      );
    }
    return super.lerpTo(b, t);
  }

  Rect _box(Rect rect) => Rect.fromLTRB(
    rect.left,
    rect.top + labelSpace,
    rect.right,
    rect.bottom - belowSpace,
  );

  RRect _rrect(Rect rect) =>
      RRect.fromRectAndRadius(_box(rect), Radius.circular(radius));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_rrect(rect).deflate(borderSide.width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_rrect(rect));

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    final rr = _rrect(rect);
    canvas.drawRRect(rr, Paint()..color = fill);
    if (borderSide.style == BorderStyle.none) return;
    canvas.drawRRect(
      rr.deflate(borderSide.width / 2),
      borderSide.toPaint()..style = PaintingStyle.stroke,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LabelAboveBorder &&
      other.borderSide == borderSide &&
      other.radius == radius &&
      other.fill == fill;

  @override
  int get hashCode => Object.hash(borderSide, radius, fill);
}

/// An icon at the start or end of a themed field, moved down into the
/// middle of the white box: Material centres it on the whole field.
Widget? boxIcon(Widget? icon) => icon == null
    ? null
    : Padding(
        padding: const EdgeInsets.only(
          top: LabelAboveBorder.labelSpace - LabelAboveBorder.belowSpace,
        ),
        child: icon,
      );
