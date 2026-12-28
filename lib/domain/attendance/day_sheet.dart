/// PUNCHES INTO DAYS
///
/// One person's punches become days: hours worked, late, half day, overtime,
/// and the day left open by a forgotten punch-out. The owner's month sheet
/// and Phase 2's salary both read this, so the rules live in one place.
///
/// - Punches are taken in time order; voided ones are never counted, but
///   they stay on their day in [WorkDay.struck], with the reason, so the
///   owner can see what was removed and why.
/// - An "in" is closed by the next "out" within [kMaxShift]. That also
///   closes a shift that runs past midnight; the hours belong to the day it
///   started.
/// - Two "in"s on the same day without an "out" between: the first counts
///   (a double tap). An "in" left without an "out" makes its day OPEN: none
///   of that stretch is counted, and the day is flagged for the owner (today
///   it is simply "still in").
/// - An "out" with no "in" before it is a stray, flagged, never counted.
library;

import 'attendance_rules.dart';
import 'punch.dart';

/// The longest an "in" can wait for its "out". Longer is a forgotten punch.
const kMaxShift = Duration(hours: 16);

class WorkDay {
  WorkDay(this.date);

  /// Local midnight of the day.
  final DateTime date;
  final List<Punch> punches = [];

  /// Punches the owner struck out: shown, never counted.
  final List<Punch> struck = [];
  int minutes = 0;
  bool open = false;
  bool strayOut = false;
  bool late = false;
  int lateByMin = 0;

  /// The last punch out of the day came before closing time (more than the
  /// shop's grace minutes before it), by [earlyByMin] minutes.
  bool early = false;
  int earlyByMin = 0;

  /// When the day's last stretch ended; null while a stretch is still open.
  DateTime? lastOut;

  /// The punch out the app made at closing time for a punch in left
  /// without one (owner, 22 Dec 2026). Not stored: a punch out the owner
  /// adds by hand takes its place.
  DateTime? autoOut;
  bool halfDay = false;
  int overtimeMin = 0;
  bool weeklyOff = false;

  bool get present => punches.any((p) => p.isIn);

  /// Counted as a day worked: they came in and the day is closed (a day
  /// left open is not paid until its punch out is added, owner 22 Dec
  /// 2026).
  bool get counts => present && !open;

  /// Something the owner should look at.
  bool get flagged => open || strayOut;
}

DateTime _day(DateTime t) {
  final l = t.toLocal();
  return DateTime(l.year, l.month, l.day);
}

