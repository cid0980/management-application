import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// "No cost": one tap sets a cost box to 0, on purpose, so a job with none
/// is a choice and an empty box is never taken for it. Tapped again, it
/// clears the box, so a wrong tap can be taken back. Under the cost boxes
/// of the hand-over and of the Costs sheet on a repair (flow review 16).
class NoCostChip extends StatelessWidget {
  const NoCostChip({
    super.key,
    required this.chipKey,
    required this.picked,
    required this.onTap,
  });

  /// On the chip itself, so a tap finds it.
  final Key chipKey;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: const EdgeInsets.only(top: 6),
      child: ChoiceChip(
        key: chipKey,
        label: Text(context.l10n.handOverNoCost),
        selected: picked,
        onSelected: (_) => onTap(),
      ),
    ),
  );
}

/// What a cost box starts with: the cost, "0" when the job had none on
/// purpose ("No cost" shows picked), empty while it is not known yet.
String costBoxText(num cost, {required bool none}) =>
    cost > 0 ? '$cost' : (none ? '0' : '');
