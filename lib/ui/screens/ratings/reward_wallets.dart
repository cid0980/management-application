import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../../data/rating_repository.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/ratings/rating.dart';
import '../../../domain/ratings/rating_rewards.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/settings/rating_reward_rates.dart';

T? _maybe<T>(BuildContext context, {bool listen = true}) {
  try {
    return Provider.of<T>(context, listen: listen);
  } on ProviderNotFoundException {
    return null;
  }
}

/// Records asked for already, per store: each is read once, not on every
/// build.
final _asked = Expando<Set<String>>();

/// My wallet is in the menus only where the owner ever set an amount: a shop
/// that gives no rewards has no page about them.
bool rewardsEverSet(BuildContext context) =>
    _maybe<SettingsRepository>(context)?.settings.ratingRewards
        .any((r) => r.anything) ??
    false;

/// THE SAME WALLETS EVERYWHERE
///
/// The Ratings page, the Staff page, a wallet, My day and the assistant all
/// take their sums from here, so no two pages can show a different amount.
///
/// Who earned a rating is read from its repair or bill. The lists keep only
/// the newest records, so an older one that earned something is fetched
/// once; until it is in, its rating counts for nobody.
class RewardData {
  const RewardData({
    required this.wallets,
    required this.rates,
    required this.jobOf,
    required this.billOf,
    this.payoutsKnown = true,
    this.counted,
  });

  /// The ratings that may earn ([countedRatingTokens]): one per job. Null
  /// means every rating may.
  final Set<String>? counted;

  final List<RewardWallet> wallets;

  /// The payments made have been read. Until then each wallet's paid is 0
  /// and its due the whole reward, so paid and due are shown as "–" and
  /// Pay waits, as on My day and the wallet page (flow review 34).
  final bool payoutsKnown;
  final List<RatingRewardRates> rates;
  final ServiceOrder? Function(String id) jobOf;
  final Sale? Function(String id) billOf;

  /// Who [r] pays; '' for nobody.
  String keyOf(Rating r) => rewardKey(r, orderOf: jobOf, saleOf: billOf);

  /// Rupees [r] paid somebody; 0 when it paid nobody.
  /// A second rating of a job that already earned pays nobody (R-129).
  int amountOf(Rating r) {
    final only = counted;
    if (only != null && !only.contains(r.token)) return 0;
    return keyOf(r).isEmpty ? 0 : rewardForRating(r, rates);
  }

  /// Null when this app has no ratings or settings (a test without them).
  static RewardData? of(BuildContext context, {bool listen = true}) {
    final ratings = _maybe<RatingRepository>(context, listen: listen);
    final settings = _maybe<SettingsRepository>(context, listen: listen);
    if (ratings == null || settings == null) return null;
    final jobs = _maybe<ServiceRepository>(context, listen: listen);
    final bills = _maybe<SalesRepository>(context, listen: listen);
    final rates = settings.settings.ratingRewards;
    ServiceOrder? jobOf(String id) => jobs?.byId(id);
    Sale? billOf(String id) => bills?.byId(id);
    final earning = [
      for (final r in ratings.ratings)
        if (rewardForRating(r, rates) > 0) r,
    ];
    if (jobs != null) {
      _fetch(jobs, [
        for (final r in earning)
          if (!r.isSale && jobs.byId(r.orderId) == null) r.orderId,
      ], jobs.fetchById);
    }
    if (bills != null) {
      _fetch(bills, [
        for (final r in earning)
          if (r.isSale && bills.byId(r.saleId) == null) r.saleId,
      ], bills.fetchById);
    }
    return RewardData(
      wallets: rewardWallets(
        ratings: ratings.ratings,
        orderOf: jobOf,
        saleOf: billOf,
        rates: rates,
        payouts: ratings.payouts,
      ),
      rates: rates,
      jobOf: jobOf,
      billOf: billOf,
      payoutsKnown: ratings.payoutsRead,
      counted: countedRatingTokens(ratings.ratings),
    );
  }

  static void _fetch(
    Object store,
    Iterable<String> ids,
    Future<Object?> Function(String) get,
  ) {
    final asked = _asked[store] ??= {};
    final missing = {
      for (final id in ids)
        if (id.isNotEmpty && !asked.contains(id)) id,
    };
    if (missing.isEmpty) return;
    asked.addAll(missing);
    // After this frame: fetching notifies, and a notify during build throws.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      for (final id in missing) {
        try {
          await get(id);
        } catch (_) {
          // No internet: its rating counts for nobody until it is read, so
          // it is asked for again at the next build, not only after the
          // app is opened again (R-135). A job that is not there (null)
          // stays asked: asking again would find nothing either.
          asked.remove(id);
        }
      }
    });
  }
}
