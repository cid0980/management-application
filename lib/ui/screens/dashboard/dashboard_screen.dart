import '../../widgets/person_label.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../attendance/attendance_screens.dart' show PunchCard;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import 'swipe_contact_row.dart';

import '../../../app/auth_state.dart';
import '../../../data/customer_repository.dart';
import '../../../data/enquiry_repository.dart';
import '../../../data/product_repository.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../domain/inventory/seller_dues.dart';
import '../../../data/supplier_repository.dart';
import '../../../domain/suppliers/supplier_purchase.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/dashboard/board.dart';
import '../../../domain/reports/sales_breakdown.dart';
import '../../../domain/reports/shop_report.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/app_localizations.dart';
import '../../../data/expense_repository.dart';
import '../../../domain/expenses/expense.dart';
import '../../../l10n/l10n.dart';
import '../../theme/forest.dart';
import '../../widgets/shop_ui.dart' show groupsByCount;
import '../../../domain/sales/due_payments.dart';
import '../../../domain/service/repair_dues.dart';
import '../../../l10n/value_labels.dart';
import '../enquiries/enquiry_form_sheet.dart';
import '../sales/sale_form_sheet.dart';
import '../second_hand/second_hand_form_sheet.dart';
import '../service/service_form_sheet.dart';
import '../../../app/nav.dart';
import '../../tour/app_tour.dart';