/// The days of [punches] (one person's), with the shop's [rules]. [now]
/// tells today apart: an open "in" today is "still in", not forgotten.
List<WorkDay> workDays(
  Iterable<Punch> punches,
  AttendanceRules rules, {
  required DateTime now,
}) {
  final sorted = punches.where((p) => !p.voided).toList()
    ..sort((a, b) => a.at.compareTo(b.at));
  final days = <DateTime, WorkDay>{};
  WorkDay dayOf(DateTime t) {
    final d = _day(t);
    return days.putIfAbsent(d, () {
      final w = WorkDay(d)..weeklyOff = rules.weeklyOff.contains(d.weekday);
      return w;
    });
  }

  for (final p in punches.where((p) => p.voided)) {
    dayOf(p.at).struck.add(p);
  }

  final closes = rules.closesMinute;
  final opens = rules.opensMinute;

  // A punch in left without a punch out is closed by the app at closing
  // time, when the in was part of the shop's day: a working day with
  // opening and closing times set, no earlier than two hours before
  // opening and before closing. Counted from opening at the earliest, so
  // a stray tap in the night is not paid as hours. Anything else stays
  // open (not paid) for the owner to settle.
  bool autoClose(Punch start) {
    if (opens == null || closes == null) return false;
    final d = _day(start.at);
    if (rules.weeklyOff.contains(d.weekday)) return false;
    final local = start.at.toLocal();
    final minute = local.hour * 60 + local.minute;
    if (minute < opens - 120 || minute >= closes) return false;
    final closeAt = d.add(Duration(minutes: closes));
    if (now.isBefore(closeAt)) return false;
    final openAt = d.add(Duration(minutes: opens));
    final from = local.isAfter(openAt) ? local : openAt;
    final w = dayOf(start.at);
    w.minutes += closeAt.difference(from).inMinutes;
    w.autoOut = closeAt;
    w.lastOut = closeAt;
    return true;
  }

  void leftOpen(Punch start) {
    if (!autoClose(start)) dayOf(start.at).open = true;
  }

  Punch? openIn;
  for (final p in sorted) {
    dayOf(p.at).punches.add(p);
    if (p.isIn) {
      if (openIn != null) {
        // Same day: a second tap, the first stands. Another day: the
        // earlier one was never closed.
        if (_day(openIn.at) == _day(p.at)) continue;
        leftOpen(openIn);
      }
      openIn = p;
      // A new stretch: the day has not ended until it is closed.
      dayOf(p.at).lastOut = null;
    } else {
      final start = openIn;
      if (start == null || p.at.difference(start.at) > kMaxShift) {
        if (start != null) leftOpen(start);
        dayOf(p.at).strayOut = true;
        openIn = null;
        continue;
      }
      final w = dayOf(start.at);
      w.minutes += p.at.difference(start.at).inMinutes;
      w.lastOut = p.at;
      if (closes != null) {
        final d = _day(start.at);
        final closeAt = DateTime(
          d.year,
          d.month,
          d.day,
        ).add(Duration(minutes: closes));
        final from = start.at.toLocal().isAfter(closeAt)
            ? start.at.toLocal()
            : closeAt;
        final extra = p.at.toLocal().difference(from).inMinutes;
        if (extra > 0) w.overtimeMin += extra;
      }
      openIn = null;
    }
  }
  if (openIn != null) {
    final d = _day(openIn.at);
    // Today: still in, until closing time passes (then the app punches
    // them out at closing, when it may).
    if (d != _day(now)) {
      leftOpen(openIn);
    } else {
      autoClose(openIn);
    }
  }

  for (final w in days.values) {
    final firstIn = w.punches.where((p) => p.isIn).firstOrNull;
    if (opens != null && firstIn != null && !w.weeklyOff) {
      final local = firstIn.at.toLocal();
      final minute = local.hour * 60 + local.minute;
      final by = minute - (opens + rules.graceMin);
      if (by > 0) {
        w.late = true;
        w.lateByMin = minute - opens;
      }
    }
    // Left early: the day's last punch out before closing time, less the
    // grace minutes. Not on a weekly off, a day left open, or today before
    // closing (the person may still come back from a break).
    final out = w.lastOut;
    if (closes != null && out != null && !w.weeklyOff && !w.open) {
      final closeAt = w.date.add(Duration(minutes: closes));
      final dayOver = _day(now) != w.date || !now.isBefore(closeAt);
      final by = closeAt.difference(out.toLocal()).inMinutes;
      if (dayOver && by > rules.graceMin) {
        w.early = true;
        w.earlyByMin = by;
      }
    }
    if (rules.halfDayHours > 0 &&
        !w.open &&
        w.present &&
        w.minutes < rules.halfDayHours * 60) {
      w.halfDay = true;
    }
  }
  return days.values.toList()..sort((a, b) => a.date.compareTo(b.date));
}

/// One person's month, added up.
class MonthSummary {
  const MonthSummary({
    required this.days,
    required this.present,
    required this.halfDays,
    required this.minutes,
    required this.lateMarks,
    required this.overtimeMin,
    required this.openDays,
    required this.absent,
    required this.weeklyOffs,
    this.start,
    this.end,
    this.daysBefore = 0,
    this.workingBefore = 0,
    this.daysAfter = 0,
    this.workingAfter = 0,
    this.noPay = false,
    this.leaveDays = 0,
    this.leave = const {},
    this.marks = const {},
    this.earlyMarks = 0,
    this.openWorking = 0,
  });

  /// Days left open (no punch out) on working days: not paid until the
  /// punch out is added, so a monthly salary misses them like an absent
  /// day (owner, 22 Dec 2026).
  final int openWorking;

  /// Days they left before closing time (see [WorkDay.early]).
  final int earlyMarks;

  /// Each day of the month (midnight) and what the calendar shows for it.
  final Map<DateTime, DayMark> marks;

  final List<WorkDay> days;

  /// Working days already past, with no punch, that the owner marked as
  /// leave: not absent, so not taken off a monthly salary.
  final int leaveDays;

