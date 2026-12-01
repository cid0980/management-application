import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/location_reader.dart';
import 'package:fm_shop/data/attendance/punch_action.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/punch.dart';

class _Reader implements LocationReader {
  _Reader(this.fix);
  final LocationFix fix;
  int reads = 0;
  @override
  Future<LocationFix> readOnce() async {
    reads++;
    return fix;
  }
}

void main() {
  const shop = AttendanceRules(
    locationCheck: true,
    shopLat: 11.0,
    shopLng: 77.0,
    radiusM: 100,
  );

  Future<PunchResult> go(InMemoryAttendanceStore repo, _Reader r) =>
      punchNow(repo: repo, reader: r, uid: 'ravi', kind: PunchKind.pin);

  test('no location check: the location is not even read', () async {
    final repo = InMemoryAttendanceStore();
    final r = _Reader(const LocationFix.ok(0, 0, 5));
    expect((await go(repo, r)).outcome, PunchOutcome.done);
    expect(r.reads, 0);
    expect(repo.punches.single.uid, 'ravi');
  });

  test('in the shop: punched, with where it was', () async {
    final repo = InMemoryAttendanceStore(initialRules: shop);
    final res = await go(repo, _Reader(const LocationFix.ok(11.0003, 77.0, 8)));
    expect(res.outcome, PunchOutcome.done);
    expect(repo.punches.single.distanceM, lessThan(100));
  });

  test('outside the shop: nothing written, a request offered', () async {
    final repo = InMemoryAttendanceStore(initialRules: shop);
    final res = await go(repo, _Reader(const LocationFix.ok(11.01, 77.0, 8)));
    expect(res.outcome, PunchOutcome.needsRequest);
    expect(res.reason, RequestReason.outsideShop);
    expect(repo.punches, isEmpty);
  });

  test('a fake location is refused outright', () async {
    final repo = InMemoryAttendanceStore(initialRules: shop);
    final res = await go(
      repo,
      _Reader(const LocationFix.problem(FixProblem.mocked)),
    );
    expect(res.outcome, PunchOutcome.mocked);
    expect(repo.punches, isEmpty);
  });

  test('location refused: a request offered', () async {
    final repo = InMemoryAttendanceStore(initialRules: shop);
    final res = await go(
      repo,
      _Reader(const LocationFix.problem(FixProblem.denied)),
    );
    expect(res.reason, RequestReason.noLocation);
  });

  test('offline: no punch with a wrong time, a request offered', () async {
    final repo = InMemoryAttendanceStore()..offline = true;
    final res = await go(repo, _Reader(const LocationFix.ok(0, 0, 5)));
    expect(res.reason, RequestReason.offline);
    expect(repo.punches, isEmpty);
  });

  test(
    'the owner approves a request: the punch at the time confirmed',
    () async {
      final repo = InMemoryAttendanceStore(clock: () => DateTime(2026, 12, 2));
      await repo.request(
        PunchRequest(
          id: '',
          uid: 'ravi',
          kind: PunchKind.pout,
          claimedAt: DateTime(2026, 12, 1, 19),
          reason: RequestReason.forgot,
        ),
      );
      await repo.decide(
        repo.requests.single,
        approve: true,
        by: 'owner',
        at: DateTime(2026, 12, 1, 18, 45),
      );
      expect(repo.requests, isEmpty);
      expect(repo.punches.single.at, DateTime(2026, 12, 1, 18, 45));
      expect(repo.punches.single.source, 'request');
    },
  );

  test('attendance is on by default, and the shop owner switches it off and '
      'on (owner, 1 Dec)', () async {
    final store = InMemoryAttendanceStore();
    expect(store.enabled, isTrue);
    await store.saveRules(store.rules.copyWith(off: true));
    expect(store.enabled, isFalse);
    await store.saveRules(store.rules.copyWith(off: false));
    expect(store.enabled, isTrue);
    expect(AttendanceRules.fromMap(const {}).off, isFalse);
  });
}
