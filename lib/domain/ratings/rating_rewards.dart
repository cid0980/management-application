/// A STAFF MEMBER'S RATING REWARDS (owner, 2026-12-22)
///
/// Each answered rating gives the staff member of its repair the amount the
/// owner set for that many stars (`settings/rating_reward_rates.dart`). Stars
/// alone are enough: the extra questions are optional for the reward too.
///
/// - **Earned is worked out, never stored.** It is the sum over that
///   person's answered ratings, each at the amounts in force when it was
///   answered. A rating is one record, so it can only ever count once,
///   however often a phone syncs or a page is opened.
/// - **Paid is the payout records.** The owner taps Pay; each payout is a
///   record here AND a "Staff reward" expense, so the cash book, Money out
///   and Reports count it as money out, once, with no change to them.
/// - **Due = earned − paid**, never below 0 on screen.
/// - **Who earns it** ([rewardKey]) is the technician of the repair, or the
///   person who made the bill, read from the record. A job done only by
///   outside labour, or with nobody named, earns for nobody.
/// - **How many stars** count is [Rating.personStars], the same stars the
///   Ratings page shows for that person: a repair's own stars, or a bill's
///   "who helped" stars; without that part, the stars for everything.
library;

import '../common/dates.dart';
import '../inventory/purchase_costing.dart' show asAmount;
import '../sales/payment_methods.dart';
import '../sales/sale.dart';
import '../service/service_order.dart';
import '../settings/rating_reward_rates.dart';
import 'rating.dart';

/// The expense kind a payout is filed under. Stored in English.
const String kStaffRewardKind = 'Staff reward';

/// The link on a payout's expense: `ratingReward:<payout id>`.
const String kRatingRewardLink = 'ratingReward:';

/// Whether an expense was written by a rating reward payout.
bool isRatingRewardLink(String link) => link.startsWith(kRatingRewardLink);

/// One payout of rating rewards to one staff member.
class RewardPayout {
  const RewardPayout({
    required this.id,
    required this.staffKey,
    required this.amount,
    required this.at,
    this.staffName = '',
    this.method = 'Cash',
    this.by = '',
    this.expenseId = '',
    this.note = '',
  });

  /// What to remember about this payment (owner, 2026-12-29).
  final String note;

  final String id;

  /// [technicianKey] of who was paid: `uid:<account>` or `name:<name>`.
  final String staffKey;
  final String staffName;
  final num amount;
  final DateTime at;
  final String method;

  /// Who paid it (the owner's name).
  final String by;

  /// The "Staff reward" expense it wrote.
  final String expenseId;

