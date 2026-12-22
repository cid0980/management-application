import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../data/rating_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/ratings/rating_rewards.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/value_labels.dart';
import '../../shell/plus_room.dart';
import '../../theme/green_white.dart';
import '../../widgets/loading.dart';
import '../../widgets/total_box.dart';
import 'reward_pay_sheet.dart';
import 'reward_wallets.dart';

/// ONE PERSON'S REWARD WALLET (owner's pick A, 22 Dec 2026)
///
/// What is still to pay is the big number in a black box, with earned and
/// paid under it; then each rating that earned something, then each payment.
///
/// Two doors. The owner opens anybody's from the Ratings page, with Pay at
/// the bottom. A staff member opens their own from More ([mine]): the same
/// numbers, no Pay, and never the customer's name or words.
class RewardWalletScreen extends StatefulWidget {
  const RewardWalletScreen({super.key, required this.who}) : mine = false;
  const RewardWalletScreen.mine({super.key}) : who = '', mine = true;

  /// The wallet's key (`uid:…` or `name:…`).
  final String who;
  final bool mine;

  @override
  State<RewardWalletScreen> createState() => _RewardWalletScreenState();
}

class _RewardWalletScreenState extends State<RewardWalletScreen> {
  late final String _key = widget.mine
      ? 'uid:${context.read<AuthState>().user?.uid ?? ''}'
      : widget.who;

  @override
  void initState() {
    super.initState();
    // After this frame: loading notifies, and a notify during build throws.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ratings = context.read<RatingRepository>();
      ratings.load();
      if (widget.mine) {
        ratings.loadMyPayouts(context.read<AuthState>().user?.uid ?? '');
      } else {
        ratings.loadPayouts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final repo = context.watch<RatingRepository>();
    if (repo.loading && repo.ratings.isEmpty) {
      return LoadingWords(first: l10n.loadingRatings);
    }
    if (repo.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(repo.error!, textAlign: TextAlign.center),
        ),
      );
    }
    final data = RewardData.of(context);
    if (data == null) return const SizedBox.shrink();
    final wallet = walletFor(_key, data.wallets);
    final name = wallet.name.isEmpty ? l10n.technician : wallet.name;
    final ratings = [
      for (final r in repo.ratings)
        if (data.keyOf(r) == _key && data.amountOf(r) > 0) r,
    ];
    ratings.sort((a, b) => b.ratedAt!.compareTo(a.ratedAt!));
    final payments = payoutsTo(_key, repo.payouts);
    // Payments not read (no internet, or refused): "to pay" would be too
    // much, so it is not said.
    final known = repo.payoutsRead;
    Widget small(String label, String value, Key key) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TotalBox.small),
          Text(
            value,
            key: key,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: GreenWhite.onNight,
            ),
          ),
        ],
      ),
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: Text(text, style: theme.textTheme.titleMedium),
    );
    Widget none(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Text(text, style: theme.textTheme.bodySmall),
    );
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: PlusRoom.under(
              context,
              const EdgeInsets.fromLTRB(16, 4, 16, 24),
            ),
            children: [
              if (!widget.mine)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    name,
                    key: const Key('wallet-name'),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              TotalBox(
                key: const Key('wallet-total'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.mine ? l10n.myDayToCollect : l10n.walletToPay,
                      style: TotalBox.small,
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        known ? rupees(wallet.due) : '–',
                        key: const Key('wallet-due'),
                        style: TotalBox.big(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        small(
                          l10n.rewardWalletEarned,
                          rupees(wallet.earned),
                          const Key('wallet-earned'),
                        ),
                        const SizedBox(width: 12),
                        small(
                          l10n.walletPaid,
                          known ? rupees(wallet.paid) : '–',
                          const Key('wallet-paid'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              LinedCard(
                children: [
                  heading(l10n.navRatings),
                  if (ratings.isEmpty) none(l10n.ratingRewardsNoneYet),
                  for (final r in ratings) ...[
                    LinedCard.line,
                    ListTile(
                      key: Key('wallet-rating-${r.token}'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                      ),
                      title: Text(
                        r.isSale
                            ? l10n.ratingBill(r.orderNumber)
                            : l10n.ratingJob(r.orderNumber),
                      ),
                      subtitle: Row(
                        children: [
                          for (var i = 0; i < 5; i++)
                            Icon(
                              i < (r.personStars ?? 0)
                                  ? SolarIconsBold.star
                                  : SolarIconsOutline.star,
                              size: 15,
                              color: Colors.amber.shade800,
                            ),
                          const SizedBox(width: 8),
                          Flexible(child: Text(formatDay(r.ratedAt!))),
                        ],
                      ),
                      trailing: Text(
                        '+ ${rupees(data.amountOf(r))}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: GreenWhite.greenInk,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              LinedCard(
                children: [
                  heading(l10n.walletPayments),
                  if (payments.isEmpty) none(l10n.walletNoPayments),
                  for (final p in payments) ...[
                    LinedCard.line,
                    ListTile(
                      key: Key('wallet-payment-${p.id}'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                      ),
                      title: Text(formatDay(p.at)),
                      subtitle: Text(shopValue(context, p.method)),
                      trailing: Text(
                        rupees(p.amount),
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (!widget.mine && !wallet.isEmpty)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('wallet-pay'),
                  // Open with nothing due too: Undo is in the same sheet.
                  onPressed: known
                      ? () => showRewardPaySheet(
                          context,
                          wallet: wallet,
                          name: name,
                        )
                      : null,
                  child: Text(
                    wallet.due > 0 ? l10n.rewardPay : l10n.rewardPaidBefore,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
