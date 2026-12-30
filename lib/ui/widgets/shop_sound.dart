import 'dart:async';

import 'package:flutter/material.dart';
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

  /// One row passing under the finger: the same buzz as a button. The
  /// phone's own "selection" tick is too weak to feel on many phones (owner,
  /// 30 Dec 2026).
  static void tick() => _run(
    () => SystemSound.play(SystemSoundType.click),
    HapticFeedback.lightImpact,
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

/// EVERY BUTTON ANSWERS THE FINGER (owner, 2026-12-29)
///
/// A light buzz on each tap and a firmer one when the tap opens the next
/// page, form or step, so the hand knows it worked. Its own switch in
/// Settings, apart from [ShopSound]'s clicks for a scan or a save.
///
/// Nothing calls [tap] button by button: the theme's splash does it for
/// whatever is tapped (GreenWave), and [PageBuzz] does the pages. Only what
/// has no splash calls it itself. A phone with its own touch vibration
/// switched off stays still: Android decides that, not the app.
class ShopBuzz {
  ShopBuzz._();

  static const _key = 'buzz.on';

  /// On by default; kept on this phone.
  static bool enabled = true;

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

  static void _run(Future<void> Function() buzz) {
    if (!enabled) return;
    try {
      unawaited(buzz().catchError((_) {}));
    } catch (_) {
      // No buzz on this phone: the app works the same.
    }
  }

  /// A button was tapped.
  static void tap() => _run(HapticFeedback.lightImpact);

  /// The next page, form or step came up.
  static void move() => _run(HapticFeedback.mediumImpact);

  /// Passing over a choice while the finger is held down.
  static void pass() => _run(HapticFeedback.lightImpact);
}

/// The firmer buzz as a page or a form opens. One for each navigator: the
/// whole app's and the one inside the bottom bar.
class PageBuzz extends NavigatorObserver {
  static bool _isPage(Route<dynamic>? route) =>
      route is PageRoute || route is ModalBottomSheetRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    // The first page of all is the app opening, not a tap.
    if (previousRoute != null && _isPage(route)) ShopBuzz.move();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null && _isPage(newRoute)) ShopBuzz.move();
  }
}
