import 'package:flutter/material.dart';

import '../../domain/settings/option_set.dart' show normalizeOption;
import '../../domain/common/money.dart';
import '../theme/green_white.dart';
import 'field_help.dart' show HelpButton;

import 'package:solar_icons/solar_icons.dart';

/// THE BIG TOP OF A PAGE UNDER MORE OR SETTINGS
///
/// (Owner, 30 Dec 2026: Tasks, Suppliers and the lists first.) The page's
/// name in big letters, one short line of the shop's own figures under it,
/// and a small picture of them at the right. No box round it. The frame's
/// top bar then has only Back and the question mark.
class PageTop extends StatelessWidget {
  const PageTop({super.key, this.line = '', this.end});

  /// "3 left · 1 late": figures, never an explanation (that is behind the
  /// question mark).
  final String line;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final name = PageName.of(context);
    if (name.isEmpty && line.isEmpty && end == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (name.isNotEmpty)
                  // A long name in Tamil gets smaller, not a second line.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      name,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 19,
                        height: 1.2,
                        letterSpacing: -0.6,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.ink,
                      ),
                    ),
                  ),
                if (line.isNotEmpty)
                  Text(
                    line,
                    key: const Key('page-top-line'),
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: GreenWhite.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
          if (end != null) ...[const SizedBox(width: 12), end!],
        ],
      ),
    );
  }
}

/// The name the frame gives the page it holds, for [PageTop] to draw. Empty
/// where the frame's own top bar says it, and for a page pumped on its own.
class PageName extends InheritedWidget {
  const PageName({super.key, required this.name, required super.child});

  final String name;

  static String of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PageName>()?.name ?? '';

  @override
  bool updateShouldNotify(PageName oldWidget) => oldWidget.name != name;
}

/// How much of something is done: a ring with "2/5" in it.
class DoneRing extends StatelessWidget {
  const DoneRing({super.key, required this.done, required this.of});

  final int done;
  final int of;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 58,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: const EdgeInsets.all(3.5),
          child: CircularProgressIndicator(
            value: of == 0 ? 0 : done / of,
            strokeWidth: 7,
            strokeCap: StrokeCap.round,
            color: GreenWhite.green,
            backgroundColor: GreenWhite.line,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(13),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$done/$of',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: GreenWhite.ink,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// A page that has nothing to list yet (loading, empty, an error), under its
/// own big name.
class UnderPageTop extends StatelessWidget {
  const UnderPageTop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const PageTop(),
      Expanded(child: child),
    ],
  );
}

/// The one figure a page is about, in its biggest letters.
class BigFigure extends StatelessWidget {
  const BigFigure(this.words, {super.key});

  final String words;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      words,
      maxLines: 1,
      style: const TextStyle(
        fontSize: 25,
        height: 1.15,
        letterSpacing: -1,
        fontWeight: FontWeight.w700,
        color: GreenWhite.ink,
      ),
    ),
  );
}

/// What the shop owes on a page, under its name: the words, the figure in big
/// letters and, when [paid] is given, a bar of what is paid. While searching
/// ([small]) it is one line, so the keyboard leaves room for what is found.
class OwedFigure extends StatelessWidget {
  const OwedFigure({
    super.key,
    required this.words,
    required this.owed,
    this.paid,
    this.small = false,
    this.paidWord = '',
    this.owedWord = '',
  });

  final String words;
  final num owed;
  final num? paid;
  final bool small;
  final String paidWord;
  final String owedWord;

  @override
  Widget build(BuildContext context) {
    if (small) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(
          children: [
            Expanded(child: Text(words, style: kRowSmall)),
            if (owed > 0) ...[
              const SizedBox(width: 10),
              Text(rupees(owed), style: kRowPrice),
            ],
          ],
        ),
      );
    }
    final given = paid ?? 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (owed > 0) ...[
            Text(words, style: kRowSmall),
            BigFigure(rupees(owed)),
          ] else
            Text(
              words,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: GreenWhite.greenInk,
              ),
            ),
          if (given > 0) ...[
            const SizedBox(height: 10),
            PaidBar(paid: given, owed: owed, height: 12),
            const SizedBox(height: 6),
            BarEnds(
              '$paidWord ${rupees(given)}',
              owed > 0 ? '$owedWord ${rupees(owed)}' : '',
            ),
          ],
        ],
      ),
    );
  }
}

/// The words under a bar: one at each end, on two lines when both do not fit.
class BarEnds extends StatelessWidget {
  const BarEnds(this.start, this.end, {super.key});

  final String start;
  final String end;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 12,
    children: [
      Text(start, style: kRowSmall),
      if (end.isNotEmpty) Text(end, style: kRowSmall),
    ],
  );
}

/// Amounts side by side as one line, each as long as its share. A small one
/// is still wide enough to be seen.
class SplitBar extends StatelessWidget {
  const SplitBar(this.parts, {super.key, this.height = 12});

