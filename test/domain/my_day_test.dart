import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/dashboard/my_day.dart';
import 'package:fm_shop/domain/ratings/rating.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/repair_history.dart';
import 'package:fm_shop/domain/service/service_order.dart';

void main() {
  final now = DateTime(2026, 12, 22, 17);
  final today = DateTime(2026, 12, 22, 11);
  final yesterday = DateTime(2026, 12, 21, 11);

  group('repairs done today', () {
    ServiceOrder job(
      String id, {
      String tech = 'ravi',
      List<RepairEvent> history = const [],
      String status = 'In Progress',
      DateTime? completedAt,
    }) => ServiceOrder(
      id: id,
      technicianUid: tech,
      history: history,
      status: status,
      completedAt: completedAt,
    );

    test('marked Ready today counts; handed back the same day counts once', () {
      final orders = [
        job(
          'a',
          status: 'Completed',
          history: [
            RepairEvent(at: today, kind: 'status', detail: 'Ready'),
            RepairEvent(at: today, kind: 'handedBack'),
          ],
        ),
        job(
          'b',
          status: 'Ready',
          history: [RepairEvent(at: today, kind: 'status', detail: 'Ready')],
        ),
      ];
      expect(repairsDoneToday(orders, 'ravi', now: now), 2);
    });

    test('somebody else\'s job, or one finished yesterday, does not count', () {
      final orders = [
        job(
          'a',
          tech: 'mani',
          history: [RepairEvent(at: today, kind: 'status', detail: 'Ready')],
        ),
        job(
          'b',
          history: [
            RepairEvent(at: yesterday, kind: 'status', detail: 'Ready'),
          ],
        ),
        job(
          'c',
          history: [
            RepairEvent(at: today, kind: 'status', detail: 'In Progress'),
          ],
        ),
      ];
      expect(repairsDoneToday(orders, 'ravi', now: now), 0);
    });

    test('an old job with no history counts by its completed date', () {
      final orders = [
        job('a', status: 'Completed', completedAt: today),
        job('b', status: 'Completed', completedAt: yesterday),
      ];
      expect(repairsDoneToday(orders, 'ravi', now: now), 1);
    });
  });

  group('phones sold today', () {
    const phone = SaleItem(
      description: 'Samsung A14',
      unitPrice: 9000,
      source: LineSource.secondHand,
    );
    const cover = SaleItem(description: 'Cover', unitPrice: 150);
    const withImei = SaleItem(
      description: 'Redmi 13C',
      unitPrice: 8000,
      source: LineSource.product,
      imei: '356789012345678',
    );

    test('handset lines on my bills today; two on one bill are two', () {
      final sales = [
        Sale(
          id: '1',
          soldByUid: 'ravi',
          status: SaleStatus.completed,
          completedAt: today,
          items: const [phone, cover, withImei],
        ),
        Sale(
          id: '2',
          soldByUid: 'ravi',
          status: SaleStatus.completed,
          completedAt: today,
          items: const [cover],
        ),
      ];
      expect(phonesSoldToday(sales, 'ravi', now: now), 2);
    });

    test('a cancelled bill, a bill from yesterday or by someone else: none',
        () {
      final sales = [
        Sale(
          id: '1',
          soldByUid: 'ravi',
          status: SaleStatus.cancelled,
          completedAt: today,
          items: const [phone],
        ),
        Sale(
          id: '2',
          soldByUid: 'ravi',
          status: SaleStatus.completed,
          completedAt: yesterday,
          items: const [phone],
        ),
        Sale(
          id: '3',
          soldByUid: 'mani',
          status: SaleStatus.completed,
          completedAt: today,
          items: const [phone],
        ),
      ];
      expect(phonesSoldToday(sales, 'ravi', now: now), 0);
    });

    test('a draft or a bill waiting to complete sold nothing yet (R-123)',
        () {
      final sales = [
        // Started today, never finished.
        Sale(
          id: '1',
          soldByUid: 'ravi',
          createdAt: today,
          items: const [phone],
        ),
        // Waiting on the phone to complete: still a draft, no completed date.
        Sale(
          id: '2',
          soldByUid: 'ravi',
          status: SaleStatus.draft,
          createdAt: today,
          completedAt: today,
          items: const [withImei],
        ),
      ];
      expect(phonesSoldToday(sales, 'ravi', now: now), 0);
    });
  });

  test('my rating is the average of answered ratings on my jobs', () {
    const orders = [
      ServiceOrder(id: 'a', technicianUid: 'ravi'),
      ServiceOrder(id: 'b', technicianUid: 'ravi'),
      ServiceOrder(id: 'c', technicianUid: 'mani'),
      ServiceOrder(id: 'd', technicianUid: 'ravi'),
    ];
    const ratings = [
      Rating(token: '1', shopId: 's', orderId: 'a', stars: 5),
      Rating(token: '2', shopId: 's', orderId: 'b', stars: 4),
      Rating(token: '3', shopId: 's', orderId: 'c', stars: 1),
      // Sent and never answered: not a zero.
      Rating(token: '4', shopId: 's', orderId: 'd'),
    ];
    final mine = ratingOf(ratings, orders, 'ravi');
    expect(mine.answered, 2);
    expect(mine.average, 4.5);
    expect(ratingOf(ratings, orders, 'nobody').average, isNull);
  });

  test('who is in: by the last punch today, in first', () {
    Punch p(String uid, PunchKind kind, int hour) => Punch(
      id: '$uid$hour',
      uid: uid,
      kind: kind,
      at: DateTime(2026, 12, 22, hour),
    );
    final punches = [
      p('ravi', PunchKind.pin, 9),
      p('mani', PunchKind.pin, 9),
      p('mani', PunchKind.pout, 13),
      p('arun', PunchKind.pin, 10),
    ];
    final split = whoIsIn(['mani', 'ravi', 'arun', 'selvi'], punches, now: now);
    expect(split.inNow, ['ravi', 'arun']);
    expect(split.out, ['mani', 'selvi']);
  });

  test("who is in: the app's punch out at closing counts (flow review 42)",
      () {
    final punches = [
      Punch(
        id: 'r',
        uid: 'ravi',
        kind: PunchKind.pin,
        at: DateTime(2026, 12, 7, 10),
      ),
    ];
    final evening = DateTime(2026, 12, 7, 21);
    const rules = AttendanceRules(opensAt: '10:00', closesAt: '18:00');
    // Without the hours, the last punch decides.
    expect(whoIsIn(['ravi'], punches, now: evening).inNow, ['ravi']);
    final split = whoIsIn(
      ['ravi'],
      punches,
      now: evening,
      rulesOf: (_) => rules,
    );
    expect(split.inNow, isEmpty);
    expect(split.out, ['ravi']);
  });
}