  static RewardPayout fromMap(String id, Map<String, Object?> m) =>
      RewardPayout(
        id: id,
        staffKey: (m['staffKey'] ?? '').toString(),
        staffName: (m['staffName'] ?? '').toString(),
        amount: asAmount(m['amount']),
        at: normalizeDate(m['at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
        method: canonicalMethod(m['method']),
        by: (m['by'] ?? '').toString(),
        expenseId: (m['expenseId'] ?? '').toString(),
        note: (m['note'] ?? '').toString(),
      );

  Map<String, Object?> toMap() => {
    'staffKey': staffKey,
    'staffName': staffName,
    'amount': amount,
    'at': at.toIso8601String(),
    'method': method,
    'by': by,
    'expenseId': expenseId,
    if (note.isNotEmpty) 'note': note,
  };

  RewardPayout withExpense(String id) => RewardPayout(
    id: this.id,
    staffKey: staffKey,
    staffName: staffName,
    amount: amount,
    at: at,
    method: method,
    by: by,
    expenseId: id,
    note: note,
  );
}

/// One staff member's rewards.
class RewardWallet {
  const RewardWallet({
    required this.key,
    required this.name,
    required this.earned,
    required this.paid,
    required this.rewarded,
  });

  /// [technicianKey]; never empty.
  final String key;
  final String name;

  /// Rupees from ratings, at the amounts in force when each was answered.
  final num earned;
  final num paid;

  /// How many ratings earned something.
  final int rewarded;

  /// Still to give them; never below 0.
  num get due => earned - paid > 0 ? earned - paid : 0;

  bool get isEmpty => earned == 0 && paid == 0;
}

/// What one rating earns, at the amounts in force when it was answered.
/// A rating answered on the shop's own phone earns nothing (flow review
/// #8): anyone holding the phone could tap five stars.
int rewardForRating(Rating r, List<RatingRewardRates> rates) =>
    r.answered && !r.atCounter ? rewardAt(rates, r.personStars, r.ratedAt) : 0;

/// The job a rating is about: `sale:<saleId>` or `order:<orderId>`.
String _jobKey(Rating r) =>
    r.isSale ? 'sale:${r.saleId}' : 'order:${r.orderId}';

/// The tokens of the ratings that may earn a reward: for each job, only the
/// earliest answered rating (ties by token). A job can have several rating
/// links (asked again, a second phone), but it earns once (R-129). The
/// earliest answer uses up its job even when it earned nothing, for
/// example one answered at the counter. A rating with no job named stands
/// on its own.
Set<String> countedRatingTokens(Iterable<Rating> ratings) {
  final first = <String, Rating>{};
  final out = <String>{};
  for (final r in ratings) {
    if (!r.answered) continue;
    final id = r.isSale ? r.saleId : r.orderId;
    if (id.isEmpty) {
      out.add(r.token);
      continue;
    }
    final key = _jobKey(r);
    final had = first[key];
    if (had == null || _answeredBefore(r, had)) first[key] = r;
  }
  return out..addAll(first.values.map((r) => r.token));
}

/// Whether [a] was answered before [b]; a missing time counts as last, and
/// the same time goes by token so every phone picks the same one.
bool _answeredBefore(Rating a, Rating b) {
  final at = a.ratedAt, bt = b.ratedAt;
  if (at != null && bt != null) {
    if (at.isBefore(bt)) return true;
    if (bt.isBefore(at)) return false;
  } else if (at != null) {
    return true;
  } else if (bt != null) {
    return false;
  }
  return a.token.compareTo(b.token) < 0;
}

/// Who [r] pays: the repair's technician or the bill's salesperson. Empty
/// for nobody: no name on it, its record not known yet, or a repair only
/// outside labour did (they are paid on the Outside labour page).
String rewardKey(
  Rating r, {
  required ServiceOrder? Function(String orderId) orderOf,
  required Sale? Function(String saleId) saleOf,
}) {
  if (r.isSale) return salespersonKey(saleOf(r.saleId));
  final order = orderOf(r.orderId);
  return order == null || order.outsideOnly ? '' : technicianKey(order);
}

/// Every staff member with anything earned or paid, by key. [orderOf]
/// and [saleOf] find a rating's repair or bill (null when not known: it
/// earns for nobody until it is). A job earns once, from its earliest
/// answered rating ([countedRatingTokens]). Most due first.
List<RewardWallet> rewardWallets({
  required Iterable<Rating> ratings,
  required ServiceOrder? Function(String orderId) orderOf,
  required Sale? Function(String saleId) saleOf,
  required List<RatingRewardRates> rates,
  required Iterable<RewardPayout> payouts,
}) {
  final earned = <String, num>{};
  final count = <String, int>{};
  final paid = <String, num>{};
  final names = <String, String>{};
  final counted = countedRatingTokens(ratings);
  for (final r in ratings) {
    if (!counted.contains(r.token)) continue;
    final amount = rewardForRating(r, rates);
    if (amount <= 0) continue;
    final key = rewardKey(r, orderOf: orderOf, saleOf: saleOf);
    if (key.isEmpty) continue;
    earned[key] = (earned[key] ?? 0) + amount;
    count[key] = (count[key] ?? 0) + 1;
    final name =
        (r.isSale ? saleOf(r.saleId)?.soldBy : orderOf(r.orderId)?.technician)
            ?.trim() ??
        '';
    if (name.isNotEmpty) names.putIfAbsent(key, () => name);
  }
  for (final p in payouts) {
    if (p.staffKey.isEmpty || p.amount <= 0) continue;
    paid[p.staffKey] = (paid[p.staffKey] ?? 0) + p.amount;
    if (p.staffName.isNotEmpty) {
      names.putIfAbsent(p.staffKey, () => p.staffName);
    }
  }
  final out = [
    for (final key in {...earned.keys, ...paid.keys})
      RewardWallet(
        key: key,
        name: names[key] ?? '',
        earned: earned[key] ?? 0,
        paid: paid[key] ?? 0,
        rewarded: count[key] ?? 0,
      ),
  ];
  out.sort((a, b) {
    final byDue = b.due.compareTo(a.due);
    if (byDue != 0) return byDue;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return out;
}

/// The wallet for [key], or an empty one.
RewardWallet walletFor(String key, List<RewardWallet> wallets) =>
    wallets.where((w) => w.key == key).firstOrNull ??
    RewardWallet(key: key, name: '', earned: 0, paid: 0, rewarded: 0);

/// The payouts to [key], newest first.
/// The rating reward paid to [key] in [year]/[month], by the day each
/// payment was made (local time): the line on their payslip (flow review
/// 43). The money stays apart from the salary.
num rewardPaidIn(
  String key,
  Iterable<RewardPayout> payouts, {
  required int year,
  required int month,
}) {
  num total = 0;
  for (final p in payouts) {
    if (p.staffKey != key) continue;
    final at = p.at.toLocal();
    if (at.year == year && at.month == month) total += p.amount;
  }
  return total;
}

List<RewardPayout> payoutsTo(String key, Iterable<RewardPayout> payouts) =>
    payouts.where((p) => p.staffKey == key).toList()
      ..sort((a, b) => b.at.compareTo(a.at));

/// Why a payout cannot be made, or null.
enum PayoutBlock { noAmount, moreThanDue }

PayoutBlock? payoutBlock(num amount, RewardWallet wallet) {
  if (amount <= 0) return PayoutBlock.noAmount;
  if (amount > wallet.due) return PayoutBlock.moreThanDue;
  return null;
}

/// The id of the next payout to [staffKey], made from the payouts already on
/// the server ([paidIds]). Two phones paying the same person from the same
/// starting point make the same id, so the second one finds it taken and is
/// refused instead of paying twice. After an undo the set is different, so
/// the id is new again.
String nextRewardPayoutId(String staffKey, Iterable<String> paidIds) {
  final ids = paidIds.toList()..sort();
  return 'pay-${_fnv32(staffKey)}-${_fnv32(ids.join('|'))}-${ids.length}';
}

String _fnv32(String text) {
  var h = 0x811c9dc5;
  for (final unit in text.codeUnits) {
    h ^= unit;
    h = (h * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16).padLeft(8, '0');
}
