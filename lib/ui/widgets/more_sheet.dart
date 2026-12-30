import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../theme/form_look.dart';

import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/green_white.dart';
import 'input_sheet.dart';

/// One tile of a "More" sheet (a row where the sheet is a list to pick from).
class MoreAction {
  const MoreAction({
    required this.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.short,
    this.group,
    this.foot = false,
    this.destructive = false,
    this.current = false,
  });

  /// For tests and the tour.
  final String key;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Fewer words for the tile, where its group says the rest ("Job card"
  /// under Print). A screen reader still says [label].
  final String? short;

  /// The heading it stands under ("Print"). Headings show only on a sheet
  /// with enough tiles to need them.
  final String? group;

  /// A button at the foot, under the tiles: not an everyday step. A
  /// [destructive] one is always there, away from the others.
  final bool foot;

  /// Drawn in the warning colour: a step that closes or undoes something.
  final bool destructive;

  /// How it is now (the job's status): ticked, and tapping it only closes.
  final bool current;
}

/// THE "MORE" SHEET
///
/// A page shows one main button; the actions people use now and then are in
/// a bottom sheet instead of a row of buttons on the page: small tiles, a
/// picture and a word each, in groups, all one tap away (look A, owner,
/// 2026-12-30; they were one long list). The chosen one runs AFTER the sheet
/// has closed, so an action that opens a sheet of its own opens it cleanly.
///
/// [asList]: plain rows, for picking one of several with today's ticked.
Future<void> showMoreSheet(
  BuildContext context, {
  required String title,
  required List<MoreAction> actions,
  List<Widget> extra = const [],
  bool asList = false,
}) async {
  final chosen = await showInputSheet<MoreAction>(
    context: context,
    builder: (sheet) {
      final scheme = Theme.of(sheet).colorScheme;
      return InputSheet(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!asList)
              _Tiles(
                actions: actions,
                onPicked: (a) => Navigator.of(sheet).pop(a),
              )
            else
              for (final a in actions)
                ListTile(
                  key: Key(a.key),
                  contentPadding: EdgeInsets.zero,
                  selected: a.current,
                  leading: Icon(
                    a.current ? SolarIconsBold.checkCircle : a.icon,
                    color: a.destructive ? scheme.error : null,
                  ),
                  title: Text(
                    a.label,
                    style: TextStyle(
                      color: a.destructive ? scheme.error : null,
                      fontWeight: a.current ? FontWeight.w700 : null,
                    ),
                  ),
                  onTap: () => Navigator.of(sheet).pop(a),
                ),
            ...extra,
          ],
        ),
        actions: const [],
      );
    },
  );
  if (chosen != null && !chosen.current && context.mounted) chosen.onTap();
}

/// How many tiles go on each line: three, and never one left over alone.
List<int> moreTileRows(int count) {
  if (count == 1) return const [1];
  final rows = <int>[];
  var left = count;
  while (left > 0) {
    final take = left == 2 || left == 4 ? 2 : (left < 3 ? left : 3);
    rows.add(take);
    left -= take;
  }
  return rows;
}

/// The tiles of a More sheet, group by group, and its foot buttons.
class _Tiles extends StatelessWidget {
  const _Tiles({required this.actions, required this.onPicked});

  final List<MoreAction> actions;
  final ValueChanged<MoreAction> onPicked;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      for (final a in actions)
        if (!a.foot && !a.destructive) a,
    ];
    final foot = [
      for (final a in actions)
        if (a.destructive) a,
      for (final a in actions)
        if (a.foot && !a.destructive) a,
    ];
    final groups = <String, List<MoreAction>>{};
    // Up to four tiles are seen at a glance: no headings.
    final headed = tiles.length > 4;
    for (final a in tiles) {
      groups.putIfAbsent(headed ? a.group ?? '' : '', () => []).add(a);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: name, value: list) in groups.entries) ...[
          if (name.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 8),
              child: Semantics(
                header: true,
                child: Text(
                  name.toUpperCase(),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: GreenWhite.inkMuted,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
          ..._rows(list, (a) => _Tile(action: a, onTap: () => onPicked(a))),
        ],
        if (foot.isNotEmpty) ...[
          if (tiles.isNotEmpty) const SizedBox(height: 8),
          ..._rows(
            foot,
            (a) => _FootButton(action: a, onTap: () => onPicked(a)),
          ),
        ],
      ],
    );
  }

  /// [list] in lines; the tiles of one line are as tall as its tallest.
  List<Widget> _rows(
    List<MoreAction> list,
    Widget Function(MoreAction a) draw,
  ) {
    final out = <Widget>[];
    var at = 0;
    for (final n in moreTileRows(list.length)) {
      out.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, a) in list.sublist(at, at + n).indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: draw(a)),
                ],
              ],
            ),
          ),
        ),
      );
      at += n;
    }
    return out;
  }
}

