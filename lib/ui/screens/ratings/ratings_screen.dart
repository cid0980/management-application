import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../widgets/rise_in.dart';
import '../../../data/rating_repository.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/money.dart';
import '../../../domain/common/search.dart';
import '../../../domain/ratings/rating.dart';
import '../../../domain/ratings/rating_rewards.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/settings/rating_reward_rates.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import 'rate_screen.dart' show ratingQuestionText, ratingReasonText;
import 'reward_pay_sheet.dart';
import '../../widgets/loading.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shop_ui.dart';

/// WHAT CUSTOMERS SAID — admin only
///
/// The average counts answers only (a link nobody opened is not a zero), and
/// the response rate is shown next to it, because an average of five from two
/// answers out of forty links is a different story from five out of forty.
///
/// Each rating belongs to the technician of its repair job. The job is looked
/// up here, when the list is shown, so the customer's page never carries a
/// staff name and the rating record needs nothing new. A job outside the
/// loaded list is fetched once, then kept for the session.
///
/// Under the stars (owner, 2026-12-22): what the optional questions said
/// (yes in per cent) and the reasons tapped most, for everyone or for the
/// technician picked; and each staff member's rating rewards with Pay.
class RatingsScreen extends StatefulWidget {
  const RatingsScreen({super.key});

  @override
  State<RatingsScreen> createState() => _RatingsScreenState();
}

class _RatingsScreenState extends State<RatingsScreen> {
  /// The technician whose ratings are shown; null for everyone.
  String? _only;

  /// What is typed in the search box: narrows the ratings listed, not the
  /// average above them.
  String _query = SearchMemory.read('ratings');

  /// Jobs already asked of the server, so each is fetched at most once.
  final _asked = <String>{};

  @override
  void initState() {
    super.initState();
    // The owner's page: the payouts are theirs to read.
    context.read<RatingRepository>().loadPayouts();
  }

  /// The rating reward amounts saved over time; none without settings.
  List<RatingRewardRates> _rates(BuildContext context) {
    try {
      return context.watch<SettingsRepository>().settings.ratingRewards;
    } on ProviderNotFoundException {
      return const [];
    }
  }

