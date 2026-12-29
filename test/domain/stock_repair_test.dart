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

  group('costs edited on the job after Repair done (R-115)', () {
    final job = _job('a', DateTime(2026, 12, 1));
    const typed = RepairCost(description: 'Back glass', amount: 200);
    final phone = _phone.copyWith(
      repairs: [jobRepairCost(job)!, typed],
    );

    test('the job\'s line follows the new cost; the rest and the price stay',
        () {
      final more = job.copyWith(outsideLabourCost: 500);
      final updated = withJobCostUpdated(phone, more)!;
      expect(updated.repairs.map((r) => r.amount), [1950, 200]);
      expect(updated.repairs.first.job, 'a');
      expect(updated.repairs.last.description, 'Back glass');
      expect(updated.askingPrice, phone.askingPrice);
    });

    test('a job that now costs nothing takes its line off', () {
      final none = ServiceOrder(id: 'a', stockDeviceId: 'sh-1');
      final updated = withJobCostUpdated(phone, none)!;
      expect(updated.repairs.map((r) => r.description), ['Back glass']);
    });

    test('nothing changed, or no line for the job yet: nothing to save', () {
      expect(withJobCostUpdated(phone, job), isNull);
      expect(withJobCostUpdated(_phone, job), isNull);
    });
  });

  test('a job that cost nothing adds nothing', () {
    expect(jobRepairCost(ServiceOrder(id: 'z', stockDeviceId: 'sh-1')), isNull);
  });

  test('its newest job first, and each only until its cost is on the phone',
      () {
    final older = _job('old', DateTime(2026, 11, 1));
    final newer = _job('new', DateTime(2026, 12, 1));
    final other = ServiceOrder(id: 'x', stockDeviceId: 'sh-9');
    expect(jobNotYetCosted(_phone, [older, newer, other])!.id, 'new');
    expect(
      [for (final j in jobsNotYetCosted(_phone, [older, newer, other])) j.id],
      ['new', 'old'],
    );
    // Every job of the phone is looked at, not only the newest (P9): the
    // older one is still to be costed once the newer one is on it.
    final costed = _phone.copyWith(repairs: [jobRepairCost(newer)!]);
    expect(jobNotYetCosted(costed, [older, newer, other])!.id, 'old');
    final both = _phone.copyWith(
      repairs: [jobRepairCost(newer)!, jobRepairCost(older)!],
    );
    expect(jobNotYetCosted(both, [older, newer, other]), isNull);
    expect(jobsNotYetCosted(both, [older, newer, other]), isEmpty);
    expect(jobNotYetCosted(_phone, [other]), isNull);
  });

  test('the job its page shows: the open one, else the newest handed over',
      () {
    final handedOver = _job('done', DateTime(2026, 12, 5));
    final open = ServiceOrder(
      id: 'open',
      stockDeviceId: 'sh-1',
      status: 'Received',
      receivedAt: DateTime(2026, 12, 1),
    );
    final other = ServiceOrder(id: 'x', stockDeviceId: 'sh-9');
    expect(currentJobOf(_phone, [handedOver, open, other])!.id, 'open');
    expect(currentJobOf(_phone, [handedOver, other])!.id, 'done');
    expect(currentJobOf(_phone, [other]), isNull);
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