  /// Every day of the month marked as leave (past and to come), for the
  /// calendar.
  final Set<DateTime> leave;

  /// The first day this person counts from: the day they joined, or the first
  /// punch that counts if that is earlier. Null when not known.
  final DateTime? start;

  /// The last day they count to: the day they left, or their last punch if
  /// later. Null while they are still here.
  final DateTime? end;

  /// Days of this month before [start] / after [end]: not absent, not
  /// worked, not paid. [workingBefore] and [workingAfter] leave out the
  /// weekly days off among them.
  final int daysBefore;
  final int workingBefore;
  final int daysAfter;
  final int workingAfter;

  /// The whole month falls outside the time they were here: no amount, no
  /// "Mark paid" (fix prompt 113, A1).
  final bool noPay;

  /// Days they came in and that are closed (a half day counts here too,
  /// see [halfDays]; a day left open does not, see [openWorking]).
  final int present;
  final int halfDays;
  final int minutes;
  final int lateMarks;
  final int overtimeMin;

  /// Days left open by a forgotten punch-out: the owner settles these.
  final int openDays;

  /// Working days already past with no punch at all.
  final int absent;

  /// The month's weekly days off (all of them, past and to come).
  final int weeklyOffs;

  /// Days worked as a number: a half day is half.
  double get daysWorked => present - halfDays / 2;
}

MonthSummary monthSummary(
  Iterable<Punch> punches,
  AttendanceRules rules, {
  required int year,
  required int month,
  required DateTime now,
  DateTime? since,
  DateTime? until,
  Set<DateTime> leave = const {},
}) {
  final first = DateTime(year, month);
  final next = DateTime(year, month + 1);
  final all = workDays(punches, rules, now: now);
  // The time a person was here: from the day they joined (or the first punch
  // that counts, if that is earlier: the owner can approve a punch for the
  // day before) to the day they left (or the last punch, if later). Days
  // outside it are no time at all: not absent, not worked, not paid (fix
  // prompts 108 A7 and 113 A1).
  DateTime? start = since == null ? null : _day(since);
  DateTime? end = until == null ? null : _day(until);
  if (all.isNotEmpty) {
    final firstPunch = all
        .firstWhere((w) => w.punches.isNotEmpty, orElse: () => all.first)
        .date;
    final lastPunch = all
        .lastWhere((w) => w.punches.isNotEmpty, orElse: () => all.last)
        .date;
    if (start != null && firstPunch.isBefore(start)) start = firstPunch;
    if (end != null && lastPunch.isAfter(end)) end = lastPunch;
  }
  final inMonth = all
      .where((w) => !w.date.isBefore(first) && w.date.isBefore(next))
      .toList();
  final byDate = {for (final w in inMonth) w.date: w};
  final today = _day(now);
  var absent = 0;
  var leaveDays = 0;
  final leaveInMonth = <DateTime>{};
  final marks = <DateTime, DayMark>{};
  var weeklyOffs = 0;
  var daysBefore = 0, workingBefore = 0, daysAfter = 0, workingAfter = 0;
  for (
    var d = first;
    d.isBefore(next);
    d = DateTime(d.year, d.month, d.day + 1)
  ) {
    final off = rules.weeklyOff.contains(d.weekday);
    if (off) weeklyOffs++;
    final before = start != null && d.isBefore(start);
    final after = end != null && d.isAfter(end);
    if (before) {
      daysBefore++;
      if (!off) workingBefore++;
    }
    if (after) {
      daysAfter++;
      if (!off) workingAfter++;
    }
    final worked = byDate[d]?.present ?? false;
    final onLeave = leave.contains(d) && !worked;
    if (onLeave) leaveInMonth.add(d);
    marks[d] = worked
        ? (byDate[d]!.halfDay ? DayMark.halfDay : DayMark.present)
        : before || after
        ? DayMark.outside
        : onLeave
        ? DayMark.leave
        : off
        ? DayMark.off
        : d.isBefore(today)
        ? DayMark.absent
        : DayMark.upcoming;
    if (!off &&
        !before &&
        !after &&
        d.isBefore(today) &&
        !(byDate[d]?.present ?? false)) {
      // A day marked as leave is not absent (owner's choice, 16 Dec 2026:
      // leave does not cut a monthly salary, an absent day does).
      if (onLeave) {
        leaveDays++;
      } else {
        absent++;
      }
    }
  }
  final monthDays = next.difference(first).inDays;
  // The whole month lies outside the time they were here.
  final noPay =
      (start != null && !start.isBefore(next)) ||
      (end != null && end.isBefore(first)) ||
      daysBefore + daysAfter >= monthDays;
  return MonthSummary(
    days: inMonth,
    present: inMonth.where((w) => w.counts).length,
    halfDays: inMonth.where((w) => w.halfDay).length,
    minutes: inMonth.fold(0, (t, w) => t + w.minutes),
    lateMarks: inMonth.where((w) => w.late).length,
    earlyMarks: inMonth.where((w) => w.early).length,
    overtimeMin: inMonth.fold(0, (t, w) => t + w.overtimeMin),
    openDays: inMonth.where((w) => w.open).length,
    openWorking: inMonth.where((w) => w.open && !w.weeklyOff).length,
    absent: absent,
    weeklyOffs: weeklyOffs,
    start: start,
    end: end,
    daysBefore: daysBefore,
    workingBefore: workingBefore,
    daysAfter: daysAfter,
    workingAfter: workingAfter,
    noPay: noPay,
    leaveDays: leaveDays,
    leave: leaveInMonth,
    marks: marks,
  );
}

