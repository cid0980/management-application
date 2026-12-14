import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../widgets/rise_in.dart';
import '../../../data/second_hand_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/inventory/seller_dues.dart';
import '../../../l10n/l10n.dart';

/// OWED TO SELLERS
///
/// Phones bought with an advance and not yet paid for, by seller: how much
/// is still owed, and which phone it is for. Tap a phone to open it, where
/// "Pay seller" records a payment (money out on its day).
class OwedToSellersScreen extends StatelessWidget {
  const OwedToSellersScreen({super.key});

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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: riseEach([
        Text(
          l10n.owedToSellersTotal(
            formatIndianNumber(totalOwedToSellers(dues)),
            dues.length,
          ),
          key: const Key('owed-sellers-total'),
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        for (final due in dues)
          Card(
            key: Key('owed-seller-${due.key}'),
            margin: const EdgeInsets.only(bottom: 12),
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
                      trailing: const Icon(SolarIconsOutline.altArrowRight),
                      onTap: () =>
                          context.push('/inventory/second-hand/${d.id}'),
                    ),
                ],
              ),
            ),
          ),
      ]),
    );
  }
}
