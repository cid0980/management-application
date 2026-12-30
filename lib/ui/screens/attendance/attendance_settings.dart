import 'dart:async';

import 'package:solar_icons/solar_icons.dart';

import '../../widgets/busy_button.dart';
import '../../widgets/field_help.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../shell/plus_room.dart';
import '../settings/settings_look.dart';
import '../../widgets/page_top.dart';

import '../../theme/green_white.dart';

import 'package:provider/provider.dart';

import '../../../data/attendance/attendance_repository.dart';
import '../../../data/attendance/location_reader.dart';
import '../../../data/attendance/wifi_reader.dart';
import '../../../domain/attendance/attendance_rules.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/segment_bar.dart';
import '../../widgets/shop_ui.dart';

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
    String shown(String hhmm) => _shown(l10n, hhmm);

    return ListView(
      padding: PlusRoom.under(context, const EdgeInsets.only(bottom: 40)),
      children: [
        const PageTop(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                const SizedBox(height: 18),
                _PlacePicture(
                  key: const Key('att-place'),
                  wifiOnly: r.checksWifi && !r.checksLocation,
                  metres: r.checksLocation ? r.radiusM : null,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.attPlaceTitle,
                  textAlign: TextAlign.center,
                  style: kRowSmall,
                ),
                Text(
                  !r.checksPlace
                      ? l10n.attPlaceNone
                      : r.checksWifi && r.checksLocation
                      ? l10n.attPlaceBoth('${r.radiusM}')
                      : r.checksWifi
                      ? l10n.attPlaceWifi
                      : l10n.attPlaceSpot('${r.radiusM}'),
                  key: const Key('att-place-says'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: r.checksPlace ? GreenWhite.ink : GreenWhite.lossInk,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                _Card(
                  icon: SolarIconsOutline.homeWiFi,
                  title: l10n.attWifiTitle,
                  help: l10n.attWifiHelp,
                  trailing: Switch(
                    key: const Key('att-wifi-check'),
                    value: r.wifiCheck,
                    onChanged: (v) => save(r.copyWith(wifiCheck: v)),
                  ),
                  children: [
                    if (r.wifiCheck) ...[
                      if (r.shopWifi.isEmpty)
                        _Saved(text: l10n.attWifiMissing, ok: false)
                      else
                        for (final w in r.shopWifi)
                          _Saved(
                            key: Key('att-wifi-${w.id}'),
                            text: w.name,
                            ok: true,
                            removeTip: l10n.attWifiRemove(w.name),
                            onRemove: () => save(
                              r.copyWith(
                                shopWifi: [
                                  for (final o in r.shopWifi)
                                    if (o != w) o,
                                ],
                              ),
                            ),
                          ),
                      const SizedBox(height: 10),
                      _ReadButton(
                        key: const Key('att-wifi-use'),
                        icon: SolarIconsOutline.homeWiFi,
                        label: l10n.attWifiUse,
                        read: () => _useWifi(context, repo),
                      ),
                    ],
                  ],
                ),
                _Card(
                  icon: SolarIconsOutline.mapPoint,
                  title: l10n.attLocationTitle,
                  help:
                      '${l10n.attCardWhereHelp}\n\n${l10n.attLocationHint}'
                      '\n\n${l10n.attSpotHow}',
                  trailing: Switch(
                    key: const Key('att-location-check'),
                    value: r.locationCheck,
                    onChanged: (v) => save(r.copyWith(locationCheck: v)),
                  ),
                  children: [
                    if (r.locationCheck) ...[
                      _Saved(
                        text: r.hasShopSpot
                            ? l10n.attSpotIsSet
                            : l10n.attSpotIsMissing,
                        ok: r.hasShopSpot,
                      ),
                      const SizedBox(height: 14),
                      HelpTitle(
                        text: l10n.attRadius,
                        help: [
                          l10n.attRadiusSmall,
                          l10n.attRadiusMedium,
                          l10n.attRadiusLarge,
                          l10n.attRadiusHuge,
                        ].join('\n\n'),
                        style: theme.textTheme.titleSmall,
                        size: 20,
                        beside: true,
                      ),
                      const SizedBox(height: 6),
                      SegmentBar<int>(
                        key: const Key('att-radius'),
                        values: const [50, 100, 200, 500],
                        selected: r.radiusM,
                        keyOf: (m) => Key('att-radius-$m'),
                        labelOf: (m) => '$m m',
                        onPicked: (m) => save(r.copyWith(radiusM: m)),
                      ),
                      const SizedBox(height: 10),
                      _ReadButton(
                        key: const Key('att-set-spot'),
                        icon: SolarIconsOutline.gps,
                        label: l10n.attSpotHere,
                        read: () => _useSpot(context, repo),
                      ),
                    ],
                  ],
                ),
                PartName(l10n.setRulesHead),
                // A line each, its own small form on a tap.
                _OpenRow(
                  key: const Key('att-open-hours'),
                  icon: SolarIconsOutline.clockCircle,
                  title: l10n.attHoursTitle,
                  value: r.opensAt.isEmpty && r.closesAt.isEmpty
                      ? l10n.attNotSet
                      : '${shown(r.opensAt)} – ${shown(r.closesAt)}',
                  missing: r.opensMinute == null || r.closesMinute == null,
                  onTap: () => _open(
                    context,
                    repo,
                    l10n.attHoursTitle,
                    l10n.attHoursHint,
                    _hours,
                    // Beside Done, not loose under the boxes (owner, 30 Dec).
                    clear: (r) => r.opensAt.isEmpty && r.closesAt.isEmpty
                        ? null
                        : AttendanceRules.fromMap({
                            ...r.toMap(),
                            'opensAt': '',
                            'closesAt': '',
                          }),
                  ),
                ),
                _OpenRow(
                  key: const Key('att-open-late'),
                  icon: SolarIconsOutline.alarmTurnOff,
                  title: l10n.attRowLate,
                  value: lateRuleLabel(l10n, r.lateRule),
                  onTap: () => _open(
                    context,
                    repo,
                    l10n.attLateTitle,
                    l10n.attLateHelp,
                    _late,
                  ),
                ),
                _OpenRow(
                  key: const Key('att-open-off'),
                  icon: SolarIconsOutline.calendar,
                  title: l10n.attRowOff,
                  value: r.weeklyOff.isEmpty
                      ? l10n.attNotSet
                      : r.weeklyOff
                            .map((d) => _dayNames(l10n)[d - 1])
                            .join(', '),
                  onTap: () => _open(
                    context,
                    repo,
                    l10n.attWeeklyOffTitle,
                    l10n.attWeeklyOffHelp,
                    _daysOff,
                  ),
                ),
                _OpenRow(
                  key: const Key('att-open-pay'),
                  icon: SolarIconsOutline.banknote,
                  title: l10n.attRowPay,
                  value: payDaysLabel(l10n, r.payDays),
                  onTap: () => _open(
                    context,
                    repo,
                    l10n.attPayCardTitle,
                    l10n.attPayCardHelp,
                    _pay,
                  ),
                ),
                _HowItWorks(
                  title: l10n.attHowTitle,
                  steps: [l10n.attHow1, l10n.attHow2, l10n.attHow3],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// "9:30 am", or "Not set".
String _shown(AppLocalizations l10n, String hhmm) {
  final m = AttendanceRules.minutesOf(hhmm);
  if (m == null) return l10n.attNotSet;
  return formatTime12(DateTime(2026, 1, 1, m ~/ 60, m % 60));
}

List<String> _dayNames(AppLocalizations l10n) => [
  l10n.attMon,
  l10n.attTue,
  l10n.attWed,
  l10n.attThu,
  l10n.attFri,
  l10n.attSat,
  l10n.attSun,
];

String lateRuleLabel(AppLocalizations l10n, LateRule v) => switch (v) {
  LateRule.perMinute => l10n.attLatePerMinute,
  LateRule.none => l10n.attLateNone,
  LateRule.amount => l10n.attLateAmount,
  LateRule.halfDayAfter => l10n.attLateHalfDay,
};

String payDaysLabel(AppLocalizations l10n, PayDays p) => switch (p) {
  PayDays.d26 => l10n.attPayDays26,
  PayDays.d30 => l10n.attPayDays30,
  PayDays.month => l10n.attPayDaysMonth,
};

/// One setting's own small form. Each change saves at once, as before.
Future<void> _open(
  BuildContext context,
  AttendanceRepository repo,
  String title,
  String help,
  List<Widget> Function(BuildContext context, AttendanceRepository repo)
  boxes, {
  // The rules with these times taken off; null when there are none.
  AttendanceRules? Function(AttendanceRules rules)? clear,
}) => showInputSheet<void>(
  context: context,
  builder: (_) => ListenableBuilder(
    listenable: repo,
    builder: (sheet, _) => InputSheet(
      title: Text(title),
      help: help,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: boxes(sheet, repo),
      ),
      actions: [
        if (clear?.call(repo.rules) case final none?)
          OutlinedButton(
            key: const Key('att-clear-hours'),
            onPressed: () => repo.saveRules(none),
            child: Text(sheet.l10n.attClearHours),
          ),
        FilledButton(
          key: const Key('att-sheet-done'),
          onPressed: () => Navigator.of(sheet).pop(),
          child: Text(sheet.l10n.tourDone),
        ),
      ],
    ),
  ),
);

/// Why the phone's place could not be read, said, with the way to fix it.
void _sayProblem(BuildContext context, FixProblem problem, String other) {
  final l10n = context.l10n;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      // With a button it would stay until tapped.
      persist: false,
      content: Text(switch (problem) {
        FixProblem.serviceOff => l10n.locOffTitle,
        FixProblem.denied => l10n.locDeniedTitle,
        FixProblem.notOnWifi => l10n.attWifiNotOn,
        _ => other,
      }),
      action: switch (problem) {
        FixProblem.serviceOff ||
        FixProblem.denied ||
        FixProblem.notOnWifi => SnackBarAction(
          label: l10n.attOpenSettings,
          onPressed: () => openPhoneSettingsFor(problem),
        ),
        _ => null,
      },
    ),
  );
}

/// The Wi-Fi this phone is on becomes one of the shop's.
Future<void> _useWifi(BuildContext context, AttendanceRepository repo) async {
  WifiReader reader;
  try {
    reader = context.read<WifiReader>();
  } on ProviderNotFoundException {
    reader = const DeviceWifiReader();
  }
  final seen = await reader.readOnce();
  if (!context.mounted) return;
  final l10n = context.l10n;
  final wifi = seen.wifi;
  if (wifi == null) {
    _sayProblem(context, seen.problem!, l10n.attWifiNotRead);
    return;
  }
  final r = repo.rules;
  final have = r.isShopWifi(wifi);
  if (!have) repo.saveRules(r.copyWith(shopWifi: [...r.shopWifi, wifi]));
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        have ? l10n.attWifiHave(wifi.name) : l10n.attWifiSaved(wifi.name),
      ),
    ),
  );
}

