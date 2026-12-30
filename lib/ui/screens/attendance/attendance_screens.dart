import '../shops/staff_screen.dart' show roleLabel;
import '../../widgets/page_top.dart';
import '../../widgets/person_photo.dart';
import '../../../domain/shops/permissions.dart';

import 'dart:async';

import '../../widgets/rise_in.dart';
import '../../widgets/page_buttons.dart';
import '../../../domain/printing/print_look.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../theme/form_look.dart';

import '../../widgets/busy_button.dart';

import '../../../l10n/rule_messages.dart';
import '../../widgets/empty_state.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../theme/forest.dart';

import '../../../app/auth_state.dart';
import '../../../app/nav.dart' show openPage;
import '../../../data/attendance/attendance_repository.dart';
import '../../../data/attendance/location_reader.dart';
import '../../../data/attendance/wifi_reader.dart';
import '../../../data/attendance/punch_action.dart';
import '../../../data/shop_repository.dart';
import '../../../data/attendance/salary_repository.dart';
import 'month_calendar.dart';
import 'salary_card.dart';
import '../../../data/printing/documents.dart';
import '../../../domain/attendance/salary.dart';
import '../../printing/print_sheet.dart';
import '../../../domain/attendance/attendance_rules.dart';
import '../../../domain/attendance/day_sheet.dart';
import '../../../domain/attendance/punch.dart';
import '../../../domain/attendance/punch_checks.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/initials.dart';
import '../../../domain/common/money.dart';
import '../../../domain/shops/membership.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/shop_ui.dart';
import '../../shell/plus_room.dart';
import '../../theme/green_white.dart';

/// The attendance store, or null when the module is off or not provided.
AttendanceRepository? attendanceOf(BuildContext context, {bool listen = true}) {
  try {
    final repo = listen
        ? context.watch<AttendanceRepository>()
        : context.read<AttendanceRepository>();
    return repo.enabled ? repo : null;
  } on ProviderNotFoundException {
    return null;
  }
}

LocationReader _reader(BuildContext context) {
  try {
    return context.read<LocationReader>();
  } on ProviderNotFoundException {
    return const DeviceLocationReader();
  }
}

WifiReader _wifiReader(BuildContext context) {
  try {
    return context.read<WifiReader>();
  } on ProviderNotFoundException {
    return const DeviceWifiReader();
  }
}

String _reasonText(BuildContext context, RequestReason r) => switch (r) {
  RequestReason.offline => context.l10n.attReasonOffline,
  RequestReason.forgot => context.l10n.attReasonForgot,
  RequestReason.noLocation => context.l10n.attReasonNoLocation,
  RequestReason.outsideShop => context.l10n.attReasonOutside,
  RequestReason.notOnWifi => context.l10n.attReasonWifi,
};

/// THE PUNCH CARD ON HOME
///
/// Your own day: in since when, and one big button. Shown only when the
/// shop has attendance switched on.
class PunchCard extends StatefulWidget {
  const PunchCard({super.key, this.inline = false});

  /// Drawn as one row inside another card (the My day card on More), with
  /// no heading, border or "Forgot to punch?" row: Home keeps those. The
  /// punch itself is this same one, so it works the same from both places.
  final bool inline;

  @override
  State<PunchCard> createState() => _PunchCardState();
}

class _PunchCardState extends State<PunchCard> with WidgetsBindingObserver {
  bool _busy = false;

