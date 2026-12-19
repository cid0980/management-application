import 'package:flutter/material.dart';

/// The numbers [CountUp] has already shown on one visit to a page. The page
/// keeps it and starts a new one when it is opened or come back to, so the
/// numbers run up again then, but not when they are only scrolled off and
/// back on (owner, 2026-12-19).
class CountUpMemory {
  final Map<String, num> _seen = {};
}

/// A number that runs up from 0 the first time it shows on a visit, and from
/// what it was when it changes. It stops on exactly [value]. A phone set to
/// show no motion gets the number at once.
class CountUp extends StatefulWidget {
  const CountUp({
    super.key,
    required this.memory,
    required this.id,
    required this.value,
    required this.builder,
  });

  final CountUpMemory memory;

  /// Which number this is, to know it again in [memory].
  final String id;
  final num value;
  final Widget Function(num n) builder;

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> {
  late num _from;

  @override
  void initState() {
    super.initState();
    _from = widget.memory._seen[widget.id] ?? 0;
  }

  @override
  void didUpdateWidget(CountUp old) {
    super.didUpdateWidget(old);
    if (old.memory != widget.memory) {
      _from = widget.memory._seen[widget.id] ?? 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    widget.memory._seen[widget.id] = value;
    return TweenAnimationBuilder<double>(
      // A new visit starts the run again.
      key: ObjectKey(widget.memory),
      tween: Tween(begin: _from.toDouble(), end: value.toDouble()),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      // Whole numbers on the way; the true figure, paise and all, at the end.
      builder: (_, n, _) => widget.builder(n == value ? value : n.round()),
    );
  }
}