/// Where this phone is now becomes the shop's spot.
Future<void> _useSpot(BuildContext context, AttendanceRepository repo) async {
  LocationReader reader;
  try {
    reader = context.read<LocationReader>();
  } on ProviderNotFoundException {
    reader = const DeviceLocationReader();
  }
  final fix = await reader.readOnce();
  if (!context.mounted) return;
  final l10n = context.l10n;
  if (!fix.ok) {
    _sayProblem(context, fix.problem!, l10n.attNoFix);
    return;
  }
  repo.saveRules(repo.rules.copyWith(shopLat: fix.lat, shopLng: fix.lng));
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(l10n.attSpotSaved)));
}

List<Widget> _hours(BuildContext context, AttendanceRepository repo) {
  final r = repo.rules;
  final l10n = context.l10n;
  final theme = Theme.of(context);
  void save(AttendanceRules next) => repo.saveRules(next);
  // Said, and nothing saved (a closing before the opening counted every
  // hour as overtime).
  void refuse(String why) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(why)));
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

  String shown(String hhmm) => _shown(l10n, hhmm);
  return [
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
    const SizedBox(height: 20),
    Text(l10n.attGrace, style: theme.textTheme.titleSmall),
    const SizedBox(height: 6),
    ChoiceRow<int>(
      values: const [0, 5, 10, 15, 30],
      selected: r.graceMin,
      labelOf: (m) => l10n.attMinutes(m),
      onPicked: (m) => save(r.copyWith(graceMin: m)),
    ),
  ];
}