  /// Set when the person is sent to the phone's settings to turn location
  /// on: coming back to the app runs the punch again, so they do not have
  /// to find the button a second time. Only for a few minutes, so a later,
  /// unrelated return to the app never punches by itself.
  VoidCallback? _afterSettings;
  DateTime? _sentToSettingsAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final retry = _afterSettings;
    final sent = _sentToSettingsAt;
    _afterSettings = null;
    _sentToSettingsAt = null;
    if (retry == null || sent == null) return;
    if (DateTime.now().difference(sent) > const Duration(minutes: 5)) return;
    if (mounted) retry();
  }

  /// What the punch is doing now, for the button to say.
  PunchStage? _stage;

  /// What is still not set that a punch needs (empty: ready). The owner needs
  /// the shop's spot and hours; staff also need their pay. Until the pay rates
  /// have been read, pay is not held against anybody.
  List<PunchSetup> _gaps(AttendanceRepository repo) {
    final me = context.read<AuthState>();
    final salary = _salaryOrNull(context, watch: true);
    final judgePay =
        !me.isAdmin &&
        salary != null &&
        salary.ratesLoaded &&
        salary.error == null;
    final mine = salary?.rates[me.user?.uid];
    return punchSetupGaps(
      rulesForPerson(repo.rules, mine),
      needsPay: judgePay,
      payRate: mine?.rate ?? 0,
    );
  }

  static SalaryRepository? _salaryOrNull(
    BuildContext context, {
    bool watch = false,
  }) {
    try {
      return watch
          ? context.watch<SalaryRepository>()
          : context.read<SalaryRepository>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _punch(AttendanceRepository repo, PunchKind kind) async {
    final auth = context.read<AuthState>();
    final me = auth.user;
    if (me == null) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final result = await punchNow(
      repo: repo,
      reader: _reader(context),
      wifiReader: _wifiReader(context),
      uid: me.uid,
      kind: kind,
      needsPay: !auth.isAdmin && (_salaryOrNull(context)?.ratesLoaded ?? false),
      payRate: _salaryOrNull(context)?.rates[me.uid]?.rate ?? 0,
      personRules: rulesForPerson(
        repo.rules,
        _salaryOrNull(context)?.rates[me.uid],
      ),
      onStage: (stage) {
        if (mounted) setState(() => _stage = stage);
      },
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _stage = null;
    });
    switch (result.outcome) {
      case PunchOutcome.done:
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              kind == PunchKind.pin ? l10n.attPunchedIn : l10n.attPunchedOut,
            ),
          ),
        );
      case PunchOutcome.notSetUp:
        // The card already says what is missing; this only covers a tap that
        // raced the rules arriving.
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.punchNotReadyTitle)),
        );
      case PunchOutcome.mocked:
        messenger.showSnackBar(SnackBar(content: Text(l10n.attMocked)));
      case PunchOutcome.refused:
        messenger.showSnackBar(
          SnackBar(content: Text(punchProblemText(l10n, result.problem!))),
        );
      case PunchOutcome.needsRequest:
        // Location off, not allowed or not read: say which, and what to do,
        // before offering the request (a vague "could not be read" left
        // people not knowing the switch was off).
        if (result.fix != null) {
          await _locationHelp(repo, kind, result.fix!);
          return;
        }
        await askOwner(
          context,
          repo,
          kind: kind,
          reason: result.reason ?? RequestReason.forgot,
        );
    }
  }

  Future<void> _locationHelp(
    AttendanceRepository repo,
    PunchKind kind,
    FixProblem problem,
  ) async {
    final choice = await showInputSheet<String>(
      context: context,
      builder: (sheet) {
        final l10n = sheet.l10n;
        final (title, body) = switch (problem) {
          FixProblem.serviceOff => (l10n.locOffTitle, l10n.locOffBody),
          FixProblem.denied => (l10n.locDeniedTitle, l10n.locDeniedBody),
          FixProblem.notOnWifi => (
            l10n.wifiHelpTitle,
            l10n.wifiHelpBody(
              {for (final w in repo.rules.shopWifi) w.name}.join(' / '),
            ),
          ),
          _ => (l10n.locFailedTitle, l10n.locFailedBody),
        };
        final wifi = problem == FixProblem.notOnWifi;
        final canFixInSettings =
            problem == FixProblem.serviceOff ||
            problem == FixProblem.denied ||
            wifi;
        return InputSheet(
          title: Row(
            children: [
              // The same pin, in the same green, as the button under it
              // (owner, 2026-12-19).
              Icon(
                wifi ? SolarIconsOutline.homeWiFi : SolarIconsOutline.mapPoint,
                color: sheet.look.accentInk,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(title, key: const Key('loc-help-title'))),
            ],
          ),
          content: Text(body),
          // Listed first-to-last as they read from the bottom: the sheet
          // stacks three buttons with the last one on top.
          actions: [
            TextButton(
              key: const Key('loc-send-owner'),
              onPressed: () => Navigator.of(sheet).pop('owner'),
              child: Text(l10n.locSendOwner),
            ),
            if (canFixInSettings)
              OutlinedButton(
                key: const Key('loc-try-again'),
                onPressed: () => Navigator.of(sheet).pop('again'),
                child: Text(l10n.tryAgain),
              ),
            // The one thing to do: turn it on. Where there is nothing to
            // switch (the reading failed), Try again is the main button.
            if (canFixInSettings)
              FilledButton.icon(
                key: const Key('loc-open-settings'),
                onPressed: () => Navigator.of(sheet).pop('settings'),
                icon: Icon(
                  wifi
                      ? SolarIconsOutline.homeWiFi
                      : SolarIconsOutline.mapPoint,
                ),
                label: Text(
                  wifi
                      ? l10n.wifiOpenSettings
                      : problem == FixProblem.denied
                      ? l10n.locAllow
                      : l10n.locOpenSettings,
                ),
              )
            else
              FilledButton(
                key: const Key('loc-try-again'),
                onPressed: () => Navigator.of(sheet).pop('again'),
                child: Text(l10n.tryAgain),
              ),
          ],
        );
      },
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'settings':
        _afterSettings = () => _punch(repo, kind);
        _sentToSettingsAt = DateTime.now();
        await openPhoneSettingsFor(problem);
      case 'again':
        await _punch(repo, kind);
      case 'owner':
        await askOwner(
          context,
          repo,
          kind: kind,
          reason: problem == FixProblem.notOnWifi
              ? RequestReason.notOnWifi
              : RequestReason.noLocation,
        );
    }
  }

  /// In place of the punch button while the owner has not finished setting
  /// up attendance: what is missing, and who has to fix it.
  Widget _notReady(BuildContext context, List<PunchSetup> gaps) {
    final l10n = context.l10n;
    final isAdmin = context.read<AuthState>().can(Perm.attendanceAll);
    String say(PunchSetup g) => switch (g) {
      PunchSetup.location => l10n.punchGapPlace,
      PunchSetup.hours => l10n.punchGapHours,
      PunchSetup.pay => l10n.punchGapPay,
    };
    return Material(
      key: const Key('punch-card'),
      color: Forest.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: context.look.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          key: const Key('punch-not-ready'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                // A plain icon, no round plate behind it (owner, 2026-12-07).
                Icon(
                  SolarIconsOutline.infoCircle,
                  size: 22,
                  color: context.look.accentInk,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.punchNotReadyTitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Forest.ink900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final g in gaps)
              Padding(
                padding: const EdgeInsets.only(bottom: 4, left: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A small round dot, drawn: no typed bullet character.
                    Container(
                      margin: const EdgeInsets.only(top: 8, right: 10),
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: Forest.ink400,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        say(g),
                        key: Key('punch-gap-${g.name}'),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Forest.ink600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            if (isAdmin) ...[
              // The design's small pill (like Punch out), not a full-width bar.
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  key: const Key('punch-setup'),
                  style: FilledButton.styleFrom(
                    backgroundColor: context.look.brand,
                    foregroundColor: context.look.onBrand,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    textStyle: const TextStyle(
                      fontFamily: AppTheme.font,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () =>
                      openPage(context, '/admin/settings/attendance'),
                  child: Text(l10n.punchOpenSetup),
                ),
              ),
              if (gaps.contains(PunchSetup.pay))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    l10n.punchOwnerSetPay,
                    style: const TextStyle(fontSize: 12, color: Forest.ink600),
                  ),
                ),
            ] else
              Text(
                l10n.punchAskOwner,
                style: const TextStyle(fontSize: 13, color: Forest.ink600),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.inline) return _inline(context);
    final card = _card(context);
    if (card is SizedBox) return card;
    // Home's first block, under its own heading (owner's call, 2026-12-07).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 11),
          child: Text(
            context.l10n.homeAttendance,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Forest.ink900,
            ),
          ),
        ),
        card,
      ],
    );
  }

  Widget _card(BuildContext context) {
    final repo = attendanceOf(context);
    final me = context.watch<AuthState>().user;
    if (repo == null || me == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    // Not read yet: say so. "Not in yet" with a grey button, before the
    // day's punches have arrived, tells the person something untrue.
    if (repo.loading) {
      return Card(
        key: const Key('punch-card'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    SolarIconsOutline.clockCircle,
                    color: context.look.accentInk,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.attLoadingDay,
                      key: const Key('punch-loading'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: const LinearProgressIndicator(minHeight: 6),
              ),
            ],
          ),
        ),
      );
    }
    final gaps = _gaps(repo);
    if (gaps.isNotEmpty) return _notReady(context, gaps);
    final now = DateTime.now();
    final mine = repo.punches.where((p) => p.uid == me.uid && !p.voided);
    final today = mine.where((p) => isSameDay(p.at.toLocal(), now)).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    // Past closing with no punch out, the app has punched them out, as
    // Attendance and the pay say (owner, 22 Dec 2026; flow review 42).
    final autoOut = autoOutToday(
      mine,
      rulesForPerson(repo.rules, _salaryOrNull(context)?.rates[me.uid]),
      now,
    );
    // The button still punches out while their last punch is an "in": a
    // punch out by hand replaces the one at closing.
    final lastIsIn = isInNow(mine, now);
    final inNow = lastIsIn && autoOut == null;
    final status = today.isEmpty
        ? l10n.attNotInYet
        : inNow
        ? l10n.attInSince(formatTime12(today.last.at.toLocal()))
        : autoOut != null
        ? '${l10n.attOutAt(formatTime12(autoOut.toLocal()))} '
              '(${l10n.attAutomatic})'
        : l10n.attOutAt(formatTime12(today.last.at.toLocal()));
    final pending = repo.requests.where((r) => r.uid == me.uid && r.pending);
    final isAdmin = context.read<AuthState>().can(Perm.attendanceAll);
    // The state at a glance, before the words are read: green when in,
    // amber while the owner has a punch to approve, a tick once out for
    // the day, quiet before the first punch.
    final waiting = pending.isNotEmpty && !inNow;
    final (IconData icon, Color iconBg, Color iconInk) = inNow
        ? (SolarIconsOutline.userCheckRounded, Forest.readyBg, Forest.readyInk)
        : waiting
        ? (SolarIconsOutline.clockCircle, Forest.dueBg, Forest.dueInk)
        : today.isNotEmpty
        ? (
            SolarIconsOutline.checkCircle,
            context.look.track,
            context.look.accentInk,
          )
        : (
            SolarIconsOutline.clockCircle,
            context.look.track,
            context.look.accentInk,
          );
    // Option C (owner's pick, 2026-12-09): the card, and "Forgot to punch?"
    // as a full row with an arrow at its foot (board Attendance-states).
    return Material(
      key: const Key('punch-card'),
      color: Forest.surface,
      // Keep Home's text style (the board's line height).
      textStyle: DefaultTextStyle.of(context).style,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: context.look.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                    border: edgeOn(iconBg),
                  ),
                  child: Icon(icon, size: 20, color: iconInk),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        status,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Forest.ink900,
                        ),
                      ),
                      if (today.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        // Counts up every second while they are in.
                        _WorkedClock(
                          punches: today,
                          running: inNow,
                          until: autoOut,
                        ),
                      ],
                      if (pending.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          l10n.attWaitingOwner(pending.length),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Forest.dueInk,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                BusyButton(
                  key: const Key('punch-button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: context.look.brand,
                    foregroundColor: context.look.onBrand,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    textStyle: const TextStyle(
                      fontFamily: AppTheme.font,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  busy: _busy,
                  busyLabel: _stage == PunchStage.saving
                      ? l10n.busySavingPunch
                      : l10n.busyFindingLocation,
                  onPressed: () =>
                      _punch(repo, lastIsIn ? PunchKind.pout : PunchKind.pin),
                  label: lastIsIn ? l10n.attPunchOut : l10n.attPunchIn,
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: context.look.track),
          InkWell(
            key: const Key('punch-forgot'),
            // The owner does not ask the owner: they add it by hand on
            // their own month (A7).
            onTap: isAdmin
                ? () => openPage(
                    context,
                    '/attendance/${context.read<AuthState>().user?.uid ?? ''}',
                  )
                : () => askOwner(
                    context,
                    repo,
                    kind: lastIsIn ? PunchKind.pout : PunchKind.pin,
                    reason: RequestReason.forgot,
                    pickTime: true,
                  ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  const Icon(
                    SolarIconsOutline.history,
                    size: 15,
                    color: Forest.ink600,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isAdmin ? l10n.attOwnerForgot : l10n.attForgot,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Forest.ink900,
                      ),
                    ),
                  ),
                  const Icon(
                    SolarIconsOutline.altArrowRight,
                    size: 14,
                    color: Forest.ink600,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// THE PUNCH ROW INSIDE THE MY DAY CARD
  ///
  /// The same day and the same button as the card on Home, laid out as one
  /// row: a round state mark, what the day is ("In since 10:04"), how late
  /// and how long under it, and the punch pill on the right.
  Widget _inline(BuildContext context) {
    final repo = attendanceOf(context);
    final me = context.watch<AuthState>().user;
    if (repo == null || me == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    Widget row({
      required IconData icon,
      required Color bg,
      required Color ink,
      required String title,
      List<Widget> under = const [],
      Widget? trailing,
      Key? key,
    }) => Padding(
      key: key,
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        crossAxisAlignment: under.isEmpty
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Forest.ink900,
                  ),
                ),
                ...under,
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing],
        ],
      ),
    );
    if (repo.loading) {
      return row(
        key: const Key('my-day-punch-loading'),
        icon: SolarIconsOutline.clockCircle,
        bg: context.look.track,
        ink: context.look.accentInk,
        title: l10n.attLoadingDay,
      );
    }
    final gaps = _gaps(repo);
    if (gaps.isNotEmpty) {
      return row(
        key: const Key('my-day-punch-not-ready'),
        icon: SolarIconsOutline.infoCircle,
        bg: context.look.track,
        ink: context.look.accentInk,
        title: l10n.punchNotReadyTitle,
        under: [
          const SizedBox(height: 2),
          Text(
            context.read<AuthState>().can(Perm.attendanceAll)
                ? l10n.punchOpenSetup
                : l10n.punchAskOwner,
            style: const TextStyle(fontSize: 12, color: Forest.ink600),
          ),
        ],
      );
    }
    final now = DateTime.now();
    final mine = repo.punches.where((p) => p.uid == me.uid && !p.voided);
    final today = mine.where((p) => isSameDay(p.at.toLocal(), now)).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    // Late by the person's own hours, as on the owner's Attendance list.
    final day = workDays(
      today,
      rulesForPerson(repo.rules, _salaryOrNull(context)?.rates[me.uid]),
      now: now,
    ).firstOrNull;
    // Past closing with no punch out, the app has punched them out, as
    // Attendance and the pay say (owner, 22 Dec 2026; flow review 42). The
    // button still punches out while their last punch is an "in": a punch
    // out by hand replaces the one at closing.
    final autoOut = today.isEmpty ? null : day?.autoOut;
    final lastIsIn = isInNow(mine, now);
    final inNow = lastIsIn && autoOut == null;
    // Home's card's facts, said to the person: "You're in since 10:04".
    final status = today.isEmpty
        ? l10n.myDayNotInYet
        : inNow
        ? l10n.myDayYouAreIn(formatTime12(today.last.at.toLocal()))
        : autoOut != null
        ? '${l10n.myDayYouLeft(formatTime12(autoOut.toLocal()))} '
              '(${l10n.attAutomatic})'
        : l10n.myDayYouLeft(formatTime12(today.last.at.toLocal()));
    final lateMin = (day?.late ?? false) ? day!.lateByMin : 0;
    final pending = repo.requests.where((r) => r.uid == me.uid && r.pending);
    final waiting = pending.isNotEmpty && !inNow;
    final (IconData icon, Color bg, Color ink) = inNow
        ? (SolarIconsOutline.userCheckRounded, Forest.readyBg, Forest.readyInk)
        : waiting
        ? (SolarIconsOutline.clockCircle, Forest.dueBg, Forest.dueInk)
        : today.isNotEmpty
        ? (
            SolarIconsOutline.checkCircle,
            context.look.track,
            context.look.accentInk,
          )
        : (
            SolarIconsOutline.clockCircle,
            context.look.track,
            context.look.accentInk,
          );
    final button = BusyButton(
      key: const Key('my-day-punch-button'),
      style: FilledButton.styleFrom(
        // In: the shop's green. Out: a quiet pill, so the two read apart.
        backgroundColor: lastIsIn ? context.look.track : context.look.brand,
        side: lastIsIn
            ? const BorderSide(color: GreenWhite.edge)
            : BorderSide.none,
        foregroundColor: lastIsIn ? Forest.ink900 : context.look.onBrand,
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        textStyle: const TextStyle(
          fontFamily: AppTheme.font,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
      ),
      busy: _busy,
      busyLabel: _stage == PunchStage.saving
          ? l10n.busySavingPunch
          : l10n.busyFindingLocation,
      onPressed: () => _punch(repo, lastIsIn ? PunchKind.pout : PunchKind.pin),
      label: lastIsIn ? l10n.attPunchOut : l10n.attPunchIn,
    );
    // Nothing to say under the sentence yet: the pill sits beside it.
    if (today.isEmpty && pending.isEmpty) {
      return row(
        key: const Key('my-day-punch'),
        icon: icon,
        bg: bg,
        ink: ink,
        title: status,
        trailing: button,
      );
    }
    // The sentence gets the whole width; the pill sits at the right of the
    // last line, beside the time worked.
    return row(
      key: const Key('my-day-punch'),
      icon: icon,
      bg: bg,
      ink: ink,
      title: status,
      under: [
        if (lateMin > 0) ...[
          const SizedBox(height: 2),
          Text(
            l10n.myDayLateBy(lateMin),
            key: const Key('my-day-late'),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Forest.lateInk,
            ),
          ),
        ],
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (today.isNotEmpty)
                    _WorkedClock(
                      punches: today,
                      running: inNow,
                      until: autoOut,
                    ),
                  if (pending.isNotEmpty)
                    Text(
                      l10n.attWaitingOwner(pending.length),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Forest.dueInk,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            button,
          ],
        ),
      ],
    );
  }
}

