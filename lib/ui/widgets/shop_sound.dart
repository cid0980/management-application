import 'dart:async';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// THE APP'S LITTLE CLICKS AND BUZZES, IN ONE PLACE
///
/// A tick as a wheel turns, a click and a firm buzz when a scan is read or a
/// record is saved, two short buzzes when something did not save. They help
/// when the phone is in one hand and the eyes are on a customer.
///
/// What this can and cannot do: Android gives an app exactly one built-in
/// sound (the system click), so the sounds differ by how many buzzes go with
/// them, not by tune. The click follows the phone's own "touch sounds"
/// setting and the buzz its vibration setting; one switch in Settings turns
/// all of it off for this phone.
class ShopSound {
  ShopSound._();

  static const _key = 'sounds.on';

  /// On by default; kept on this phone.
  static bool enabled = true;

  /// Read the switch. Call once at start; a phone without its settings file
  /// simply stays on.
  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      enabled = prefs.getBool(_key) ?? true;
    } catch (_) {
      enabled = true;
    }
  }

  static Future<void> setEnabled(bool on) async {
    enabled = on;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, on);
    } catch (_) {
      // Not remembered after a restart; works for now.
    }
  }

  static void _run(Future<void> Function() a, [Future<void> Function()? b]) {
    if (!enabled) return;
    try {
      unawaited(a().catchError((_) {}));
      if (b != null) unawaited(b().catchError((_) {}));
    } catch (_) {
      // No sound or buzz on this phone: the app works the same.
    }
  }

  /// One row passing under the finger.
  static void tick() => _run(
    () => SystemSound.play(SystemSoundType.click),
    HapticFeedback.selectionClick,
  );

  /// Done: a scan was read, a swipe reached its line.
  static void done() => _run(
    () => SystemSound.play(SystemSoundType.click),
    HapticFeedback.mediumImpact,
  );

  /// Saved.
  static void saved() => done();

  /// It did not work: two firm buzzes.
  static void problem() {
    _run(HapticFeedback.heavyImpact);
    if (!enabled) return;
    Timer(
      const Duration(milliseconds: 160),
      () => _run(HapticFeedback.heavyImpact),
    );
  }
}
