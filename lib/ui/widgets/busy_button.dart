import 'package:flutter/material.dart';

import '../theme/button_icons.dart';

/// A BUTTON THAT IS WORKING SAYS SO (one rule, for every button)
///
/// A button that goes grey while it works says nothing: people tap it again,
/// or think the app froze. While [busy], this keeps its colour, shows a
/// spinner and says what it is doing in [busyLabel] ("Finding your
/// location…"), and ignores taps. Every button that does slow work uses this
/// one; a test fails on `onPressed: _busy ? null` anywhere in the screens.
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.busyLabel,
    this.icon,
    this.mark,
    this.style,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  /// What it is doing now. Falls back to [label] when not given.
  final String? busyLabel;
  final IconData? icon;

  /// A drawn mark in place of [icon] (the Google "G" in its own colours).
  final Widget? mark;
  final ButtonStyle? style;

  /// A secondary (outlined) button instead of the filled one.
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon ?? buttonIconOf(context, label);
    final Widget leading = busy
        ? const _Spinner()
        : (mark ?? (icon == null ? const SizedBox.shrink() : Icon(icon)));
    final text = busy ? (busyLabel ?? label) : label;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy || icon != null || mark != null) ...[
          leading,
          const SizedBox(width: 10),
        ],
        Flexible(child: Text(text, maxLines: 1, textAlign: TextAlign.center)),
      ],
    );
    // Busy keeps its tap handler (a do-nothing one) so it is not drawn grey.
    final VoidCallback? tap = busy ? () {} : onPressed;
    return Semantics(
      liveRegion: busy,
      child: outlined
          ? OutlinedButton(onPressed: tap, style: style, child: child)
          : FilledButton(onPressed: tap, style: style, child: child),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 18,
    height: 18,
    // The button's own text colour, so it shows on a filled or an outlined
    // button alike.
    child: CircularProgressIndicator(
      strokeWidth: 2.4,
      color: DefaultTextStyle.of(context).style.color,
    ),
  );
}
