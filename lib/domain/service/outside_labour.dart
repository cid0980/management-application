import '../common/money.dart';
import 'service_order.dart';

/// OUTSIDE LABOUR, PERSON BY PERSON
///
/// Every repair job that sent work outside carries who did it
/// ([ServiceOrder.outsideLabourBy]), what was agreed
/// ([ServiceOrder.outsideLabourCost]) and each payment made to them
/// ([ServiceOrder.outsideLabourPayments]). This only adds those up per
/// person; nothing new is stored anywhere.
class OutsideLabourBalance {
  const OutsideLabourBalance({required this.name, required this.jobs});

  /// The person's name, or empty for jobs where nobody was picked yet.
  final String name;

  /// Their jobs with outside work, the ones still owed first, newest first (owner,
  /// 2026-12-22).
  final List<ServiceOrder> jobs;

  num get agreed =>
      roundMoney(jobs.fold<num>(0, (t, o) => t + o.outsideLabourCost));
  num get paid =>
      roundMoney(jobs.fold<num>(0, (t, o) => t + o.outsideLabourPaid));
  num get owed =>
      roundMoney(jobs.fold<num>(0, (t, o) => t + o.outsideLabourOwed));

  /// Their jobs where no outside labour amount is typed yet. A job ticked
  /// "No cost" on purpose is not one (flow review 16).
  List<ServiceOrder> get notCosted => [
    for (final o in jobs)
      if (!o.outsideCostKnown) o,
  ];

  /// The jobs that still owe them something, oldest first whatever order the
  /// page shows: one payment for several jobs settles the oldest first.
  List<ServiceOrder> get owedJobs => [
    for (final o in jobs)
      if (o.outsideLabourOwed > 0) o,
  ]..sort((a, b) => _when(a).compareTo(_when(b)));
}

DateTime _when(ServiceOrder o) =>
    o.receivedAt ?? o.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

/// One balance per person, the most owed first; the "nobody picked" group
/// last. A job counts when it has an outside labour cost or a person picked
/// for it (the cost may not be typed yet). The same job given twice (live and
/// fetched) counts once.
List<OutsideLabourBalance> outsideLabourBalances(
  Iterable<ServiceOrder> orders,
) {
  final seen = <String>{};
  final byName = <String, List<ServiceOrder>>{};
  for (final o in orders) {
    final picked = o.outsideLabourBy.trim().isNotEmpty;
    if ((o.outsideLabourCost <= 0 && !picked) || !seen.add(o.id)) continue;
    byName.putIfAbsent(o.outsideLabourBy.trim(), () => []).add(o);
  }
  final out = [
    for (final e in byName.entries)
      OutsideLabourBalance(
        name: e.key,
        jobs: [...e.value]
          ..sort((a, b) {
            final owedFirst = (b.outsideLabourOwed > 0 ? 1 : 0).compareTo(
              a.outsideLabourOwed > 0 ? 1 : 0,
            );
            return owedFirst != 0 ? owedFirst : _when(b).compareTo(_when(a));
          }),
      ),
  ];
  out.sort((a, b) {
    if (a.name.isEmpty != b.name.isEmpty) return a.name.isEmpty ? 1 : -1;
    final byOwed = b.owed.compareTo(a.owed);
    return byOwed != 0
        ? byOwed
        : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return out;
}

/// What everyone is owed together.
num totalOwedOutside(Iterable<OutsideLabourBalance> balances) =>
    roundMoney(balances.fold<num>(0, (t, b) => t + b.owed));
