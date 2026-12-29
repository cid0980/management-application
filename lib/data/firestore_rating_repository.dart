/// RATINGS, OUT OF FIRESTORE
///
/// `ratings/{token}`, top-level — see `kRatings` for why. The shop's side
/// listens to its own through `ShopScope.ratings`; the customer's side reads
/// and answers exactly one document by its token.
///
/// **One link per job.** Asking checks this shop's ratings for the order
/// first, both the list already loaded and a fresh query, so a second tap or
/// a second till gets the same link back.
///
/// **The answer is written once, by the server's clock.** The read and the
/// write are one transaction, and `firestore.rules` refuses a second answer
/// even from a client that skips this code.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/expenses/expense.dart';
import '../domain/ratings/rating.dart';
import '../domain/ratings/rating_rewards.dart';
import '../domain/ratings/rating_parts.dart';
import '../domain/sales/sale.dart';
import '../domain/service/service_order.dart';
import 'expense_repository.dart';
import 'offline_write.dart';
import 'firestore_errors.dart';
import 'firestore_paths.dart';
import 'rating_repository.dart';

class FirestoreRatingStore extends ChangeNotifier implements RatingRepository {
  FirestoreRatingStore({required this.scope});

  final ShopScope scope;

  List<Rating> _ratings = const [];
  List<Rating> _raw = const [];
  Set<String> _counter = const {};
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _counterSub;

  Rating _marked(Rating r) =>
      _counter.contains(r.token) ? r.markedAtCounter() : r;
  bool _loading = true;
  String? _error;
  bool _listening = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _payoutSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _myPayoutSub;
  List<RewardPayout> _payouts = const [];
  bool _payoutsRead = false;

  @override
  bool get payoutsRead => _payoutsRead;

  @override
  List<Rating> get ratings => List.unmodifiable(_ratings);

  @override
  bool get loading => _loading;

  @override
  String? get error => _error;

  @override
  Future<void> load() async {
    if (_listening) return;
    _listening = true;
    // Ratings answered at the counter (flow review #8): marked so they earn
    // nothing.
    _counterSub = scope.counterRatings.snapshots().listen((snapshot) {
      _counter = {for (final d in snapshot.docs) d.id};
      _ratings = [for (final r in _raw) _marked(r)];
      notifyListeners();
    }, onError: (Object _) {});
    _subscription = scope.ratings.snapshots().listen(
      (snapshot) {
        _raw = [
          for (final doc in snapshot.docs) Rating.fromMap(doc.id, doc.data()),
        ];
        _ratings = [for (final r in _raw) _marked(r)];
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = describeFirestoreError(e, 'ratings');
        notifyListeners();
      },
    );
  }

  @override
  Rating? forOrder(String orderId) {
    for (final r in _ratings) {
      if (r.orderId == orderId) return r;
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
    final loaded = forOrder(order.id);
    if (loaded != null) return loaded;
    final existing = await scope.ratings
        .where('orderId', isEqualTo: order.id)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      final d = existing.docs.first;
      return Rating.fromMap(d.id, d.data());
    }
    final request = ratingRequestFor(
      order: order,
      shopId: scope.shopId,
      shopName: shopName,
      now: DateTime.now(),
      choices: choices,
    );
    await localWrite(scope.rating(request.token).set(request.toRequestMap()));
    return request;
  }

  @override
  Rating? forSale(String saleId) =>
      _ratings.where((r) => r.isSale && r.saleId == saleId).firstOrNull;

