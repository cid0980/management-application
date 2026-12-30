import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/forest.dart';

import '../../l10n/l10n.dart';
import '../theme/form_look.dart';
import 'shop_sound.dart';

/// THE (i) NEXT TO EVERY FIELD
///
/// It was a "?" until 2026-12-15; the "?" now only starts a page's tour, and
/// the notes below and in the forms that say "?" mean this mark.
///
/// Many of the people at the counter did not go far in school, and a label
/// like "IMEI" or "Asking price" means nothing on its own. Every field gets a
/// "?" that opens a short, plain explanation with an example — what goes
/// here, where to find it, why the shop wants it.
///
/// It opens a small bubble right beside the "?", not a page or a sheet: the
/// field stays in view, so the explanation and the thing it explains are read
/// together. It stays until it is tapped away — a tooltip that fades on a
/// timer is gone before a slow reader is done with it.
class HelpButton extends StatefulWidget {
  const HelpButton({
    super.key,
    required this.title,
    required this.body,
    this.icon,
    this.onDark = false,
    this.size = 22,
  });

  final String title;
  final String body;

  /// On a dark card: a faint light circle instead of the forest one.
  final bool onDark;

  /// How big the mark is drawn; the place to tap stays 36.
  final double size;

  /// In place of the "?": the (i) at the end of a tab row (the design).
  final IconData? icon;

  @override
  State<HelpButton> createState() => _HelpButtonState();
}

class _HelpButtonState extends State<HelpButton> {
  final _portal = OverlayPortalController();
  final _link = LayerLink();

  /// Opens upward when the "?" sits in the bottom half of the screen, so the
  /// bubble never runs off the bottom or under the keyboard.
  bool _above = false;

  /// How far the "?" stands in from the screen's right margin: the bubble
  /// keeps to the screen and its pointer moves over to the "?" instead.
  double _shift = 0;

