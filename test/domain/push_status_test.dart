import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/reminders/push_status.dart';

void main() {
  final now = DateTime(2026, 12, 4, 10);

  test(
    'push is live only when this phone is registered and the server has sent',
    () {
      expect(
        pushIsLive(
          registered: true,
          serverLastSentAt: now.subtract(const Duration(days: 2)),
          now: now,
        ),
        isTrue,
      );
      expect(
        pushIsLive(registered: false, serverLastSentAt: now, now: now),
        isFalse,
      );
      expect(
        pushIsLive(registered: true, serverLastSentAt: null, now: now),
        isFalse,
      );
    },
  );

  test('a server quiet for too long is no longer trusted', () {
    expect(
      pushIsLive(
        registered: true,
        serverLastSentAt: now.subtract(kPushTrust),
        now: now,
      ),
      isTrue,
    );
    expect(
      pushIsLive(
        registered: true,
        serverLastSentAt: now.subtract(kPushTrust + const Duration(days: 1)),
        now: now,
      ),
      isFalse,
    );
  });

  test('a time in the future (clock gone wrong) is not trusted', () {
    expect(
      pushIsLive(
        registered: true,
        serverLastSentAt: now.add(const Duration(hours: 1)),
        now: now,
      ),
      isFalse,
    );
  });
}
