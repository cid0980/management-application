import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import 'input_sheet.dart';

/// One row of a "More" sheet.
class MoreAction {
  const MoreAction({
    required this.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  /// For tests and the tour.
  final String key;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Drawn in the warning colour: a step that closes or undoes something.
  final bool destructive;
}

/// THE "MORE" SHEET
///
/// A page shows one main button; the actions people use now and then are
/// plain rows in a bottom sheet instead of a row of buttons on the page. The
/// chosen row runs AFTER the sheet has closed, so an action that opens a
/// sheet of its own opens it cleanly.
Future<void> showMoreSheet(
  BuildContext context, {
  required String title,
  required List<MoreAction> actions,
  List<Widget> extra = const [],
}) async {
  final chosen = await showInputSheet<MoreAction>(
    context: context,
    builder: (sheet) {
      final scheme = Theme.of(sheet).colorScheme;
      return InputSheet(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final a in actions)
              ListTile(
                key: Key(a.key),
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  a.icon,
                  color: a.destructive ? scheme.error : null,
                ),
                title: Text(
                  a.label,
                  style: TextStyle(color: a.destructive ? scheme.error : null),
                ),
                onTap: () => Navigator.of(sheet).pop(a),
              ),
            ...extra,
          ],
        ),
        actions: const [],
      );
    },
  );
  if (chosen != null && context.mounted) chosen.onTap();
}

/// The standard "More" button beside a page's main button.
class MoreButton extends StatelessWidget {
  const MoreButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
    icon: const Icon(Icons.more_horiz),
    label: Text(context.l10n.moreButton),
  );
}
