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

import 'package:solar_icons/solar_icons.dart';

import 'press_dip.dart';
import '../theme/one_line.dart';
import '../theme/green_white.dart';

/// The space between buttons and boxes (rule 2 and 3).
abstract final class ButtonGap {
  /// Between two buttons of one group.
  static const double between = 8;

  /// After a group of buttons, before the next box or heading.
  static const double section = 12;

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
    final words = Text(label, maxLines: 1, textAlign: TextAlign.center);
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
      // A red button has a red line, never the green one.
      side: danger ? const BorderSide(color: Color(0xFFE79A9A)) : null,
      textStyle: compact
          // From the theme, or the words fall back to the phone's own font.
          ? Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            )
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
    this.wide = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool danger;

  /// On a line of its own: the full width of its box and easy to tap, never
  /// a small pill loose at one side (owner, 30 Dec 2026).
  final bool wide;

  /// The look on its own, for a [TextButton] that needs its own child.
  static ButtonStyle look(BuildContext context, {bool danger = false}) {
    final look = context.look;
    final red = Theme.of(context).colorScheme.error;
    return TextButton.styleFrom(
      foregroundColor: danger ? red : look.accentInk,
      backgroundColor: danger ? red.withValues(alpha: 0.08) : look.soft,
      side: danger ? BorderSide.none : const BorderSide(color: GreenWhite.edge),
      shape: const StadiumBorder(),
      minimumSize: const Size(0, 36),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      textStyle: const TextStyle(
        fontFamily: AppTheme.font,
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = wide
        ? look(context, danger: danger).copyWith(
            minimumSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
            textStyle: const WidgetStatePropertyAll(
              TextStyle(
                fontFamily: AppTheme.font,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        : look(context, danger: danger);
    final words = Text(label, maxLines: 1);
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

/// The word at the end of a line that opens something (Add, Edit), on a soft
/// pill so it reads as the button it is (owner, 2026-12-30). It takes no tap
/// of its own: the whole line does.
class WordPill extends StatelessWidget {
  const WordPill(this.word, {super.key});

  final String word;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: context.look.soft,
      shape: const StadiumBorder(side: BorderSide(color: GreenWhite.edge)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        word,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: context.look.accentInk,
        ),
      ),
    ),
  );
}

/// AN ICON THAT ACTS ON A ROW (edit, take off, move, message), on a soft round
/// ground so it reads as a button (owner, 2026-12-30: "some buttons don't
/// have a padded container"). `danger` is pale red, for taking something off.
/// Give it to an [IconButton] as its style. Not for a page's own X or back
/// arrow, nor for an icon inside a text box.
ButtonStyle softIconLook(BuildContext context, {bool danger = false}) {
  final look = context.look;
  final red = Theme.of(context).colorScheme.error;
  return IconButton.styleFrom(
    foregroundColor: danger ? red : look.accentInk,
    backgroundColor: danger ? red.withValues(alpha: 0.08) : look.soft,
    side: danger ? BorderSide.none : const BorderSide(color: GreenWhite.edge),
    shape: const CircleBorder(),
  );
}

/// A small box round an icon that is a button, in a row of a list: white
/// with a green line, or a red one for Remove.
ButtonStyle boxIconLook({bool danger = false}) => IconButton.styleFrom(
  foregroundColor: danger ? GreenWhite.lossInk : GreenWhite.greenInk,
  backgroundColor: GreenWhite.surface,
  fixedSize: const Size.square(40),
  minimumSize: const Size.square(40),
  padding: EdgeInsets.zero,
  side: BorderSide(color: danger ? GreenWhite.lossInk : GreenWhite.edge),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
);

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

/// WORDS THAT OPEN SOMETHING (owner, 2026-12-29: "some buttons don't have a
/// padded container so no one knows there is buttons there")
///
/// A customer's name that opens their page, "See all", "Every entry": they
/// were bare words. Now a soft padded pill with an arrow, pressing in like
/// every other button. With no [onTap] it is only the words, no pill.
class TapPill extends StatelessWidget {
  const TapPill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.arrow = SolarIconsOutline.altArrowRight,
    this.style,
    this.ink,
    this.ground,
    this.child,
  });

  final String label;
  final VoidCallback? onTap;

  /// Before the words.
  final IconData? icon;

  /// After them; null for none.
  final IconData? arrow;

  final TextStyle? style;

  /// The words' and the pill's colour, where not on white.
  final Color? ink;
  final Color? ground;

  /// In place of [label] as plain words (a figure that counts up).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final color = ink ?? look.accentInk;
    final words = child ?? Text(label, style: style);
    if (onTap == null) return words;
    return Semantics(
      button: true,
      child: PressDip(
        scale: 0.95,
        child: Material(
          color: ground ?? look.soft,
          // A pill in a colour of its own (red: owed) has its line in it too.
          shape: StadiumBorder(
            side: BorderSide(
              color: ground == null
                  ? GreenWhite.edge
                  : color.withValues(alpha: 0.45),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: OneLine(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 17, color: color),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child:
                            child ??
                            Text(
                              label,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ).merge(style).copyWith(color: color),
                            ),
                      ),
                      if (arrow != null) ...[
                        const SizedBox(width: 4),
                        Icon(arrow, size: 16, color: color),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The black Pay at the end of a row: a purchase, a job, a phone. Its words
/// stay on one line; long ones (Tamil) are drawn a little smaller.
class PayButton extends StatelessWidget {
  const PayButton({super.key, required this.words, required this.onPressed});

  final String words;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 150),
    child: FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: GreenWhite.night,
        foregroundColor: GreenWhite.onNight,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      onPressed: onPressed,
      icon: const Icon(SolarIconsOutline.wallet, size: 17),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(words, maxLines: 1, softWrap: false),
      ),
    ),
  );
}
