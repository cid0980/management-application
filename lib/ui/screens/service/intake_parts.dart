import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/service/intake_condition.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/display_labels.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/value_labels.dart';
import '../../theme/form_look.dart';
import '../../widgets/input_sheet.dart';

/// THE PARTS OF "TAKE IN A REPAIR" (boards picked by the owner, 2026-12-17)

/// A question over a group of boxes ("Does the phone work?").
class IntakeQuestion extends StatelessWidget {
  const IntakeQuestion(this.text, {super.key, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 10),
    child: Text.rich(
      TextSpan(
        text: text,
        children: [
          if (required)
            TextSpan(
              text: ' *',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: context.look.ink,
      ),
    ),
  );
}

String conditionLabel(BuildContext context, String condition) =>
    switch (condition) {
      kIntakeWorks => context.l10n.repWorks,
      kIntakeNoDisplay => context.l10n.repNoDisplay,
      kIntakeDead => context.l10n.repDead,
      _ => '',
    };

/// DOES THE PHONE WORK: three big rows. Once one is picked only it stays,
/// with Change to bring the three back.
class ConditionPicker extends StatelessWidget {
  const ConditionPicker({
    super.key,
    required this.value,
    required this.onPicked,
    required this.onChange,
    this.note,
  });

  /// The line under the three; null says what opens after picking.
  final String? note;
  final String value;
  final ValueChanged<String> onPicked;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (kIntakeConditions.contains(value)) return _row(context, value, true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in kIntakeConditions) ...[
          _row(context, c, false),
          const SizedBox(height: 10),
        ],
        if (note != '')
          Text(
            note ?? l10n.repAfterPick,
            style: TextStyle(fontSize: 13, color: context.look.inkMuted),
          ),
      ],
    );
  }

  Widget _row(BuildContext context, String c, bool picked) {
    final l10n = context.l10n;
    final look = context.look;
    final (icon, hint) = switch (c) {
      kIntakeWorks => (SolarIconsOutline.smartphone, l10n.repWorksHint),
      kIntakeNoDisplay => (
        SolarIconsOutline.smartphone2,
        l10n.repNoDisplayHint,
      ),
      _ => (SolarIconsOutline.power, l10n.repDeadHint),
    };
    final row = Container(
      constraints: const BoxConstraints(minHeight: 66),
      padding: EdgeInsets.fromLTRB(18, 8, picked ? 6 : 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: picked ? look.brand : look.dash,
          width: picked ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: look.ink),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conditionLabel(context, c),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: look.ink,
                  ),
                ),
                Text(
                  hint,
                  style: TextStyle(fontSize: 13, color: look.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (picked)
            TextButton(
              key: const Key('intake-change'),
              style: TextButton.styleFrom(
                side: BorderSide.none,
                backgroundColor: Colors.transparent,
              ),
              onPressed: onChange,
              child: Text(l10n.change),
            )
          else
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: look.dash, width: 1.5),
              ),
            ),
        ],
      ),
    );
    if (picked) return KeyedSubtree(key: Key('intake-picked-$c'), child: row);
    return Semantics(
      button: true,
      child: InkWell(
        key: Key('intake-$c'),
        borderRadius: BorderRadius.circular(16),
        onTap: () => onPicked(c),
        child: row,
      ),
    );
  }
}

/// "Not sure", first among the choices for a phone nobody can look at.
class NotSureChip extends StatelessWidget {
  const NotSureChip({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      label: Text(context.l10n.repNotSure),
      showCheckmark: false,
      selected: selected,
      selectedColor: scheme.primary,
      labelStyle: selected
          ? TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w600)
          : null,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      onSelected: onChanged,
    );
  }
}

/// One grey line: what it is, a smaller line, and sometimes a button.
class IntakeNote extends StatelessWidget {
  const IntakeNote({
    super.key,
    required this.title,
    required this.body,
    this.action,
  });

  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(14, 10, action == null ? 14 : 6, 10),
    decoration: BoxDecoration(
      color: FormLook.green.track,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Icon(SolarIconsOutline.infoCircle, size: 22, color: context.look.ink),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(body, style: const TextStyle(fontSize: 12.5, height: 1.35)),
            ],
          ),
        ),
        ?action,
      ],
    ),
  );
}

/// "Last repair: Galaxy A16, Not charging · Oct", with See for them all.
/// Nothing for a customer who has not been before.
///
/// On a new job ([onRepairAgain] set) it stands out as a card, "Earlier
/// repairs on this name", and each earlier job in the sheet has "Repair this
/// phone again", which fills the form from it (owner, 2026-12-17).
class EarlierRepairsLine extends StatelessWidget {
  const EarlierRepairsLine({
    super.key,
    required this.repairs,
    this.onRepairAgain,
  });

  final List<ServiceOrder> repairs;

