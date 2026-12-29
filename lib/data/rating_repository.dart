/// WHERE RATINGS COME FROM
///
/// Two sides, because two different people use them:
///
/// - [RatingRepository] is the shop's: ask for a rating on a finished job,
///   and read the answers. Belongs to one shop, built and thrown away with it.
/// - [PublicRatings] is the customer's: open one rating by its token and
///   answer it. No account, no shop — it lives above the shop in the app.
///
/// The rules are in `domain/ratings/rating.dart`; both sides go through them,
/// and `firestore.rules` says the same again for anybody who skips the app.
library;

import 'package:flutter/foundation.dart';

import '../domain/expenses/expense.dart';
import '../domain/ratings/rating.dart';
import '../domain/ratings/rating_rewards.dart';
import '../domain/ratings/rating_parts.dart';
import '../domain/sales/sale.dart';
import '../domain/service/service_order.dart';
import 'expense_repository.dart';

abstract class RatingRepository extends ChangeNotifier {
  /// This shop's ratings, answered and waiting.
  List<Rating> get ratings;
  bool get loading;
  String? get error;

  Future<void> load();

  /// The request already made for [orderId], if any.
  Rating? forOrder(String orderId);

  /// Ask for a rating on [order]. One link per job: asking again returns the
  /// request already made. Throws [RatingNotAllowed] for a job not finished.
  /// [choices] are the shop's ready answers (Settings), put on the request
  /// when they are not the usual ones.
  Future<Rating> requestFor(
    ServiceOrder order, {
    required String shopName,
    List<String>? choices,
  });

  /// The request already made for the bill [saleId], if any.
  Rating? forSale(String saleId);

  /// The same for a finished bill. Throws [SaleRatingNotAllowed] otherwise.
  Future<Rating> requestForSale(
    Sale sale, {
    required String shopName,
    List<String>? choices,
  });

  /// Rating rewards paid to staff. Owner only: empty until [loadPayouts].
  List<RewardPayout> get payouts;

  /// Starts reading the payouts. Call it on the owner's pages only (staff
  /// cannot read them, firestore.rules).
  Future<void> loadPayouts();

  /// Starts reading only the payouts to [uid]: what a staff member may read
  /// (firestore.rules), for the "to collect" figure on their My day card.
  /// Nothing more is read once [loadPayouts] has read them all.
  Future<void> loadMyPayouts(String uid);

  /// The payouts asked for have been read (false before, and when the
  /// rules refused them): only then is "earned less paid" true.
  bool get payoutsRead;

  /// Pays [payout] out: the record, and a "Staff reward" expense for the
  /// same amount, so the cash book and Reports count it once. The two are
  /// saved together or not at all, and need internet ([NeedsInternet]; the
  /// owner's rule for money out of a wallet). With [earned], what is due is
  /// worked out again at that moment ([RewardMoreThanDue]).
  Future<void> payReward(
    RewardPayout payout, {
    num? earned,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  });

  /// Takes a payout back: the record and its expense, both.
  Future<void> undoPayout(
    RewardPayout payout, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  });
}

/// The "Staff reward" expense of [payout], with the id [id].
Expense rewardExpense(RewardPayout payout, String id) => Expense(
  id: id,
  amount: payout.amount,
  kind: kStaffRewardKind,
  spentAt: payout.at,
  method: payout.method,
  note: payout.staffName.isEmpty
      ? 'Rating reward'
      : 'Rating reward: ${payout.staffName}',
  link: '$kRatingRewardLink${payout.id}',
);

/// More than is still due now: somebody paid from another phone meanwhile.
class RewardMoreThanDue implements Exception {
  const RewardMoreThanDue(this.due);
  final num due;
  @override
  String toString() => 'Only $due is still due.';
}

/// Refuses [payout] when, with what is [paid] already, it goes over what was
/// [earned]. No [earned], no check.
void checkRewardDue(
  RewardPayout payout,
  Iterable<RewardPayout> paid,
  num? earned,
) {
  if (earned == null) return;
  var due = earned;
  for (final p in paid) {
    if (p.staffKey == payout.staffKey) due -= p.amount;
  }
  if (payout.amount > due) throw RewardMoreThanDue(due > 0 ? due : 0);
}

/// A payout the expense rules refused (an amount of 0, staff paying).
class RewardNotPaid implements Exception {
  const RewardNotPaid(this.block);
  final ExpenseBlock block;
  @override
  String toString() => 'The reward could not be paid ($block).';
}

/// The customer's side: one rating, by token.
abstract class PublicRatings {
  /// Null when there is no rating under [token].
  Future<Rating?> fetch(String token);

  /// Null when saved; otherwise why not.
  /// [partStars] and [picked]: what was said about each part, if anything.
  Future<RatingRefusal?> answer(
    String token,
    int? stars,
    String comment, {
    Map<RatingPart, int> partStars = const {},
    List<String> picked = const [],
    bool atCounter = false,
  });
}

class RatingNotAllowed implements Exception {
  const RatingNotAllowed(this.status);
  final String status;
  @override
  String toString() =>
      'A job that is "$status" is not finished, so it '
      'cannot be rated yet.';
}

class SaleRatingNotAllowed implements Exception {
  const SaleRatingNotAllowed();
  @override
  String toString() => 'This bill is not finished, so it cannot be rated yet.';
}

