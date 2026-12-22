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
import '../domain/service/service_order.dart';
import 'expense_repository.dart';
import 'firestore_errors.dart';
import 'firestore_paths.dart';
import 'rating_repository.dart';

class FirestoreRatingStore extends ChangeNotifier implements RatingRepository {
  FirestoreRatingStore({required this.scope});

  final ShopScope scope;

  List<Rating> _ratings = const [];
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
    _subscription = scope.ratings.snapshots().listen(
      (snapshot) {
        _ratings = [
          for (final doc in snapshot.docs) Rating.fromMap(doc.id, doc.data()),
        ];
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
    required ExpenseRepository expenses,
    required ExpenseActor actor,
  }) async {
    // The id is made here, on the phone, so a payout saved without internet
    // and sent later is still one payout.
    final ref = payout.id.isEmpty
        ? scope.ratingRewardPayouts.doc()
        : scope.ratingRewardPayouts.doc(payout.id);
    final p = RewardPayout(
      id: ref.id,
      staffKey: payout.staffKey,
      staffName: payout.staffName,
      amount: payout.amount,
      at: payout.at,
      method: payout.method,
      by: payout.by,
    );
    final expenseId = await rewardExpense(p, expenses, actor);
    final stored = p.withExpense(expenseId);
    // Shown at once, before the server answers.
    _payouts = [
      for (final x in _payouts)
        if (x.id != stored.id) x,
      stored,
    ];
    notifyListeners();
    await localWrite(ref.set(stored.toMap()));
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
      for (final x in _payouts)
        if (x.id != payout.id) x,
    ];
    notifyListeners();
    await localWrite(scope.ratingRewardPayouts.doc(payout.id).delete());
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _payoutSub?.cancel();
    _myPayoutSub?.cancel();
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
    Map<String, bool> answers = const {},
    List<String> reasons = const [],
  }) async {
    final a = cleanAnswers(answers);
    final r = stars == null
        ? const <String>[]
        : cleanReasons(reasons, stars: stars);
    try {
      return await _answer(token, stars, comment, a, r);
    } on FirebaseException catch (e) {
      // A database whose rules do not know the extra answers yet refuses
      // the whole write: the stars and the comment still go, alone.
      if ((a.isEmpty && r.isEmpty) || e.code != 'permission-denied') rethrow;
      return _answer(token, stars, comment, const {}, const []);
    }
  }

  Future<RatingRefusal?> _answer(
    String token,
    int? stars,
    String comment,
    Map<String, bool> answers,
    List<String> reasons,
  ) {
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
        if (answers.isNotEmpty) 'answers': answers,
        if (reasons.isNotEmpty) 'reasons': reasons,
      });
      return null;
    });
  }
}
