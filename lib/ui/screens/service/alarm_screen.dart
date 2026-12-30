import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../data/reminders/alarm_link.dart';
import '../../../data/reminders/phone_reminders.dart';
import '../../../data/service_repository.dart';
import '../../../domain/common/contact_links.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/reminders/alarm_page.dart';
import '../../../domain/reminders/repair_alarms.dart';
import '../../../domain/service/order_state.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../theme/green_white.dart';
import '../../widgets/contact_buttons.dart';
import 'service_detail_screen.dart' show markRepairReady;

/// THE REPAIR ALARM, FULL SCREEN (look N2, owner, 30 Dec 2026)
///
/// Opened by the alarm's notification, over the lock screen when the phone
/// is locked. It keeps ringing until something here is tapped. Buttons that
/// lead into the shop's pages ask for the phone to be unlocked first.
class AlarmScreen extends StatefulWidget {
  const AlarmScreen({super.key, required this.what, this.notificationId});

  /// A repair's id, [kAlarmLate] or [kAlarmTest].
  final String what;

  /// The notification that rings, to stop it.
  final int? notificationId;

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  static const _link = AlarmLink();
  Timer? _tick;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  T? _maybe<T>({bool listen = false}) {
    try {
      return Provider.of<T>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _silence() async {
    final id = widget.notificationId;
    if (id != null) await _maybe<PhoneReminders>()?.stop(id);
  }

  void _close() {
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dashboard');
    }
  }

  /// Runs once however often a button is tapped.
  Future<void> _once(Future<void> Function() job) async {
    if (_busy) return;
    _busy = true;
    try {
      await job();
    } finally {
      _busy = false;
    }
  }

  Future<void> _stop() => _once(() async {
    await _silence();
    await _link.leave();
    _close();
  });

  Future<void> _later(String title, String body) => _once(() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    await _silence();
    final id = snoozeId(widget.what);
    final set =
        await _maybe<PhoneReminders>()?.ringAgain(
          PlannedReminder(
            id: id,
            at: DateTime.now().add(const Duration(minutes: 10)),
            kind: ReminderKind.alarm,
            title: title,
            body: body,
            route: alarmRoute(widget.what, id),
          ),
        ) ??
        false;
    messenger.showSnackBar(
      SnackBar(content: Text(set ? l10n.alarmAgainSet : l10n.alarmAgainFail)),
    );
    // Not set: the page stays, so the job is not forgotten.
    if (!set) return;
    await _link.leave();
    _close();
  });

  Future<void> _open(String route) => _once(() async {
    await _silence();
    if (!await _link.leave(unlock: true) || !mounted) return;
    context.go(route);
  });

  Future<void> _call(ServiceOrder o) => _once(() async {
    await _silence();
    if (!await _link.leave(unlock: true) || !mounted) return;
    await openContactLink(context, callUri(o.customerPhone));
  });

