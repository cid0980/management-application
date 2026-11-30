import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// The app's one ScaffoldMessenger (set on MaterialApp), so a typing rule
/// with no screen of its own can still say why a key was refused.
final GlobalKey<ScaffoldMessengerState> rootMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// "Whole numbers only", said once, when a dot or a letter is refused in a
/// box that counts things — so 1.5 never quietly becomes 15 (report 2 #10).
void sayWholeNumbersOnly() {
  final messenger = rootMessengerKey.currentState;
  final context = rootMessengerKey.currentContext;
  if (messenger == null || context == null) return;
  String text;
  try {
    text = context.l10n.wholeNumbersOnly;
  } catch (_) {
    text = 'Whole numbers only';
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
