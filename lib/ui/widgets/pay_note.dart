import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../l10n/l10n.dart';
import 'big_box.dart';

/// THE PAYMENT NOTE (owner, 2026-12-29)
///
/// Under Cash, UPI and Card everywhere a payment is taken or made: what to
/// remember about it, such as who paid and from whose phone. Never needed.
/// It is kept with that payment and shown beside it, for the shop only: it
/// is not on a bill, a job sheet or a message to the customer.
class PayNoteBox extends StatelessWidget {
  const PayNoteBox({
    super.key,
    required this.name,
    required this.controller,
    this.onChanged,
  });

  /// The box's key is `'<name>-pay-note'`.
  final String name;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: BigBox(
      controller: controller,
      lines: 3,
      child: TextField(
        key: Key('$name-pay-note'),
        controller: controller,
        minLines: 1,
        maxLines: 3,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: context.l10n.payNote,
          prefixIcon: const Icon(SolarIconsOutline.notes, size: 20),
        ),
      ),
    ),
  );
}