List<Widget> _late(BuildContext context, AttendanceRepository repo) {
  final r = repo.rules;
  final l10n = context.l10n;
  final theme = Theme.of(context);
  void save(AttendanceRules next) => repo.saveRules(next);
  return [
    ChoiceRow<LateRule>(
      key: const Key('att-late-rule'),
      values: LateRule.values,
      selected: r.lateRule,
      labelOf: (v) => lateRuleLabel(l10n, v),
      onPicked: (v) => save(r.copyWith(lateRule: v, lateRulePicked: true)),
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
  ];
}

List<Widget> _daysOff(BuildContext context, AttendanceRepository repo) {
  final r = repo.rules;
  final l10n = context.l10n;
  void save(AttendanceRules next) => repo.saveRules(next);
  const days = [1, 2, 3, 4, 5, 6, 7];
  final dayNames = _dayNames(l10n);
  return [
    ToggleRow(
      wrap: true,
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
  ];
}

List<Widget> _pay(BuildContext context, AttendanceRepository repo) {
  final r = repo.rules;
  final l10n = context.l10n;
  final theme = Theme.of(context);
  void save(AttendanceRules next) => repo.saveRules(next);
  return [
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
      labelOf: (p) => payDaysLabel(l10n, p),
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
  ];
}

/// What is saved, or that nothing is yet.
class _Saved extends StatelessWidget {
  const _Saved({
    super.key,
    required this.text,
    required this.ok,
    this.onRemove,
    this.removeTip,
  });

  final String text;
  final bool ok;
  final VoidCallback? onRemove;
  final String? removeTip;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 6),
    padding: EdgeInsetsDirectional.only(
      start: 12,
      end: onRemove == null ? 12 : 0,
    ),
    constraints: const BoxConstraints(minHeight: 44),
    decoration: BoxDecoration(
      color: ok ? GreenWhite.soft : GreenWhite.surfaceMuted,
      borderRadius: BorderRadius.circular(12),
      border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
    ),
    child: Row(
      children: [
        Icon(
          ok ? SolarIconsBold.checkCircle : SolarIconsOutline.infoCircle,
          size: 18,
          color: ok ? GreenWhite.greenInk : GreenWhite.lossInk,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: ok ? GreenWhite.greenInk : GreenWhite.lossInk,
            ),
          ),
        ),
        if (onRemove != null)
          IconButton(
            tooltip: removeTip,
            onPressed: onRemove,
            icon: const Icon(SolarIconsOutline.trashBinMinimalistic, size: 20),
          ),
      ],
    ),
  );
}

