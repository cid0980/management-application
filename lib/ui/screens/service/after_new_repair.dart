import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../domain/common/contact_links.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/contact_buttons.dart';
import 'repair_print.dart';
import 'service_detail_screen.dart' show serviceCustomerMessage;

/// What the counter picked after a new repair was saved.
enum _Next { print, whatsApp, open }

/// AFTER A NEW REPAIR IS SAVED
///
/// The three things a counter does next with a phone just taken in: print
/// its job card, tell the customer on WhatsApp that it came in, or open the
/// job. A small sheet instead of a snackbar that was gone before anyone read
/// it. Closing it does nothing.
///
/// Not waited on by the form: whoever opened the form carries on with the
/// saved job meanwhile. What is picked runs from the app's own root, since
/// the page the form was opened over may have closed by then (the last
/// draft finished from the drafts page closes that page).
Future<void> offerAfterNewRepair(
  BuildContext context,
  ServiceOrder order,
) async {
  final root = Navigator.of(context, rootNavigator: true).context;
  final router = GoRouter.maybeOf(context);
  final hasPhone = order.customerPhone.trim().isNotEmpty;
  // Worked out now, from where the form was opened: the shop's name signs it.
  final message = serviceCustomerMessage(context, order);
  final next = await showModalBottomSheet<_Next>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (sheet) {
      final l10n = sheet.l10n;
      return SafeArea(
        top: false,
        child: Column(
          key: const Key('after-new-repair'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.savedNamed(order.orderNumber),
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
            ),
            ListTile(
              key: const Key('after-save-print'),
              leading: const Icon(SolarIconsOutline.printer),
              title: Text(l10n.printJobCard),
              onTap: () => Navigator.of(sheet).pop(_Next.print),
            ),
            if (hasPhone)
              ListTile(
                key: const Key('after-save-whatsapp'),
                leading: const Icon(SolarIconsOutline.chatRoundDots),
                title: Text(l10n.repairsAfterSaveWhatsApp),
                onTap: () => Navigator.of(sheet).pop(_Next.whatsApp),
              ),
            if (router != null)
              ListTile(
                // The key the snackbar's Open had, which this replaces.
                key: const Key('saved-open'),
                leading: const Icon(SolarIconsOutline.altArrowRight),
                title: Text(l10n.repairsAfterSaveOpen),
                onTap: () => Navigator.of(sheet).pop(_Next.open),
              ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
  if (next == null || !root.mounted) return;
  switch (next) {
    case _Next.print:
      await printRepairPaper(root, order);
    case _Next.whatsApp:
      await openContactLink(root, whatsAppUri(order.customerPhone, message));
    case _Next.open:
      router?.go('/service/${order.id}');
  }
}
