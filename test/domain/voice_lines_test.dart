import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/domain/reminders/voice_lines.dart';
import 'package:fm_shop/domain/service/repair_history.dart';
import 'package:fm_shop/domain/service/service_order.dart';

void main() {
  final now = DateTime(2026, 12, 30, 10);
  final since = now.subtract(const Duration(hours: 2));
  ServiceOrder job(
    String id, {
    String tech = '',
    String status = 'In Progress',
    Duration? dueIn,
    String by = 'owner',
    DateTime? assignedAt,
    String takenBy = '',
    DateTime? takenAt,
  }) => ServiceOrder(
    id: id,
    status: status,
    technicianUid: tech,
    assignedBy: by,
    assignedAt: assignedAt,
    expectedCompletionAt: dueIn == null ? null : now.add(dueIn),
    history: [
      if (takenBy.isNotEmpty)
        RepairEvent(at: takenAt ?? now, kind: 'received', byUid: takenBy),
    ],
  );

  List<String> due(List<ServiceOrder> o, {Set<String> said = const {}}) => [
    for (final l in dueSoonLines(
      o,
      myUid: 'me',
      isAdmin: false,
      before: 15,
      now: now,
      said: said,
    ))
      '${l.order.id} ${l.minutes}',
  ];

  test(
    'due soon: only my open jobs, inside the minutes picked, soonest first',
    () {
      const m = Duration(minutes: 1);
      expect(
        due([
          job('a', tech: 'me', dueIn: m * 15),
          job('b', tech: 'me', dueIn: m * 3),
          job('later', tech: 'me', dueIn: m * 16),
          job('past', tech: 'me', dueIn: m * -1),
          job('done', tech: 'me', dueIn: m * 5, status: 'Ready'),
          job('other', tech: 'mani', dueIn: m * 5),
          job('nobody', dueIn: m * 5),
        ]),
        ['b 3', 'a 15'],
      );
    },
  );

  test('due soon is said once; a new promised time is said again', () {
    final a = job('a', tech: 'me', dueIn: const Duration(minutes: 9));
    final key = dueSoonLines(
      [a],
      myUid: 'me',
      isAdmin: false,
      before: 15,
      now: now,
      said: {},
    ).single.key;
    expect(due([a], said: {key}), isEmpty);
    expect(
      due(
        [job('a', tech: 'me', dueIn: const Duration(minutes: 12))],
        said: {key},
      ),
      ['a 12'],
    );
  });

  List<String> fresh(
    List<ServiceOrder> o, {
    bool admin = false,
    Set<String> said = const {},
  }) => [
    for (final l in newJobLines(
      o,
      myUid: 'me',
      isAdmin: admin,
      since: since,
      now: now,
      said: said,
    ))
      l.order.id,
  ];

  test(
    'a job given to me by somebody else, not one I took myself, nor old',
    () {
      expect(
        fresh([
          job('given', tech: 'me', assignedAt: now),
          job('mine', tech: 'me', by: 'me', assignedAt: now),
          job(
            'old',
            tech: 'me',
            assignedAt: now.subtract(const Duration(minutes: 31)),
          ),
          job('taken', takenBy: 'mani'),
        ]),
        ['given'],
      );
    },
  );

  test('the owner hears every repair somebody else took in, once', () {
    final o = [job('taken', takenBy: 'mani'), job('own', takenBy: 'me')];
    expect(fresh(o, admin: true), ['taken']);
    expect(fresh(o, admin: true, said: {'job:taken'}), isEmpty);
  });

  test('the job number as a person says it', () {
    expect(spokenJobNumber('SO-20261022-002'), '2');
    expect(spokenJobNumber('1234'), '1234');
    expect(spokenJobNumber('JOB'), 'JOB');
  });
}
