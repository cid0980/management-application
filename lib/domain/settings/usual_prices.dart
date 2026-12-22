import '../common/money.dart';
import 'option_set.dart' show normalizeOption;

/// WHAT AN OUTSIDE PERSON USUALLY CHARGES FOR A PROBLEM
///
/// The shop sends a phone out for a job ("Display change") and the outside
/// person charges about the same each time. The shop keeps that price per
/// person and per problem, so the next repair sent to them for the same
/// problem shows "Usual price ₹1,500" and fills it in. It is only a start:
/// the price on a job can always be changed, and the usual price itself can
/// be changed or taken off at any time (owner, 2026-12-22: "It shouldn't be
/// static price it can be changed").
///
/// Kept in the shop's settings (`labourPrices`), by the person's name and
/// the problem, both as the option lists match them (case and spacing
/// ignored).
class UsualPrice {
  const UsualPrice({required this.problem, required this.price});

  /// The problem as it was typed or picked, for showing.
  final String problem;

  /// Whole rupees or paise, never negative.
  final num price;

  Map<String, Object?> toMap() => {'problem': problem, 'price': price};

  /// Null when [raw] is not a usable price.
  static UsualPrice? fromMap(Object? raw, {String fallbackProblem = ''}) {
    if (raw is! Map) return null;
    final price = raw['price'];
    if (price is! num || price <= 0) return null;
    final problem = (raw['problem'] ?? fallbackProblem).toString().trim();
    if (problem.isEmpty) return null;
    return UsualPrice(problem: problem, price: roundMoney(price));
  }

  @override
  bool operator ==(Object other) =>
      other is UsualPrice && other.problem == problem && other.price == price;

  @override
  int get hashCode => Object.hash(problem, price);
}

/// The key a problem is kept under. Several problems on one job ("Display
/// change", "Battery") are one key in a fixed order, so the same pair is
/// found whichever order the job ticked them in.
String problemKeyOf(Iterable<String> problems) {
  final keys = [
    for (final p in problems)
      if (normalizeOption(p).isNotEmpty) normalizeOption(p),
  ]..sort();
  return keys.toSet().join(' + ');
}

/// The problems of a job as one line to show: "Display change + Battery".
String problemLabelOf(Iterable<String> problems) {
  final seen = <String>{};
  return [
    for (final p in problems)
      if (p.trim().isNotEmpty && seen.add(normalizeOption(p))) p.trim(),
  ].join(' + ');
}

/// What [prices] says for a job with [problems], or null when nothing is
/// kept for it.
///
/// The whole set first ("Display change + Battery" kept as one price). When
/// that is not kept and the job has more than one problem, the sum of each
/// problem's own price, but only when every one of them has a price: half a
/// price would read as the whole.
num? usualPriceFor(Map<String, UsualPrice> prices, Iterable<String> problems) {
  final key = problemKeyOf(problems);
  if (key.isEmpty) return null;
  final whole = prices[key];
  if (whole != null) return whole.price;
  final each = key.split(' + ');
  if (each.length < 2) return null;
  num total = 0;
  for (final k in each) {
    final p = prices[k];
    if (p == null) return null;
    total += p.price;
  }
  return roundMoney(total);
}

/// Whether to offer to keep [price] as the usual price for [problems] with
/// this person: there is a problem to keep it under, a price, and it is not
/// already the one kept.
bool offerToKeepUsualPrice(
  Map<String, UsualPrice> prices,
  Iterable<String> problems,
  num price,
) {
  if (price <= 0 || problemKeyOf(problems).isEmpty) return false;
  return usualPriceFor(prices, problems) != roundMoney(price);
}

/// Whether the "Keep as usual price" tick starts ticked: yes the first time
/// (nothing is kept for this problem yet, so the shop's price is learnt),
/// no when another price is kept (one job's different price should not
/// replace the usual one unless the counter says so).
bool keepUsualPriceByDefault(
  Map<String, UsualPrice> prices,
  Iterable<String> problems,
) => usualPriceFor(prices, problems) == null;

/// The prices kept for one person, read from the stored map
/// (problem key to {problem, price}). Bad entries are left out.
Map<String, UsualPrice> usualPricesFromMap(Object? raw) {
  final out = <String, UsualPrice>{};
  if (raw is! Map) return out;
  for (final e in raw.entries) {
    final p = UsualPrice.fromMap(e.value, fallbackProblem: '${e.key}');
    if (p == null) continue;
    final key = '${e.key}'.trim().isEmpty
        ? problemKeyOf(problemsTyped(p.problem))
        : '${e.key}'.trim();
    if (key.isNotEmpty) out[key] = p;
  }
  return out;
}

/// Their prices in the order of the problem's name, as listed on their card.
List<MapEntry<String, UsualPrice>> sortedUsualPrices(
  Map<String, UsualPrice> prices,
) => prices.entries.toList()
  ..sort(
    (a, b) =>
        a.value.problem.toLowerCase().compareTo(b.value.problem.toLowerCase()),
  );

/// A problem typed on the person's page: "display  change" is kept as
/// typed but found as "Display change". Several, split on "+", for a price
/// that covers more than one problem at once.
List<String> problemsTyped(String typed) => [
  for (final p in typed.split('+'))
    if (p.trim().isNotEmpty) p.trim(),
];
