/// PIECES OF THE ASSISTANT'S CHAT: how a line comes in, and the figures and
/// lists of its answers.
library;

import 'package:flutter/material.dart';

import '../../theme/green_white.dart';
import '../../widgets/page_top.dart';

/// A line rising into its place (owner, 31 December 2026: "Chat feels
/// sudden"). Only the first time it is built: scrolling back shows it still.
class ChatArrive extends StatefulWidget {
  const ChatArrive({super.key, required this.child, required this.onArrived});

  final Widget child;
  final VoidCallback onArrived;

  @override
  State<ChatArrive> createState() => _ChatArriveState();
}

class _ChatArriveState extends State<ChatArrive>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  )..forward().whenComplete(widget.onArrived);
  late final _curve = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void dispose() {
    _curve.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? widget.child
      : SizeTransition(
          sizeFactor: _curve,
          alignment: AlignmentDirectional.topStart,
          child: FadeTransition(
            opacity: _curve,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, .12),
                end: Offset.zero,
              ).animate(_curve),
              child: widget.child,
            ),
          ),
        );
}

/// Three dots while the assistant thinks.
class ChatTyping extends StatefulWidget {
  const ChatTyping({super.key});

  @override
  State<ChatTyping> createState() => _ChatTypingState();
}

class _ChatTypingState extends State<ChatTyping>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 30,
    child: AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsetsDirectional.only(end: 5),
              decoration: BoxDecoration(
                color: GreenWhite.green.withValues(
                  alpha: .3 + .7 * _lift((_c.value - i * .18) % 1),
                ),
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    ),
  );

  /// Up and down once in the first half, still in the second.
  static double _lift(double t) => t > .5 ? 0 : 1 - (t * 4 - 1).abs();
}

/// Amounts under an answer, a line each.
class ChatFigures extends StatelessWidget {
  const ChatFigures(this.rows, {super.key});

  final List<(IconData icon, String label, String value)> rows;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (icon, label, value) in rows)
        DecoratedBox(
          decoration: kRowLine,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Icon(icon, size: 20, color: GreenWhite.greenInk),
                const SizedBox(width: 10),
                Expanded(child: Text(label, style: kRowName)),
                const SizedBox(width: 8),
                Text(value, style: kRowPrice),
              ],
            ),
          ),
        ),
    ],
  );
}