  ServiceRepository? _jobs(BuildContext context) {
    try {
      return context.watch<ServiceRepository>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _fetchMissing(ServiceRepository jobs, List<Rating> ratings) {
    final missing = <String>{
      for (final r in ratings)
        if (r.orderId.isNotEmpty &&
            !_asked.contains(r.orderId) &&
            jobs.byId(r.orderId) == null)
          r.orderId,
    };
    if (missing.isEmpty) return;
    _asked.addAll(missing);
    // After this frame: fetching notifies, and a notify during build throws.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final id in missing) {
        jobs.fetchById(id).catchError((Object _) => null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final repo = context.watch<RatingRepository>();
    final jobs = _jobs(context);
    if (repo.loading && repo.ratings.isEmpty) {
      return LoadingWords(first: context.l10n.loadingRatings);
    }
    if (repo.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(repo.error!, textAlign: TextAlign.center),
        ),
      );
    }
    final everyone = sortedForAdmin(repo.ratings);
    if (everyone.isEmpty) {
      return EmptyState(icon: SolarIconsOutline.star, title: l10n.ratingsEmpty);
    }
    if (jobs != null) _fetchMissing(jobs, everyone);
    ServiceOrder? jobOf(String id) => jobs?.byId(id);
    final groups = ratingsByTechnician(everyone, jobOf);
    final named = groups.any((g) => g.key.isNotEmpty);
    final chosen = groups.where((g) => g.key == _only).firstOrNull;
    // A filter for someone no longer in the list shows everyone again.
    final all = chosen == null
        ? everyone
        : everyone.where(chosen.ratings.contains).toList();
    String nameOf(TechnicianRatings g) => g.key.isEmpty
        ? l10n.ratingsNoTechnician
        : (g.name.isEmpty ? l10n.technician : g.name);
    final s = summarize(all);
    final details = detailsOf(all);
    final rates = _rates(context);
    final wallets = rewardWallets(
      ratings: everyone,
      orderOf: jobOf,
      rates: rates,
      payouts: repo.payouts,
    );
    final rewardsOn =
        (named && rates.any((r) => r.anything)) || wallets.isNotEmpty;
    final listed = all
        .where(
          (r) => matchesQuery(_query, [
            r.customerFirstName,
            r.device,
            r.orderNumber,
            r.comment,
            jobOf(r.orderId)?.technician,
          ]),
        )
        .toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: riseEach([
        if (chosen != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.ratingsShowingFor(nameOf(chosen)),
                    key: const Key('ratings-showing-for'),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                TextButton.icon(
                  key: const Key('tech-all'),
                  onPressed: () => setState(() => _only = null),
                  icon: const Icon(SolarIconsOutline.closeCircle, size: 18),
                  label: Text(l10n.all),
                ),
              ],
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Shares the width with the bars: a long line in Tamil wraps
                // here instead of squeezing the bars to nothing.
                Flexible(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.ratingsAverage,
                        style: theme.textTheme.labelLarge,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s.average == null
                                ? '–'
                                : s.average!.toStringAsFixed(1),
                            key: const Key('ratings-average'),
                            style: theme.textTheme.headlineMedium,
                          ),
                          if (s.average != null)
                            Icon(
                              SolarIconsBold.star,
                              size: 28,
                              color: Colors.amber.shade700,
                            ),
                        ],
                      ),
                      Text(
                        s.answered == 0
                            ? l10n.ratingsNoAnswerYet
                            : l10n.ratingsSummary(s.answered, s.sent),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      for (var star = 5; star >= 1; star--)
                        _Bar(
                          star: star,
                          count: s.byStars[star - 1],
                          of: s.answered,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (named) ...[
          const SizedBox(height: 8),
          Card(
            key: const Key('ratings-by-technician'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Text(
                      l10n.ratingsByTechnician,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
                    child: Text(
                      l10n.ratingsTapToFilter,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  for (final g in groups)
                    _TechnicianRow(
                      key: Key(g.key.isEmpty ? 'tech-none' : 'tech-${g.key}'),
                      name: nameOf(g),
                      summary: g.summary,
                      selected: g.key == chosen?.key && chosen != null,
                      onTap: () =>
                          setState(() => _only = _only == g.key ? null : g.key),
                    ),
                ],
              ),
            ),
          ),
        ],
        if (!details.isEmpty) ...[
          const SizedBox(height: 8),
          _DetailsCard(details: details),
        ],
        // Rewards go to the technician of a job: with nobody named on any
        // job there is nobody to reward, and nothing is said.
        if (named || wallets.isNotEmpty) const SizedBox(height: 8),
        if (rewardsOn)
          _RewardsCard(
            wallets: [
              for (final w in wallets)
                if (chosen == null || w.key == chosen.key) w,
            ],
            nameOf: (w) => w.name.isEmpty ? l10n.technician : w.name,
          )
        else if (named)
          Card(
            key: const Key('rewards-off'),
            child: ListTile(
              leading: const Icon(SolarIconsOutline.wallet),
              title: Text(l10n.ratingRewardsTitle),
              subtitle: Text(l10n.ratingRewardsOffHint),
              trailing: TextButton(
                key: const Key('rewards-set-up'),
                onPressed: () => context.go('/admin/settings/ratingRewards'),
                child: Text(l10n.ratingRewardsSetUp),
              ),
            ),
          ),
        const SizedBox(height: 8),
        NavySearchBlock(
          fieldKey: const Key('rating-search'),
          memoryKey: 'ratings',
          hint: l10n.searchEverythingHint,
          onChanged: (v) => setState(() => _query = v),
        ),
        if (listed.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.noMatchFor(_query),
              key: const Key('rating-no-match'),
              textAlign: TextAlign.center,
            ),
          ),
        for (final r in listed)
          _RatingTile(
            rating: r,
            technician: chosen != null
                ? ''
                : (jobOf(r.orderId)?.technician.trim() ?? ''),
            reward: technicianKey(jobOf(r.orderId)).isEmpty
                ? 0
                : rewardForRating(r, rates),
          ),
      ]),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.star, required this.count, required this.of});

  final int star;
  final int count;
  final int of;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        SizedBox(width: 18, child: Text('$star')),
        Expanded(
          child: LinearProgressIndicator(
            value: of == 0 ? 0 : count / of,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 28, child: Text('$count', textAlign: TextAlign.end)),
      ],
    ),
  );
}

class _TechnicianRow extends StatelessWidget {
  const _TechnicianRow({
    super.key,
    required this.name,
    required this.summary,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final RatingSummary summary;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ListTile(
      selected: selected,
      onTap: onTap,
      leading: const Icon(SolarIconsOutline.userHandUp),
      title: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        summary.answered == 0
            ? l10n.ratingsNoAnswerYet
            : l10n.ratingsSummary(summary.answered, summary.sent),
      ),
      trailing: summary.average == null
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  summary.average!.toStringAsFixed(1),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(width: 2),
                Icon(
                  SolarIconsBold.star,
                  size: 20,
                  color: Colors.amber.shade700,
                ),
              ],
            ),
    );
  }
}

