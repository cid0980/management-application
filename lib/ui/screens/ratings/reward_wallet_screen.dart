import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../widgets/page_top.dart';
import '../../widgets/person_photo.dart';
import '../attendance/attendance_screens.dart' show ShopMembers;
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
    final repo = context.watch<RatingRepository>();
    if (repo.loading && repo.ratings.isEmpty) {
      return UnderPageTop(child: LoadingWords(first: l10n.loadingRatings));
    }
    if (repo.error != null) {
      return UnderPageTop(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(repo.error!, textAlign: TextAlign.center),
          ),
        ),
      );
    }
    final data = RewardData.of(context);
    if (data == null) return const UnderPageTop(child: SizedBox.shrink());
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
    Widget none(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(text, style: kRowSmall),
    );
    Widget row(
      Key key,
      String title,
      Widget under,
      String amount, {
      IconData? icon,
      Color ink = GreenWhite.ink,
    }) => DecoratedBox(
      key: key,
      decoration: kRowLine,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: GreenWhite.greenInk),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: kRowName),
                  const SizedBox(height: 2),
                  under,
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(amount, style: kRowName.copyWith(color: ink)),
          ],
        ),
      ),
    );
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: PlusRoom.under(context, const EdgeInsets.only(bottom: 24)),
            children: [
              const PageTop(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!widget.mine)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            ShopMembers(
                              builder: (members) => PersonPhoto(
                                photo:
                                    members
                                        .where((m) => _key == 'uid:${m.uid}')
                                        .firstOrNull
                                        ?.photo ??
                                    '',
                                size: 48,
                                child: LetterDot(name, size: 48, green: true),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                name,
                                key: const Key('wallet-name'),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: GreenWhite.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Column(
                      key: const Key('wallet-total'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.mine ? l10n.myDayToCollect : l10n.walletToPay,
                          style: kRowSmall,
                        ),
                        BigFigure(
                          known ? rupees(wallet.due) : '–',
                          key: const Key('wallet-due'),
                        ),
                        if (known && wallet.earned > 0) ...[
                          const SizedBox(height: 10),
                          SplitBar([
                            (wallet.paid, GreenWhite.green),
                            (wallet.due > 0 ? wallet.due : 0, GreenWhite.night),
                          ]),
                        ],
                        const SizedBox(height: 6),
                        BarEnds(
                          '${l10n.walletPaid} '
                              '${known ? rupees(wallet.paid) : '–'}',
                          '${l10n.rewardWalletEarned} '
                              '${rupees(wallet.earned)}',
                        ),
                      ],
                    ),
                    ListPartHead(l10n.navRatings),
                    if (ratings.isEmpty) none(l10n.ratingRewardsNoneYet),
                    for (final r in ratings)
                      row(
                        Key('wallet-rating-${r.token}'),
                        r.isSale
                            ? l10n.ratingBill(r.orderNumber)
                            : l10n.ratingJob(r.orderNumber),
                        Row(
                          children: [
                            FiveStars(r.personStars ?? 0, size: 15),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                formatDay(r.ratedAt!),
                                style: kRowSmall,
                              ),
                            ),
                          ],
                        ),
                        '+ ${rupees(data.amountOf(r))}',
                        ink: GreenWhite.greenInk,
                      ),
                    ListPartHead(l10n.walletPayments),
                    if (payments.isEmpty) none(l10n.walletNoPayments),
                    for (final p in payments)
                      row(
                        Key('wallet-payment-${p.id}'),
                        formatDay(p.at),
                        Text(shopValue(context, p.method), style: kRowSmall),
                        rupees(p.amount),
                        icon: SolarIconsOutline.wallet,
                      ),
                  ],
                ),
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
