import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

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
                    decoration: const BoxDecoration(
                      color: AppTheme.surfaceSubtle,
                      shape: BoxShape.circle,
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
                          color: AppTheme.primary,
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
                          color: i.isEven ? AppTheme.lime : AppTheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          size: s * 0.13,
                          color: i.isEven ? AppTheme.primary : AppTheme.lime,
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