/// What the optional questions said: yes in per cent per question, and
/// the reasons tapped most, bad and good.
class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.details});

  final RatingDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bad = details.top(kRatingBadReasons);
    final good = details.top(kRatingGoodReasons);
    Widget reasons(String title, List<MapEntry<String, int>> list, Key key) =>
        Padding(
          key: key,
          padding: const EdgeInsets.only(top: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.labelLarge),
              const SizedBox(height: 2),
              Text(
                list.isEmpty
                    ? l10n.ratingsNoReasonsYet
                    : list
                          .map(
                            (e) =>
                                '${ratingReasonText(l10n, e.key)} (${e.value})',
                          )
                          .join(', '),
              ),
            ],
          ),
        );
    return Card(
      key: const Key('ratings-details'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.ratingsDetailsTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final q in kRatingQuestions)
              _YesBar(
                key: Key('ratings-q-$q'),
                question: ratingQuestionText(l10n, q),
                yes: details.yes[q] ?? 0,
                asked: details.asked[q] ?? 0,
              ),
            reasons(
              l10n.ratingsWentWrong,
              bad,
              const Key('ratings-reasons-bad'),
            ),
            reasons(
              l10n.ratingsLiked,
              good,
              const Key('ratings-reasons-good'),
            ),
          ],
        ),
      ),
    );
  }
}

class _YesBar extends StatelessWidget {
  const _YesBar({
    super.key,
    required this.question,
    required this.yes,
    required this.asked,
  });

  final String question;
  final int yes;
  final int asked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pct = asked == 0 ? 0 : (yes * 100 / asked).round();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: asked == 0 ? 0 : yes / asked,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  asked == 0
                      ? l10n.ratingsNoAnswerYet
                      : l10n.ratingsYesShare('$pct', '$yes', '$asked'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Each staff member's rating rewards: earned, paid, due, and Pay.
class _RewardsCard extends StatelessWidget {
  const _RewardsCard({required this.wallets, required this.nameOf});

  final List<RewardWallet> wallets;
  final String Function(RewardWallet) nameOf;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      key: const Key('ratings-rewards'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(
                l10n.ratingRewardsTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
              child: Text(
                l10n.ratingRewardsCardHint,
                style: theme.textTheme.bodySmall,
              ),
            ),
            if (wallets.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(l10n.ratingRewardsNoneYet),
              ),
            for (final w in wallets)
              ListTile(
                key: Key('reward-${w.key}'),
                leading: const Icon(SolarIconsOutline.wallet),
                title: Text(
                  nameOf(w),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  rewardSumsLine(l10n, w),
                  key: Key('reward-sums-${w.key}'),
                ),
                trailing: FilledButton(
                  key: Key('reward-pay-${w.key}'),
                  onPressed: () => showRewardPaySheet(
                    context,
                    wallet: w,
                    name: nameOf(w),
                  ),
                  child: Text(l10n.rewardPay),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Earned ₹120 · Paid ₹50 · Due ₹70".
String rewardSumsLine(AppLocalizations l10n, RewardWallet w) => [
  l10n.rewardEarned(rupees(w.earned)),
  l10n.rewardPaid(rupees(w.paid)),
  l10n.rewardDue(rupees(w.due)),
].join(' · ');

class _RatingTile extends StatelessWidget {
  const _RatingTile({
    required this.rating,
    this.technician = '',
    this.reward = 0,
  });

  final Rating rating;

  /// What this rating earned its technician; 0 for nothing.
  final int reward;

  /// Who did the job; empty when not known or when the list is already
  /// one technician's.
  final String technician;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = [
      rating.customerFirstName,
      rating.device,
    ].where((s) => s.isNotEmpty).join(', ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title.isEmpty ? l10n.ratingJob(rating.orderNumber) : title),
      subtitle: Text(
        [
          rating.answered
              ? (rating.comment.isEmpty
                    ? l10n.ratingJob(rating.orderNumber)
                    : rating.comment)
              : l10n.ratingWaiting,
          if (rating.reasons.isNotEmpty)
            rating.reasons.map((r) => ratingReasonText(l10n, r)).join(', '),
          if (rating.answers.isNotEmpty)
            [
              for (final q in kRatingQuestions)
                if (rating.answers[q] != null)
                  '${ratingQuestionText(l10n, q)} '
                      '${rating.answers[q]! ? l10n.rateYes : l10n.rateNo}',
            ].join('\n'),
          if (technician.isNotEmpty) '${l10n.technician}: $technician',
          if (reward > 0) l10n.ratingRewardOne(rupees(reward)),
        ].join('\n'),
      ),
      trailing: rating.answered
          ? Row(
              key: Key('rating-stars-${rating.stars}'),
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 5; i++)
                  Icon(
                    i < rating.stars!
                        ? SolarIconsBold.star
                        : SolarIconsOutline.star,
                    size: 18,
                    color: Colors.amber.shade800,
                  ),
              ],
            )
          : const Icon(SolarIconsOutline.hourglass, size: 20),
    );
  }
}
