import 'package:solar_icons/solar_icons.dart';

import '../../widgets/field_help.dart' show HelpTitle;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../shell/plus_room.dart';
import '../../widgets/rise_in.dart';
import '../../../app/nav.dart';
import '../../../data/rating_repository.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/common/money.dart';
import '../../../domain/common/search.dart';
import '../../../domain/ratings/rating.dart';
import '../../../domain/ratings/rating_rewards.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import 'reward_pay_sheet.dart';
import 'reward_wallets.dart';
import '../../widgets/loading.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/total_box.dart';
import '../../theme/green_white.dart';
import 'rating_words.dart';

/// WHAT CUSTOMERS SAID — admin only
///
/// The average counts answers only (a link nobody opened is not a zero), and
/// the response rate is shown next to it, because an average of five from two
/// answers out of forty links is a different story from five out of forty.
///
/// Each rating belongs to the technician of its repair job. The job is looked
/// up here, when the list is shown, so the customer's page never carries a
/// staff name and the rating record needs nothing new. A job outside the
/// loaded list is fetched once, then kept for the session. A bill's rating
/// belongs to its salesperson the same way.
///
/// WHICH PART IS WEAK (owner, 2026-12-22): once customers have rated the
/// parts, a card shows each part's average, and under a weak one what they
/// tapped most.
///
/// Each person's rating rewards (owner, 2026-12-22): a tap opens their
/// wallet, and Pay pays it.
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

  ServiceRepository? _jobs(BuildContext context) {
    try {
      return context.watch<ServiceRepository>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  SalesRepository? _bills(BuildContext context) {
    try {
      return context.watch<SalesRepository>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  void _fetchMissingBills(SalesRepository bills, List<Rating> ratings) {
    final missing = <String>{
      for (final r in ratings)
        if (r.isSale &&
            !_asked.contains(r.saleId) &&
            bills.byId(r.saleId) == null)
          r.saleId,
    };
    if (missing.isEmpty) return;
    _asked.addAll(missing);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final id in missing) {
        bills.fetchById(id).catchError((Object _) => null);
      }
    });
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
    final bills = _bills(context);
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
    if (bills != null) _fetchMissingBills(bills, everyone);
    ServiceOrder? jobOf(String id) => jobs?.byId(id);
    Sale? billOf(String id) => bills?.byId(id);
    String personOf(Rating r) =>
        (r.isSale ? billOf(r.saleId)?.soldBy : jobOf(r.orderId)?.workedBy)
            ?.trim() ??
        '';
    final groups = ratingsByTechnician(everyone, jobOf, saleOf: billOf);
    final named = groups.any((g) => g.key.isNotEmpty);
    final chosen = groups.where((g) => g.key == _only).firstOrNull;
    // A filter for someone no longer in the list shows everyone again.
    final all = chosen == null
        ? everyone
        : everyone.where(chosen.ratings.contains).toList();
    String nameOf(TechnicianRatings g) => g.key.isEmpty
        ? (g.ratings.any((r) => r.isSale)
              ? l10n.ratingsNobody
              : l10n.ratingsNoTechnician)
        : (g.name.isEmpty ? l10n.technician : g.name);
    final rewards = RewardData.of(context);
    final wallets = rewards?.wallets ?? const <RewardWallet>[];
    final rewardsOn =
        (named && (rewards?.rates.any((r) => r.anything) ?? false)) ||
        wallets.isNotEmpty;
    final s = summarize(
      all,
      starsOf: chosen == null ? null : (r) => r.personStars,
    );
    final parts = summarizeParts(all);
    final listed = all
        .where(
          (r) => matchesQuery(_query, [
            r.customerFirstName,
            r.device,
            r.orderNumber,
            r.comment,
            personOf(r),
            for (final c in r.picked) ratingChoiceText(l10n, c),
          ]),
        )
        .toList();
    return Column(
      children: [
        // Stays put while the list scrolls, as on every page.
        NavySearchBlock(
          fieldKey: const Key('rating-search'),
          memoryKey: 'ratings',
          hint: l10n.searchEverythingHint,
          onChanged: (v) => setState(() => _query = v),
        ),
        Expanded(
          child: ListView(
            padding: PlusRoom.under(
              context,
              const EdgeInsets.fromLTRB(16, 4, 16, 24),
            ),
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
                        icon: const Icon(
                          SolarIconsOutline.closeCircle,
                          size: 18,
                        ),
                        label: Text(l10n.all),
                      ),
                    ],
                  ),
                ),
              TotalBox(
                key: const Key('ratings-total'),
                child: Row(
                  children: [
                    // Shares the width with the bars: a long line in Tamil wraps
                    // here instead of squeezing the bars to nothing.
                    Flexible(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.ratingsAverage, style: TotalBox.small),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s.average == null
                                    ? '–'
                                    : s.average!.toStringAsFixed(1),
                                key: const Key('ratings-average'),
                                style: TotalBox.big(),
                              ),
                              if (s.average != null)
                                Icon(
                                  SolarIconsBold.star,
                                  size: 24,
                                  color: const Color(0xFFFFD84D),
                                ),
                            ],
                          ),
                          Text(
                            s.answered == 0
                                ? l10n.ratingsNoAnswerYet
                                : l10n.ratingsSummary(s.answered, s.sent),
                            style: TotalBox.small,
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
              if (parts.isNotEmpty) ...[
                const SizedBox(height: 12),
                _WeakParts(parts: parts),
              ],
              if (named) ...[
                const SizedBox(height: 12),
                KeyedSubtree(
                  key: const Key('ratings-by-technician'),
                  child: LinedCard(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                        child: Text(
                          l10n.ratingsByPerson,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 2, 14, 10),
                        child: Text(
                          l10n.ratingsTapToFilter,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      for (final g in groups) ...[
                        LinedCard.line,
                        _TechnicianRow(
                          key: Key(
                            g.key.isEmpty ? 'tech-none' : 'tech-${g.key}',
                          ),
                          name: nameOf(g),
                          summary: g.summary,
                          role: g.key.isEmpty
                              ? ''
                              : g.sells
                              ? l10n.ratingsSells
                              : l10n.technician,
                          selected: g.key == chosen?.key && chosen != null,
                          onTap: () => setState(
                            () => _only = _only == g.key ? null : g.key,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              // With nobody named on any repair or bill there is nobody to
              // reward, and nothing is said.
              if (rewardsOn) ...[
                const SizedBox(height: 12),
                _RewardsCard(
                  wallets: [
                    for (final w in wallets)
                      if (chosen == null || w.key == chosen.key) w,
                  ],
                  nameOf: (w) => w.name.isEmpty ? l10n.technician : w.name,
                  known: rewards?.payoutsKnown ?? true,
                ),
              ] else if (named) ...[
                const SizedBox(height: 12),
                KeyedSubtree(
                  key: const Key('rewards-off'),
                  child: LinedCard(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                        ),
                        leading: const SoftIcon(SolarIconsOutline.wallet),
                        title: HelpTitle(
                          text: l10n.ratingRewardsTitle,
                          help: l10n.ratingRewardsOffHint,
                          size: 18,
                          beside: true,
                        ),
                        trailing: TextButton(
                          key: const Key('rewards-set-up'),
                          onPressed: () =>
                              context.go('/admin/settings/ratingRewards'),
                          child: Text(l10n.ratingRewardsSetUp),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              if (listed.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.noMatchFor(_query),
                    key: const Key('rating-no-match'),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (listed.isNotEmpty)
                LinedCard(
                  children: [
                    for (final (i, r) in listed.indexed) ...[
                      if (i > 0) LinedCard.line,
                      _RatingTile(
                        rating: r,
                        technician: chosen != null ? '' : personOf(r),
                        reward: rewards?.amountOf(r) ?? 0,
                      ),
                    ],
                  ],
                ),
            ]),
          ),
        ),
      ],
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
        SizedBox(width: 18, child: Text('$star', style: TotalBox.small)),
        Expanded(
          child: LinearProgressIndicator(
            value: of == 0 ? 0 : count / of,
            minHeight: 8,
            color: GreenWhite.green,
            backgroundColor: GreenWhite.nightLine,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$count',
            textAlign: TextAlign.end,
            style: TotalBox.small,
          ),
        ),
      ],
    ),
  );
}

class _TechnicianRow extends StatelessWidget {
  const _TechnicianRow({
    super.key,
    required this.name,
    required this.summary,
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final RatingSummary summary;

  /// Technician or sales; empty for nobody named.
  final String role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ListTile(
      selected: selected,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      leading: const SoftIcon(SolarIconsOutline.userHandUp),
      title: Text(
        name,
        style: const TextStyle(fontWeight: FontWeight.w600),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        [
          role,
          summary.answered == 0
              ? l10n.ratingsNoAnswerYet
              : l10n.ratingsSummary(summary.answered, summary.sent),
        ].where((s) => s.isNotEmpty).join(' · '),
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

/// Each staff member's rating rewards: earned, paid, due, and Pay.
class _RewardsCard extends StatelessWidget {
  const _RewardsCard({
    required this.wallets,
    required this.nameOf,
    this.known = true,
  });

  final List<RewardWallet> wallets;
  final String Function(RewardWallet) nameOf;

  /// The payments made have been read: until then paid and due are "–"
  /// and Pay waits (flow review 34).
  final bool known;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return KeyedSubtree(
      key: const Key('ratings-rewards'),
      child: LinedCard(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: HelpTitle(
              text: l10n.ratingRewardsTitle,
              help: l10n.ratingRewardsCardHint,
              beside: true,
            ),
          ),
          const SizedBox(height: 6),
          if (wallets.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Text(l10n.ratingRewardsNoneYet),
            ),
          for (final w in wallets) ...[
            LinedCard.line,
            ListTile(
              key: Key('reward-${w.key}'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              leading: const SoftIcon(SolarIconsOutline.wallet),
              title: Text(
                nameOf(w),
                style: const TextStyle(fontWeight: FontWeight.w600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                rewardSentence(l10n, w, known: known),
                key: Key('reward-sums-${w.key}'),
              ),
              onTap: () => openPage(
                context,
                '/admin/ratings/${Uri.encodeComponent(w.key)}',
              ),
              trailing: FilledButton(
                key: Key('reward-pay-${w.key}'),
                onPressed: known
                    ? () => showRewardPaySheet(
                        context,
                        wallet: w,
                        name: nameOf(w),
                      )
                    : null,
                child: Text(l10n.rewardPay),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RatingTile extends StatelessWidget {
  const _RatingTile({
    required this.rating,
    this.technician = '',
    this.reward = 0,
  });

  final Rating rating;

  /// What this rating earned its technician or seller; 0 for nothing.
  final int reward;

  /// Who did the job; empty when not known or when the list is already
  /// one technician's.
  final String technician;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final record = rating.isSale
        ? l10n.ratingBill(rating.orderNumber)
        : l10n.ratingJob(rating.orderNumber);
    final title = [
      rating.customerFirstName,
      rating.device,
    ].where((s) => s.isNotEmpty).join(', ');
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      title: Text(
        title.isEmpty ? record : title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        [
          rating.answered
              ? (rating.comment.isEmpty ? record : rating.comment)
              : l10n.ratingWaiting,
          if (technician.isNotEmpty)
            rating.isSale
                ? '${l10n.ratingsSells}: $technician'
                : '${l10n.technician}: $technician',
          for (final e in rating.partStars.entries)
            '${ratingPartName(l10n, e.key)}: ${e.value}/5',
          if (rating.picked.isNotEmpty)
            [for (final c in rating.picked) ratingChoiceText(l10n, c)]
                .join(', '),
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

/// Each part's average; a weak one in red, with what customers tapped most.
class _WeakParts extends StatelessWidget {
  const _WeakParts({required this.parts});

  final List<PartSummary> parts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return KeyedSubtree(
      key: const Key('ratings-parts'),
      child: LinedCard(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Text(
              l10n.ratingsWeakTitle,
              style: theme.textTheme.titleMedium,
            ),
          ),
          for (final p in parts) ...[
            LinedCard.line,
            Padding(
              key: Key('rating-part-${p.part.name}'),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ratingPartName(l10n, p.part),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (p.complaints.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final (c, n) in p.complaints.take(4))
                                  _Complaint(
                                    '${ratingChoiceText(l10n, c)} · $n',
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    p.average.toStringAsFixed(1),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: p.weak ? theme.colorScheme.error : null,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    SolarIconsBold.star,
                    size: 20,
                    color: p.weak
                        ? theme.colorScheme.error
                        : Colors.amber.shade700,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Complaint extends StatelessWidget {
  const _Complaint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(
      color: GreenWhite.lossInk.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: GreenWhite.lossInk,
      ),
    ),
  );
}
