import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/day_sheet.dart';
import 'package:fm_shop/domain/attendance/punch.dart';

/// The stopwatch on Home's attendance card counts from [workedToday].
void main() {
  final day = DateTime(2026, 12, 7);
  Punch p(String id, PunchKind k, int h, int m) => Punch(
    id: id,
    uid: 'u',
    kind: k,
    at: DateTime(day.year, day.month, day.day, h, m),
  );

  test('in and still in: up to now', () {
    final now = DateTime(2026, 12, 7, 13, 47, 12);
    expect(
      workedToday([p('a', PunchKind.pin, 9, 12)], now),
      const Duration(hours: 4, minutes: 35, seconds: 12),
    );
  });

  test('in, out, in again: both stretches, the open one up to now', () {
    final now = DateTime(2026, 12, 7, 15, 0);
    expect(
      workedToday([
        p('a', PunchKind.pin, 9, 0),
        p('b', PunchKind.pout, 13, 0),
        p('c', PunchKind.pin, 14, 0),
      ], now),
      const Duration(hours: 5),
    );
  });

  test('out for the day: the clock stops', () {
    final now = DateTime(2026, 12, 7, 20, 0);
    expect(
      workedToday([
        p('a', PunchKind.pin, 9, 0),
        p('b', PunchKind.pout, 18, 30),
      ], now),
      const Duration(hours: 9, minutes: 30),
    );
  });

  test("yesterday's punches do not count", () {
    final now = DateTime(2026, 12, 7, 10, 0);
    final y = Punch(
      id: 'y',
      uid: 'u',
      kind: PunchKind.pin,
      at: DateTime(2026, 12, 6, 9, 0),
    );
    expect(workedToday([y], now), Duration.zero);
  });

  group('after closing time (flow review 42)', () {
    const rules = AttendanceRules(opensAt: '10:00', closesAt: '18:00');
    final punches = [p('a', PunchKind.pin, 10, 4)];

    test('before closing: still in, no punch out from the app', () {
      final now = DateTime(2026, 12, 7, 17, 0);
      expect(autoOutToday(punches, rules, now), isNull);
      expect(inNowAt(punches, rules, now), isTrue);
    });

    test('past closing: punched out at closing, as Attendance says', () {
      final now = DateTime(2026, 12, 7, 21, 0);
      expect(autoOutToday(punches, rules, now), DateTime(2026, 12, 7, 18));
      expect(inNowAt(punches, rules, now), isFalse);
      // The last punch is still an "in": a punch out by hand replaces the
      // one at closing.
      expect(isInNow(punches, now), isTrue);
    });

    test('the clock stops at closing', () {
      final now = DateTime(2026, 12, 7, 21, 0);
      expect(
        workedToday(
          punches,
          now,
          until: autoOutToday(punches, rules, now),
        ),
        const Duration(hours: 7, minutes: 56),
      );
    });

    test('punched out by hand: nothing from the app', () {
      final now = DateTime(2026, 12, 7, 21, 0);
      final both = [...punches, p('b', PunchKind.pout, 19, 0)];
      expect(autoOutToday(both, rules, now), isNull);
      expect(inNowAt(both, rules, now), isFalse);
    });

    test('no closing time set: in stays in', () {
      final now = DateTime(2026, 12, 7, 21, 0);
      const none = AttendanceRules(opensAt: '10:00');
      expect(autoOutToday(punches, none, now), isNull);
      expect(inNowAt(punches, none, now), isTrue);
    });
  });
}
