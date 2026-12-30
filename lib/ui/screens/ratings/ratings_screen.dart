import '../attendance/attendance_screens.dart' show ShopMembers;
import '../../widgets/person_photo.dart';

import 'package:solar_icons/solar_icons.dart';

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
import '../../widgets/page_top.dart';
import '../../widgets/page_buttons.dart';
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
    final repo = context.watch<RatingRepository>();
    final jobs = _jobs(context);
    final bills = _bills(context);
    if (repo.loading && repo.ratings.isEmpty) {
      return UnderPageTop(
        child: LoadingWords(first: context.l10n.loadingRatings),
      );
    }
    if (repo.error != null) {
      return UnderPageTop(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(repo.error!, textAlign: TextAlign.center),
          ),
        ),
      );
    }
    final everyone = sortedForAdmin(repo.ratings);
    if (everyone.isEmpty) {
      return UnderPageTop(
        child: EmptyState(
          icon: SolarIconsOutline.star,
          title: l10n.ratingsEmpty,
        ),
      );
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
    final average = s.average;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageTop(
                line: s.answered == 0
                    ? l10n.ratingsNoAnswerYet
                    : l10n.ratingsSummary(s.answered, s.sent),
              ),
              if (chosen != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.ratingsShowingFor(nameOf(chosen)),
                          key: const Key('ratings-showing-for'),
                          style: kRowName,
                        ),
                      ),
                      BoxAction(
                        key: const Key('tech-all'),
                        onPressed: () => setState(() => _only = null),
                        icon: SolarIconsOutline.closeCircle,
                        label: l10n.all,
                      ),
                    ],
                  ),
                ),
              Padding(
                key: const Key('ratings-total'),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: Row(
                  children: [
                    Flexible(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              average == null
                                  ? '–'
                                  : average.toStringAsFixed(1),
                              key: const Key('ratings-average'),
                              semanticsLabel: average == null
                                  ? null
                                  : '${l10n.ratingsAverage} '
                                        '${average.toStringAsFixed(1)}',
                              style: const TextStyle(
                                fontSize: 60,
                                height: 1.1,
                                letterSpacing: -2,
                                fontWeight: FontWeight.w700,
                                color: GreenWhite.ink,
                              ),
                            ),
                          ),
                          if (average != null)
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: FiveStars(average, size: 20),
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
            ],
          ),
        ),
        PinnedHeaderSliver(
          child: Material(
            color: GreenWhite.surface,
            child: NavySearchBlock(
              fieldKey: const Key('rating-search'),
              memoryKey: 'ratings',
              hint: l10n.searchEverythingHint,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.list(
            children: riseEach([
              if (parts.isNotEmpty) _WeakParts(parts: parts),
              // Everyone who fixed or sold, as soon as one of them is
              // known: a tap shows their ratings and what they are due.
              if (named)
                ShopMembers(
                  builder: (members) => Column(
                    key: const Key('ratings-by-technician'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ListPartHead(
                        l10n.ratingsByPerson,
                        help: l10n.ratingsTapToFilter,
                      ),
                      for (final (i, g) in groups.indexed)
                        _TechnicianRow(
                          key: Key(
                            g.key.isEmpty ? 'tech-none' : 'tech-${g.key}',
                          ),
                          name: nameOf(g),
                          photo:
                              members
                                  .where((m) => g.key == 'uid:${m.uid}')
                                  .firstOrNull
                                  ?.photo ??
                              '',
                          green: i.isOdd,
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
                  ),
                ),
              // With nobody named on any repair or bill there is nobody to
              // reward, and nothing is said.
              if (rewardsOn)
                _RewardsCard(
                  wallets: [
                    for (final w in wallets)
                      if (chosen == null || w.key == chosen.key) w,
                  ],
                  nameOf: (w) => w.name.isEmpty ? l10n.technician : w.name,
                  known: rewards?.payoutsKnown ?? true,
                )
              else if (named)
                // Rewards are off: say what they are and where they are set
                // up, instead of showing nothing (owner asked, 2026-12-22).
                Column(
                  key: const Key('rewards-off'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListPartHead(
                      l10n.ratingRewardsTitle,
                      help: l10n.ratingRewardsOffHint,
                    ),
                    const SizedBox(height: 6),
                    WideButton(
                      key: const Key('rewards-set-up'),
                      icon: SolarIconsOutline.settings,
                      onPressed: () =>
                          context.go('/admin/settings/ratingRewards'),
                      label: l10n.ratingRewardsSetUp,
                    ),
                  ],
                ),
              if (listed.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.noMatchFor(_query),
                    key: const Key('rating-no-match'),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ListPartHead(l10n.ratingsSaidTitle),
            ]),
          ),
        ),
        SliverPadding(
          padding: PlusRoom.under(
            context,
            const EdgeInsets.fromLTRB(16, 0, 16, 24),
          ),
          sliver: SliverList.builder(
            itemCount: listed.length,
            itemBuilder: (_, i) {
              final r = listed[i];
              return rise(
                _RatingTile(
                  rating: r,
                  // Already the page's title when one person is chosen.
                  technician: chosen != null ? '' : personOf(r),
                  // What this rating earned them, while rewards are on.
                  reward: rewards?.amountOf(r) ?? 0,
                ),
              );
            },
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
        SizedBox(width: 18, child: Text('$star', style: kRowSmall)),
        Expanded(child: FillBar(of == 0 ? 0 : count / of)),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 18),
          child: Text(
            '$count',
            textAlign: TextAlign.end,
            style: kRowSmall.copyWith(
              fontWeight: FontWeight.w600,
              color: GreenWhite.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

/// One person: their average, large, and how many answered. A tap shows only
/// their ratings; a second tap shows everyone again.
class _TechnicianRow extends StatelessWidget {
  const _TechnicianRow({
    super.key,
    required this.name,
    required this.photo,
    required this.green,
    required this.summary,
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String photo;
  final bool green;
  final RatingSummary summary;

  /// Technician, or who sells: said under the name.
  final String role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      selected: selected,
      child: DecoratedBox(
        decoration: selected
            ? const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: GreenWhite.green, width: 3),
                ),
              )
            : kRowLine,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              children: [
                PersonPhoto(
                  photo: photo,
                  size: 42,
                  child: LetterDot(name, green: green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: kRowName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        [
                          role,
                          summary.answered == 0
                              ? l10n.ratingsNoAnswerYet
                              : l10n.ratingsSummary(
                                  summary.answered,
                                  summary.sent,
                                ),
                        ].where((s) => s.isNotEmpty).join(' · '),
                        style: kRowSmall,
                      ),
                    ],
                  ),
                ),
                if (summary.average case final a?) ...[
                  const SizedBox(width: 10),
                  _Mark(a, size: 22),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "4.6" and a star; red when it is weak.
class _Mark extends StatelessWidget {
  const _Mark(this.average, {this.size = 16.5, this.weak = false});

  final double average;
  final double size;
  final bool weak;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        average.toStringAsFixed(1),
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w700,
          color: weak ? GreenWhite.lossInk : GreenWhite.ink,
        ),
      ),
      const SizedBox(width: 3),
      Icon(
        SolarIconsBold.star,
        size: 18,
        color: weak ? GreenWhite.lossInk : GreenWhite.green,
      ),
    ],
  );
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

    return Column(
      key: const Key('ratings-rewards'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListPartHead(l10n.ratingRewardsTitle, help: l10n.ratingRewardsCardHint),
        if (wallets.isEmpty) Text(l10n.ratingRewardsNoneYet, style: kRowSmall),
        for (final w in wallets)
          DecoratedBox(
            decoration: kRowLine,
            child: InkWell(
              key: Key('reward-${w.key}'),
              onTap: () => openPage(
                context,
                '/admin/ratings/${Uri.encodeComponent(w.key)}',
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: [
                    const Icon(
                      SolarIconsOutline.wallet,
                      size: 24,
                      color: GreenWhite.greenInk,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nameOf(w),
                            style: kRowName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            [
                              '${l10n.walletToPay} '
                                  '${known ? rupees(w.due) : '–'}',
                              '${l10n.walletPaid} '
                                  '${known ? rupees(w.paid) : '–'}',
                              '${l10n.rewardWalletEarned} ${rupees(w.earned)}',
                            ].join(' · '),
                            key: Key('reward-sums-${w.key}'),
                            style: kRowSmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    PayButton(
                      key: Key('reward-pay-${w.key}'),
                      onPressed: known
                          ? () => showRewardPaySheet(
                              context,
                              wallet: w,
                              name: nameOf(w),
                            )
                          : null,
                      words: l10n.rewardPay,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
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
    final small = [
      if (technician.isNotEmpty)
        rating.isSale
            ? '${l10n.ratingsSells}: $technician'
            : '${l10n.technician}: $technician',
      for (final e in rating.partStars.entries)
        '${ratingPartName(l10n, e.key)}: ${e.value}/5',
      // What was tapped under the parts, in the shop's own language.
      if (rating.picked.isNotEmpty)
        [for (final c in rating.picked) ratingChoiceText(l10n, c)].join(', '),
      if (reward > 0) l10n.ratingRewardOne(rupees(reward)),
    ];
    return DecoratedBox(
      decoration: kRowLine,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title.isEmpty ? record : title, style: kRowName),
                ),
                const SizedBox(width: 10),
                if (rating.answered)
                  FiveStars(
                    rating.stars!,
                    key: Key('rating-stars-${rating.stars}'),
                  )
                else
                  const Icon(
                    SolarIconsOutline.hourglass,
                    size: 20,
                    color: GreenWhite.waitInk,
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              rating.answered
                  ? (rating.comment.isEmpty ? record : rating.comment)
                  : l10n.ratingWaiting,
              style: const TextStyle(
                fontSize: 15,
                height: 1.35,
                color: GreenWhite.ink,
              ),
            ),
            if (small.isNotEmpty) Text(small.join(' · '), style: kRowSmall),
          ],
        ),
      ),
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
    return Column(
      key: const Key('ratings-parts'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListPartHead(l10n.ratingsWeakTitle),
        for (final p in parts)
          Padding(
            key: Key('rating-part-${p.part.name}'),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ratingPartName(l10n, p.part),
                        style: kRowName,
                      ),
                    ),
                    const SizedBox(width: 10),
                    _Mark(p.average, weak: p.weak),
                  ],
                ),
                const SizedBox(height: 5),
                FillBar(
                  p.average / 5,
                  color: p.weak ? GreenWhite.lossInk : GreenWhite.green,
                ),
                if (p.complaints.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 2,
                      children: [
                        for (final (c, n) in p.complaints.take(4))
                          Text(
                            '${ratingChoiceText(l10n, c)} · $n',
                            style: kRowSmall.copyWith(
                              fontWeight: FontWeight.w600,
                              color: GreenWhite.lossInk,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