/// One action: its picture and its words.
class _Tile extends StatelessWidget {
  const _Tile({required this.action, required this.onTap});

  final MoreAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: action.label,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: GreenWhite.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: GreenWhite.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key(action.key),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 80),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(action.icon, size: 23, color: GreenWhite.greenInk),
                const SizedBox(height: 7),
                Text(
                  action.short ?? action.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: GreenWhite.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A step that is not an everyday one: a round button under the tiles, red
/// when it closes or undoes something.
class _FootButton extends StatelessWidget {
  const _FootButton({required this.action, required this.onTap});

  final MoreAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final red = action.destructive;
    final ink = red ? GreenWhite.lossInk : GreenWhite.ink;
    return OutlinedButton(
      key: Key(action.key),
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        minimumSize: const Size(0, 50),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        side: BorderSide(
          color: red ? ink.withValues(alpha: 0.35) : GreenWhite.line,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(action.icon, size: 19),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              action.label,
              textAlign: TextAlign.center,
              // The picture stays beside words that take two lines.
              textWidthBasis: TextWidthBasis.longestLine,
              style: const TextStyle(
                fontSize: 14,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The standard "More" button beside a page's main button.
class MoreButton extends StatelessWidget {
  const MoreButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
    icon: const Icon(SolarIconsOutline.menuDots),
    label: Text(context.l10n.moreButton),
  );
}

/// The main button of a page: what usually happens next.
class StepAction {
  const StepAction({
    required this.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.positive = false,
  });

  /// For tests and the tour.
  final String key;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Money coming in or work finished: drawn green.
  final bool positive;
}

/// THE FOOT OF EVERY DETAILS PAGE (one rule, in one place)
///
/// ONE big button (what usually happens next) and "More". Everything else is
/// a tile in the More sheet. A page never shows a row of buttons: the
/// owner asked for one button after another, and a test counts the buttons
/// on every details page.
class StepBar extends StatelessWidget {
  const StepBar({
    super.key,
    required this.moreTitle,
    required this.more,
    this.main,
    this.extra = const [],
    this.moreKey = const Key('page-more'),
  });

  /// Null when nothing is next (a cancelled bill): More stands alone.
  final StepAction? main;
  final String moreTitle;
  final List<MoreAction> more;
  final List<Widget> extra;
  final Key moreKey;

  @override
  Widget build(BuildContext context) {
    final main = this.main;
    final showMore = more.isNotEmpty || extra.isNotEmpty;
    if (main == null && !showMore) return const SizedBox.shrink();
    final colours = context.shopColors;
    // The page's own colour: inside the app the bar sits over a band of
    // page colour that keeps it clear of the dock's +, and a white bar over
    // a grey band read as a gap (seen on the phone, 2026-12-08).
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            children: [
              if (main != null)
                Expanded(
                  child: FilledButton.icon(
                    key: Key(main.key),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      // One green for every main button in the new look.
                      backgroundColor: main.positive && !context.look.greenWhite
                          ? colours.good
                          : null,
                      foregroundColor: main.positive && !context.look.greenWhite
                          ? colours.onGood
                          : null,
                    ),
                    onPressed: main.onTap,
                    icon: Icon(main.icon),
                    // One line, smaller if a language needs it.
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(main.label, maxLines: 1),
                    ),
                  ),
                ),
              if (main != null && showMore) const SizedBox(width: 10),
              if (showMore)
                if (main == null)
                  Expanded(
                    child: MoreButton(
                      key: moreKey,
                      onPressed: () => _open(context),
                    ),
                  )
                else
                  MoreButton(key: moreKey, onPressed: () => _open(context)),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) =>
      showMoreSheet(context, title: moreTitle, actions: more, extra: extra);
}
