import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../theme/green_white.dart';
import 'field_help.dart';

/// One number in a [TotalBox]: small words over it, small words under it.
/// With no [value] the [label] is the message ("Nothing owed to suppliers").
class TotalPart {
  const TotalPart(this.label, {this.value = '', this.note = ''});

  final String label;
  final String value;
  final String note;
}

/// THE BLACK BOX AT THE TOP OF A PAGE
///
/// The page's one or two numbers, white on black as on Home (Due Payments,
/// look B; every page under More, owner, 2026-12-22). A long note goes behind
/// its "?", never on the page.
class TotalBox extends StatelessWidget {
  const TotalBox({
    super.key,
    this.parts = const [],
    this.top = '',
    this.helpTitle = '',
    this.helpBody = '',
    this.helpKey,
    this.child,
  });

  final List<TotalPart> parts;

  /// A line over the numbers, for a box with two of them.
  final String top;
  final String helpTitle;
  final String helpBody;
  final Key? helpKey;

  /// Something drawn by the page itself in place of [parts].
  final Widget? child;

  static const small = TextStyle(fontSize: 12, color: GreenWhite.onNightMuted);

  /// The big number. Two side by side are a little smaller.
  static TextStyle big({bool two = false}) => TextStyle(
    fontSize: two ? 19 : 25,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    color: GreenWhite.onNight,
  );

  Widget _part(TotalPart p) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (p.value.isEmpty)
        Text(
          p.label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: GreenWhite.onNight,
          ),
        )
      else ...[
        Text(p.label, style: small),
        const SizedBox(height: 2),
        // A long amount shrinks rather than breaking in two.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(p.value, style: big(two: parts.length > 1)),
        ),
      ],
      if (p.note.isNotEmpty) Text(p.note, style: small),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final help = helpBody.isNotEmpty;
    return Material(
      color: GreenWhite.night,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, help ? 8 : 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 7),
                child:
                    child ??
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (top.isNotEmpty) ...[
                          Text(top, style: small),
                          const SizedBox(height: 6),
                        ],
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (i, p) in parts.indexed) ...[
                                if (i > 0)
                                  Container(
                                    width: 1,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    color: GreenWhite.nightLine,
                                  ),
                                Expanded(child: _part(p)),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
              ),
            ),
            if (help)
              HelpButton(
                key: helpKey,
                title: helpTitle,
                body: helpBody,
                icon: SolarIconsOutline.questionCircle,
                onDark: true,
              ),
          ],
        ),
      ),
    );
  }
}

/// A white card with a thin line round it. The line stays put when a part of
/// the card slides (contact_buttons.dart), and what slides keeps inside it.
class LinedCard extends StatelessWidget {
  const LinedCard({super.key, required this.children});

  final List<Widget> children;

  /// The thin line between two parts of the card.
  static const line = Divider(height: 1, color: GreenWhite.line);

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      border: Border.all(color: GreenWhite.line),
      borderRadius: BorderRadius.circular(16),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Material(
        color: GreenWhite.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

/// A green icon on a pale green square, at the start of a row.
class SoftIcon extends StatelessWidget {
  const SoftIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      color: GreenWhite.soft,
      borderRadius: BorderRadius.circular(10),
      border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
    ),
    child: Icon(icon, size: 20, color: GreenWhite.greenInk),
  );
}

/// A short number in a pale green circle: how many are left, the end of a
/// label's number. A long one shrinks to fit.
class SoftNumber extends StatelessWidget {
  const SoftNumber(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    padding: const EdgeInsets.all(6),
    decoration: const BoxDecoration(
      color: GreenWhite.soft,
      shape: BoxShape.circle,
      border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
    ),
    alignment: Alignment.center,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: GreenWhite.greenInk,
        ),
      ),
    ),
  );
}

/// Three amounts side by side on a pale strip: bought, paid, owed.
class AmountStrip extends StatelessWidget {
  const AmountStrip(this.amounts, {super.key});

  /// The words, the amount, and whether it is money still owed (red).
  final List<(String, String, bool)> amounts;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      color: GreenWhite.surfaceMuted,
      borderRadius: BorderRadius.circular(12),
      border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, value, bad) in amounts)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: GreenWhite.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: bad ? GreenWhite.lossInk : GreenWhite.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
