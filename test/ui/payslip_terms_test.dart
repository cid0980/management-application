// Payslips for the whole team read each person's punches with their own
// hours, and say what they are in the shop.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/attendance/salary_repository.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/salary.dart';
import 'package:fm_shop/domain/shops/membership.dart';
import 'package:fm_shop/ui/screens/attendance/attendance_screens.dart';

void main() {
  test('each slip uses the person\'s own punch-out time and role', () {
    final day = DateTime(2026, 11, 2);
    final punches = [
      Punch(
        id: 'a',
        uid: 'ravi',
        kind: PunchKind.pin,
        at: day.add(const Duration(hours: 10)),
      ),
      Punch(
        id: 'b',
        uid: 'ravi',
        kind: PunchKind.pout,
        at: day.add(const Duration(hours: 20)),
      ),
    ];
    final salary = InMemorySalaryStore(
      rates: const {
        'ravi': PayRate(
          uid: 'ravi',
          basis: PayBasis.daily,
          rate: 800,
          endsAt: '18:00',
          overtimePerHour: 100,
        ),
      },
    );
    final slips = payslipsFor(
      members: [
        ShopMember(
          uid: 'ravi',
          role: ShopRole.staff,
          name: 'Ravi',
          addedAt: DateTime(2026, 10, 1),
        ),
      ],
      salary: salary,
      punches: punches,
      // The shop closes at 20:00: no overtime by the shop's hours.
      rules: const AttendanceRules(opensAt: '10:00', closesAt: '20:00'),
      year: 2026,
      month: 11,
      now: DateTime(2026, 12, 5),
    );
    final slip = slips.single;
    expect(slip.role, 'Staff');
    expect(slip.month.overtimeHours, 2);
    expect(slip.month.overtimePay, 200);
    expect(slip.month.rules['closesAt'], '18:00');
  });
}
