import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:solar_icons/solar_icons.dart';

import '../theme/green_white.dart';
import 'action_dial.dart' show kActionButtonSize;

/// THE BAR STEPS ASIDE WHILE THE LIST IS READ (owner's video, 2026-12-15)
///
/// Scrolling down slides the bottom bar off the bottom of the screen and the
/// button above it off the right side, leaving a small tab there
/// ([SideButton]). Scrolling up, reaching the top, changing page, a tap on
/// the tab, or a list too short to scroll brings both back.
class BarHider extends StatefulWidget {
  const BarHider({
    super.key,
    required this.enabled,
    required this.location,
    required this.builder,
  });

  /// Off on pages where the bar always stays.
  final bool enabled;

  /// The page on show; a new one starts with the bar up.
  final String location;

  /// Given how much of the bar shows (1 all of it, 0 none), and a way to
  /// bring it back.
  final Widget Function(
    BuildContext context,
    Animation<double> shown,
    VoidCallback bringBack,
  )
  builder;

  @override
  State<BarHider> createState() => _BarHiderState();
}

class _BarHiderState extends State<BarHider>
    with SingleTickerProviderStateMixin {
  /// A finger's tremble is not a scroll.
  static const double _slop = 12;

  late final AnimationController _anim = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: 320),
  );
  late final CurvedAnimation _shown = CurvedAnimation(
    parent: _anim,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  /// How far the list has gone one way since it last turned.
  double _run = 0;

  @override
  void didUpdateWidget(BarHider old) {
    super.didUpdateWidget(old);
    if (old.location != widget.location || !widget.enabled) {
      _run = 0;
      _anim.value = 1;
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    _anim.dispose();
    super.dispose();
  }

  void _show(bool up) {
    final target = up ? 1.0 : 0.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.value = target;
    } else if (up) {
      _anim.forward();
    } else {
      _anim.reverse();
    }
  }

  /// Whether a person is scrolling: a finger, a mouse wheel or a trackpad.
  /// The guided tour moves pages by itself, and points at the bar: that
  /// never hides it.
  bool _byHand = false;

  bool _scrolled(ScrollNotification n) {
    final m = n.metrics;
    if (!widget.enabled || m.axis != Axis.vertical) return false;
    if (n is UserScrollNotification) {
      _byHand = n.direction != ScrollDirection.idle;
      return false;
    }
    if (n is ScrollStartNotification) {
      // A finger's direction is only known once it moves; a wheel's is
      // known already. Neither: the app is moving the page itself.
      if (!_byHand && n.dragDetails == null) {
        _run = 0;
        _show(true);
      }
      return false;
    }
    if (n is! ScrollUpdateNotification || !_byHand) return false;
    if (m.pixels <= m.minScrollExtent) {
      _run = 0;
      _show(true);
      return false;
    }
    // The bounce at the end of a list is not the person scrolling up.
    if (m.outOfRange) return false;
    final d = n.scrollDelta ?? 0;
    _run = d.sign == _run.sign ? _run + d : d;
    // A screen reader moves by what is on screen: the bar stays for it.
    if (_run > _slop && !MediaQuery.accessibleNavigationOf(context)) {
      _show(false);
    } else if (_run < -_slop) {
      _show(true);
    }
    return false;
  }

  /// A search or a tab can leave a list too short to scroll back up.
  bool _measured(ScrollMetricsNotification n) {
    final m = n.metrics;
    if (m.axis == Axis.vertical && m.pixels <= m.minScrollExtent) {
      _run = 0;
      _show(true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _measured,
        child: NotificationListener<ScrollNotification>(
          onNotification: _scrolled,
          child: widget.builder(context, _shown, () {
            _run = 0;
            _show(true);
          }),
        ),
      );
}

/// The button above the bar: it slides off the right side as the bar goes,
/// and a small tab with an arrow comes in at the edge to bring it back.
class SideButton extends StatelessWidget {
  const SideButton({
    super.key,
    required this.shown,
    required this.onBringBack,
    required this.child,
  });

  final Animation<double> shown;
  final VoidCallback onBringBack;
  final Widget child;

  /// Between the button and the screen's edge.
  static const double _margin = 16;
  static const double _tabWidth = 28;

  /// The tab comes in over the last part of the button's way out.
  static const double _tabFrom = 0.3;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: shown,
    child: Padding(
      padding: const EdgeInsets.only(right: _margin),
      child: child,
    ),
    builder: (context, child) {
      final t = shown.value;
      final tab = ((_tabFrom - t) / _tabFrom).clamp(0.0, 1.0);
      return Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.centerRight,
        children: [
          IgnorePointer(
            ignoring: t < 0.5,
            child: ExcludeSemantics(
              excluding: t < 0.5,
              // Its own width and a little more, so its shadow goes too.
              child: FractionalTranslation(
                translation: Offset(1.2 * (1 - t), 0),
                child: child,
              ),
            ),
          ),
          if (tab > 0)
            Positioned(
              right: 0,
              child: Transform.translate(
                offset: Offset(_tabWidth * (1 - tab), 0),
                child: Semantics(
                  button: true,
                  label: MaterialLocalizations.of(context).collapsedIconTapHint,
                  excludeSemantics: true,
                  child: GestureDetector(
                    key: const Key('side-tab'),
                    onTap: onBringBack,
                    child: Container(
                      width: _tabWidth,
                      height: kActionButtonSize,
                      decoration: const BoxDecoration(
                        color: GreenWhite.green,
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(12),
                        ),
                      ),
                      child: const Icon(
                        SolarIconsOutline.altArrowLeft,
                        size: 20,
                        color: GreenWhite.onGreen,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
