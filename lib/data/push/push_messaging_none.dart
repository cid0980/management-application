import 'package:flutter/foundation.dart';

/// No push on this platform.
class PushMessaging extends ChangeNotifier {
  bool get active => false;
  bool get registered => false;

  /// When the server last sent anything to this shop (never, here).
  DateTime? get serverLastSentAt => null;

  /// Tests set the state the Settings check reads. Nothing to set here.
  @visibleForTesting
  void debugSet({String? token, DateTime? lastSentAt}) {}

  Future<void> start({
    required String shopId,
    required String uid,
    required void Function(String route) onOpen,
    required Future<void> Function(String title, String body, String route)
    show,
  }) async {}
  Future<void> stop() async {}
}
