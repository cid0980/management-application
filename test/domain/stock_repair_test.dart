// The shop's own phone repaired as a job in Repairs: the battery taken from
// stock, the material and the outside labour on that job went into the phone,
// so they are part of what the phone cost. "Repair done" asked for the cost
// with an empty box, so they were left off and the phone's margin, and the
// month's profit when it sold, were too high by that much.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/common/dates.dart';
import 'package:fm_shop/domain/inventory/purchase_costing.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/inventory/stock_repair.dart';
import 'package:fm_shop/domain/reports/position.dart';
import 'package:fm_shop/domain/service/service_order.dart';

const _phone = SecondHandDevice(
  id: 'sh-1',
  brand: 'Redmi',
  model: 'Note 12',
  status: 'repairing',
  purchasePrice: 6000,
  askingPrice: 9000,
);

ServiceOrder _job(String id, DateTime at) => ServiceOrder(
  id: id,
  orderNumber: 'SO-$id',
  stockDeviceId: 'sh-1',
  status: 'Completed',
  receivedAt: at,
  completedAt: at,
  rawMaterialCost: 50,
  outsideLabourCost: 300,
  partsUsed: [
    PartUse(
      productId: 'p-1',
      name: 'Display',
      quantity: 1,
      unitCost: 1400,
      at: at,
    ),
  ],
);

void main() {
  test('the job\'s parts, material and labour go on the phone', () {
    final line = jobRepairCost(_job('a', DateTime(2026, 12, 1)))!;
    expect(line.amount, 1750);
    expect(line.job, 'a');
    expect(line.description, contains('SO-a'));
    expect(line.description, contains('Display'));
    // Kept on the phone's record.
    expect(RepairCost.fromMap(line.toMap()).job, 'a');
  });

  test('a job that cost nothing adds nothing', () {
    expect(jobRepairCost(ServiceOrder(id: 'z', stockDeviceId: 'sh-1')), isNull);
  });

  test('its newest job, and only until its cost is on the phone', () {
    final older = _job('old', DateTime(2026, 11, 1));
    final newer = _job('new', DateTime(2026, 12, 1));
    final other = ServiceOrder(id: 'x', stockDeviceId: 'sh-9');
    expect(jobNotYetCosted(_phone, [older, newer, other])!.id, 'new');
    final costed = _phone.copyWith(repairs: [jobRepairCost(newer)!]);
    expect(jobNotYetCosted(costed, [older, newer, other]), isNull);
    expect(jobNotYetCosted(_phone, [other]), isNull);
  });

  test('"no payment record" does not list the job\'s cost twice', () {
    // The job's material and unpaid labour are listed on the job; its stock
    // parts were paid for through purchases. On the phone it is a cost for
    // the margin, not a second unrecorded payment.
    final job = _job('a', DateTime(2026, 12, 1));
    final phone = _phone.copyWith(
      purchasedAt: DateTime(2026, 12, 1),
      repairs: [
        jobRepairCost(job)!,
        const RepairCost(description: 'Back glass', amount: 200),
      ],
    );
    final p = moneyPosition(
      range: DateRange(DateTime(2026, 12, 1), DateTime(2026, 12, 31)),
      sales: const [],
      orders: [job],
      stock: [phone],
      customers: const [],
      suppliers: const [],
    );
    expect(p.phoneCosts.amount, 200);
    expect(p.repairRawMaterial.amount, 50);
  });
}