  final List<(num, Color)> parts;
  final double height;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final p in parts)
        if (p.$1 > 0) p,
    ];
    final whole = shown.fold<num>(0, (t, p) => t + p.$1);
    if (whole <= 0) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (amount, color)) in shown.indexed) ...[
                if (i > 0) const SizedBox(width: 2),
                Expanded(
                  flex: (1000 * amount / whole).round().clamp(15, 1000),
                  child: ColoredBox(color: color),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// What is paid (green) and what is still owed (black), as one line.
class PaidBar extends StatelessWidget {
  const PaidBar({
    super.key,
    required this.paid,
    required this.owed,
    this.height = 6,
  });

  final num paid;
  final num owed;
  final double height;

  @override
  Widget build(BuildContext context) => SplitBar([
    (paid, GreenWhite.green),
    (owed, GreenWhite.night),
  ], height: height);
}

/// The small square of a colour in a [SplitBar], beside its words.
class BarKey extends StatelessWidget {
  const BarKey(this.color, {super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(3),
    ),
  );
}

/// "Today", a date, "Late": over one part of a list, with its figure at the
/// right.
class ListPartHead extends StatelessWidget {
  const ListPartHead(
    this.words, {
    super.key,
    this.figure = '',
    this.color = GreenWhite.ink,
    this.help = '',
  });

  /// What the part is for, behind its "?" at the end of the line.
  final String help;

  final String words;
  final String figure;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 2),
    child: Row(
      children: [
        Expanded(
          child: Text(
            words,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
        Text(
          figure,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        if (help.isNotEmpty) HelpButton(title: words, body: help),
      ],
    ),
  );
}

/// The small words of a row.
const kRowSmall = TextStyle(
  fontSize: 12,
  height: 1.35,
  color: GreenWhite.inkMuted,
);

/// The name in a row.
const kRowName = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w600,
  color: GreenWhite.ink,
);

/// The amount on a card or a row: the Repairs page's size on every list
/// (owner, 2026-12-31).
const kRowPrice = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w700,
  color: GreenWhite.ink,
);

/// The line under a row of a list that has no box round it.
const kRowLine = BoxDecoration(
  border: Border(bottom: BorderSide(color: GreenWhite.line)),
);

/// The first letter of a name in a filled circle.
class LetterDot extends StatelessWidget {
  const LetterDot(
    this.name, {
    super.key,
    this.size = 42,
    this.green = false,
    this.letters,
    this.icon,
  });

  /// "RK" in place of the one letter.
  final String? letters;

  /// A picture in place of a letter (a kind of expense, no name given).
  final IconData? icon;

  final String name;
  final double size;
  final bool green;

  @override
  Widget build(BuildContext context) {
    final word = name.trim();
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: green ? GreenWhite.green : GreenWhite.night,
          shape: BoxShape.circle,
        ),
        child: icon != null
            ? Icon(icon, size: size * 0.5, color: GreenWhite.onNight)
            : Text(
                letters ??
                    (word.isEmpty ? '?' : word.characters.first.toUpperCase()),
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: size * (letters == null ? 0.42 : 0.36),
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: GreenWhite.onNight,
                ),
              ),
      ),
    );
  }
}

/// Filters as words on one line, the picked one over a green bar. Scrolls
/// sideways when they do not all fit.
class LineTabs extends StatelessWidget {
  const LineTabs({super.key, required this.tabs});

  final List<({Key key, String label, int? count, bool on, VoidCallback tap})>
  tabs;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: GreenWhite.line)),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          for (final t in tabs)
            Semantics(
              button: true,
              selected: t.on,
              child: InkWell(
                key: t.key,
                onTap: t.tap,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: IntrinsicWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 13),
                        Text(
                          t.count == null ? t.label : '${t.label} ${t.count}',
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: t.on
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: t.on ? GreenWhite.ink : GreenWhite.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: t.on ? GreenWhite.green : Colors.transparent,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// The colour a name says, for the colours the shop sees most; null for one
/// not known. "Midnight Black", "Ocean Blue": the colour word inside the
/// shop's own name counts.
Color? colourOfName(String name) {
  final key = normalizeOption(name);
  return _known[key] ??
      [
        for (final w in key.split(RegExp(r'[^a-z]+')))
          if (_known[w] != null) _known[w]!,
      ].firstOrNull;
}

const Map<String, Color> _known = {
  'black': Color(0xFF1F1F1F),
  'white': Color(0xFFFFFFFF),
  'blue': Color(0xFF1E5BD6),
  'green': Color(0xFF2E8B57),
  'red': Color(0xFFD32F2F),
  'gold': Color(0xFFD4AF37),
  'silver': Color(0xFFC0C0C0),
  'grey': Color(0xFF8A8F98),
  'gray': Color(0xFF8A8F98),
  'purple': Color(0xFF7B3FBF),
  'pink': Color(0xFFE91E63),
  'yellow': Color(0xFFFBC02D),
  'orange': Color(0xFFF57C00),
  'brown': Color(0xFF6D4C41),
};

/// A block of the colour a name says; an empty box for one not known, not a
/// guess.
class ColourBlock extends StatelessWidget {
  const ColourBlock(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: colourOfName(name),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: GreenWhite.edge),
      ),
    ),
  );
}

/// Five stars in the app's green; red when the customer gave one or two.
class FiveStars extends StatelessWidget {
  const FiveStars(this.stars, {super.key, this.size = 17, this.color});

  /// Another colour than the one the stars would say.
  final Color? color;

  final num stars;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 5; i++)
        Icon(
          i < stars.round() ? SolarIconsBold.star : SolarIconsOutline.star,
          size: size,
          color: color ?? (stars < 2.5 ? GreenWhite.lossInk : GreenWhite.green),
        ),
    ],
  );
}

/// How much of a whole, on a white track with a green line.
class FillBar extends StatelessWidget {
  const FillBar(this.part, {super.key, this.color = GreenWhite.green});

  /// 0 to 1.
  final double part;
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      height: 9,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: GreenWhite.edge),
      ),
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: part.clamp(0, 1),
        heightFactor: 1,
        child: ColoredBox(color: color),
      ),
    ),
  );
}
