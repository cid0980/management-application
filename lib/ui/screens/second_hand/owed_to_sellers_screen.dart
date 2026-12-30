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
import '../../../domain/common/initials.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/page_top.dart';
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
      return UnderPageTop(
        child: EmptyState(
          icon: SolarIconsOutline.checkCircle,
          title: l10n.owedToSellersNone,
          key: const Key('owed-sellers-none'),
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
    return Material(
      type: MaterialType.transparency,
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: PageTop()),
          SliverToBoxAdapter(
            child: OwedFigure(
              key: const Key('owed-sellers-total'),
              words: l10n.sellersOweLabel(dues.length),
              owed: totalOwedToSellers(dues),
              small: _query.trim().isNotEmpty,
            ),
          ),
          // Stays put while the list scrolls (owner, 2026-12-22).
          PinnedHeaderSliver(
            child: NavySearchBlock(
              fieldKey: const Key('owed-sellers-search'),
              memoryKey: 'owed-sellers',
              hint: l10n.searchNameOrNumber,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SliverPadding(
            padding: PlusRoom.under(
              context,
              const EdgeInsets.fromLTRB(16, 0, 16, 16),
            ),
            sliver: SliverList.list(
              children: riseEach([
                if (shown.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.noMatchFor(_query),
                      key: const Key('owed-sellers-no-match'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final (i, due) in shown.indexed)
                  _SellerRow(due: due, green: i.isOdd),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

/// One seller: who they are and what they are owed, then each phone with its
/// Pay seller button.
class _SellerRow extends StatelessWidget {
  const _SellerRow({required this.due, required this.green});

  final SellerDue due;
  final bool green;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canCall = callUri(due.phone) != null;
    final named = due.name.trim().isNotEmpty;
    return DecoratedBox(
      key: Key('owed-seller-${due.key}'),
      decoration: kRowLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Right rings the seller, with the app's one way of opening the
          // dialler. Only who it is slides, as on Due Payments.
          SwipeCard(
            id: 'owed-${due.key}',
            radius: 0,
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
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    LetterDot(
                      due.name,
                      green: green,
                      letters: named ? initialsOf(due.name) : null,
                      icon: named ? null : SolarIconsOutline.user,
                    ),
                    const SizedBox(width: 12),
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
                            style: kRowName,
                          ),
                          if (due.phone.isNotEmpty && due.name.isNotEmpty)
                            Text(formatPhone(due.phone), style: kRowSmall),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      rupees(due.owed),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.ink,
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
          for (final d in due.phones) OwedPhoneRow(device: d, edge: 0),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// One phone still owed to its seller: what is paid and what is left as a
/// bar, the day, Pay seller (the shared sheet) and a tap to open the phone.
/// The Owed to sellers page and a supplier's page both show it (flow review
/// #28).
class OwedPhoneRow extends StatelessWidget {
  const OwedPhoneRow({super.key, required this.device, this.edge = 14});

  final SecondHandDevice device;

  /// The room at both ends: none on a page whose rows have no box.
  final double edge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = device;
    final at = d.purchasedAt ?? d.createdAt;
    return InkWell(
      key: Key('owed-phone-${d.id}'),
      // Pay here, with the same sheet as the phone's page; tap the row to
      // open the phone.
      onTap: () => context.push('/inventory/second-hand/${d.id}'),
      child: Padding(
        padding: EdgeInsets.fromLTRB(edge, 6, edge, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  SolarIconsOutline.smartphone,
                  size: 22,
                  color: GreenWhite.greenInk,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: GreenWhite.ink,
                        ),
                      ),
                      if (at != null) Text(formatDay(at), style: kRowSmall),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                PayButton(
                  key: Key('owed-pay-${d.id}'),
                  onPressed: () => paySeller(context, d),
                  words: l10n.paySeller,
                ),
              ],
            ),
            const SizedBox(height: 8),
            PaidBar(paid: d.paidToSeller, owed: d.owedToSeller),
            const SizedBox(height: 5),
            BarEnds(
              '${l10n.supplierPaid} ${rupees(d.paidToSeller)}',
              l10n.owedPhoneOfPrice(
                rupees(d.owedToSeller),
                rupees(d.purchasePrice),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