  void _toggle() {
    if (_portal.isShowing) {
      _portal.hide();
      return;
    }
    final box = context.findRenderObject() as RenderBox?;
    final screen = MediaQuery.sizeOf(context).height;
    if (box != null && box.hasSize) {
      final at = box.localToGlobal(Offset.zero);
      _above = at.dy > screen / 2;
      final width = MediaQuery.sizeOf(context).width;
      _shift = ((width - 16) - (at.dx + box.size.width)).clamp(0.0, width);
    }
    _portal.show();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CompositedTransformTarget(
      link: _link,
      // The button is a sibling of the portal, not its child: a child of an
      // OverlayPortal gets a semantics traversal parent that Flutter does not
      // drop when the field is scrolled out of view, and a debug build with
      // TalkBack on then throws "Invisible SemanticsNodes".
      child: Stack(
        alignment: Alignment.center,
        children: [
          IconButton(
            tooltip: context.l10n.helpWhatIsThis,
            // The boards' "?": a small forest circle, light mark. 36 to tap,
            // so a field's box stays 46 high with it inside.
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: widget.icon != null
                ? Icon(
                    widget.icon,
                    size: widget.onDark ? widget.size : null,
                    color: widget.onDark ? Colors.white : AppTheme.text,
                  )
                // An (i), one thin line: the "?" is the tour's (owner,
                // 2026-12-15).
                : Icon(
                    SolarIconsOutline.infoCircle,
                    size: widget.size,
                    color: widget.onDark
                        ? context.look.onBrand
                        : context.look.greenWhite
                        ? context.look.ink
                        : scheme.primary,
                  ),
            onPressed: _toggle,
          ),
          OverlayPortal(
            controller: _portal,
            overlayChildBuilder: (overlay) => _Bubble(
              link: _link,
              above: _above,
              shift: _shift,
              title: widget.title,
              body: widget.body,
              onClose: _portal.hide,
            ),
            child: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.link,
    required this.above,
    required this.shift,
    required this.title,
    required this.body,
    required this.onClose,
  });

  final LayerLink link;
  final bool above;
  final double shift;
  final String title;
  final String body;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width - 32).clamp(0.0, 360.0);
    final look = context.look;
    // Black on the green and white forms: long words on the bright green
    // would be hard to read.
    final ground = look.greenWhite ? look.ink : Forest.forest900;
    // The pointer sits under the "?": its centre is 18 from the button's
    // right edge, and the bubble lines up with that edge.
    final pointer = Padding(
      padding: EdgeInsets.only(right: 11 + shift),
      child: RotatedBox(
        quarterTurns: above ? 2 : 0,
        child: CustomPaint(size: const Size(14, 7), painter: _Pointer(ground)),
      ),
    );
    final card = Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                SolarIconsOutline.lightbulb,
                size: 18,
                color: look.greenWhite ? Colors.white : look.brandMark,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: look.greenWhite ? Colors.white : Forest.onForest,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: TextStyle(
              color: look.greenWhite
                  ? const Color(0xD9FFFFFF)
                  : Forest.onForestMuted,
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          // Closes it, as a tap anywhere does: the button says so.
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: look.greenWhite ? Colors.white : look.brandPill,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                context.l10n.helpGotIt,
                style: TextStyle(
                  color: ground,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return Stack(
      children: [
        // Any tap outside the bubble closes it, and is swallowed: a tap meant
        // to dismiss help must not also press whatever was underneath.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
          ),
        ),
        CompositedTransformFollower(
          link: link,
          showWhenUnlinked: false,
          targetAnchor: above ? Alignment.topRight : Alignment.bottomRight,
          offset: Offset(shift, 0),
          followerAnchor: above ? Alignment.bottomRight : Alignment.topRight,
          child: GestureDetector(
            onTap: onClose,
            // The boards' tip: forest card, light words, a lime "Got it",
            // and a small point up to the "?" it belongs to.
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: above ? [card, pointer] : [pointer, card],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The little triangle from the bubble up to its "?".
class _Pointer extends CustomPainter {
  const _Pointer(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Pointer old) => old.color != color;
}

/// A section or row title with its "?" beside it, for the things that are not
/// text fields — a switch, the checklist, the photos.
class HelpTitle extends StatelessWidget {
  const HelpTitle({
    super.key,
    required this.text,
    required this.help,
    this.icon,
    this.style,
    this.size = 22,
    this.beside = false,
  });

  /// The (i) right after the words, as in the Settings design (owner,
  /// 2026-12-23), not at the far end of the row.
  final bool beside;

  final String text;
  final String help;
  final IconData? icon;
  final TextStyle? style;

  /// How big the (i) is drawn.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
        ],
        if (beside)
          Flexible(
            child: Text(text, style: style ?? theme.textTheme.titleMedium),
          )
        else
          Expanded(
            child: Text(text, style: style ?? theme.textTheme.titleMedium),
          ),
        if (help.isNotEmpty) HelpButton(title: text, body: help, size: size),
      ],
    );
  }
}

/// A row with a switch at its end and its (i) right after its name. A tap
/// anywhere on the row flips the switch; a tap on the (i) only explains.
class HelpSwitchRow extends StatelessWidget {
  const HelpSwitchRow({
    super.key,
    required this.title,
    required this.help,
    required this.value,
    required this.onChanged,
    this.switchKey,
    this.leading,
    this.titleStyle,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 12, 8),
  });

  final String title;
  final String help;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Key? switchKey;
  final Widget? leading;

  /// The look of the name; the app's usual words when null.
  final TextStyle? titleStyle;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => InkWell(
    // The switch says it to a screen reader, once.
    excludeFromSemantics: true,
    onTap: () => onChanged(!value),
    child: Padding(
      padding: padding,
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    style: titleStyle ?? Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                if (help.isNotEmpty)
                  HelpButton(title: title, body: help, size: 20),
              ],
            ),
          ),
          const SizedBox(width: 8),
          MergeSemantics(
            child: Semantics(
              label: title,
              child: Switch(
                key: switchKey,
                value: value,
                onChanged: (on) {
                  ShopBuzz.tap();
                  onChanged(on);
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A field with its (i) small, at the right end of its name line instead of
/// inside the box (Buy phone; owner, 2026-12-19). The box keeps its room for
/// what is typed, and for a scanner where it has one.
class HelpAbove extends StatelessWidget {
  const HelpAbove({
    super.key,
    required this.title,
    required this.body,
    this.count,
    required this.child,
  });

  final String title;
  final String body;

  /// How much is typed ("4/15"), beside the name instead of under the box.
  final Widget? count;

  /// The field. Its name leaves room for the mark (FieldLabel looks for this
  /// widget above it).
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      // Room over the name: the box before it stands apart (owner,
      // 2026-12-19), and the mark is easy to hit.
      // Its own node, so a screen reader finds the box where it is drawn.
      Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Semantics(container: true, child: child),
      ),
      if (count case final count?)
        PositionedDirectional(top: 9, end: 38, child: count),
      // Level with the name; in line with the marks inside other boxes.
      Positioned(
        top: -1,
        right: 6,
        child: HelpButton(title: title, body: body, size: 18),
      ),
    ],
  );
}

/// The end of a box with nothing in it, as high as one with a mark.
const BoxConstraints kBareBoxEnd = BoxConstraints(minHeight: 48);

/// Keeps the words and a "%" off the box's edge.
const Widget kBareEnd = SizedBox(width: 16);
