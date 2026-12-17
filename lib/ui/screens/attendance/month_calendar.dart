import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../domain/attendance/day_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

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
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime day;
  final DayMark mark;

  /// Punched in with no punch out yet.
  final bool open;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colours = context.shopColors;
    final faint =
        mark == DayMark.off ||
        mark == DayMark.outside ||
        mark == DayMark.upcoming;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: isSelected ? colours.infoSoft : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: isToday
              ? BorderSide(color: theme.colorScheme.primary, width: 1.5)
              : BorderSide.none,
        ),
        child: InkWell(
          key: Key('cal-day-${day.day}'),
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${day.day}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: faint ? AppTheme.textSecondary : null,
                  fontWeight: isToday ? FontWeight.w800 : null,
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 20,
                child: _markIcon(context, colours),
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
      DayMark.present => Icon(
        SolarIconsBold.checkCircle,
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

/// What the marks mean, in words, under the calendar.
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colours = context.shopColors;
    final style = Theme.of(context).textTheme.bodySmall;
    Widget item(Widget icon, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 4),
        Text(label, style: style),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              item(
                Icon(
                  SolarIconsBold.checkCircle,
                  size: 16,
                  color: colours.good,
                ),
                l10n.attPresent,
              ),
              const SizedBox(width: 14),
              item(
                Icon(
                  SolarIconsOutline.closeCircle,
                  size: 16,
                  color: colours.stop,
                ),
                l10n.attAbsent,
              ),
              const SizedBox(width: 14),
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
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(l10n.attTapDay, style: style),
      ],
    );
  }
}
