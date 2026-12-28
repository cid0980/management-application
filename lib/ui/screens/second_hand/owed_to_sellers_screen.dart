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
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/inventory/seller_dues.dart';
import '../../../domain/common/contact_links.dart';
import '../../../l10n/l10n.dart';
import '../../theme/green_white.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/total_box.dart';
import 'pay_seller.dart';
import '../../shell/plus_room.dart';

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
    // The search box finds a seller by name or number, or by the phone they
    // sold. The total at the top stays everyone's.
    final shown = dues
        .where(
          (due) =>
              matchesQuery(_query, [due.name, due.phone]) ||
              due.phones.any((d) => d.matches(_query)),
        )
        .toList();
    return Column(
      children: [
        // Stays put while the list scrolls (owner, 2026-12-22).
        NavySearchBlock(
          fieldKey: const Key('owed-sellers-search'),
          memoryKey: 'owed-sellers',
          hint: l10n.searchNameOrNumber,
          onChanged: (v) => setState(() => _query = v),
        ),
        Expanded(
          child: ListView(
            padding: PlusRoom.under(context, const EdgeInsets.fromLTRB(16, 4, 16, 16)),
            children: riseEach([
              TotalBox(
                key: const Key('owed-sellers-total'),
                parts: [
                  TotalPart(
                    l10n.sellersOweLabel(dues.length),
                    value: rupees(totalOwedToSellers(dues)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.noMatchFor(_query),
                    key: const Key('owed-sellers-no-match'),
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final due in shown) _SellerCard(due: due),
            ]),
          ),
        ),
      ],
    );
  }
}

/// One seller: who they are and what they are owed, then each phone with its
/// Pay seller button.
class _SellerCard extends StatelessWidget {
  const _SellerCard({required this.due});

  final SellerDue due;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final canCall = callUri(due.phone) != null;
    return Padding(
      key: Key('owed-seller-${due.key}'),
      padding: const EdgeInsets.only(bottom: 12),
      child: LinedCard(
        children: [
          // Right rings the seller, with the app's one way of opening the
          // dialler. Only who it is slides, as on Due Payments.
          SwipeCard(
            id: 'owed-${due.key}',
            right: canCall
                ? SwipeAction(
                    icon: SolarIconsOutline.phone,
                    label: l10n.contactCall,
                    run: () => openContactLink(context, callUri(due.phone)),
                  )
                : null,
            child: ColoredBox(
              color: GreenWhite.surface,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            due.name.isEmpty
                                ? (due.phone.isEmpty
                                      ? l10n.owedSellerUnnamed
                                      : formatPhone(due.phone))
                                : due.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                          if (due.phone.isNotEmpty && due.name.isNotEmpty)
                            Text(
                              formatPhone(due.phone),
                              style: theme.textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      rupees(due.owed),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: GreenWhite.lossInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (canCall) ...[
                      const SizedBox(width: 10),
                      const SwipeGrip(),
                    ],
                  ],
                ),
              ),
            ),
          ),
          for (final d in due.phones) ...[
            LinedCard.line,
            OwedPhoneRow(device: d),
          ],
        ],
      ),
    );
  }
}

/// One phone still owed to its seller: what is left of what was paid, the
/// day, Pay seller (the shared sheet) and a tap to open the phone. The Owed
/// to sellers page and a supplier's page both show it (flow review #28).
class OwedPhoneRow extends StatelessWidget {
  const OwedPhoneRow({super.key, required this.device});

  final SecondHandDevice device;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final d = device;
    return ListTile(
      key: Key('owed-phone-${d.id}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      leading: const SoftIcon(SolarIconsOutline.smartphone),
      title: Text(
        d.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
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
        style: theme.textTheme.bodySmall,
      ),
      // Pay here, with the same sheet as the phone's page; tap the
      // row to open the phone.
      // Long words (Tamil) go on two lines, so the phone's name keeps
      // its room.
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 116),
        child: FilledButton(
          key: Key('owed-pay-${d.id}'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
          ),
          onPressed: () => paySeller(context, d),
          child: Text(l10n.paySeller, textAlign: TextAlign.center),
        ),
      ),
      onTap: () => context.push('/inventory/second-hand/${d.id}'),
    );
  }
}
