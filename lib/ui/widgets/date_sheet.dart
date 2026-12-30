import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

import 'package:intl/intl.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../domain/common/dates.dart';

import '../../l10n/l10n.dart';
import 'input_sheet.dart';
import 'shop_sound.dart';
import '../theme/green_white.dart';

/// The band over what the wheel is on: green lines, not the phone's grey
/// (owner: no grey anywhere).
Widget _pickedBand(
  BuildContext context, {
  required int selectedIndex,
  required int columnCount,
}) => const DecoratedBox(
  decoration: BoxDecoration(
    border: Border.symmetric(
      horizontal: BorderSide(color: GreenWhite.green, width: 1.5),
    ),
  ),
);

/// The tick a wheel makes as each row passes under the finger (see
/// [ShopSound]; off with the switch in Settings).
void wheelTick() => ShopSound.tick();

/// [d] moved forward by [months], on the same day of the month — or the last
/// day of that month when it has no such day (31 Jan + 1 month = 28/29 Feb).
DateTime addMonthsTo(DateTime d, int months) {
  final index = d.year * 12 + (d.month - 1) + months;
  final y = index ~/ 12;
  final m = index % 12 + 1;
  final lastDay = DateTime(y, m + 1, 0).day;
  return DateTime(y, m, d.day > lastDay ? lastDay : d.day);
}