/// "4 h 35 min 12 s today": the time worked so far, ticking each second
/// while the person is in, still once they are out.
class _WorkedClock extends StatefulWidget {
  const _WorkedClock({
    required this.punches,
    required this.running,
    this.until,
  });

  final List<Punch> punches;
  final bool running;

  /// The app's punch out at closing: the clock stops there.
  final DateTime? until;

  @override
  State<_WorkedClock> createState() => _WorkedClockState();
}

class _WorkedClockState extends State<_WorkedClock> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_WorkedClock old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.running && _tick == null) {
      _tick = Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() {}),
      );
    } else if (!widget.running) {
      _tick?.cancel();
      _tick = null;
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = workedToday(widget.punches, DateTime.now(), until: widget.until);
    String two(int n) => n.toString().padLeft(2, '0');
    final clock = l10n.homeClock(
      '${d.inHours}',
      two(d.inMinutes % 60),
      two(d.inSeconds % 60),
    );
    return Text(
      l10n.homeWorkedToday(clock),
      key: const Key('punch-worked'),
      style: const TextStyle(
        fontSize: 12,
        color: Forest.ink600,
        fontFeatures: [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// Send a punch to the owner to approve: [reason] says why it could not be
/// made; for a forgotten one the time is picked.
Future<void> askOwner(
  BuildContext context,
  AttendanceRepository repo, {
  required PunchKind kind,
  required RequestReason reason,
  bool pickTime = false,
}) async {
  final me = context.read<AuthState>().user;
  if (me == null) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final sent = await showInputSheet<PunchRequest>(
    context: context,
    builder: (_) => _RequestSheet(
      uid: me.uid,
      name: me.label,
      kind: kind,
      reason: reason,
      pickTime: pickTime,
      punches: repo.punches,
      requests: repo.requests,
    ),
  );
  if (sent == null) return;
  try {
    await repo.request(sent);
  } on PunchProblemException catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(punchProblemText(l10n, e.problem))),
    );
    return;
  }
  messenger.showSnackBar(SnackBar(content: Text(l10n.attSentToOwner)));
}

/// A refused punch or request, in plain words (fix prompt 108, A3).
String punchProblemText(AppLocalizations l10n, PunchProblem p) => switch (p) {
  PunchProblem.future => l10n.punchFuture,
  PunchProblem.requestWaiting => l10n.punchRequestWaiting,
  PunchProblem.sameAsPunch => l10n.punchSameAsPunch,
  PunchProblem.sameKindTwice => l10n.punchSameKindTwice,
};

/// Runs a punch write; a refusal is said, not swallowed. True when it was
/// written.
Future<bool> _guardPunch(
  BuildContext context,
  Future<void> Function() w,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  try {
    await w();
    return true;
  } on PunchProblemException catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(punchProblemText(l10n, e.problem))),
    );
    return false;
  }
}

class _RequestSheet extends StatefulWidget {
  const _RequestSheet({
    required this.uid,
    required this.name,
    required this.kind,
    required this.reason,
    required this.pickTime,
    this.punches = const [],
    this.requests = const [],
  });

  final String uid;
  final String name;
  final PunchKind kind;
  final RequestReason reason;
  final bool pickTime;

  /// What the person has done, so the sheet offers the one kind that fits.
  final List<Punch> punches;
  final List<PunchRequest> requests;

  @override
  State<_RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends State<_RequestSheet> {
  DateTime _at = DateTime.now();

  /// The one kind that fits the time picked, from what they did before it:
  /// after an "Out" an "In", after an "In" an "Out" (A fix after build 116:
  /// the sheet used to offer both, whatever they had done).
  PunchKind get _kind => nextKindFor(
    uid: widget.uid,
    at: _at,
    punches: widget.punches,
    requests: widget.requests,
  );
  String? _error;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    return InputSheet(
      title: Text(l10n.attAskOwnerTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_reasonText(context, widget.reason)),
          const SizedBox(height: 12),
          // Only the kind that fits: nothing to choose wrongly.
          ChoiceRow<PunchKind>(
            key: Key('request-kind-${_kind.name}'),
            values: [_kind],
            selected: _kind,
            labelOf: (k) => k == PunchKind.pin ? l10n.attIn : l10n.attOut,
            onPicked: (_) {},
          ),
          if (widget.pickTime) ...[
            const SizedBox(height: 12),
            DayTimeField(
              label: FieldLabel(l10n.attWhen, required: true),
              fieldKey: 'request-at',
              value: _at,
              onPicked: (d) => setState(() {
                _at = d;
                _error = null;
              }),
              first: DateTime(now.year, now.month - 1),
              last: now,
              error: _error,
            ),
          ],
          const SizedBox(height: 12),
          BigBox(
            controller: _note,
            child: TextField(
              key: const Key('request-note'),
              controller: _note,
              decoration: InputDecoration(
                prefixIcon: const Icon(SolarIconsOutline.notes, size: 20),
                labelText: l10n.notes,
              ),
            ),
          ),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('request-send'),
          // Sends exactly what it shows; a time still to come is refused
          // here, not quietly replaced by now (fix prompt 108, A3).
          onPressed: () {
            if (_at.isAfter(DateTime.now().add(kPunchClockSlack))) {
              setState(() => _error = l10n.punchFuture);
              return;
            }
            Navigator.of(context).pop(
              PunchRequest(
                id: '',
                uid: widget.uid,
                kind: _kind,
                claimedAt: _at,
                reason: widget.reason,
                note: _note.text.trim(),
                name: widget.name,
              ),
            );
          },
          child: Text(l10n.attSendToOwner),
        ),
      ],
    );
  }
}

