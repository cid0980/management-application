import 'package:flutter/material.dart';

import '../../l10n/rule_messages.dart';
import '../theme/app_theme.dart';

/// What a form has to say that never stops a save: one plain line each. No
/// box, no dots and no "Worth a look" over it, which read like a warning
/// (owner, 2026-12-23).
class PlainNotes extends StatelessWidget {
  const PlainNotes(
    this.notes, {
    super.key,
    this.padding = const EdgeInsets.only(top: 12),
  });

  /// A rule's own words, put in the phone's language here.
  final Iterable<String> notes;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final n in notes)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
              child: Text(
                ruleText(context, n),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.shopColors.wait,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
