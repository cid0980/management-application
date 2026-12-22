import '../../widgets/rise_in.dart';
import '../../widgets/person_label.dart';
import '../../../domain/common/dates.dart';

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../l10n/value_labels.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/service_repository.dart';
import '../../../domain/labels/intake_prefill.dart';
import '../../../domain/service/order_list.dart';
import '../../../domain/service/order_state.dart';
import '../../../domain/service/service_order.dart';
import 'repair_drafts.dart';
import 'service_form_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/display_labels.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shop_ui.dart';
import '../../../domain/dashboard/board.dart' show daysLate;
import '../../theme/app_theme.dart';
import '../../../domain/common/money.dart';

import '../../widgets/loading.dart';
import '../../widgets/field_help.dart';
import '../../widgets/tab_header.dart';
import '../../theme/forest.dart';
import '../../theme/green_white.dart';

import '../../widgets/contact_buttons.dart';
import 'service_detail_screen.dart' show serviceCustomerMessage;

/// THE SERVICE LIST
///
/// Nine tabs, and the first three are the ones that matter: what is in the
/// shop, what is promised today, what is already late. The rest are for
/// looking something up.
///
/// The tabs read the DERIVED state, not the raw status, which is the rule the
/// old list got wrong: a job completed last month was showing red because its
/// promised date had passed. Closed beats overdue.
class ServiceListScreen extends StatefulWidget {
  const ServiceListScreen({super.key, this.initialTab});

  /// A tab name from `kTabs` to open on, e.g. from a Home tile. Anything
  /// else, or nothing, opens on Open.
  final String? initialTab;

  @override
  State<ServiceListScreen> createState() => _ServiceListScreenState();
}

class _ServiceListScreenState extends State<ServiceListScreen> {
  late String _tab = _tabFrom(
    widget.initialTab ?? SearchMemory.filterName('repairs'),
  );

  static String _tabFrom(String? name) =>
      name != null && (kTabs.contains(name) || name == kMineTab)
      ? name
      : 'Open';

  @override
  void didUpdateWidget(ServiceListScreen old) {
    super.didUpdateWidget(old);
    // Tapping a different Home tile while this list is already open.
    if (widget.initialTab != old.initialTab && widget.initialTab != null) {
      _tab = _tabFrom(widget.initialTab);
    }
  }

  String _query = SearchMemory.read('repairs');

  /// Jobs outside the loaded list (open jobs and the last 90 days), asked
  /// of the server for a phone or job number: what was asked, what came
  /// back (null while asking), and whether it failed.
  String? _olderFor;
  List<ServiceOrder>? _older;
  bool _olderFailed = false;

  Future<void> _searchOlder(ServiceRepository repo, String query) async {
    final term = olderSearchTerm(query);
    setState(() {
      _olderFor = term;
      _older = null;
      _olderFailed = false;
    });
    try {
      final found = await repo.fetchOlder(phone: term, number: term);
      if (!mounted || _olderFor != term) return;
      setState(() => _older = found);
    } catch (_) {
      if (!mounted || _olderFor != term) return;
      setState(() => _olderFailed = true);
    }
  }

  /// A scan that lands here with an IMEI on the route opens the intake form
  /// straight away, prefilled.
  ///
  /// Done once, after the first frame: the sheet needs a built context, and
  /// re-opening it on every rebuild would trap someone behind a form they had
  /// just closed. The query parameters stay on the route so the link can be
  /// bookmarked or sent on, which is why this guards on a flag rather than
  /// clearing them.
  bool _openedFromScan = false;

