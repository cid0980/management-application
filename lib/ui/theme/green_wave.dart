import 'package:flutter/material.dart';

import '../widgets/shop_sound.dart';

/// THE TAP: A GREEN WAVE FROM THE FINGER
///
/// The owner, 2026-12-22 ("Tap B"): Material's grey square under a tapped
/// icon or row is gone. A soft green wave spreads from the finger instead,
/// always inside round corners: whatever is tapped without a shape of its own
/// gets [corners].
///
/// Set once, as the theme's splash, so every page has it. The light buzz of a
/// tap comes from here too ([ShopBuzz.tap]): when the tap counts, not when the
/// finger only lands to scroll.
class GreenWave extends InteractiveInkFeatureFactory {
  const GreenWave();

  static const corners = BorderRadius.all(Radius.circular(14));

  /// The wave on white.
  static const color = Color(0x423CC51A);

  /// The still tint while a button is held.
  static const held = Color(0x143CC51A);

  /// For buttons on white: green, whatever colour their words are.
  static const overlay = WidgetStateProperty<Color?>.fromMap({
    WidgetState.pressed: color,
    WidgetState.focused: Color(0x1F3CC51A),
    WidgetState.hovered: held,
  });

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) => _BuzzRipple(
    controller: controller,
    referenceBox: referenceBox,
    position: position,
    color: color,
    textDirection: textDirection,
    containedInkWell: containedInkWell,
    rectCallback: rectCallback,
    borderRadius: borderRadius == null || borderRadius == BorderRadius.zero
        ? corners
        : borderRadius,
    customBorder: customBorder,
    radius: radius,
    onRemoved: onRemoved,
  );
}

class _BuzzRipple extends InkRipple {
  _BuzzRipple({
    required super.controller,
    required super.referenceBox,
    required super.position,
    required super.color,
    required super.textDirection,
    super.containedInkWell,
    super.rectCallback,
    super.borderRadius,
    super.customBorder,
    super.radius,
    super.onRemoved,
  });

  @override
  void confirm() {
    ShopBuzz.tap();
    super.confirm();
  }
}
