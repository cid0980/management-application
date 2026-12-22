import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';

var _n = 0;
Punch _p(PunchKind k, DateTime at, {bool voided = false}) =>
    Punch(id: 'p${_n++}', uid: 'u', kind: k, at: at, voided: voided);
Punch pin(DateTime at, {bool voided = false}) =>
    _p(PunchKind.pin, at, voided: voided);
Punch pout(DateTime at) => _p(PunchKind.pout, at);

void main() {
  // Mon 1 Dec 2026 … ; "now" well after the days tested.
  final now = DateTime(2026, 12, 20, 12);
  const rules = AttendanceRules(opensAt: '10:00', graceMin: 10);

  group('hours', () {
    test('in and out: the time between', () {
      final d = workDays(
        [pin(DateTime(2026, 12, 1, 10)), pout(DateTime(2026, 12, 1, 19, 30))],
        const AttendanceRules(),
        now: now,
      ).single;
      expect(d.minutes, 570);
      expect(d.open, isFalse);
    });

    test('a lunch break: two pairs added up', () {
      final d = workDays(
        [
          pin(DateTime(2026, 12, 1, 10)),
          pout(DateTime(2026, 12, 1, 13)),
          pin(DateTime(2026, 12, 1, 14)),
          pout(DateTime(2026, 12, 1, 19)),
        ],
        const AttendanceRules(),
        now: now,
      ).single;
      expect(d.minutes, 480);
    });

    test('a double tap on "in": the first one counts', () {
      final d = workDays(
        [
          pin(DateTime(2026, 12, 1, 10)),
          pin(DateTime(2026, 12, 1, 10, 2)),
          pout(DateTime(2026, 12, 1, 18)),
        ],
        const AttendanceRules(),
        now: now,
      ).single;
      expect(d.minutes, 480);
    });

    test('a shift past midnight belongs to the day it started', () {
      final days = workDays(
        [pin(DateTime(2026, 12, 5, 20)), pout(DateTime(2026, 12, 6, 2))],
        const AttendanceRules(),
        now: now,
      );
      expect(days.first.date, DateTime(2026, 12, 5));
      expect(days.first.minutes, 360);
      expect(days.any((w) => w.flagged), isFalse);
    });

    test('a voided punch is ignored', () {
      final d = workDays(
        [
          pin(DateTime(2026, 12, 1, 8), voided: true),
          pin(DateTime(2026, 12, 1, 10)),
          pout(DateTime(2026, 12, 1, 18)),
        ],
        const AttendanceRules(),
        now: now,
      ).single;
      expect(d.minutes, 480);
    });
  });

  group('forgotten punches', () {
    test('no "out": the day stays open, no hours counted, flagged', () {
      final days = workDays(
        [
          pin(DateTime(2026, 12, 1, 10)),
          pin(DateTime(2026, 12, 2, 10)),
          pout(DateTime(2026, 12, 2, 18)),
        ],
        const AttendanceRules(),
        now: now,
      );
      expect(days[0].open, isTrue);
      expect(days[0].minutes, 0);
      expect(days[0].flagged, isTrue);
      // The next day is not paid the night in between.
      expect(days[1].minutes, 480);
    });

    test('an "out" long after the "in" is not a 30-hour shift', () {
      final days = workDays(
        [pin(DateTime(2026, 12, 1, 10)), pout(DateTime(2026, 12, 2, 18))],
        const AttendanceRules(),
        now: now,
      );
      expect(days[0].open, isTrue);
      expect(days[1].strayOut, isTrue);
      expect(days.fold<int>(0, (t, w) => t + w.minutes), 0);
    });

    test('an "out" with no "in" is a stray, never counted', () {
      final d = workDays(
        [pout(DateTime(2026, 12, 1, 18))],
        const AttendanceRules(),
        now: now,
      ).single;
      expect(d.strayOut, isTrue);
      expect(d.minutes, 0);
    });

    test('in today and not out yet: still in, not forgotten', () {
      final today = DateTime(2026, 12, 20, 9);
      final d = workDays(
        [pin(today)],
        const AttendanceRules(),
        now: DateTime(2026, 12, 20, 15),
      ).single;
      expect(d.open, isFalse);
      expect(isInNow([pin(today)], DateTime(2026, 12, 20, 15)), isTrue);
    });

    test('an open day at the end of the month is counted in that month', () {
      final s = monthSummary(
        [pin(DateTime(2026, 11, 30, 10))],
        const AttendanceRules(),
        year: 2026,
        month: 11,
        now: now,
      );
      expect(s.openDays, 1);
      expect(s.minutes, 0);
    });
  });

  group('late marks', () {
    test('after opening + grace is late; inside the grace is not', () {
      final days = workDays(
        [
          pin(DateTime(2026, 12, 1, 10, 10)),
          pout(DateTime(2026, 12, 1, 18)),
          pin(DateTime(2026, 12, 2, 10, 11)),
          pout(DateTime(2026, 12, 2, 18)),
        ],
        rules,
        now: now,
      );
      expect(days[0].late, isFalse);
      expect(days[1].late, isTrue);
      expect(days[1].lateByMin, 11);
    });

    test('only the first "in" of the day decides', () {
      final d = workDays(
        [
          pin(DateTime(2026, 12, 1, 9, 55)),
          pout(DateTime(2026, 12, 1, 13)),
          pin(DateTime(2026, 12, 1, 14, 30)),
          pout(DateTime(2026, 12, 1, 18)),
        ],
        rules,
        now: now,
      ).single;
      expect(d.late, isFalse);
    });

    test('no opening time set: nobody is ever late', () {
      final d = workDays(
        [pin(DateTime(2026, 12, 1, 13))],
        const AttendanceRules(),
        now: now,
      ).single;
      expect(d.late, isFalse);
    });

    test('a weekly off worked is never late, and is a present day', () {
      // 6 Dec 2026 is a Sunday (7).
      final r = rules.copyWith(weeklyOff: [7]);
      final d = workDays(
        [pin(DateTime(2026, 12, 6, 12)), pout(DateTime(2026, 12, 6, 16))],
        r,
        now: now,
      ).single;
      expect(d.weeklyOff, isTrue);
      expect(d.late, isFalse);
      expect(d.present, isTrue);
    });
  });

  group('half days and overtime', () {
    test('shorter than the half-day hours is half a day', () {
      final r = const AttendanceRules(halfDayHours: 5);
      final d = workDays(
        [pin(DateTime(2026, 12, 1, 10)), pout(DateTime(2026, 12, 1, 14))],
        r,
        now: now,
      ).single;
      expect(d.halfDay, isTrue);
    });

    test('an open day is not called a half day', () {
      final r = const AttendanceRules(halfDayHours: 5);
      final d = workDays([pin(DateTime(2026, 12, 1, 10))], r, now: now).single;
      expect(d.halfDay, isFalse);
      expect(d.open, isTrue);
    });

    test(
      'overtime is the time after closing, counted with or without a shop rate',
      () {
        const r = AttendanceRules(closesAt: '20:00', overtimePerHour: 50);
        final d = workDays(
          [pin(DateTime(2026, 12, 1, 10)), pout(DateTime(2026, 12, 1, 21, 30))],
          r,
          now: now,
        ).single;
        expect(d.overtimeMin, 90);
        final none = workDays(
          [pin(DateTime(2026, 12, 1, 10)), pout(DateTime(2026, 12, 1, 21, 30))],
          const AttendanceRules(closesAt: '20:00'),
          now: now,
        ).single;
        // Counted anyway: a person may have their own rate. The pay is 0 when
        // neither the shop nor the person has one (see the salary tests).
        expect(none.overtimeMin, 90);
      },
    );
  });

  group('the month', () {
    test('present, absent, weekly offs, late marks', () {
      // December 2026: Sundays are 6, 13, 20, 27.
      final r = rules.copyWith(weeklyOff: [7]);
      final s = monthSummary(
        [
          for (final day in [1, 2, 3]) ...[
            pin(DateTime(2026, 12, day, day == 3 ? 11 : 10)),
            pout(DateTime(2026, 12, day, 19)),
          ],
        ],
        r,
        year: 2026,
        month: 12,
        now: DateTime(2026, 12, 8, 12),
      );
      expect(s.present, 3);
      expect(s.lateMarks, 1);
      expect(s.weeklyOffs, 4);
      // 4, 5 and 7 Dec are past working days with no punch (6 is Sunday).
      expect(s.absent, 3);
      expect(s.daysWorked, 3);
    });
  });

  group('rules and location', () {
    test('everything is off by default, and round-trips', () {
      final r = AttendanceRules.fromMap(const {});
      expect(r.checksLocation, isFalse);
      expect(r.opensMinute, isNull);
      // Cut by the minute is the default (owner, 22 Dec 2026).
      expect(r.lateRule, LateRule.perMinute);
      final full = const AttendanceRules(
        locationCheck: true,
        shopLat: 11.0,
        shopLng: 77.0,
        opensAt: '09:30',
        weeklyOff: [7],
        lateRule: LateRule.halfDayAfter,
        payDays: PayDays.d26,
      );
      final back = AttendanceRules.fromMap(full.toMap());
      expect(back.checksLocation, isTrue);
      expect(back.opensMinute, 570);
      expect(back.weeklyOff, [7]);
      expect(back.lateRule, LateRule.halfDayAfter);
      expect(back.payDays, PayDays.d26);
    });

    test('a bad time is "not set", not midnight', () {
      expect(AttendanceRules.minutesOf('25:00'), isNull);
      expect(AttendanceRules.minutesOf(''), isNull);
      expect(AttendanceRules.minutesOf('9:05'), 545);
    });

    test('distance: 100 m apart is about 100 m', () {
      // 0.0009° of latitude is ~100 m.
      final d = distanceMeters(11.0, 77.0, 11.0009, 77.0);
      expect(d, closeTo(100, 2));
    });

    test('a punch round-trips without its time (the server stamps it)', () {
      final p = Punch(
        id: 'a',
        uid: 'u',
        kind: PunchKind.pout,
        at: DateTime(2026, 12, 1, 10),
        lat: 11,
        lng: 77,
      );
      final m = p.toMap();
      expect(m.containsKey('at'), isFalse);
      expect(m['kind'], 'out');
      expect(
        Punch.fromMap('a', {...m, 'at': '2026-12-01T10:00:00'}).kind,
        PunchKind.pout,
      );
    });
  });
}
