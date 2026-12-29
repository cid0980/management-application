import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/firestore_errors.dart';
import '../../../data/offline_write.dart'
    show NeedsInternet, refuseHalfSplitOffline;
import '../../../data/second_hand_repository.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/card_charge_picker.dart' show MoneyTaken;
import '../../widgets/input_sheet.dart';
import '../../widgets/margins.dart';
import '../../widgets/money_sheet.dart';

/// PAY THE SELLER — THE ONE WAY, FROM EVERYWHERE
///
/// A phone bought with an advance: pay the seller part or all of what is
/// left, money out on its day. The phone page (More > Pay seller, and the red
/// "Owed to the seller" line) and the Owed to sellers page all come here, so
/// the sheet, its checks and what it says on a refusal are the same.
///
/// The payment is added to the record as it stands now, not to the copy on
/// the screen. A payment that clears what is owed needs internet
/// ([NeedsInternet]); that, and a refused amount, are said in plain words.
Future<void> paySeller(BuildContext context, SecondHandDevice device) async {
  // Money out of the drawer, and part of what the phone cost: the owner's,
  // like the Owed to sellers page (flow review 20).
  if (!isShopAdmin(context, listen: false)) return;
  final repo = context.read<SecondHandRepository>();
  final paid = await showInputSheet<List<MoneyTaken>>(
    context: context,
    askBeforeClose: true,
    builder: (_) => PaySellerSheet(owed: device.owedToSeller),
  );
  if (paid == null || paid.isEmpty || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final done = context.l10n.paidSeller;
  try {
    refuseHalfSplitOffline([
      for (final p in paid) p.amount,
    ], device.owedToSeller);
    // One payment, or the cash part and the UPI part of a split, each its
    // own payment to the seller; the rest stays owed (change A).
    for (final part in paid) {
      await repo.addSellerPayment(
        device.id,
        SellerPayment(
          amount: part.amount,
          method: part.method,
          at: DateTime.now(),
          note: part.note,
        ),
      );
    }
    messenger.showSnackBar(SnackBar(content: Text(done)));
  } on SoldDeviceLocked catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(ruleTextIn(lang, plainError(e)))),
    );
  } on SellerPaymentRefused catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(ruleTextIn(lang, e.message))),
    );
  } on NeedsInternet catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(ruleTextIn(lang, e.message))),
    );
  }
}

/// Pay the seller what is left, or part of it: the one money sheet
/// ([MoneySheet]) with its words for Pay seller.
class PaySellerSheet extends StatelessWidget {
  const PaySellerSheet({super.key, required this.owed});

  final num owed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MoneySheet(
      name: 'pay-seller',
      title: l10n.paySellerTitle,
      owed: owed,
      amountLabel: l10n.amount,
      amountRequired: true,
      amountIcon: true,
      amountHelper: l10n.owedToSellerLine(rupees(owed)),
      check: (amount) => amount <= 0
          ? l10n.amountNeeded
          : amount > owed
          ? l10n.paySellerTooMuch(rupees(owed))
          : null,
      confirm: l10n.paySeller,
      confirmKey: const Key('pay-seller-save'),
      confirmIcon: SolarIconsOutline.banknote,
      // Card too, as in Buy phone (owner, 2026-12-22); money out, so no
      // card charge.
      cardCharge: false,
      moneyOut: true,
    );
  }
}
