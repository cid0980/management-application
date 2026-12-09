import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import 'busy.dart';
import 'input_sheet.dart';
import 'more_sheet.dart';

/// DELETE, OR HIDE WHEN IT IS IN USE (owner's choice, 1 Dec 2026)
///
/// A customer or product nothing points at is deleted. One that is on a bill
/// or a repair is hidden instead: off every list and picker, still opened by
/// the bills it is on, and shown again from its own page. Owner only.
/// The row for a record's More sheet: "Delete / Hide", or "Show again" for
/// one that is hidden.
MoreAction removeRecordAction(
  BuildContext context, {
  required String name,
  required bool hidden,

  /// Asked when the row is tapped (older bills may have to be fetched).
  required Future<bool> Function() inUse,
  required Future<void> Function() onDelete,
  required Future<void> Function() onHide,
  required Future<void> Function() onUnhide,
}) {
  final l10n = context.l10n;
  if (hidden) {
    return MoreAction(
      key: 'record-unhide',
      icon: SolarIconsOutline.eye,
      label: l10n.recUnhide,
      onTap: onUnhide,
    );
  }
  return MoreAction(
    key: 'record-remove',
    icon: SolarIconsOutline.trashBinMinimalistic,
    label: '${l10n.recDelete} / ${l10n.recHide}',
    destructive: true,
    onTap: () => _removeRecord(
      context,
      name: name,
      inUse: inUse,
      onDelete: onDelete,
      onHide: onHide,
    ),
  );
}

Future<void> _removeRecord(
  BuildContext context, {
  required String name,
  required Future<bool> Function() inUse,
  required Future<void> Function() onDelete,
  required Future<void> Function() onHide,
}) async {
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
