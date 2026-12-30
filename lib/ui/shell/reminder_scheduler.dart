import '../../domain/common/dates.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/auth_state.dart';
import '../../data/demo_stores.dart';
import '../../data/attendance/attendance_repository.dart';
import '../../data/enquiry_repository.dart';
import '../../data/sales_repository.dart';
import '../../data/second_hand_repository.dart';
import '../../data/product_repository.dart';
import '../../data/push/push_messaging.dart';
import '../../data/reminders/phone_reminders.dart';
import '../../data/reminders/reminder_prefs.dart';
import '../../data/service_repository.dart';
import '../../domain/attendance/punch.dart';
import '../../domain/reminders/alarm_page.dart';
import '../../domain/reminders/morning_summary.dart';
import '../../domain/reminders/repair_alarms.dart';
import '../../domain/reminders/team_news.dart';
import '../../domain/service/order_state.dart';
import '../../domain/service/service_order.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';

/// Keeps the phone's reminders in step with the shop's records: a few
/// seconds after a repair or an enquiry changes, the morning summary and the
/// enquiry call-backs are planned again. A tap on a reminder opens its page.
///
/// Draws nothing. Does nothing during a tour (practice data must not set
/// real reminders) or where the app gives it no reminders (tests, the web).
class ReminderScheduler extends StatefulWidget {
  const ReminderScheduler({super.key});

  @override
  State<ReminderScheduler> createState() => _ReminderSchedulerState();
}

class _ReminderSchedulerState extends State<ReminderScheduler> {
  Timer? _soon;
  Timer? _watch;

  /// The alarms whose page was opened already, while they still ring.
  final _shown = <int>{};
  bool _started = false;
  bool _ready = false;
  bool _pushOn = false;
  PushMessaging? _push;

  /// Push from the server, so this phone hears while the app is closed
  /// (functions/). Where there is none (web, tests) this does nothing.
  void _startPush(
    PhoneReminders phone,
    void Function(String route) open,
    String shopId,
    String uid,
  ) {
    final push = _maybe<PushMessaging>();
    if (push == null || _maybe<TourSandbox>()?.active == true) return;
    _pushOn = true;
    _push = push;
    unawaited(
      push.start(
        shopId: shopId,
        uid: uid,
        onOpen: open,
        show: (title, body, route) => phone.showNow(
          PlannedReminder(
            id: 500000 + (title + body).hashCode.abs() % 100000,
            at: DateTime.now(),
            kind: ReminderKind.assigned,
            title: title,
            body: body,
            route: route,
          ),
        ),
      ),
    );
  }

  T? _maybe<T>({bool listen = false}) {
    try {
      return Provider.of<T>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final phone = _maybe<PhoneReminders>();
    final prefs = _maybe<ReminderPrefs>();
    if (phone == null || prefs == null) return;
    // Only once somebody is signed in to a shop: the shell is built for a
    // moment while the sign-in is restored, and the question used to pop up
    // over the login page (and, dismissed there, was never asked again).
    final auth = _maybe<AuthState>(listen: true);
    if (auth == null || auth.loading || !auth.hasShop || auth.user == null) {
      // Signed out: this phone stops hearing that person's push.
      if (_pushOn && auth != null && !auth.loading) {
        _pushOn = false;
        unawaited(_maybe<PushMessaging>()?.stop() ?? Future<void>.value());
      }
      return;
    }
    if (!_started) {
      _started = true;
      final router = GoRouter.of(context);
      // An alarm stands on top of the page that is open, so a half-filled
      // form is still there after it.
      void open(String route) => route.startsWith('$kAlarmPath/')
          ? unawaited(router.push(route))
          : router.go(route);
      unawaited(() async {
        try {
          await phone.init(open);
          _startPush(phone, open, auth.shopId ?? '', auth.user!.uid);
          // Asked when the app opens, not when a repair is started: some
          // phones (Oppo/ColorOS) never show the exact-alarm page when an
          // app opens it in the middle of a job. Notifications are asked
          // again on every start while they are off: a technician with them
          // off never hears a late job. A missed one can be allowed later in
          // Settings › Reminders, which also says where the phone keeps it.
          if (!await phone.enabled()) {
            await prefs.markAsked();
            await phone.askPermission();
          }
          // "Alarms & reminders" (Android 12+) is asked once.
          if (!prefs.exactAsked && !await phone.exactAllowed()) {
            await prefs.markExactAsked();
            await phone.askExactNow();
          }
        } catch (_) {
          return; // No reminders on this phone: the app works without them.
        }
        _ready = true;
        _replanSoon();
        if (!mounted) return;
        _watch = Timer.periodic(
          const Duration(seconds: 2),
          (_) => _openRinging(phone, router),
        );
      }());
    }
  }

  /// Android shows a banner, not the page, while the phone is in use. With
  /// this app on the screen the page opens by itself (owner, 30 Dec 2026).
  Future<void> _openRinging(PhoneReminders phone, GoRouter router) async {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) return;
    if (_maybe<TourSandbox>()?.active ?? false) return;
    if (!(_maybe<AuthState>()?.hasShop ?? false)) return;
    final ids = await phone.ringing();
    if (!mounted) return;
    _shown.retainAll(ids);
    // The page is up already, from the banner or the lock screen.
    if (router.routerDelegate.currentConfiguration.matches.any(
      (m) => m.matchedLocation.startsWith('$kAlarmPath/'),
    )) {
      _shown.addAll(ids);
      return;
    }
    final orders = _maybe<ServiceRepository>()?.orders ?? const [];
    for (final id in ids) {
      if (_shown.contains(id)) continue;
      final route = alarmRouteFor(id, orders);
      if (route == null) continue;
      _shown.add(id);
      unawaited(router.push(route));
      return;
    }
  }

