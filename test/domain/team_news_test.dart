// What the owner's phone hears about other people's work, and what a staff
// member hears about their own punch request. Told once, never about
// oneself, never about history from before the phone started listening.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/inventory/second_hand_device.dart';
import 'package:fm_shop/domain/reminders/team_news.dart';
import 'package:fm_shop/domain/sales/sale.dart';
import 'package:fm_shop/domain/sales/sale_item.dart';
import 'package:fm_shop/domain/service/repair_history.dart';
import 'package:fm_shop/domain/service/service_order.dart';

final _since = DateTime(2026, 12, 3, 9);
final _later = DateTime(2026, 12, 3, 11);

ServiceOrder _repair(String id, {required String byUid, DateTime? at}) =>
    ServiceOrder(
      id: id,
      orderNumber: 'SO-1',
      customerName: 'Ramesh K',
      brand: 'Samsung',
      model: 'A14',
      history: [
        RepairEvent(
          at: at ?? _later,
          kind: 'received',
          byUid: byUid,
          byName: 'Suresh',
        ),
      ],
    );

List<TeamNews> _owner({
  List<ServiceOrder> orders = const [],
  List<SecondHandDevice> devices = const [],
  List<Sale> sales = const [],
  List<PunchRequest> requests = const [],
  Set<String> seen = const {},
}) => newsForOwner(
  orders: orders,
  devices: devices,
  sales: sales,
  requests: requests,
  myUid: 'owner',
  seen: seen,
  since: _since,
);

void main() {
  group('the owner hears', () {
    test('a repair somebody else took in — once', () {
      final o = _repair('r1', byUid: 'staff');
      final first = _owner(orders: [o]);
      expect(first.single.kind, TeamNewsKind.repair);
      expect(first.single.by, 'Suresh');
      expect(first.single.route, '/service/r1');
      expect(_owner(orders: [o], seen: {first.single.key}), isEmpty);
    });

    test('not their own work, and not history from before it started', () {
      expect(_owner(orders: [_repair('r1', byUid: 'owner')]), isEmpty);
      expect(
        _owner(
          orders: [_repair('r2', byUid: 'staff', at: DateTime(2026, 12, 1))],
        ),
        isEmpty,
      );
      // No record of who: nothing to say.
      expect(_owner(orders: [_repair('r3', byUid: '')]), isEmpty);
    });

    test('a phone bought in by somebody else', () {
      final d = SecondHandDevice(
        id: 'sh-1',
        brand: 'Samsung',
        model: 'A54',
        createdAt: _later,
        addedByUid: 'staff',
        addedByName: 'Suresh',
        sellerName: 'Mani',
      );
      final n = _owner(devices: [d]).single;
      expect(n.kind, TeamNewsKind.handset);
      expect(n.detail, 'Mani');
      expect(n.route, '/inventory/second-hand/sh-1');
      // Older records have no "added by": silent, not wrong.
      expect(
        _owner(
          devices: [
            SecondHandDevice(
              id: 'x',
              brand: 'A',
              model: 'B',
              createdAt: _later,
            ),
          ],
        ),
        isEmpty,
      );
    });

    test('a bill somebody else made, but not a cancelled one', () {
      Sale bill(String id, SaleStatus s) => Sale(
        id: id,
        invoiceNumber: 'INV-$id',
        customerName: 'Ramesh K',
        items: [SaleItem(description: 'Guard', unitPrice: 100)],
        status: s,
        completedAt: _later,
        soldBy: 'Suresh',
        soldByUid: 'staff',
      );
      final n = _owner(
        sales: [bill('1', SaleStatus.completed), bill('2', SaleStatus.draft)],
      );
      expect(n.single.subject, 'INV-1');
      expect(n.single.kind, TeamNewsKind.bill);
    });

    test('a punch request waiting for them, not one already answered', () {
      PunchRequest req(String id, RequestStatus st, String uid) => PunchRequest(
        id: id,
        uid: uid,
        kind: PunchKind.pin,
        claimedAt: _later,
        reason: RequestReason.forgot,
        createdAt: _later,
        status: st,
        name: 'Suresh',
      );
      final n = _owner(
        requests: [
          req('a', RequestStatus.pending, 'staff'),
          req('b', RequestStatus.approved, 'staff'),
          req('c', RequestStatus.pending, 'owner'),
        ],
      );
      expect(n.single.kind, TeamNewsKind.punchRequest);
      expect(n.single.key, 'req:a');
      expect(n.single.route, '/attendance');
    });
  });

  group('anybody hears their own punch request answered', () {
    PunchRequest answered(RequestStatus st, {String uid = 'staff'}) =>
        PunchRequest(
          id: 'q1',
          uid: uid,
          kind: PunchKind.pout,
          claimedAt: _later,
          reason: RequestReason.forgot,
          status: st,
          decidedAt: _later,
          decidedBy: 'Owner',
        );

    test('approved and refused are told apart, once', () {
      final ok = newsForRequester(
        requests: [answered(RequestStatus.approved)],
        myUid: 'staff',
        seen: const {},
        since: _since,
      );
      expect(ok.single.kind, TeamNewsKind.requestApproved);
      final no = newsForRequester(
        requests: [answered(RequestStatus.refused)],
        myUid: 'staff',
        seen: const {},
        since: _since,
      );
      expect(no.single.kind, TeamNewsKind.requestRefused);
      expect(
        newsForRequester(
          requests: [answered(RequestStatus.approved)],
          myUid: 'staff',
          seen: {ok.single.key},
          since: _since,
        ),
        isEmpty,
      );
    });

    test('only mine, and only once answered', () {
      expect(
        newsForRequester(
          requests: [answered(RequestStatus.approved, uid: 'other')],
          myUid: 'staff',
          seen: const {},
          since: _since,
        ),
        isEmpty,
      );
      expect(
        newsForRequester(
          requests: [answered(RequestStatus.pending)],
          myUid: 'staff',
          seen: const {},
          since: _since,
        ),
        isEmpty,
      );
    });
  });
}
