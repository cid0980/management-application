// Fix prompt 108, A3 and A5: only what already happened is recorded, and the
// same punch or request twice is one.
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/data/attendance/attendance_repository.dart';
import 'package:fm_shop/domain/attendance/punch.dart';
import 'package:fm_shop/domain/attendance/punch_checks.dart';

void main() {
  final now = DateTime(2026, 12, 1, 16, 32);
  Punch p(PunchKind k, DateTime at) =>
      Punch(id: 'x', uid: 'ravi', kind: k, at: at, source: 'owner', by: 'o');

  test('a time later than now is refused', () {
    expect(
      punchProblem(
        uid: 'ravi',
        kind: PunchKind.pout,
        at: DateTime(2026, 12, 1, 20),
        now: now,
        punches: const [],
      ),
      PunchProblem.future,
    );
    expect(
      punchProblem(
        uid: 'ravi',
        kind: PunchKind.pout,
        at: DateTime(2026, 12, 1, 16, 30),
        now: now,
        punches: const [],
      ),
      isNull,
    );
  });

  test('the same punch, or the same waiting request, is refused', () {
    final at = DateTime(2026, 12, 1, 10);
    expect(
      punchProblem(
        uid: 'ravi',
        kind: PunchKind.pin,
        at: at,
        now: now,
        punches: [p(PunchKind.pin, at)],
      ),
      PunchProblem.sameAsPunch,
    );
    expect(
      punchProblem(
        uid: 'ravi',
        kind: PunchKind.pin,
        at: at,
        now: now,
        punches: const [],
        requests: [
          PunchRequest(
            id: 'r',
            uid: 'ravi',
            kind: PunchKind.pin,
            claimedAt: at,
            reason: RequestReason.forgot,
          ),
        ],
        isRequest: true,
      ),
      PunchProblem.requestWaiting,
    );
  });

  test('a second In with no Out since is refused (A5)', () {
    expect(
      punchProblem(
        uid: 'ravi',
        kind: PunchKind.pin,
        at: now,
        now: now,
        punches: [p(PunchKind.pin, DateTime(2026, 12, 1, 10))],
        live: true,
      ),
      PunchProblem.sameKindTwice,
    );
    expect(
      punchProblem(
        uid: 'ravi',
        kind: PunchKind.pout,
        at: now,
        now: now,
        punches: [p(PunchKind.pin, DateTime(2026, 12, 1, 10))],
        live: true,
      ),
      isNull,
    );
  });

  test('the store refuses them too, approve included', () async {
    final store = InMemoryAttendanceStore(clock: () => now);
    final req = PunchRequest(
      id: '',
      uid: 'ravi',
      kind: PunchKind.pin,
      claimedAt: DateTime(2026, 12, 1, 10),
      reason: RequestReason.forgot,
    );
    await store.request(req);
    expect(() => store.request(req), throwsA(isA<PunchProblemException>()));
    expect(
      () => store.addByOwner(p(PunchKind.pin, DateTime(2026, 12, 1, 18))),
      throwsA(isA<PunchProblemException>()),
    );
    await store.decide(store.requests.single, approve: true, by: 'o');
    expect(store.punches, hasLength(1));
  });
}
