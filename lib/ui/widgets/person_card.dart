import 'package:flutter/material.dart';

import 'package:solar_icons/solar_icons.dart';

import '../../domain/common/initials.dart';
import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/form_look.dart';
import 'page_buttons.dart';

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
    this.note,
  });

  final String name;
  final String phone;

  /// Edit and Change, as marks ([PersonAction]).
  final List<Widget> actions;

  /// What the shop knows of them, small under the number ("Sold you 2
  /// phones").
  final String? note;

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
                      if (note case final said?)
                        Text(
                          said,
                          key: const Key('person-note'),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: context.look.inkMuted,
                          ),
                        ),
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

/// "Add more details" at the foot of a [PersonCard]: opens a small form, and
/// says what is in it once there is something. The same in Buy phone, Repair
/// and Sales (owner, 2026-12-29).
class PersonMoreRow extends StatelessWidget {
  const PersonMoreRow({
    super.key,
    required this.value,
    required this.onTap,
    this.error,
  });

  /// What is filled in already; empty: nothing yet.
  final String value;
  final VoidCallback onTap;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colour = context.look.accentInk;
    final words = theme.textTheme.titleSmall?.copyWith(color: colour);
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Icon(
              value.isEmpty
                  ? SolarIconsOutline.addCircle
                  : SolarIconsOutline.mapPoint,
              size: 20,
              color: colour,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  value.isEmpty
                      ? Text(context.l10n.wizMoreDetails, style: words)
                      : Text(
                          value,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                  if (error case final e?)
                    Text(
                      e,
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (value.isEmpty)
              Icon(SolarIconsOutline.altArrowRight, size: 20, color: colour)
            else
              WordPill(context.l10n.edit),
          ],
        ),
      ),
    );
  }
}

/// A mark at the end of a [PersonCard], with no line round it (owner,
/// 2026-12-23), on a soft round ground so it reads as a button (owner,
/// 2026-12-30), like the marks on an item.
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
    style: softIconLook(context),
    constraints: const BoxConstraints.tightFor(width: 40, height: 40),
    padding: EdgeInsets.zero,
    icon: Icon(icon, size: 20),
    onPressed: onPressed,
  );
}
