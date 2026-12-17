import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/checkup/checkup.dart';
import 'package:fm_shop/domain/inventory/condition_grade.dart';

Map<String, Object?> finding(
  String key,
  String status, {
  Object? value,
  bool blocking = false,
}) => {
  'key': key,
  'label': key,
  'status': status,
  'value': value,
  'blocking': blocking,
};

CheckupResult result(
  List<Object?> findings, {
  String platform = 'ios',
  Object? verdict = const {'code': 'clear', 'text': 'Fine.'},
}) => CheckupResult.fromMap({
  'platform': platform,
  'verdict': verdict,
  'findings': findings,
});

final iphone = [
  finding('model_name', 'info', value: 'iPhone 11'),
  finding('serial_number', 'info', value: 'F4GZK1ABCD12'),
  finding('imei_1', 'info', value: '356789104321987'),
  finding('battery_health', 'warn', value: '98%'),
  finding('storage', 'info', value: '128 GB'),
  finding('ram', 'info', value: '4 GB'),
  finding('find_my', 'pass', value: 'OFF', blocking: true),
];

void main() {
  group('reading a result', () {
    test('a verdict or status this app does not know is never a pass', () {
      final r = result(
        [finding('find_my', 'brand-new', blocking: true)],
        verdict: {'code': 'brand-new'},
      );
      expect(r.verdict, CheckupVerdict.check);
      expect(r.finding('find_my')!.status, FindingStatus.unknown);
      expect(r.unreadLocks.single.key, 'find_my');
      expect(r.locks, isEmpty);
    });

    test('broken findings are skipped, the rest are kept', () {
      final r = result([null, 'x', <String, Object?>{}, ...iphone]);
      expect(r.findings, hasLength(iphone.length));
    });

    test('only a failed lock check is a lock', () {
      final r = result([
        finding('google_account', 'fail', blocking: true),
        finding('root', 'fail'),
        finding('device_owner', 'pass', blocking: true),
      ], platform: 'android');
      expect(r.locks.map((f) => f.key), ['google_account']);
    });
  });

  group('the code', () {
    final at = DateTime(2026, 12, 16, 10);
    CheckupSession session(String status) => CheckupSession.tryParse({
      'sessionId': 's1',
      'status': status,
      'codeExpiresAt': at.millisecondsSinceEpoch,
      'client': status == 'open' ? null : {'hostname': 'COUNTER-1'},
      'result': null,
    })!;

    test('is shown three and three', () {
      final t = CheckupTicket.tryParse({
        'sessionId': 's1',
        'code': '082913',
        'expiresAt': at.millisecondsSinceEpoch,
      })!;
      expect(t.spacedCode, '082 913');
      expect(t.expiresAt, at);
    });

    test('expires at its time, but not once a laptop has taken it', () {
      final before = at.subtract(const Duration(seconds: 1));
      expect(session('open').codeExpired(before), isFalse);
      expect(session('open').codeExpired(at), isTrue);
      expect(session('claimed').codeExpired(at), isFalse);
      expect(session('claimed').laptop, 'COUNTER-1');
    });
  });

  group('filling the buy form', () {
    test('an iPhone fills the empty boxes in the shop\'s spelling', () {
      final fill = planBuyFill(result(iphone), shopBrands: ['APPLE']);
      expect(fill.fields, {
        'brand': 'APPLE',
        'model': 'iPhone 11',
        'ram': '4GB',
        'rom': '128GB',
        'imei': '356789104321987',
        'serial': 'F4GZK1ABCD12',
        'batteryHealth': '98',
      });
      expect(fill.measured, fill.fields.keys.toSet());
      expect(fill.differs, isEmpty);
    });

    test('a typed value is never replaced; a different one is named', () {
      final fill = planBuyFill(
        result(iphone),
        current: {
          'imei': '111111111111111',
          'rom': '128 gb',
          'batteryHealth': '98%',
        },
      );
      expect(fill.fields.keys, isNot(contains('imei')));
      expect(fill.differs, {'imei': '356789104321987'});
      expect(fill.measured, containsAll(['rom', 'batteryHealth']));
      expect(fill.measured, isNot(contains('imei')));
    });

    test('what the phone would not say is left empty', () {
      final fill = planBuyFill(
        result([
          finding('model_name', 'info', value: 'Samsung Galaxy A16 5G'),
          finding('imei_1', 'unknown', value: 'not readable'),
          finding('battery_health', 'unknown'),
        ], platform: 'android'),
      );
      expect(fill.fields, {'brand': 'Samsung', 'model': 'Galaxy A16 5G'});
      expect(fill.askStaff, isEmpty);
      expect(fill.answers, isEmpty);
    });

    test('a part code is not offered as a model', () {
      final fill = planBuyFill(
        result([finding('model_name', 'info', value: 'iPhone99,1')]),
      );
      expect(fill.fields, {'brand': 'Apple'});
    });
  });

  group('the iCloud lock', () {
    CheckupFill fill(String status) =>
        planBuyFill(result([finding('find_my', status, blocking: true)]));
    String grade(CheckupFill f) =>
        gradeFrom(f.answers, checklist: checklistFor('Apple')).grade;

    test('ON makes the phone grade D', () {
      expect(grade(fill('fail')), kGradeD);
    });

    test('OFF passes', () {
      expect(fill('pass').answers, {'icloud_lock': true});
      expect(grade(fill('pass')), kGradeA);
    });

    test('not read, or missing, is asked of a person', () {
      for (final f in [fill('unknown'), planBuyFill(result([]))]) {
        expect(f.answers, isEmpty);
        expect(f.askStaff, {'icloud_lock'});
      }
    });
  });
}