/// HOME
///
/// The owner's 2026-12-07 redesign (Forest & Lime, polished): a forest top
/// with the shop, the search box and today's sales; then, on the light page,
/// attendance, the repairs that need somebody now (late, due today), the
/// phones ready for pickup and the people to ring back today — swipe a row
/// right to call, left for WhatsApp — and one card of everything else on the
/// board. The four counter jobs live in the + in the middle of the dock.
///
/// **A count that could not be read says so.** It does not show a zero, and
/// it does not vanish — see `board.dart`, where that rule lives and is tested.
/// This file only draws what it is handed.
///
/// **Every count lands on the list it counts.**
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  /// The eye on the till card: amounts shown as dots, for a counter a
  /// customer can see.
  bool _hideMoney = false;

  /// Home's sales card turned over to this month (staff: today's work).
  bool _month = false;

  /// How many job cards Home shows before "see all" takes over.
  static const _cards = 5;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final orders = context.watch<ServiceRepository>();
    final sales = context.watch<SalesRepository>();
    final products = context.watch<ProductRepository>();
    final customers = context.watch<CustomerRepository>();
    final enquiries = context.watch<EnquiryRepository>();

    final now = DateTime.now();
    final board = buildBoard(
      orders: AreaState(
        items: orders.orders,
        loading: orders.loading,
        error: orders.error,
        what: 'service orders',
      ),
      sales: AreaState(
        items: sales.sales,
        loading: sales.loading,
        error: sales.error,
        what: 'sales',
      ),
      products: AreaState(
        items: products.products,
        loading: products.loading,
        error: products.error,
        what: 'products',
      ),
      customers: AreaState(
        items: customers.customers,
        loading: customers.loading,
        error: customers.error,
        what: 'customers',
      ),
      enquiries: AreaState(
        items: enquiries.enquiries,
        loading: enquiries.loading,
        error: enquiries.error,
        what: 'enquiries',
      ),
      isAdmin: auth.isAdmin,
      now: now,
    );
    final l10n = context.l10n;
    final queues = benchQueues(orders.orders, now: now);
    final split = sales.error == null
        ? paymentSplit(sales.sales, DateRange.day(now), orders: orders.orders)
        : null;

    // The board's other rows. Money (dues) only for those who may see it;
    // stock and drafts only when there is something in them.
    final dues = board.tiles.containsKey(BoardTile.duePayments)
        ? dueAccounts(sales.sales)
        : null;
    // And repairs handed back with part unpaid: owed on the same row.
    final repairDues = dues == null
        ? const <RepairDueAccount>[]
        : repairDueAccounts(orders.orders);
    // What the shop still owes sellers for part-paid phones: the owner's
    // money, and only when there is some.
    final sellerOwed = auth.isAdmin
        ? _sellerDues(context)
        : const <SellerDue>[];
    // And what it owes its suppliers for stock bought on credit.
    final supplierOwed = auth.isAdmin
        ? _supplierDues(context)
        : const <SupplierBalance>[];
    // Each model once, the most asked-for first.
    final asked = groupsByCount([
      for (final e in enquiries.enquiries)
        if (!e.closed) '${e.brand} ${e.model}'.trim(),
    ]);
    final extra = [
      for (final tile in const [BoardTile.lowStock, BoardTile.pendingBills])
        if (board.tiles.containsKey(tile) &&
            (board.tile(tile).unavailable != null ||
                (board.tile(tile).value ?? 0) > 0))
          tile,
    ];
    // People to ring back today (or already overdue), the earliest first.
    final endOfDay = DateTime(now.year, now.month, now.day + 1);
    final callBacks = [
      for (final e in enquiries.enquiries)
        if (!e.closed &&
            e.followUpAt != null &&
            e.followUpAt!.isBefore(endOfDay))
          e,
    ]..sort((a, b) => a.followUpAt!.compareTo(b.followUpAt!));

    // The forest header runs up under the clock: it and the battery are
    // drawn light.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ColoredBox(
        color: Forest.canvas,
        // Below the clock and battery: scrolled content used to slide under
        // them (#15).
        child: SafeArea(
          bottom: false,
          child: ListView(
            // The page runs on under the floating dock: room under the last
            // row for the dock and the + that stands above it.
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 120,
            ),
            children: [
              // FOREST TOP (owner's pick C, 2026-12-07): one dark block with
              // the shop, the search box and today's sales; the rest of Home
              // sits on the light page under it.
              Container(
                key: const Key('home-header'),
                decoration: const BoxDecoration(
                  color: Forest.forest900,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TopBar(
                      shopName: auth.shopName ?? l10n.appTitle,
                      initials: auth.user?.initials ?? '?',
                      now: now,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: KeyedSubtree(
                        key: const Key('home-today'),
                        child: AnimatedSwitcher(
                          duration: MediaQuery.of(context).disableAnimations
                              ? Duration.zero
                              : const Duration(milliseconds: 260),
                          child: _month
                              ? _MonthBack(
                                  key: const Key('home-today-back'),
                                  isAdmin: auth.isAdmin,
                                  hidden: _hideMoney,
                                  board: board,
                                  onFlip: () => setState(() => _month = false),
                                )
                              : _TillCard(
                                  key: const Key('home-today-front'),
                                  onFlip: () => setState(() => _month = true),
                                  takings: board.takings,
                                  bills: board.bills,
                                  repairs: repairTakingsOn(orders.orders, now),
                                  split: split,
                                  spent: _spentToday(context, now),
                                  hidden: _hideMoney,
                                  onToggleHidden: () =>
                                      setState(() => _hideMoney = !_hideMoney),
                                  // The owner's way into today's full figures.
                                  onOpen: auth.isAdmin
                                      ? () => openPage(
                                          context,
                                          '/reports?period=today',
                                        )
                                      : null,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Punch in / out first, under its own heading, when the
                    // shop has attendance on (draws nothing otherwise).
                    const PunchCard(),
                    _Heading(
                      l10n.tabRepairs,
                      action: _AllLink(
                        key: const Key('home-all-repairs'),
                        label: l10n.homeAllCount(
                          (board.tile(BoardTile.pendingOrders).value ?? 0)
                              .toInt(),
                        ),
                        onTap: () => context.go('/service'),
                      ),
                    ),
                    if (orders.error != null)
                      _Unreadable(message: orders.error!)
                    else
                      KeyedSubtree(
                        key: const Key('home-queue'),
                        child: _RepairsCard(
                          late: queues[BenchKind.late]!,
                          due: queues[BenchKind.dueToday]!,
                          now: now,
                          shown: _cards,
                        ),
                      ),
                    if (queues[BenchKind.ready]!.isNotEmpty) ...[
                      _Heading(
                        l10n.homeReadyCount(queues[BenchKind.ready]!.length),
                        action: _AllLink(
                          key: const Key('home-all-ready'),
                          label: l10n.homeAllCount(
                            queues[BenchKind.ready]!.length,
                          ),
                          onTap: () => context.go(
                            kBoardTileRoutes[BoardTile.readyForPickup]!,
                          ),
                        ),
                      ),
                      _WhiteCard(
                        key: const Key('home-ready'),
                        children: [
                          for (final (i, o)
                              in queues[BenchKind.ready]!.take(_cards).indexed)
                            SwipeContactRow(
                              key: Key('home-ready-${o.id}'),
                              title: o.device.isEmpty ? o.title : o.device,
                              subtitle: _whoAndWhen(
                                context,
                                o.customerName.trim().isEmpty
                                    ? o.customerPhone
                                    : o.customerName.trim(),
                                l10n.homeReadySince(
                                  _when(context, o.completedAt ?? o.updatedAt),
                                ),
                              ),
                              phone: o.customerPhone,
                              message: l10n.homeReadyMessage(
                                o.device.isEmpty ? o.title : o.device,
                              ),
                              divider:
                                  i <
                                  math.min(
                                        _cards,
                                        queues[BenchKind.ready]!.length,
                                      ) -
                                      1,
                              onTap: () =>
                                  openPage(context, '/service/${o.id}'),
                            ),
                        ],
                      ),
                    ],
                    if (callBacks.isNotEmpty) ...[
                      _Heading(
                        l10n.homeCallBacksCount(callBacks.length),
                        action: _AllLink(
                          key: const Key('home-all-callbacks'),
                          label: l10n.homeAllCount(callBacks.length),
                          onTap: () => context.go(
                            kBoardTileRoutes[BoardTile.openEnquiries]!,
                          ),
                        ),
                      ),
                      _WhiteCard(
                        key: const Key('home-callbacks'),
                        children: [
                          for (final (i, e) in callBacks.take(_cards).indexed)
                            SwipeContactRow(
                              key: Key('home-callback-${e.id}'),
                              title: e.customerName.trim().isEmpty
                                  ? e.customerPhone
                                  : e.customerName.trim(),
                              subtitle: _whoAndWhen(
                                context,
                                '${e.brand} ${e.model}'.trim().isEmpty
                                    ? e.question.trim()
                                    : l10n.homeWants(
                                        '${e.brand} ${e.model}'.trim(),
                                      ),
                                isSameDay(e.followUpAt!, now)
                                    ? l10n.homeCallAt(
                                        formatTime12(e.followUpAt!),
                                      )
                                    : l10n.homeCallSince(
                                        _when(context, e.followUpAt),
                                      ),
                              ),
                              phone: e.customerPhone,
                              divider:
                                  i < math.min(_cards, callBacks.length) - 1,
                              onTap: () =>
                                  openPage(context, '/enquiries/${e.id}'),
                            ),
                        ],
                      ),
                    ],
                    _Heading(l10n.homeAlsoToday),
                    _BoardRows(
                      board: board,
                      dues: dues,
                      repairDues: repairDues,
                      sellerOwed: sellerOwed,
                      supplierOwed: supplierOwed,
                      asked: asked,
                      extra: extra,
                      hidden: _hideMoney,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Karthik · ready since 2:10 PM": the two halves, either left out when
/// empty.
String _whoAndWhen(BuildContext context, String who, String when) =>
    [who.trim(), when.trim()].where((s) => s.isNotEmpty).join(' · ');

/// A time today, "yesterday", or a date: how long ago something happened,
/// in the fewest words.
String _when(BuildContext context, DateTime? at) {
  if (at == null) return '';
  final t = at.toLocal();
  final now = DateTime.now();
  if (isSameDay(t, now)) return formatTime12(t);
  if (isSameDay(t, now.subtract(const Duration(days: 1)))) {
    return context.l10n.homeYesterday;
  }
  return DateFormat(
    'd MMM',
    Localizations.localeOf(context).toString(),
  ).format(t);
}

/// Today's expenses, or nothing when this screen has no expenses to read.
num _spentToday(BuildContext context, DateTime now) {
  try {
    final all = context.watch<ExpenseRepository>().expenses;
    return summarizeExpenses(all, DateRange.day(now)).total;
  } on ProviderNotFoundException {
    return 0;
  }
}

/// The shop's mark and name, today's date, the tour and the account.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.shopName,
    required this.initials,
    required this.now,
  });

  final String shopName;
  final String initials;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE, d MMMM', locale).format(now),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Forest.onForestMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        shopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Forest.onForest,
                        ),
                      ),
                    ],
                  ),
                ),
                _RoundButton(
                  key: const Key('page-tour'),
                  tooltip: l10n.tourThisPage,
                  onTap: () => runTourHere(context, '/dashboard'),
                  color: Colors.white.withValues(alpha: 0.1),
                  ink: Forest.onForest,
                  child: const Icon(SolarIconsOutline.questionCircle, size: 22),
                ),
                const SizedBox(width: 12),
                _RoundButton(
                  tooltip: l10n.tabMore,
                  onTap: () => context.go('/more'),
                  color: Forest.lime,
                  ink: Forest.forest900,
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // The search box, with the scanner at its end (C: white on
            // forest, the scan button forest on white).
            Material(
              color: Forest.surface,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const Key('home-search'),
                onTap: () => openPage(context, '/search'),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      const Icon(
                        SolarIconsOutline.magnifier,
                        size: 22,
                        color: Forest.ink600,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.searchEverythingHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Forest.ink600,
                          ),
                        ),
                      ),
                      Tooltip(
                        message: l10n.tabScan,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Material(
                            color: Forest.forest900,
                            shape: const CircleBorder(),
                            child: InkWell(
                              key: const Key('home-scan'),
                              customBorder: const CircleBorder(),
                              onTap: () => openPage(
                                context,
                                kQuickActionRoutes[QuickAction.scan]!,
                              ),
                              child: const SizedBox(
                                width: 36,
                                height: 36,
                                child: Icon(
                                  SolarIconsOutline.qrCode,
                                  size: 20,
                                  color: Forest.lime,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // 16 under the search box and 4 more above the sales line.
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.tooltip,
    required this.onTap,
    required this.child,
    this.color = Forest.surface,
    this.ink = Forest.ink900,
    this.size = 44,
  });

  final double size;

  final String tooltip;
  final VoidCallback onTap;
  final Widget child;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: IconTheme(
            data: IconThemeData(color: ink),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: ink, fontSize: 12),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

List<SellerDue> _sellerDues(BuildContext context) {
  try {
    return sellerDues(context.watch<SecondHandRepository>().devices);
  } on ProviderNotFoundException {
    return const [];
  }
}

/// Suppliers the shop still owes something, the most owed first.
List<SupplierBalance> _supplierDues(BuildContext context) {
  try {
    return [
      for (final b in supplierBalances(
        context.watch<SupplierRepository>().purchases,
      ))
        if (b.due > 0) b,
    ];
  } on ProviderNotFoundException {
    return const [];
  }
}

/// A count rendered as itself: a number, a spinner, or the reason there is no
/// number. Never a zero standing in for a failure.
class _CountText extends StatelessWidget {
  const _CountText({required this.count, this.style});

  final BoardCount count;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (count.loading) {
      return SizedBox(
        height: 16,
        width: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    if (count.unavailable != null) {
      return Icon(
        Icons.error_outline,
        size: 20,
        color: Theme.of(context).colorScheme.error,
      );
    }
    return Text('${count.value}', style: style);
  }
}

class _Unreadable extends StatelessWidget {
  const _Unreadable({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: theme.colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

/// What a tile is called in the shop's language.
///
/// By tile rather than by its English label, so a translation cannot drift
/// away from the tile it belongs to.
String tileLabel(AppLocalizations l10n, BoardTile tile) => switch (tile) {
  BoardTile.pendingOrders => l10n.tilePendingOrders,
  BoardTile.overdue => l10n.tileOverdue,
  BoardTile.dueToday => l10n.tileDueToday,
  BoardTile.readyForPickup => l10n.tileReadyForPickup,
  BoardTile.lowStock => l10n.tileLowStock,
  BoardTile.duePayments => l10n.tileDuePayments,
  BoardTile.pendingBills => l10n.tilePendingBills,
  BoardTile.openEnquiries => l10n.tileOpenEnquiries,
  BoardTile.customers => l10n.tileCustomers,
  BoardTile.newToday => l10n.tileNewToday,
};

/// A "New …" button on Home opens the form itself, over Home.
///
/// It used to go to the area's list, so "New sale" landed on the list of past
/// sales and staff had to find the + button a second time. The person who
/// pressed "New sale" is standing at the counter with a customer: the form is
/// what they asked for. Scan has no form, so it still goes to the scanner.
Future<void> startQuickAction(BuildContext context, QuickAction action) =>
    switch (action) {
      QuickAction.sale => openSaleSheet(context),
      QuickAction.serviceOrder => openServiceSheet(context),
      QuickAction.purchase => openPurchaseSheet(context),
      QuickAction.scan => Future.sync(
        () => openPage(context, kQuickActionRoutes[QuickAction.scan]!),
      ),
    };

/// TODAY'S SALES, ON THE FOREST TOP
///
/// One flat block (no card, no turning over — the owner dropped the back on
/// 2026-12-07): what came in today and how many bills, the eye that hides
/// the amounts from a customer at the counter, the Daybook for the owner,
/// the amount, UPI / cash / the rest, and under a thin line what repairs
/// brought in and what went out.
class _TillCard extends StatelessWidget {
  const _TillCard({
    super.key,
    required this.onFlip,
    required this.takings,
    required this.bills,
    required this.repairs,
    required this.split,
    required this.spent,
    required this.hidden,
    required this.onToggleHidden,
    this.onOpen,
  });

  final BoardCount takings;
  final BoardCount bills;

  /// Repair advances and pickups today — not in [takings], which is bills.
  final num repairs;

  /// How today's money came in, by method; null when sales cannot be read.
  final PaymentSplit? split;
  final num spent;
  final bool hidden;
  final VoidCallback onToggleHidden;

  /// Turns the card over to this month (staff: today's work).
  final VoidCallback onFlip;

  /// Opens today's report (the Daybook); null for staff, who have no Reports.
  final VoidCallback? onOpen;

  String _money(num v) => hidden ? '₹ •••••' : rupees(v);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final methods = split?.methods ?? const <MethodTotal>[];
    // UPI and cash by name, then everything else in one.
    MethodTotal? named(String m) {
      for (final t in methods) {
        if (t.method.toLowerCase() == m) return t;
      }
      return null;
    }

    final upi = named('upi');
    final cash = named('cash');
    final card = named('card');
    final rest = methods
        .where((t) => t != upi && t != cash && t != card)
        .fold<num>(0, (sum, t) => sum + t.collected);
    final others =
        methods.length -
        (upi == null ? 0 : 1) -
        (cash == null ? 0 : 1) -
        (card == null ? 0 : 1);
    final billCount = bills.value?.toInt();
    const muted = TextStyle(fontSize: 13, color: Forest.onForestMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 36,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  billCount == null
                      ? l10n.homeTodaysSales
                      : '${l10n.homeTodaysSales} · ${l10n.homeBillsCount(billCount)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
              ),
              _RoundButton(
                key: const Key('home-hide-money'),
                tooltip: hidden ? l10n.homeShowAmounts : l10n.homeHideAmounts,
                onTap: onToggleHidden,
                size: 36,
                color: Colors.white.withValues(alpha: 0.1),
                ink: Forest.onForest,
                child: Icon(
                  hidden ? SolarIconsOutline.eyeClosed : SolarIconsOutline.eye,
                  size: 20,
                ),
              ),
              if (onOpen != null) ...[
                const SizedBox(width: 12),
                InkWell(
                  key: const Key('home-today-daybook'),
                  onTap: onOpen,
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 36,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.homeDaybook,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Forest.lime,
                          ),
                        ),
                        const Icon(
                          SolarIconsOutline.altArrowRight,
                          size: 16,
                          color: Forest.lime,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (takings.unavailable != null)
          Text(
            takings.unavailable!,
            style: const TextStyle(color: Forest.onForest, fontSize: 13),
          )
        else if (takings.loading)
          const Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Forest.lime,
              ),
            ),
          )
        else
          // "This month" turns the card over (owner: the month's figures
          // and Reports; staff: today's work), by the amount so the top
          // row keeps room for Daybook in Tamil at 320 wide.
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _money(takings.value ?? 0),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                      height: 1,
                      color: Forest.onForest,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _FlipLink(
                key: const Key('home-flip'),
                label: context.l10n.homeBackMonth,
                onTap: onFlip,
              ),
            ],
          ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 20,
          runSpacing: 6,
          children: [
            _Legend(
              color: Forest.lime,
              label: 'UPI',
              value: _money(upi?.collected ?? 0),
            ),
            _Legend(
              color: Forest.amber,
              label: l10n.expenseCash,
              value: _money(cash?.collected ?? 0),
            ),
            // Card always shows, ₹0 or not (the design, 2026-12-07).
            _Legend(
              color: Forest.card,
              label: 'Card',
              value: _money(card?.collected ?? 0),
            ),
            if (rest > 0)
              _Legend(
                color: Forest.otherMethod,
                label: l10n.otherMethods(others),
                value: _money(rest),
              ),
          ],
        ),
        // Repairs money and what went out today: always shown, ₹0 included,
        // as in the design (the owner missed them on 2026-12-07).
        ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0x1FF4F7F2))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.plusFromRepairs(_money(repairs)),
                    key: const Key('today-repairs'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ),
                Flexible(
                  child: InkWell(
                    key: const Key('today-spent'),
                    onTap: () => openPage(context, '/expenses'),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              l10n.homeSpentToday(_money(spent)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Forest.onForest,
                              ),
                            ),
                          ),
                          const Icon(
                            SolarIconsOutline.altArrowRight,
                            size: 16,
                            color: Forest.onForest,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A coloured dot, a way of paying, and how much came in by it.
class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(
        '$label ',
        style: const TextStyle(fontSize: 13, color: Forest.onForestMuted),
      ),
      Text(
        value,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Forest.onForest,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    ],
  );
}

/// A section title on the light page, with "All n" at its end when the
/// section has a list of its own.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 20, 0, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Forest.ink900,
            ),
          ),
        ),
        ?action,
      ],
    ),
  );
}