/// The shop's people, from the members list (or just me without it).
class ShopMembers extends StatelessWidget {
  const ShopMembers({super.key, required this.builder});

  final Widget Function(List<ShopMember> members) builder;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState?>();
    final me = auth?.user;
    final fallback = [
      if (me != null)
        ShopMember(
          uid: me.uid,
          role: me.shopRole,
          email: me.email,
          name: me.name,
          photo: me.photo,
        ),
    ];
    ShopRepository? shops;
    try {
      shops = context.read<ShopRepository>();
    } on ProviderNotFoundException {
      shops = null;
    }
    final shopId = auth?.shopId;
    if (shops == null || shopId == null) return builder(fallback);
    return StreamBuilder<List<ShopMember>>(
      stream: shops.watchMembers(shopId),
      builder: (_, s) =>
          builder(s.data == null || s.data!.isEmpty ? fallback : s.data!),
    );
  }
}

/// ATTENDANCE (More): the owner sees who is in today and what is waiting
/// for them; staff go straight to their own month.
class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = attendanceOf(context);
    final auth = context.watch<AuthState>();
    final l10n = context.l10n;
    if (repo == null) {
      return UnderPageTop(child: Center(child: Text(l10n.attOff)));
    }
    // Said, not shown as "nobody in" and "nothing waiting".
    if (repo.error != null) {
      return UnderPageTop(
        child: ErrorState(
          title: l10n.attCouldNotLoad,
          detail: ruleTextIn(
            Localizations.localeOf(context).languageCode,
            repo.error!,
          ),
          onRetry: repo.reload,
        ),
      );
    }
    if (!auth.can(Perm.attendanceAll)) {
      return UnderPageTop(
        child: MonthSheetScreen(
          uid: auth.user?.uid ?? '',
          name: auth.user?.label ?? '',
        ),
      );
    }
    final now = DateTime.now();
    // Each person's own hours decide "late by" (their pay holds them).
    final salary = _PunchCardState._salaryOrNull(context, watch: true);
    salary?.load();
    return ShopMembers(
      builder: (members) {
        // Each person's day and month, worked out once for the strip and
        // the rows (the same sums as their page and the payslip).
        final rows = [
          for (final m in members)
            _teamRowOf(m, repo: repo, salary: salary, now: now),
        ];
        final inNow = rows.where((r) => r.inNow).length;
        final num due = rows.fold<num>(
          0,
          (t, r) => t + (r.due != null && r.due! > 0 ? r.due! : 0),
        );
        final waiting = repo.requests.where((r) => r.pending).toList();
        return ListView(
          padding: PlusRoom.under(context, const EdgeInsets.only(bottom: 16)),
          children: [
            PageTop(
              line: MaterialLocalizations.of(context).formatFullDate(now),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: riseEach([
                  // The team at a glance, with the payslips under it (owner,
                  // 22 Dec 2026: "2 of 3 in now · ₹12,600 pay due this
                  // month").
                  _TeamStrip(
                    inNow: inNow,
                    total: rows.length,
                    due: salary == null ? null : due,
                    onPrint: salary == null
                        ? null
                        : () => _printAllPayslips(context, repo, members),
                  ),
                  ListPartHead(l10n.attWhoIsIn, help: l10n.attTapForCalendar),
                  Column(
                    key: const Key('att-team'),
                    children: [
                      for (final (i, r) in rows.indexed)
                        _TeamRowTile(row: r, green: i.isEven),
                    ],
                  ),
                  ListPartHead(
                    l10n.attRequests,
                    figure: waiting.isEmpty ? '' : '${waiting.length}',
                  ),
                  if (waiting.isEmpty)
                    Text(l10n.attNoRequests, style: kRowSmall)
                  else
                    _PendingRequests(requests: waiting, members: members),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// One person on the owner's list: today's times and the month's pay.
class _TeamRow {
  const _TeamRow({
    required this.member,
    required this.inNow,
    this.firstIn,
    this.lastOut,
    this.day,
    this.due,
    this.paid = false,
    this.todayCut,
    this.autoOut = false,
    this.opens,
    this.closes,
  });

  /// Their hours today, in minutes after midnight: the ends of the bar.
  final int? opens;
  final int? closes;

  /// Today's punch out was made by the app at closing time.
  final bool autoOut;

  /// What being late or leaving early today takes off, under "Cut by the
  /// minute"; null when nothing is cut.
  final num? todayCut;

  final ShopMember member;
  final bool inNow;

  /// Today's first punch in, and the last punch out once they have left.
  final DateTime? firstIn;
  final DateTime? lastOut;

  /// Today, read with their own hours (late, left early).
  final WorkDay? day;

  /// What the month comes to so far, after cuts and advances; null when
  /// no pay is set for them.
  final num? due;

  /// The month is already paid.
  final bool paid;
}

_TeamRow _teamRowOf(
  ShopMember m, {
  required AttendanceRepository repo,
  required SalaryRepository? salary,
  required DateTime now,
}) {
  final theirs = repo.punches.where((p) => p.uid == m.uid);
  final today =
      theirs.where((p) => !p.voided && isSameDay(p.at.toLocal(), now)).toList()
        ..sort((a, b) => a.at.compareTo(b.at));
  final hours = rulesForPerson(repo.rules, salary?.rates[m.uid]);
  final day = workDays(today, hours, now: now).firstOrNull;
  // Past closing with no punch out, the app has punched them out
  // (owner, 22 Dec 2026).
  final auto = day?.autoOut;
  final inNow = isInNow(theirs, now) && auto == null;
  final firstIn = today.where((p) => p.isIn).firstOrNull?.at.toLocal();
  final lastOut =
      auto ??
      (!inNow && today.isNotEmpty && !today.last.isIn
          ? today.last.at.toLocal()
          : null);
  // The same sum as the payslip: a paid month as it was paid, any other
  // worked out now (payslipsFor).
  final slip = salary == null
      ? null
      : payslipsFor(
          members: [m],
          salary: salary,
          punches: repo.punches,
          rules: repo.rules,
          year: now.year,
          month: now.month,
          now: now,
        ).firstOrNull;
  return _TeamRow(
    member: m,
    inNow: inNow,
    firstIn: firstIn,
    lastOut: lastOut,
    day: day,
    due: slip == null || slip.month.paid ? null : slip.month.net,
    paid: slip?.month.paid ?? false,
    autoOut: auto != null,
    opens: hours.opensMinute,
    closes: AttendanceRules.minutesOf(hours.closesAt),
    todayCut: slip?.month.minuteCuts
        .where((c) => c.day == PayRate.leaveKey(now))
        .firstOrNull
        ?.amount,
  );
}

/// "2 of 3 in now", the pay due this month, and the payslips button.
class _TeamStrip extends StatelessWidget {
  const _TeamStrip({
    required this.inNow,
    required this.total,
    required this.due,
    required this.onPrint,
  });

  final int inNow;
  final int total;
  final num? due;
  final VoidCallback? onPrint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DecoratedBox(
      key: const Key('att-strip'),
      decoration: kRowLine,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.attInShopNow, style: kRowSmall),
            BigFigure(
              l10n.attCountOf('$inNow', '$total'),
              key: const Key('att-strip-in'),
            ),
            const SizedBox(height: 10),
            SplitBar([
              (inNow, GreenWhite.green),
              (total - inNow, GreenWhite.night),
            ]),
            if (due != null || onPrint != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: due == null
                        ? const SizedBox.shrink()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.attPayDueTitle, style: kRowSmall),
                              Text(
                                rupees(due),
                                key: const Key('att-strip-due'),
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  color: GreenWhite.ink,
                                ),
                              ),
                            ],
                          ),
                  ),
                  if (onPrint != null) ...[
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      key: const Key('payslips-all'),
                      onPressed: onPrint,
                      icon: const Icon(SolarIconsOutline.printer, size: 18),
                      label: Text(l10n.attAllPayslips, maxLines: 1),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One person's row: initials (green while in), name, today's In and Out
/// in two lined-up columns, a late tag, and the month's pay on the right.
class _TeamRowTile extends StatelessWidget {
  const _TeamRowTile({required this.row, required this.green});

  final _TeamRow row;
  final bool green;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final m = row.member;
    final day = row.day;
    final late = day != null && day.late;
    final early = day != null && day.early;
    final wrong = late || early || row.autoOut;
    Widget time(String label, String said, Key key) => Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$label '),
          TextSpan(
            text: said,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: GreenWhite.ink,
            ),
          ),
        ],
      ),
      key: key,
      style: kRowSmall,
    );
    Widget tag(String text, Key key) => Text(
      text,
      key: key,
      style: kRowSmall.copyWith(
        fontWeight: FontWeight.w600,
        color: GreenWhite.waitInk,
      ),
    );
    return DecoratedBox(
      decoration: kRowLine,
      child: InkWell(
        key: Key('att-member-${m.uid}'),
        onTap: () => context.push(
          '/attendance/${m.uid}'
          '?name=${Uri.encodeComponent(m.label)}',
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _InDot(
                    inNow: row.inNow,
                    child: PersonPhoto(
                      photo: m.photo,
                      size: 46,
                      child: LetterDot(
                        m.label,
                        key: Key('att-avatar-${m.uid}'),
                        letters: initialsOf(m.label),
                        size: 46,
                        green: green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: kRowName,
                        ),
                        Text(roleLabel(context, m.role), style: kRowSmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (row.due != null || row.paid)
                    Column(
                      key: Key('att-due-${m.uid}'),
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          row.paid ? l10n.attRowPaid : rupees(row.due),
                          style: kRowPrice.copyWith(
                            color: row.paid ? GreenWhite.greenInk : null,
                          ),
                        ),
                        if (!row.paid) Text(l10n.attRowDue, style: kRowSmall),
                      ],
                    ),
                  const SizedBox(width: 6),
                  const Icon(
                    SolarIconsOutline.altArrowRight,
                    color: GreenWhite.ink,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _DayBar(
                row: row,
                color: wrong
                    ? GreenWhite.waitInk
                    : row.inNow
                    ? GreenWhite.green
                    : GreenWhite.night,
              ),
              const SizedBox(height: 5),
              if (row.firstIn == null)
                Text(l10n.attNotInYet, style: kRowSmall)
              else
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  children: [
                    time(
                      l10n.attIn,
                      formatTime12(row.firstIn!),
                      Key('att-in-${m.uid}'),
                    ),
                    time(
                      l10n.attOut,
                      row.lastOut != null
                          ? formatTime12(row.lastOut!)
                          : l10n.attStillIn,
                      Key('att-out-${m.uid}'),
                    ),
                  ],
                ),
              if (row.autoOut)
                tag(l10n.attAutoOutTag, Key('att-auto-${m.uid}')),
              // Said as a sentence when money is cut (owner, 22 Dec 2026: the
              // app talks, the sums stay exact).
              if (late)
                tag(
                  row.todayCut != null && !early
                      ? l10n.attLateCutToday(
                          day.lateByMin,
                          rupees(row.todayCut),
                        )
                      : l10n.attLateBy(day.lateByMin),
                  Key('att-late-${m.uid}'),
                ),
              if (early)
                tag(
                  l10n.attLeftEarlyBy(day.earlyByMin),
                  Key('att-early-${m.uid}'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A green mark on somebody's picture while they are in; a ring when not.
class _InDot extends StatelessWidget {
  const _InDot({required this.inNow, required this.child});

  final bool inNow;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      Positioned(
        right: -2,
        bottom: -2,
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: GreenWhite.surface,
            shape: BoxShape.circle,
          ),
          padding: const EdgeInsets.all(2),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: inNow ? GreenWhite.green : null,
              border: inNow
                  ? null
                  : Border.all(color: GreenWhite.greenInk, width: 2),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Their day from opening to closing, filled for the time they were in.
class _DayBar extends StatelessWidget {
  const _DayBar({required this.row, required this.color});

  final _TeamRow row;
  final Color color;

  static int _minute(DateTime at) => at.hour * 60 + at.minute;

  @override
  Widget build(BuildContext context) {
    final from = row.firstIn == null ? null : _minute(row.firstIn!);
    final to = row.firstIn == null
        ? null
        : _minute(row.lastOut ?? DateTime.now());
    // No hours set: nine to nine. Somebody in before or out after makes the
    // day that much longer.
    var start = row.opens ?? 9 * 60;
    var end = row.closes ?? 21 * 60;
    if (from != null && from < start) start = from;
    if (to != null && to > end) end = to;
    final whole = end > start ? end - start : 1;
    return ExcludeSemantics(
      child: Container(
        height: 9,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: GreenWhite.edge),
        ),
        child: from == null
            ? null
            : LayoutBuilder(
                builder: (_, box) => Stack(
                  children: [
                    PositionedDirectional(
                      start: box.maxWidth * ((from - start) / whole),
                      width: (box.maxWidth * ((to! - from) / whole)).clamp(
                        6,
                        box.maxWidth,
                      ),
                      top: 0,
                      bottom: 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// The requests waiting, each knowing whether its person is still in the
/// shop. One from somebody who has left says so, and where its punch will go
/// (fix prompt 113, A4).
class _PendingRequests extends StatelessWidget {
  const _PendingRequests({required this.requests, required this.members});

  final List<PunchRequest> requests;
  final List<ShopMember> members;

  @override
  Widget build(BuildContext context) {
    final here = {for (final m in members) m.uid};
    ShopRepository? shops;
    try {
      shops = context.read<ShopRepository>();
    } on ProviderNotFoundException {
      shops = null;
    }
    final shopId = context.read<AuthState>().shopId;
    Widget column(Map<String, FormerMember> former) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in requests)
          _RequestTile(
            request: r,
            photo:
                members.where((m) => m.uid == r.uid).firstOrNull?.photo ?? '',
            hasLeft: !here.contains(r.uid),
            leftOn: former[r.uid]?.leftAt,
          ),
      ],
    );
    // Only the owner reads who has left, and the owner is who sees this page.
    if (shops == null || shopId == null) return column(const {});
    return StreamBuilder<List<FormerMember>>(
      stream: shops.watchFormerMembers(shopId),
      builder: (_, s) =>
          column({for (final f in s.data ?? const <FormerMember>[]) f.uid: f}),
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({
    required this.request,
    this.photo = '',
    this.hasLeft = false,
    this.leftOn,
  });

  final PunchRequest request;
  final String photo;

  /// The person is no longer in the shop.
  final bool hasLeft;
  final DateTime? leftOn;

  /// Says where an approved punch went.
  void _approved(BuildContext context, PunchRequest r) {
    final l10n = context.l10n;
    final who = r.name.isEmpty ? l10n.owedSellerUnnamed : r.name;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          hasLeft ? l10n.attApprovedLeft(who) : l10n.attApprovedOn(who),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repo = context.read<AttendanceRepository>();
    final me = context.read<AuthState>().user?.uid ?? '';
    final r = request;
    return DecoratedBox(
      key: Key('att-request-${r.id}'),
      decoration: kRowLine,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PersonPhoto(
                  photo: photo,
                  size: 46,
                  child: LetterDot(
                    r.name,
                    letters: r.name.isEmpty ? null : initialsOf(r.name),
                    size: 46,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${r.name} · '
                        '${r.kind == PunchKind.pin ? l10n.attIn : l10n.attOut}',
                        style: kRowName,
                      ),
                      Text(
                        formatDayTime(r.claimedAt.toLocal()),
                        style: kRowSmall,
                      ),
                      if (hasLeft)
                        Text(
                          key: Key('att-request-left-${r.id}'),
                          leftOn == null
                              ? l10n.attRequestLeft
                              : l10n.attRequestLeftOn(formatDay(leftOn!)),
                          style: kRowSmall.copyWith(color: GreenWhite.lossInk),
                        ),
                      Text(_reasonText(context, r.reason), style: kRowSmall),
                      if (r.note.isNotEmpty)
                        Text(
                          r.note,
                          style: kRowSmall.copyWith(color: GreenWhite.ink),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            WideButton(
              icon: SolarIconsOutline.checkCircle,
              label: l10n.attApprove,
              filled: true,
              compact: true,
              onPressed: () async {
                final done = await _guardPunch(
                  context,
                  () => repo.decide(r, approve: true, by: me),
                );
                if (done && context.mounted) _approved(context, r);
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: WideButton(
                    icon: SolarIconsOutline.closeCircle,
                    label: l10n.attRefuse,
                    danger: true,
                    compact: true,
                    onPressed: () => _guardPunch(
                      context,
                      () => repo.decide(r, approve: false, by: me),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: WideButton(
                    icon: SolarIconsOutline.clockCircle,
                    label: l10n.attOtherTime,
                    compact: true,
                    onPressed: () async {
                      final c = r.claimedAt.toLocal();
                      final now = DateTime.now();
                      final today =
                          c.year == now.year &&
                          c.month == now.month &&
                          c.day == now.day;
                      final t = await pickTimeSheet(
                        context,
                        initial: TimeOfDay.fromDateTime(c),
                        latest: today ? TimeOfDay.fromDateTime(now) : null,
                      );
                      if (t == null || !context.mounted) return;
                      final done = await _guardPunch(
                        context,
                        () => repo.decide(
                          r,
                          approve: true,
                          by: me,
                          at: DateTime(
                            c.year,
                            c.month,
                            c.day,
                            t.hour,
                            t.minute,
                          ),
                        ),
                      );
                      if (done && context.mounted) _approved(context, r);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ONE PERSON'S MONTH: days, hours, late marks, open days. The owner adds a
/// punch by hand and voids a wrong one here.
class MonthSheetScreen extends StatefulWidget {
  const MonthSheetScreen({
    super.key,
    required this.uid,
    this.name = '',
    this.month,
  });

  final String uid;

  /// How the person is called, for salary notes ("Salary: Ravi, 11/2026").
  final String name;

  /// The month to open on (the assistant's "Pay Ravi for November"); null,
  /// or a month still to come: this month (flow review 33).
  final DateTime? month;

  @override
  State<MonthSheetScreen> createState() => _MonthSheetScreenState();
}

class _MonthSheetScreenState extends State<MonthSheetScreen> {
  late DateTime _month = _startMonth();

  DateTime _startMonth() {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final asked = widget.month;
    if (asked == null) return thisMonth;
    final m = DateTime(asked.year, asked.month);
    return m.isAfter(thisMonth) ? thisMonth : m;
  }

  List<Punch>? _older;

  /// The day picked on the calendar (null: today, or the last day worked).
  DateTime? _picked;

  /// When this person joined the shop (their member record), read once.
  DateTime? _joined;
  String _memberName = '';

  /// "Staff" or "Owner / admin", for the payslip.
  String _role = '';
  StreamSubscription<List<ShopMember>>? _members;

  /// When they left, from the owner's record of former staff (null while
  /// they are in the shop, and for staff looking at their own page).
  DateTime? _left;
  StreamSubscription<List<FormerMember>>? _former;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Opened on an older month: its punches are read as the arrows do.
      if (!_inWindow) _move(0);
      ShopRepository? shops;
      try {
        shops = context.read<ShopRepository>();
      } on ProviderNotFoundException {
        shops = null;
      }
      final shopId = context.read<AuthState>().shopId;
      if (shops == null || shopId == null) return;
      _members = shops.watchMembers(shopId).listen((all) {
        final m = all.where((m) => m.uid == widget.uid).firstOrNull;
        if (m != null && mounted) {
          setState(() {
            _joined = m.addedAt;
            _memberName = m.label;
            _role = kShopRoleLabels[m.role] ?? '';
            // Back in the shop: not "left".
            _left = null;
          });
        }
      });
      // Only the owner can read who has left; a person who has, is no longer
      // in the member list above.
      if (context.read<AuthState>().can(Perm.attendanceAll)) {
        _former = shops.watchFormerMembers(shopId).listen((all) {
          final f = all.where((f) => f.uid == widget.uid).firstOrNull;
          if (f != null && mounted && _memberName.isEmpty) {
            setState(() {
              _joined ??= f.joinedAt;
              _memberName = f.label;
              _left = f.leftAt;
            });
          }
        }, onError: (_) {});
      }
    });
  }

  @override
  void dispose() {
    _members?.cancel();
    _former?.cancel();
    super.dispose();
  }

  String _whose(BuildContext context) {
    if (widget.name.isNotEmpty) return widget.name;
    if (_memberName.isNotEmpty) return _memberName;
    final me = context.read<AuthState>().user;
    return me != null && me.uid == widget.uid ? me.label : '';
  }

  static DateTime? _firstPunch(Iterable<Punch> all, String uid) {
    DateTime? first;
    for (final p in all) {
      if (p.uid != uid || p.voided) continue;
      if (first == null || p.at.isBefore(first)) first = p.at;
    }
    return first;
  }

  bool get _inWindow {
    final now = DateTime.now();
    return !_month.isBefore(DateTime(now.year, now.month - 1));
  }

  Future<void> _move(int by) async {
    final next = DateTime(_month.year, _month.month + by);
    if (next.isAfter(DateTime.now())) return;
    setState(() {
      _month = next;
      _older = null;
      _picked = null;
    });
    if (!_inWindow) {
      final repo = context.read<AttendanceRepository>();
      final got = await repo.punchesIn(widget.uid, next.year, next.month);
      if (mounted) setState(() => _older = got);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = attendanceOf(context);
    final l10n = context.l10n;
    if (repo == null) return Center(child: Text(l10n.attOff));
    final isAdmin = context.watch<AuthState>().can(Perm.attendanceAll);
    final me = context.read<AuthState>().user?.uid ?? '';
    final source = _inWindow
        ? repo.punches.where((p) => p.uid == widget.uid).toList()
        : (_older ?? const <Punch>[]);
    final now = DateTime.now();
    // Not counted against them: the days before they joined, or before
    // their first punch when the joining day is not known (A7).
    final joined = _joined ?? _firstPunch(repo.punches, widget.uid);
    // Read with this person's own hours (their pay holds them), the same
    // rules the salary below is worked out with.
    final pay = _PunchCardState._salaryOrNull(context, watch: true);
    final s = monthSummary(
      source,
      rulesForPerson(repo.rules, pay?.rates[widget.uid]),
      year: _month.year,
      month: _month.month,
      now: now,
      since: joined,
      until: _left,
      leave: pay?.rates[widget.uid]?.leaveDates ?? const {},
    );
    final monthName = _monthName(context, _month);
    // The same sum as the pay card and the payslip, for the sentences that
    // say what each late day costs.
    final rate = pay?.rates[widget.uid];
    final live = rate == null
        ? null
        : calculateSalary(
            uid: widget.uid,
            year: _month.year,
            month: _month.month,
            rate: rate,
            rules: rulesForPerson(repo.rules, rate),
            summary: s,
            advances: pay!.advances,
          );
    final cuts = {
      for (final c in live?.minuteCuts ?? const <MinuteCut>[]) c.day: c,
    };
    final atLatest = !DateTime(
      _month.year,
      _month.month + 1,
    ).isBefore(DateTime(now.year, now.month + 1));
    return Scaffold(
      body: Column(
        children: [
          // The month and its arrows stay on top while the page scrolls
          // (owner, 22 Dec 2026: "12/2026" was cut off under the bar).
          _MonthHeader(
            whose: _whose(context),
            month: monthName,
            onPrev: () => _move(-1),
            onNext: atLatest ? null : () => _move(1),
          ),
          Expanded(
            child: ListView(
              padding: PlusRoom.under(
                context,
                const EdgeInsets.fromLTRB(16, 12, 16, 16),
              ),
              children: riseEach([
                if (s.days.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.attNoPunchesIn(monthName),
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: context.look.inkMuted),
                    ),
                  ),
                // The month at a glance: tick, cross, or empty for leave
                // (owner, 16 Dec 2026). The picked day's punches show under
                // it. First on the page, under the month arrows (17 Dec).
                MonthCalendar(
                  month: _month,
                  summary: s,
                  today: now,
                  selected: _shownDay(s, now),
                  onPick: (d) => setState(() => _picked = d),
                ),
                if (_shownDay(s, now) case final day?) ...[
                  const SizedBox(height: 4),
                  _dayPanel(
                    context,
                    day: day,
                    summary: s,
                    repo: repo,
                    me: me,
                    isAdmin: isAdmin,
                    paySet: pay?.rates[widget.uid] != null,
                    cut: cuts[PayRate.leaveKey(day)],
                  ),
                ],
                const SizedBox(height: 4),
                _MonthSummaryCard(
                  title: l10n.attSummaryFor(monthName),
                  s: s,
                  cut: cuts.isEmpty ? null : live!.lateDeduction,
                ),
                // Pay (phase 2), where the shop's salary store is there.
                if (_hasSalary(context))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: SalaryCard(
                      uid: widget.uid,
                      name: widget.name.isEmpty ? widget.uid : widget.name,
                      role: _role,
                      year: _month.year,
                      month: _month.month,
                      summary: s,
                      rules: repo.rules,
                    ),
                  ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  /// "December 2026", in the phone's language.
  static String _monthName(BuildContext context, DateTime m) =>
      MaterialLocalizations.of(context).formatMonthYear(m);

  /// The day shown under the calendar: the one picked, else today in this
  /// month, else the last day with a punch.
  DateTime? _shownDay(MonthSummary s, DateTime now) {
    final picked = _picked;
    if (picked != null &&
        picked.year == _month.year &&
        picked.month == _month.month) {
      return picked;
    }
    if (now.year == _month.year && now.month == _month.month) {
      return DateTime(now.year, now.month, now.day);
    }
    if (s.days.isNotEmpty) return s.days.last.date;
    return null;
  }

  /// One day: its punches (tap one to strike it out), and for the owner,
  /// add a punch for that day and mark it as leave.
  Widget _dayPanel(
    BuildContext context, {
    required DateTime day,
    required MonthSummary summary,
    required AttendanceRepository repo,
    required String me,
    required bool isAdmin,
    required bool paySet,
    MinuteCut? cut,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final key = DateTime(day.year, day.month, day.day);
    final mark = summary.marks[key] ?? DayMark.upcoming;
    final d = summary.days.where((w) => w.date == key).firstOrNull;
    final punches = d == null
        ? const <Punch>[]
        : ([...d.punches, ...d.struck]..sort((a, b) => a.at.compareTo(b.at)));
    // Leave can be marked on a day with no punch, inside their time here.
    final canLeave =
        isAdmin &&
        _hasSalary(context) &&
        (mark == DayMark.absent ||
            mark == DayMark.leave ||
            mark == DayMark.upcoming);
    final status = switch (mark) {
      DayMark.absent => l10n.attAbsent,
      DayMark.leave => l10n.attLeave,
      DayMark.off => l10n.attWeeklyOff,
      _ => d == null ? l10n.attNoPunchDay : '',
    };
    // Mark as leave, or take it off: kept on their pay, so the pay must be
    // set first.
    final Widget? leaveButton = canLeave && paySet
        ? OutlinedButton(
            key: const Key('att-leave-toggle'),
            onPressed: () => context.read<SalaryRepository>().setLeave(
              widget.uid,
              key,
              leave: mark != DayMark.leave,
            ),
            child: Text(
              mark == DayMark.leave ? l10n.attUnmarkLeave : l10n.attMarkLeave,
            ),
          )
        : null;
    final colours = context.shopColors;
    final look = context.look;
    final canAdd = isAdmin && !key.isAfter(DateTime.now());
    // Each fact about the day as a tag, coloured by what it means.
    Widget chip(String text, Color ink, Color bg, {Key? key}) => Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: edgeOn(bg),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          color: ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    final chips = <Widget>[
      if (status.isNotEmpty)
        chip(
          status,
          mark == DayMark.absent ? colours.stop : look.inkMuted,
          mark == DayMark.absent ? colours.stopSoft : look.track,
          key: const Key('att-day-status'),
        ),
      if (d != null) ...[
        if (d.late)
          chip(l10n.attLateBy(d.lateByMin), colours.wait, colours.waitSoft),
        if (d.early)
          chip(
            l10n.attLeftEarlyBy(d.earlyByMin),
            colours.wait,
            colours.waitSoft,
          ),
        if (d.halfDay) chip(l10n.attHalfDay, colours.info, colours.infoSoft),
        if (d.open) chip(l10n.attOpenDay, colours.wait, colours.waitSoft),
        if (d.autoOut != null)
          chip(l10n.attAutoOutTag, colours.info, colours.infoSoft),
        if (d.strayOut) chip(l10n.attStrayOut, colours.stop, colours.stopSoft),
        if (d.weeklyOff) chip(l10n.attWeeklyOff, look.inkMuted, look.track),
      ],
    ];
    return Card(
      key: Key('att-day-${day.day}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The date as the heading, the hours beside it, and adding a
            // punch as a small button in the corner (owner, 22 Dec 2026).
            Row(
              children: [
                Expanded(
                  child: Text(
                    MaterialLocalizations.of(context).formatFullDate(day),
                    key: const Key('att-day-date'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: look.ink,
                    ),
                  ),
                ),
                if (d != null)
                  Container(
                    key: const Key('att-day-hours'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: look.soft,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.fromBorderSide(
                        BorderSide(color: GreenWhite.edge),
                      ),
                    ),
                    child: Text(
                      '${(d.minutes / 60).toStringAsFixed(1)} h',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: look.accentInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (canAdd)
                  IconButton(
                    key: const Key('att-add-punch'),
                    style: softIconLook(context),
                    tooltip: l10n.attAddPunch,
                    onPressed: () => _addByHand(repo, me, day: key),
                    icon: Icon(SolarIconsOutline.addCircle, color: look.brand),
                  ),
              ],
            ),
            if (chips.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: chips),
            ],
            // What the day means, in a sentence worked out from its numbers.
            for (final (i, line) in _daySentence(l10n, d, cut).indexed)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  line,
                  key: Key('att-day-sentence-$i'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: look.ink),
                ),
              ),
            // The punches as a short timeline: In and Out on their own
            // lines, each with its time, and who made it on the right.
            if (punches.isNotEmpty) ...[
              const SizedBox(height: 10),
              Divider(height: 1, color: look.line),
              const SizedBox(height: 4),
              for (final p in punches)
                InkWell(
                  onTap: isAdmin && !p.voided ? () => _void(repo, p, me) : null,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: p.voided
                                ? look.track
                                : p.isIn
                                ? look.soft
                                : colours.waitSoft,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: p.isIn ? GreenWhite.edge : colours.wait,
                            ),
                          ),
                          child: Icon(
                            p.isIn
                                ? SolarIconsOutline.login
                                : SolarIconsOutline.logout,
                            size: 16,
                            color: p.voided
                                ? theme.disabledColor
                                : p.isIn
                                ? look.accentInk
                                : colours.wait,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${p.isIn ? l10n.attIn : l10n.attOut} · '
                          '${formatTime12(p.at.toLocal())}',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: p.voided
                                ? TextDecoration.lineThrough
                                : null,
                            color: p.voided ? theme.disabledColor : look.ink,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            [
                              if (p.source == 'owner') l10n.attByOwner,
                              if (p.source == 'request') l10n.attApproved,
                              if (p.voided)
                                p.voidReason.trim().isEmpty
                                    ? l10n.attVoidedNoReason
                                    : l10n.attVoided(p.voidReason.trim()),
                            ].join(' · '),
                            textAlign: TextAlign.end,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: look.inkMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // The owner taps a punch to cancel it: said here.
                        if (isAdmin && !p.voided) ...[
                          Icon(
                            SolarIconsOutline.altArrowRight,
                            size: 18,
                            color: look.inkMuted,
                          ),
                          const SizedBox(width: 4),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
            // The punch out the app made at closing: shown like a punch,
            // marked automatic. Adding a punch out by hand replaces it.
            if (d?.autoOut case final auto?)
              Padding(
                key: const Key('att-auto-out'),
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: colours.infoSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        SolarIconsOutline.clockCircle,
                        size: 16,
                        color: colours.info,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${l10n.attOut} · ${formatTime12(auto)}',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: look.ink,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.attAutomatic,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: look.inkMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            if (leaveButton != null) ...[
              const SizedBox(height: 8),
              leaveButton,
            ],
            if (canLeave && !paySet && mark == DayMark.absent)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.attLeaveNeedsPay,
                  key: const Key('att-leave-needs-pay'),
                  style: theme.textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// "Came in 12 min late, so ₹5 is cut." Only facts from the day itself.
  static List<String> _daySentence(
    AppLocalizations l10n,
    WorkDay? d,
    MinuteCut? cut,
  ) {
    if (d == null) return const [];
    if (d.open) return [l10n.attDayOpenHint];
    final auto = d.autoOut;
    return [
      if (auto != null) l10n.attDayAutoOut(formatTime12(auto)),
      if (cut != null && cut.amount > 0)
        cut.lateMin > 0 && cut.earlyMin > 0
            ? l10n.attDayBothCut(cut.lateMin, cut.earlyMin, rupees(cut.amount))
            : cut.lateMin > 0
            ? l10n.attDayLateCut(cut.lateMin, rupees(cut.amount))
            : l10n.attDayEarlyCut(cut.earlyMin, rupees(cut.amount)),
    ];
  }

  static bool _hasSalary(BuildContext context) {
    try {
      context.read<SalaryRepository>();
      return true;
    } on ProviderNotFoundException {
      return false;
    }
  }

  Future<void> _addByHand(
    AttendanceRepository repo,
    String me, {
    DateTime? day,
  }) async {
    final now = DateTime.now();
    var kind = PunchKind.pin;
    // Starts on the day picked on the calendar (at the time it is now, or
    // the shop's morning for a past day), and can be changed in the sheet.
    var at = day == null || DateUtils.isSameDay(day, now)
        ? now
        : DateTime(day.year, day.month, day.day, 9);
    final ok = await showInputSheet<bool>(
      context: context,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, set) => InputSheet(
          title: Text(sheet.l10n.attAddPunch),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChoiceRow<PunchKind>(
                values: PunchKind.values,
                selected: kind,
                labelOf: (k) =>
                    k == PunchKind.pin ? sheet.l10n.attIn : sheet.l10n.attOut,
                onPicked: (k) => set(() => kind = k),
              ),
              const SizedBox(height: 12),
              DayTimeField(
                label: FieldLabel(sheet.l10n.attWhen, required: true),
                fieldKey: 'byhand-at',
                value: at,
                onPicked: (d) => set(() => at = d),
                first: DateTime(now.year - 1),
                last: now,
              ),
            ],
          ),
          actions: [
            FilledButton(
              key: const Key('byhand-save'),
              onPressed: () => Navigator.of(sheet).pop(true),
              child: Text(sheet.l10n.save),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    await _guardPunch(
      context,
      () => repo.addByOwner(
        Punch(
          id: '',
          uid: widget.uid,
          kind: kind,
          at: at,
          source: 'owner',
          by: me,
        ),
      ),
    );
  }

  Future<void> _void(AttendanceRepository repo, Punch p, String me) async {
    final reason = TextEditingController();
    final ok = await showInputSheet<bool>(
      context: context,
      // Asked plainly when empty, and a picked reason shows as picked
      // (report 2 #9: no silent refusals, no stale errors).
      builder: (sheet) {
        String? error;
        return StatefulBuilder(
          builder: (sheet, setSheet) => InputSheet(
            title: Text(sheet.l10n.attVoidTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BigBox(
                  controller: reason,
                  child: TextField(
                    key: const Key('void-reason'),
                    controller: reason,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(SolarIconsOutline.notes, size: 20),
                      label: FieldLabel(sheet.l10n.why, required: true),
                      errorText: error,
                    ),
                    onChanged: (_) => setSheet(() => error = null),
                  ),
                ),
                const SizedBox(height: 8),
                PickRow(
                  keyPrefix: 'void-why',
                  typed: reason.text,
                  values: [
                    sheet.l10n.reasonWrongPerson,
                    sheet.l10n.reasonWrongTime,
                    sheet.l10n.reasonTappedTwice,
                  ],
                  onPicked: (v) => setSheet(() {
                    reason.text = v;
                    error = null;
                  }),
                ),
              ],
            ),
            actions: [
              FilledButton(
                key: const Key('void-confirm'),
                onPressed: () {
                  if (reason.text.trim().isEmpty) {
                    setSheet(() => error = sheet.l10n.cancelNeedReason);
                    return;
                  }
                  Navigator.of(sheet).pop(true);
                },
                child: Text(sheet.l10n.attVoid),
              ),
            ],
          ),
        );
      },
    );
    if (ok == true) {
      await repo.voidPunch(p.id, reason: reason.text.trim(), by: me);
    }
  }
}

/// Pay slips for the whole team in one go: the month is picked (this one so
/// far, or the last), and everybody who has pay set gets a page. A month
/// already saved or paid prints as it was saved; any other is worked out now
/// from the punches.
Future<void> _printAllPayslips(
  BuildContext context,
  AttendanceRepository repo,
  List<ShopMember> members,
) async {
  final l10n = context.l10n;
  final now = DateTime.now();
  final months = [
    DateTime(now.year, now.month),
    DateTime(now.year, now.month - 1),
  ];
  final picked = await showModalBottomSheet<DateTime>(
    context: context,
    useRootNavigator: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final m in months)
            ListTile(
              key: Key('payslips-month-${m.year}-${m.month}'),
              leading: const Icon(SolarIconsOutline.calendar),
              title: Text('${m.month.toString().padLeft(2, '0')}/${m.year}'),
              onTap: () => Navigator.pop(ctx, m),
            ),
        ],
      ),
    ),
  );
  if (picked == null || !context.mounted) return;
  final salary = context.read<SalaryRepository>();
  await salary.load();
  final slips = payslipsFor(
    members: members,
    salary: salary,
    punches: repo.punches,
    rules: repo.rules,
    year: picked.year,
    month: picked.month,
    now: DateTime.now(),
  );
  if (!context.mounted) return;
  if (slips.isEmpty) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.salSlipNothing)));
    return;
  }
  await showPrintSheet(
    context,
    paper: PrintDoc.payslip,
    title: l10n.salPrintAllSlips,
    fileName: 'payslips-${picked.year}-${picked.month}',
    build: (shop, _) => buildPayslipsPdf(shop: shop, slips: slips),
  );
}

/// A payslip for each member with pay set. Pure, so it can be tested.
List<Payslip> payslipsFor({
  required List<ShopMember> members,
  required SalaryRepository salary,
  required Iterable<Punch> punches,
  required AttendanceRules rules,
  required int year,
  required int month,
  required DateTime now,
}) {
  final out = <Payslip>[];
  for (final m in members) {
    final rate = salary.rates[m.uid];
    if (rate == null) continue;
    final role = kShopRoleLabels[m.role] ?? '';
    final id = SalaryMonth.monthId(m.uid, year, month);
    final saved = salary.months.where((x) => x.id == id).firstOrNull;
    if (saved != null && saved.paid) {
      out.add(Payslip(name: m.label, role: role, month: saved));
      continue;
    }
    // The same rules as the person's month page: their own hours in place.
    final mine = rate.rulesFor(rules);
    final summary = monthSummary(
      punches.where((p) => p.uid == m.uid),
      mine,
      year: year,
      month: month,
      now: now,
      since: m.addedAt,
      leave: rate.leaveDates,
    );
    if (summary.noPay) continue;
    out.add(
      Payslip(
        name: m.label,
        role: role,
        month: calculateSalary(
          uid: m.uid,
          year: year,
          month: month,
          rate: rate,
          rules: mine,
          summary: summary,
          advances: salary.advances,
          lines: saved?.lines ?? const [],
        ),
      ),
    );
  }
  return out;
}

/// The top of a person's month: whose it is, the month by name, and the
/// arrows, kept on top while the page scrolls.
class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.whose,
    required this.month,
    required this.onPrev,
    required this.onNext,
  });

  final String whose;
  final String month;
  final VoidCallback onPrev;

  /// Null on the latest month: there is no month after it yet.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final look = context.look;
    final theme = Theme.of(context);
    Widget arrow(Key key, String tip, IconData icon, VoidCallback? onTap) =>
        IconButton(
          key: key,
          tooltip: tip,
          onPressed: onTap,
          style: IconButton.styleFrom(
            backgroundColor: look.soft,
            foregroundColor: look.accentInk,
            disabledBackgroundColor: look.track,
            side: const BorderSide(color: GreenWhite.edge),
          ),
          icon: Icon(icon),
        );
    return Container(
      key: const Key('month-header'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(bottom: BorderSide(color: look.line)),
      ),
      child: Row(
        children: [
          arrow(
            const Key('month-prev'),
            l10n.attPrevMonth,
            SolarIconsOutline.altArrowLeft,
            onPrev,
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Whose month it is (A7: the page said only "Attendance").
                if (whose.isNotEmpty)
                  Text(
                    l10n.attMonthOf(whose),
                    key: const Key('month-whose'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: look.inkMuted,
                    ),
                  ),
                Text(
                  month,
                  key: const Key('month-label'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: look.ink,
                  ),
                ),
              ],
            ),
          ),
          arrow(
            const Key('month-next'),
            l10n.attNextMonth,
            SolarIconsOutline.altArrowRight,
            onNext,
          ),
        ],
      ),
    );
  }
}

/// The month's numbers: the four that matter in large type, the rest in
/// plain rows under them.
class _MonthSummaryCard extends StatelessWidget {
  const _MonthSummaryCard({required this.title, required this.s, this.cut});

  final String title;
  final MonthSummary s;

  /// What "Cut by the minute" takes this month; null when nothing is cut
  /// that way (another rule, or no pay set).
  final num? cut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final look = context.look;
    final colours = context.shopColors;
    final theme = Theme.of(context);
    // Minutes late and left early, the ones "Cut by the minute" counts.
    final lateEarly = s.days.fold<int>(
      0,
      (t, w) => t + (w.late ? w.lateByMin : 0) + (w.early ? w.earlyByMin : 0),
    );
    String plain(double v) =>
        v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
    Widget tile(String label, String value, Key key, {Color? ink}) => Expanded(
      child: Container(
        key: key,
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: look.canvas,
          borderRadius: BorderRadius.circular(12),
          border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: ink ?? look.ink,
              ),
            ),
            Text(
              label,
              maxLines: 2,
              style: theme.textTheme.bodySmall?.copyWith(color: look.inkMuted),
            ),
          ],
        ),
      ),
    );
    Widget row(String label, String value, {Color? ink}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: ink ?? look.ink,
            ),
          ),
        ],
      ),
    );
    return Card(
      key: const Key('month-summary'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            // The month in one sentence, from the same numbers.
            if (cut != null && cut! > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.attMonthCutLine(lateEarly, rupees(cut)),
                  key: const Key('sum-sentence'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colours.wait,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else if (s.daysWorked > 0 && lateEarly == 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.attMonthOnTime,
                  key: const Key('sum-sentence'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: look.accentInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                tile(
                  l10n.attDaysWorked,
                  plain(s.daysWorked),
                  const Key('sum-days'),
                ),
                const SizedBox(width: 8),
                tile(
                  l10n.attHours,
                  (s.minutes / 60).toStringAsFixed(1),
                  const Key('sum-hours'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                tile(
                  l10n.attLateEarlyMin,
                  l10n.attMinutes(lateEarly),
                  const Key('sum-late'),
                  ink: lateEarly > 0 ? colours.wait : null,
                ),
                const SizedBox(width: 8),
                tile(
                  l10n.attAbsent,
                  '${s.absent}',
                  const Key('sum-absent'),
                  ink: s.absent > 0 ? colours.stop : null,
                ),
              ],
            ),
            const SizedBox(height: 6),
            row(l10n.attLateMarks, '${s.lateMarks}'),
            if (s.earlyMarks > 0) row(l10n.attEarlyMarks, '${s.earlyMarks}'),
            if (s.halfDays > 0) row(l10n.attHalfDays, '${s.halfDays}'),
            if (s.overtimeMin > 0)
              row(l10n.attOvertime, (s.overtimeMin / 60).toStringAsFixed(1)),
            if (s.leaveDays > 0) row(l10n.attLeaveDays, '${s.leaveDays}'),
            if (s.openDays > 0)
              row(l10n.attOpenDays, '${s.openDays}', ink: colours.wait),
          ],
        ),
      ),
    );
  }
}
