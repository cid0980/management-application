/// WHERE BUTTONS GO, ON EVERY PAGE (owner, 2026-12-22: "the buttons
/// placements ... not looks good with app theme")
///
/// Loose half-width pills floated under boxes and lists, and the next box's
/// name sat squeezed right under them. One set of rules now:
///
/// 1. **The main act** of a page, a form or a card (Save, Complete): one
///    full-width green button, last.
/// 2. **A second act** (See a sample, Print all payslips, Try again): a
///    full-width outlined button ([WideButton]), [ButtonGap.between] under
///    the main one, or right under the list or card it acts on.
/// 3. **An act on one box** (put the standard words back, clear the hours,
///    tick all): a small soft-green [BoxAction] at the box's right end, just
///    under it ([UnderBox]). Then [ButtonGap.section] before the next box,
///    so the next name never sits on the button.
/// 4. **Several acts on one card** (a logo's Choose picture, Take photo):
///    [WideButton]s with `compact`, stacked, the same width.
/// 5. **Taking something away** (Remove logo): a [BoxAction] with `danger`,
///    red words, never a big button.
///
/// **Words** (owner, 2026-12-22: the app should feel like it talks to you,
/// from plain sums, no AI): a button says what it does in a short verb
/// ("Print all payslips", "Clear the hours"); a line near it is one short,
/// friendly sentence built from the shop's own numbers ("Puagl came in 12
/// min late today"). Every new word in English, Tamil and Hindi.
///
/// The bottom-left corner is kept for the helper bubble: nothing here is
/// placed to sit there on its own.
///
/// Every button keeps its words, icon, key and what it does: only where it
/// sits and how it looks changes.
library;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/form_look.dart';

/// The space between buttons and boxes (rule 2 and 3).
abstract final class ButtonGap {
  /// Between two buttons of one group.
  static const double between = 8;

  /// After a group of buttons, before the next box or heading.
  static const double section = 16;

  /// Between a box and its own small action.
  static const double underBox = 6;
}

/// A full-width outlined button: a second act, or an act on the list or
/// card right above it (rule 2). `compact` is the shorter one for several
/// acts stacked on one card (rule 4). `filled` is the main act (rule 1)
/// where a page has no [BusyButton] of its own.
class WideButton extends StatelessWidget {
  const WideButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
    this.danger = false,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;
  final bool danger;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final red = Theme.of(context).colorScheme.error;
    final words = Text(
      label,
      maxLines: 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
    );
    final height = compact ? 44.0 : 50.0;
    if (filled) {
      return SizedBox(
        width: double.infinity,
        child: icon == null
            ? FilledButton(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  minimumSize: Size.fromHeight(height),
                ),
                child: words,
              )
            : FilledButton.icon(
                onPressed: onPressed,
                style: FilledButton.styleFrom(
                  minimumSize: Size.fromHeight(height),
                ),
                icon: Icon(icon, size: 20),
                label: words,
              ),
      );
    }
    final style = OutlinedButton.styleFrom(
      minimumSize: Size.fromHeight(height),
      padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16),
      foregroundColor: danger ? red : null,
      textStyle: compact
          ? const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)
          : null,
    );
    return SizedBox(
      width: double.infinity,
      child: icon == null
          ? OutlinedButton(onPressed: onPressed, style: style, child: words)
          : OutlinedButton.icon(
              onPressed: onPressed,
              style: style,
              icon: Icon(icon, size: compact ? 18 : 20),
              label: words,
            ),
    );
  }
}

/// A small soft-green button that acts on one box or list (rule 3): "Use
/// the standard wording", "Clear the hours", "Tick all". `danger` gives red
/// words on a pale red ground (rule 5).
class BoxAction extends StatelessWidget {
  const BoxAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.danger = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final red = Theme.of(context).colorScheme.error;
    final ink = danger ? red : look.accentInk;
    final style = TextButton.styleFrom(
      foregroundColor: ink,
      backgroundColor: danger ? red.withValues(alpha: 0.08) : look.soft,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      minimumSize: const Size(0, 36),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      textStyle: const TextStyle(
        fontFamily: AppTheme.font,
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
      ),
    );
    final words = Text(label, maxLines: 2, overflow: TextOverflow.ellipsis);
    return icon == null
        ? TextButton(onPressed: onPressed, style: style, child: words)
        : TextButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 17),
            label: words,
          );
  }
}

/// A box with its own small action at its right end, just under it, and
/// clear space before whatever comes next (rule 3).
class UnderBox extends StatelessWidget {
  const UnderBox({
    super.key,
    required this.child,
    this.action,
    this.after = ButtonGap.section,
  });

  final Widget child;

  /// Usually a [BoxAction]. Nothing: the box alone, with the same space.
  final Widget? action;

  /// The space after the action, before the next box.
  final double after;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      child,
      if (action case final a?) ...[
        const SizedBox(height: ButtonGap.underBox),
        Align(alignment: AlignmentDirectional.centerEnd, child: a),
      ],
      SizedBox(height: after),
    ],
  );
}