  void _replanSoon() {
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 3), _replan);
  }

  Future<void> _replan() async {
    if (!mounted || !_ready) return;
    final phone = _maybe<PhoneReminders>();
    final prefs = _maybe<ReminderPrefs>();
    final service = _maybe<ServiceRepository>();
    final enquiries = _maybe<EnquiryRepository>();
    if (phone == null || prefs == null) return;
    if (_maybe<TourSandbox>()?.active ?? false) return;
    if ((!prefs.on && !prefs.alarms) || service == null || enquiries == null) {
      await phone.replaceAll(const []);
      return;
    }
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final auth = _maybe<AuthState>();
    final myUid = auth?.user?.uid ?? '';
    final isAdmin = auth?.isAdmin ?? false;
    final now = DateTime.now();
    final at = nextReminderAt(now, prefs.hour, prefs.minute);
    // Staff get their own jobs in the morning; admins the whole shop.
    final summary = morningSummary(
      orders: isAdmin
          ? service.orders
          : service.orders.where(
              (o) => isMyJob(o, myUid: myUid, isAdmin: false),
            ),
      enquiries: enquiries.enquiries,
      day: at,
      products: isAdmin
          ? _maybe<ProductRepository>()?.products ?? const []
          : const [],
    );
    // The server tells this phone about other people's work (push): the
    // phone's own copy marks the same news as seen but stays quiet, so each
    // thing is told once. Only when push is proven live (push_status.dart).
    final quiet = _maybe<PushMessaging>()?.active ?? false;
    final alarms = prefs.alarms && myUid.isNotEmpty
        ? repairAlarms(service.orders, myUid: myUid, isAdmin: isAdmin, now: now)
        : const <RepairAlarm>[];
    if (prefs.alarms && myUid.isNotEmpty && !service.loading) {
      // Whether this phone has looked before is decided once, so the first
      // look never announces a pile of old jobs — and a later one is never
      // taken for a first look (it used to swallow the first real job).
      final seenBefore = prefs.seenAssignments;
      await _announceAssignments(
        phone,
        prefs,
        service.orders,
        myUid,
        l10n,
        locale,
        seenBefore,
        quiet: quiet,
      );
      if (isAdmin) {
        await _announceReadies(
          phone,
          prefs,
          service.orders,
          myUid,
          l10n,
          seenBefore,
          quiet: quiet,
        );
      }
      if (prefs.seenAssignments == null) await prefs.markSeen(const []);
      await _announceTeam(
        phone,
        prefs,
        service.orders,
        myUid,
        isAdmin,
        l10n,
        quiet: quiet,
      );
    }
    final late = prefs.alarms && myUid.isNotEmpty
        ? lateJobsFor(service.orders, myUid: myUid, isAdmin: isAdmin, now: now)
        : const <ServiceOrder>[];
    final planned = <PlannedReminder>[
      // Jobs already late ring again: at the reminder time and at 3 PM
      // each day until they are ready (before, nothing rang once a job was
      // late, or if the phone was off at the promised minute). All of them
      // as one alarm (owner, 30 Dec 2026): five late jobs rang five times.
      if (late.isNotEmpty)
        for (final (i, t) in lateRingTimes(
          now,
          prefs.hour,
          prefs.minute,
        ).indexed)
          PlannedReminder(
            id: lateAlarmId(i),
            at: t,
            kind: ReminderKind.alarm,
            title: late.length == 1
                ? l10n.alarmLateTitle(_device(late.first))
                : l10n.alarmLateCount('${late.length}'),
            body: late.length == 1
                ? _jobLine(late.first)
                : late.take(4).map(_device).join(', '),
            route: alarmRoute(
              late.length == 1 ? late.first.id : kAlarmLate,
              lateAlarmId(i),
            ),
          ),
      for (final a in alarms)
        PlannedReminder(
          id: a.id,
          at: a.at,
          kind: ReminderKind.alarm,
          title: a.kind == RepairAlarmKind.hourBefore
              ? l10n.alarmHourTitle(_device(a.order))
              : l10n.alarmDueTitle(_device(a.order)),
          body: _jobLine(a.order),
          route: alarmRoute(a.order.id, a.id),
        ),
      if (prefs.on && !summary.isEmpty)
        PlannedReminder(
          id: 1,
          at: at,
          title: isAdmin
              ? l10n.reminderMorningTitle
              : l10n.reminderMorningMineTitle,
          body: summaryText(l10n, summary),
          route: summary.route,
        ),
      // Each enquiry due a call back, on its own day at the reminder time.
      if (prefs.on)
        for (final e
            in enquiries.enquiries
                .where((e) => !e.closed && e.followUpAt != null)
                .where((e) => e.followUpAt!.isAfter(now))
                .take(20))
          PlannedReminder(
            id: 100 + e.id.hashCode.abs() % 100000,
            at: DateTime(
              e.followUpAt!.year,
              e.followUpAt!.month,
              e.followUpAt!.day,
              prefs.hour,
              prefs.minute,
            ),
            title: l10n.reminderRingBackTitle(
              e.customerName.trim().isNotEmpty
                  ? e.customerName.trim()
                  : e.customerPhone,
            ),
            body: e.question.trim().isNotEmpty ? e.question.trim() : e.about,
            route: '/enquiries/${e.id}',
          ),
    ];
    await phone.replaceAll(
      planned,
      keep: {
        if (late.isNotEmpty) snoozeId(kAlarmLate),
        if (prefs.alarms)
          for (final o in service.orders)
            if (!isClosed(o.status) &&
                !isReady(o.status) &&
                isMyJob(o, myUid: myUid, isAdmin: isAdmin))
              snoozeId(o.id),
      },
    );
  }

  /// A job given to this person by somebody else, told once, at once.
  Future<void> _announceAssignments(
    PhoneReminders phone,
    ReminderPrefs prefs,
    List<ServiceOrder> orders,
    String myUid,
    AppLocalizations l10n,
    String locale,
    Set<String>? seen, {
    bool quiet = false,
  }) async {
    final fresh = newAssignments(orders, myUid: myUid, seen: seen ?? {});
    if (fresh.isEmpty) return;
    // First look on this phone: what was already given is not news.
    if (seen != null && !quiet) {
      for (final o in fresh.take(5)) {
        final due = o.expectedCompletionAt;
        await phone.showNow(
          PlannedReminder(
            id: 700000 + o.id.hashCode.abs() % 100000,
            at: DateTime.now(),
            kind: ReminderKind.assigned,
            title: l10n.assignedTitle(_device(o)),
            body: due == null
                ? _jobLine(o)
                : l10n.assignedBody(_customer(o), _when(due, locale)),
            route: '/service/${o.id}',
          ),
        );
      }
    }
    await prefs.markSeen(fresh.map(assignmentKey));
  }

  /// A job somebody else made Ready: the owner's phone says so once, so
  /// the customer can be called.
  Future<void> _announceReadies(
    PhoneReminders phone,
    ReminderPrefs prefs,
    List<ServiceOrder> orders,
    String myUid,
    AppLocalizations l10n,
    Set<String>? seen, {
    bool quiet = false,
  }) async {
    final fresh = newReadies(orders, myUid: myUid, seen: seen ?? {});
    if (fresh.isEmpty) return;
    if (seen != null && !quiet) {
      for (final r in fresh.take(5)) {
        await phone.showNow(
          PlannedReminder(
            id: 800000 + r.order.id.hashCode.abs() % 100000,
            at: DateTime.now(),
            kind: ReminderKind.assigned,
            title: l10n.readyTitle(_device(r.order)),
            body: l10n.readyBody(_customer(r.order), r.by),
            route: '/service/${r.order.id}',
          ),
        );
      }
    }
    await prefs.markSeen(fresh.map((r) => r.key));
  }

  /// What other people did, told once, at once (team_news.dart): an owner
  /// hears about new repairs, bought phones, bills and punch requests;
  /// anybody hears their own punch request answered.
  Future<void> _announceTeam(
    PhoneReminders phone,
    ReminderPrefs prefs,
    List<ServiceOrder> orders,
    String myUid,
    bool isAdmin,
    AppLocalizations l10n, {
    bool quiet = false,
  }) async {
    final since = await prefs.startNews();
    final seen = prefs.seenAssignments ?? <String>{};
    final requests =
        _maybe<AttendanceRepository>()?.requests ?? const <PunchRequest>[];
    final news = [
      if (isAdmin)
        ...newsForOwner(
          orders: orders,
          devices: _maybe<SecondHandRepository>()?.devices ?? const [],
          sales: _maybe<SalesRepository>()?.sales ?? const [],
          requests: requests,
          myUid: myUid,
          seen: seen,
          since: since,
        ),
      ...newsForRequester(
        requests: requests,
        myUid: myUid,
        seen: seen,
        since: since,
      ),
      // Owner and staff alike: a phone came in that a customer asked for.
      ...newsForMatches(
        enquiries: _maybe<EnquiryRepository>()?.enquiries ?? const [],
        devices: _maybe<SecondHandRepository>()?.devices ?? const [],
        seen: seen,
        since: since,
        now: DateTime.now(),
      ),
    ];
    if (news.isEmpty) return;
    for (final n in quiet ? const <TeamNews>[] : news.take(6)) {
      final (title, body) = teamNewsText(l10n, n);
      await phone.showNow(
        PlannedReminder(
          id: 600000 + n.key.hashCode.abs() % 100000,
          at: DateTime.now(),
          kind: ReminderKind.assigned,
          title: title,
          body: body,
          route: n.route,
        ),
      );
    }
    await prefs.markSeen(news.map((n) => n.key));
  }

  static String _device(ServiceOrder o) =>
      o.device.isEmpty ? o.orderNumber : o.device;

  static String _customer(ServiceOrder o) => o.customerName.trim().isNotEmpty
      ? o.customerName.trim()
      : o.customerPhone;

  /// "Ramesh K · Not charging, Display".
  static String _jobLine(ServiceOrder o) => [
    _customer(o),
    if (o.complaints.isNotEmpty) o.complaints.join(', '),
  ].where((p) => p.isNotEmpty).join(' · ');

  // The app's one date style (report 2 #19).
  static String _when(DateTime d, String locale) => formatDayTime(d);

  @override
  void dispose() {
    _soon?.cancel();
    _watch?.cancel();
    // The shell goes when somebody signs out: their phone leaves the list.
    if (_pushOn) unawaited(_push?.stop() ?? Future<void>.value());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listened to, so any change to them plans the reminders again.
    _maybe<ServiceRepository>(listen: true);
    _maybe<EnquiryRepository>(listen: true);
    _maybe<ProductRepository>(listen: true);
    _maybe<SecondHandRepository>(listen: true);
    _maybe<SalesRepository>(listen: true);
    _maybe<AttendanceRepository>(listen: true);
    _maybe<ReminderPrefs>(listen: true);
    _maybe<AuthState>(listen: true);
    _maybe<PushMessaging>(listen: true);
    if (_ready) _replanSoon();
    return const SizedBox.shrink();
  }
}

