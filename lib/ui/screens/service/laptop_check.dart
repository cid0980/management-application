import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/checkup_watch.dart';
import '../../../data/checkup_client.dart';
import '../../../l10n/l10n.dart';
import '../../theme/form_look.dart';
import '../../theme/green_white.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/page_buttons.dart';

/// CHECKING THE PHONE WITH THE LAPTOP (boards picked by the owner, 2026-12-17)
///
/// The code comes up over the form; a strip on the form says how far the
/// laptop has got; a box it filled says "Measured".

const Color _pale = GreenWhite.soft;

/// The laptop checks, or null where there are none (no Firebase, a tour).
CheckupWatch? checkupWatchOf(BuildContext context) {
  try {
    final watch = context.read<CheckupWatch>();
    return watch.available ? watch : null;
  } on ProviderNotFoundException {
    return null;
  }
}

/// "14:32" left until [ends]; never below zero.
String timeLeft(DateTime ends, DateTime now) {
  final left = ends.difference(now);
  final s = left.isNegative ? 0 : left.inSeconds;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// Why a check stopped, in words for staff. The server's own are used where
/// they say what to do; the rest are for whoever wrote the app.
String laptopProblem(BuildContext context, CheckupException? e) =>
    switch (e?.status) {
      'UNREACHABLE' || 'UNAVAILABLE' => context.l10n.lapNoInternet,
      'UNAUTHENTICATED' ||
      'PERMISSION_DENIED' ||
      'RESOURCE_EXHAUSTED' when e!.message.isNotEmpty => e.message,
      _ => context.l10n.lapNoCode,
    };

/// Built again every second, for a clock running down.
class _EverySecond extends StatefulWidget {
  const _EverySecond({required this.builder});

  final WidgetBuilder builder;

  @override
  State<_EverySecond> createState() => _EverySecondState();
}

class _EverySecondState extends State<_EverySecond> {
  late final Timer _timer = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

enum LaptopSheetAnswer { carryOn, skip, read }

/// The code to type, over whatever is open. Closes by itself with
/// [LaptopSheetAnswer.read] once the phone is read; null when it was pulled
/// down, and the check goes on.
///
/// [form] is false on a job's page, where there is nothing to skip.
Future<LaptopSheetAnswer?> showLaptopSheet(
  BuildContext context, {
  required CheckupWatch watch,
  required String checkKey,
  required VoidCallback onAgain,
  bool form = true,
}) => showInputSheet<LaptopSheetAnswer>(
  context: context,
  builder: (_) => _LaptopSheet(
    watch: watch,
    checkKey: checkKey,
    onAgain: onAgain,
    form: form,
  ),
);

class _LaptopSheet extends StatefulWidget {
  const _LaptopSheet({
    required this.watch,
    required this.checkKey,
    required this.onAgain,
    required this.form,
  });

  final CheckupWatch watch;
  final String checkKey;
  final VoidCallback onAgain;
  final bool form;

  @override
  State<_LaptopSheet> createState() => _LaptopSheetState();
}

class _LaptopSheetState extends State<_LaptopSheet> {
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    widget.watch.addListener(_changed);
  }

  @override
  void dispose() {
    widget.watch.removeListener(_changed);
    super.dispose();
  }

  void _close(LaptopSheetAnswer answer) {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).pop(answer);
  }

  void _changed() {
    if (!mounted || _closed) return;
    final check = widget.watch.of(widget.checkKey);
    // Read, or the form has already taken what was read.
    if (check == null || check.stage == LaptopStage.read) {
      return _close(LaptopSheetAnswer.read);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final look = context.look;
    final check = widget.watch.of(widget.checkKey);
    final stage = check?.stage ?? LaptopStage.reading;
    final muted = TextStyle(fontSize: 14, height: 1.4, color: look.inkMuted);
    final stopped = stage == LaptopStage.expired || stage == LaptopStage.failed;
    const size = Size.fromHeight(56);
    return InputSheet(
      title: Text(l10n.lapTitle),
      content: Column(
        key: Key('laptop-sheet-${stage.name}'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          switch (stage) {
            LaptopStage.asking => Text(l10n.lapAsking, style: muted),
            LaptopStage.code => _EverySecond(
              builder: (context) => Text(
                l10n.lapCodeEnds(
                  timeLeft(check!.codeEnds!, widget.watch.now()),
                ),
                style: muted,
              ),
            ),
            LaptopStage.reading ||
            LaptopStage.read => Text(l10n.lapChecking, style: muted),
            LaptopStage.expired => Text(
              '${l10n.lapExpired}. ${l10n.lapExpiredNote}.',
              style: muted,
            ),
            LaptopStage.failed => Text(
              laptopProblem(context, check?.error),
              style: muted,
            ),
          },
          if (stage == LaptopStage.code) ...[
            const SizedBox(height: 16),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                check!.code,
                key: const Key('laptop-code'),
                style: TextStyle(
                  fontSize: 56,
                  height: 1.1,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                  color: look.ink,
                ),
              ),
            ),
          ],
          if (!stopped) ...[
            const SizedBox(height: 16),
            for (final (i, step) in [
              if (stage != LaptopStage.reading) l10n.lapStep1,
              l10n.lapStep2,
              l10n.lapStep3,
            ].indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              Text(
                // With the code typed, two things are left to do.
                stage == LaptopStage.reading
                    ? step.replaceFirst(RegExp(r'^\d+\.\s*'), '• ')
                    : step,
                style: TextStyle(fontSize: 15, color: look.ink),
              ),
            ],
          ],
          const SizedBox(height: 20),
          if (stopped) ...[
            FilledButton(
              key: const Key('laptop-again'),
              style: FilledButton.styleFrom(minimumSize: size),
              onPressed: widget.onAgain,
              child: Text(
                stage == LaptopStage.expired ? l10n.lapNewCode : l10n.tryAgain,
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (!widget.form)
            OutlinedButton(
              key: const Key('laptop-close'),
              style: OutlinedButton.styleFrom(minimumSize: size),
              onPressed: () => _close(LaptopSheetAnswer.carryOn),
              child: Text(l10n.lapClose),
            )
          else if (stopped)
            OutlinedButton(
              key: const Key('laptop-skip'),
              style: OutlinedButton.styleFrom(minimumSize: size),
              onPressed: () => _close(LaptopSheetAnswer.skip),
              child: Text(l10n.lapSkip),
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('laptop-skip'),
                    style: OutlinedButton.styleFrom(minimumSize: size),
                    onPressed: () => _close(LaptopSheetAnswer.skip),
                    child: Text(l10n.lapSkip, textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    key: const Key('laptop-carry-on'),
                    style: FilledButton.styleFrom(minimumSize: size),
                    onPressed: () => _close(LaptopSheetAnswer.carryOn),
                    child: Text(l10n.lapCarryOn, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// How far the laptop has got, over the step on screen.
class LaptopStrip extends StatelessWidget {
  const LaptopStrip({
    super.key,
    required this.stand,
    required this.check,
    required this.now,
    required this.filled,
    required this.step,
    this.phoneStep = 0,
    this.lastStep = 2,
    this.elsewhere,
    this.readTitle,
    this.readBody,
    this.good = true,
    required this.onOpen,
    required this.onSkip,
    required this.onKeep,
    required this.onSee,
    required this.onAgain,
  });

  final LaptopStand stand;
  final LaptopCheck? check;
  final DateTime Function() now;

  /// How many boxes hold what the laptop read.
  final int filled;
  final int step;

  /// The step its boxes are on, and the one that ends in Save.
  final int phoneStep;
  final int lastStep;

  /// Where to type them instead, said on the other steps.
  final String? elsewhere;

  /// More than "Phone read": what it said about the phone's locks.
  final String? readTitle;
  final String? readBody;

  /// Green once read; grey when a person still has to look.
  final bool good;
  final VoidCallback onOpen, onSkip, onKeep, onSee, onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final first = step == phoneStep;
    switch (stand) {
      case LaptopStand.none:
        return const SizedBox.shrink();
      case LaptopStand.read:
        return _Strip(
          key: const Key('laptop-strip-read'),
          icon: SolarIconsOutline.checkCircle,
          good: good,
          title: readTitle ?? l10n.lapRead,
          body: readBody ?? l10n.lapFilled(filled),
          button: first ? null : (l10n.repSee, onSee, 'laptop-see'),
        );
      case LaptopStand.skipped || LaptopStand.failed:
        return _Strip(
          key: const Key('laptop-strip-not-read'),
          icon: SolarIconsOutline.laptop,
          title: l10n.lapNotRead,
          body: first ? l10n.lapFillBelow : elsewhere ?? l10n.lapFillFirst,
          button: (l10n.tryAgain, onAgain, 'laptop-again'),
        );
      case LaptopStand.expired:
        return _Strip(
          key: const Key('laptop-strip-expired'),
          icon: SolarIconsOutline.laptop,
          title: l10n.lapExpired,
          body: l10n.lapExpiredNote,
          button: (l10n.lapNewCode, onAgain, 'laptop-again'),
        );
      case LaptopStand.waiting:
        final c = check;
        if (c != null && c.stage == LaptopStage.code) {
          return _EverySecond(
            builder: (context) => _Strip(
              key: const Key('laptop-strip-code'),
              icon: SolarIconsOutline.laptop,
              title: l10n.lapCode(c.code),
              body: l10n.lapTypeIt(timeLeft(c.codeEnds!, now())),
              button: (l10n.lapOpen, onOpen, 'laptop-open'),
            ),
          );
        }
        if (c == null || c.stage == LaptopStage.asking) {
          return _Strip(
            key: const Key('laptop-strip-asking'),
            icon: SolarIconsOutline.laptop,
            title: l10n.lapTitle,
            body: l10n.lapAsking,
            button: (l10n.lapOpen, onOpen, 'laptop-open'),
          );
        }
        // The last step ends in Save, which offers the draft itself.
        final last = step == lastStep;
        return _Strip(
          key: const Key('laptop-strip-checking'),
          icon: SolarIconsOutline.laptop,
          title: l10n.lapChecking,
          body: last ? l10n.lapCarryOnNote : l10n.lapCheckingNote,
          button: last ? (l10n.lapSkip, onSkip, 'laptop-strip-skip') : null,
          under: last
              ? null
              : Row(
                  children: [
                    Expanded(
                      child: _Pill(l10n.lapSkip, onSkip, 'laptop-strip-skip'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: _Pill(l10n.keepAsDraft, onKeep, 'laptop-keep'),
                    ),
                  ],
                ),
        );
    }
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.label, this.onPressed, this.name);

  final String label;
  final VoidCallback onPressed;
  final String name;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    key: Key(name),
    style: OutlinedButton.styleFrom(
      // Lower and wider than a full button (owner, 2026-12-29).
      minimumSize: const Size(76, 36),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      backgroundColor: Colors.white,
      foregroundColor: context.look.ink,
      side: BorderSide(color: context.look.ink),
    ),
    onPressed: onPressed,
    // On the words, not the button: a button's own style drops the font.
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
    ),
  );
}

class _Strip extends StatelessWidget {
  const _Strip({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.button,
    this.under,
    this.good = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final (String, VoidCallback, String)? button;
  final Widget? under;
  final bool good;

  @override
  Widget build(BuildContext context) {
    // The calm look: grey with black words; only the mark is green.
    final calm = context.look.calm;
    final ink = good && !calm ? GreenWhite.greenInk : context.look.ink;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
      decoration: BoxDecoration(
        color: good && !calm ? _pale : FormLook.green.track,
        borderRadius: BorderRadius.circular(16),
        border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 22, color: good ? GreenWhite.greenInk : ink),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    Text(
                      body,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.35,
                        color: ink,
                      ),
                    ),
                  ],
                ),
              ),
              if (button case (final label, final onTap, final name)) ...[
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: _Pill(label, onTap, name),
                ),
              ],
            ],
          ),
          if (under case final row?) ...[const SizedBox(height: 12), row],
        ],
      ),
    );
  }
}

