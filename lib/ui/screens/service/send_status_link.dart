import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/rating_page.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/contact_links.dart';
import '../../../domain/ratings/rating.dart' show ratingAddress;
import '../../../domain/service/service_order.dart';
import '../../../domain/service/status_link.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/save_guard.dart';
import 'service_detail_screen.dart' show serviceCustomerMessage;

/// Where this shop's status pages are: its own web address, or the free one
/// of the app's project. Null when neither is known, and in a test with no
/// settings. Read while the page is still there; asked when needed.
({String address, StatusPageHost host})? statusPageOf(BuildContext context) {
  StatusPageHost host;
  try {
    host = context.read<StatusPageHost>();
  } on ProviderNotFoundException {
    host = const StatusPageHost();
  }
  String own;
  try {
    own = context.read<SettingsRepository>().settings.publicWebAddress;
  } on ProviderNotFoundException {
    own = '';
  }
  final address = ratingAddress(shopAddress: own, projectId: host.projectId);
  if (address == null || statusLink(address, 'x') == null) return null;
  return (address: address, host: host);
}

/// The status page's address once it has answered, or null: a link that
/// leads nowhere is never put in a message. Never longer than [within], so
/// WhatsApp is not held up on a bad connection.
Future<String?> statusAddressIfUp(
  ({String address, StatusPageHost host})? page, {
  Duration within = const Duration(seconds: 4),
}) async {
  if (page == null) return null;
  final state = await page.host
      .check(page.address)
      .timeout(within, onTimeout: () => RatingPageState.unreachable);
  return state == RatingPageState.up ? page.address : null;
}

/// [message] with the customer's link under it, or as it is without one.
String withStatusLink(
  AppLocalizations l10n,
  String message,
  String? address,
  String token,
) {
  final link = statusLink(address, token);
  return link == null
      ? message
      : '$message\n\n${l10n.waStatusLink(link.toString())}';
}

/// For a button on a message at the foot: opens WhatsApp with the message for
/// [order] as it is, their link under it when the page answers. Everything is
/// read from [context] now, as the page may be gone when it is pressed.
VoidCallback tellCustomerLater(BuildContext context, ServiceOrder order) {
  final l10n = context.l10n;
  final page = statusPageOf(context);
  final message = serviceCustomerMessage(context, order);
  return () async {
    final up = await statusAddressIfUp(page);
    final wa = whatsAppUri(
      order.customerPhone,
      withStatusLink(l10n, message, up, order.statusToken),
    );
    if (wa != null) await launchUrl(wa, mode: LaunchMode.externalApplication);
  };
}

/// "Send status link" on a repair's page: the message for where the repair
/// is now, with the link, in WhatsApp. A job from before the link gets its
/// code here. Without a number the message is copied.
Future<void> sendStatusLink(BuildContext context, ServiceOrder order) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final repo = context.read<ServiceRepository>();
  final page = statusPageOf(context);
  final message = serviceCustomerMessage(context, order);
  void say(String words) =>
      messenger.showSnackBar(SnackBar(content: Text(words)));
  final state = page == null
      ? RatingPageState.notPublished
      : await page.host.check(page.address);
  if (state != RatingPageState.up) {
    say(
      state == RatingPageState.unreachable
          ? l10n.statusPageOffline
          : l10n.statusPageNotUp,
    );
    return;
  }
  if (!context.mounted) return;
  final job = await guardSave(context, () => repo.ensureStatusToken(order.id));
  if (job == null || !context.mounted) return;
  final full = withStatusLink(l10n, message, page!.address, job.statusToken);
  final wa = whatsAppUri(order.customerPhone, full);
  if (wa == null) {
    await Clipboard.setData(ClipboardData(text: full));
    say(l10n.statusNoWhatsApp);
    return;
  }
  await openContactLink(context, wa);
}
