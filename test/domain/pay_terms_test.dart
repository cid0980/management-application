import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/shops/membership.dart';

var _n = 0;
List<Punch> _day(int d, int inH, int inM, int outH, [int outM = 0]) => [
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
  final now = DateTime(2026, 12, 5);
  const shop = AttendanceRules(
    opensAt: '10:00',
    closesAt: '20:00',
    graceMin: 10,
    halfDayHours: 4,
    overtimePerHour: 50,
    payDays: PayDays.month,
  );

  group("a person's own hours", () {
    test('none set: the shop\'s rules, unchanged', () {
      const rate = PayRate(uid: 'u', basis: PayBasis.monthly, rate: 15000);
      final r = rate.rulesFor(shop);
      expect(r.opensAt, '10:00');
      expect(r.closesAt, '20:00');
      expect(r.halfDayHours, 4);
      expect(rate.hasOwnHours, isFalse);
      expect(rulesForPerson(shop, null).opensAt, '10:00');
    });

    test('their own punch-in, punch-out and half day replace the shop\'s', () {
      const rate = PayRate(
        uid: 'u',
        basis: PayBasis.monthly,
        rate: 15000,
        startsAt: '09:00',
        endsAt: '18:00',
        halfDayHours: 5,
      );
      final r = rate.rulesFor(shop);
      expect(r.opensAt, '09:00');
      expect(r.closesAt, '18:00');
      expect(r.halfDayHours, 5);
      // How the shop is run stays the shop's.
      expect(r.graceMin, 10);
      expect(r.payDays, PayDays.month);
    });

    test('a half day of 0 for this person: never a half day', () {
      const rate = PayRate(
        uid: 'u',
        basis: PayBasis.daily,
        rate: 600,
        halfDayHours: 0,
      );
      final days = workDays(_day(2, 10, 0, 12), rate.rulesFor(shop), now: now);
      expect(days.single.halfDay, isFalse);
      // With the shop's 4 hours it would have been one.
      expect(
        workDays(_day(2, 10, 0, 12), shop, now: now).single.halfDay,
        isTrue,
      );
    });

    test('late is judged by their own punch-in time', () {
      const early = PayRate(
        uid: 'u',
        basis: PayBasis.monthly,
        rate: 15000,
        startsAt: '09:00',
      );
      // In at 9:30: on time for the shop (10:00), late for a 9:00 start.
      final punches = _day(2, 9, 30, 18);
      expect(workDays(punches, shop, now: now).single.late, isFalse);
      final mine = workDays(punches, early.rulesFor(shop), now: now).single;
      expect(mine.late, isTrue);
      expect(mine.lateByMin, 30);
    });

    test('overtime starts at their own punch-out time', () {
      const rate = PayRate(
        uid: 'u',
        basis: PayBasis.monthly,
        rate: 15000,
        endsAt: '18:00',
      );
      final punches = _day(2, 10, 0, 19);
      expect(workDays(punches, shop, now: now).single.overtimeMin, 0);
      expect(
        workDays(punches, rate.rulesFor(shop), now: now).single.overtimeMin,
        60,
      );
    });

    test('the salary is worked out with, and keeps, their own hours', () {
      const rate = PayRate(
        uid: 'u',
        basis: PayBasis.monthly,
        rate: 30000,
        endsAt: '18:00',
      );
      final rules = rate.rulesFor(shop);
      final s = calculateSalary(
        uid: 'u',
        year: 2026,
        month: 11,
        rate: rate,
        rules: rules,
        summary: monthSummary(
          _day(2, 10, 0, 20),
          rules,
          year: 2026,
          month: 11,
          now: now,
        ),
      );
      expect(s.overtimeHours, 2);
      expect(s.overtimePay, 100);
      // Frozen with the month: a later change never rewrites it.
      expect(s.rules['closesAt'], '18:00');
    });

    test('kept and read back, and an unreadable time is "not set"', () {
      const rate = PayRate(
        uid: 'u',
        basis: PayBasis.hourly,
        rate: 90,
        startsAt: '11:00',
        endsAt: '21:30',
        halfDayHours: 5,
      );
      final back = PayRate.fromMap('u', rate.toMap());
      expect(back.startsAt, '11:00');
      expect(back.endsAt, '21:30');
      expect(back.halfDayHours, 5);
      expect(back.basis, PayBasis.hourly);
      final old = PayRate.fromMap('u', {'basis': 'monthly', 'rate': 9000});
      expect(old.startsAt, '');
      expect(old.halfDayHours, isNull);
      expect(
        PayRate.fromMap('u', {'rate': 1, 'startsAt': '25:99'}).startsAt,
        '',
      );
    });
  });

  group('what cannot be saved', () {
    test('no amount', () {
      expect(
        payTermsProblem(
          const PayRate(uid: 'u', basis: PayBasis.monthly, rate: 0),
          shop,
        ),
        PayTermsProblem.noAmount,
      );
    });

    test('a day that ends before it starts', () {
      expect(
        payTermsProblem(
          const PayRate(
            uid: 'u',
            basis: PayBasis.monthly,
            rate: 1,
            startsAt: '19:00',
            endsAt: '10:00',
          ),
          shop,
        ),
        PayTermsProblem.endsBeforeStart,
      );
      // Their start after the shop's closing (their end left as the shop's).
      expect(
        payTermsProblem(
          const PayRate(
            uid: 'u',
            basis: PayBasis.monthly,
            rate: 1,
            startsAt: '21:00',
          ),
          shop,
        ),
        PayTermsProblem.endsBeforeStart,
      );
    });

    test('a half day as long as the whole day', () {
      expect(
        payTermsProblem(
          const PayRate(
            uid: 'u',
            basis: PayBasis.monthly,
            rate: 1,
            startsAt: '10:00',
            endsAt: '14:00',
          ),
          shop, // half day under 4 hours: a 4-hour day is always "half"
        ),
        PayTermsProblem.halfDayTooLong,
      );
    });

    test('good terms pass', () {
      expect(
        payTermsProblem(
          const PayRate(
            uid: 'u',
            basis: PayBasis.daily,
            rate: 700,
            startsAt: '09:30',
            endsAt: '19:30',
            halfDayHours: 5,
          ),
          shop,
        ),
        isNull,
      );
      // No hours set anywhere: nothing to compare.
      expect(
        payTermsProblem(
          const PayRate(uid: 'u', basis: PayBasis.monthly, rate: 9000),
          const AttendanceRules(),
        ),
        isNull,
      );
    });
  });

  test("the shop's closing time must be after its opening time", () {
    expect(hoursInOrder('10:00', '20:00'), isTrue);
    expect(hoursInOrder('10:00', '10:00'), isFalse);
    expect(hoursInOrder('20:00', '09:00'), isFalse);
    // Not set yet: nothing to compare.
    expect(hoursInOrder('', '09:00'), isTrue);
    expect(hoursInOrder('10:00', ''), isTrue);
  });

  group('pay set on an invite', () {
    test('waits under the invited email, lower-cased', () {
      expect(invitePayId(' Ravi@Shop.com '), 'invite:ravi@shop.com');
      expect(invitePayEmail('invite:ravi@shop.com'), 'ravi@shop.com');
      expect(invitePayEmail('uid123'), isNull);
    });

    test('becomes the joining person\'s own pay', () {
      const waiting = PayRate(
        uid: 'invite:ravi@shop.com',
        basis: PayBasis.daily,
        rate: 700,
        startsAt: '09:00',
        endsAt: '19:00',
        halfDayHours: 5,
        overtimePerHour: 80,
      );
      final moves = invitePayToApply(
        rates: const {},
        waiting: const {'ravi@shop.com': waiting},
        members: const [
          ShopMember(uid: 'r1', role: ShopRole.staff, email: 'ravi@shop.com'),
          ShopMember(uid: 'o1', role: ShopRole.admin, email: 'owner@shop.com'),
        ],
      );
      expect(moves, hasLength(1));
      final give = moves.single.give!;
      expect(moves.single.email, 'ravi@shop.com');
      expect(give.uid, 'r1');
      expect(give.basis, PayBasis.daily);
      expect(give.rate, 700);
      expect(give.startsAt, '09:00');
      expect(give.endsAt, '19:00');
      expect(give.halfDayHours, 5);
      expect(give.overtimePerHour, 80);
    });

    test('pay the owner already set for them stands; the waiting one goes', () {
      final moves = invitePayToApply(
        rates: const {
          'r1': PayRate(uid: 'r1', basis: PayBasis.monthly, rate: 12000),
        },
        waiting: const {
          'ravi@shop.com': PayRate(
            uid: 'invite:ravi@shop.com',
            basis: PayBasis.daily,
            rate: 700,
          ),
        },
        members: const [
          ShopMember(uid: 'r1', role: ShopRole.staff, email: 'ravi@shop.com'),
        ],
      );
      expect(moves.single.give, isNull);
      expect(moves.single.email, 'ravi@shop.com');
    });

    test('somebody not yet joined keeps waiting', () {
      expect(
        invitePayToApply(
          rates: const {},
          waiting: const {
            'new@shop.com': PayRate(
              uid: 'invite:new@shop.com',
              basis: PayBasis.monthly,
              rate: 9000,
            ),
          },
          members: const [
            ShopMember(uid: 'o1', role: ShopRole.admin, email: 'o@shop.com'),
          ],
        ),
        isEmpty,
      );
    });
  });

  group('hourly pay and overtime', () {
    SalaryMonth hourly(AttendanceRules rules, {num? own}) => calculateSalary(
      uid: 'u',
      year: 2026,
      month: 11,
      rate: PayRate(
        uid: 'u',
        basis: PayBasis.hourly,
        rate: 100,
        overtimePerHour: own,
      ),
      rules: rules,
      summary: monthSummary(
        _day(2, 10, 0, 20), // 10 hours, 2 of them after 18:00
        rules,
        year: 2026,
        month: 11,
        now: now,
      ),
    );

    test('hours after closing are paid once, at the overtime rate', () {
      final s = hourly(
        const AttendanceRules(closesAt: '18:00', overtimePerHour: 150),
      );
      expect(s.hours, 10);
      expect(s.gross, 800); // 8 normal hours × 100
      expect(s.overtimePay, 300); // 2 hours × 150
      expect(s.net, 1100); // was 1300: the 2 hours were paid twice
    });

    test('with no overtime rate they are ordinary hours', () {
      final s = hourly(const AttendanceRules(closesAt: '18:00'));
      expect(s.gross, 1000);
      expect(s.overtimePay, 0);
      expect(s.net, 1000);
    });

    test('a person\'s own overtime rate of 0: ordinary hours', () {
      final s = hourly(
        const AttendanceRules(closesAt: '18:00', overtimePerHour: 150),
        own: 0,
      );
      expect(s.net, 1000);
    });
  });
}