  void _maybeOpenFromScan() {
    if (_openedFromScan) return;
    // maybeOf, not of: the prefill is a convenience and must not be
    // load-bearing. This screen has to render with no router above it at all.
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    final prefill = IntakePrefill.fromQuery(
      router.routerDelegate.currentConfiguration.uri.queryParameters,
    );
    if (prefill.isEmpty) return;
    _openedFromScan = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) openServiceSheet(context, prefill: prefill);
    });
  }

  @override
  Widget build(BuildContext context) {
    _maybeOpenFromScan();
    final repo = context.watch<ServiceRepository>();
    final l10n = context.l10n;

    // Read once per build, so every tab, count and row in this frame agrees
    // about what time it is.
    final now = DateTime.now();
    final all = repo.orders;
    final myUid = context.read<AuthState>().user?.uid;
    final counts = orderTabCounts(all, query: _query, now: now, myUid: myUid);
    // A search looks through every job, finished ones too: it said "No
    // match" for a job sitting in Completed while Open was selected.
    final rows = orderRows(
      all,
      tab: _query.trim().isEmpty ? _tab : 'All',
      query: _query,
      now: now,
      myUid: myUid,
    );
    // My jobs right after Open: a technician's own list, soonest first.
    // All first in every filter bar (owner, 2026-12-12); Open still opens.
    final tabs = [
      'All',
      kTabs.first,
      kMineTab,
      ...kTabs.skip(1).where((t) => t != 'All'),
    ];
    String tabLabel(String t) =>
        t == kMineTab ? l10n.tabMyJobs : serviceStatusLabel(context, t);
    // The chips use shorter names, so more of them fit across (the design).
    String chipLabel(String t) => switch (t) {
      'Overdue' => l10n.chipLate,
      'Ready' => l10n.chipReady,
      'Awaiting Customer Approval' => l10n.chipWaitingOk,
      'Parts Awaiting' => l10n.chipPartsAwaiting,
      _ => tabLabel(t),
    };
    // The header line counts every job, whatever is typed in the search.
    final whole = orderTabCounts(all, now: now, myUid: myUid);

    // A phone or job number can be looked for among older jobs too, which
    // the list does not hold (it keeps open jobs and the last 90 days).
    final asked = _olderFor != null && _olderFor == olderSearchTerm(_query);
    final offerOlder =
        repo.liveSince != null && worthSearchingOlder(_query) && !asked;
    final shown = {for (final o in rows) o.id};
    final older = [
      if (asked)
        for (final o in _older ?? const <ServiceOrder>[])
          if (!shown.contains(o.id)) o,
    ];

    final Widget body;
    if (repo.error != null) {
      body = ErrorState(
        title: l10n.serviceOrdersCouldNotLoad,
        detail: repo.error!,
        onRetry: repo.load,
      );
    } else if (repo.loading && all.isEmpty) {
      body = LoadingWords(first: context.l10n.loadingRepairs);
    } else {
      body = FadeIn(
        child: ListView(
          // The page runs on under the floating dock.
          padding: EdgeInsets.fromLTRB(
            16,
            14,
            16,
            MediaQuery.paddingOf(context).bottom + 120,
          ),
          children: riseEach([
            ChipsWithHelp(
              help: HelpButton(
                key: const Key('repairs-tabs-help'),
                title: l10n.helpRepairTabsTitle,
                body: l10n.helpRepairTabs,
                icon: SolarIconsOutline.infoCircle,
              ),
              chips: ChipRow(
                key: const Key('repairs-tabs'),
                greenWhite: true,
                children: [
                  for (final tab in tabs)
                    CountChip(
                      key: Key('service-tab-$tab'),
                      greenWhite: true,
                      label: chipLabel(tab),
                      count: counts[tab],
                      selected: _tab == tab,
                      onTap: () => setState(() {
                        SearchMemory.keepFilter('repairs', tab);
                        _tab = tab;
                      }),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const RepairDraftsLine(),
            if (rows.isEmpty)
              EmptyState(
                icon: _query.isEmpty
                    ? SolarIconsOutline.sledgehammer
                    : SolarIconsOutline.magnifier,
                title: _query.isEmpty
                    ? l10n.nothingInTab(tabLabel(_tab))
                    : l10n.noMatchFor(_query),
              )
            else
              for (final (i, o) in rows.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                SwipeToContact(
                  id: o.id,
                  phone: o.customerPhone,
                  outline: GreenWhite.line,
                  message: () => serviceCustomerMessage(context, o),
                  child: _OrderRow(order: o, now: now),
                ),
              ],
            if (offerOlder) ...[
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  key: const Key('repairs-search-older'),
                  onPressed: () => _searchOlder(repo, _query),
                  icon: const Icon(SolarIconsOutline.history),
                  label: Text(l10n.repairsSearchOlder),
                ),
              ),
            ],
            if (asked) ...[
              const SizedBox(height: 14),
              if (_olderFailed)
                Text(
                  l10n.outsideLabourOlderNotLoaded,
                  key: const Key('repairs-older-failed'),
                )
              else if (_older == null)
                Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(l10n.loadingOlder)),
                  ],
                )
              else if (older.isEmpty)
                Text(
                  l10n.repairsNoOlderJobs,
                  key: const Key('repairs-older-none'),
                )
              else ...[
                Text(
                  l10n.repairsOlderJobs,
                  key: const Key('repairs-older-title'),
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                for (final o in older) ...[
                  const SizedBox(height: 8),
                  SwipeToContact(
                    id: o.id,
                    phone: o.customerPhone,
                    outline: GreenWhite.line,
                    message: () => serviceCustomerMessage(context, o),
                    child: _OrderRow(order: o, now: now),
                  ),
                ],
              ],
            ],
          ]),
        ),
      );
    }

    final late = whole['Overdue'] ?? 0;
    final dueToday = whole['Due Today'] ?? 0;
    // Green and white, as Mobiles (the owner's pick D, 2026-12-15).
    return Scaffold(
      backgroundColor: GreenWhite.page,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabHeader(
            title: l10n.tabRepairs,
            look: TabHeaderLook.greenWhite,
            location: '/service',
            fieldKey: const Key('service-search'),
            memoryKey: 'repairs',
            hint: l10n.searchServiceOrders,
            onChanged: (v) => setState(() => _query = v),
            summaryKey: const Key('repairs-summary'),
            summary: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: l10n.tabHeaderOpen(whole['Open'] ?? 0)),
                  if (late > 0) ...[
                    const TextSpan(text: ' · '),
                    headerFigure(
                      l10n.tabHeaderLate(late),
                      color: GreenWhite.lossInk,
                    ),
                  ],
                  if (dueToday > 0) ...[
                    const TextSpan(text: ' · '),
                    headerFigure(
                      l10n.tabHeaderDueToday(dueToday),
                      color: GreenWhite.waitInk,
                    ),
                  ],
                ],
              ),
            ),
            // New repair is the + above the bottom bar (see ActionDial).
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// One job as a card: job number and where it is, the phone, the fault, the
/// customer; on the right what it costs, when it is due, and a call button.
class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order, required this.now});

  final ServiceOrder order;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final c = context.shopColors;
    final lifecycle = order.lifecycleAt(now);
    final ready = isReady(order.status);
    // The raw status is shown, coloured by the derived state: the tabs read
    // the derived state, but the person working the bench needs the actual
    // step, and an unrecognised one has to show as itself.
    // Board Repairs-page-A: the pill takes its colour from the job's own
    // step (blue at work, amber held up, green ready); lateness has its own
    // red pill beside it.
    final (Color fg, Color soft) = switch (order.status) {
      _ when lifecycle == OrderLifecycle.closed => (c.done, c.doneSoft),
      _ when ready => (Forest.readyInk, Forest.readyBg),
      'Parts Awaiting' || 'Awaiting Customer Approval' => (c.wait, c.waitSoft),
      _ => (const Color(0xFF1E3A8A), c.infoSoft),
    };
    // A phone returned unrepaired shows only what was kept, not the quote.
    final price = billCharge(order);
    final due = order.expectedCompletionAt;
    // A job the advance already covers says Paid (as on Home).
    final paidUp = price > 0 && order.toCollect <= 0 && order.advancePaid > 0;
    final secondary = const TextStyle(fontSize: 13, color: GreenWhite.inkMuted);
    final small = secondary.copyWith(fontSize: 12);
    final dueLabel = order.closed && order.completedAt != null
        ? l10n.rowHandedBack(formatDay(order.completedAt!))
        : due == null
        ? null
        : isSameDay(due, now)
        ? l10n.rowTodayAt(formatTime12(due))
        : l10n.rowDue(formatDay(due));
    final late = lifecycle == OrderLifecycle.overdue;

    return Material(
      key: Key('order-${order.id}'),
      color: GreenWhite.surface,
      // Square: the swipe around it gives the card its round corners, so
      // the colour slides out of the same card (owner, 2026-12-09).
      // The board's line height (Inter's own), not Material's roomier one.
      textStyle: theme.textTheme.bodyMedium?.copyWith(height: 1.21),
      child: InkWell(
        onTap: () => context.go('/service/${order.id}'),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Four lines, each on one row (owner, 2026-12-09):
                        // job no. and status / phone / problem / customer and
                        // technician. A row too long shrinks a little rather
                        // than wrap or lose words.
                        _OneLine(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (order.orderNumber.isNotEmpty) ...[
                                Text(
                                  order.orderNumber,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: GreenWhite.inkMuted,
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                              // A bound for the pill's own Flexible text.
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 400,
                                ),
                                child: StatusPill(
                                  serviceStatusLabel(context, order.status),
                                  color: fg,
                                  soft: soft,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          order.device.isEmpty ? order.title : order.device,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          order.complaints.isEmpty
                              ? l10n.noComplaintRecorded
                              : order.complaints
                                    .map((c) => shopValue(context, c))
                                    .join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: secondary,
                        ),
                        const SizedBox(height: 3),
                        // The customer, then who is on the job after a small
                        // person mark (the board).
                        _OneLine(
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: [
                                    if (order.customerName.isNotEmpty)
                                      order.customerName,
                                    if (order.customerPhone.isNotEmpty)
                                      spacedPhone(order.customerPhone),
                                  ].join(' · '),
                                ),
                                if (order.workedBy.isNotEmpty) ...[
                                  if (order.customerName.isNotEmpty ||
                                      order.customerPhone.isNotEmpty)
                                    const TextSpan(text: ' · '),
                                  const WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding: EdgeInsets.only(right: 4),
                                      child: Icon(
                                        SolarIconsOutline.user,
                                        size: 13,
                                        color: GreenWhite.inkMuted,
                                      ),
                                    ),
                                  ),
                                  TextSpan(
                                    text: order.outsideOnly
                                        ? context.l10n.technicianOutside(
                                            order.workedBy,
                                          )
                                        : personLabel(
                                            context,
                                            order.technician,
                                          ),
                                  ),
                                ],
                              ],
                            ),
                            maxLines: 1,
                            style: small,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  // At most 120 wide, so "Due 03/12/2026" in Tamil cannot squeeze
                  // the status pill out of its row (overflow sweep).
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (paidUp)
                          StatusPill(
                            l10n.paid,
                            color: Forest.readyInk,
                            soft: Forest.readyBg,
                          )
                        else if (price > 0)
                          Text(
                            rupees(price),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        if (dueLabel != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            dueLabel,
                            textAlign: TextAlign.end,
                            style: small.copyWith(
                              color: late ? c.stop : null,
                              fontWeight: late ? FontWeight.w600 : null,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Board Repairs-page-A: a grip, not a button. Swipe right to
                  // call, left for WhatsApp (owner, 2026-12-09: B).
                  const SizedBox(width: 10),
                  Container(
                    key: Key('order-grip-${order.id}'),
                    width: 5,
                    height: 22,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5DBD3),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),
            // Late sits as a tag in the card's own top-right corner (owner,
            // 2026-12-09); price and date are centred, so it never covers them.
            if (late)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  key: Key('order-late-${order.id}'),
                  padding: const EdgeInsets.fromLTRB(10, 4, 12, 4),
                  decoration: BoxDecoration(
                    color: c.stopSoft,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(10),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        SolarIconsOutline.clockCircle,
                        size: 12,
                        color: c.stop,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.homeDaysLate(daysLate(order, now)),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: c.stop,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One row that never wraps: shrinks a little to fit instead.
class _OneLine extends StatelessWidget {
  const _OneLine(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: child,
  );
}

/// "98410 23456": an Indian mobile in two fives, as the board writes it.
/// Anything else is shown as typed.
String spacedPhone(String phone) {
  final p = phone.trim();
  final m = RegExp(r'^(\+91[ -]?)?(\d{5})(\d{5})$').firstMatch(p);
  if (m == null) return p;
  return '${m.group(1) == null ? '' : '+91 '}${m.group(2)} ${m.group(3)}';
}
