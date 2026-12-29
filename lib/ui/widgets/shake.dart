import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A box with a wrong amount shakes once, sideways, when Next or Save is
/// refused because of it (owner, 2026-12-30). [tries] going up starts it, so
/// a second try with the same mistake shakes again, and an amount that turns
/// wrong while it is typed does not. Still for people who turned movement
/// off on their phone.
class Shake extends StatefulWidget {
  const Shake({
    super.key,
    required this.tries,
    required this.wrong,
    required this.child,
  });

  /// How many times Next or Save was refused, counted once the form has
  /// gone to what is wrong.
  final int tries;

  /// This box is why.
  final bool wrong;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _run;

  @override
  void initState() {
    super.initState();
    _run = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (widget.wrong &&
        widget.tries > old.tries &&
        !MediaQuery.disableAnimationsOf(context)) {
      _run.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _run,
    child: widget.child,
    builder: (context, child) {
      final t = _run.value;
      return Transform.translate(
        offset: Offset(math.sin(t * math.pi * 6) * 6 * (1 - t), 0),
        child: child,
      );
    },
  );
}
