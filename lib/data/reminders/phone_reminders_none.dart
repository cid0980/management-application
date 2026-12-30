enum ReminderKind { reminder, assigned, alarm }

/// One reminder for the phone to show at a set time.
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.route,
    this.kind = ReminderKind.reminder,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;
  final String route;
  final ReminderKind kind;
}

/// No reminders on this platform.
class PhoneReminders {
  Future<void> init(void Function(String route) onTap) async {}
  Future<bool> askPermission() async => false;
  Future<void> replaceAll(
    List<PlannedReminder> reminders, {
    Set<int> keep = const {},
  }) async {}
  Future<void> stop(int id) async {}
  Future<List<int>> ringing() async => const [];
  Future<bool> ringAgain(PlannedReminder r) async => false;
  Future<bool> fullScreenAllowed() async => true;
  Future<void> askFullScreen() async {}
  Future<void> showNow(PlannedReminder r) async {}
  Future<bool> enabled() async => false;
  Future<bool> exactAllowed() async => false;
  Future<bool> askExactNow() async => false;
  Future<void> openPhoneSettings() async {}
  Future<bool> scheduleTestAlarm({
    required String title,
    required String body,
    int afterSeconds = 60,
  }) async => false;
}
