import 'package:flutter/material.dart';

import '../../domain/common/money.dart';
import '../../l10n/l10n.dart';
import 'page_buttons.dart';

/// NOTHING IS FILLED IN FOR THEM ON A MONEY SHEET (owner, 2026-12-24)
///
/// A pay or collect sheet used to open with the whole balance typed and
/// Cash picked, so one tap saved ₹6,000 in cash when ₹2,000 came in by UPI.
/// Now the amount box starts empty and this small button under it fills the
/// whole balance when that is what was paid: still one tap, but a tap
/// someone chose.
class FillAllAction extends StatelessWidget {
  const FillAllAction({
    super.key,
    required this.amount,
    required this.controller,
    this.onFilled,
  });

  /// The whole balance.
  final num amount;
  final TextEditingController controller;

  /// After the box is filled (to clear an error, to redraw a sum).
  final VoidCallback? onFilled;

  @override
  Widget build(BuildContext context) => BoxAction(
    label: context.l10n.fillAllAmount(rupees(amount)),
    onPressed: () {
      final text = formatIndianNumber(amount);
      controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
      onFilled?.call();
    },
  );
}

/// The amount box of a money sheet with its "All ₹X" button under it.
class AmountWithAll extends StatelessWidget {
  const AmountWithAll({
    super.key,
    required this.field,
    required this.amount,
    required this.controller,
    this.allKey,
    this.onFilled,
  });

  final Widget field;
  final num amount;
  final TextEditingController controller;
  final Key? allKey;
  final VoidCallback? onFilled;

  @override
  Widget build(BuildContext context) => UnderBox(
    after: 8,
    action: amount > 0
        ? FillAllAction(
            key: allKey,
            amount: amount,
            controller: controller,
            onFilled: onFilled,
          )
        : null,
    child: field,
  );
}

/// The red line under a row of choices that nothing was picked in.
class PickError extends StatelessWidget {
  const PickError(this.text, {super.key});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final t = text;
    if (t == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(
        t,
        style: TextStyle(
          color: Theme.of(context).colorScheme.error,
          fontSize: 12.5,
        ),
      ),
    );
  }
}
