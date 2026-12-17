import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/checkup_client.dart';
import 'package:fm_shop/domain/checkup/checkup.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<http.Request> sent;
  setUp(() => sent = []);

  CheckupClient client(
    http.Response Function() answer, {
    Future<String?> Function()? token,
  }) => CheckupClient(
    idToken: token ?? () async => 'token-1',
    client: MockClient((r) async {
      sent.add(r);
      return answer();
    }),
  );

  http.Response json(Object body, [int status = 200]) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status);

  Matcher fails(String status, [String message = '']) => throwsA(
    isA<CheckupException>()
        .having((e) => e.status, 'status', status)
        .having((e) => e.message, 'message', message),
  );

  test('starting a checkup posts to the checkup project', () async {
    final ticket = await client(
      () => json({
        'result': {'sessionId': 's1', 'code': '482913', 'expiresAt': 1000},
      }),
    ).start(shopId: 'shop', purpose: CheckupPurpose.buy, label: ' Buy ');
    expect(ticket.sessionId, 's1');
    expect(
      '${sent.single.url}',
      'https://asia-south1-fm-device-checkup.cloudfunctions.net/'
          'createCheckupSession',
    );
    expect(jsonDecode(sent.single.body), {
      'data': {
        'shopId': 'shop',
        'purpose': 'buy',
        'label': 'Buy',
        'idToken': 'token-1',
      },
    });
  });

  test('reading a finished checkup gives its result', () async {
    final session = await client(
      () => json({
        'result': {
          'sessionId': 's1',
          'status': 'submitted',
          'result': {
            'platform': 'ios',
            'verdict': {'code': 'blocked', 'text': 'Do not buy.'},
            'findings': <Object>[],
          },
        },
      }),
    ).read('s1');
    expect(session.stage, CheckupStage.submitted);
    expect(session.result!.verdict, CheckupVerdict.blocked);
  });

  test('the token is asked for on every call', () async {
    var n = 0;
    final c = client(
      () => json({
        'result': {'sessionId': 's1', 'status': 'open'},
      }),
      token: () async => 'token-${++n}',
    );
    await c.read('s1');
    await c.read('s1');
    expect(sent.last.body, contains('token-2'));
  });

  test('a refusal carries the server\'s words', () async {
    final c = client(
      () => json({
        'error': {'status': 'PERMISSION_DENIED', 'message': 'Not a member.'},
      }, 403),
    );
    await expectLater(
      c.read('s1'),
      fails('PERMISSION_DENIED', 'Not a member.'),
    );
  });

  test(
    'no internet and a page that is not ours are both "no answer"',
    () async {
      final offline = client(() => throw http.ClientException('offline'));
      await expectLater(offline.read('s1'), fails('UNREACHABLE'));
      final wifi = client(() => http.Response('<html>Sign in</html>', 200));
      await expectLater(wifi.read('s1'), fails('UNREACHABLE'));
    },
  );

  test('signed out asks nothing of the server', () async {
    final c = client(() => json({}), token: () async => null);
    await expectLater(c.read('s1'), fails('UNAUTHENTICATED'));
    expect(sent, isEmpty);
  });
}
