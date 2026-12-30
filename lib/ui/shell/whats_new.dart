import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../data/app_update.dart' show installedBuildNumber;
import '../../data/language_memory.dart';
import '../../domain/common/dates.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../theme/green_white.dart';
import '../widgets/page_buttons.dart';
import '../widgets/page_top.dart';

/// WHAT THE NEW UPDATE BROUGHT (owner, 30 Dec 2026, look W2)
///
/// A card in the middle, once on each phone after an update, for the owner
/// and for staff; again from Settings > The app. A phone that has the app for
/// the first time is not told what changed.
///
/// FOR EACH UPDATE WITH SOMETHING TO TELL: set [kNewsDay] to its day and
/// write [_news] anew (at most five lines, in all three languages). An update
/// that leaves the day alone shows nothing.
final DateTime kNewsDay = DateTime(2026, 12, 31);

List<(IconData, String, String)> _news(AppLocalizations l) => [
  (SolarIconsOutline.chatRoundLine, l.newsChatT, l.newsChatS),
  (SolarIconsOutline.smartphone, l.newsFitsT, l.newsFitsS),
  (SolarIconsOutline.magnifier, l.newsFindT, l.newsFindS),
  (SolarIconsOutline.text, l.newsSizeT, l.newsSizeS),
  (SolarIconsOutline.banknote2, l.newsPayT, l.newsPayS),
];

/// The day of the news last shown on this phone, as 20261230.
const kNewsSeenKey = 'whats_new_seen';

int _dayNumber(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

class WhatsNewWatch extends StatefulWidget {
  const WhatsNewWatch({
    super.key,
    required this.child,
    required this.page,
    required this.signedIn,
    this.enabled,
    this.knownPhone,
  });

  final Widget child;

  /// A place to open the card from; null while no shop page is open (signing
  /// in, an alarm ringing).
  final BuildContext? Function() page;
  final bool Function() signedIn;

  /// Only a build from GitHub when left out: never in tests or a preview.
  final bool? enabled;

  /// For tests: a phone that had the app before.
  final bool? knownPhone;

  @override
  State<WhatsNewWatch> createState() => _WhatsNewWatchState();
}

class _WhatsNewWatchState extends State<WhatsNewWatch> {
  Timer? _timer;

  /// Whether a shop was ever open on this phone before this start: it keeps
  /// the shop's language. Without one this is a new install, not an update.
  final bool _knownPhone = LanguageMemory.code.isNotEmpty;

  /// Looks again while the shop is still opening, for a minute at most.
  int _looks = 0;

  @override
  void initState() {
    super.initState();
    if (widget.enabled ?? installedBuildNumber() > 0) _wait();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _wait() => _timer = Timer(const Duration(seconds: 2), _look);

  Future<void> _look() async {
    final SharedPreferences prefs;
    final int? seen;
    try {
      prefs = await SharedPreferences.getInstance();
      seen = prefs.getInt(kNewsSeenKey);
    } catch (_) {
      return; // The phone's own store is shut: no card, nothing else stops.
    }
    if (!mounted) return;
    final now = _dayNumber(kNewsDay);
    if (seen != null && seen >= now) return;
    if (seen == null && !(widget.knownPhone ?? _knownPhone)) {
      await prefs.setInt(kNewsSeenKey, now);
      return;
    }
    final page = widget.signedIn() ? widget.page() : null;
    if (page == null || !page.mounted) {
      if (++_looks < 30) _wait();
      return;
    }
    await prefs.setInt(kNewsSeenKey, now);
    if (page.mounted) await showWhatsNew(page);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

Future<void> showWhatsNew(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) {
    final l10n = context.l10n;
    return Dialog(
      key: const Key('whats-new'),
      backgroundColor: GreenWhite.surface,
      insetPadding: const EdgeInsets.all(20),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: GreenWhite.night,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    SolarIconsOutline.stars,
                    size: 32,
                    color: GreenWhite.green,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.newsTitle,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: GreenWhite.onNight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.newsUpdated(formatDay(kNewsDay)),
                    style: const TextStyle(
                      fontSize: 12,
                      color: GreenWhite.onNight,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Column(
                  children: [
                    for (final (icon, title, line) in _news(l10n))
                      Container(
                        decoration: kRowLine,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          children: [
                            Icon(icon, size: 22, color: GreenWhite.greenInk),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(title, style: kRowName),
                                  Text(line, style: kRowSmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: WideButton(
                key: const Key('whats-new-ok'),
                label: l10n.helpGotIt,
                icon: SolarIconsOutline.checkCircle,
                filled: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  },
);
