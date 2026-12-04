import 'package:flutter/foundation.dart';

/// No push on this platform.
class PushMessaging extends ChangeNotifier {
  bool get active => false;
  bool get registered => false;
  Future<void> start({
    required String shopId,
    required String uid,
    required void Function(String route) onOpen,
    required Future<void> Function(String title, String body, String route)
    show,
  }) async {}
  Future<void> stop() async {}
}
