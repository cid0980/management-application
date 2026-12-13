import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/common/dates.dart';
import '../../domain/reminders/push_status.dart';
import '../firestore_paths.dart';

/// This phone's push registration: its token is kept in
/// `shops/{shop}/pushTokens/{token}` while somebody is signed in, and removed
/// on sign-out so the next person on the phone does not get their news.
class PushMessaging extends ChangeNotifier {
  String _shopId = '';
  String _uid = '';
  String? _token;
  DateTime? _serverLastSentAt;

  StreamSubscription<String>? _refresh;
  StreamSubscription<RemoteMessage>? _foreground;
  StreamSubscription<RemoteMessage>? _opened;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _status;

  /// When the shop's server last sent a message (null: never, or not read).
  DateTime? get serverLastSentAt => _serverLastSentAt;

  /// A test sets what the phone would have learned.
  @visibleForTesting
  void debugSet({String? token, DateTime? lastSentAt}) {
    _token = token;
    _serverLastSentAt = lastSentAt;
    notifyListeners();
  }

  /// Whether this phone has a token on file for the signed-in person.
  bool get registered => _token != null;

  /// Whether push covers this phone's team news, so the phone's own copy
  /// can stay quiet (see push_status.dart).
  bool get active => pushIsLive(
    registered: registered,
    serverLastSentAt: _serverLastSentAt,
    now: DateTime.now(),
  );

  bool get _supported =>
      !kIsWeb && Platform.isAndroid && Firebase.apps.isNotEmpty;

  /// Once per sign-in. [onOpen] gets the page a tapped notification opens;
  /// [show] draws one that arrives while the app is open (the system shows
  /// none then).
  Future<void> start({
    required String shopId,
    required String uid,
    required void Function(String route) onOpen,
    required Future<void> Function(String title, String body, String route)
    show,
  }) async {
    if (!_supported || shopId.isEmpty || uid.isEmpty) return;
    if (_shopId == shopId && _uid == uid && _refresh != null) return;
    await stop();
    _shopId = shopId;
    _uid = uid;
    try {
      final messaging = FirebaseMessaging.instance;
      final allowed = await messaging.requestPermission();
      if (allowed.authorizationStatus == AuthorizationStatus.denied) return;
      // The last ID this phone filed is filed again first. The server used
      // to delete these by mistake (it sent them as old-style tokens, FCM
      // refused, and it took that for a dead phone), and the plugin reports
      // an ID only when it registers, which may not be on every start.
      final known = await _lastFiled();
      if (known.isNotEmpty) {
        try {
          await _save(known);
          _token = known;
        } catch (_) {
          // Offline: onRegistered below files it when it comes.
        }
      }
      // The phone's token arrives here — the first time, and again whenever
      // Firebase issues a new one. Each is filed under this shop, and the one
      // it replaces is taken off.
      _refresh = messaging.onRegistered.listen((fresh) async {
        if (fresh.isEmpty || fresh == _token) return;
        final old = _token;
        try {
          await _save(fresh);
          _token = fresh;
          _remember(fresh);
          if (old != null) await _ref(old).delete();
        } catch (_) {
          // Filed next time the app starts.
        }
        notifyListeners();
      });
      await messaging.register();
      _foreground = FirebaseMessaging.onMessage.listen((m) {
        final n = m.notification;
        if (n == null) return;
        unawaited(
          show(n.title ?? '', n.body ?? '', (m.data['route'] ?? '').toString()),
        );
      });
      _opened = FirebaseMessaging.onMessageOpenedApp.listen((m) {
        final route = (m.data['route'] ?? '').toString();
        if (route.isNotEmpty) onOpen(route);
      });
      final launch = await messaging.getInitialMessage();
      final route = (launch?.data['route'] ?? '').toString();
      if (route.isNotEmpty) onOpen(route);
      _status = FirebaseFirestore.instance
          .doc('$kShopsCollection/$shopId/$kPushStatus/server')
          .snapshots()
          .listen((s) {
            _serverLastSentAt = normalizeDate(s.data()?['lastSentAt']);
            notifyListeners();
          }, onError: (_) {});
      notifyListeners();
    } catch (_) {
      // No push on this phone: the app works, and still tells people
      // itself while it is open.
      _token = null;
    }
  }

  static const _filedKey = 'push.filedId';

  /// The installation ID this phone last filed; empty when none.
  Future<String> _lastFiled() async {
    try {
      return (await SharedPreferencesAsync().getString(_filedKey)) ?? '';
    } catch (_) {
      return '';
    }
  }

  void _remember(String id) {
    try {
      SharedPreferencesAsync().setString(_filedKey, id).ignore();
    } catch (_) {
      // Filed again when the plugin next reports it.
    }
  }

  DocumentReference<Map<String, dynamic>> _ref(String token) =>
      FirebaseFirestore.instance
          .collection(kShopsCollection)
          .doc(_shopId)
          .collection(kPushTokens)
          .doc(token);

  Future<void> _save(String token) => _ref(token).set({
    'token': token,
    'uid': _uid,
    'platform': 'android',
    'updatedAt': FieldValue.serverTimestamp(),
  });

  /// Sign-out: this phone stops hearing this person's news.
  Future<void> stop() async {
    await _refresh?.cancel();
    await _foreground?.cancel();
    await _opened?.cancel();
    await _status?.cancel();
    _refresh = _foreground = _opened = _status = null;
    final token = _token;
    final shop = _shopId;
    _token = null;
    _serverLastSentAt = null;
    if (token != null && shop.isNotEmpty) {
      try {
        await _ref(token).delete();
      } catch (_) {
        // Offline: the server drops a token the phone no longer answers to.
      }
    }
    _shopId = '';
    _uid = '';
    notifyListeners();
  }
}
