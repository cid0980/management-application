import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/settings_repository.dart';
import '../../domain/common/money.dart';
import '../../domain/sales/card_charge.dart';
import '../../domain/settings/shop_settings.dart';
import '../../l10n/l10n.dart';
import 'card_charge_text.dart';
import 'shop_ui.dart';

/// Money taken in one of the small sheets (an advance, a balance): how much,
/// how, and by card the kind of card and its rate.
typedef MoneyTaken = ({
  num amount,
  String method,
  String cardKind,
  num cardChargePct,
  String note,
});

/// What was typed and picked in a sheet, with the rate that goes with it:
/// none unless it was by card.
MoneyTaken moneyTaken(
  num amount,
  String method,
  String? cardKind,
  ShopSettings? settings, [
  String note = '',
]) {
  final pct = method == 'Card' && cardKind != null
      ? settings?.cardPct(cardKind) ?? 0
      : 0;
  return (
    amount: amount,
    method: method,
    cardKind: pct > 0 ? cardKind! : '',
    cardChargePct: pct,
    note: note,
  );
}

/// The shop's settings, or null where there are none (some tests).
ShopSettings? shopSettingsOf(BuildContext context) {
  return _settingsOf(context);
}

/// What stops a money sheet from saving before anything is picked: how it
/// was paid, and by card which card where the shop charges for cards. Null
/// when both are picked. Nothing is picked for them (owner, 2026-12-24), so
/// a UPI payment is never saved as cash by one tap.
String? howPaidError(
  BuildContext context, {
  required String? method,
  String? cardKind,
  ShopSettings? settings,
}) {
  if (method == null || method.isEmpty) return context.l10n.pickHowPaid;
  if (method == 'Card' &&
      (settings?.chargesForCards ?? false) &&
      cardKind == null) {
    return context.l10n.pickWhichCard;
  }
  return null;
}

ShopSettings? _settingsOf(BuildContext context) {
  try {
    return context.read<SettingsRepository>().settings;
  } on ProviderNotFoundException {
    return null;
  }
}

/// "WHICH CARD?" UNDER A PAYMENT BY CARD (owner, 2026-12-22)
///
/// Debit or credit, each with the shop's rate, then the charge and what the
/// card machine must take. Nothing at all when the shop charges nothing.
/// Nothing is picked for them (owner, 2026-12-24): until a card is tapped
/// ([kind] null) no charge is shown, and the sheet asks for one on save
/// ([howPaidError]).
class CardChargePicker extends StatelessWidget {
  const CardChargePicker({
    super.key,
    required this.name,
    required this.settings,
    required this.kind,
    required this.amount,
    required this.onKind,
    this.chargeOf,
  });

  /// Starts the keys: 'collect' gives 'collect-card-Debit'.
  final String name;
  final ShopSettings? settings;
  final String? kind;

  /// What is paid by card, without the charge.
  final num amount;
  final ValueChanged<String> onKind;

  /// The charge at a rate, where it is not simply that of [amount]: one
  /// payment shared over several bills is charged bill by bill.
  final num Function(num pct)? chargeOf;

  @override
  Widget build(BuildContext context) {
    final s = settings;
    if (s == null || !s.chargesForCards) return const SizedBox.shrink();
    final l10n = context.l10n;
    final picked = kind;
    final pct = picked == null ? 0 : s.cardPct(picked);
    final charge = picked == null
        ? 0
        : chargeOf?.call(pct) ?? cardChargeFor(amount, pct);
    Widget line(String label, String value, Key key, {bool bold = false}) =>
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            key: key,
            children: [
              Expanded(child: Text(label)),
              const SizedBox(width: 8),
              Text(
                value,
                style: TextStyle(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.whichCard, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          ChoiceRow<String>(
            key: Key('$name-card-kind'),
            values: kCardKinds,
            selected: kind,
            labelOf: (k) =>
                l10n.cardChip(cardKindName(l10n, k), pctText(s.cardPct(k))),
            keyOf: (k) => Key('$name-card-$k'),
            onPicked: onKind,
          ),
          if (picked != null && charge > 0) ...[
            line(
              cardChargeWords(l10n, picked, pct),
              '+ ${rupees(charge)}',
              Key('$name-card-charge'),
            ),
            line(
              l10n.onCardMachine,
              rupees(roundMoney(amount + charge)),
              Key('$name-card-total'),
              bold: true,
            ),
          ],
        ],
      ),
    );
  }
}
