import 'dart:async';

import 'package:solar_icons/solar_icons.dart';

import '../../widgets/field_help.dart';

import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import 'package:provider/provider.dart';

import '../../../data/attendance/attendance_repository.dart';
import '../../../data/attendance/location_reader.dart';
import '../../../domain/attendance/attendance_rules.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../l10n/l10n.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/page_buttons.dart';

/// SETTINGS > ATTENDANCE
///
/// Every rule is off until the owner sets it; each change saves at once.
class AttendanceSettingsPage extends StatelessWidget {
  const AttendanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<AttendanceRepository>();
    final r = repo.rules;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    void save(AttendanceRules next) => repo.saveRules(next);
    // Said, and nothing saved (a closing before the opening counted every
    // hour as overtime).
    void refuse(String why) =>
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(why)));
    Future<String?> time(String current) async {
      final m = AttendanceRules.minutesOf(current) ?? 10 * 60;
      final t = await pickTimeSheet(
        context,
        initial: TimeOfDay(hour: m ~/ 60, minute: m % 60),
      );
      if (t == null) return null;
      return '${t.hour.toString().padLeft(2, '0')}:'
          '${t.minute.toString().padLeft(2, '0')}';
    }

    String shown(String hhmm) {
      final m = AttendanceRules.minutesOf(hhmm);
      if (m == null) return l10n.attNotSet;
      return formatTime12(DateTime(2026, 1, 1, m ~/ 60, m % 60));
    }

    const days = [1, 2, 3, 4, 5, 6, 7];
    final dayNames = [
      l10n.attMon,
      l10n.attTue,
      l10n.attWed,
      l10n.attThu,
      l10n.attFri,
      l10n.attSat,
      l10n.attSun,
    ];

    String metres(int m) => switch (m) {
      50 => l10n.attRadiusSmall,
      100 => l10n.attRadiusMedium,
      200 => l10n.attRadiusLarge,
      _ => l10n.attRadiusHuge,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      children: [
        // The shop's own switch: on by default (owner's choice, 1 Dec).
        _Card(
          icon: SolarIconsOutline.faceScanSquare,
          title: l10n.attUseTitle,
          help: r.off ? l10n.attUseHint : l10n.attUseOnHint,
          trailing: Switch(
            key: const Key('att-use'),
            value: !r.off,
            onChanged: (v) => save(r.copyWith(off: !v)),
          ),
          children: const [],
        ),
        if (!r.off) ...[
          _HowItWorks(
            title: l10n.attHowTitle,
            steps: [l10n.attHow1, l10n.attHow2, l10n.attHow3],
          ),
          _Checklist(
            title: l10n.attSetupTitle,
            items: [
              (l10n.attCheckSpot, r.hasShopSpot || !r.locationCheck),
              (l10n.attCheckHours, r.opensAt.isNotEmpty),
              (l10n.attCheckOff, r.weeklyOff.isNotEmpty),
            ],
            note: l10n.attSettingsHint,
          ),
          // 1 ── where
          _Card(
            icon: SolarIconsOutline.mapPoint,
            number: 1,
            title: l10n.attCardWhere,
            help: l10n.attCardWhereHelp,
            status: r.locationCheck
                ? (r.hasShopSpot ? l10n.attSpotIsSet : l10n.attSpotIsMissing)
                : l10n.attCheckOffStatus,
            statusOk: !r.locationCheck || r.hasShopSpot,
            children: [
              HelpSwitchRow(
                switchKey: const Key('att-location-check'),
                padding: EdgeInsets.zero,
                title: l10n.attLocationCheck,
                help: l10n.attLocationHint,
                value: r.locationCheck,
                onChanged: (v) => save(r.copyWith(locationCheck: v)),
              ),
              if (r.locationCheck) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('att-set-spot'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          LocationReader reader;
                          try {
                            reader = context.read<LocationReader>();
                          } on ProviderNotFoundException {
                            reader = const DeviceLocationReader();
                          }
                          final fix = await reader.readOnce();
                          if (!fix.ok) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(l10n.attNoFix)),
                            );
                            return;
                          }
                          save(r.copyWith(shopLat: fix.lat, shopLng: fix.lng));
                          messenger.showSnackBar(
                            SnackBar(content: Text(l10n.attSpotSaved)),
                          );
                        },
                        icon: const Icon(SolarIconsOutline.gps),
                        label: Text(
                          r.hasShopSpot
                              ? l10n.attSpotSetAgain
                              : l10n.attSpotSet,
                        ),
                      ),
                    ),
                    HelpButton(
                      title: r.hasShopSpot
                          ? l10n.attSpotSetAgain
                          : l10n.attSpotSet,
                      body: l10n.attSpotHow,
                      size: 20,
                    ),
                  ],
                ),

                if (!r.hasShopSpot)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      l10n.attSpotNeeded,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(l10n.attRadius, style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                ChoiceRow<int>(
                  key: const Key('att-radius'),
                  values: const [50, 100, 200, 500],
                  selected: r.radiusM,
                  labelOf: (m) => '$m m',
                  onPicked: (m) => save(r.copyWith(radiusM: m)),
                ),
                const SizedBox(height: 4),
                Text(metres(r.radiusM), style: theme.textTheme.bodySmall),
              ],
            ],
          ),
          // 2 ── hours
          _Card(
            icon: SolarIconsOutline.clockCircle,
            number: 2,
            title: l10n.attHoursTitle,
            help: l10n.attHoursHint,
            status: r.opensAt.isEmpty
                ? l10n.attNotSet
                : '${shown(r.opensAt)} – ${shown(r.closesAt)}',
            statusOk: r.opensAt.isNotEmpty,
            children: [
              ActionTileRow(
                tiles: [
                  ActionTile(
                    icon: SolarIconsOutline.login,
                    label: '${l10n.attOpens}: ${shown(r.opensAt)}',
                    onTap: () async {
                      final t = await time(r.opensAt);
                      if (t == null) return;
                      if (!hoursInOrder(t, r.closesAt)) {
                        refuse(l10n.attHoursOrder);
                        return;
                      }
                      save(r.copyWith(opensAt: t));
                    },
                  ),
                  ActionTile(
                    icon: SolarIconsOutline.logout,
                    label: '${l10n.attCloses}: ${shown(r.closesAt)}',
                    onTap: () async {
                      final t = await time(r.closesAt);
                      if (t == null) return;
                      if (!hoursInOrder(r.opensAt, t)) {
                        refuse(l10n.attHoursOrder);
                        return;
                      }
                      save(r.copyWith(closesAt: t));
                    },
                  ),
                ],
              ),
              if (r.opensAt.isNotEmpty || r.closesAt.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: ButtonGap.underBox),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: BoxAction(
                      icon: SolarIconsOutline.restart,
                      onPressed: () => save(
                        AttendanceRules.fromMap({
                          ...r.toMap(),
                          'opensAt': '',
                          'closesAt': '',
                        }),
                      ),
                      label: l10n.attClearHours,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Text(l10n.attGrace, style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              ChoiceRow<int>(
                values: const [0, 5, 10, 15, 30],
                selected: r.graceMin,
                labelOf: (m) => l10n.attMinutes(m),
                onPicked: (m) => save(r.copyWith(graceMin: m)),
              ),
            ],
          ),
          // 3 ── late
          _Card(
            icon: SolarIconsOutline.alarmTurnOff,
            number: 3,
            title: l10n.attLateTitle,
            help: l10n.attLateHelp,
            children: [
              ChoiceRow<LateRule>(
                key: const Key('att-late-rule'),
                values: LateRule.values,
                selected: r.lateRule,
                labelOf: (v) => switch (v) {
                  LateRule.perMinute => l10n.attLatePerMinute,
                  LateRule.none => l10n.attLateNone,
                  LateRule.amount => l10n.attLateAmount,
                  LateRule.halfDayAfter => l10n.attLateHalfDay,
                },
                onPicked: (v) =>
                    save(r.copyWith(lateRule: v, lateRulePicked: true)),
              ),
              if (r.lateRule == LateRule.perMinute) ...[
                const SizedBox(height: 6),
                HelpTitle(
                  key: const Key('att-late-minute-help'),
                  text: l10n.attLatePerMinute,
                  help: l10n.attLateMinuteHelp,
                  style: theme.textTheme.titleSmall,
                  size: 20,
                  beside: true,
                ),
                _MoneyBox(
                  key: const Key('att-minute-amount'),
                  label: l10n.attMinuteAmountBox,
                  value: r.minuteAmount,
                  onSaved: (v) => save(repo.rules.copyWith(minuteAmount: v)),
                ),
              ],
              if (r.lateRule == LateRule.amount)
                _MoneyBox(
                  label: l10n.attLateAmountBox,
                  value: r.lateAmount,
                  onSaved: (v) => save(repo.rules.copyWith(lateAmount: v)),
                ),
              if (r.lateRule == LateRule.halfDayAfter) ...[
                const SizedBox(height: 8),
                ChoiceRow<int>(
                  values: const [2, 3, 4, 5],
                  selected: r.lateCount,
                  labelOf: (n) => l10n.attEveryNLate(n),
                  onPicked: (n) => save(r.copyWith(lateCount: n)),
                ),
              ],
              const SizedBox(height: 16),
              HelpTitle(
                text: l10n.attHalfDayTitle,
                help: l10n.attHalfDayHelp,
                style: theme.textTheme.titleSmall,
                size: 20,
                beside: true,
              ),
              const SizedBox(height: 6),
              ChoiceRow<num>(
                values: const [0, 3, 4, 5, 6],
                selected: r.halfDayHours,
                labelOf: (h) => h == 0 ? l10n.attOff2 : l10n.attUnderHours(h),
                onPicked: (h) => save(r.copyWith(halfDayHours: h)),
              ),
            ],
          ),
          // 4 ── days off
          _Card(
            icon: SolarIconsOutline.calendar,
            number: 4,
            title: l10n.attWeeklyOffTitle,
            help: l10n.attWeeklyOffHelp,
            status: r.weeklyOff.isEmpty
                ? l10n.attNotSet
                : r.weeklyOff.map((d) => dayNames[d - 1]).join(', '),
            statusOk: r.weeklyOff.isNotEmpty,
            children: [
              ToggleRow(
                keyPrefix: 'att-off',
                values: [for (final d in days) dayNames[d - 1]],
                picked: {for (final d in r.weeklyOff) dayNames[d - 1]},
                onToggle: (name, on) {
                  final d = dayNames.indexOf(name) + 1;
                  final next = {...r.weeklyOff};
                  on ? next.add(d) : next.remove(d);
                  save(r.copyWith(weeklyOff: next.toList()..sort()));
                },
              ),
            ],
          ),
          // 5 ── pay
          _Card(
            icon: SolarIconsOutline.banknote,
            number: 5,
            title: l10n.attPayCardTitle,
            help: l10n.attPayCardHelp,
            children: [
              HelpTitle(
                text: l10n.attPayDaysTitle,
                help: l10n.attPayDaysHint,
                style: theme.textTheme.titleSmall,
                size: 20,
                beside: true,
              ),
              const SizedBox(height: 6),
              ChoiceRow<PayDays>(
                values: PayDays.values,
                selected: r.payDays,
                labelOf: (p) => switch (p) {
                  PayDays.d26 => l10n.attPayDays26,
                  PayDays.d30 => l10n.attPayDays30,
                  PayDays.month => l10n.attPayDaysMonth,
                },
                onPicked: (p) => save(r.copyWith(payDays: p)),
              ),
              const SizedBox(height: 4),
              Text(
                switch (r.payDays) {
                  PayDays.d26 => l10n.attPayExample('15,000', '26', '577'),
                  PayDays.d30 => l10n.attPayExample('15,000', '30', '500'),
                  PayDays.month => l10n.attPayExampleMonth,
                },
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              HelpTitle(
                text: l10n.attOvertimeTitle,
                style: theme.textTheme.titleSmall,
                help: l10n.attOvertimeHint,
                size: 18,
                beside: true,
              ),
              _MoneyBox(
                label: l10n.attOvertimeBox,
                value: r.overtimePerHour,
                onSaved: (v) => save(repo.rules.copyWith(overtimePerHour: v)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The three lines that say how the whole thing works, before any setting.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.title, required this.steps});

  final String title;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GreenWhite.soft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                SolarIconsOutline.lightbulb,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: HelpTitle(
                  text: title,
                  beside: true,
                  help: [
                    for (final (i, step) in steps.indexed) '${i + 1}. $step',
                  ].join('\n\n'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What is done and what is still to do, so the page never has to be
/// understood all at once.
class _Checklist extends StatelessWidget {
  const _Checklist({
    required this.title,
    required this.items,
    required this.note,
  });

  final String title;
  final List<(String, bool)> items;
  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = items.where((i) => i.$2).length;
    return _Card(
      icon: SolarIconsOutline.checklist,
      title: title,
      help: note,
      status: '$done / ${items.length}',
      statusOk: done == items.length,
      children: [
        for (final (label, ok) in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Icon(
                  ok ? SolarIconsBold.checkCircle : SolarIconsOutline.record,
                  size: 20,
                  color: ok
                      ? const Color(0xFF1B7F4B)
                      : theme.colorScheme.outline,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(label)),
              ],
            ),
          ),
      ],
    );
  }
}

/// One decision on its own card: a number, a plain title, one sentence saying
/// what it is for, whether it is done, and then the choices.
class _Card extends StatelessWidget {
  const _Card({
    required this.icon,
    required this.title,
    required this.children,
    this.number,
    this.help,
    this.status,
    this.statusOk = false,
    this.trailing,
  });

  final IconData icon;
  final int? number;
  final String title;
  final String? help;
  final String? status;
  final bool statusOk;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A Material, not a coloured box: the switches inside draw their touch
    // splash on it, and a box in between would hide it.
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Material(
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (help == null)
                          Text(
                            number == null ? title : '$number. $title',
                            style: theme.textTheme.titleMedium,
                          )
                        else
                          HelpTitle(
                            text: number == null ? title : '$number. $title',
                            help: help!,
                            beside: true,
                            size: 20,
                          ),
                        if (status != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Row(
                              children: [
                                Icon(
                                  statusOk
                                      ? SolarIconsBold.checkCircle
                                      : SolarIconsOutline.infoCircle,
                                  size: 16,
                                  color: statusOk
                                      ? const Color(0xFF1B7F4B)
                                      : theme.colorScheme.error,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    status!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: statusOk
                                          ? const Color(0xFF1B7F4B)
                                          : theme.colorScheme.error,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),

              if (children.isNotEmpty) ...[
                const SizedBox(height: 12),
                ...children,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MoneyBox extends StatefulWidget {
  const _MoneyBox({
    super.key,
    required this.label,
    required this.value,
    required this.onSaved,
  });

  final String label;
  final num value;
  final ValueChanged<num> onSaved;

  @override
  State<_MoneyBox> createState() => _MoneyBoxState();
}

class _MoneyBoxState extends State<_MoneyBox> {
  late final _c = TextEditingController(
    text: widget.value > 0 ? formatIndianNumber(widget.value) : '',
  );

  /// What was last saved from here, so the same amount is not written again.
  late num _saved = widget.value;

  /// A short wait after typing stops, then saved: Back used to lose what was
  /// typed when Done or a tap outside never came (bug review 46).
  Timer? _wait;

  void _typed(String _) {
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 800), _flush);
  }

  void _flush({bool later = false}) {
    _wait?.cancel();
    _wait = null;
    final v = asAmount(_c.text);
    if (v == _saved) return;
    _saved = v;
    final save = widget.onSaved;
    // Leaving the page: saved just after, not while the page is taken down.
    if (later) {
      scheduleMicrotask(() => save(v));
    } else {
      save(v);
    }
  }

  @override
  void dispose() {
    _flush(later: true);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: TextField(
      controller: _c,
      keyboardType: moneyKeyboard,
      inputFormatters: moneyInput(),
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.currency_rupee, size: 20),
      ),
      // Saved as it is typed (after a short wait), when the box is left or
      // Done is pressed, and when the page is left.
      onChanged: _typed,
      onSubmitted: (_) => _flush(),
      onTapOutside: (_) => _flush(),
    ),
  );
}