  Future<void> _readyNow(ServiceOrder o) => _once(() async {
    await _silence();
    if (!await _link.leave(unlock: true) || !mounted) return;
    final repo = context.read<ServiceRepository>();
    await markRepairReady(
      context,
      o,
      isAdmin: context.read<AuthState>().isAdmin,
    );
    if (!mounted) return;
    // Left at the price question: the alarm page is still here.
    final now = repo.orders.where((x) => x.id == o.id).firstOrNull;
    if (now != null && isReady(now.status)) context.go('/service/${o.id}');
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final service = _maybe<ServiceRepository>(listen: true);
    final auth = _maybe<AuthState>(listen: true);
    final now = DateTime.now();
    final orders = service?.orders ?? const <ServiceOrder>[];
    final Widget body;
    if (widget.what == kAlarmTest) {
      body = _Face(
        big: '15',
        small: l10n.alarmMinutesLeft,
        title: l10n.notifTestAlarmTitle,
        lines: [l10n.notifTestAlarmBody],
        buttons: const [],
        onStop: _stop,
      );
    } else if (widget.what == kAlarmLate) {
      final late = lateJobsFor(
        orders,
        myUid: auth?.user?.uid ?? '',
        isAdmin: auth?.isAdmin ?? false,
        now: now,
      );
      final title = l10n.alarmLateCount('${late.length}');
      final names = late.take(4).map(alarmDevice).join(', ');
      body = late.isEmpty
          ? _gone(service)
          : _Face(
              big: '${late.length}',
              small: l10n.alarmJobsLate,
              late: true,
              title: names,
              lines: const [],
              buttons: [
                _Big(
                  key: const Key('alarm-see-late'),
                  icon: SolarIconsOutline.listCheckMinimalistic,
                  label: l10n.alarmSeeThem,
                  main: true,
                  onTap: () => _open('/service?tab=Overdue'),
                ),
                _Big(
                  key: const Key('alarm-later'),
                  icon: SolarIconsOutline.clockCircle,
                  label: l10n.alarmTenMinutes,
                  onTap: () => _later(title, names),
                ),
              ],
              onStop: _stop,
            );
    } else {
      final o = orders.where((x) => x.id == widget.what).firstOrNull;
      final due = o?.expectedCompletionAt;
      if (o == null || due == null || isClosed(o.status) || isReady(o.status)) {
        body = _gone(service, order: o);
      } else {
        final (kind, n) = alarmTime(due, now);
        final (big, small) = alarmTimeWords(l10n, kind, n);
        body = _Face(
          big: big,
          small: small,
          late: switch (kind) {
            AlarmTimeKind.minutesLate ||
            AlarmTimeKind.hoursLate ||
            AlarmTimeKind.daysLate => true,
            _ => false,
          },
          title: alarmDevice(o),
          lines: [
            alarmJobLine(o),
            l10n.alarmJobDue(o.orderNumber, formatDayTime(due)),
          ],
          buttons: [
            _Big(
              key: const Key('alarm-ready'),
              icon: SolarIconsOutline.checkCircle,
              label: l10n.alarmItIsReady,
              main: true,
              onTap: () => _readyNow(o),
            ),
            _Big(
              key: const Key('alarm-later'),
              icon: SolarIconsOutline.clockCircle,
              label: l10n.alarmTenMinutes,
              onTap: () => _later(
                due.isAfter(now)
                    ? l10n.alarmDueAt(alarmDevice(o), formatTime12(due))
                    : l10n.alarmLateTitle(alarmDevice(o)),
                alarmJobLine(o),
              ),
            ),
            if (callUri(o.customerPhone) != null)
              _Big(
                key: const Key('alarm-call'),
                icon: SolarIconsOutline.phoneCalling,
                label: l10n.alarmCallCustomer,
                onTap: () => _call(o),
              ),
          ],
          onStop: _stop,
        );
      }
    }
    return PopScope(
      canPop: false,
      // The phone's Back is Stop the sound.
      onPopInvokedWithResult: (gone, _) {
        if (!gone) _stop();
      },
      child: Scaffold(
        key: const Key('alarm-screen'),
        backgroundColor: GreenWhite.night,
        body: SafeArea(child: body),
      ),
    );
  }

  /// Nothing to ring for: still being read, or done already.
  Widget _gone(ServiceRepository? service, {ServiceOrder? order}) {
    final l10n = context.l10n;
    return _Face(
      big: '',
      small: '',
      title: order == null ? l10n.alarmTitle : alarmDevice(order),
      lines: [
        if (order != null || !(service?.loading ?? false)) l10n.alarmDone,
      ],
      buttons: const [],
      onStop: _stop,
    );
  }
}

String alarmDevice(ServiceOrder o) =>
    o.device.isEmpty ? o.orderNumber : o.device;

/// "Ramesh K · Not charging, Display".
String alarmJobLine(ServiceOrder o) => [
  o.customerName.trim().isNotEmpty ? o.customerName.trim() : o.customerPhone,
  if (o.complaints.isNotEmpty) o.complaints.join(', '),
].where((p) => p.isNotEmpty).join(' · ');

(String, String) alarmTimeWords(
  AppLocalizations l10n,
  AlarmTimeKind kind,
  int n,
) => switch (kind) {
  AlarmTimeKind.minutesLeft => ('$n', l10n.alarmMinutesLeft),
  AlarmTimeKind.hoursLeft => ('$n', l10n.alarmHoursLeft),
  AlarmTimeKind.now => (l10n.alarmNow, l10n.alarmNowDue),
  AlarmTimeKind.minutesLate => ('$n', l10n.alarmMinutesLate),
  AlarmTimeKind.hoursLate => ('$n', l10n.alarmHoursLate),
  AlarmTimeKind.daysLate => ('$n', l10n.alarmDaysLate),
};

class _Face extends StatelessWidget {
  const _Face({
    required this.big,
    required this.small,
    required this.title,
    required this.lines,
    required this.buttons,
    required this.onStop,
    this.late = false,
  });

  final String big;
  final String small;
  final String title;
  final List<String> lines;
  final List<Widget> buttons;
  final VoidCallback onStop;
  final bool late;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ring = late ? const Color(0xFFF87171) : GreenWhite.green;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight - 44),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(SolarIconsBold.bellBing, size: 20, color: ring),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.alarmTitle,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ring,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (big.isNotEmpty) ...[
                    const SizedBox(height: 26),
                    Container(
                      width: 176,
                      height: 176,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: ring, width: 10),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          children: [
                            Text(
                              big,
                              style: const TextStyle(
                                fontSize: 54,
                                height: 1.1,
                                fontWeight: FontWeight.w700,
                                color: GreenWhite.onNight,
                              ),
                            ),
                            Text(
                              small,
                              style: const TextStyle(
                                fontSize: 15,
                                color: GreenWhite.onNightMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    title,
                    key: const Key('alarm-title'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 25,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: GreenWhite.onNight,
                    ),
                  ),
                  for (final l in lines) ...[
                    const SizedBox(height: 6),
                    Text(
                      l,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        color: GreenWhite.onNightMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                ],
              ),
              Column(
                children: [
                  if (buttons.isNotEmpty) buttons.first,
                  if (buttons.length > 1) ...[
                    const SizedBox(height: 10),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, b) in buttons.skip(1).indexed) ...[
                            if (i > 0) const SizedBox(width: 10),
                            Expanded(child: b),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  _Big(
                    key: const Key('alarm-stop'),
                    icon: SolarIconsOutline.volumeCross,
                    label: l10n.alarmStop,
                    onTap: onStop,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Big extends StatelessWidget {
  const _Big({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.main = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool main;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: main ? GreenWhite.green : GreenWhite.nightRaised,
      foregroundColor: GreenWhite.onNight,
      minimumSize: const Size.fromHeight(58),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
    onPressed: onTap,
    icon: Icon(icon, size: 21),
    label: Text(label, textAlign: TextAlign.center),
  );
}
