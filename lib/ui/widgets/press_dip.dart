import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// THE PRESS, for what is tapped but is not a Material button: the dock's
/// tabs and its +. The same dip and spring the theme gives every button
/// (AppTheme.pressDip), so the whole app presses alike.
///
/// It only listens for the finger: the tap still goes to [child], which does
/// what it did, and the place to tap stays the same size. Off when the phone
/// asks for less motion.
class PressDip extends StatefulWidget {
  const PressDip({super.key, required this.child, this.scale = 0.92});

  final Widget child;

  /// How far it presses in: deeper where the press is the only sign of the
  /// tap (the bottom bar).
  final double scale;

  @override
  State<PressDip> createState() => _PressDipState();
}

class _PressDipState extends State<PressDip> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return widget.child;
    }
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AppTheme.dipped(_down, widget.child, scale: widget.scale),
    );
  }
}
