/// THE LAPTOP CHECKS UNDER WAY
///
/// Nobody waits for the laptop (owner, 2026-12-17): staff go on with the
/// form, or keep it as a draft and do other work. So a check does not belong
/// to the form that started it. It is kept here, by the form's draft key,
/// and asked about until the laptop has sent its result; the form, the
/// Drafts page and the "phone is read" message all look here.
///
/// In memory only. A draft remembers its check's id, so a check is picked up
/// again ([resume]) after the app was closed. The six-digit code is not
/// written anywhere: a check whose code was never typed needs a new one.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/checkup_client.dart';
import '../domain/checkup/checkup.dart';

/// Where the laptop check of a form stands, as the form and its draft keep it.
enum LaptopStand { none, waiting, read, skipped, expired, failed }

enum LaptopStage {
  /// Asking the server for a code.
  asking,

  /// The code is waiting to be typed.
  code,

  /// The laptop has it and is reading the phone.
  reading,

  read,

  /// Nobody typed the code in time.
  expired,

  failed,
}

class LaptopCheck {
  LaptopCheck._(this.key);

  final String key;
  LaptopStage stage = LaptopStage.asking;
  String sessionId = '';

  /// "482 913", while it can be typed.
  String code = '';

  /// By this phone's own clock, which may not agree with the server's.
  DateTime? codeEnds;
  DateTime? _readingSince;
  CheckupResult? result;
  CheckupException? error;

  bool get pending =>
      stage == LaptopStage.asking ||
      stage == LaptopStage.code ||
      stage == LaptopStage.reading;

  LaptopStand get stand => switch (stage) {
    LaptopStage.read => LaptopStand.read,
    LaptopStage.expired => LaptopStand.expired,
    LaptopStage.failed => LaptopStand.failed,
    _ => LaptopStand.waiting,
  };
}

class CheckupWatch extends ChangeNotifier {
  /// With no [client] (no Firebase, a tour, a test) there is no laptop
  /// check, and the forms are as they were without one.
  CheckupWatch({this.client, this.now = DateTime.now});

  final CheckupClient? client;
  final DateTime Function() now;

  bool get available => client != null;

  static const every = Duration(seconds: 3);

  /// The server's own limits: a code lives 15 minutes, and a laptop that
  /// took one has 30 to send the result.
  static const codeLife = Duration(minutes: 15);
  static const readingLife = Duration(minutes: 31);

  final _checks = <String, LaptopCheck>{};
  final _open = <String>{};
  Timer? _timer;
  bool _asking = false;
  bool _gone = false;

  LaptopCheck? of(String key) => _checks[key];

  /// The key of a phone that was read while its form was closed.
  final notice = ValueNotifier<String?>(null);

  /// The form for [key] is on screen: it needs no message.
  void attend(String key) {
    _open.add(key);
    // Not during the build that opens the form.
    scheduleMicrotask(() {
      if (!_gone && notice.value == key) notice.value = null;
    });
  }

  void leave(String key) => _open.remove(key);

  /// Asks for a code. [label] is shown on the laptop: never a phone number.
  Future<void> start(
    String key, {
    required String shopId,
    String label = '',
    CheckupPurpose purpose = CheckupPurpose.repair,
  }) async {
    final client = this.client;
    if (client == null) return;
    final check = _checks[key] = LaptopCheck._(key);
    notifyListeners();
    try {
      final ticket = await client.start(
        shopId: shopId,
        purpose: purpose,
        label: label,
      );
      if (!_still(check)) return;
      check
        ..sessionId = ticket.sessionId
        ..code = ticket.spacedCode
        ..codeEnds = now().add(codeLife)
        ..stage = LaptopStage.code;
      _run();
    } on CheckupException catch (e) {
      if (!_still(check)) return;
      check
        ..stage = LaptopStage.failed
        ..error = e;
    }
    notifyListeners();
  }

  /// Goes on with a check a draft remembers.
  void resume(String key, String sessionId) {
    if (client == null || sessionId.isEmpty || _checks.containsKey(key)) {
      return;
    }
    _checks[key] = LaptopCheck._(key)
      ..sessionId = sessionId
      ..stage = LaptopStage.reading
      .._readingSince = now();
    _run();
    unawaited(_ask());
  }

  /// Skipped, saved or thrown away: nothing more is asked about it.
  void stop(String key) {
    if (_checks.remove(key) == null) return;
    if (notice.value == key) notice.value = null;
    _rest();
    notifyListeners();
  }

  bool _still(LaptopCheck c) => !_gone && identical(_checks[c.key], c);

  Iterable<LaptopCheck> get _waiting => _checks.values.where(
    (c) => c.stage == LaptopStage.code || c.stage == LaptopStage.reading,
  );

  void _run() => _timer ??= Timer.periodic(every, (_) => _ask());

  void _rest() {
    if (_waiting.isNotEmpty) return;
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _ask() async {
    // A slow answer is waited for, not asked again on top.
    if (_asking) return;
    _asking = true;
    try {
      for (final c in _waiting.toList()) {
        await _askOne(c);
      }
    } finally {
      _asking = false;
      if (!_gone) _rest();
    }
  }

  Future<void> _askOne(LaptopCheck c) async {
    CheckupSession? session;
    CheckupException? error;
    try {
      session = await client!.read(c.sessionId);
    } on CheckupException catch (e) {
      error = e;
    }
    if (!_still(c)) return;
    final at = now();
    final before = c.stage;
    if (error != null) {
      if (!error.passing) {
        c
          ..stage = LaptopStage.failed
          ..error = error;
      }
    } else if (session!.stage == CheckupStage.submitted) {
      final result = session.result;
      c
        ..result = result
        ..stage = result == null ? LaptopStage.failed : LaptopStage.read;
    } else if (session.stage == CheckupStage.claimed) {
      c
        ..stage = LaptopStage.reading
        .._readingSince ??= at;
    } else if (c.code.isEmpty) {
      // Picked up again after the app was closed: the code went with it.
      c.stage = LaptopStage.expired;
    }
    final ends = c.codeEnds;
    if (c.stage == LaptopStage.code && ends != null) {
      // No answer just now: the laptop may have taken it in time.
      final last = error == null ? ends : ends.add(const Duration(minutes: 2));
      if (!at.isBefore(last)) c.stage = LaptopStage.expired;
    }
    final since = c._readingSince;
    if (c.stage == LaptopStage.reading &&
        since != null &&
        at.difference(since) > readingLife) {
      c.stage = LaptopStage.failed;
    }
    if (c.stage == before) return;
    if (c.stage == LaptopStage.read && !_open.contains(c.key)) {
      notice.value = c.key;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    _timer?.cancel();
    client?.close();
    notice.dispose();
    super.dispose();
  }
}
