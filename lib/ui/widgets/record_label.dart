/// PRINTING A RECORD'S STICKER FROM ITS PAGE
///
/// The repair page, the Buy phone form's Save & print, the phone page and the
/// product page all print a record's sticker the same way: a number from the
/// label registry, then the sticker to the printer. One function, so they
/// cannot drift apart.
///
/// **Never silent.** A test print needs no number, so it never touched the
/// registry. A page print does, and when getting the number failed (no
/// internet and no numbers kept on the phone, a phone saved a moment ago
/// that the server did not have yet, the reprint count refused) the error
/// went nowhere: "Printing…" closed and nothing came out, with nothing said
/// (owner, 2026-12-24: the shop said page prints do not work, test prints
/// do). Every outcome now comes back as something the page says.
///
/// **Which design, how many copies** (owner, 2026-12-24): [choice], asked
/// first on the page (`label_print_sheet.dart`). Every copy has the same
/// number.
///
/// **The reprint count never holds up the sticker.** It is bookkeeping; it
/// is sent after the sticker, and a refusal is only logged.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/firestore_errors.dart';
import '../../data/printing/bluetooth_label_printer.dart' show BluetoothPrintError;
import '../../data/label_repository.dart';
import '../../data/print_server.dart';
import '../../domain/labels/label_entry.dart';
import '../../domain/labels/label_target.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/rule_messages.dart';
import 'print_errors.dart';

/// The longest a page waits for a sticker number before it says why it has
/// none (the number step has its own shorter waits inside).
const Duration kNumberWait = Duration(seconds: 30);

/// The longest a page waits for the printer: the printer's own limit
/// (`kBluetoothPrintTimeout`) and the shop's phone and logo, with room.
const Duration kPrintWait = Duration(seconds: 60);

/// What came of printing a record's sticker.
class RecordLabelResult {
  const RecordLabelResult._({
    this.number,
    this.again = false,
    this.print,
    this.refused,
  });

  /// The sticker's number; null when none could be given ([refused]).
  final int? number;

  /// The record had a label already: the same number printed again.
  final bool again;

  /// What the printer said; null when there was no printer or no number.
  final PrintResult? print;

  /// Why no number could be given, in the shop's language.
  final String? refused;

  bool get sent => print?.sent ?? false;
}

/// Gives [recordId] its label number (or finds the one it has) and prints
/// [job] with it. Never throws.
Future<RecordLabelResult> sendRecordLabel({
  required LabelRepository labels,
  required PrintServer? printer,
  required LabelTargetKind kind,
  required String recordId,
  required String lang,
  required LabelPrintJob Function(LabelEntry entry, LabelView? view) job,
  LabelPrintChoice choice = const LabelPrintChoice(),
  int? known,
}) async {
  // A record that already has its sticker number prints it again at once,
  // with nothing asked of the server, as a test print does (owner,
  // 2026-12-28: test print worked, a phone's page did not). Only a record
  // with no number yet waits for one.
  final had = known ?? labels.forRecord(kind, recordId)?.number;
  final LabelEntry entry;
  final bool again;
  if (had != null && had > 0) {
    entry =
        labels.byNumber(had) ??
        LabelEntry(number: had, kind: kind, recordId: recordId);
    again = true;
  } else {
    final LabelAssignment assignment;
    try {
      // Never longer than this: "Printing…" always ends with a reason.
      assignment = await labels.assign(kind, recordId).timeout(kNumberWait);
    } catch (e) {
      debugPrint('label for $kind $recordId: $e');
      return RecordLabelResult._(refused: ruleTextIn(lang, plainError(e)));
    }
    if (!assignment.ok) {
      return RecordLabelResult._(
        refused: ruleTextIn(lang, assignment.error ?? kErrGeneric),
      );
    }
    entry = assignment.entry!;
    again = assignment.alreadyLabelled;
  }
  LabelView? view;
  try {
    view = labels.resolve(entry.number);
  } catch (_) {
    view = null;
  }
  PrintResult? result;
  if (printer != null) {
    try {
      result = await printer
          .printLabel(job(entry, view).withChoice(choice))
          .timeout(
            kPrintWait,
            onTimeout: () =>
                const PrintResult.failed(BluetoothPrintError.timeout),
          );
    } catch (e) {
      debugPrint('label ${entry.number} print: $e');
      result = PrintResult.failed(ruleTextIn(lang, plainError(e)));
    }
  }
  if (again) {
    unawaited(
      labels
          .markReprinted(entry.number)
          .then<void>(
            (_) {},
            onError: (Object e) =>
                debugPrint('label ${entry.number} reprint count: $e'),
          ),
    );
  }
  return RecordLabelResult._(number: entry.number, again: again, print: result);
}

/// Says [r] at the bottom of the page. A sticker that did not print stays
/// until it is closed, so it cannot be missed (owner, 2026-12-28: nobody
/// could say what the phone had said); one that printed goes by itself.
void showRecordLabelMessage(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  RecordLabelResult r,
) {
  final failed = r.number == null || !(r.print?.sent ?? true);
  messenger.showSnackBar(
    SnackBar(
      content: Text(recordLabelMessage(l10n, r)),
      persist: failed,
      showCloseIcon: failed,
      duration: failed
          ? const Duration(minutes: 10)
          : const Duration(seconds: 4),
    ),
  );
}

/// What a record's page says after [sendRecordLabel].
String recordLabelMessage(AppLocalizations l10n, RecordLabelResult r) {
  final number = r.number;
  if (number == null) return r.refused ?? kErrGeneric;
  final print = r.print;
  if (print == null || print.sent) {
    return r.again
        ? l10n.labelSentAgain('$number')
        : l10n.labelAssignedSent('$number');
  }
  // The number is kept either way: a failed print is not a failed
  // assignment, and the sticker can be printed again from the page.
  return l10n.labelStillIs(printErrorText(l10n, print.error!), '$number');
}