class _AllLink extends StatelessWidget {
  const _AllLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: SizedBox(
      height: 32,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Forest.forest900,
            ),
          ),
          const Icon(
            SolarIconsOutline.altArrowRight,
            size: 16,
            color: Forest.forest900,
          ),
        ],
      ),
    ),
  );
}

/// The white rounded card every Home list sits in.
class _WhiteCard extends StatelessWidget {
  const _WhiteCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Forest.surface,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

/// REPAIRS (owner's pick B): one white card, the late ones under "Late · n"
/// in red, then "Due today · n" in amber. Each row: a coloured dot, the
/// phone, the problem and customer, who is on it, and on the right how late
/// or when it is due, with Paid or what is left to collect under it.
class _RepairsCard extends StatelessWidget {
  const _RepairsCard({
    required this.late,
    required this.due,
    required this.now,
    required this.shown,
  });

  final List<ServiceOrder> late;
  final List<ServiceOrder> due;
  final DateTime now;

  /// How many rows Home draws before "All" takes over.
  final int shown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (late.isEmpty && due.isEmpty) return const _EmptyRepairs();
    final lateShown = late.take(shown).toList();
    final dueShown = due.take(math.max(0, shown - lateShown.length)).toList();
    return _WhiteCard(
      children: [
        if (lateShown.isNotEmpty) ...[
          _GroupTitle(
            icon: SolarIconsOutline.dangerCircle,
            text: l10n.homeLateCount(late.length),
            color: Forest.lateInk,
          ),
          for (final o in lateShown)
            _RepairRow(order: o, kind: BenchKind.late, now: now),
        ],
        if (dueShown.isNotEmpty) ...[
          _GroupTitle(
            icon: SolarIconsOutline.clockCircle,
            text: l10n.homeDueTodayCount(due.length),
            color: Forest.dueInk,
          ),
          for (final o in dueShown)
            _RepairRow(order: o, kind: BenchKind.dueToday, now: now),
        ],
        const SizedBox(height: 4),
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

class _RepairRow extends StatelessWidget {
  const _RepairRow({
    required this.order,
    required this.kind,
    required this.now,
  });

  final ServiceOrder order;
  final BenchKind kind;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final due = order.expectedCompletionAt;
    final (dueText, ink) = switch (kind) {
      BenchKind.late => (
        l10n.homeDaysLate(daysLate(order, now)),
        Forest.lateInk,
      ),
      BenchKind.dueToday => (
        due == null || (due.hour == 0 && due.minute == 0)
            ? l10n.homeDueToday
            : formatTime12(due),
        Forest.dueInk,
      ),
      BenchKind.ready => (l10n.homeReady, Forest.readyInk),
    };
    final problem = order.complaints.isNotEmpty
        ? order.complaints.map((c) => shopValue(context, c)).join(', ')
        : order.complaintNotes.trim();
    final who = order.customerName.trim().isNotEmpty
        ? order.customerName.trim()
        : order.customerPhone.trim();
    final sub = [
      if (problem.isNotEmpty) problem,
      if (who.isNotEmpty) who,
    ].join(' · ');
    // What is still to collect. A job the advance already covers says Paid,
    // rather than showing its price as if it were owed.
    final charge = order.finalPrice ?? order.estimatedPrice;
    final paidUp = charge > 0 && order.toCollect <= 0 && order.advancePaid > 0;
    final price = order.toCollect;

    return InkWell(
      key: Key('home-job-${order.id}'),
      onTap: () => openPage(context, '/service/${order.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.device.isEmpty ? order.title : order.device,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Forest.ink900,
                    ),
                  ),
                  if (sub.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Forest.ink600,
                      ),
                    ),
                  ],
                  if (order.technician.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(
                      key: Key('home-job-tech-${order.id}'),
                      children: [
                        const Icon(
                          SolarIconsOutline.userRounded,
                          size: 14,
                          color: Forest.ink600,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            personLabel(context, order.technician),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Forest.ink600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  dueText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                if (paidUp) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Forest.readyBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      l10n.paid,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Forest.readyInk,
                      ),
                    ),
                  ),
                ] else if (price > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    rupees(price),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Forest.ink900,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Nothing late or due: say so, and offer the one thing to do next.
class _EmptyRepairs extends StatelessWidget {
  const _EmptyRepairs();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _WhiteCard(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.homeNothingNeedsAction,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Forest.ink900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.homeBenchClear,
                style: const TextStyle(fontSize: 13, color: Forest.ink600),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('home-empty-new-repair'),
                style: FilledButton.styleFrom(
                  backgroundColor: Forest.forest900,
                  foregroundColor: Forest.onForest,
                  minimumSize: const Size(0, 44),
                  shape: const StadiumBorder(),
                ),
                onPressed: () =>
                    startQuickAction(context, QuickAction.serviceOrder),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.homeNewRepair),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// ALSO ON THE BOARD: one white card of rows — icon, what it is, a line
/// under it, the number, and an arrow to the list it counts. A row only
/// shows when it is the person's to see and, for stock and drafts, when
/// there is something in it.
class _BoardRows extends StatelessWidget {
  const _BoardRows({
    required this.board,
    required this.dues,
    required this.repairDues,
    required this.sellerOwed,
    required this.supplierOwed,
    required this.asked,
    required this.extra,
    required this.hidden,
  });

  final Board board;
  final List<DueAccount>? dues;
  final List<RepairDueAccount> repairDues;
  final List<SellerDue> sellerOwed;
  final List<SupplierBalance> supplierOwed;
  final List<String> asked;
  final List<BoardTile> extra;
  final bool hidden;

  String _money(num v) => hidden ? '₹ •••' : rupees(v);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = <_BoardRow>[];
    if (board.tiles.containsKey(BoardTile.openEnquiries)) {
      final count = board.tile(BoardTile.openEnquiries);
      final n = (count.value ?? 0).toInt();
      rows.add(
        _BoardRow(
          key: const Key('home-enquiries'),
          icon: SolarIconsOutline.chatRoundDots,
          title: tileLabel(l10n, BoardTile.openEnquiries),
          subtitle: count.unavailable != null
              ? l10n.couldNotBeRead
              : asked.isEmpty
              ? l10n.homeLogLeads
              : l10n.homeMostAsked(asked.take(2).join(', ')),
          count: count,
          // None open: the row is the way to note one.
          value: n == 0 && count.unavailable == null ? l10n.add : null,
          onTap: n == 0 && count.unavailable == null
              ? () => openEnquirySheet(context)
              : () => openPage(
                  context,
                  kBoardTileRoutes[BoardTile.openEnquiries]!,
                ),
        ),
      );
    }
    for (final tile in extra) {
      rows.add(
        _BoardRow(
          key: Key('home-tile-${tile.name}'),
          icon: tile == BoardTile.lowStock
              ? SolarIconsOutline.box
              : SolarIconsOutline.bill,
          title: tileLabel(l10n, tile),
          subtitle: board.tile(tile).unavailable != null
              ? l10n.couldNotBeRead
              : tile == BoardTile.pendingBills
              ? l10n.homeBillsNotPaid
              : null,
          count: board.tile(tile),
          onTap: () => openPage(context, kBoardTileRoutes[tile]!),
        ),
      );
    }
    if (dues != null) {
      final count = board.tile(BoardTile.duePayments);
      final owed = combinedDues(dues!, repairDues);
      final repairTotal = repairDues.fold<num>(0, (t, r) => t + r.outstanding);
      rows.add(
        _BoardRow(
          key: const Key('home-dues'),
          icon: SolarIconsOutline.walletMoney,
          title: tileLabel(l10n, BoardTile.duePayments),
          subtitle: count.unavailable != null
              ? l10n.couldNotBeRead
              : owed.customers == 0
              ? l10n.homeNoCredit
              : l10n.homeDueCustomers(owed.customers),
          count: count,
          value: count.unavailable != null || count.loading
              ? null
              : _money((count.value ?? 0) + repairTotal),
          onTap: () =>
              openPage(context, kBoardTileRoutes[BoardTile.duePayments]!),
        ),
      );
    }
    if (sellerOwed.isNotEmpty) {
      rows.add(
        _BoardRow(
          key: const Key('home-owed-sellers'),
          icon: SolarIconsOutline.handMoney,
          title: l10n.homeOwedToSellers,
          subtitle:
              '${l10n.homeOwedSellersCount(sellerOwed.length)} · ${l10n.homeOwnerOnly}',
          value: _money(sellerOwed.fold<num>(0, (t, d) => t + d.owed)),
          onTap: () => openPage(context, '/owed-to-sellers'),
        ),
      );
    }
    if (supplierOwed.isNotEmpty) {
      rows.add(
        _BoardRow(
          key: const Key('home-owed-suppliers'),
          icon: SolarIconsOutline.delivery,
          title: l10n.homeOwedSuppliers,
          subtitle:
              '${l10n.homeOwedSellersCount(supplierOwed.length)} · ${l10n.homeOwnerOnly}',
          value: _money(supplierOwed.fold<num>(0, (t, b) => t + b.due)),
          onTap: () => openPage(context, '/suppliers'),
        ),
      );
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    return _WhiteCard(
      children: [
        for (final (i, r) in rows.indexed)
          DecoratedBox(
            decoration: BoxDecoration(
              border: i < rows.length - 1
                  ? const Border(bottom: BorderSide(color: Forest.canvas))
                  : null,
            ),
            child: r,
          ),
      ],
    );
  }
}

class _BoardRow extends StatelessWidget {
  const _BoardRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.count,
    this.value,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// The count, drawn as itself (a number, a spinner, or the error mark)
  /// when there is no [value] text to show instead.
  final BoardCount? count;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const big = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: Forest.ink900,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Icon(icon, size: 22, color: Forest.forest900),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 14, color: Forest.ink900),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Forest.ink600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (value != null)
              Text(value!, style: big)
            else if (count != null)
              _CountText(count: count!, style: big),
            const Icon(
              SolarIconsOutline.altArrowRight,
              size: 18,
              color: Forest.ink400,
            ),
          ],
        ),
      ),
    );
  }
}

