import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';

var _n = 0;
List<Punch> worked(
  int year,
  int month,
  Iterable<int> days, {
  int inH = 10,
  int inM = 0,
  int outH = 19,
}) => [
  for (final d in days) ...[
    Punch(
      id: 'p${_n++}',
      uid: 'u',
      kind: PunchKind.pin,
      at: DateTime(year, month, d, inH, inM),
    ),
    Punch(
      id: 'p${_n++}',
      uid: 'u',
      kind: PunchKind.pout,
      at: DateTime(year, month, d, outH),
    ),
  ],
];

void main() {
  // November 2026: 30 days, Sundays 1, 8, 15, 22, 29.
  const sundays = [1, 8, 15, 22, 29];
  final allWorking = [
    for (var d = 1; d <= 30; d++)
      if (!sundays.contains(d)) d,
  ];
  final after = DateTime(2026, 12, 5);

  SalaryMonth calc(
    List<Punch> punches,
    AttendanceRules rules,
    PayRate rate, {
    List<SalaryAdvance> advances = const [],
    List<SalaryLine> lines = const [],
  }) => calculateSalary(
    uid: 'u',
    year: 2026,
    month: 11,
    rate: rate,
    rules: rules,
    summary: monthSummary(punches, rules, year: 2026, month: 11, now: after),
    advances: advances,
    lines: lines,
  );

  const monthly = PayRate(uid: 'u', basis: PayBasis.monthly, rate: 15000);

  group('monthly', () {
    test('a full month is the full salary, whichever way it is split', () {
      for (final p in PayDays.values) {
        final r = AttendanceRules(weeklyOff: const [7], payDays: p);
        final s = calc(worked(2026, 11, allWorking), r, monthly);
        expect(s.net, 15000, reason: p.name);
      }
    });

    test('by 26: two days off cost two 26ths', () {
      const r = AttendanceRules(weeklyOff: [7], payDays: PayDays.d26);
      final s = calc(
        worked(2026, 11, allWorking.where((d) => d != 2 && d != 3)),
        r,
        monthly,
      );
      // A day is 15000 / 26; two missed.
      expect(s.paidDays, 24);
      expect(s.gross, 13846.15);
    });

    test('by 30: weekly offs are paid; two days off cost two 30ths', () {
      const r = AttendanceRules(weeklyOff: [7], payDays: PayDays.d30);
      final s = calc(
        worked(2026, 11, allWorking.where((d) => d != 2 && d != 3)),
        r,
        monthly,
      );
      expect(s.paidDays, 28);
      expect(s.gross, 14000);
    });

    test('a weekly off worked earns one more day', () {
      const r = AttendanceRules(weeklyOff: [7], payDays: PayDays.d30);
      final s = calc(worked(2026, 11, [...allWorking, 1]), r, monthly);
      expect(s.net, 15500); // + 15000 / 30
    });

    test('a half day counts half', () {
      const r = AttendanceRules(payDays: PayDays.month, halfDayHours: 5);
      final s = calc(
        [
          ...worked(2026, 11, [2]),
          ...worked(2026, 11, [3], outH: 13),
        ],
        r,
        monthly,
      );
      expect(s.daysWorked, 1.5);
      expect(s.gross, 750); // 15000 / 30 * 1.5
    });

    test('an open day (no punch out) is not paid until its punch out', () {
      const r = AttendanceRules(payDays: PayDays.month);
      final s = calc(
        [
          Punch(
            id: 'x',
            uid: 'u',
            kind: PunchKind.pin,
            at: DateTime(2026, 11, 2, 10),
          ),
        ],
        r,
        monthly,
      );
      expect(s.openDays, 1);
      // Owner, 22 Dec 2026: wait for the punch out before it counts.
      expect(s.daysWorked, 0);
    });
  });

  group('daily and hourly', () {
    test('daily: the rate times the days', () {
      final s = calc(
        worked(2026, 11, [2, 3, 4]),
        const AttendanceRules(),
        const PayRate(uid: 'u', basis: PayBasis.daily, rate: 600),
      );
      expect(s.net, 1800);
    });

    test('hourly: the rate times the hours (open days not counted)', () {
      final s = calc(
        [
          ...worked(2026, 11, [2, 3]), // 9 h each
          Punch(
            id: 'o',
            uid: 'u',
            kind: PunchKind.pin,
            at: DateTime(2026, 11, 4, 10),
          ),
        ],
        const AttendanceRules(),
        const PayRate(uid: 'u', basis: PayBasis.hourly, rate: 80),
      );
      expect(s.hours, 18);
      expect(s.net, 1440);
    });
  });

  group('late marks, overtime, advances, lines', () {
    final threeLate = worked(2026, 11, [2, 3, 4], inH: 10, inM: 20);

    test('a fixed amount per late mark', () {
      const r = AttendanceRules(
        opensAt: '10:00',
        lateRule: LateRule.amount,
        lateAmount: 50,
        payDays: PayDays.month,
      );
      final s = calc(threeLate, r, monthly);
      expect(s.lateMarks, 3);
      expect(s.lateDeduction, 150);
    });

    // The owner, 2026-12-14: hourly staff pay the fixed fine per late mark
    // too (on top of the late minutes they are not paid for). Under "half a
    // day per N late marks" they lose nothing more: they have no day rate.
    test('hourly staff pay the fixed fine; not the half-day rule', () {
      const hourly = PayRate(uid: 'u', basis: PayBasis.hourly, rate: 80);
      const fixed = AttendanceRules(
        opensAt: '10:00',
        lateRule: LateRule.amount,
        lateAmount: 50,
        payDays: PayDays.month,
      );
      expect(calc(threeLate, fixed, hourly).lateDeduction, 150);
      const halfDay = AttendanceRules(
        opensAt: '10:00',
        lateRule: LateRule.halfDayAfter,
        lateCount: 3,
        payDays: PayDays.month,
      );
      expect(calc(threeLate, halfDay, hourly).lateDeduction, 0);
    });

    test('every N late marks is half a day', () {
      const r = AttendanceRules(
        opensAt: '10:00',
        lateRule: LateRule.halfDayAfter,
        lateCount: 3,
        payDays: PayDays.month,
      );
      final s = calc(threeLate, r, monthly);
      expect(s.lateDeduction, 250); // half of 15000 / 30
    });

    // R-133: a day with no punch out is not paid yet, so its late mark
    // costs nothing either, until the punch out is added.
    group('a late day with no punch out (R-133)', () {
      final open = Punch(
        id: 'late-open',
        uid: 'u',
        kind: PunchKind.pin,
        at: DateTime(2026, 11, 5, 10, 20),
      );
      final closed = Punch(
        id: 'late-out',
        uid: 'u',
        kind: PunchKind.pout,
        at: DateTime(2026, 11, 5, 19),
      );

      test('a fixed amount: no cut while open; the punch out brings it '
          'back', () {
        const r = AttendanceRules(
          opensAt: '10:00',
          lateRule: LateRule.amount,
          lateAmount: 50,
          payDays: PayDays.month,
        );
        final whileOpen = calc([...threeLate, open], r, monthly);
        expect(whileOpen.lateMarks, 3);
        expect(whileOpen.lateDeduction, 150);
        final shut = calc([...threeLate, open, closed], r, monthly);
        expect(shut.lateMarks, 4);
        expect(shut.lateDeduction, 200);
      });

      test('half a day per N marks: the open day is not counted', () {
        const r = AttendanceRules(
          opensAt: '10:00',
          lateRule: LateRule.halfDayAfter,
          lateCount: 3,
          payDays: PayDays.month,
        );
        final early = worked(2026, 11, [2, 3], inH: 10, inM: 20);
        expect(calc([...early, open], r, monthly).lateDeduction, 0);
        expect(calc([...early, open, closed], r, monthly).lateDeduction, 250);
      });
    });

    test('late marks only marked: nothing taken', () {
      const r = AttendanceRules(opensAt: '10:00');
      expect(calc(threeLate, r, monthly).lateDeduction, 0);
    });

    test('overtime after closing at the hourly rate', () {
      const r = AttendanceRules(
        closesAt: '18:00',
        overtimePerHour: 60,
        payDays: PayDays.month,
      );
      final s = calc(worked(2026, 11, [2], outH: 20), r, monthly);
      expect(s.overtimeHours, 2);
      expect(s.overtimePay, 120);
    });

    test('a person\'s own overtime rate beats the shop\'s', () {
      const r = AttendanceRules(
        closesAt: '18:00',
        overtimePerHour: 60,
        payDays: PayDays.month,
      );
      final s = calc(
        worked(2026, 11, [2], outH: 20),
        r,
        const PayRate(
          uid: 'u',
          basis: PayBasis.monthly,
          rate: 15000,
          overtimePerHour: 100,
        ),
      );
      expect(s.overtimeHours, 2);
      expect(s.overtimePay, 200);
    });

    test('an own overtime rate of 0 means no overtime pay', () {
      const r = AttendanceRules(
        closesAt: '18:00',
        overtimePerHour: 60,
        payDays: PayDays.month,
      );
      final s = calc(
        worked(2026, 11, [2], outH: 20),
        r,
        const PayRate(
          uid: 'u',
          basis: PayBasis.monthly,
          rate: 15000,
          overtimePerHour: 0,
        ),
      );
      expect(s.overtimePay, 0);
    });

    test('overtime counts for a part-timer paid by the hour', () {
      const r = AttendanceRules(
        closesAt: '18:00',
        overtimePerHour: 60,
        payDays: PayDays.month,
      );
      final s = calc(
        worked(2026, 11, [2], outH: 20),
        r,
        const PayRate(uid: 'u', basis: PayBasis.hourly, rate: 80),
      );
      expect(s.overtimePay, 120);
    });

    test('no rate anywhere: the time is counted, nothing is paid for it', () {
      const r = AttendanceRules(closesAt: '18:00', payDays: PayDays.month);
      final s = calc(worked(2026, 11, [2], outH: 20), r, monthly);
      expect(s.overtimeHours, 2);
      expect(s.overtimePay, 0);
    });

    test('advances in the month come off; other months do not', () {
      const r = AttendanceRules(weeklyOff: [7], payDays: PayDays.d30);
      final s = calc(
        worked(2026, 11, allWorking),
        r,
        monthly,
        advances: [
          SalaryAdvance(
            id: 'a',
            uid: 'u',
            amount: 2000,
            at: DateTime(2026, 11, 10),
          ),
          SalaryAdvance(
            id: 'b',
            uid: 'u',
            amount: 999,
            at: DateTime(2026, 10, 30),
          ),
          SalaryAdvance(
            id: 'c',
            uid: 'x',
            amount: 500,
            at: DateTime(2026, 11, 10),
          ),
        ],
        lines: const [
          SalaryLine('Diwali bonus', 1000),
          SalaryLine('Broken glass', -300),
        ],
      );
      expect(s.advances, 2000);
      expect(s.net, 15000 - 2000 + 1000 - 300);
    });

    test('advances bigger than the pay: below zero, said as it is', () {
      final s = calc(
        worked(2026, 11, [2]),
        const AttendanceRules(),
        const PayRate(uid: 'u', basis: PayBasis.daily, rate: 600),
        advances: [
          SalaryAdvance(
            id: 'a',
            uid: 'u',
            amount: 1000,
            at: DateTime(2026, 11, 3),
          ),
        ],
      );
      expect(s.net, -400);
    });
  });

  test('a saved month keeps the rate and rules it used', () {
    const r = AttendanceRules(opensAt: '10:00', payDays: PayDays.d26);
    final s = calc(worked(2026, 11, [2]), r, monthly);
    final back = SalaryMonth.fromMap(s.toMap());
    expect(back.rate, 15000);
    expect(AttendanceRules.fromMap(back.rules).payDays, PayDays.d26);
    expect(back.id, 'u_202611');
    expect(back.net, s.net);
  });
}
