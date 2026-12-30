import 'package:flutter/services.dart';

/// The phone's side of the full-screen alarm (AlarmScreenLink.kt).
class AlarmLink {
  const AlarmLink();

  static const _channel = MethodChannel('fm_shop/alarm');

  /// The alarm page is done standing over the lock screen. With [unlock] the
  /// person is asked to unlock first; false: they did not.
  Future<bool> leave({bool unlock = false}) async {
    try {
      return await _channel.invokeMethod<bool>('leave', {'unlock': unlock}) ??
          true;
    } catch (_) {
      return true; // Not Android: nothing is locked.
    }
  }

  /// Whether the phone lets the alarm open over the lock screen (Android 14
  /// and later may need it switched on).
  Future<bool> fullScreenAllowed() async {
    try {
      return await _channel.invokeMethod<bool>('fullScreenAllowed') ?? true;
    } catch (_) {
      return true;
    }
  }
}
