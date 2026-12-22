// Each phone sold, one line: the per-phone list on the Reports page's
// profit sheet. The lines must add up to the second-hand part of the
// profit, phone for phone, so the sheet and the total never disagree.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/inventory/purchase_costing.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_state.dart';
import 'package:fm_shop/domain/reports/profit.dart';

final _day = DateTime(2026, 12, 20);
DateTime _at(int d, int h) => DateTime(2026, 12, d, h);

SecondHandDevice _phone(
  String id, {
  required num bought,
  num? sold,
  DateTime? soldAt,
  List<RepairCost> repairs = const [],
  num otherCost = 0,
}) => SecondHandDevice(
  id: id,
  brand: 'Samsung',
  model: 'Galaxy $id',
  status: sold == null ? kAvailable : kSold,
  purchasePrice: bought,
  askingPrice: (sold ?? bought) + 1000,
  repairs: repairs,
  otherCost: otherCost,
  soldPrice: sold,
  purchasedAt: _at(1, 10),
  soldAt: soldAt,
);

void main() {
  final month = DateRange(DateTime(2026, 12), DateTime(2026, 12, 31, 23, 59));
  final stock = [
    // The owner's case: bought 25,000, sold 30,000: 5,000.
    _phone('A14', bought: 25000, sold: 30000, soldAt: _at(20, 12)),
    // A repair and another cost come off: 18,000 - 15,500 = 2,500.
    _phone(
      'M31',
      bought: 15000,
      sold: 18000,
      soldAt: _at(18, 11),
      repairs: const [RepairCost(description: 'Screen', amount: 400)],
      otherCost: 100,
    ),
    // Sold at a loss.
    _phone('A05', bought: 9000, sold: 8000, soldAt: _at(10, 16)),
    // Not sold: not a line.
    _phone('S9', bought: 7000),
    // Sold last month: not this month's.
    _phone('J7', bought: 5000, sold: 6000, soldAt: DateTime(2026, 11, 30)),
  ];

  test('one line per phone sold in the period, newest sale first', () {
    final lines = phoneProfitLines(range: month, stock: stock);
    expect([for (final l in lines) l.id], ['A14', 'M31', 'A05']);
    expect(lines[0].soldFor, 30000);
    expect(lines[0].cost, 25000);
    expect(lines[0].profit, 5000);
    expect(lines[1].cost, 15500);
    expect(lines[1].profit, 2500);
    expect(lines[2].profit, -1000);
    expect(lines[0].title, 'Samsung Galaxy A14');
  });

  test('the lines add up to the profit card\'s second-hand figure', () {
    final lines = phoneProfitLines(range: month, stock: stock);
    final profit = buildProfit(
      range: month,
      sales: const [],
      orders: const [],
      stock: stock,
      expenses: const [],
    );
    expect(lines.fold<num>(0, (t, l) => t + l.profit), profit.handsets);
    expect(lines.length, profit.handsetsSold);
  });

  test('a phone listed twice is one line, as on the profit card', () {
    final twice = [...stock, stock.first];
    final lines = phoneProfitLines(range: DateRange.day(_day), stock: twice);
    expect(lines.single.id, 'A14');
  });
}
