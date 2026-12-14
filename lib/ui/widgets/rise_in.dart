import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/material.dart';

/// PAGES COME IN ROW BY ROW (owner, 2026-12-13: "animations in pages where
/// it opens")
///
/// A page already slides in (page_slide.dart). As it does, its cards and
/// rows now fade in and rise a little, one after the other from the top,
/// the way a modern app's lists arrive, so a page "opens" instead of
/// appearing all at once.
///
/// [PageEntrance] sits around every page (the router puts it there); each
/// [RiseIn] inside it takes the next place in line when it is first built.
/// Only what is built while the page opens moves: a row that scrolls into
/// view later, a tab switched to later, or a row added by a save is simply
/// there. Look only — nothing about what a row does changes, it can be
/// tapped while it moves, and a screen reader reads it at once. Phones set
/// to less motion see no movement at all.
class PageEntrance extends StatefulWidget {
  const PageEntrance({super.key, required this.child});

  final Widget child;

  /// How long after its first row a page counts as still opening. Rows that
  /// arrive later than this (scrolled to, loaded late) do not move.
  static const window = Duration(milliseconds: 450);

  /// The gap between one row starting and the next.
  static const step = Duration(milliseconds: 40);

  /// At most this many steps of wait: on a long page the eighth row and
  /// those after it rise together, so nothing waits long.
  static const maxSteps = 7;

  /// How long one row takes to rise.
  static const rise = Duration(milliseconds: 320);

  /// The place in line for a row being built now under a page that is still
  /// opening; null when it should just be there.
  static int? placeFor(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_EntranceScope>()?.state._take();

  @override
  State<PageEntrance> createState() => _PageEntranceState();
}

class _PageEntranceState extends State<PageEntrance> {
  Duration? _start;
  int _next = 0;

  int? _take() {
    final binding = SchedulerBinding.instance;
    // Built outside a frame: there is no "now" to time it by.
    if (binding.schedulerPhase == SchedulerPhase.idle) return null;
    final now = binding.currentFrameTimeStamp;
    final start = _start ??= now;
    if (now - start > PageEntrance.window) return null;
    return _next++;
  }

  @override
  Widget build(BuildContext context) =>
      _EntranceScope(state: this, child: widget.child);
}

class _EntranceScope extends InheritedWidget {
  const _EntranceScope({required this.state, required super.child});

  final _PageEntranceState state;

  @override
  bool updateShouldNotify(_EntranceScope old) => false;
}

/// One card or row that fades in and rises as its page opens. Anywhere
/// outside a [PageEntrance] (a form, a sheet), or once the page is open, it
/// is just its child.
class RiseIn extends StatefulWidget {
  const RiseIn({super.key, required this.child});

  final Widget child;

  /// How far below its place a row starts.
  static const distance = 14.0;

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _shown;
  bool _decided = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) return;
    _decided = true;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final place = still ? null : PageEntrance.placeFor(context);
    if (place == null) return;
    final wait = PageEntrance.step * math.min(place, PageEntrance.maxSteps);
    final total = wait + PageEntrance.rise;
    final controller = AnimationController(vsync: this, duration: total);
    _controller = controller;
    _shown = CurvedAnimation(
      parent: controller,
      curve: Interval(
        wait.inMicroseconds / total.inMicroseconds,
        1,
        curve: Curves.easeOutCubic,
      ),
    );
    controller.forward();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    if (shown == null) return widget.child;
    return FadeTransition(
      opacity: shown,
      alwaysIncludeSemantics: true,
      child: AnimatedBuilder(
        animation: shown,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, (1 - shown.value) * RiseIn.distance),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}

/// [child] rising as its page opens. A child with a key keeps it on the
/// outside as well, so a list still matches its rows up across rebuilds.
/// A [ParentDataWidget] (Expanded, Positioned) is left as it is: it must
/// stay right under its Column or Stack.
Widget rise(Widget child) => child is ParentDataWidget
    ? child
    : RiseIn(
        key: child.key == null ? null : _RiseKey(child.key!),
        child: child,
      );

/// Each of a page's [children] rising in turn, top first. Empty spacers
/// (`SizedBox` with nothing in it) and dividers stay as they are.
List<Widget> riseEach(Iterable<Widget> children) => [
  for (final c in children)
    if ((c is SizedBox && c.child == null) || c is Divider) c else rise(c),
];

class _RiseKey extends ValueKey<Key> {
  const _RiseKey(super.value);
}
