import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Room left above a text box moved up for the keyboard, so the name over it
/// (and its ⓘ) still shows (owner, 2026-12-21). Used by [TypingToTop] and
/// the search box (`SmartAutocomplete`).
const kRoomAboveBox = 40.0;

/// THE BOX BEING TYPED IN MOVES TO THE TOP OF THE FORM
///
/// With the keyboard up only half the screen is left. Wrapped round a form's
/// list, this takes whichever text box has the cursor to the top of it, so
/// what is under the box (names to pick, the next questions) can be seen
/// (owner, 2026-12-19: every text box in Buy phone).
///
/// The last boxes of a step have too little under them to get that far:
/// [builder] is given the empty room to leave at the end of the list, which
/// is gone again once the keyboard is down.
///
/// It only scrolls. Nothing moves without a keyboard on the screen, and
/// nothing moves back a form the person has scrolled while typing.
class TypingToTop extends StatefulWidget {
  const TypingToTop({super.key, required this.builder});

  final Widget Function(BuildContext context, double room) builder;

  /// Whether [context] is inside a form that moves its boxes up itself.
  /// A search box there leaves the scrolling to it: two of them moving the
  /// same form made it jump twice on every tap (owner, 2026-12-22).
  static bool isAround(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_TypingToTopScope>() != null;

  @override
  State<TypingToTop> createState() => _TypingToTopState();
}

class _TypingToTopScope extends InheritedWidget {
  const _TypingToTopScope({required super.child});

  @override
  bool updateShouldNotify(_TypingToTopScope old) => false;
}

class _TypingToTopState extends State<TypingToTop> with WidgetsBindingObserver {
  /// Left above the box: room for its name line, so the name is not cut off.
  static const _gap = kRoomAboveBox;

  double _room = 0;
  double _keyboard = 0;
  FocusNode? _last;
  Timer? _drop;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FocusManager.instance.addListener(_focusMoved);
  }

  @override
  void dispose() {
    _drop?.cancel();
    FocusManager.instance.removeListener(_focusMoved);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _focusMoved() {
    final now = FocusManager.instance.primaryFocus;
    if (!mounted || identical(now, _last)) return;
    _last = now;
    // From one box to the next, the keyboard already up.
    if (_keyboard > 0) _toTop();
  }

  @override
  void didChangeMetrics() {
    if (!mounted) return;
    final keyboard = View.of(context).viewInsets.bottom;
    final was = _keyboard;
    _keyboard = keyboard;
    if (keyboard == 0) {
      // Still typing in a box here: Android is changing keyboards (letters
      // to numbers), which closes one and opens the other. The room stays
      // a moment, or the form drops and comes back up (owner, 2026-12-22).
      if (_room != 0) {
        if (_box() == null) {
          setState(() => _room = 0);
        } else {
          _drop?.cancel();
          _drop = Timer(const Duration(milliseconds: 400), () {
            if (mounted && _keyboard == 0 && _room != 0) {
              setState(() => _room = 0);
            }
          });
        }
      }
    } else if (keyboard > was) {
      // It slides up over a few frames: the box follows each one.
      _toTop(follow: true);
    }
  }

  /// The text box with the cursor, when it is in this form.
  Element? _box() {
    final at = FocusManager.instance.primaryFocus?.context;
    if (at == null || !at.mounted) return null;
    Element? box;
    var mine = false;
    at.visitAncestorElements((e) {
      if (box == null && e.widget is TextField) box = e;
      mine = identical(e, context);
      return !mine;
    });
    return mine ? box : null;
  }

  void _toTop({bool follow = false, int tries = 3}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _keyboard == 0) return;
      final box = _box();
      final position = box == null ? null : Scrollable.maybeOf(box)?.position;
      final drawn = box?.findRenderObject();
      if (position == null ||
          drawn == null ||
          position.axis != Axis.vertical ||
          !position.hasContentDimensions) {
        return;
      }
      final view = RenderAbstractViewport.maybeOf(drawn);
      if (view == null) return;
      final to = math.max(
        position.minScrollExtent,
        view.getOffsetToReveal(drawn, 0).offset - _gap,
      );
      // Only more room while the keyboard is up, never less: a list made
      // shorter under the box pulls the form down for a frame before it
      // goes up again (owner, 2026-12-22). It all goes with the keyboard.
      final room = math.max(_room, to - (position.maxScrollExtent - _room));
      if (tries > 0 && (room - _room).abs() > 1) {
        // As far as it goes now, in this frame: left under the keyboard
        // for a frame, the text box scrolls itself to just above it, and
        // the form went down before it went up (owner, 2026-12-22).
        if (follow) {
          final now = math.min(to, position.maxScrollExtent);
          if (now > position.pixels + 1) position.jumpTo(now);
        }
        // The room next; the list is that long on the next frame.
        setState(() => _room = room);
        _toTop(follow: follow, tries: tries - 1);
        return;
      }
      final end = math.min(to, position.maxScrollExtent);
      if ((end - position.pixels).abs() < 1) return;
      if (follow) {
        position.jumpTo(end);
      } else {
        position.animateTo(
          end,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) =>
      _TypingToTopScope(child: widget.builder(context, _room));
}
