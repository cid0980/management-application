import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../domain/attendance/day_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../theme/form_look.dart';
import '../../theme/green_white.dart';

/// THE MONTH AS A CALENDAR (owner, 16 Dec 2026).
///
/// A tick on a day they punched in, a red cross on a past working day with
/// no punch (the day taken off a monthly salary), and an empty day for
/// leave. Weekly days off, days to come, and days before they joined or
/// after they left are drawn faint. Tapping a day picks it; the page shows
/// that day's punches under the calendar.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.summary,
    required this.today,
    required this.selected,
    required this.onPick,
  });

  /// Any day of the month shown.
  final DateTime month;
  final MonthSummary summary;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final first = DateTime(month.year, month.month);
    final days = DateTime(month.year, month.month + 1, 0).day;
    // Sunday is 0 in MaterialLocalizations, 7 in DateTime.weekday.
    final startIndex = material.firstDayOfWeekIndex;
    final lead = (first.weekday % 7 - startIndex) % 7;
    final names = [
      for (var i = 0; i < 7; i++) material.narrowWeekdays[(startIndex + i) % 7],
    ];
    final cells = <Widget>[
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= days; d++)
        _DayCell(
          day: DateTime(month.year, month.month, d),
          mark:
              summary.marks[DateTime(month.year, month.month, d)] ??
              DayMark.upcoming,
          open: summary.days.any(
            (w) => w.date.day == d && w.date.month == month.month && w.open,
          ),
          late: summary.days.any(
            (w) =>
                w.date.day == d &&
                w.date.month == month.month &&
                (w.late || w.early),
          ),
          isToday: _sameDay(DateTime(month.year, month.month, d), today),
          isSelected:
              selected != null &&
              _sameDay(DateTime(month.year, month.month, d), selected!),
          onTap: () => onPick(DateTime(month.year, month.month, d)),
        ),
    ];
    final theme = Theme.of(context);
    return Card(
      key: const Key('month-calendar'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                for (final n in names)
                  Expanded(
                    child: Text(
                      n,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 0.82,
              children: cells,
            ),
            const SizedBox(height: 8),
            const _Legend(),
          ],
        ),
      ),
    );
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.mark,
    required this.open,
    this.late = false,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime day;
  final DayMark mark;

  /// Punched in with no punch out yet.
  final bool open;

  /// Came in late or left early: a small dot in the corner.
  final bool late;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colours = context.shopColors;
    final look = context.look;
    final faint =
        mark == DayMark.off ||
        mark == DayMark.outside ||
        mark == DayMark.upcoming;
    // One family of looks (owner, 22 Dec 2026): the picked day is filled
    // soft green, today has a green ring, a day off is shaded grey.
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: isSelected
            ? look.soft
            : mark == DayMark.off
            ? look.track
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: isSelected
              ? BorderSide(color: look.brand, width: 1.5)
              : isToday
              ? BorderSide(color: look.brand.withValues(alpha: 0.55))
              : mark == DayMark.off
              ? BorderSide(color: look.line)
              : BorderSide.none,
        ),
        child: InkWell(
          key: Key('cal-day-${day.day}'),
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${day.day}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: faint ? AppTheme.textSecondary : look.ink,
                        fontWeight: isToday || isSelected
                            ? FontWeight.w800
                            : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    SizedBox(height: 20, child: _markIcon(context, colours)),
                  ],
                ),
              ),
              if (late)
                Positioned(
                  top: 5,
                  right: 6,
                  child: Container(
                    key: Key('cal-late-${day.day}'),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: colours.wait,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _markIcon(BuildContext context, ShopColors colours) {
    final l10n = context.l10n;
    return switch (mark) {
      // A day with no punch out has its own mark (a clock), not a tick in
      // another colour: it is not settled yet.
      DayMark.present => Icon(
        open ? SolarIconsOutline.clockCircle : SolarIconsBold.checkCircle,
        key: Key('cal-mark-present-${day.day}'),
        size: 18,
        color: open ? colours.wait : colours.good,
        semanticLabel: open ? l10n.attOpenDay : l10n.attPresent,
      ),
      DayMark.halfDay => Icon(
        SolarIconsOutline.checkCircle,
        key: Key('cal-mark-half-${day.day}'),
        size: 18,
        color: colours.good,
        semanticLabel: l10n.attHalfDay,
      ),
      DayMark.absent => Icon(
        SolarIconsOutline.closeCircle,
        key: Key('cal-mark-absent-${day.day}'),
        size: 18,
        color: colours.stop,
        semanticLabel: l10n.attAbsent,
      ),
      // Leave is left empty on purpose (owner's ask), with a word for a
      // screen reader.
      DayMark.leave => Semantics(
        key: Key('cal-mark-leave-${day.day}'),
        label: l10n.attLeave,
        child: const SizedBox.shrink(),
      ),
      DayMark.off ||
      DayMark.upcoming ||
      DayMark.outside => const SizedBox.shrink(),
    };
  }
}

/// What the marks mean, in words, under the calendar: every mark the
/// calendar uses (owner, 22 Dec 2026: the orange days were not in it).
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colours = context.shopColors;
    final look = context.look;
    final style = Theme.of(context).textTheme.bodySmall;
    Widget item(Widget icon, String label, String key) => Row(
      key: Key('legend-$key'),
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 16, child: Center(child: icon)),
        const SizedBox(width: 4),
        Text(label, style: style),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(height: 1, color: look.line),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            item(
              Icon(SolarIconsBold.checkCircle, size: 16, color: colours.good),
              l10n.attPresent,
              'present',
            ),
            item(
              Icon(
                SolarIconsOutline.checkCircle,
                size: 16,
                color: colours.good,
              ),
              l10n.attHalfDay,
              'half',
            ),
            item(
              Icon(
                SolarIconsOutline.clockCircle,
                size: 16,
                color: colours.wait,
              ),
              l10n.attLegendOpen,
              'open',
            ),
            item(
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: colours.wait,
                  shape: BoxShape.circle,
                ),
              ),
              l10n.attLegendLate,
              'late',
            ),
            item(
              Icon(
                SolarIconsOutline.closeCircle,
                size: 16,
                color: colours.stop,
              ),
              l10n.attAbsent,
              'absent',
            ),
            item(
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.textSecondary),
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              l10n.attLeave,
              'leave',
            ),
            item(
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: look.track,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.fromBorderSide(
                    BorderSide(color: GreenWhite.edge),
                  ),
                ),
              ),
              l10n.attWeeklyOff,
              'off',
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(l10n.attTapDay, style: style),
      ],
    );
  }
}
