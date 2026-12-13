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
import 'push_registrar.dart';

/// This phone's push registration: its token is kept in
/// `shops/{shop}/pushTokens/{token}` while somebody is signed in, and removed
/// on sign-out so the next person on the phone does not get their news.
class PushMessaging extends ChangeNotifier {
  String _shopId = '';
  String _uid = '';
  String? _token;
  DateTime? _serverLastSentAt;

  PushRegistrar? _registrar;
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
    if (_shopId == shopId && _uid == uid && _registrar != null) return;
    await stop();
    _shopId = shopId;
    _uid = uid;
    try {
      final messaging = FirebaseMessaging.instance;
      final allowed = await messaging.requestPermission();
      if (allowed.authorizationStatus == AuthorizationStatus.denied) return;
      // The registration token, not the Installation ID: see
      // push_registrar.dart for why. Not awaited, so a phone that is slow
      // to get its token still opens tapped notifications at once.
      final registrar = PushRegistrar(
        // ignore: deprecated_member_use
        currentToken: messaging.getToken,
        // ignore: deprecated_member_use
        tokenRefreshed: messaging.onTokenRefresh,
        save: _save,
        remove: (token) => _ref(token).delete(),
        lastFiled: _lastFiled,
        remember: _remember,
      );
      _registrar = registrar;
      unawaited(
        registrar.start(
          changed: () {
            if (_registrar != registrar) return;
            _token = registrar.filed;
            notifyListeners();
          },
        ),
      );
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

  /// The token this phone last filed; empty when none. (Kept under its old
  /// name: an older app kept its Installation ID here.)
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
    await _registrar?.close();
    _registrar = null;
    await _foreground?.cancel();
    await _opened?.cancel();
    await _status?.cancel();
    _foreground = _opened = _status = null;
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
