import 'package:flutter/material.dart';

import '../../domain/common/initials.dart';
import '../theme/app_theme.dart';
import '../theme/form_look.dart';

/// WHO IT IS, ONCE PICKED: the customer of a repair or a bill, and the seller
/// of a phone. One card for all of them (owner, 2026-12-29): the first
/// letters, the name over the number, and what can be done at the right.
class PersonCard extends StatelessWidget {
  const PersonCard({
    super.key,
    required this.name,
    required this.phone,
    required this.actions,
    this.wrong = false,
    this.below,
  });

  final String name;
  final String phone;

  /// Edit and Change, as marks ([PersonAction]).
  final List<Widget> actions;

  /// Something is wrong with them: a red line round the card.
  final bool wrong;

  /// A line of its own under the name.
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initials = initialsOf(name, fallback: '');
    return Material(
      color: AppTheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: wrong ? theme.colorScheme.error : context.look.stepOff,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.onPrimaryContainer,
                  child: Text(
                    initials.isEmpty ? '?' : initials,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? phone : name,
                        style: theme.textTheme.titleMedium,
                      ),
                      if (name.isNotEmpty && phone.isNotEmpty)
                        Text(phone, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                ...actions,
              ],
            ),
          ),
          if (below case final line?) ...[
            Divider(height: 1, color: context.look.stepOff),
            line,
          ],
        ],
      ),
    );
  }
}

/// A mark at the end of a [PersonCard], with no line round it, like the marks
/// on an item (owner, 2026-12-23).
class PersonAction extends StatelessWidget {
  const PersonAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    constraints: const BoxConstraints.tightFor(width: 42, height: 44),
    padding: EdgeInsets.zero,
    icon: Icon(icon, size: 20),
    onPressed: onPressed,
  );
}