/// The small lime "word + arrow" link on the dark card that turns it over.
class _FlipLink extends StatelessWidget {
  const _FlipLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: context.l10n.homeFlipTooltip,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 36,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              SolarIconsOutline.refresh,
              size: 16,
              color: Forest.onForestMuted,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Forest.onForestMuted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The back of Home's sales card. The owner: this month, worked out by the
/// same functions as Reports (so the two never disagree), with a way into
/// Reports. Staff: today's work, no money.
class _MonthBack extends StatelessWidget {
  const _MonthBack({
    super.key,
    required this.isAdmin,
    required this.hidden,
    required this.board,
    required this.onFlip,
  });

  final bool isAdmin;
  final bool hidden;
  final Board board;
  final VoidCallback onFlip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    String money(num v) => hidden ? '₹ •••••' : rupees(v);
    final List<(String, String)> figures;
    VoidCallback? open;
    if (isAdmin) {
      final range = DateRange.month(now);
      final report = buildReport(
        range: range,
        sales: context.watch<SalesRepository>().sales,
        orders: context.watch<ServiceRepository>().orders,
        stock: _stockOf(context),
        customers: context.watch<CustomerRepository>().customers,
      );
      figures = [
        (l10n.homeBackSales, money(report.takings)),
        (l10n.homeBackRepairs, money(report.serviceRevenue)),
        (l10n.homeBackMoneyOut, money(_spentIn(context, range))),
        (l10n.homeBackOwed, money(report.outstanding)),
      ];
      open = () => openPage(context, '/reports?period=thisMonth');
    } else {
      String count(BoardTile t) {
        final c = board.tile(t);
        return c.value == null ? '–' : '${c.value!.toInt()}';
      }

      figures = [
        for (final t in const [
          BoardTile.pendingOrders,
          BoardTile.dueToday,
          BoardTile.overdue,
          BoardTile.readyForPickup,
        ])
          (tileLabel(l10n, t), count(t)),
      ];
    }
    const muted = TextStyle(fontSize: 13, color: Forest.onForestMuted);
    Widget cell((String, String) f) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            f.$1,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              f.$2,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Forest.onForest,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 36,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isAdmin ? l10n.homeBackMonth : l10n.homeBackWork,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
              ),
              _FlipLink(
                key: const Key('home-flip-back'),
                label: l10n.periodToday,
                onTap: onFlip,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            cell(figures[0]),
            const SizedBox(width: 12),
            cell(figures[1]),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            cell(figures[2]),
            const SizedBox(width: 12),
            cell(figures[3]),
          ],
        ),
        if (open != null) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              key: const Key('home-back-reports'),
              onTap: open,
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 36,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.homeBackReports,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Forest.lime,
                      ),
                    ),
                    const Icon(
                      SolarIconsOutline.altArrowRight,
                      size: 16,
                      color: Forest.lime,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The second-hand stock, when this screen has it (a test may not).
List<SecondHandDevice> _stockOf(BuildContext context) {
  try {
    return context.watch<SecondHandRepository>().devices;
  } on ProviderNotFoundException {
    return const [];
  }
}

num _spentIn(BuildContext context, DateRange range) {
  try {
    return summarizeExpenses(
      context.watch<ExpenseRepository>().expenses,
      range,
    ).total;
  } on ProviderNotFoundException {
    return 0;
  }
}
