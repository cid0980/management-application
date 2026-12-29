// "Cut by the minute" (owner, 22 Dec 2026): each minute late, and each
// minute left early, comes off the day's pay, split over the working
// minutes. The owner's own example: 10 to 6 at ₹200 a day is 480 minutes,
// so 10 minutes late takes about ₹4, an hour ₹25, 30 minutes early ₹12.50.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';

var _n = 0;

/// One day in November 2026 from [inH]:[inM] to [outH]:[outM].
List<Punch> day(int d, int inH, int inM, int outH, int outM) => [
  Punch(
    id: 'p${_n++}',
    uid: 'u',
    kind: PunchKind.pin,
    at: DateTime(2026, 11, d, inH, inM),
  ),
  Punch(
    id: 'p${_n++}',
    uid: 'u',
    kind: PunchKind.pout,
    at: DateTime(2026, 11, d, outH, outM),
  ),
];

void main() {
  final after = DateTime(2026, 12, 5);
  const shop = AttendanceRules(
    opensAt: '10:00',
    closesAt: '18:00',
    lateRule: LateRule.perMinute,
  );
  const daily = PayRate(uid: 'u', basis: PayBasis.daily, rate: 200);

  SalaryMonth calc(
    List<Punch> punches, {
    AttendanceRules rules = shop,
    PayRate rate = daily,
  }) {
    final mine = rate.rulesFor(rules);
    return calculateSalary(
      uid: 'u',
      year: 2026,
      month: 11,
      rate: rate,
      rules: mine,
      summary: monthSummary(
        punches,
        mine,
        year: 2026,
        month: 11,
        now: after,
      ),
    );
  }

  group('the owner\'s example: 10 to 6 at ₹200 a day', () {
    test('a minute is the day\'s pay over 480 minutes', () {
      expect(perMinuteCut(shop, 200), closeTo(0.4167, 0.0001));
    });

    test('10 minutes late takes about ₹4', () {
      final s = calc(day(2, 10, 10, 18, 0));
      expect(s.lateDeduction, 4.17);
      expect(s.net, 195.83);
      expect(s.minuteCuts.single.lateMin, 10);
      expect(s.minuteCuts.single.day, '2026-11-02');
    });

    test('a late day with no punch out is not cut until the punch out '
        'is added (R-133)', () {
      // No closing time, so a day without its punch out stays open (with
      // one it would be closed at closing time on its own). ₹1 a minute.
      const noClose = AttendanceRules(
        opensAt: '10:00',
        lateRule: LateRule.perMinute,
        minuteAmount: 1,
      );
      final both = day(2, 10, 10, 18, 0);
      final whileOpen = calc([both.first], rules: noClose);
      expect(whileOpen.openDays, 1);
      expect(whileOpen.minuteCuts, isEmpty);
      expect(whileOpen.lateDeduction, 0);
      expect(whileOpen.lateMarks, 0);
      final shut = calc(both, rules: noClose);
      expect(shut.openDays, 0);
      expect(shut.minuteCuts.single.lateMin, 10);
      expect(shut.lateDeduction, 10);
      expect(shut.lateMarks, 1);
    });

    test('1 hour late takes ₹25', () {
      expect(calc(day(2, 11, 0, 18, 0)).lateDeduction, 25);
    });

    test('30 minutes early takes ₹12.50', () {
      final s = calc(day(2, 10, 0, 17, 30));
      expect(s.lateDeduction, 12.5);
      expect(s.earlyMarks, 1);
      expect(s.minuteCuts.single.earlyMin, 30);
      expect(s.minuteCuts.single.lateMin, 0);
    });

    test('late and early on one day, and several days, add up', () {
      final s = calc([
        ...day(2, 10, 10, 18, 0),
        ...day(3, 11, 0, 18, 0),
        ...day(4, 10, 0, 17, 30),
        ...day(5, 10, 10, 17, 50),
        ...day(6, 10, 0, 18, 0),
      ]);
      // 4.17 + 25 + 12.50 + (20 min = 8.33)
      expect(s.minuteCuts.length, 4);
      expect(s.lateDeduction, 50);
      expect(s.gross, 1000);
      expect(s.net, 950);
      expect(s.lateMinutes, 80);
      expect(s.earlyMinutes, 40);
    });

    test('on time and to closing costs nothing', () {
      final s = calc(day(2, 10, 0, 18, 0));
      expect(s.lateDeduction, 0);
      expect(s.minuteCuts, isEmpty);
      expect(s.net, 200);
    });
  });

  group('grace time', () {
    const graced = AttendanceRules(
      opensAt: '10:00',
      closesAt: '18:00',
      graceMin: 5,
      lateRule: LateRule.perMinute,
    );

    test('within the grace minutes nothing is cut', () {
      final s = calc([
        ...day(2, 10, 3, 18, 0),
        ...day(3, 10, 0, 17, 57),
      ], rules: graced);
      expect(s.lateDeduction, 0);
      expect(s.minuteCuts, isEmpty);
    });

    test('past the grace minutes the minutes late are cut, as shown', () {
      final s = calc(day(2, 10, 10, 18, 0), rules: graced);
      // "Late 10 min" on the sheet, 10 minutes on the slip.
      expect(s.minuteCuts.single.lateMin, 10);
      expect(s.lateDeduction, 4.17);
    });
  });

  group('who and what', () {
    test('a monthly salary uses its day\'s pay', () {
      const monthly = PayRate(uid: 'u', basis: PayBasis.monthly, rate: 15000);
      final r = shop.copyWith(payDays: PayDays.d30);
      // A day is 15000 / 30 = 500; a minute 500 / 480.
      final s = calc(day(2, 10, 10, 18, 0), rules: r, rate: monthly);
      expect(s.lateDeduction, 10.42);
    });

    test('hourly pay is not cut twice', () {
      const hourly = PayRate(uid: 'u', basis: PayBasis.hourly, rate: 25);
      final s = calc(day(2, 11, 0, 18, 0), rate: hourly);
      expect(s.lateDeduction, 0);
      expect(s.gross, 175); // 7 hours
    });

    test('the owner\'s own amount a minute', () {
      final s = calc(
        day(2, 10, 10, 18, 0),
        rules: shop.copyWith(minuteAmount: 1),
      );
      expect(s.lateDeduction, 10);
      expect(s.minuteRate, 1);
    });

    test('a day never loses more than its pay', () {
      final s = calc(
        day(2, 17, 0, 18, 0),
        rules: shop.copyWith(minuteAmount: 5),
      );
      expect(s.lateDeduction, 200);
      expect(s.net, 0);
    });

    test('the person\'s own hours are used', () {
      const own = PayRate(
        uid: 'u',
        basis: PayBasis.daily,
        rate: 200,
        startsAt: '11:00',
        endsAt: '19:00',
      );
      final s = calc(day(2, 11, 10, 19, 0), rate: own);
      expect(s.minuteCuts.single.lateMin, 10);
      expect(s.lateDeduction, 4.17);
    });

    test('a half day is not cut again by the minute', () {
      final s = calc(
        day(2, 10, 0, 13, 0),
        rules: shop.copyWith(halfDayHours: 4),
      );
      expect(s.daysWorked, 0.5);
      expect(s.lateDeduction, 0);
    });

    test('without opening and closing times nothing can be counted', () {
      const noHours = AttendanceRules(lateRule: LateRule.perMinute);
      expect(calc(day(2, 11, 0, 17, 0), rules: noHours).lateDeduction, 0);
    });

    test('"Just note it" picked by the owner still cuts nothing', () {
      final s = calc(
        day(2, 11, 0, 18, 0),
        rules: shop.copyWith(lateRule: LateRule.none, lateRulePicked: true),
      );
      expect(s.lateDeduction, 0);
    });
  });

  group('the day sheet', () {
    test('a lunch break is not leaving early', () {
      final w = workDays(
        [
          ...day(2, 10, 0, 13, 0),
          ...day(2, 14, 0, 18, 0),
        ],
        shop,
        now: after,
      );
      expect(w.single.early, isFalse);
    });

    test('today, out for a break before closing, is not early yet', () {
      final now = DateTime(2026, 11, 2, 15);
      final w = workDays(day(2, 10, 0, 14, 0), shop, now: now);
      expect(w.single.early, isFalse);
      // Once closing time has passed, it is.
      final later = workDays(
        day(2, 10, 0, 14, 0),
        shop,
        now: DateTime(2026, 11, 2, 19),
      );
      expect(later.single.early, isTrue);
      expect(later.single.earlyByMin, 240);
    });

    test('a weekly off is never early', () {
      final r = shop.copyWith(weeklyOff: [1]); // 2 Nov 2026 is a Monday
      final w = workDays(day(2, 10, 0, 14, 0), r, now: after);
      expect(w.single.early, isFalse);
    });
  });

  group('the default and old records', () {
    test('a shop with no rule saved cuts by the minute', () {
      expect(AttendanceRules.fromMap(const {}).lateRule, LateRule.perMinute);
    });

    test('"none" saved but never picked reads as the new default', () {
      expect(
        AttendanceRules.fromMap(const {'lateRule': 'none'}).lateRule,
        LateRule.perMinute,
      );
    });

    test('"none" picked by the owner stays "none"', () {
      final r = AttendanceRules.fromMap(const {
        'lateRule': 'none',
        'lateRulePicked': true,
      });
      expect(r.lateRule, LateRule.none);
      expect(AttendanceRules.fromMap(r.toMap()).lateRule, LateRule.none);
    });

    test('other rules picked before keep working', () {
      expect(
        AttendanceRules.fromMap(const {'lateRule': 'amount'}).lateRule,
        LateRule.amount,
      );
    });

    test('the own amount a minute round-trips', () {
      final r = shop.copyWith(minuteAmount: 1.5);
      final back = AttendanceRules.fromMap(r.toMap());
      expect(back.lateRule, LateRule.perMinute);
      expect(back.minuteAmount, 1.5);
    });

    test('a month keeps its days cut, and an old month reads with none', () {
      final s = calc(day(2, 10, 10, 17, 50));
      final back = SalaryMonth.fromMap(s.toMap());
      expect(back.minuteCuts.single.lateMin, 10);
      expect(back.minuteCuts.single.earlyMin, 10);
      expect(back.minuteCuts.single.amount, 8.33);
      expect(back.lateDeduction, 8.33);
      expect(back.earlyMarks, 1);
      final old = s.toMap()
        ..remove('minuteCuts')
        ..remove('earlyMarks')
        ..remove('minuteRate');
      final oldBack = SalaryMonth.fromMap(old);
      expect(oldBack.minuteCuts, isEmpty);
      expect(oldBack.earlyMarks, 0);
      expect(oldBack.lateDeduction, 8.33);
    });
  });
}