/// Who and "Phone works" in one line, once both are answered; Change brings
/// the two questions back.
class WhoLine extends StatelessWidget {
  const WhoLine({super.key, required this.who, required this.onChange});

  final String who;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('intake-who'),
    padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: context.look.line),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                who,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.lapPhoneWorks,
                style: TextStyle(fontSize: 12.5, color: context.look.inkMuted),
              ),
            ],
          ),
        ),
        TextButton(
          key: const Key('intake-who-change'),
          style: BoxAction.look(context),
          onPressed: onChange,
          child: Text(context.l10n.change),
        ),
      ],
    ),
  );
}

/// Beside a box's name: what is in it was read off the phone.
class MeasuredMark extends StatelessWidget {
  const MeasuredMark({super.key, this.narrow = false});

  /// In a half-width box: the word alone, smaller before it is ever cut.
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    // A name inside a box is drawn at three quarters (FieldLabel).
    return Container(
      margin: EdgeInsets.only(left: narrow ? 6 : 8),
      padding: EdgeInsets.symmetric(horizontal: narrow ? 7 : 9, vertical: 2),
      decoration: BoxDecoration(
        color: look.calm ? look.track : _pale,
        borderRadius: BorderRadius.circular(99),
        border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!narrow) ...[
            const Icon(
              SolarIconsOutline.checkCircle,
              size: 16,
              color: GreenWhite.greenInk,
            ),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                context.l10n.lapMeasured,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: look.calm ? look.ink : GreenWhite.greenInk,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Under a box that holds something else: what was typed is never replaced
/// by itself.
class LaptopSays extends StatelessWidget {
  const LaptopSays({super.key, required this.value, required this.onUse});

  final String value;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.lapSays(value),
            style: TextStyle(fontSize: 13.5, color: context.look.ink),
          ),
        ),
        TextButton(onPressed: onUse, child: Text(context.l10n.lapUse)),
      ],
    ),
  );
}

enum StillChecking { keep, type, wait }

/// Save was tapped before the phone was read.
Future<StillChecking?> askStillChecking(BuildContext context, {String? body}) =>
    showInputSheet<StillChecking>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        const size = Size.fromHeight(56);
        void done(StillChecking a) => Navigator.of(context).pop(a);
        return InputSheet(
          title: Text(l10n.lapStillT),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                body ?? l10n.lapStillB,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: context.look.inkMuted,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                key: const Key('still-keep'),
                style: FilledButton.styleFrom(minimumSize: size),
                onPressed: () => done(StillChecking.keep),
                child: Text(l10n.keepAsDraft),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('still-type'),
                style: OutlinedButton.styleFrom(minimumSize: size),
                onPressed: () => done(StillChecking.type),
                child: Text(l10n.lapTypeMyself, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('still-wait'),
                style: OutlinedButton.styleFrom(minimumSize: size),
                onPressed: () => done(StillChecking.wait),
                child: Text(l10n.lapWait),
              ),
            ],
          ),
        );
      },
    );
