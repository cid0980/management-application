import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/firestore_errors.dart';
import '../../../data/offline_write.dart' show NeedsInternet;
import '../../../data/second_hand_repository.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../../l10n/value_labels.dart';
import '../../widgets/pay_fields.dart';
import '../../widgets/card_charge_picker.dart' show howPaidError;
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/margins.dart';
import '../../widgets/shop_ui.dart';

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
  final paid = await showInputSheet<(num, String)>(
    context: context,
    builder: (_) => PaySellerSheet(owed: device.owedToSeller),
  );
  if (paid == null || !context.mounted) return;
  final (amount, method) = paid;
  final messenger = ScaffoldMessenger.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final done = context.l10n.paidSeller;
  try {
    await repo.addSellerPayment(
      device.id,
      SellerPayment(amount: amount, method: method, at: DateTime.now()),
    );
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

/// Pay the seller what is left, or part of it.
class PaySellerSheet extends StatefulWidget {
  const PaySellerSheet({super.key, required this.owed});

  final num owed;

  @override
  State<PaySellerSheet> createState() => _PaySellerSheetState();
}

class _PaySellerSheetState extends State<PaySellerSheet> {
  /// Empty, with "All ₹X" under it; nothing picked (owner, 2026-12-24).
  final _amount = TextEditingController();
  String? _method;
  String? _error;
  String? _methodError;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.paySellerTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AmountWithAll(
            amount: widget.owed,
            controller: _amount,
            allKey: const Key('pay-seller-fill'),
            onFilled: () => setState(() => _error = null),
            field: TextField(
            key: const Key('pay-seller-amount'),
            controller: _amount,
            keyboardType: moneyKeyboard,
            inputFormatters: moneyInput(),
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              label: FieldLabel(l10n.amount, required: true),
              prefixIcon: const Icon(Icons.currency_rupee, size: 20),
              errorText: _error,
              helperText: l10n.owedToSellerLine(rupees(widget.owed)),
            ),
          ),
          ),
          ChoiceRow<String>(
            // Card too, as in Buy phone (owner, 2026-12-22).
            values: const ['Cash', 'UPI', 'Card'],
            selected: _method,
            labelOf: (m) => shopValue(context, m),
            keyOf: (m) => Key('pay-seller-method-$m'),
            onPicked: (m) => setState(() {
              _method = m;
              _methodError = null;
            }),
          ),
          PickError(_methodError),
        ],
      ),
      actions: [
        FilledButton.icon(
          key: const Key('pay-seller-save'),
          onPressed: () {
            final amount = asAmount(_amount.text);
            if (amount <= 0) {
              setState(() => _error = l10n.amountNeeded);
              return;
            }
            if (amount > widget.owed) {
              setState(
                () => _error = l10n.paySellerTooMuch(rupees(widget.owed)),
              );
              return;
            }
            final howPaid = howPaidError(context, method: _method);
            if (howPaid != null) {
              setState(() => _methodError = howPaid);
              return;
            }
            Navigator.of(context).pop((amount, _method!));
          },
          icon: const Icon(SolarIconsOutline.banknote),
          label: Text(l10n.paySeller),
        ),
      ],
    );
  }
}
