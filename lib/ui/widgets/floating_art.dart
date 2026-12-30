import 'dart:math' as math;

import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../theme/form_look.dart';

import '../theme/app_theme.dart';
import '../theme/green_white.dart';

/// A small moving picture for empty screens and loading, in the app's own
/// colours: one big icon on a white card in the middle of a pale-green
/// circle, and up to three small icons around it that float up and down,
/// each a little out of step, so the group gently "breathes".
///
/// Built only from icons, so it needs no picture files and adds nothing to
/// the app's size. When the phone asks for no animations (Accessibility >
/// Remove animations) it stands still. It plays four slow loops (about 13
/// seconds) and then rests, to save battery.
class FloatingArt extends StatefulWidget {
  const FloatingArt({
    super.key,
    required this.icon,
    this.around = const [],
    this.size = 150,
  });

  /// The big icon in the middle.
  final IconData icon;

  /// Up to three small icons that float around it.
  final List<IconData> around;

  final double size;

  @override
  State<FloatingArt> createState() => _FloatingArtState();
}

class _FloatingArtState extends State<FloatingArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating && _c.value == 0) {
      // A few slow loops, then it rests: enough to feel alive, without
      // spending the battery on a screen nobody is looking at.
      _c.repeat(count: 4);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  // Where each small icon sits, as a fraction of the size, around the middle.
  static const _spots = [
    Offset(-0.36, -0.30),
    Offset(0.38, -0.20),
    Offset(0.30, 0.36),
  ];

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return ExcludeSemantics(
      child: SizedBox(
        width: s * 1.3,
        height: s * 1.15,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value * 2 * math.pi;
            final breathe = 1 + 0.03 * math.sin(t);
            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // The pale circle behind everything.
                Transform.scale(
                  scale: 1 + 0.05 * math.sin(t + 1),
                  child: Container(
                    width: s,
                    height: s,
                    decoration: BoxDecoration(
                      color: context.look.soft,
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(
                        BorderSide(color: GreenWhite.edge),
                      ),
                    ),
                  ),
                ),
                // The big card, bobbing gently.
                Transform.translate(
                  offset: Offset(0, -4 * math.sin(t)),
                  child: Transform.rotate(
                    angle: 0.04 * math.sin(t + 0.5),
                    child: Transform.scale(
                      scale: breathe,
                      child: Container(
                        width: s * 0.46,
                        height: s * 0.46,
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(s * 0.12),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x22102418),
                              blurRadius: 12,
                              offset: Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(
                          widget.icon,
                          size: s * 0.26,
                          color: context.look.brand,
                        ),
                      ),
                    ),
                  ),
                ),
                // The small icons, each floating a little out of step.
                for (final (i, icon) in widget.around.take(3).indexed)
                  Transform.translate(
                    offset: Offset(
                      _spots[i].dx * s,
                      _spots[i].dy * s + 6 * math.sin(t + i * 2.1),
                    ),
                    child: Transform.rotate(
                      angle: 0.12 * math.sin(t + i * 1.7),
                      child: Container(
                        width: s * 0.24,
                        height: s * 0.24,
                        decoration: BoxDecoration(
                          color: i.isEven
                              ? context.look.brandMark
                              : context.look.brand,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          size: s * 0.13,
                          color: i.isEven
                              ? context.look.brand
                              : context.look.brandMark,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The moving picture while a page is loading — different from the empty
/// screens on purpose, so "still getting it" never looks like "nothing
/// here". A white card in the middle, a lime ring turning round it, and
/// three small dots circling outside, all in the app's colours. It keeps
/// going for as long as the page is loading; with animations off it stands
/// still (the ring then shows as a plain circle).
class LoadingArt extends StatefulWidget {
  const LoadingArt({
    super.key,
    this.icon = SolarIconsOutline.shop_2,
    this.size = 110,
  });

  final IconData icon;
  final double size;

  @override
  State<LoadingArt> createState() => _LoadingArtState();
}

class _LoadingArtState extends State<LoadingArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return ExcludeSemantics(
      child: SizedBox(
        width: s * 1.25,
        height: s * 1.25,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value * 2 * math.pi;
            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: 1 + 0.06 * math.sin(t * 2),
                  child: Container(
                    width: s,
                    height: s,
                    decoration: BoxDecoration(
                      color: context.look.soft,
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(
                        BorderSide(color: GreenWhite.edge),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: s * 0.74,
                  height: s * 0.74,
                  child: CircularProgressIndicator(
                    value: _still ? 1 : null,
                    strokeWidth: 3.5,
                    strokeCap: StrokeCap.round,
                    color: context.look.brand,
                    backgroundColor: context.look.brandMark.withValues(
                      alpha: 0.35,
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, -2.5 * math.sin(t * 2)),
                  child: Container(
                    width: s * 0.44,
                    height: s * 0.44,
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(s * 0.12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x22102418),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.icon,
                      size: s * 0.24,
                      color: context.look.brand,
                    ),
                  ),
                ),
                // Three dots circling outside the ring.
                for (var i = 0; i < 3; i++)
                  Transform.translate(
                    offset: Offset(
                      math.cos(t + i * 2 * math.pi / 3) * s * 0.52,
                      math.sin(t + i * 2 * math.pi / 3) * s * 0.52,
                    ),
                    child: Container(
                      width: s * (0.11 - i * 0.02),
                      height: s * (0.11 - i * 0.02),
                      decoration: BoxDecoration(
                        color: i == 1
                            ? context.look.brand
                            : context.look.brandMark,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
