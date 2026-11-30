import 'dart:convert';

import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) rememberStart();
    });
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
