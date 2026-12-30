import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../domain/common/money.dart';
import '../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../l10n/l10n.dart';
import 'money_calculator.dart';
import 'page_buttons.dart';

/// Several items on one bill, added up: the calculator starts from what is in
/// the box and its total goes in, as on the expense form.
Future<void> addUpInto(
  BuildContext context,
  TextEditingController amount, {
  VoidCallback? onUsed,
}) async {
  final total = await showMoneyCalculator(
    context,
    start: asAmount(amount.text),
  );
  // The box is gone if its form was closed meanwhile.
  if (total == null || !context.mounted) return;
  amount.text = '${roundMoney(total)}';
  onUsed?.call();
}

/// [addUpInto] as an icon at the end of a full-width cost box.
class CalcButton extends StatelessWidget {
  const CalcButton(this.amount, {super.key, required this.onUsed});

  final TextEditingController amount;

  /// After its total is in the box, as when it is typed.
  final VoidCallback onUsed;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('cost-calc'),
    tooltip: context.l10n.calcOpen,
    icon: const Icon(SolarIconsOutline.calculator),
    onPressed: () => addUpInto(context, amount, onUsed: onUsed),
  );
}

/// [addUpInto] as a small button under a box too narrow for the icon.
class CalcAction extends StatelessWidget {
  const CalcAction(this.amount, {super.key, required this.name});

  final TextEditingController amount;

  /// The box it fills: it may stand under two of them.
  final String name;

  @override
  Widget build(BuildContext context) => BoxAction(
    label: context.l10n.calcAddUp(name),
    icon: SolarIconsOutline.calculator,
    onPressed: () => addUpInto(context, amount),
  );
}