/// Reads something off the phone: a moment's wait shows on the button, and a
/// second tap does nothing meanwhile.
class _ReadButton extends StatefulWidget {
  const _ReadButton({
    super.key,
    required this.icon,
    required this.label,
    required this.read,
  });

  final IconData icon;
  final String label;
  final Future<void> Function() read;

  @override
  State<_ReadButton> createState() => _ReadButtonState();
}

class _ReadButtonState extends State<_ReadButton> {
  bool _busy = false;

  Future<void> _go() async {
    setState(() => _busy = true);
    try {
      await widget.read();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => BusyButton(
    outlined: true,
    busy: _busy,
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
    onPressed: _go,
    icon: widget.icon,
    label: widget.label,
  );
}

/// One of the other settings: its name, what it is now, an arrow.
class _OpenRow extends StatelessWidget {
  const _OpenRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.missing = false,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  /// Nobody can punch until it is set.
  final bool missing;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: kRowLine,
      child: Row(
        children: [
          LineIcon(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: kRowName),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: missing ? FontWeight.w600 : null,
                    color: missing ? GreenWhite.lossInk : GreenWhite.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            SolarIconsOutline.altArrowRight,
            size: 20,
            color: GreenWhite.ink,
          ),
        ],
      ),
    ),
  );
}

/// The three lines that say how the whole thing works, before any setting.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.title, required this.steps});

  final String title;
  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: kRowLine,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const LineIcon(SolarIconsOutline.lightbulb),
          const SizedBox(width: 14),
          Expanded(
            child: HelpTitle(
              text: title,
              beside: true,
              style: kRowName,
              help: [for (final (i, step) in steps.indexed) '${i + 1}. $step']
                  .join('\n\n'),
            ),
          ),
        ],
      ),
    );
  }
}

/// One decision on its own lines: a plain title, its (i), a switch, and the
/// choices.
class _Card extends StatelessWidget {
  const _Card({
    required this.icon,
    required this.title,
    required this.children,
    this.help,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? help;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: kRowLine,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              LineIcon(icon),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (help == null)
                      Text(title, style: theme.textTheme.titleMedium)
                    else
                      HelpTitle(
                        text: title,
                        help: help!,
                        beside: true,
                        size: 20,
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),

          if (children.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...children,
            const SizedBox(height: 6),
          ],
        ],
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
    child: BigBox(
      controller: _c,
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
    ),
  );
}

/// Where the staff can punch, drawn: the shop inside the circle it allows,
/// or the shop's Wi-Fi.
class _PlacePicture extends StatelessWidget {
  const _PlacePicture({super.key, required this.wifiOnly, this.metres});

  final bool wifiOnly;

  /// How far from the shop; null when the location is not looked at.
  final int? metres;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: SizedBox(
        width: 230,
        height: 128,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: GreenWhite.green, width: 2),
              ),
            ),
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: GreenWhite.edge),
              ),
            ),
            Icon(
              wifiOnly ? SolarIconsOutline.homeWiFi : SolarIconsOutline.shop,
              size: 34,
              color: GreenWhite.ink,
            ),
            if (metres != null)
              Positioned(
                top: 6,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: GreenWhite.green,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$metres m',
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: GreenWhite.onGreen,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
