import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/form_look.dart';
import '../theme/label_above_border.dart';

/// THE BOX BEING TYPED IN IS BIGGER THAN THE OTHERS
///
/// So the eye finds it at once and reads what goes in it (owner,
/// 2026-12-30). Put tightly round one text box; it does something only in a
/// form drawn with `GreenWhiteForm(bigTyping: true)`: Buy phone, Repair and
/// Sales. Everywhere else the box is as it was.
///
/// Look only: the words, the rules and the cursor are the box's own. The box
/// takes its new height in one go, not over a few frames, because
/// `TypingToTop` measures it right after to move it up.
class BigBox extends StatefulWidget {
  const BigBox({
    super.key,
    required this.controller,
    this.lines = 1,
    this.money = false,
    required this.child,
  });

  /// The box's words: a long number is drawn smaller, so all of it shows.
  final TextEditingController controller;

  /// More than one line (notes, an address): bigger words, the same box.
  final int lines;

  /// Drawn in `textTheme.headlineSmall`, read below this widget (a
  /// `Builder`). Any other box takes its size by itself.
  final bool money;

  /// The box.
  final Widget child;

  /// How high the box is while it is typed in (46 when it is not).
  static const height = 66.0;

  @override
  State<BigBox> createState() => _BigBoxState();
}

class _BigBoxState extends State<BigBox> {
  static const _words = 24.0;
  static const _money = 26.0;
  static const _smallest = 16.0;

  bool _on = false;

  /// How wide the words may be, as last seen while typing.
  double? _room;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(BigBox old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    old.controller.removeListener(_changed);
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  void _measure() {
    final box = FocusManager.instance.primaryFocus?.context?.findRenderObject();
    if (box is RenderBox && box.hasSize) _room = box.size.width;
  }

  void _focus(bool on) {
    if (!mounted) return;
    if (on) _measure();
    setState(() => _on = on);
  }

  void _changed() {
    if (!mounted || !_on) return;
    setState(_measure);
  }

  /// [most], or less when what is typed would not fit.
  double _fit(BuildContext context, TextStyle? style, double most) {
    final room = _room;
    if (room == null || widget.controller.text.isEmpty) return most;
    final painter = TextPainter(
      text: widget.controller.buildTextSpan(
        context: context,
        style: (style ?? const TextStyle()).copyWith(fontSize: most),
        withComposing: false,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final wide = painter.width;
    painter.dispose();
    // A little left for the cursor.
    final free = room - 6;
    if (wide <= free) return most;
    return math.max(_smallest, (most * free / wide).floorToDouble());
  }

  ThemeData _big(BuildContext context, ThemeData t) {
    final several = widget.lines > 1;
    final plain = t.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600);
    final money = t.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
    );
    final size = several ? 18.0 : _fit(context, plain, _words);
    final amount = _fit(context, money, _money);
    final drawn = widget.money ? money : plain;
    final f = t.inputDecorationTheme;
    final line =
        MediaQuery.textScalerOf(context).scale(widget.money ? amount : size) *
        (drawn?.height ?? 1.5);
    final air = math.max(8.0, (BigBox.height - line) / 2);
    final scheme = t.colorScheme;
    return t.copyWith(
      textTheme: t.textTheme.copyWith(
        bodyLarge: plain?.copyWith(fontSize: size),
        headlineSmall: money?.copyWith(fontSize: amount),
      ),
      inputDecorationTheme: f.copyWith(
        contentPadding: several
            ? null
            : EdgeInsets.fromLTRB(
                14,
                air + LabelAboveBorder.labelSpace,
                14,
                air + LabelAboveBorder.belowSpace,
              ),
        // Drawn at 3/4 size: 17 on screen.
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (s) => TextStyle(
            fontSize: 17 / 0.75,
            fontWeight: FontWeight.w700,
            color: s.contains(WidgetState.error)
                ? scheme.error
                : scheme.onSurface,
          ),
        ),
        hintStyle: f.hintStyle?.copyWith(fontSize: 17),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!context.bigTyping) return widget.child;
    // The same widgets typed in or not: a box built anew loses its cursor.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: _focus,
      child: Theme(
        data: _on ? _big(context, theme) : theme,
        child: widget.child,
      ),
    );
  }
}
