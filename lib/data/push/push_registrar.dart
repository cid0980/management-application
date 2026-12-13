/// WHAT THIS PHONE FILES SO THE SERVER CAN REACH IT
///
/// The server sends only to phones filed under the shop
/// (`shops/{shop}/pushTokens`). What is filed is the phone's FCM
/// registration token, asked for directly (getToken), and every new one
/// Firebase issues after (onTokenRefresh).
///
/// Not the newer Installation ID (register / onRegistered). Until
/// 2026-12-13 the app used that, and no phone in any shop was ever filed:
/// it needs FID mode switched on in the Android manifest, and even then, on
/// Android, every send to an FID comes back "not registered"
/// (firebase-android-sdk issue 8874, open in December 2026, seen with
/// firebase_messaging 17.1.0), which the server takes for a dead phone. On
/// the same phones the token is delivered. Firebase supports both for now;
/// move to the ID once that issue is fixed.
///
/// A token always has a colon (`<id>:APA91b...`); an Installation ID never
/// does. The server tells them apart the same way (functions/deliver.js).
library;

import 'dart:async';

/// Whether [value] is a registration token (and not an Installation ID).
bool isRegistrationToken(String value) => value.contains(':');

class PushRegistrar {
  PushRegistrar({
    required this.currentToken,
    required this.tokenRefreshed,
    required this.save,
    required this.remove,
    required this.lastFiled,
    required this.remember,
  });

  /// The token Firebase has for this phone now (null: none yet).
  final Future<String?> Function() currentToken;

  /// Each new token Firebase issues for this phone.
  final Stream<String> tokenRefreshed;

  /// Files a token under the shop for the signed-in person.
  final Future<void> Function(String token) save;

  /// Takes a token off the shop's list.
  final Future<void> Function(String token) remove;

  /// The token this phone filed last time; empty when none.
  final Future<String> Function() lastFiled;

  /// Keeps the token on the phone for next time.
  final void Function(String token) remember;

  StreamSubscription<String>? _refreshed;
  bool _closed = false;

  /// The token on file for this phone now; null when none is.
  String? filed;

  /// Files this phone: the token kept from last time first, so a phone whose
  /// registration was taken off is back even while offline, then the token
  /// Firebase gives now, then each new one. [changed] is told each time what
  /// is on file changes.
  Future<void> start({void Function()? changed}) async {
    final kept = await lastFiled();
    if (_closed) return;
    // An Installation ID kept by the older app is left alone: sent to, it
    // comes back "not registered".
    if (isRegistrationToken(kept)) {
      try {
        await save(kept);
        filed = kept;
        changed?.call();
      } catch (_) {
        // Offline: filed below, or next time the app starts.
      }
    }
    _refreshed = tokenRefreshed.listen((fresh) => _file(fresh, changed));
    String? now;
    try {
      now = await currentToken();
    } catch (_) {
      // No token just now (offline, or Google Play services busy): the one
      // kept stays on file, and the next start asks again.
    }
    if (now != null) await _file(now, changed);
  }

  Future<void> _file(String fresh, void Function()? changed) async {
    if (_closed || fresh.isEmpty || fresh == filed) return;
    final old = filed;
    try {
      await save(fresh);
      filed = fresh;
      remember(fresh);
      if (old != null) await remove(old);
    } catch (_) {
      // Filed next time the app starts.
    }
    changed?.call();
  }

  /// Sign-out: nothing more is filed for the person who left.
  Future<void> close() async {
    _closed = true;
    await _refreshed?.cancel();
    _refreshed = null;
  }
}
