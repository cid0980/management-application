// Flow review 45: a new repair's "No code" and "Can't read the IMEI" ticks
// are kept on the job, like Buy phone's "Seller has no ID".
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/service/service_order.dart';

void main() {
  test('both ticks are saved and read back', () {
    const job = ServiceOrder(
      id: 'j',
      lockType: 'PIN',
      lockCodeNotGiven: true,
      imeiNotRead: true,
    );
    final map = job.toMap();
    expect(map['lockCodeNotGiven'], isTrue);
    expect(map['imeiNotRead'], isTrue);
    final back = ServiceOrder.fromMap('j', map);
    expect(back.lockCodeNotGiven, isTrue);
    expect(back.imeiNotRead, isTrue);
  });

  test('written when false too, so an edit that types the code clears it', () {
    const job = ServiceOrder(id: 'j', lockType: 'PIN', lockValue: '1234');
    final map = job.toMap();
    expect(map['lockCodeNotGiven'], isFalse);
    expect(map['imeiNotRead'], isFalse);
  });

  test('a job from before has neither', () {
    final old = ServiceOrder.fromMap('j', const {'lockType': 'PIN'});
    expect(old.lockCodeNotGiven, isFalse);
    expect(old.imeiNotRead, isFalse);
    expect(
      old.copyWith(lockCodeNotGiven: true).lockCodeNotGiven,
      isTrue,
    );
  });
}
