import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';
import 'input_sheet.dart';

/// THE TOP OF A FORM IN STEPS (Sheet 1 style, owner's pick 2026-12-08)
///
/// The form's name on the left, "Step 2 of 6 · draft saved" under it, the
/// round × on the right, and the step bar below with every step named. The
/// buy, repair and sale forms all open with it, so moving between them
/// reads the same.
class FormSheetHeader extends StatelessWidget {
  const FormSheetHeader({
    super.key,
    required this.title,
    required this.onClose,
    this.step,
    this.steps,
    this.bar,
    this.draftSaved = true,
  });

  final String title;
  final VoidCallback onClose;

  /// 0-based step on screen and how many there are; both null for a form
  /// with no steps.
  final int? step;
  final int? steps;
  final Widget? bar;

  /// Says "draft saved": the half-typed form is kept when closed.
  final bool draftSaved;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = step;
    final n = steps;
    final sub = [
      if (s != null && n != null) l10n.wizStepOf('${s + 1}', '$n'),
      if (draftSaved) l10n.formDraftSaved,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The grab bar, 8 under the sheet's top edge (the boards).
          Center(
            child: Container(
              key: const Key('form-grab-bar'),
              margin: const EdgeInsets.only(top: 8, bottom: 10),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textSecondary.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          SheetTitle(
            title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: sub.isEmpty ? null : sub,
            closable: false,
          ).withClose(
            Tooltip(
              message: l10n.discardThisDraft,
              child: Material(
                color: AppTheme.surface,
                shape: const CircleBorder(),
                child: InkWell(
                  key: const Key('form-close'),
                  customBorder: const CircleBorder(),
                  onTap: onClose,
                  child: const SizedBox(
                    width: 38,
                    height: 38,
                    child: Icon(SolarIconsOutline.closeCircle, size: 20),
                  ),
                ),
              ),
            ),
          ),
          if (bar != null) ...[const SizedBox(height: 10), bar!],
        ],
      ),
    );
  }
}

extension on SheetTitle {
  /// The title with [close] at its end.
  Widget withClose(Widget close) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: this),
      const SizedBox(width: 12),
      close,
    ],
  );
}

/// One segment per step, its name under it; done and current segments dark,
/// the rest light. Each segment is a button back to its step.
class FormStepBar extends StatelessWidget {
  const FormStepBar({
    super.key,
    required this.step,
    required this.labels,
    required this.onTap,
    this.done = const {},
    this.problems = const {},
  });

  final int step;
  final List<String> labels;
  final ValueChanged<int> onTap;

  /// Steps finished (a tick before the name when not on screen).
  final Set<int> done;

  /// Steps with something to fix (a red segment).
  final Set<int> problems;

  @override
  Widget build(BuildContext context) {
    final c = context.shopColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              label: labels[i],
              selected: i == step,
              button: true,
              child: InkWell(
                key: Key('step-$i'),
                borderRadius: BorderRadius.circular(6),
                onTap: () => onTap(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    children: [
                      Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: problems.contains(i)
                              ? c.stop
                              : i <= step || done.contains(i)
                              ? AppTheme.primary
                              : AppTheme.borderSubtle,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 5),
                      // Every name shown, shrunk rather than cut (FM #42).
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (i != step && done.contains(i)) ...[
                              Icon(
                                SolarIconsBold.checkCircle,
                                size: 12,
                                color: c.good,
                              ),
                              const SizedBox(width: 2),
                            ],
                            Text(
                              labels[i],
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: i == step
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: i == step
                                    ? AppTheme.text
                                    : AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Back, as a round button beside the big Next.
class FormBackCircle extends StatelessWidget {
  const FormBackCircle({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 52,
    height: 52,
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        padding: EdgeInsets.zero,
        shape: const CircleBorder(),
        backgroundColor: AppTheme.surface,
        side: const BorderSide(color: AppTheme.borderSubtle),
      ),
      onPressed: onPressed,
      child: Icon(
        SolarIconsOutline.altArrowLeft,
        semanticLabel: context.l10n.wizBack,
      ),
    ),
  );
}
