// Fix prompt 113, A1: time before a person joined, or after they left, is no
// time at all: not absent, not worked, not paid. Hand-worked figures for
// November 2026 (30 days; Sundays are the 1st, 8th, 15th, 22nd and 29th, so
// 25 working days), a monthly pay of 3,000, a Sunday off.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';

final _now = DateTime(2026, 12, 5);

AttendanceRules _rules(PayDays d) =>
    AttendanceRules(weeklyOff: const [7], payDays: d);

/// In at 9, out at 18, on each of [days] of November 2026.
List<Punch> _worked(Iterable<int> days) => [
  for (final d in days) ...[
    Punch(
      id: 'i$d',
      uid: 'u',
      kind: PunchKind.pin,
      at: DateTime(2026, 11, d, 9),
    ),
    Punch(
      id: 'o$d',
      uid: 'u',
      kind: PunchKind.pout,
      at: DateTime(2026, 11, d, 18),
    ),
  ],
];

bool _sunday(int d) => DateTime(2026, 11, d).weekday == DateTime.sunday;

num _pay(
  List<Punch> punches,
  PayDays days, {
  DateTime? since,
  DateTime? until,
  int year = 2026,
  int month = 11,
  PayBasis basis = PayBasis.monthly,
  num rate = 3000,
}) {
  final rules = _rules(days);
  final summary = monthSummary(
    punches,
    rules,
    year: year,
    month: month,
    now: _now,
    since: since,
    until: until,
  );
  return calculateSalary(
    uid: 'u',
    year: year,
    month: month,
    rate: PayRate(uid: 'u', basis: basis, rate: rate),
    rules: rules,
    summary: summary,
  ).gross;
}