  @override
  Future<Rating> requestForSale(
    Sale sale, {
    required String shopName,
    List<String>? choices,
  }) async {
    if (!canRateSale(sale)) throw const SaleRatingNotAllowed();
    final loaded = forSale(sale.id);
    if (loaded != null) return loaded;
    final existing = await scope.ratings
        .where('saleId', isEqualTo: sale.id)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      final d = existing.docs.first;
      return Rating.fromMap(d.id, d.data());
    }
    final request = ratingRequestForSale(
      sale: sale,
      shopId: scope.shopId,
      shopName: shopName,
      now: DateTime.now(),
      choices: choices,
    );
    await localWrite(scope.rating(request.token).set(request.toRequestMap()));
    return request;
  }

  @override
  List<RewardPayout> get payouts => List.unmodifiable(_payouts);

  @override
  Future<void> loadPayouts() async {
    if (_payoutSub != null) return;
    _payoutSub = scope.ratingRewardPayouts.snapshots().listen(
      (snapshot) {
        _payoutsRead = true;
        _payouts = [
          for (final doc in snapshot.docs)
            RewardPayout.fromMap(doc.id, doc.data()),
        ];
        notifyListeners();
      },
      // Staff are refused by the rules: they simply see no payouts.
      onError: (Object _) {},
    );
  }

  @override
  Future<void> loadMyPayouts(String uid) async {
    if (_payoutSub != null || _myPayoutSub != null || uid.isEmpty) return;
    _myPayoutSub = scope.ratingRewardPayouts
        .where('staffKey', isEqualTo: 'uid:$uid')
        .snapshots()
        .listen(
          (snapshot) {
            // The owner's full list, once read, is the one that stands.
            if (_payoutSub != null) return;
            _payoutsRead = true;
            _payouts = [
              for (final doc in snapshot.docs)
                RewardPayout.fromMap(doc.id, doc.data()),
            ];
            notifyListeners();
          },
          // Rules not deployed yet, or no internet: no payouts, and the card
          // shows no figure rather than a wrong one.
          onError: (Object _) {},
        );
  }

  @override
  Future<void> payReward(
    RewardPayout payout, {
    num? earned,
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    final expenseRef = scope.payrollExpenses.doc();
    if (!actor.isAdmin) throw const RewardNotPaid(ExpenseBlock.adminOnly);
    late RewardPayout p;
    await _online(() async {
      // As the server has it now, not as this phone last saw it: another
      // phone may have paid already.
      final now = await scope.ratingRewardPayouts
          .where('staffKey', isEqualTo: payout.staffKey)
          .get(const GetOptions(source: Source.server));
      final paid = [
        for (final d in now.docs) RewardPayout.fromMap(d.id, d.data()),
      ];
      checkRewardDue(payout, paid, earned);
      // The id follows from what was paid before: a second phone paying from
      // the same point gets the same id and is refused below.
      final ref = scope.ratingRewardPayouts.doc(
        payout.id.isNotEmpty
            ? payout.id
            : nextRewardPayoutId(payout.staffKey, [for (final x in paid) x.id]),
      );
      p = RewardPayout(
        id: ref.id,
        staffKey: payout.staffKey,
        staffName: payout.staffName,
        amount: payout.amount,
        at: payout.at,
        method: payout.method,
        by: payout.by,
        expenseId: expenseRef.id,
        note: payout.note,
      );
      final expense = rewardExpense(p, expenseRef.id);
      final block = expenseSaveBlock(expense, actor, isNew: true);
      if (block != null) throw RewardNotPaid(block);
      // Both or neither, and only if nobody paid from this same point in
      // the meantime. A transaction, so it is refused offline instead of
      // waiting on the phone.
      await scope.firestore.runTransaction((tx) async {
        final taken = await tx.get(ref);
        if (taken.exists) {
          // Paid from another phone just now: say what is left, and the
          // next try (with that payout in the list) gets a new id.
          var due = earned ?? 0;
          for (final x in [
            ...paid,
            RewardPayout.fromMap(ref.id, taken.data() ?? {}),
          ]) {
            if (x.staffKey == payout.staffKey) due -= x.amount;
          }
          throw RewardMoreThanDue(due > 0 ? due : 0);
        }
        tx
          ..set(ref, p.toMap())
          ..set(expenseRef, stampExpense(expense, null, actor).toMap());
      });
    });
    _show([
      for (final x in _payouts)
        if (x.id != p.id) x,
      p,
    ]);
  }

  @override
  Future<void> undoPayout(
    RewardPayout payout, {
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    if (!actor.isAdmin) throw const RewardNotPaid(ExpenseBlock.adminOnly);
    await _online(
      () => scope.firestore.runTransaction((tx) async {
        // By its id, not looked up in the loaded expenses: those keep only
        // the newest, and an older one would be left behind as money out.
        if (payout.expenseId.isNotEmpty) {
          tx.delete(scope.payrollExpenses.doc(payout.expenseId));
        }
        tx.delete(scope.ratingRewardPayouts.doc(payout.id));
      }),
    );
    _show([
      for (final x in _payouts)
        if (x.id != payout.id) x,
    ]);
  }

  void _show(List<RewardPayout> payouts) {
    _payouts = payouts;
    notifyListeners();
  }

  Future<void> _online(Future<void> Function() act) async {
    if (ShopOnline.isOffline) throw const NeedsInternet(kNeedsInternetReward);
    try {
      await act();
    } catch (e) {
      if (isOfflineError(e)) throw const NeedsInternet(kNeedsInternetReward);
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _payoutSub?.cancel();
    _myPayoutSub?.cancel();
    _counterSub?.cancel();
    super.dispose();
  }
}

class FirestorePublicRatings implements PublicRatings {
  FirestorePublicRatings({required this.firestore});

  final FirebaseFirestore firestore;

  @override
  Future<Rating?> fetch(String token) async {
    final snap = await publicRating(firestore, token).get();
    final data = snap.data();
    return data == null ? null : Rating.fromMap(snap.id, data);
  }

  @override
  Future<RatingRefusal?> answer(
    String token,
    int? stars,
    String comment, {
    Map<RatingPart, int> partStars = const {},
    List<String> picked = const [],
    bool atCounter = false,
  }) {
    final ref = publicRating(firestore, token);
    return firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data();
      if (data == null) return RatingRefusal.notFound;
      final refusal = validateAnswer(
        Rating.fromMap(snap.id, data),
        stars,
        comment,
      );
      if (refusal != null) return refusal;
      tx.update(ref, {
        'stars': stars,
        'comment': comment.trim(),
        'ratedAt': FieldValue.serverTimestamp(),
        if (partStars.isNotEmpty)
          'partStars': {for (final e in partStars.entries) e.key.name: e.value},
        if (picked.isNotEmpty) 'picked': picked,
      });
      // Answered on the shop's own phone: the shop keeps it on its list,
      // and it earns no reward (flow review #8).
      final shopId = (data['shopId'] ?? '').toString();
      if (atCounter && shopId.isNotEmpty) {
        tx.set(
          firestore
              .collection(kShopsCollection)
              .doc(shopId)
              .collection(kCounterRatings)
              .doc(token),
          {'at': FieldValue.serverTimestamp()},
        );
      }
      return null;
    });
  }
}
