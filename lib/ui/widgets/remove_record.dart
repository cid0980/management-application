import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import 'busy.dart';
import 'input_sheet.dart';

/// DELETE, OR HIDE WHEN IT IS IN USE (owner's choice, 1 Dec 2026)
///
/// A customer or product nothing points at is deleted. One that is on a bill
/// or a repair is hidden instead: off every list and picker, still opened by
/// the bills it is on, and shown again from its own page. Owner only.
class RemoveRecordButton extends StatelessWidget {
  const RemoveRecordButton({
    super.key,
    required this.name,
    required this.hidden,
    required this.inUse,
    required this.onDelete,
    required this.onHide,
    required this.onUnhide,
  });

  final String name;
  final bool hidden;

  /// Asked when the button is tapped (older bills may have to be fetched).
  final Future<bool> Function() inUse;
  final Future<void> Function() onDelete;
  final Future<void> Function() onHide;
  final Future<void> Function() onUnhide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (hidden) {
      return OutlinedButton.icon(
        key: const Key('record-unhide'),
        onPressed: onUnhide,
        icon: const Icon(Icons.visibility_outlined),
        label: Text(l10n.recUnhide),
      );
    }
    final red = Theme.of(context).colorScheme.error;
    return OutlinedButton.icon(
      key: const Key('record-remove'),
      style: OutlinedButton.styleFrom(foregroundColor: red),
      onPressed: () => _remove(context),
      icon: const Icon(Icons.delete_outline),
      label: Text('${l10n.recDelete} / ${l10n.recHide}'),
    );
  }

  Future<void> _remove(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final used = await whileBusy(context, inUse(), label: l10n.recChecking);
    if (!context.mounted) return;
    final sure = await confirmSheet(
      context,
      title: used ? l10n.recHideTitle(name) : l10n.recDeleteTitle(name),
      body: used ? l10n.recHideBody : l10n.recDeleteBody,
      yes: used ? l10n.recHide : l10n.recDelete,
      no: l10n.cancel,
      yesKey: const Key('record-remove-confirm'),
    );
    if (!sure || !context.mounted) return;
    if (used) {
      await onHide();
      messenger.showSnackBar(SnackBar(content: Text(l10n.recHidden(name))));
    } else {
      await onDelete();
      messenger.showSnackBar(SnackBar(content: Text(l10n.recDeleted(name))));
    }
  }
}
