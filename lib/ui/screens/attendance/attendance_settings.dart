import 'package:flutter/material.dart';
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
    Widget title(String t, [String? hint]) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t, style: theme.textTheme.titleSmall),
          if (hint != null) Text(hint, style: theme.textTheme.bodySmall),
        ],
      ),
    );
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      children: [
        // The shop's own switch: on by default (owner's choice, 1 Dec).
        SwitchListTile(
          key: const Key('att-use'),
          contentPadding: EdgeInsets.zero,
          title: Text(
            l10n.attUseTitle,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(r.off ? l10n.attUseHint : l10n.attUseOnHint),
          value: !r.off,
          onChanged: (v) => save(r.copyWith(off: !v)),
        ),
        if (r.off)
          const SizedBox.shrink()
        else ...[
          Text(l10n.attSettingsHint, style: theme.textTheme.bodySmall),
          title(l10n.attLocationTitle, l10n.attLocationHint),
          SwitchListTile(
            key: const Key('att-location-check'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.attLocationCheck),
            value: r.locationCheck,
            onChanged: (v) => save(r.copyWith(locationCheck: v)),
          ),
          OutlinedButton.icon(
            key: const Key('att-set-spot'),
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
                messenger.showSnackBar(SnackBar(content: Text(l10n.attNoFix)));
                return;
              }
              save(r.copyWith(shopLat: fix.lat, shopLng: fix.lng));
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.attSpotSaved)),
              );
            },
            icon: const Icon(Icons.my_location),
            label: Text(r.hasShopSpot ? l10n.attSpotSetAgain : l10n.attSpotSet),
          ),
          if (r.locationCheck && !r.hasShopSpot)
            Text(
              l10n.attSpotNeeded,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          const SizedBox(height: 8),
          Text(l10n.attRadius),
          ChoiceRow<int>(
            key: const Key('att-radius'),
            values: const [50, 100, 200, 500],
            selected: r.radiusM,
            labelOf: (m) => '$m m',
            onPicked: (m) => save(r.copyWith(radiusM: m)),
          ),
          title(l10n.attHoursTitle, l10n.attHoursHint),
          ActionTileRow(
            tiles: [
              ActionTile(
                icon: Icons.login,
                label: '${l10n.attOpens}: ${shown(r.opensAt)}',
                onTap: () async {
                  final t = await time(r.opensAt);
                  if (t != null) save(r.copyWith(opensAt: t));
                },
              ),
              ActionTile(
                icon: Icons.logout,
                label: '${l10n.attCloses}: ${shown(r.closesAt)}',
                onTap: () async {
                  final t = await time(r.closesAt);
                  if (t != null) save(r.copyWith(closesAt: t));
                },
              ),
            ],
          ),
          if (r.opensAt.isNotEmpty || r.closesAt.isNotEmpty)
            TextButton(
              onPressed: () => save(
                AttendanceRules.fromMap({
                  ...r.toMap(),
                  'opensAt': '',
                  'closesAt': '',
                }),
              ),
              child: Text(l10n.attClearHours),
            ),
          const SizedBox(height: 8),
          Text(l10n.attGrace),
          ChoiceRow<int>(
            values: const [0, 5, 10, 15, 30],
            selected: r.graceMin,
            labelOf: (m) => l10n.attMinutes(m),
            onPicked: (m) => save(r.copyWith(graceMin: m)),
          ),
          title(l10n.attLateTitle),
          ChoiceRow<LateRule>(
            key: const Key('att-late-rule'),
            values: LateRule.values,
            selected: r.lateRule,
            labelOf: (v) => switch (v) {
              LateRule.none => l10n.attLateNone,
              LateRule.amount => l10n.attLateAmount,
              LateRule.halfDayAfter => l10n.attLateHalfDay,
            },
            onPicked: (v) => save(r.copyWith(lateRule: v)),
          ),
          if (r.lateRule == LateRule.amount)
            _MoneyBox(
              label: l10n.attLateAmountBox,
              value: r.lateAmount,
              onSaved: (v) => save(r.copyWith(lateAmount: v)),
            ),
          if (r.lateRule == LateRule.halfDayAfter)
            ChoiceRow<int>(
              values: const [2, 3, 4, 5],
              selected: r.lateCount,
              labelOf: (n) => l10n.attEveryNLate(n),
              onPicked: (n) => save(r.copyWith(lateCount: n)),
            ),
          title(l10n.attHalfDayTitle),
          ChoiceRow<num>(
            values: const [0, 3, 4, 5, 6],
            selected: r.halfDayHours,
            labelOf: (h) => h == 0 ? l10n.attOff2 : l10n.attUnderHours(h),
            onPicked: (h) => save(r.copyWith(halfDayHours: h)),
          ),
          title(l10n.attWeeklyOffTitle),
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
          title(l10n.attOvertimeTitle, l10n.attOvertimeHint),
          _MoneyBox(
            label: l10n.attOvertimeBox,
            value: r.overtimePerHour,
            onSaved: (v) => save(r.copyWith(overtimePerHour: v)),
          ),
          title(l10n.attPayDaysTitle, l10n.attPayDaysHint),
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
        ],
      ],
    );
  }
}

class _MoneyBox extends StatefulWidget {
  const _MoneyBox({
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

  @override
  void dispose() {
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
        prefixText: '₹ ',
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      // Saved when the box is left or Done is pressed.
      onSubmitted: (v) => widget.onSaved(asAmount(v)),
      onTapOutside: (_) => widget.onSaved(asAmount(_c.text)),
    ),
  );
}
