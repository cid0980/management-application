/// THE ALARM PAGE'S ADDRESS (owner's pick N2, 30 Dec 2026)
///
/// A repair alarm opens its own full-screen page. The address says which
/// repair, or that it is for all the late ones, and the number of the
/// notification still ringing, so the page can stop it. The phone's side
/// knows an alarm by the start of this address (AlarmScreenLink.kt).
library;

import '../service/service_order.dart';
import 'repair_alarms.dart';

const kAlarmPath = '/alarm';

/// All late jobs together.
const kAlarmLate = 'late';

/// The test alarm from Settings, and its notification's number.
const kAlarmTest = 'test';
const kAlarmTestId = 2;

String alarmRoute(String what, int id) =>
    '$kAlarmPath/${Uri.encodeComponent(what)}?n=$id';

/// Late jobs ring as one, once at each of the (at most two) ring times.
int lateAlarmId(int index) => 900000 + index;

/// "Again in 10 minutes" for one alarm: its own number, so planning the
/// others anew never touches it. 0 to 999999 are the planned ones.
int snoozeId(String what) => 3000000 + what.hashCode.abs() % 100000;

/// The page of the alarm ringing as notification [id]: the phone tells which
/// numbers ring, not their pages. Null when it is nobody's.
String? alarmRouteFor(int id, Iterable<ServiceOrder> orders) {
  if (id == kAlarmTestId) return alarmRoute(kAlarmTest, id);
  if (id == lateAlarmId(0) ||
      id == lateAlarmId(1) ||
      id == snoozeId(kAlarmLate)) {
    return alarmRoute(kAlarmLate, id);
  }
  for (final o in orders) {
    if (id == snoozeId(o.id)) return alarmRoute(o.id, id);
    for (final kind in RepairAlarmKind.values) {
      if (id == RepairAlarm(order: o, kind: kind, at: DateTime(0)).id) {
        return alarmRoute(o.id, id);
      }
    }
  }
  return null;
}

bool isSnoozeId(int id) => id >= 3000000 && id < 3100000;

/// How far a promised time is, in the words the page needs.
enum AlarmTimeKind {
  minutesLeft,
  hoursLeft,
  now,
  minutesLate,
  hoursLate,
  daysLate,
}

(AlarmTimeKind, int) alarmTime(DateTime due, DateTime now) {
  final left = (due.difference(now).inSeconds / 60).ceil();
  if (left > 90) return (AlarmTimeKind.hoursLeft, (left / 60).round());
  if (left > 0) return (AlarmTimeKind.minutesLeft, left);
  final late = -left;
  if (late < 2) return (AlarmTimeKind.now, 0);
  if (late < 90) return (AlarmTimeKind.minutesLate, late);
  if (late < 24 * 60) return (AlarmTimeKind.hoursLate, (late / 60).round());
  return (AlarmTimeKind.daysLate, late ~/ (24 * 60));
}