  /// The earlier job picked to repair again; null: only to look at.
  final ValueChanged<ServiceOrder>? onRepairAgain;

  @override
  Widget build(BuildContext context) {
    if (repairs.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final last = repairs.first;
    final at = last.receivedAt ?? last.createdAt;
    final what = [
      [
        if (last.device.isNotEmpty) last.device,
        if (last.complaints.isNotEmpty)
          shopValue(context, last.complaints.first),
      ].join(', '),
      if (at != null) MaterialLocalizations.of(context).formatMonthYear(at),
    ].where((p) => p.isNotEmpty).join(' · ');
    final see = TextButton(
      key: const Key('earlier-repairs-see'),
      onPressed: () => _open(context),
      child: Text(l10n.repSee),
    );
    if (onRepairAgain == null) {
      return Row(
        key: const Key('earlier-repairs'),
        children: [
          Icon(
            SolarIconsOutline.history,
            size: 18,
            color: context.look.inkMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.repLastRepair(what),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13.5, color: context.look.inkMuted),
            ),
          ),
          see,
        ],
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: const Key('earlier-repairs'),
      margin: const EdgeInsets.only(top: 8),
      color: scheme.secondaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              Icon(
                SolarIconsOutline.history,
                size: 22,
                color: scheme.onSecondaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.repEarlierOnName(repairs.length),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.repLastRepair(what),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              see,
            ],
          ),
        ),
      ),
    );
  }

  /// Each earlier job: the phone, its problems, what was done and charged.
  /// The form stays where it was unless "Repair this phone again" is pressed.
  void _open(BuildContext context) => showInputSheet<void>(
    context: context,
    builder: (sheet) => InputSheet(
      title: Text(sheet.l10n.repEarlierTitle),
      closable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, o) in repairs.indexed) ...[
            if (i > 0) const Divider(height: 24),
            _EarlierJob(
              order: o,
              onRepairAgain: switch (onRepairAgain) {
                final again? => () {
                  Navigator.of(sheet).pop();
                  again(o);
                },
                null => null,
              },
            ),
          ],
        ],
      ),
    ),
  );
}

class _EarlierJob extends StatelessWidget {
  const _EarlierJob({required this.order, this.onRepairAgain});

  final ServiceOrder order;
  final VoidCallback? onRepairAgain;

  @override
  Widget build(BuildContext context) {
    final o = order;
    final l10n = context.l10n;
    final muted = TextStyle(fontSize: 13.5, color: context.look.inkMuted);
    final charged = o.finalPrice ?? o.estimatedPrice;
    return Column(
      key: Key('earlier-job-${o.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          [
            if (o.orderNumber.isNotEmpty) o.orderNumber,
            if (o.device.isNotEmpty) o.device,
          ].join(' · '),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          [
            if (o.complaints.isNotEmpty)
              o.complaints.map((c) => shopValue(context, c)).join(', '),
            if ((o.receivedAt ?? o.createdAt) case final at?) formatDay(at),
            serviceStatusLabel(context, o.status),
          ].join(' · '),
          style: muted,
        ),
        if (o.complaintNotes.trim().isNotEmpty)
          Text(l10n.repEarlierNotes(o.complaintNotes.trim()), style: muted),
        if (o.partsUsed.isNotEmpty)
          Text(
            l10n.repEarlierParts(
              o.partsUsed.map((p) => '${p.name} × ${p.quantity}').join(', '),
            ),
            style: muted,
          ),
        if (charged > 0)
          Text(l10n.repEarlierCharged(formatIndianNumber(charged)), style: muted),
        if (onRepairAgain != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: Key('earlier-again-${o.id}'),
            onPressed: onRepairAgain,
            icon: const Icon(SolarIconsOutline.restart),
            label: Text(l10n.repRepairAgain),
          ),
        ],
      ],
    );
  }
}

/// A closed line of the form that says what is inside; a tap opens it.
/// The form holds what is open, so a refused save can open the right one.
class IntakeFold extends StatelessWidget {
  const IntakeFold({
    super.key,
    required this.name,
    required this.title,
    required this.summary,
    required this.open,
    required this.onToggle,
    required this.child,
    this.danger = false,
  });

  final String name;
  final String title;
  final String summary;
  final bool open;
  final VoidCallback onToggle;
  final Widget child;

  /// The summary in red: quoted at a loss.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: look.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              key: Key('repair-fold-$name'),
              borderRadius: BorderRadius.circular(16),
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (!open && summary.isNotEmpty)
                            Text(
                              summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: danger
                                    ? Theme.of(context).colorScheme.error
                                    : look.inkMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      open
                          ? SolarIconsOutline.altArrowUp
                          : SolarIconsOutline.altArrowDown,
                      size: 20,
                      color: look.ink,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
              child: child,
            ),
        ],
      ),
    );
  }
}
