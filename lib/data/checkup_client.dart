/// ASKING THE CHECKUP SERVER
///
/// The checkup lives in its own Firebase project, where staff are never
/// signed in. So this does not use `FirebaseFunctions` (that would ask the
/// shop's project): each call is a plain POST that carries the staff
/// member's own login token, which the server checks.
///
/// The token and the code are never logged.
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/checkup/checkup.dart';

/// Why a call failed. [message] is the server's own words for staff; it is
/// empty when there was no answer, and the screen says that in its language.
class CheckupException implements Exception {
  const CheckupException(this.status, [this.message = '']);

  /// No usable answer: most likely no internet just now.
  static const unreachable = CheckupException('UNREACHABLE');

  /// Nobody is signed in on this phone.
  static const signedOut = CheckupException('UNAUTHENTICATED');

  final String status;
  final String message;

  /// Worth asking again by itself, as the code screen does while it waits.
  bool get passing =>
      status == 'UNREACHABLE' ||
      status == 'UNAVAILABLE' ||
      status == 'INTERNAL';

  @override
  String toString() => 'CheckupException($status)';
}

class CheckupClient {
  CheckupClient({
    required this.idToken,
    http.Client? client,
    this.timeout = const Duration(seconds: 20),
  }) : _http = client ?? http.Client();

  static const _base =
      'https://asia-south1-fm-device-checkup.cloudfunctions.net';

  /// The signed-in person's token, asked for on every call: it runs out
  /// after an hour. Null when nobody is signed in.
  final Future<String?> Function() idToken;
  final Duration timeout;
  final http.Client _http;

  /// Starts a checkup and gives the code to type on the laptop. [label] is
  /// shown there: never put a phone number or an IMEI in it.
  Future<CheckupTicket> start({
    required String shopId,
    required CheckupPurpose purpose,
    String label = '',
  }) async {
    final answer = await _call('createCheckupSession', {
      'shopId': shopId,
      'purpose': purpose.name,
      if (label.trim().isNotEmpty) 'label': label.trim(),
    });
    return CheckupTicket.tryParse(answer) ??
        (throw const CheckupException('INTERNAL'));
  }

  /// How the checkup stands now.
  Future<CheckupSession> read(String sessionId) async {
    final answer = await _call('getCheckupSession', {'sessionId': sessionId});
    return CheckupSession.tryParse(answer) ??
        (throw const CheckupException('INTERNAL'));
  }

  Future<Object?> _call(String function, Map<String, Object?> data) async {
    final http.Response response;
    try {
      final token = await idToken().timeout(timeout);
      if (token == null) throw CheckupException.signedOut;
      response = await _http
          .post(
            Uri.parse('$_base/$function'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'data': {...data, 'idToken': token},
            }),
          )
          .timeout(timeout);
    } on CheckupException {
      rethrow;
    } catch (_) {
      throw CheckupException.unreachable;
    }

    Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      // A shop Wi-Fi sign-in page, or a proxy's own error page.
      throw CheckupException.unreachable;
    }
    final map = body is Map ? body : const {};
    if (response.statusCode == 200 && map.containsKey('result')) {
      return map['result'];
    }
    final error = map['error'];
    throw CheckupException(
      error is Map ? '${error['status'] ?? 'INTERNAL'}' : 'INTERNAL',
      error is Map ? '${error['message'] ?? ''}' : '',
    );
  }

  void close() => _http.close();
}
