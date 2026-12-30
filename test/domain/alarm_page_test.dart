import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/reminders/alarm_page.dart';

void main() {
  final now = DateTime(2026, 12, 30, 16, 45);
  test('how far the promised time is', () {
    (AlarmTimeKind, int) at(int minutes) =>
        alarmTime(now.add(Duration(minutes: minutes)), now);
    expect(at(15), (AlarmTimeKind.minutesLeft, 15));
    expect(at(120), (AlarmTimeKind.hoursLeft, 2));
    expect(at(0), (AlarmTimeKind.now, 0));
    expect(at(-20), (AlarmTimeKind.minutesLate, 20));
    expect(at(-180), (AlarmTimeKind.hoursLate, 3));
    expect(at(-60 * 50), (AlarmTimeKind.daysLate, 2));
  });

  test('its address is the one the phone\'s side looks for, and a repeat '
      'never takes the number of a planned alarm', () {
    expect(alarmRoute('a b', 7), '/alarm/a%20b?n=7');
    expect(isSnoozeId(snoozeId('a')), isTrue);
    expect(isSnoozeId(lateAlarmId(1)), isFalse);
  });
}
