import 'package:solar_icons/solar_icons.dart';

import '../../widgets/busy_button.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/rating_repository.dart';
import '../../../domain/ratings/rating.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/loading.dart';

/// THE CUSTOMER'S RATING PAGE — `/rate/:token`
///
/// Public, like the scan page: the person opening it is a customer with a
/// WhatsApp message, not a member of staff. So it shows only what the shop
/// already put on their job card — shop, device, job number, first name —
/// and asks one question: the stars.
///
/// Once the stars are picked, a few more can be answered, each optional and
/// one tap (owner, 2026-12-22): four yes/no questions, the reasons ("what
/// went wrong" for 1 to 3 stars, "what you liked" for 4 or 5) and a comment.
/// Send is always at the bottom, so stars alone are enough.
///
/// Three ends, each said plainly: a link that leads nowhere, a job already
/// rated (the first answer stands), and thanks.
///
/// [atCounter]: opened on the shop's own phone and handed to the customer
/// ("Customer rates on this phone"). The thanks then has a "Done" button
/// that closes the page, for the phone to be given back.
class RateScreen extends StatefulWidget {
  const RateScreen({super.key, required this.token, this.atCounter = false});

  final String token;
  final bool atCounter;

  @override
  State<RateScreen> createState() => _RateScreenState();
}

class _RateScreenState extends State<RateScreen> {
  late final Future<Rating?> _rating = context.read<PublicRatings>().fetch(
    widget.token,
  );
  final _comment = TextEditingController();
  int? _stars;

  /// The yes/no questions answered, by id.
  final Map<String, bool> _answers = {};

