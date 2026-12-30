import 'package:flutter/material.dart';

import '../theme/green_white.dart';
import 'total_box.dart';

/// WHAT OPENS UNDER A LINE OF A DETAILS PAGE, ONE SHAPE FOR ALL OF IT
///
/// (Owner, 2026-12-30: two parts opened together did not line up.) The part
/// is a stretch of the card it opened in, under a thin line: no box of its
/// own, its icons, words and buttons on the same edges as the lines above
/// it. Any [Card] inside is drawn flat, and a card of facts leaves out its
/// title, which the line above already says.
class OpenedPart extends StatelessWidget {
  const OpenedPart({super.key, required this.child});

  final Widget child;

  /// The edges everything in a details card keeps.
  static const double start = 14;
  static const double end = 12;

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_Opened>() != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Opened(
      child: Theme(
        data: theme.copyWith(
          cardTheme: theme.cardTheme.copyWith(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: GreenWhite.surface,
            shape: const RoundedRectangleBorder(),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [LinedCard.line, child],
        ),
      ),
    );
  }
}

class _Opened extends InheritedWidget {
  const _Opened({required super.child});

  @override
  bool updateShouldNotify(_Opened old) => false;
}

/// One opened fact with something to do about it (the lock and Show, the
/// technician and Change): the icon in its square, the name small over the
/// value, the button at the end.
class OpenedFact extends StatelessWidget {
  const OpenedFact({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueKey,
    this.more = const [],
    this.action,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Key? valueKey;

  /// Under the value.
  final List<Widget> more;
  final Widget? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          OpenedPart.start,
          10,
          OpenedPart.end,
          10,
        ),
        child: Row(
          children: [
            SoftIcon(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: GreenWhite.inkMuted,
                    ),
                  ),
                  Text(
                    value,
                    key: valueKey,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: GreenWhite.ink,
                    ),
                  ),
                  ...more,
                ],
              ),
            ),
            if (action != null) ...[const SizedBox(width: 10), action!],
          ],
        ),
      ),
    ),
  );
}
