import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/data/attendance/location_reader.dart';
import 'package:fm_shop/data/attendance/punch_action.dart';
import 'package:fm_shop/domain/attendance/attendance_rules.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/data/attendance/wifi_reader.dart';
import 'package:fm_shop/domain/attendance/shop_wifi.dart';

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

class _Wifi implements WifiReader {
  const _Wifi(this.seen);
  final WifiSeen seen;
  @override
  Future<WifiSeen> readOnce() async => seen;
}

void main() {
  group('the shop Wi-Fi (owner, 30 Dec 2026)', () {
    const router = ShopWifi(name: 'Shop', id: 'a4:2b:b0:11:22:33');
    const wifiOnly = AttendanceRules(
      wifiCheck: true,
      shopWifi: [router],
      opensAt: '09:00',
      closesAt: '18:00',
    );
    final both = wifiOnly.copyWith(
      locationCheck: true,
      shopLat: 11,
      shopLng: 77,
    );
    const far = LocationFix.ok(12, 77, 8);
    const near = LocationFix.ok(11.0003, 77, 8);
    const elsewhere = WifiSeen.on(
      ShopWifi(name: 'Home', id: '10:20:30:40:50:60'),
    );
    Future<(PunchResult, int, InMemoryAttendanceStore)> go(
      AttendanceRules rules,
      WifiSeen seen,
      LocationFix fix, {
      PunchKind kind = PunchKind.pin,
    }) async {
      final repo = InMemoryAttendanceStore(initialRules: rules);
      final reader = _Reader(fix);
      final res = await punchNow(
        repo: repo,
        reader: reader,
        wifiReader: _Wifi(seen),
        uid: 'ravi',
        kind: kind,
      );
      return (res, reader.reads, repo);
    }

    test('either one is enough, in and out', () async {
      for (final kind in PunchKind.values) {
        final (a, reads, repo) = await go(
          both,
          const WifiSeen.on(router),
          far,
          kind: kind,
        );
        expect(a.outcome, PunchOutcome.done);
        expect(reads, 0, reason: 'the location is not needed');
        expect(repo.punches.single.note, 'Wi-Fi: Shop');
        final (b, _, _) = await go(both, elsewhere, near, kind: kind);
        expect(b.outcome, PunchOutcome.done);
      }
    });

    test('neither one: asked of the owner', () async {
      final (r, _, repo) = await go(both, elsewhere, far);
      expect(r.reason, RequestReason.outsideShop);
      expect(repo.punches, isEmpty);
    });

    test('only the Wi-Fi switched on', () async {
      expect(punchSetupGaps(wifiOnly), isEmpty);
      final (r, reads, _) = await go(wifiOnly, elsewhere, near);
      expect(r.reason, RequestReason.notOnWifi);
      expect(r.fix, FixProblem.notOnWifi);
      expect(reads, 0);
      final (off, _, _) = await go(
        wifiOnly,
        const WifiSeen.problem(FixProblem.serviceOff),
        near,
      );
      expect(off.reason, RequestReason.noLocation);
      expect(off.fix, FixProblem.serviceOff);
    });

    test('a hotspot with the shop name is not the shop; the router\'s other '
        'band is', () {
      bool ok(String name, String id) =>
          wifiOnly.isShopWifi(ShopWifi(name: name, id: id));
      expect(ok('Shop', 'f2:99:10:20:30:40'), isFalse);
      expect(ok('Shop', 'a6:2b:b0:11:22:37'), isTrue);
      expect(ok('Other', 'a6:2b:b0:11:22:37'), isFalse);
    });

    test('kept and read back; an old shop has none', () {
      final back = AttendanceRules.fromMap(both.toMap());
      expect(back.checksWifi, isTrue);
      expect(back.shopWifi, [router]);
      expect(AttendanceRules.fromMap(const {}).checksWifi, isFalse);
      expect(
        punchSetupGaps(both.copyWith(wifiCheck: false, locationCheck: false)),
        [PunchSetup.location],
      );
    });
  });

  const shop = AttendanceRules(
    locationCheck: true,
    shopLat: 11.0,
    shopLng: 77.0,
    radiusM: 100,
    opensAt: '09:00',
    closesAt: '18:00',
  );

  Future<PunchResult> go(InMemoryAttendanceStore repo, _Reader r) =>
      punchNow(repo: repo, reader: r, uid: 'ravi', kind: PunchKind.pin);

  test('nothing is set up: no punch, and it says what is missing', () async {
    final repo = InMemoryAttendanceStore();
    final r = _Reader(const LocationFix.ok(0, 0, 5));
    final res = await go(repo, r);
    expect(res.outcome, PunchOutcome.notSetUp);
    expect(res.gaps, [PunchSetup.location, PunchSetup.hours]);
    expect(r.reads, 0);
    expect(repo.punches, isEmpty);
  });

  test('staff with no pay set cannot punch; with pay they can', () async {
    final repo = InMemoryAttendanceStore(initialRules: shop);
    final r = _Reader(const LocationFix.ok(11.0003, 77.0, 8));
    final none = await punchNow(
      repo: repo,
      reader: r,
      uid: 'ravi',
      kind: PunchKind.pin,
      needsPay: true,
    );
    expect(none.outcome, PunchOutcome.notSetUp);
    expect(none.gaps, [PunchSetup.pay]);
    final paid = await punchNow(
      repo: repo,
      reader: r,
      uid: 'ravi',
      kind: PunchKind.pin,
      needsPay: true,
      payRate: 15000,
    );
    expect(paid.outcome, PunchOutcome.done);
  });

  test('the location check must be switched on, not only the spot saved', () {
    const spotOnly = AttendanceRules(
      shopLat: 11,
      shopLng: 77,
      opensAt: '09:00',
      closesAt: '18:00',
    );
    expect(punchSetupGaps(spotOnly), [PunchSetup.location]);
    expect(punchSetupGaps(shop), isEmpty);
    expect(punchSetupGaps(shop, needsPay: true), [PunchSetup.pay]);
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
    final repo = InMemoryAttendanceStore(initialRules: shop)..offline = true;
    final res = await go(repo, _Reader(const LocationFix.ok(11.0003, 77.0, 5)));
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
