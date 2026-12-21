import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/common/form_draft.dart';
import '../../l10n/l10n.dart';
import 'input_sheet.dart';

/// THE X ON A FORM (report 2 #8)
///
/// A form remembers how it looked when it opened. The X asks "Discard your
/// changes?" only when something is different now, and just closes when
/// nothing is. One rule for every form, so no form is forgotten again.
mixin DiscardGuard<T extends StatefulWidget> on State<T> {
  String? _openedAs;

  /// Everything the person can change, as one string.
  String formState();

  /// Called once the form has its starting values (the first frame).
  void rememberStart() => _openedAs = formState();

  bool get changedSinceOpen {
    final start = _openedAs;
    if (start == null) return false;
    try {
      return formState() != start;
    } catch (_) {
      return true;
    }
  }

  // ── A kept draft, for the forms that opt in ──────────────────────────────
  //
  // A form that returns a [draftSlot] keeps what was typed when the sheet is
  // pulled down (or the phone call takes over) and fills it back in the next
  // time a NEW one is opened. Saving and the X's "discard" clear it: those
  // are the only two things that throw work away (see form_draft.dart).

  /// Where this form's draft lives; null (the default) keeps none. Use
  /// [draftKey], and only for a new record.
  String? get draftSlot => null;

  /// What to keep. Plain values only.
  Map<String, Object?> draftValues() => const {};

  /// Fill the form from a kept draft (inside setState).
  void applyDraft(Map<String, Object?> values) {}

  DraftStore? _draftStore;
  bool _draftSettled = false;

  /// The form was saved: nothing to keep.
  void draftSaved() {
    _draftSettled = true;
    final slot = draftSlot;
    if (slot != null) _draftStore?.clear(slot);
  }

  @override
  void initState() {
    super.initState();
    final slot = draftSlot;
    if (slot != null) {
      try {
        _draftStore = context.read<DraftStore>();
      } on ProviderNotFoundException {
        _draftStore = null;
      }
      _draftStore?.read(slot).then((draft) {
        if (draft == null || draft.isEmpty || !mounted) return;
        setState(() => applyDraft(draft.values));
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) rememberStart();
    });
  }

  @override
  void dispose() {
    final slot = draftSlot;
    final store = _draftStore;
    if (slot != null && store != null && !_draftSettled && changedSinceOpen) {
      store.write(slot, draftValues());
    }
    super.dispose();
  }

  /// True when closing the form some other way than the X (Back, a tap
  /// outside, a swipe down) keeps what was typed as a draft. The forms with
  /// a [draftSlot] do; a form that keeps its own draft says so here.
  bool get keepsDraftOnClose => draftSlot != null;

  /// The whole form, kept from closing by accident (owner, 2026-12-17: "it
  /// can be accidentally closed", and again for the ID card details). Back,
  /// or a tap outside the sheet, closes at once only when nothing was
  /// changed. Once something was typed or scanned it always asks first:
  /// a form that keeps a draft asks "Leave this form?" (leaving keeps the
  /// draft), any other form does what the X does ([onClose] asks to
  /// discard). The sheets that hold these forms do not close on a swipe.
  Widget guardClose(Widget child, {required Future<void> Function() onClose}) =>
      PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop || !mounted) return;
          if (!changedSinceOpen) {
            Navigator.of(context).pop();
            return;
          }
          if (keepsDraftOnClose) {
            askToLeave();
            return;
          }
          onClose();
        },
        child: child,
      );

  bool _asking = false;

  /// "Leave this form?": leaving keeps what was typed as a draft. [onLeave]
  /// closes the form when it has more to do than close.
  Future<void> askToLeave({Future<void> Function()? onLeave}) async {
    if (_asking) return;
    _asking = true;
    final l10n = context.l10n;
    final leave = await confirmSheet(
      context,
      title: l10n.leaveFormTitle,
      body: l10n.leaveFormBody,
      yes: l10n.leaveFormYes,
      no: l10n.keepEditing,
      yesKey: const Key('leave-confirm'),
      destructive: false,
    );
    _asking = false;
    if (!leave || !mounted) return;
    if (onLeave != null) return onLeave();
    Navigator.of(context).pop();
  }

  /// The X: asks first when something changed, then [onDiscard] (clear the
  /// draft) and close.
  Future<void> closeForm({Future<void> Function()? onDiscard}) async {
    if (changedSinceOpen) {
      final l10n = context.l10n;
      final sure = await confirmSheet(
        context,
        title: l10n.discardChangesTitle,
        body: l10n.discardChangesBody,
        yes: l10n.discardChangesYes,
        no: l10n.keepEditing,
        yesKey: const Key('discard-confirm'),
      );
      if (!sure || !mounted) return;
    }
    await onDiscard?.call();
    _draftSettled = true;
    final slot = draftSlot;
    if (slot != null) await _draftStore?.clear(slot);
    if (mounted) Navigator.of(context).pop();
  }
}

/// A record's map as one comparable string: the moments it was made or
/// changed and "now" down to the second are left out, so only what the
/// person typed or picked counts.
String formFingerprint(Map<String, Object?> map) {
  final m = Map.of(map)
    ..remove('createdAt')
    ..remove('updatedAt')
    ..remove('id');
  final text = jsonEncode(
    m,
    toEncodable: (o) => o is DateTime ? o.toIso8601String() : o.toString(),
  );
  return text
      .replaceAllMapped(
        RegExp(r'(\d{4}-\d\d-\d\dT\d\d:\d\d):\d\d(\.\d+)?'),
        (x) => x.group(1)!,
      )
      .replaceAll(RegExp(r'\b\w-\d{12,}\b'), '');
}
