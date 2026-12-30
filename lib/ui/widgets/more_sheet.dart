import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../theme/form_look.dart';

import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';
import 'input_sheet.dart';

/// One row of a "More" sheet.
class MoreAction {
  const MoreAction({
    required this.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
    this.current = false,
  });

  /// For tests and the tour.
  final String key;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Drawn in the warning colour: a step that closes or undoes something.
  final bool destructive;

  /// How it is now (the job's status): ticked, and tapping it only closes.
  final bool current;
}

/// THE "MORE" SHEET
///
/// A page shows one main button; the actions people use now and then are
/// plain rows in a bottom sheet instead of a row of buttons on the page. The
/// chosen row runs AFTER the sheet has closed, so an action that opens a
/// sheet of its own opens it cleanly.
Future<void> showMoreSheet(
  BuildContext context, {
  required String title,
  required List<MoreAction> actions,
  List<Widget> extra = const [],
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
/// a plain row in the More sheet. A page never shows a row of buttons: the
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