void main() {
  group('joined on the 20th, worked every working day since', () {
    final punches = _worked([
      for (var d = 20; d <= 30; d++)
        if (!_sunday(d)) d,
    ]);
    final joined = DateTime(2026, 11, 20, 9);

    test('the days before are counted as days, not as absent', () {
      final s = monthSummary(
        punches,
        _rules(PayDays.d30),
        year: 2026,
        month: 11,
        now: _now,
        since: joined,
      );
      expect(s.absent, 0);
      expect(s.daysBefore, 19);
      expect(s.workingBefore, 16);
      expect(s.noPay, isFalse);
    });

    test('a day of 26: the 16 working days before are unpaid', () {
      expect(
        _pay(punches, PayDays.d26, since: joined),
        closeTo(3000 - 16 * 3000 / 26, 0.01),
      );
    });

    test('a day of 30 or the month: all 19 calendar days are unpaid', () {
      expect(_pay(punches, PayDays.d30, since: joined), closeTo(1100, 0.01));
      expect(_pay(punches, PayDays.month, since: joined), closeTo(1100, 0.01));
    });

    test('with no first day known, nothing is clipped (the screen always '
        'passes the first punch when the joining day is unknown)', () {
      // 16 working days before the 20th count as absent: 3000 - 16 x 100.
      expect(_pay(punches, PayDays.d30), closeTo(1400, 0.01));
      expect(
        _pay(punches, PayDays.d30, since: DateTime(2026, 11, 20)),
        closeTo(1100, 0.01),
      );
    });
  });

  group('joined on the last day', () {
    final punches = _worked([30]);
    final joined = DateTime(2026, 11, 30, 9);

    test('a day of 30: one day\'s pay, the weekly days off before it too', () {
      expect(_pay(punches, PayDays.d30, since: joined), closeTo(100, 0.01));
      expect(_pay(punches, PayDays.month, since: joined), closeTo(100, 0.01));
    });

    test('a day of 26: one working day\'s pay', () {
      expect(
        _pay(punches, PayDays.d26, since: joined),
        closeTo(3000 - 24 * 3000 / 26, 0.01),
      );
    });
  });

  group('left on the 10th', () {
    final punches = _worked([
      for (var d = 1; d <= 10; d++)
        if (!_sunday(d)) d,
    ]);
    final left = DateTime(2026, 11, 10, 18);

    test('the days after are counted as days, not as absent', () {
      final s = monthSummary(
        punches,
        _rules(PayDays.d30),
        year: 2026,
        month: 11,
        now: _now,
        until: left,
      );
      expect(s.absent, 0);
      expect(s.daysAfter, 20);
      expect(s.workingAfter, 17);
    });

    test('a day of 26 and of 30', () {
      expect(
        _pay(punches, PayDays.d26, until: left),
        closeTo(3000 - 17 * 3000 / 26, 0.01),
      );
      expect(_pay(punches, PayDays.d30, until: left), closeTo(1000, 0.01));
      expect(_pay(punches, PayDays.month, until: left), closeTo(1000, 0.01));
    });
  });

  group('a month wholly outside the time they were here', () {
    final joined = DateTime(2026, 11, 20, 9);
    final left = DateTime(2026, 11, 10, 18);

    test('the month before they joined has no pay', () {
      for (final d in PayDays.values) {
        final s = monthSummary(
          const [],
          _rules(d),
          year: 2026,
          month: 10,
          now: _now,
          since: joined,
        );
        expect(s.noPay, isTrue);
        expect(s.absent, 0);
        expect(_pay(const [], d, since: joined, month: 10), 0);
      }
    });

    test('the month after they left has no pay', () {
      for (final d in PayDays.values) {
        expect(_pay(const [], d, until: left, month: 12), 0);
        expect(
          monthSummary(
            const [],
            _rules(d),
            year: 2026,
            month: 12,
            now: _now,
            until: left,
          ).noPay,
          isTrue,
        );
      }
    });

    test('daily and hourly pay still give nothing for such a month', () {
      for (final b in [PayBasis.daily, PayBasis.hourly]) {
        expect(
          _pay(const [], PayDays.d30, since: joined, month: 10, basis: b),
          0,
        );
      }
    });
  });

  test('the first day is the first punch if that is earlier than joining', () {
    // Joined on the 20th; the owner approved a punch for the 19th.
    final s = monthSummary(
      _worked([19, 20]),
      _rules(PayDays.d30),
      year: 2026,
      month: 11,
      now: _now,
      since: DateTime(2026, 11, 20, 9),
    );
    expect(s.start, DateTime(2026, 11, 19));
    expect(s.daysBefore, 18);
  });

  test('a joiner who has not punched is absent only from the first day', () {
    final s = monthSummary(
      const [],
      _rules(PayDays.d30),
      year: 2026,
      month: 11,
      now: _now,
      since: DateTime(2026, 11, 20, 9),
    );
    // The 20th to the 30th, less the Sundays (22nd, 29th): nine days.
    expect(s.absent, 9);
  });

  test('a full month for a person here all month is still the full pay', () {
    final punches = _worked([
      for (var d = 1; d <= 30; d++)
        if (!_sunday(d)) d,
    ]);
    for (final d in PayDays.values) {
      expect(
        _pay(punches, d, since: DateTime(2026, 1, 1)),
        closeTo(3000, 0.01),
      );
    }
  });

  // Fix prompt 113, C2. NOT changed: the owner is asked first. These record
  // what the formula does today for a person absent on EVERY working day.
  group('C2 (the owner decides): absent the whole month', () {
    num absentAllMonth(
      PayDays days, {
      required int year,
      required int month,
      List<int> weeklyOff = const [],
    }) {
      final rules = AttendanceRules(weeklyOff: weeklyOff, payDays: days);
      final summary = monthSummary(
        const [],
        rules,
        year: year,
        month: month,
        now: DateTime(year, month + 1, 5),
        since: DateTime(2026, 1, 1),
      );
      return calculateSalary(
        uid: 'u',
        year: year,
        month: month,
        rate: const PayRate(uid: 'u', basis: PayBasis.monthly, rate: 3000),
        rules: rules,
        summary: summary,
      ).gross;
    }

    test(
      'a day of 30 in a 30-day month with four Sundays: four days\' pay',
      () {
        // September 2026: 30 days, Sundays the 6th, 13th, 20th and 27th.
        expect(
          absentAllMonth(PayDays.d30, year: 2026, month: 9, weeklyOff: [7]),
          closeTo(4 * 100, 0.01),
        );
      },
    );

    test('a day of 30 in a 28-day February with no weekly day off: two days\' '
        'pay', () {
      expect(
        absentAllMonth(PayDays.d30, year: 2026, month: 2),
        closeTo(2 * 100, 0.01),
      );
    });

    test('a day of 26, or the month\'s own days, leaves nothing', () {
      expect(
        absentAllMonth(PayDays.d26, year: 2026, month: 9, weeklyOff: [7]),
        closeTo(0, 0.01),
      );
      expect(
        absentAllMonth(PayDays.month, year: 2026, month: 2),
        closeTo(0, 0.01),
      );
    });
  });
}
