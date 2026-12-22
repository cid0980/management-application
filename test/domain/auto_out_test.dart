// A punch in with no punch out (owner, 22 Dec 2026): it is not paid until
// the punch out is added, and at closing time the app punches out by
// itself, when the punch in was part of the shop's day.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';

var _n = 0;
Punch pin(DateTime at) =>
    Punch(id: 'p${_n++}', uid: 'u', kind: PunchKind.pin, at: at);
Punch pout(DateTime at) =>
    Punch(id: 'p${_n++}', uid: 'u', kind: PunchKind.pout, at: at);

void main() {
  // 2 Nov 2026 is a Monday.
  final after = DateTime(2026, 12, 5);
  const shop = AttendanceRules(
    opensAt: '10:00',
    closesAt: '18:00',
    lateRule: LateRule.perMinute,
  );
  const daily = PayRate(uid: 'u', basis: PayBasis.daily, rate: 200);

  WorkDay one(List<Punch> p, {AttendanceRules rules = shop, DateTime? now}) =>
      workDays(p, rules, now: now ?? after).single;

  SalaryMonth pay(List<Punch> p, {AttendanceRules rules = shop}) =>
      calculateSalary(
        uid: 'u',
        year: 2026,
        month: 11,
        rate: daily,
        rules: rules,
        summary: monthSummary(p, rules, year: 2026, month: 11, now: after),
      );

  group('the app punches out at closing', () {
    test('in at 10:10, no punch out: out at 6:00 PM, paid, late cut', () {
      final w = one([pin(DateTime(2026, 11, 2, 10, 10))]);
      expect(w.autoOut, DateTime(2026, 11, 2, 18));
      expect(w.open, isFalse);
      expect(w.minutes, 470);
      expect(w.early, isFalse, reason: 'closing is not leaving early');
      final s = pay([pin(DateTime(2026, 11, 2, 10, 10))]);
      expect(s.daysWorked, 1);
      expect(s.lateDeduction, 4.17);
      expect(s.minuteCuts.single.earlyMin, 0);
      expect(s.net, 195.83);
    });

    test('in early: counted from opening, not from the punch', () {
      final w = one([pin(DateTime(2026, 11, 2, 9))]);
      expect(w.autoOut, isNotNull);
      expect(w.minutes, 480);
    });

    test('back from a break and never punched out: closed at closing', () {
      final w = one([
        pin(DateTime(2026, 11, 2, 10)),
        pout(DateTime(2026, 11, 2, 13)),
        pin(DateTime(2026, 11, 2, 14)),
      ]);
      expect(w.minutes, 180 + 240);
      expect(w.autoOut, DateTime(2026, 11, 2, 18));
    });

    test('a punch out added by hand takes its place', () {
      final w = one([
        pin(DateTime(2026, 11, 2, 10)),
        pout(DateTime(2026, 11, 2, 17)),
      ]);
      expect(w.autoOut, isNull);
      expect(w.early, isTrue);
      expect(w.earlyByMin, 60);
    });

    test('today: still in until closing, then punched out', () {
      final p = [pin(DateTime(2026, 11, 2, 10))];
      final before = one(p, now: DateTime(2026, 11, 2, 15));
      expect(before.autoOut, isNull);
      expect(before.open, isFalse);
      final later = one(p, now: DateTime(2026, 11, 2, 18, 30));
      expect(later.autoOut, DateTime(2026, 11, 2, 18));
      expect(later.minutes, 480);
    });

    test('working late after closing and then punching out: paid to then', () {
      const ot = AttendanceRules(
        opensAt: '10:00',
        closesAt: '18:00',
        overtimePerHour: 50,
      );
      final w = one([
        pin(DateTime(2026, 11, 2, 10)),
        pout(DateTime(2026, 11, 2, 20)),
      ], rules: ot);
      expect(w.autoOut, isNull);
      expect(w.overtimeMin, 120);
    });
  });

  group('left open, not paid until the punch out is added', () {
    test('a punch in at 1:07 AM (the 8 Dec case) is not closed or paid', () {
      final p = [pin(DateTime(2026, 11, 2, 1, 7))];
      final w = one(p);
      expect(w.autoOut, isNull);
      expect(w.open, isTrue);
      final s = pay(p);
      expect(s.daysWorked, 0);
      expect(s.net, 0);
    });

    test('a punch in on a weekly off is not closed, and pays no extra day', () {
      final r = shop.copyWith(weeklyOff: [1]);
      final p = [pin(DateTime(2026, 11, 2, 10))];
      expect(one(p, rules: r).open, isTrue);
      const monthly = PayRate(uid: 'u', basis: PayBasis.monthly, rate: 15000);
      final withOff = calculateSalary(
        uid: 'u',
        year: 2026,
        month: 11,
        rate: monthly,
        rules: r,
        summary: monthSummary(p, r, year: 2026, month: 11, now: after),
      );
      final without = calculateSalary(
        uid: 'u',
        year: 2026,
        month: 11,
        rate: monthly,
        rules: r,
        summary: monthSummary(
          const [],
          r,
          year: 2026,
          month: 11,
          now: after,
        ),
      );
      expect(withOff.gross, without.gross);
    });

    test('with no closing time set, nothing is closed', () {
      const noHours = AttendanceRules(opensAt: '10:00');
      final w = one([pin(DateTime(2026, 11, 2, 10))], rules: noHours);
      expect(w.autoOut, isNull);
      expect(w.open, isTrue);
    });

    test('a punch in after closing is not closed', () {
      final w = one([pin(DateTime(2026, 11, 2, 19))]);
      expect(w.autoOut, isNull);
      expect(w.open, isTrue);
    });

    test('a monthly salary misses a working day left open', () {
      const monthly = PayRate(uid: 'u', basis: PayBasis.monthly, rate: 15000);
      const r = AttendanceRules(opensAt: '10:00', payDays: PayDays.d30);
      final worked = [
        pin(DateTime(2026, 11, 3, 10)),
        pout(DateTime(2026, 11, 3, 18)),
      ];
      SalaryMonth of(List<Punch> p) => calculateSalary(
        uid: 'u',
        year: 2026,
        month: 11,
        rate: monthly,
        rules: r,
        // Here only on the 2nd and the 3rd.
        summary: monthSummary(
          p,
          r,
          year: 2026,
          month: 11,
          now: after,
          since: DateTime(2026, 11, 2),
          until: DateTime(2026, 11, 3),
        ),
      );
      final open = of([pin(DateTime(2026, 11, 2, 10)), ...worked]);
      final absent = of(worked);
      // Left open on the 2nd: paid the same as not coming in.
      expect(open.gross, absent.gross);
      expect(open.gross, 500);
      expect(open.daysWorked, 1);
    });
  });
}
