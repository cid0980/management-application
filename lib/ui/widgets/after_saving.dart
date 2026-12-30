import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../../data/settings_repository.dart';
import '../../domain/settings/after_saving.dart';

/// What the shop chose for [step] (Settings > After saving); as always where
/// there are no settings (a screen shown on its own, as in a test).
AfterDo afterDo(BuildContext context, AfterStep step) {
  try {
    return context.read<SettingsRepository>().settings.afterDo(step);
  } on ProviderNotFoundException {
    return step.usual;
  }
}

/// Runs [open], which leaves the app (WhatsApp, the share sheet), and waits
/// until the person is back: two steps done by themselves would otherwise
/// open over each other. Goes on at once when nothing opened.
Future<void> awayAndBack(Future<void> Function() open) async {
  final left = Completer<void>();
  final back = Completer<void>();
  final watch = AppLifecycleListener(
    onStateChange: (s) {
      if (s != AppLifecycleState.resumed) {
        if (!left.isCompleted) left.complete();
      } else if (left.isCompleted && !back.isCompleted) {
        back.complete();
      }
    },
  );
  try {
    await open();
    await left.future.timeout(const Duration(seconds: 1), onTimeout: () {});
    if (left.isCompleted) await back.future;
  } finally {
    watch.dispose();
  }
}