/// The words of one piece of team news.
(String, String) teamNewsText(AppLocalizations l10n, TeamNews n) {
  final by = n.by.trim().isEmpty ? l10n.someone : n.by.trim();
  return switch (n.kind) {
    TeamNewsKind.repair => (
      l10n.newsRepairTitle(n.subject),
      l10n.newsRepairBody(n.detail, by),
    ),
    TeamNewsKind.handset => (
      l10n.newsHandsetTitle(n.subject),
      n.detail.isEmpty
          ? l10n.newsHandsetBodyNoSeller(by)
          : l10n.newsHandsetBody(n.detail, by),
    ),
    TeamNewsKind.bill => (
      l10n.newsBillTitle(n.subject),
      l10n.newsBillBody(n.detail, by),
    ),
    TeamNewsKind.punchRequest => (
      l10n.newsRequestTitle(by),
      l10n.newsRequestBody,
    ),
    TeamNewsKind.requestApproved => (
      l10n.newsRequestApproved,
      l10n.newsRequestAnswerBody,
    ),
    TeamNewsKind.requestRefused => (
      l10n.newsRequestRefused,
      l10n.newsRequestAnswerBody,
    ),
    TeamNewsKind.enquiryMatch => (
      l10n.newsMatchTitle(n.subject),
      l10n.newsMatchBody(n.detail, n.asked),
    ),
    TeamNewsKind.enquiryMaybe => (
      l10n.newsMaybeTitle(n.subject),
      l10n.newsMaybeBody(n.detail, n.asked),
    ),
  };
}

/// "2 due today · 1 late · 3 ready to hand back · 2 to ring back".
String summaryText(AppLocalizations l10n, MorningSummary s) => [
  if (s.dueToday > 0) l10n.reminderDue(s.dueToday),
  if (s.late > 0) l10n.reminderLate(s.late),
  if (s.ready > 0) l10n.reminderReady(s.ready),
  if (s.ringBack > 0) l10n.reminderRingBack(s.ringBack),
  if (s.reorder > 0) l10n.reminderReorder(s.reorder),
].join(' · ');
