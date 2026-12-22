import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../widgets/rise_in.dart';
import '../../../data/second_hand_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/common/search.dart';
import '../../../domain/inventory/seller_dues.dart';
import '../../../domain/common/contact_links.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/contact_buttons.dart'
    show SwipeToContact, openContactLink, shopNameOf;
import '../../widgets/shop_ui.dart';
import 'pay_seller.dart';
import '../../shell/plus_room.dart';
import '../../theme/app_theme.dart' show AppTheme;

/// OWED TO SELLERS
///
/// Phones bought with an advance and not yet paid for, by seller: how much
/// is still owed, and which phone it is for. "Pay seller" on a phone records
/// a payment (money out on its day) with the same sheet as the phone's page;
/// tap the phone to open it.
class OwedToSellersScreen extends StatefulWidget {
  const OwedToSellersScreen({super.key});

  @override
  State<OwedToSellersScreen> createState() => _OwedToSellersScreenState();
}

class _OwedToSellersScreenState extends State<OwedToSellersScreen> {
  String _query = SearchMemory.read('owed-sellers');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repo = context.watch<SecondHandRepository>();
    final dues = sellerDues(repo.devices);
    if (dues.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(SolarIconsOutline.checkCircle, size: 40),
              const SizedBox(height: 12),
              Text(
                l10n.owedToSellersNone,
                key: const Key('owed-sellers-none'),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    final theme = Theme.of(context);
    // The search box finds a seller by name or number, or by the phone they
    // sold. The total at the top stays everyone's.
    final shown = dues
        .where(
          (due) =>
              matchesQuery(_query, [due.name, due.phone]) ||
              due.phones.any((d) => d.matches(_query)),
        )
        .toList();
    return ListView(
      padding: PlusRoom.under(context, const EdgeInsets.all(16)),
      children: riseEach([
        NavySearchBlock(
          fieldKey: const Key('owed-sellers-search'),
          memoryKey: 'owed-sellers',
          hint: l10n.searchNameOrNumber,
          onChanged: (v) => setState(() => _query = v),
        ),
        Text(
          l10n.owedToSellersTotal(
            formatIndianNumber(totalOwedToSellers(dues)),
            dues.length,
          ),
          key: const Key('owed-sellers-total'),
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.noMatchFor(_query),
              key: const Key('owed-sellers-no-match'),
              textAlign: TextAlign.center,
            ),
          ),
        for (final due in shown)
          // Swipe right to call the seller, left for WhatsApp (owner,
          // 2026-12-22).
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SwipeToContact(
              id: 'owed-${due.key}',
              phone: due.phone,
              outline: AppTheme.borderSubtle,
              message: () => l10n.waHello(due.name, shopNameOf(context)),
              child: Card(
                key: Key('owed-seller-${due.key}'),
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              due.name.isEmpty
                                  ? (due.phone.isEmpty
                                        ? l10n.owedSellerUnnamed
                                        : formatPhone(due.phone))
                                  : due.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(rupees(due.owed), style: theme.textTheme.titleSmall),
                          // Ring the seller from here, with the app's one way of
                          // opening the dialler.
                          if (due.phone.isNotEmpty)
                            IconButton(
                              key: Key('owed-call-${due.key}'),
                              tooltip: l10n.contactCall,
                              onPressed: () =>
                                  openContactLink(context, callUri(due.phone)),
                              icon: const Icon(SolarIconsOutline.phone),
                            ),
                        ],
                      ),
                      if (due.phone.isNotEmpty && due.name.isNotEmpty)
                        Text(
                          formatPhone(due.phone),
                          style: theme.textTheme.bodySmall,
                        ),
                      const SizedBox(height: 4),
                      for (final d in due.phones)
                        ListTile(
                          key: Key('owed-phone-${d.id}'),
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            d.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            [
                              l10n.owedPhoneOfPrice(
                                rupees(d.owedToSeller),
                                rupees(d.purchasePrice),
                              ),
                              if ((d.purchasedAt ?? d.createdAt) != null)
                                formatDay((d.purchasedAt ?? d.createdAt)!),
                            ].join(' · '),
                          ),
                          // Pay here, with the same sheet as the phone's page;
                          // tap the row to open the phone.
                          trailing: FilledButton.tonal(
                            key: Key('owed-pay-${d.id}'),
                            onPressed: () => paySeller(context, d),
                            child: Text(l10n.paySeller),
                          ),
                          onTap: () =>
                              context.push('/inventory/second-hand/${d.id}'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
