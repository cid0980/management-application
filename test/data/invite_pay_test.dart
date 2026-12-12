import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/shops/membership.dart';

void main() {
  const waiting = PayRate(
    uid: 'invite:ravi@shop.com',
    basis: PayBasis.daily,
    rate: 700,
    startsAt: '09:00',
    endsAt: '19:00',
    halfDayHours: 5,
  );
  const ravi = ShopMember(
    uid: 'r1',
    role: ShopRole.staff,
    email: 'ravi@shop.com',
  );

  test('pay waiting on an invite becomes the joined person\'s own', () async {
    final store = InMemorySalaryStore(invitePay: {'ravi@shop.com': waiting});
    await store.applyInvitePay(const [ravi]);
    final mine = store.rates['r1']!;
    expect(mine.rate, 700);
    expect(mine.basis, PayBasis.daily);
    expect(mine.startsAt, '09:00');
    expect(mine.endsAt, '19:00');
    expect(mine.halfDayHours, 5);
    expect(store.invitePay, isEmpty);
  });

  test('pay the owner set since stands; the waiting pay is cleared', () async {
    final store = InMemorySalaryStore(
      rates: const {
        'r1': PayRate(uid: 'r1', basis: PayBasis.monthly, rate: 12000),
      },
      invitePay: const {'ravi@shop.com': waiting},
    );
    await store.applyInvitePay(const [ravi]);
    expect(store.rates['r1']!.rate, 12000);
    expect(store.invitePay, isEmpty);
  });

  test('nobody joined yet: the pay keeps waiting', () async {
    final store = InMemorySalaryStore(invitePay: {'ravi@shop.com': waiting});
    await store.applyInvitePay(const [
      ShopMember(uid: 'o1', role: ShopRole.admin, email: 'o@shop.com'),
    ]);
    expect(store.rates, isEmpty);
    expect(store.invitePay.keys, ['ravi@shop.com']);
  });

  test('waiting pay never shows as somebody\'s pay', () {
    final store = InMemorySalaryStore(invitePay: {'ravi@shop.com': waiting});
    expect(store.rates.containsKey('invite:ravi@shop.com'), isFalse);
  });
}
