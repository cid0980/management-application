import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../l10n/l10n.dart';
import '../../l10n/value_labels.dart';
import '../theme/green_white.dart';
import 'pattern_lock.dart' show PatternView;

/// The lock: its kind, and the PIN, password or pattern — hidden until
/// someone taps Show, because the code is the customer's or the seller's.
/// One card for a repair and a second-hand phone (owner, 2026-12-28).
class LockCard extends StatefulWidget {
  const LockCard({
    super.key,
    required this.type,
    required this.value,
    this.noCodeOnPurpose = false,
  });

  /// 'None', 'PIN', 'Pattern', 'Password' or the shop's own word.
  final String type;

  /// The code, or a pattern as PatternLock.format keeps it.
  final String value;

  /// No code because the customer gave none, ticked when the job came in
  /// (flow review 45): said as that, not as a code nobody wrote down.
  final bool noCodeOnPurpose;

  @override
  State<LockCard> createState() => _LockCardState();
}

class _LockCardState extends State<LockCard> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final type = widget.type;
    final value = widget.value.trim();
    final none = type.isEmpty || type == 'None';
    final isPattern = type == 'Pattern';
    return Card(
      key: const Key('lock-card'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(SolarIconsOutline.lock, color: GreenWhite.greenInk),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.lock, style: theme.textTheme.titleSmall),
                  Text(
                    none ? l10n.lockNone : shopValue(context, type),
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (!none && value.isEmpty)
                    Text(
                      widget.noCodeOnPurpose
                          ? l10n.lockCustomerWontSay
                          : l10n.lockNotGiven,
                      key: const Key('lock-not-given'),
                      style: theme.textTheme.bodySmall,
                    ),
                  if (!none && value.isNotEmpty && _shown) ...[
                    const SizedBox(height: 8),
                    if (isPattern)
                      PatternView(key: const Key('lock-pattern'), value: value)
                    else
                      SelectableText(
                        value,
                        key: const Key('lock-value'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          letterSpacing: 2,
                        ),
                      ),
                  ] else if (!none && value.isNotEmpty)
                    Text(
                      '••••••',
                      style: theme.textTheme.titleMedium?.copyWith(
                        letterSpacing: 2,
                      ),
                    ),
                ],
              ),
            ),
            if (!none && value.isNotEmpty)
              TextButton.icon(
                key: const Key('lock-show'),
                onPressed: () => setState(() => _shown = !_shown),
                icon: Icon(
                  _shown ? SolarIconsOutline.eyeClosed : SolarIconsOutline.eye,
                ),
                label: Text(_shown ? l10n.lockHide : l10n.lockShow),
              ),
          ],
        ),
      ),
    );
  }
}
