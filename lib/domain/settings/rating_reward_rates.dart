/// RATING REWARDS: WHAT EACH STAR COUNT EARNS (owner, 2026-12-22)
///
/// The owner sets, in Settings, how many rupees a rating gives the staff
/// member who did the repair: for example 5 stars = 50, 4 stars = 20, 3 and
/// below = nothing. 0 (or an empty box) is nothing for that star count, and
/// every shop starts with nothing, so no money is owed until the owner types
/// an amount.
///
/// **A change counts from the moment it is saved.** The amounts are kept as
/// a short history: each save adds the new amounts with the time it was
/// saved. A rating earns the amounts in force when the customer answered it.
/// So setting rewards for the first time does not make every old rating
/// worth money, and lowering them later does not take back what was earned.
library;

/// The highest reward for one rating, in rupees.
const int kMaxRatingReward = 100000;

/// How many saves are kept. The very first save is always kept, because it
/// is when rewards began: a rating answered before it earns nothing. Past
/// the limit the oldest saves after it go, and a rating answered in their
/// time earns by the newest save still kept before it, never 0.
const int kRatingRewardHistory = 200;

/// One save of the amounts.
class RatingRewardRates {
  const RatingRewardRates({required this.from, required this.amounts});

  /// When it was saved: ratings answered from then on earn these amounts.
  final DateTime from;

  /// Rupees per star count, index 0 = one star. Always 5 long.
  final List<int> amounts;

  /// What a rating of [stars] earns under these amounts.
  int forStars(int stars) =>
      stars >= 1 && stars <= 5 ? amounts[stars - 1] : 0;

  bool get anything => amounts.any((a) => a > 0);

  static RatingRewardRates? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final from = DateTime.tryParse('${raw['from'] ?? ''}');
    if (from == null) return null;
    return RatingRewardRates(
      from: from,
      amounts: cleanRewardAmounts(raw['amounts']),
    );
  }

  Map<String, Object?> toMap() => {
    'from': from.toUtc().toIso8601String(),
    'amounts': amounts,
  };
}

/// Five whole rupee amounts, each 0 to [kMaxRatingReward]. A missing or bad
/// value is 0.
List<int> cleanRewardAmounts(Object? raw) {
  final list = raw is List ? raw : const [];
  return [
    for (var i = 0; i < 5; i++)
      i < list.length && list[i] is num
          ? (list[i] as num).round().clamp(0, kMaxRatingReward)
          : 0,
  ];
}

/// The stored history, oldest first. Bad entries are skipped.
List<RatingRewardRates> rewardHistoryFrom(Object? raw) {
  final out = [
    if (raw is List)
      for (final e in raw) ?RatingRewardRates.fromMap(e),
  ];
  out.sort((a, b) => a.from.compareTo(b.from));
  return out;
}

/// The amounts in force now: the last save, or nothing for every star.
List<int> currentRewardAmounts(List<RatingRewardRates> history) =>
    history.isEmpty ? const [0, 0, 0, 0, 0] : history.last.amounts;

/// What a rating of [stars] answered at [at] earns: the amounts of the last
/// save at or before [at]. Nothing before the first save.
int rewardAt(List<RatingRewardRates> history, int? stars, DateTime? at) {
  if (stars == null || at == null) return 0;
  RatingRewardRates? inForce;
  for (final h in history) {
    if (h.from.isAfter(at)) break;
    inForce = h;
  }
  return inForce?.forStars(stars) ?? 0;
}

/// The history after saving [amounts] at [now]. Saving the amounts already
/// in force changes nothing. At most [kRatingRewardHistory] kept.
List<RatingRewardRates> withRewardAmounts(
  List<RatingRewardRates> history,
  List<int> amounts,
  DateTime now,
) {
  final clean = cleanRewardAmounts(amounts);
  final current = currentRewardAmounts(history);
  var same = true;
  for (var i = 0; i < 5; i++) {
    if (current[i] != clean[i]) same = false;
  }
  if (same) return history;
  final out = [...history, RatingRewardRates(from: now, amounts: clean)];
  return out.length > kRatingRewardHistory
      ? [out.first, ...out.sublist(out.length - (kRatingRewardHistory - 1))]
      : out;
}
