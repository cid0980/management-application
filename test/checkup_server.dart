// A stand-in for the checkup server: codes, then whatever [stage] says.
import 'dart:convert';

import 'package:fm_shop/app/checkup_watch.dart';
import 'package:fm_shop/data/checkup_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class CheckupServer {
  String stage = 'open';
  String? refuses;
  bool offline = false;
  var started = 0;
  var asked = 0;
  final sent = <Map<String, Object?>>[];
  DateTime time = DateTime(2026, 12, 17, 10);
  List<Object?> findings = [
    f('model_name', 'Samsung Galaxy A16 5G'),
    f('ram', '4 GB'),
    f('storage', '128 GB'),
    f('imei_1', '356789104321987'),
    f('serial_number', 'R5CX12ABCDE'),
    {...f('google_account', 'r***@gmail.com'), 'status': 'fail'},
  ];

  static Map<String, Object?> f(String key, String value) => {
    'key': key,
    'status': 'info',
    'value': value,
    'blocking': key == 'google_account',
  };

  late final watch = CheckupWatch(
    now: () => time,
    client: CheckupClient(
      idToken: () async => 'token',
      client: MockClient((request) async {
        if (offline) throw http.ClientException('no internet');
        final data = (jsonDecode(request.body) as Map)['data'] as Map;
        if (refuses case final status?) {
          return http.Response(
            jsonEncode({
              'error': {'status': status, 'message': 'for a developer'},
            }),
            400,
          );
        }
        if (request.url.path.endsWith('createCheckupSession')) {
          started++;
          sent.add(Map<String, Object?>.from(data)..remove('idToken'));
          return _ok({
            'sessionId': 's$started',
            'code': '482913',
            'expiresAt': time.millisecondsSinceEpoch + 900000,
          });
        }
        asked++;
        return _ok({
          'sessionId': data['sessionId'],
          'status': stage,
          'client': {'hostname': 'COUNTER-1'},
          'result': stage == 'submitted'
              ? {
                  'platform': 'android',
                  'verdict': {'code': 'blocked', 'text': 'Do not buy.'},
                  'findings': findings,
                }
              : null,
        });
      }),
    ),
  );

  static http.Response _ok(Object? result) =>
      http.Response(jsonEncode({'result': result}), 200);
}
