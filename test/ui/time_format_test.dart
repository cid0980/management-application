import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/dates.dart';

void main() {
  test('times on the 12-hour clock', () {
    expect(formatTime12(DateTime(2026, 1, 1, 0, 5)), '12:05\u00A0AM');
    expect(formatTime12(DateTime(2026, 1, 1, 9)), '9:00\u00A0AM');
    expect(formatTime12(DateTime(2026, 1, 1, 12, 30)), '12:30\u00A0PM');
    expect(formatTime12(DateTime(2026, 1, 1, 18)), '6:00\u00A0PM');
    expect(
      formatDayTime(DateTime(2026, 11, 5, 18)),
      '05/11/2026, 6:00\u00A0PM',
    );
    // No time was picked: the day alone, never "12:00 AM".
    expect(formatDayAndTimeIfSet(DateTime(2026, 11, 5)), '05/11/2026');
    expect(
      formatDayAndTimeIfSet(DateTime(2026, 11, 5, 18)),
      '05/11/2026, 6:00\u00A0PM',
    );
  });
}
