// The day and the month end at the next midnight, not at 23:59
// (bug list §3).
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/common/dates.dart';

void main() {
  test(
    "a day's range holds its very last microsecond, and not the next day",
    () {
      final day = DateRange(DateTime(2026, 12, 14), DateTime(2026, 12, 14));
      expect(
        day.contains(DateTime(2026, 12, 14, 23, 59, 59, 999, 500)),
        isTrue,
      );
      expect(day.contains(DateTime(2026, 12, 15)), isFalse);
      expect(day.days, 1);
    },
  );

  test('a month is over from the next month\'s first midnight', () {
    expect(monthIsOver(2026, 12, DateTime(2026, 12, 31, 23, 59, 30)), isFalse);
    expect(monthIsOver(2026, 12, DateTime(2027, 1, 1)), isTrue);
    expect(monthIsOver(2026, 11, DateTime(2026, 12, 1, 0, 0, 1)), isTrue);
  });
}
