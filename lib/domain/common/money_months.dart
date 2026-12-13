/// THE MONTHS A RECORD'S MONEY MOVED IN
///
/// A bill, a repair, a phone bought from a customer or a supplier purchase can
/// move money on several days: a bill finished in March may have its balance
/// collected in May, a job's advance can come in a month before it is handed
/// over. Each such record keeps the months its money moved in (the field
/// [kMoneyMonths], e.g. `['2026-03', '2026-05']`), written with the record.
///
/// Reports for an older period ask the server for exactly the records with
/// money in that period's months: one question per 30 months, no more reads
/// than that, and nothing left out because it was finished in another month.
library;

/// The field on the record.
const kMoneyMonths = 'moneyMonths';

/// How many months one server question can ask about (Firestore's limit for
/// `array-contains-any`).
const kMonthsPerQuestion = 30;

/// `2026-05` for any day in May 2026.
String monthKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}';

/// The months of [days], each once, oldest first. Days that are not known are
/// skipped.
List<String> moneyMonthsOf(Iterable<DateTime?> days) => {
  for (final d in days)
    if (d != null) monthKey(d),
}.toList()..sort();

/// Every month from [from] to [to], both included, oldest first.
List<String> monthsBetween(DateTime from, DateTime to) {
  final first = from.isAfter(to) ? to : from;
  final last = from.isAfter(to) ? from : to;
  final out = <String>[];
  var y = first.year;
  var m = first.month;
  while (y < last.year || (y == last.year && m <= last.month)) {
    out.add(monthKey(DateTime(y, m)));
    m++;
    if (m > 12) {
      m = 1;
      y++;
    }
  }
  return out;
}

/// [months] in groups of at most [size], for one server question each.
List<List<String>> monthGroups(
  List<String> months, {
  int size = kMonthsPerQuestion,
}) => [
  for (var i = 0; i < months.length; i += size)
    months.sublist(i, i + size > months.length ? months.length : i + size),
];

/// Whether [months] (a record's money months) has one from [from] to [to].
bool hasMoneyBetween(List<String> months, DateTime from, DateTime to) {
  final wanted = monthsBetween(from, to).toSet();
  return months.any(wanted.contains);
}