/// PICKING A DAY: FROM THE BOTTOM, THE USUAL ANSWERS FIRST, THEN A WHEEL
///
/// The usual answers are one tap, in a row across the top, and close the
/// sheet: today, tomorrow, in a few days or next week for a promised date;
/// today and the days before for something that already happened. A field
/// that is about a length of time — a warranty — passes [afterMonths]
/// (1, 3, 6 months, 1 year from today) instead.
///
/// For anything else, the wheels below turn day, month and year, the same
/// way the time sheet turns hours and minutes, and Done keeps what they show.
/// No calendar grid in the middle of the screen.
///
/// Null if the sheet is swiped away. Only days between [first] and [last]
/// are offered.
Future<DateTime?> pickDateSheet(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
  String? title,
  String? subtitle,
  List<int> afterMonths = const [],
}) {
  DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  final lo = day(first);
  final hi = day(last);
  DateTime clamp(DateTime d) =>
      d.isBefore(lo) ? lo : (d.isAfter(hi) ? hi : day(d));
  var picked = clamp(initial);
  return showInputSheet<DateTime>(
    context: context,
    builder: (outer) => StatefulBuilder(
      builder: (sheet, setSheet) {
        final l10n = sheet.l10n;
        final locale = Localizations.localeOf(sheet).toLanguageTag();
        final today = day(DateTime.now());
        final quick = <(String, DateTime, String)>[
          if (afterMonths.isNotEmpty)
            for (final n in afterMonths)
              (
                n == 12 ? l10n.dateOneYear : l10n.dateMonthsCount(n),
                addMonthsTo(today, n),
                'months$n',
              )
          else if (hi.isAfter(today)) ...[
            (l10n.today, today, 'today'),
            (l10n.dateTomorrow, today.add(const Duration(days: 1)), 'tomorrow'),
            (l10n.dateInDays(3), today.add(const Duration(days: 3)), 'in3'),
            (l10n.dateNextWeek, today.add(const Duration(days: 7)), 'week'),
          ] else ...[
            (l10n.today, today, 'today'),
            (
              l10n.dateYesterday,
              today.subtract(const Duration(days: 1)),
              'yesterday',
            ),
            (
              l10n.dateDaysAgo(2),
              today.subtract(const Duration(days: 2)),
              'ago2',
            ),
          ],
        ];
        final offered = [
          for (final q in quick)
            if (!q.$2.isBefore(lo) && !q.$2.isAfter(hi)) q,
        ];
        return InputSheet(
          title: Text(title ?? l10n.pickDateTitle),
          subtitle: subtitle,
          closable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (offered.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (label, d, key) in offered) ...[
                        QuickPill(
                          key: Key('date-$key'),
                          label: label,
                          selected: d == picked,
                          onTap: () => Navigator.of(sheet).pop(d),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              SizedBox(
                height: 180,
                child: CupertinoDatePicker(
                  selectionOverlayBuilder: _pickedBand,
                  key: const Key('date-calendar'),
                  mode: CupertinoDatePickerMode.date,
                  dateOrder: DatePickerDateOrder.dmy,
                  initialDateTime: picked,
                  minimumDate: lo,
                  maximumDate: hi,
                  minimumYear: lo.year,
                  maximumYear: hi.year,
                  onDateTimeChanged: (d) {
                    wheelTick();
                    setSheet(() => picked = day(d));
                  },
                ),
              ),
              const SizedBox(height: 10),
              // The day in words, weekday first, so "10 Dec" is never read as
              // the wrong week.
              Row(
                children: [
                  const Icon(SolarIconsOutline.calendar, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      DateFormat(
                        'EEEE, d MMMM y',
                        locale,
                      ).format(clamp(picked)),
                      key: const Key('date-words'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            FilledButton(
              key: const Key('date-done'),
              onPressed: () => Navigator.of(sheet).pop(clamp(picked)),
              child: Text(l10n.pickTimeDone),
            ),
          ],
        );
      },
    ),
  );
}

/// PICKING A TIME: FROM THE BOTTOM, 12-HOUR, THE USUAL ONES FIRST
///
/// The usual promise times are one tap in a row across the top; the wheel
/// below (hour, minute in fives, AM/PM) is for anything else, then Done. No
/// clock face in the middle of the screen. Null if swiped away.
Future<TimeOfDay?> pickTimeSheet(
  BuildContext context, {
  required TimeOfDay initial,
  String? title,
  String? subtitle,
  TimeOfDay? latest,
}) {
  int mins(TimeOfDay t) => t.hour * 60 + t.minute;
  // The wheel opens on a time the sheet itself accepts. Without [latest] the
  // nearest step will do. With it, the wheel opens on the last step that is
  // not after [latest] (1:30 at 1:33): the nearest step can lie after it, and
  // "Done" with nothing changed was then refused (fix prompt 113, A3).
  final base = latest != null && mins(initial) > mins(latest)
      ? latest
      : initial;
  var minute = latest == null
      ? (base.minute / 5).round() * 5
      : (base.minute ~/ 5) * 5;
  if (minute == 60) minute = 55;
  var picked = TimeOfDay(hour: base.hour, minute: minute);
  // With [latest] (today, for something that already happened): the quick
  // times still to come are not offered, and a later wheel time is refused
  // with a reason (fix prompt 108, A3).
  final quick = [
    for (final h in const [10, 12, 14, 16, 18, 20])
      if (latest == null || h * 60 <= mins(latest)) h,
  ];
  String? error;
  return showInputSheet<TimeOfDay>(
    context: context,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, setSheet) {
        final l10n = sheet.l10n;
        final now = TimeOfDay.now();
        String words(TimeOfDay t) =>
            formatTime12(DateTime(2000, 1, 1, t.hour, t.minute));
        return InputSheet(
          title: Text(title ?? l10n.pickTimeTitle),
          subtitle: subtitle,
          closable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Now first: most times typed in are "just now".
                    if (latest == null || mins(now) <= mins(latest)) ...[
                      QuickPill(
                        key: const Key('time-now'),
                        label: l10n.timeNowAt(words(now)),
                        selected: true,
                        onTap: () => Navigator.of(sheet).pop(now),
                      ),
                      const SizedBox(width: 8),
                    ],
                    for (final h in quick) ...[
                      QuickPill(
                        key: Key('time-$h'),
                        label: formatTime12(DateTime(2000, 1, 1, h)),
                        onTap: () =>
                            Navigator.of(sheet)
                                .pop(TimeOfDay(hour: h, minute: 0)),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 180,
                child: CupertinoDatePicker(
                  selectionOverlayBuilder: _pickedBand,
                  key: const Key('time-wheel'),
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: false,
                  minuteInterval: 5,
                  initialDateTime: DateTime(
                    2000,
                    1,
                    1,
                    picked.hour,
                    picked.minute,
                  ),
                  onDateTimeChanged: (d) {
                    wheelTick();
                    setSheet(() {
                      picked = TimeOfDay(hour: d.hour, minute: d.minute);
                      error = null;
                    });
                  },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(SolarIconsOutline.clockCircle, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    words(picked),
                    key: const Key('time-words'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    error!,
                    key: const Key('time-error'),
                    style: TextStyle(color: Theme.of(sheet).colorScheme.error),
                  ),
                ),
            ],
          ),
          actions: [
            FilledButton(
              key: const Key('time-done'),
              onPressed: () {
                if (latest != null && mins(picked) > mins(latest)) {
                  setSheet(
                    () => error = l10n.timeNotYet(
                      formatTime12(
                        DateTime(2000, 1, 1, latest.hour, latest.minute),
                      ),
                    ),
                  );
                  return;
                }
                Navigator.of(sheet).pop(picked);
              },
              child: Text(l10n.pickTimeDone),
            ),
          ],
        );
      },
    ),
  );
}

/// A DAY AND A TIME, EACH ITS OWN BUTTON
///
/// "📅 25/11/2026   🕕 6:00 PM": the day opens the day sheet, the time the
/// time sheet. Used for a repair's dates and an enquiry's call-back. Before,
/// only the day could be picked and the time stayed 18:00.
class DayTimeField extends StatelessWidget {
  const DayTimeField({
    super.key,
    required this.label,
    required this.fieldKey,
    required this.value,
    required this.onPicked,
    required this.first,
    required this.last,
    this.defaultHour = 18,
    this.error,
    this.emptyText,
    this.onCleared,
    this.clearTooltip,
  });

  final Widget label;
  final String fieldKey;
  final DateTime? value;
  final ValueChanged<DateTime> onPicked;
  final DateTime first;
  final DateTime last;
  final int defaultHour;
  final String? error;

  /// Said when there is no value yet (instead of "Not set").
  final String? emptyText;

  /// Shows an × that clears the value.
  final VoidCallback? onCleared;
  final String? clearTooltip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final v = value;
    return Padding(
      key: Key(fieldKey),
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: label),
              if (v != null && onCleared != null)
                IconButton(
                  key: Key('$fieldKey-clear'),
                  icon: const Icon(SolarIconsOutline.closeCircle),
                  tooltip: clearTooltip,
                  onPressed: onCleared,
                ),
            ],
          ),
          if (v == null && emptyText != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(emptyText!, style: theme.textTheme.bodySmall),
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: OutlinedButton(
                  key: Key('$fieldKey-day'),
                  onPressed: () async {
                    final now = DateTime.now();
                    final d = await pickDateSheet(
                      context,
                      initial: v ?? now,
                      first: first,
                      last: last,
                    );
                    if (d == null) return;
                    var at = DateTime(
                      d.year,
                      d.month,
                      d.day,
                      v?.hour ?? defaultHour,
                      v?.minute ?? 0,
                    );
                    // Today picked after the usual time has gone: the next
                    // full hour, not a time already past.
                    if (at.isBefore(first) &&
                        at.year == first.year &&
                        at.month == first.month &&
                        at.day == first.day) {
                      at = DateTime(
                        first.year,
                        first.month,
                        first.day,
                        first.hour + 1,
                      );
                    }
                    // Today picked when the usual time is still to come: now.
                    if (at.isAfter(last)) at = last;
                    onPicked(at);
                  },
                  style: _boxStyle,
                  child: Text(
                    v == null ? l10n.notSetTitle : formatDay(v),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  key: Key('$fieldKey-time'),
                  onPressed: () async {
                    final base = v ?? DateTime.now();
                    // On the last allowed day (today, for something that
                    // has happened), nothing after [last] is offered.
                    final sameDay =
                        base.year == last.year &&
                        base.month == last.month &&
                        base.day == last.day;
                    final t = await pickTimeSheet(
                      context,
                      initial: v == null
                          ? TimeOfDay(hour: defaultHour, minute: 0)
                          : TimeOfDay(hour: v.hour, minute: v.minute),
                      latest: sameDay ? TimeOfDay.fromDateTime(last) : null,
                    );
                    if (t == null) return;
                    onPicked(
                      DateTime(
                        base.year,
                        base.month,
                        base.day,
                        t.hour,
                        t.minute,
                      ),
                    );
                  },
                  style: _boxStyle,
                  child: Text(
                    v == null ? l10n.pickTimeButton : formatTime12(v),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A day or a time as a white box like a typed field's (the boards).
final ButtonStyle _boxStyle = OutlinedButton.styleFrom(
  backgroundColor: Colors.white,
  foregroundColor: AppTheme.text,
  side: const BorderSide(color: AppTheme.fieldBorder),
  minimumSize: const Size.fromHeight(46),
  alignment: Alignment.centerLeft,
  padding: const EdgeInsets.symmetric(horizontal: 14),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  textStyle: const TextStyle(
    fontFamily: AppTheme.font,
    fontSize: 15,
    fontWeight: FontWeight.w400,
  ),
);
