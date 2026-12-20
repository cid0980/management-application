import 'package:flutter/material.dart';

import '../../domain/common/money.dart';
import '../../domain/inventory/cost_check.dart';
import '../../l10n/l10n.dart';
import 'input_sheet.dart';

/// Asks "Is this right?" when [cost] is as much as the [buyPrice] of the
/// phone (cost_check.dart). True when the cost is fine as it is or was
/// confirmed; false to go back and change it.
Future<bool> confirmCostIfBig(
  BuildContext context, {
  required num cost,
  required num buyPrice,
}) async {
  if (!costNeedsCheck(cost, buyPrice)) return true;
  final l10n = context.l10n;
  return confirmSheet(
    context,
    title: l10n.phonesCostCheckTitle,
    body: l10n.phonesCostCheckBody(rupees(cost), rupees(buyPrice)),
    yes: l10n.phonesCostCheckYes,
    no: l10n.phonesCostCheckNo,
    yesKey: const Key('cost-check-yes'),
    destructive: false,
  );
}

/// "Add ₹X to the selling price": the tick under a repair cost.
class AddToPriceTick extends StatelessWidget {
  const AddToPriceTick({
    super.key,
    required this.amount,
    required this.value,
    required this.onChanged,
  });

  final num amount;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.leading,
    value: value,
    onChanged: (v) => onChanged(v ?? false),
    title: Text(context.l10n.phonesAddToPrice(rupees(amount))),
  );
}
