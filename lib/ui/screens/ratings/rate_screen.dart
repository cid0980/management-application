import 'package:solar_icons/solar_icons.dart';

import '../../widgets/busy_button.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/rating_repository.dart';
import '../../../domain/ratings/rating.dart';
import '../../../domain/ratings/rating_parts.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../theme/green_white.dart';
import '../../widgets/loading.dart';
import 'rating_words.dart';

/// THE CUSTOMER'S RATING PAGE — `/rate/:token`
///
/// Public, like the scan page: the person opening it is a customer with a
/// WhatsApp message, not a member of staff. So it shows only what the shop
/// already put on their job card — shop, device, job number, first name.
///
/// PART BY PART (owner's pick, 2026-12-22: look A with small pictures): the
/// person who helped, the repair or what was bought, the time and price, and
/// last the rating for everything. One on each screen, each with its own
/// stars and ready answers, and every part but the last can be skipped. The
/// answer goes once, at the end. hosting/rate.html is the same page on the
/// web: change both.
///
/// The customer picks the language here; the shop's own is not touched.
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
  final _draft = RatingDraft();
  int _step = 0;
  Locale? _language;
  int? _stars;
  bool _sending = false;
  bool _sent = false;
  String? _problem;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send(Rating rating, AppLocalizations l10n) async {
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
        atCounter: widget.atCounter,
        partStars: _draft.stars,
        picked: [
          // In the order they were offered, whatever order they were tapped.
          for (final c in rating.choices)
            if (_draft.picked.contains(c)) c,
        ],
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

  void _go(int step) => setState(() {
    _step = step;
    _problem = null;
  });

  @override
  Widget build(BuildContext context) => Localizations.override(
    context: context,
    locale: _language,
    child: Builder(builder: _page),
  );

  Widget _page(BuildContext context) => FutureBuilder<Rating?>(
    future: _rating,
    builder: (context, snap) {
      final l10n = context.l10n;
      final rating = snap.data;
      final asking =
          rating != null && !snap.hasError && !_sent && !rating.answered;
      return PopScope(
        // The phone's Back goes back one part, and leaves from the first.
        canPop: !asking || _step == 0 || _sending,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _go(_step - 1);
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              rating?.isSale ?? false ? l10n.rateTitleAny : l10n.rateTitle,
            ),
          ),
          body: snap.connectionState != ConnectionState.done
              ? LoadingWords(first: l10n.loadingData)
              : rating == null || snap.hasError
              ? _Message(
                  icon: SolarIconsOutline.linkBroken,
                  text: l10n.rateNotFound,
                )
              : _sent
              ? _Message(
                  icon: SolarIconsBold.heart,
                  text: l10n.rateThanks,
                  onDone: widget.atCounter ? _close : null,
                )
              : rating.answered
              ? _Message(
                  icon: SolarIconsOutline.checkCircle,
                  text: l10n.rateAlreadyAnswered,
                  onDone: widget.atCounter ? _close : null,
                )
              : _ask(context, rating),
        ),
      );
    },
  );

  Widget _ask(BuildContext context, Rating rating) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final parts = ratingPartsFor(sale: rating.isSale);
    final part = _step < parts.length ? parts[_step] : null;
    final stars = part == null ? _stars : _draft.stars[part];
    final offered = part == null || stars == null
        ? const <String>[]
        : ratingChoicesFor(rating.choices, part, ratingLevel(stars));
    final subject = [
      rating.device,
      if (rating.orderNumber.isNotEmpty)
        rating.isSale
            ? l10n.ratingBill(rating.orderNumber)
            : l10n.ratingJob(rating.orderNumber),
    ].where((s) => s.isNotEmpty).join(', ');
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              // A new part starts at its top.
              key: ValueKey('rate-part-$_step'),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                _Languages(
                  current: Localizations.localeOf(context).languageCode,
                  onPick: (code) => setState(() => _language = Locale(code)),
                ),
                const SizedBox(height: 14),
                if (rating.shopName.isNotEmpty)
                  Text(rating.shopName, style: theme.textTheme.titleMedium),
                if (subject.isNotEmpty)
                  Text(
                    subject,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                const SizedBox(height: 16),
                _Steps(
                  icons: [
                    for (final p in parts) _iconOf(p),
                    SolarIconsOutline.star,
                  ],
                  step: _step,
                  done: [for (final p in parts) _draft.stars.containsKey(p)],
                  onGo: _sending ? null : _go,
                ),
                const SizedBox(height: 24),
                Text(
                  part == null
                      ? l10n.rateHowDidWeDo
                      : ratingPartQuestion(l10n, part),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.rateStepPick,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                _Stars(
                  value: stars ?? 0,
                  onPick: (n) => setState(() {
                    _problem = null;
                    if (_sending) return;
                    if (part == null) {
                      _stars = n;
                    } else {
                      _draft.setStars(part, n);
                    }
                  }),
                ),
                if (offered.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    ratingAsk(l10n, stars!),
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    l10n.rateMany,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in offered)
                        _Answer(
                          key: Key('rate-say-$c'),
                          text: ratingChoiceText(l10n, c),
                          picked: _draft.picked.contains(c),
                          onTap: () => setState(() => _draft.toggle(c)),
                        ),
                    ],
                  ),
                ],
                if (part == null) ...[
                  const SizedBox(height: 16),
                  BigBox(
                    controller: _comment,
                    lines: 4,
                    child: TextField(
                      key: const Key('rate-comment'),
                      controller: _comment,
                      maxLines: 4,
                      maxLength: kRatingCommentMax,
                      decoration: InputDecoration(
                        hintText: l10n.rateCommentHint,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Beside the button, so it is seen on a short screen too.
          if (_problem != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text(
                _problem!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: part == null
                ? BusyButton(
                    key: const Key('rate-send'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    busy: _sending,
                    busyLabel: l10n.savingNow,
                    onPressed: () => _send(rating, l10n),
                    label: l10n.rateSend,
                  )
                : Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          key: const Key('rate-skip'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          onPressed: () {
                            _draft.skip(part);
                            _go(_step + 1);
                          },
                          child: Text(l10n.rateSkip),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          key: const Key('rate-next'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                          onPressed: stars == null
                              ? null
                              : () => _go(_step + 1),
                          child: Text(l10n.rateNext),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  static IconData _iconOf(RatingPart part) => switch (part) {
    RatingPart.who => SolarIconsOutline.user,
    RatingPart.repair => SolarIconsOutline.smartphone,
    RatingPart.sale => SolarIconsOutline.bag4,
    RatingPart.time => SolarIconsOutline.clockCircle,
  };
}

/// English, Tamil, Hindi: the customer's pick, for this page only.
class _Languages extends StatelessWidget {
  const _Languages({required this.current, required this.onPick});

  final String current;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 4,
    children: [
      for (final (code, name) in const [
        ('en', 'English'),
        ('ta', 'தமிழ்'),
        ('hi', 'हिंदी'),
      ])
        TextButton(
          key: Key('rate-lang-$code'),
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 44),
            foregroundColor: code == current
                ? GreenWhite.greenInk
                : AppTheme.textSecondary,
            side: BorderSide(
              color: code == current ? GreenWhite.greenInk : GreenWhite.edge,
            ),
          ),
          onPressed: () => onPick(code),
          child: Text(name),
        ),
    ],
  );
}

/// One small picture for each part: black for the one on screen, green with a
/// tick once rated. A part already passed can be tapped to go back to it.
class _Steps extends StatelessWidget {
  const _Steps({
    required this.icons,
    required this.step,
    required this.done,
    required this.onGo,
  });

  final List<IconData> icons;
  final int step;
  final List<bool> done;
  final ValueChanged<int>? onGo;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (final (i, icon) in icons.indexed)
        Semantics(
          button: i < step,
          selected: i == step,
          label: context.l10n.rateStepOf(i + 1, icons.length),
          child: Material(
            key: Key('rate-step-$i'),
            color: i == step
                ? GreenWhite.night
                : i < step && done[i]
                ? GreenWhite.soft
                : Colors.white,
            shape: CircleBorder(
              side: i == step || (i < step && done[i])
                  ? BorderSide.none
                  : const BorderSide(color: GreenWhite.line),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: i < step && onGo != null ? () => onGo!(i) : null,
              child: SizedBox.square(
                dimension: 48,
                child: Icon(
                  i < step && done[i] ? SolarIconsOutline.checkCircle : icon,
                  size: 22,
                  color: i == step
                      ? GreenWhite.onNight
                      : i < step && done[i]
                      ? GreenWhite.greenInk
                      : AppTheme.textSecondary,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _Stars extends StatelessWidget {
  const _Stars({required this.value, required this.onPick});

  final int value;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 1; i <= 5; i++)
        Flexible(
          child: IconButton(
            key: Key('star-$i'),
            iconSize: 42,
            tooltip: '$i',
            onPressed: () => onPick(i),
            icon: Icon(
              value >= i ? SolarIconsBold.star : SolarIconsOutline.star,
              color: Colors.amber.shade700,
            ),
          ),
        ),
    ],
  );
}

/// A ready answer to tap on or off.
class _Answer extends StatelessWidget {
  const _Answer({
    super.key,
    required this.text,
    required this.picked,
    required this.onTap,
  });

  final String text;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: picked,
    child: Material(
      color: picked ? GreenWhite.soft : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(color: picked ? GreenWhite.greenInk : GreenWhite.line),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: picked ? GreenWhite.greenInk : null,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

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
