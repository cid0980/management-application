import 'package:solar_icons/solar_icons.dart';

import '../../widgets/field_help.dart';
import '../../../data/firestore_errors.dart';
import '../../../l10n/rule_messages.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/auth_state.dart';
import '../../../data/rating_page.dart';
import '../../../data/rating_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/contact_links.dart';
import '../../../domain/ratings/rating.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../theme/shop_icons.dart';
import 'rate_screen.dart';

/// "Ask for a rating" on a finished job: two ways, chosen each time.
///
/// - **On this phone** — nothing to set up. Staff hand the phone over, the
///   customer taps the stars, and the phone comes back with "Done". Saved in
///   the same ratings list as a link's answer.
/// - **A link on WhatsApp** — the customer rates later from their own phone,
///   on a small web page (no app to install). The link uses the shop's own
///   web address when one is set in Settings, otherwise the project's free
///   address; a link is only sent once that page answers
///   (rating_page.dart), so nobody is sent a link that leads nowhere. With
///   no WhatsApp-able number it is copied instead.
///
/// Asking twice gives the same rating request — one per job — so the
/// button is safe to press again when the customer says they never got the
/// message.
///
/// Draws nothing when the app has no ratings store above it, so screens
/// pumped bare in a test are unaffected.
class RatingButton extends StatelessWidget {
  const RatingButton({super.key, required ServiceOrder this.order})
    : sale = null;

  /// The same button on a finished bill (owner, 2026-12-22).
  const RatingButton.sale({super.key, required Sale this.sale}) : order = null;

  final ServiceOrder? order;
  final Sale? sale;

  Rating? _existing(RatingRepository repo) =>
      order != null ? repo.forOrder(order!.id) : repo.forSale(sale!.id);

  /// The one request for this job or bill, with the shop's ready answers.
  Future<Rating> _request(BuildContext context, RatingRepository repo) {
    final shopName = context.read<AuthState>().shopName ?? '';
    List<String>? choices;
    try {
      choices = context.read<SettingsRepository>().settings.ratingChoices;
    } on ProviderNotFoundException {
      choices = null;
    }
    final key = _askKey;
    final going = _asking[key];
    if (going != null) return going;
    final asked = order != null
        ? repo.requestFor(order!, shopName: shopName, choices: choices)
        : repo.requestForSale(sale!, shopName: shopName, choices: choices);
    _asking[key] = asked;
    return asked.whenComplete(() => _asking.remove(key));
  }

  @override
  Widget build(BuildContext context) {
    RatingRepository? repo;
    try {
      repo = context.watch<RatingRepository>();
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }
    final allowed = order != null
        ? canRequestRating(order!)
        : canRateSale(sale!);
    if (!allowed) return const SizedBox.shrink();
    final l10n = context.l10n;
    final existing = _existing(repo);
    if (existing != null && existing.answered) {
      return OutlinedButton.icon(
        key: const Key('rating-received'),
        onPressed: null,
        icon: const Icon(SolarIconsBold.star),
        label: Text(l10n.ratingReceived(existing.stars!)),
      );
    }
    return OutlinedButton.icon(
      key: const Key('ask-rating'),
      onPressed: () => _choose(context, repo!),
      icon: const Icon(SolarIconsOutline.star),
      label: Text(existing == null ? l10n.askForRating : l10n.sendRatingAgain),
    );
  }

  /// The requests on their way to the server, by job or bill: a second quick
  /// tap on slow internet waits for the first instead of making a second
  /// request (a second link) for the same job or bill.
  static final Map<String, Future<Rating>> _asking = {};

  String get _askKey => order != null ? 'o-${order!.id}' : 's-${sale!.id}';

  /// The link on WhatsApp without the two ways to pick from: once a repair
  /// is given back (Settings > After saving). Nothing when it cannot be
  /// asked, or was answered already.
  Future<void> sendLink(BuildContext context) async {
    if (canSendLink(context)) {
      await _sendLink(context, context.read<RatingRepository>());
    }
  }

  bool canSendLink(BuildContext context) {
    try {
      final rated = _existing(context.read<RatingRepository>())?.answered;
      return rated != true &&
          (order != null ? canRequestRating(order!) : canRateSale(sale!));
    } on ProviderNotFoundException {
      return false;
    }
  }

  Future<void> _choose(BuildContext context, RatingRepository repo) =>
      _chooseOnce(context, repo);

  Future<void> _chooseOnce(BuildContext context, RatingRepository repo) async {
    final l10n = context.l10n;
    final here = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.rateAskHow,
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ListTile(
                key: const Key('rate-here'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(SolarIconsOutline.smartphone),
                title: Text(l10n.rateHereTitle),
                trailing: HelpButton(
                  title: l10n.rateHereTitle,
                  body: l10n.rateHereHelp,
                  size: 18,
                ),
                onTap: () => Navigator.of(sheet).pop(true),
              ),
              ListTile(
                key: const Key('rate-link'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(ShopIcons.whatsapp),
                title: Text(l10n.rateLinkTitle),
                trailing: HelpButton(
                  title: l10n.rateLinkTitle,
                  body: l10n.rateLinkHelp,
                  size: 18,
                ),
                onTap: () => Navigator.of(sheet).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
    if (here == null || !context.mounted) return;
    if (here) {
      await _rateHere(context, repo);
    } else {
      await _sendLink(context, repo);
    }
  }

  /// The customer rates on this phone: the same page a link opens, full
  /// screen, with "Done" at the end to hand the phone back.
  Future<void> _rateHere(BuildContext context, RatingRepository repo) async {
    final messenger = ScaffoldMessenger.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final navigator = Navigator.of(context, rootNavigator: true);
    try {
      final rating = await _request(context, repo);
      await navigator.push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => RateScreen(token: rating.token, atCounter: true),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ruleTextIn(lang, plainError(e)))),
      );
    }
  }

  Future<void> _sendLink(BuildContext context, RatingRepository repo) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    RatingPageHost host;
    try {
      host = context.read<RatingPageHost>();
    } on ProviderNotFoundException {
      host = const RatingPageHost();
    }
    final own = context.read<SettingsRepository>().settings.publicWebAddress;
    final address = ratingAddress(shopAddress: own, projectId: host.projectId);
    if (address == null || ratingLink(address, 'x') == null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.ratingNeedsWebAddress)),
      );
      return;
    }
    // The free address is only there once the page has been published: a
    // link is not sent until it answers.
    if (own.trim().isEmpty) {
      final state = await host.check(address);
      if (state != RatingPageState.up) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              state == RatingPageState.unreachable
                  ? l10n.ratePageOffline
                  : l10n.ratePageNotUp,
            ),
          ),
        );
        return;
      }
    }
    if (!context.mounted) return;
    try {
      final rating = await _request(context, repo);
      final link = ratingLink(address, rating.token)!;
      final wa = whatsAppUri(
        order?.customerPhone ?? sale?.customerPhone ?? '',
        ratingMessage(
          shopName: rating.shopName,
          firstName: rating.customerFirstName,
          device: rating.device,
          link: link,
          sale: rating.isSale,
        ),
      );
      if (wa != null &&
          await launchUrl(wa, mode: LaunchMode.externalApplication)) {
        return;
      }
      await Clipboard.setData(ClipboardData(text: link.toString()));
      messenger.showSnackBar(SnackBar(content: Text(l10n.ratingLinkCopied)));
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ruleTextIn(lang, plainError(e)))),
      );
    }
  }
}