  /// The reasons tapped, by id.
  final Set<String> _reasons = {};
  bool _sending = false;
  bool _sent = false;
  String? _problem;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send(Rating rating) async {
    final l10n = context.l10n;
    final local = validateAnswer(rating, _stars, _comment.text);
    if (local != null) {
      setState(() => _problem = _messageFor(local, l10n));
      return;
    }
    setState(() {
      _sending = true;
      _problem = null;
    });
    try {
      final refusal = await context.read<PublicRatings>().answer(
        widget.token,
        _stars,
        _comment.text,
        answers: Map.of(_answers),
        reasons: cleanReasons(_reasons, stars: _stars),
      );
      if (!mounted) return;
      setState(() {
        _sending = false;
        if (refusal == null) {
          _sent = true;
        } else {
          _problem = _messageFor(refusal, l10n);
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _problem = l10n.rateCouldNotSend;
      });
    }
  }

  void _close() => Navigator.of(context).maybePop();

  String _messageFor(RatingRefusal r, AppLocalizations l10n) => switch (r) {
    RatingRefusal.noStars || RatingRefusal.badStars => l10n.ratePickStars,
    RatingRefusal.commentTooLong => l10n.rateCommentTooLong,
    RatingRefusal.alreadyAnswered => l10n.rateAlreadyAnswered,
    // On the shop's phone the request may not have reached the server yet:
    // "try again" is true there, "wrong link" is not.
    RatingRefusal.notFound =>
      widget.atCounter ? l10n.rateCouldNotSend : l10n.rateNotFound,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.rateTitle)),
      body: FutureBuilder<Rating?>(
        future: _rating,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return LoadingWords(first: context.l10n.loadingData);
          }
          final rating = snap.data;
          if (snap.hasError || rating == null) {
            return _Message(
              icon: SolarIconsOutline.linkBroken,
              text: l10n.rateNotFound,
            );
          }
          if (_sent) {
            return _Message(
              icon: SolarIconsBold.heart,
              text: l10n.rateThanks,
              onDone: widget.atCounter ? _close : null,
            );
          }
          if (rating.answered) {
            return _Message(
              icon: SolarIconsOutline.checkCircle,
              text: l10n.rateAlreadyAnswered,
              onDone: widget.atCounter ? _close : null,
            );
          }
          final stars = _stars;
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  key: const Key('rate-scroll'),
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (rating.shopName.isNotEmpty)
                        Text(
                          rating.shopName,
                          style: theme.textTheme.titleMedium,
                        ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          rating.device,
                          if (rating.orderNumber.isNotEmpty)
                            l10n.ratingJob(rating.orderNumber),
                        ].where((s) => s.isNotEmpty).join(', '),
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.rateHowDidWeDo,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          for (var i = 1; i <= 5; i++)
                            IconButton(
                              key: Key('star-$i'),
                              iconSize: 44,
                              tooltip: '$i',
                              onPressed: _sending
                                  ? () {}
                                  : () => setState(() {
                                      _stars = i;
                                      _problem = null;
                                    }),
                              icon: Icon(
                                (_stars ?? 0) >= i
                                    ? SolarIconsBold.star
                                    : SolarIconsOutline.star,
                                color: Colors.amber.shade700,
                              ),
                            ),
                        ],
                      ),
                      if (stars != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          l10n.rateQuickQuestions,
                          key: const Key('rate-more'),
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        for (final q in kRatingQuestions)
                          _YesNo(
                            id: q,
                            question: ratingQuestionText(l10n, q),
                            value: _answers[q],
                            onChanged: _sending
                                ? null
                                : (v) => setState(() {
                                    if (v == null) {
                                      _answers.remove(q);
                                    } else {
                                      _answers[q] = v;
                                    }
                                  }),
                          ),
                        const SizedBox(height: 12),
                        Text(
                          isGoodRating(stars)
                              ? l10n.rateWhatYouLiked
                              : l10n.rateWhatWentWrong,
                          key: const Key('rate-reasons-title'),
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 6),
                        // One row that slides sideways, like every row of
                        // choices in the app (owner's condition).
                        _SideRow(
                          children: [
                            for (final r in reasonsFor(stars))
                              FilterChip(
                                key: Key('reason-$r'),
                                label: Text(ratingReasonText(l10n, r)),
                                selected: _reasons.contains(r),
                                onSelected: _sending
                                    ? null
                                    : (on) => setState(() {
                                        if (on) {
                                          _reasons.add(r);
                                        } else {
                                          _reasons.remove(r);
                                        }
                                      }),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('rate-comment'),
                        controller: _comment,
                        maxLines: 4,
                        maxLength: kRatingCommentMax,
                        decoration: InputDecoration(
                          hintText: l10n.rateCommentHint,
                        ),
                      ),
                      if (_problem != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _problem!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Always in sight: the stars alone are a whole rating.
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: BusyButton(
                    key: const Key('rate-send'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    busy: _sending,
                    busyLabel: l10n.savingNow,
                    onPressed: () => _send(rating),
                    label: l10n.rateSend,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One yes/no question: tap Yes or No; tap the picked one again to clear it.
class _YesNo extends StatelessWidget {
  const _YesNo({
    required this.id,
    required this.question,
    required this.value,
    required this.onChanged,
  });

  final String id;
  final String question;
  final bool? value;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget chip(bool answer, String label) => ChoiceChip(
      key: Key('q-$id-${answer ? 'yes' : 'no'}'),
      label: Text(label),
      selected: value == answer,
      onSelected: onChanged == null
          ? null
          : (_) => onChanged!(value == answer ? null : answer),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 4),
          _SideRow(
            children: [chip(true, l10n.rateYes), chip(false, l10n.rateNo)],
          ),
        ],
      ),
    );
  }
}

/// Chips in one row that slides sideways, 8 apart.
class _SideRow extends StatelessWidget {
  const _SideRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (var i = 0; i < children.length; i++)
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: i == children.length - 1 ? 0 : 8,
            ),
            child: children[i],
          ),
      ],
    ),
  );
}

/// A yes/no question in the phone's language.
String ratingQuestionText(AppLocalizations l10n, String id) => switch (id) {
  'service' => l10n.rateQService,
  'staff' => l10n.rateQStaff,
  'onTime' => l10n.rateQOnTime,
  'price' => l10n.rateQPrice,
  _ => id,
};

/// A reason in the phone's language.
String ratingReasonText(AppLocalizations l10n, String id) => switch (id) {
  'late' => l10n.rateReasonLate,
  'notFixed' => l10n.rateReasonNotFixed,
  'rude' => l10n.rateReasonRude,
  'tooCostly' => l10n.rateReasonTooCostly,
  'fast' => l10n.rateReasonFast,
  'friendly' => l10n.rateReasonFriendly,
  'goodWork' => l10n.rateReasonGoodWork,
  'fairPrice' => l10n.rateReasonFairPrice,
  _ => id,
};

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.onDone});

  final IconData icon;
  final String text;

  /// "Done": closes the page (a rating taken on the shop's phone).
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
          if (onDone != null) ...[
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('rate-done'),
              style: FilledButton.styleFrom(minimumSize: const Size(200, 52)),
              onPressed: onDone,
              child: Text(context.l10n.done),
            ),
          ],
        ],
      ),
    ),
  );
}
