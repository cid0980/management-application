import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/sales/due_payments.dart';

void main() {
  test('what is owed is split by how long it has waited', () {
    final now = DateTime(2026, 12, 30, 12);
    DateTime ago(int days) => now.subtract(Duration(days: days));
    final ages = duesByAge([
      (1, ago(0)),
      (2, ago(7)),
      (4, ago(8)),
      (8, ago(30)),
      (16, ago(31)),
      (32, null),
    ], now);
    expect(ages.week, 35);
    expect(ages.month, 12);
    expect(ages.older, 16);
  });
}
