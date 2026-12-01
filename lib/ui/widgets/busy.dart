import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// SOMETHING IS HAPPENING: SAY SO
///
/// While [work] runs, the screen stops taking taps at once — so a second tap
/// on Save cannot send the same bill twice — and, if it is not done within a
/// moment, a "Saving…" card shows what is going on. A save that lands at once
/// does not flash a spinner.
///
/// [onCancel]: work that may never end on its own (a printer that does not
/// answer, a print dialog that does not report back). After a few seconds
/// the card offers Cancel, and the phone's Back does the same: the screen is
/// given back at once with [onCancel]'s value, and the work carries on out of
/// sight (fix prompt 108, B1: the app never has to be restarted).
Future<T> whileBusy<T>(
  BuildContext context,
  Future<T> work, {
  String? label,
  Duration delay = const Duration(milliseconds: 250),
  T Function()? onCancel,
}) async {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return work;
  final text = label ?? context.l10n.savingNow;
  final cancelText = context.l10n.busyCancel;
  final shown = ValueNotifier(false);
  final canCancel = ValueNotifier(false);
  final cancelled = Completer<T>();
  void cancel() {
    if (onCancel != null && !cancelled.isCompleted) {
      cancelled.complete(onCancel());
    }
  }

  final back = onCancel == null ? null : _BackCancels(cancel);
  if (back != null) WidgetsBinding.instance.addObserver(back);
  final entry = OverlayEntry(
    builder: (_) => _BusyCover(
      text: text,
      shown: shown,
      canCancel: canCancel,
      cancelText: cancelText,
      onCancel: onCancel == null ? null : cancel,
    ),
  );
  overlay.insert(entry);
  final timer = Timer(delay, () => shown.value = true);
  final cancelTimer = Timer(
    const Duration(seconds: 3),
    () => canCancel.value = true,
  );
  try {
    return await (onCancel == null
        ? work
        : Future.any([work, cancelled.future]));
  } finally {
    timer.cancel();
    cancelTimer.cancel();
    if (back != null) WidgetsBinding.instance.removeObserver(back);
    entry.remove();
    entry.dispose();
    shown.dispose();
    canCancel.dispose();
  }
}

/// The phone's Back, while a cancellable busy card is up: cancels it rather
/// than leaving the page behind it.
class _BackCancels with WidgetsBindingObserver {
  _BackCancels(this.onBack);
  final VoidCallback onBack;

  @override
  Future<bool> didPopRoute() async {
    onBack();
    return true;
  }
}

class _BusyCover extends StatelessWidget {
  const _BusyCover({
    required this.text,
    required this.shown,
    required this.canCancel,
    required this.cancelText,
    this.onCancel,
  });

  final String text;
  final ValueNotifier<bool> shown;
  final ValueNotifier<bool> canCancel;
  final String cancelText;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: shown,
    builder: (context, visible, _) => Stack(
      children: [
        ModalBarrier(
          dismissible: false,
          color: visible ? Colors.black26 : Colors.transparent,
        ),
        if (visible)
          Center(
            child: Material(
              key: const Key('busy'),
              elevation: 6,
              borderRadius: BorderRadius.circular(16),
              color: Theme.of(context).colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 18,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          text,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    if (onCancel != null)
                      ValueListenableBuilder<bool>(
                        valueListenable: canCancel,
                        builder: (_, can, _) => can
                            ? Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: OutlinedButton(
                                  key: const Key('busy-cancel'),
                                  onPressed: onCancel,
                                  child: Text(cancelText),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
