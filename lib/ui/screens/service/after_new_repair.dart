import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../domain/common/contact_links.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/contact_buttons.dart';
import '../../theme/shop_icons.dart';
import 'repair_print.dart';
import 'send_status_link.dart';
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
///
/// [earlier] are the phones of the same visit saved before [order] with
/// "Save & add another phone": their numbers are in the title and each has
/// its own WhatsApp line. Print prints the whole visit (repair_print.dart).
Future<void> offerAfterNewRepair(
  BuildContext context,
  ServiceOrder order, {
  List<ServiceOrder> earlier = const [],
}) async {
  final root = Navigator.of(context, rootNavigator: true).context;
  final router = GoRouter.maybeOf(context);
  final phones = [
    for (final o in earlier)
      if (o.id != order.id) o,
    order,
  ];
  final several = phones.length > 1;
  // Worked out now, from where the form was opened: the shop's name signs it.
  final messages = {
    for (final o in phones) o.id: serviceCustomerMessage(context, o),
  };
  // The status link goes in the message once its page has answered; asked
  // now, so it is known by the time WhatsApp is tapped.
  final words = context.l10n;
  final address = statusAddressIfUp(statusPageOf(context));
  ServiceOrder? toSend;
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
                l10n.savedNamed(phones.map((o) => o.orderNumber).join(', ')),
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
            ),
            ListTile(
              key: const Key('after-save-print'),
              leading: const Icon(SolarIconsOutline.printer),
              title: Text(l10n.printJobCard),
              onTap: () => Navigator.of(sheet).pop(_Next.print),
            ),
            for (final o in phones)
              if (o.customerPhone.trim().isNotEmpty)
                ListTile(
                  key: Key(
                    o.id == order.id
                        ? 'after-save-whatsapp'
                        : 'after-save-whatsapp-${o.id}',
                  ),
                  leading: const Icon(ShopIcons.whatsapp),
                  title: FutureBuilder<String?>(
                    future: address,
                    builder: (_, up) => Text(
                      up.data != null && o.statusToken.isNotEmpty
                          ? l10n.afterSaveWhatsAppLink
                          : l10n.repairsAfterSaveWhatsApp,
                    ),
                  ),
                  // Which phone, when the visit has more than one.
                  subtitle: several
                      ? Text('${o.orderNumber} · ${o.device}')
                      : null,
                  onTap: () {
                    toSend = o;
                    Navigator.of(sheet).pop(_Next.whatsApp);
                  },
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
      final o = toSend ?? order;
      final up = await address;
      if (!root.mounted) return;
      await openContactLink(
        root,
        whatsAppUri(
          o.customerPhone,
          withStatusLink(words, messages[o.id] ?? '', up, o.statusToken),
        ),
      );
    case _Next.open:
      router?.go('/service/${order.id}');
  }
}