/// What a day of the month shows on the calendar.
enum DayMark {
  /// They punched in: a tick.
  present,

  /// They worked half a day: a tick, marked half.
  halfDay,

  /// A past working day with no punch and not marked as leave: a cross. This
  /// is the day taken off a monthly salary.
  absent,

  /// Marked as leave by the owner: left empty, not taken off a salary.
  leave,

  /// The shop's weekly day off, with no punch.
  off,

  /// Today with no punch yet, or a day still to come.
  upcoming,

  /// Before they joined or after they left.
  outside,
}

/// Who is in right now: their last valid punch today is an "in".
bool isInNow(Iterable<Punch> punches, DateTime now) {
  final today = _day(now);
  final todays = punches.where((p) => !p.voided && _day(p.at) == today).toList()
    ..sort((a, b) => a.at.compareTo(b.at));
  return todays.isNotEmpty && todays.last.isIn;
}

/// The app's own punch out at closing time today, when it has made one:
/// [WorkDay.autoOut] of today, the way the owner's Attendance list and the
/// pay read it (owner, 22 Dec 2026). Null before closing, and once they
/// punched out themselves.
DateTime? autoOutToday(
  Iterable<Punch> punches,
  AttendanceRules rules,
  DateTime now,
) {
  final today = _day(now);
  final todays = punches.where((p) => !p.voided && _day(p.at) == today);
  if (todays.isEmpty) return null;
  return workDays(
    todays,
    rules,
    now: now,
  ).where((d) => d.date == today).firstOrNull?.autoOut;
}

/// Who is in right now, by the shop's day: [isInNow], until closing time
/// punches them out ([autoOutToday]). Home, My day and the owner's "who is
/// in" read this, so they say what Attendance and the pay say.
bool inNowAt(Iterable<Punch> punches, AttendanceRules rules, DateTime now) =>
    isInNow(punches, now) && autoOutToday(punches, rules, now) == null;

/// Time worked so far today: each "in" to the "out" after it, and the open
/// stretch up to [now] while still in. The stopwatch on Home counts from this.
/// [until] is the app's punch out at closing ([autoOutToday]): the open
/// stretch stops there.
///
/// An "out" with no "in" before it is skipped, and so is a second "in" in a
/// row: only the first "in" of a stretch starts it.
Duration workedToday(
  Iterable<Punch> punches,
  DateTime now, {
  DateTime? until,
}) {
  final today = _day(now);
  final todays = punches.where((p) => !p.voided && _day(p.at) == today).toList()
    ..sort((a, b) => a.at.compareTo(b.at));
  var total = Duration.zero;
  DateTime? start;
  for (final p in todays) {
    if (p.isIn) {
      start ??= p.at;
    } else if (start != null) {
      total += p.at.difference(start);
      start = null;
    }
  }
  final end = until != null && until.isBefore(now) ? until : now;
  if (start != null && end.isAfter(start)) total += end.difference(start);
  return total;
}
