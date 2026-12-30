import 'package:flutter/material.dart';

import '../../domain/settings/option_set.dart' show normalizeOption;
import '../theme/green_white.dart';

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
                        fontSize: 31,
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
                      fontSize: 15,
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
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: GreenWhite.ink,
              ),
            ),
          ),
        ),
      ],
    ),
  );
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
  Widget build(BuildContext context) {
    final whole = paid + owed;
    if (whole <= 0) return const SizedBox.shrink();
    final green = (1000 * paid / whole).round().clamp(0, 1000);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (green > 0)
                Expanded(
                  flex: green,
                  child: const ColoredBox(color: GreenWhite.green),
                ),
              if (green > 0 && green < 1000) const SizedBox(width: 2),
              if (green < 1000)
                Expanded(
                  flex: 1000 - green,
                  child: const ColoredBox(color: GreenWhite.night),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The first letter of a name in a filled circle.
class LetterDot extends StatelessWidget {
  const LetterDot(this.name, {super.key, this.size = 42, this.green = false});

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
        child: Text(
          word.isEmpty ? '?' : word.characters.first.toUpperCase(),
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: size * 0.42,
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
                            fontSize: 15,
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