/// Both sides in memory, sharing one list — what the tests drive, and what
/// the app uses when there is no shop or no Firebase.
class InMemoryRatingStore extends ChangeNotifier
    implements RatingRepository, PublicRatings {
  InMemoryRatingStore({
    this.shopId = 'local',
    List<Rating>? seed,
    List<RewardPayout>? payouts,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _ratings = [...?seed];
    _payouts = [...?payouts];
  }

  final String shopId;
  final DateTime Function() _clock;

  /// The customer's side of this store, as a plain object. Provided on its
  /// own because `Provider` will not hand out a listenable as a plain value.
  late final PublicRatings public = _InMemoryPublic(this);
  late List<Rating> _ratings;
  late List<RewardPayout> _payouts;
  var _nextPayout = 0;

  @override
  List<Rating> get ratings =>
      List.unmodifiable(_ratings.where((r) => r.shopId == shopId));

  @override
  bool get loading => false;

  @override
  String? get error => null;

  @override
  Future<void> load() async {}

  @override
  Rating? forOrder(String orderId) {
    for (final r in _ratings) {
      if (r.shopId == shopId && r.orderId == orderId) return r;
    }
    return null;
  }

  @override
  Future<Rating> requestFor(
    ServiceOrder order, {
    required String shopName,
    List<String>? choices,
  }) async {
    if (!canRequestRating(order)) throw RatingNotAllowed(order.status);
    final existing = forOrder(order.id);
    if (existing != null) return existing;
    final r = ratingRequestFor(
      order: order,
      shopId: shopId,
      shopName: shopName,
      now: _clock(),
      choices: choices,
    );
    _ratings = [..._ratings, r];
    notifyListeners();
    return r;
  }

  @override
  Rating? forSale(String saleId) => _ratings
      .where((r) => r.shopId == shopId && r.isSale && r.saleId == saleId)
      .firstOrNull;

  @override
  Future<Rating> requestForSale(
    Sale sale, {
    required String shopName,
    List<String>? choices,
  }) async {
    if (!canRateSale(sale)) throw const SaleRatingNotAllowed();
    final existing = forSale(sale.id);
    if (existing != null) return existing;
    final r = ratingRequestForSale(
      sale: sale,
      shopId: shopId,
      shopName: shopName,
      now: _clock(),
      choices: choices,
    );
    _ratings = [..._ratings, r];
    notifyListeners();
    return r;
  }

  @override
  List<RewardPayout> get payouts => List.unmodifiable(_payouts);

  @override
  Future<void> loadPayouts() async {}

  @override
  Future<void> loadMyPayouts(String uid) async {}

  @override
  bool get payoutsRead => true;

  @override
  Future<void> payReward(
    RewardPayout payout, {
    num? earned,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    final id = payout.id.isEmpty ? 'payout-${_nextPayout++}' : payout.id;
    final p = RewardPayout(
      id: id,
      staffKey: payout.staffKey,
      staffName: payout.staffName,
      amount: payout.amount,
      at: payout.at,
      method: payout.method,
      by: payout.by,
      note: payout.note,
    );
    checkRewardDue(p, _payouts, earned);
    final expenseId = expenses.newId();
    final block = await expenses.save(
      rewardExpense(p, expenseId),
      actor,
      viaLink: true,
    );
    if (block != null) throw RewardNotPaid(block);
    _payouts = [..._payouts, p.withExpense(expenseId)];
    notifyListeners();
  }

  @override
  Future<void> undoPayout(
    RewardPayout payout, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    if (payout.expenseId.isNotEmpty) {
      await expenses.delete(payout.expenseId, actor, viaLink: true);
    }
    _payouts = [
      for (final p in _payouts)
        if (p.id != payout.id) p,
    ];
    notifyListeners();
  }

  @override
  Future<Rating?> fetch(String token) async {
    for (final r in _ratings) {
      if (r.token == token) return r;
    }
    return null;
  }

  @override
  Future<RatingRefusal?> answer(
    String token,
    int? stars,
    String comment, {
    Map<RatingPart, int> partStars = const {},
    List<String> picked = const [],
    bool atCounter = false,
  }) async {
    final i = _ratings.indexWhere((r) => r.token == token);
    if (i < 0) return RatingRefusal.notFound;
    final refusal = validateAnswer(_ratings[i], stars, comment);
    if (refusal != null) return refusal;
    _ratings = [..._ratings]
      ..[i] = _ratings[i].answeredWith(
        stars!,
        comment.trim(),
        _clock(),
        partStars: {...partStars},
        picked: [...picked],
      );
    // Answered at the counter: earns nothing (flow review #8).
    if (atCounter) _ratings[i] = _ratings[i].markedAtCounter();
    notifyListeners();
    return null;
  }
}

class _InMemoryPublic implements PublicRatings {
  _InMemoryPublic(this._store);
  final InMemoryRatingStore _store;

  @override
  Future<Rating?> fetch(String token) => _store.fetch(token);

  @override
  Future<RatingRefusal?> answer(
    String token,
    int? stars,
    String comment, {
    Map<RatingPart, int> partStars = const {},
    List<String> picked = const [],
    bool atCounter = false,
  }) => _store.answer(
    token,
    stars,
    comment,
    partStars: partStars,
    picked: picked,
    atCounter: atCounter,
  );
}
