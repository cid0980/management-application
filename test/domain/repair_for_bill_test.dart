// A repair picked on a new sale (owner, 2026-12-24): which jobs the picker
// lists, which can go on the bill, and what a scan finds.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/sales/repair_line.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/repair_for_bill.dart';
import 'package:fm_shop/domain/service/service_order.dart';

final _now = DateTime(2026, 12, 24, 12);

ServiceOrder _job(
  String id, {
  String status = 'Ready',
  String imei = '',
  String saleId = '',
  String stock = '',
  int day = 20,
  DateTime? promised,
}) => ServiceOrder(
  id: id,
  orderNumber: 'SO-$id',
  customerName: 'Ravi',
  customerPhone: '9444400001',
  brand: 'Xiaomi',
  model: '9 Power',
  imei: imei,
  status: status,
  saleId: saleId,
  stockDeviceId: stock,
  receivedAt: DateTime(2026, 12, day),
  createdAt: DateTime(2026, 12, day),
  expectedCompletionAt: promised ?? DateTime(2026, 12, 30),
);

void main() {
  final jobs = [
    _job('ready', day: 21),
    _job('bench', status: 'In Progress', day: 23),
    _job('done', status: 'Completed', day: 22),
    _job('shop', stock: 'phone-1', day: 22),
    _job(
      'late',
      status: 'Received',
      day: 10,
      promised: DateTime(2026, 12, 20),
    ),
  ];

  test('lists only jobs still in the shop, never the shop\'s own phone, '
      'newest first', () {
    final rows = repairsForBill(jobs, now: _now);
    expect(rows.map((o) => o.id), ['bench', 'ready', 'late']);
  });

  test('the filters: Ready, a status, Late; the counts match', () {
    expect(repairsForBill(jobs, tab: 'Ready', now: _now).map((o) => o.id), [
      'ready',
    ]);
    expect(
      repairsForBill(jobs, tab: 'In Progress', now: _now).map((o) => o.id),
      ['bench'],
    );
    expect(repairsForBill(jobs, tab: 'Overdue', now: _now).map((o) => o.id), [
      'late',
    ]);
    final counts = billRepairCounts(jobs, now: _now);
    expect(counts['Open'], 3);
    expect(counts['Ready'], 1);
    expect(counts['Overdue'], 1);
    expect(kBillRepairTabs, isNot(contains('Completed')));
  });

  test('the search finds a job by its number', () {
    expect(
      repairsForBill(jobs, query: 'SO-bench', now: _now).map((o) => o.id),
      ['bench'],
    );
  });

  test('a job can go on one bill only', () {
    expect(repairBillBlock(_job('a')), isNull);
    expect(
      repairBillBlock(_job('a', status: 'Completed')),
      RepairBillBlock.closed,
    );
    expect(
      repairBillBlock(_job('a', saleId: 'bill-9')),
      RepairBillBlock.onAnotherBill,
    );
    expect(
      repairBillBlock(_job('a'), onThisBill: {'a'}),
      RepairBillBlock.onThisBill,
    );
    expect(
      repairBillBlock(_job('a'), waiting: {'a'}),
      RepairBillBlock.billWaiting,
    );
    expect(
      repairBillBlock(_job('a', stock: 'p')),
      RepairBillBlock.shopStock,
    );
  });

  group('a scan', () {
    final scanned = [
      _job('old', status: 'Completed', imei: '354879104523681', day: 1),
      _job('open', status: 'In Progress', imei: '354879104523681', day: 20),
      _job('other', imei: '861234567890123'),
    ];

    test('the repair sticker finds its job', () {
      final found = findRepairForBill(
        '26042',
        scanned,
        labelRecordId: 'other',
      );
      expect((found as RepairScanFound).order.id, 'other');
    });

    test('the job number finds its job, any case', () {
      final found = findRepairForBill('so-other', scanned);
      expect((found as RepairScanFound).order.id, 'other');
    });

    test('the phone\'s IMEI finds the job still in the shop first', () {
      final found = findRepairForBill('354879104523681', scanned);
      expect((found as RepairScanFound).order.id, 'open');
    });

    test('a handed-back job is still found, to say so', () {
      final found = findRepairForBill('354879104523681', [scanned.first]);
      expect((found as RepairScanFound).order.id, 'old');
    });

    test('nothing answers: said with the code', () {
      final found = findRepairForBill('ABC-1', scanned);
      expect((found as RepairScanNothing).code, 'ABC-1');
    });
  });

  group('the visit\'s other phones on one bill (flow review 15)', () {
    ServiceOrder inVisit(
      String id, {
      String status = 'Ready',
      String saleId = '',
    }) => _job(id, status: status, saleId: saleId).copyWith(visitId: 'v');
    final visit = [
      inVisit('v'),
      inVisit('two'),
      inVisit('bench', status: 'In Progress'),
      inVisit('gone', status: 'Completed'),
      inVisit('billed', saleId: 'sale-1'),
      inVisit('kept'),
      _job('alone'),
    ];

    test('the other Ready phones of the visit, on no bill', () {
      final rows = visitReadyForBill(visit.first, visit, held: {'kept'});
      expect(rows.map((o) => o.id), ['two']);
    });

    test('one on a kept or waiting bill is left out; the job itself is '
        'never offered', () {
      final all = visitReadyForBill(visit[1], visit);
      expect(all.map((o) => o.id).toSet(), {'v', 'kept'});
      final held = visitReadyForBill(visit[1], visit, held: {'kept'});
      expect(held.map((o) => o.id), ['v']);
    });

    test('a phone that came in alone has no visit to offer', () {
      expect(visitReadyForBill(_job('alone'), visit), isEmpty);
    });

    test('the jobs held by bills not finished: kept or waiting, not done or '
        'cancelled, and not the bill being made', () {
      SaleItem line(String id) => SaleItem(
        description: 'Repair $id',
        unitPrice: 100,
        source: LineSource.repair,
        recordId: id,
      );
      final sales = [
        Sale(id: 'k', items: [line('kept')]),
        Sale(
          id: 'w',
          items: [line('waiting')],
          pendingCompletion: true,
        ),
        Sale(id: 'd', items: [line('done')], status: SaleStatus.completed),
        Sale(id: 'c', items: [line('off')], status: SaleStatus.cancelled),
        Sale(id: 'me', items: [line('mine')]),
      ];
      expect(repairsOnOpenBills(sales, except: 'me'), {'kept', 'waiting'});
    });
  });
}
