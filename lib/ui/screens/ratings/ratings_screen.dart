import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/rise_in.dart';
import '../../../data/rating_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/common/search.dart';
import '../../../domain/ratings/rating.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/loading.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/total_box.dart';
import '../../theme/green_white.dart';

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
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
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
              if (named) ...[
                const SizedBox(height: 12),
                KeyedSubtree(
                  key: const Key('ratings-by-technician'),
                  child: LinedCard(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                        child: Text(
                          l10n.ratingsByTechnician,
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
                        technician: chosen != null
                            ? ''
                            : (jobOf(r.orderId)?.technician.trim() ?? ''),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      leading: const SoftIcon(SolarIconsOutline.userHandUp),
      title: Text(
        name,
        style: const TextStyle(fontWeight: FontWeight.w600),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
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

class _RatingTile extends StatelessWidget {
  const _RatingTile({required this.rating, this.technician = ''});

  final Rating rating;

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
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      title: Text(
        title.isEmpty ? l10n.ratingJob(rating.orderNumber) : title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        [
          rating.answered
              ? (rating.comment.isEmpty
                    ? l10n.ratingJob(rating.orderNumber)
                    : rating.comment)
              : l10n.ratingWaiting,
          if (technician.isNotEmpty) '${l10n.technician}: $technician',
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
