import '../../../domain/shops/permissions.dart';
import '../../widgets/rise_in.dart';
import '../../widgets/person_label.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../attendance/attendance_screens.dart' show PunchCard;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import 'setup_card.dart';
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
import '../../../domain/service/service_order.dart';
import '../../../l10n/app_localizations.dart';
import '../../../data/expense_repository.dart';
import '../../../domain/expenses/expense.dart';
import '../../../l10n/l10n.dart';
import '../../theme/forest.dart';
import '../../theme/green_white.dart';
import '../../widgets/count_up.dart';
import '../../widgets/shop_ui.dart' show groupsByCount;
import '../../../domain/sales/due_payments.dart';
import '../../../domain/service/repair_dues.dart';
import '../../../l10n/value_labels.dart';
import '../../widgets/barcode_scan.dart';
import '../search/search_screen.dart' show SearchResults;
import '../enquiries/enquiry_form_sheet.dart';
import '../expenses/expense_form_sheet.dart' show openExpenseSheet;
import '../products/product_form_sheet.dart' show openProductSheet;
import '../customers/customer_form_sheet.dart' show openCustomerSheet;
import '../suppliers/suppliers_screen.dart' show addSupplierPurchase;
import '../tasks/task_form_sheet.dart' show openTaskSheet;
import '../sales/sale_form_sheet.dart';
import '../second_hand/second_hand_form_sheet.dart';
import '../service/service_form_sheet.dart';
import '../../../app/nav.dart';
import '../../tour/app_tour.dart';
import '../../widgets/contact_person_form.dart'
    show addOrEditOutsidePerson, addOrEditSupplier;

/// HOME
///
/// The owner's 2026-12-07 redesign, in green and white since 2026-12-19: a top
/// with the shop, the search box and today's sales; then, on the light page,
/// attendance, the repairs that need somebody now (late, due today), the
/// phones ready for pickup and the people to ring back today — swipe a row
/// right to call, left for WhatsApp — and one card of everything else on the
/// board. The counter jobs live in the + above the dock.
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

  /// The search box works where it is (owner, 2026-12-19): a tap on it puts
  /// the results in place of the rest of Home, the close button or the
  /// phone's Back brings Home again.
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  bool _searching = false;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (_searchFocus.hasFocus && !_searching) {
        setState(() => _searching = true);
        // The box to the top, the results under it.
        if (_scroll.hasClients) _scroll.jumpTo(0);
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _endSearch() {
    _searchFocus.unfocus();
    _search.clear();
    if (_searching) setState(() => _searching = false);
  }

  /// The sales box's numbers run up once on each visit to Home: when it is
  /// opened, and when a page that covered it is closed. Not on a scroll.
  CountUpMemory _numbers = CountUpMemory();
  bool _covered = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off while another page is on top of Home; a sheet leaves it on.
    final covered = !TickerMode.valuesOf(context).enabled;
    if (_covered && !covered) _numbers = CountUpMemory();
    _covered = covered;
  }

  /// Home's sales card turned over to this month (staff: today's work).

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
      isAdmin: auth.can(Perm.homeMoney),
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
    final sellerOwed = auth.can(Perm.sellersPay)
        ? _sellerDues(context)
        : const <SellerDue>[];
    // And what it owes its suppliers for stock bought on credit.
    final supplierOwed = auth.can(Perm.suppliers)
        ? _supplierDues(context)
        : const <SupplierBalance>[];
    // Each model once, the most asked-for first, "×2" when asked more than
    // once ("Galaxy A54 ×2, Redmi 13C", as on the board).
    final askedNames = [
      for (final e in enquiries.enquiries)
        if (!e.closed) _shortModel(e.brand, e.model),
    ].where((n) => n.isNotEmpty).toList();
    final asked = [
      for (final n in groupsByCount(askedNames))
        switch (askedNames.where((x) => x == n).length) {
          1 => n,
          final c => '$n ×$c',
        },
    ];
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

    final top = _TopBar(
      shopName: auth.shopName ?? l10n.appTitle,
      initials: auth.user?.initials ?? '?',
      now: now,
      search: _search,
      searchFocus: _searchFocus,
      searching: _searching,
      onEndSearch: _endSearch,
      onScan: () => scanAndLookUp(context),
    );
    // The white header runs up under the clock: it and the battery are
    // drawn dark.
    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _endSearch();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: ColoredBox(
          color: GreenWhite.page,
          // Lines as tall as the board's (Inter's own 1.21), not Material's
          // roomier 1.43: each repair row was ~11 dp taller than drawn.
          child: DefaultTextStyle.merge(
            style: const TextStyle(height: 1.21),
            child: SafeArea(
              bottom: false,
              // The box stays the same widget in the same place while the page
              // under it changes: moved, it lost the keyboard in a browser.
              child: CustomScrollView(
                controller: _scroll,
                physics: _searching
                    ? const NeverScrollableScrollPhysics()
                    : null,
                slivers: [
                  SliverToBoxAdapter(
                    // The shop, the search box and today's sales, on white
                    // like the top of Mobiles, Repairs and Sales (owner,
                    // 2026-12-19; a dark forest block before).
                    child: Container(
                      key: const Key('home-header'),
                      color: GreenWhite.page,
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          top,
                          if (!_searching)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              // Today's sales in a black box, so the first thing to
                              // read stands out from the white cards under it
                              // (owner's pick C, 2026-12-19).
                              child: Material(
                                key: const Key('home-today'),
                                color: GreenWhite.night,
                                textStyle: DefaultTextStyle.of(context).style,
                                borderRadius: BorderRadius.circular(18),
                                clipBehavior: Clip.antiAlias,
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    12,
                                    16,
                                    14,
                                  ),
                                  child: _TillCard(
                                    key: const Key('home-today-front'),
                                    memory: _numbers,
                                    shop: auth.shopId ?? '',
                                    takings: board.takings,
                                    bills: board.bills,
                                    repairs: repairTakingsOn(
                                      orders.orders,
                                      now,
                                    ),
                                    split: split,
                                    spent: _spentToday(context, now),
                                    hidden: _hideMoney,
                                    onToggleHidden: () => setState(
                                      () => _hideMoney = !_hideMoney,
                                    ),
                                    // The owner's way into today's full figures.
                                    onOpen: auth.can(Perm.reports)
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
                  ),
                  if (_searching)
                    SliverFillRemaining(
                      child: Material(
                        key: const Key('home-search-results'),
                        color: GreenWhite.page,
                        child: ValueListenableBuilder(
                          valueListenable: _search,
                          builder: (context, words, _) => SearchResults(
                            query: words.text,
                            padding: EdgeInsets.only(
                              // The dock and the + are gone under a keyboard.
                              bottom:
                                  MediaQuery.viewInsetsOf(context).bottom > 0
                                  ? 24
                                  : MediaQuery.paddingOf(context).bottom + 120,
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      // The page runs on under the floating dock: room under the
                      // last row for the dock and the + that stands above it.
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom + 120,
                      ),
                      sliver: SliverList.list(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: riseEach([
                                // Punch in / out first, under its own heading, when the
                                // shop has attendance on (draws nothing otherwise).
                                const PunchCard(),
                                // The owner's "get your shop ready" list, until done.
                                if (auth.can(Perm.settings))
                                  SetupCard(shopId: auth.shopId),
                                _Heading(
                                  l10n.tabRepairs,
                                  action: _AllLink(
                                    key: const Key('home-all-repairs'),
                                    label: l10n.homeAllCount(
                                      (board
                                                  .tile(BoardTile.pendingOrders)
                                                  .value ??
                                              0)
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
                                    l10n.homeReadyCount(
                                      queues[BenchKind.ready]!.length,
                                    ),
                                    action: _AllLink(
                                      key: const Key('home-all-ready'),
                                      // The count is in the heading already (board).
                                      label: l10n.all,
                                      onTap: () => context.go(
                                        kBoardTileRoutes[BoardTile
                                            .readyForPickup]!,
                                      ),
                                    ),
                                  ),
                                  _WhiteCard(
                                    key: const Key('home-ready'),
                                    children: [
                                      for (final (i, o)
                                          in queues[BenchKind.ready]!
                                              .take(_cards)
                                              .indexed)
                                        SwipeContactRow(
                                          key: Key('home-ready-${o.id}'),
                                          title: o.device.isEmpty
                                              ? o.title
                                              : o.device,
                                          subtitle: _whoAndWhen(
                                            context,
                                            o.customerName.trim().isEmpty
                                                ? o.customerPhone
                                                : o.customerName.trim(),
                                            l10n.homeReadySince(
                                              _when(
                                                context,
                                                o.completedAt ?? o.updatedAt,
                                              ),
                                            ),
                                          ),
                                          phone: o.customerPhone,
                                          message: l10n.homeReadyMessage(
                                            o.device.isEmpty
                                                ? o.title
                                                : o.device,
                                          ),
                                          divider:
                                              i <
                                              math.min(
                                                    _cards,
                                                    queues[BenchKind.ready]!
                                                        .length,
                                                  ) -
                                                  1,
                                          onTap: () => openPage(
                                            context,
                                            '/service/${o.id}',
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                                if (callBacks.isNotEmpty) ...[
                                  _Heading(
                                    l10n.homeCallBacksCount(callBacks.length),
                                    action: _AllLink(
                                      key: const Key('home-all-callbacks'),
                                      label: l10n.all,
                                      onTap: () => context.go(
                                        kBoardTileRoutes[BoardTile
                                            .openEnquiries]!,
                                      ),
                                    ),
                                  ),
                                  _WhiteCard(
                                    key: const Key('home-callbacks'),
                                    children: [
                                      for (final (i, e)
                                          in callBacks.take(_cards).indexed)
                                        SwipeContactRow(
                                          key: Key('home-callback-${e.id}'),
                                          title: e.customerName.trim().isEmpty
                                              ? e.customerPhone
                                              : e.customerName.trim(),
                                          subtitle: _whoAndWhen(
                                            context,
                                            _shortModel(
                                                  e.brand,
                                                  e.model,
                                                ).isEmpty
                                                ? e.question.trim()
                                                : l10n.homeWants(
                                                    _shortModel(
                                                      e.brand,
                                                      e.model,
                                                    ),
                                                  ),
                                            isSameDay(e.followUpAt!, now)
                                                ? l10n.homeCallAt(
                                                    formatTime12(e.followUpAt!),
                                                  )
                                                : l10n.homeCallSince(
                                                    _when(
                                                      context,
                                                      e.followUpAt,
                                                    ),
                                                  ),
                                          ),
                                          phone: e.customerPhone,
                                          divider:
                                              i <
                                              math.min(
                                                    _cards,
                                                    callBacks.length,
                                                  ) -
                                                  1,
                                          onTap: () => openPage(
                                            context,
                                            '/enquiries/${e.id}',
                                          ),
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
                              ]),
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
    );
  }
}

/// A phone's name short enough for one Home line: the model alone when it
/// is already a full name ("Galaxy A54", "Redmi Note 12"), the brand in
/// front of a bare code ("Redmi 13C", never just "13C").
String _shortModel(String brand, String model) {
  final b = brand.trim();
  final m = model.trim();
  if (m.isEmpty) return b;
  if (m.contains(' ') || b.isEmpty) return m;
  return '$b $m';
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
    required this.search,
    required this.searchFocus,
    required this.searching,
    required this.onEndSearch,
    required this.onScan,
  });

  final TextEditingController search;
  final FocusNode searchFocus;
  final bool searching;
  final VoidCallback onEndSearch;
  final VoidCallback onScan;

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
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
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
                          color: GreenWhite.inkMuted,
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
                          color: GreenWhite.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                _RoundButton(
                  key: const Key('page-tour'),
                  tooltip: l10n.tourThisPage,
                  onTap: () {
                    // The tour shows Home itself, not a search.
                    onEndSearch();
                    runTourHere(context, '/dashboard');
                  },
                  color: GreenWhite.surfaceMuted,
                  ink: GreenWhite.ink,
                  child: const Icon(SolarIconsOutline.questionCircle, size: 22),
                ),
                const SizedBox(width: 11),
                // Your picture opens your profile; More is on the bar
                // (owner, 2026-12-24).
                _RoundButton(
                  key: const Key('home-profile'),
                  tooltip: l10n.profileTitle,
                  onTap: () => openPage(context, kProfilePath),
                  color: GreenWhite.green,
                  ink: GreenWhite.onGreen,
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
            const SizedBox(height: 14),
            // The search box, with the scanner at its end, as on Mobiles.
            Material(
              color: GreenWhite.surface,
              shape: const StadiumBorder(
                side: BorderSide(color: GreenWhite.line),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const Key('home-search'),
                onTap: searchFocus.requestFocus,
                child: SizedBox(
                  height: 43,
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      const Icon(
                        SolarIconsOutline.magnifier,
                        size: 18,
                        color: GreenWhite.inkMuted,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: TextField(
                          key: const Key('home-search-field'),
                          controller: search,
                          focusNode: searchFocus,
                          textInputAction: TextInputAction.search,
                          textAlignVertical: TextAlignVertical.center,
                          cursorHeight: 18,
                          style: const TextStyle(
                            fontSize: 14,
                            color: GreenWhite.ink,
                          ),
                          decoration: InputDecoration(
                            isCollapsed: true,
                            // The theme's own room would push the words
                            // off the middle of this low box.
                            contentPadding: EdgeInsets.zero,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            hintText: l10n.searchEverythingHint,
                            hintMaxLines: 1,
                            hintStyle: const TextStyle(
                              fontSize: 14,
                              color: GreenWhite.inkMuted,
                            ),
                          ),
                        ),
                      ),
                      if (searching)
                        IconButton(
                          key: const Key('home-search-close'),
                          tooltip: l10n.clear,
                          onPressed: onEndSearch,
                          icon: const Icon(
                            SolarIconsOutline.closeCircle,
                            size: 18,
                            color: GreenWhite.inkMuted,
                          ),
                        ),
                      Tooltip(
                        message: l10n.tabScan,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(5, 5.5, 5.5, 5.5),
                          child: Material(
                            color: GreenWhite.green,
                            shape: const CircleBorder(),
                            child: InkWell(
                              key: const Key('home-scan'),
                              customBorder: const CircleBorder(),
                              onTap: onScan,
                              child: const SizedBox(
                                width: 32,
                                height: 32,
                                child: Icon(
                                  SolarIconsOutline.qrCode,
                                  size: 18,
                                  color: GreenWhite.onGreen,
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
            // 14 under the search box and 4 more above the sales line.
            const SizedBox(height: 18),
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
    this.color = GreenWhite.surface,
    this.ink = GreenWhite.ink,
    this.size = 40,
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
        SolarIconsOutline.dangerCircle,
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
              SolarIconsOutline.dangerCircle,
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
      QuickAction.expense => openExpenseSheet(context),
      QuickAction.enquiry => openEnquirySheet(context),
      QuickAction.product => openProductSheet(context),
      QuickAction.customer => openCustomerSheet(context),
      QuickAction.supplierPurchase => addSupplierPurchase(context),
      QuickAction.task => openTaskSheet(context),
      QuickAction.supplier => addOrEditSupplier(context),
      QuickAction.outsidePerson => addOrEditOutsidePerson(context),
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
    required this.memory,
    required this.shop,
    required this.takings,
    required this.bills,
    required this.repairs,
    required this.split,
    required this.spent,
    required this.hidden,
    required this.onToggleHidden,
    this.onOpen,
  });

  /// What the numbers showed on this visit to Home.
  final CountUpMemory memory;

  /// Whose numbers these are: each shop's are remembered apart.
  final String shop;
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
    const muted = TextStyle(fontSize: 13, color: GreenWhite.onNightMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 32,
          child: Row(
            children: [
              Expanded(
                child: billCount == null
                    ? Text(
                        l10n.homeTodaysSales,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: muted,
                      )
                    : CountUp(
                        memory: memory,
                        id: '$shop.bills',
                        value: billCount,
                        builder: (n) => Text(
                          '${l10n.homeTodaysSales} · ${l10n.homeBillsCount(n.toInt())}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                      ),
              ),
              _RoundButton(
                key: const Key('home-hide-money'),
                tooltip: hidden ? l10n.homeShowAmounts : l10n.homeHideAmounts,
                onTap: onToggleHidden,
                size: 36,
                color: GreenWhite.nightRaised,
                ink: GreenWhite.onNight,
                child: Icon(
                  hidden ? SolarIconsOutline.eyeClosed : SolarIconsOutline.eye,
                  size: 18,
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
                            color: GreenWhite.nightGreen,
                          ),
                        ),
                        const Icon(
                          SolarIconsOutline.altArrowRight,
                          size: 16,
                          color: GreenWhite.nightGreen,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 11),
        if (takings.unavailable != null)
          Text(
            takings.unavailable!,
            style: const TextStyle(color: GreenWhite.onNight, fontSize: 13),
          )
        else if (takings.loading)
          const Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: GreenWhite.green,
              ),
            ),
          )
        else
          // Today only: no flip to the month (owner, 2026-12-09).
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: CountUp(
                    memory: memory,
                    id: '$shop.takings',
                    value: takings.value ?? 0,
                    builder: (n) => Text(
                      _money(n),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.5,
                        height: 1,
                        color: GreenWhite.onNight,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        // What the big number counts, so it is not taken for the money in
        // the drawer or for Reports' Takings (flow review 22).
        if (takings.unavailable == null && !takings.loading) ...[
          const SizedBox(height: 6),
          Text(
            l10n.homeSalesCounts,
            key: const Key('home-today-counts'),
            style: muted,
          ),
        ],
        const SizedBox(height: 13),
        Wrap(
          spacing: 18,
          runSpacing: 6,
          children: [
            _Legend(
              memory: memory,
              color: GreenWhite.green,
              label: 'UPI',
              id: '$shop.upi',
              value: upi?.collected ?? 0,
              show: _money,
            ),
            _Legend(
              memory: memory,
              color: Forest.amber,
              label: l10n.expenseCash,
              id: '$shop.cash',
              value: cash?.collected ?? 0,
              show: _money,
            ),
            // Card always shows, ₹0 or not (the design, 2026-12-07).
            _Legend(
              memory: memory,
              color: Forest.card,
              label: 'Card',
              id: '$shop.card',
              value: card?.collected ?? 0,
              show: _money,
            ),
            if (rest > 0)
              _Legend(
                memory: memory,
                color: Forest.otherMethod,
                label: l10n.otherMethods(others),
                id: '$shop.others',
                value: rest,
                show: _money,
              ),
          ],
        ),
        // Repairs money and what went out today: always shown, ₹0 included,
        // as in the design (the owner missed them on 2026-12-07).
        ...[
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.only(top: 11),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: GreenWhite.nightLine)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: CountUp(
                    memory: memory,
                    id: '$shop.repairs',
                    value: repairs,
                    builder: (n) => Text(
                      l10n.plusFromRepairs(_money(n)),
                      key: const Key('today-repairs'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ),
                ),
                // At the right edge, as on the board.
                Flexible(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      key: const Key('today-spent'),
                      onTap: () => openPage(context, '/expenses'),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: CountUp(
                                memory: memory,
                                id: '$shop.spent',
                                value: spent,
                                builder: (n) => Text(
                                  l10n.homeSpentShort(_money(n)),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: GreenWhite.onNight,
                                  ),
                                ),
                              ),
                            ),
                            const Icon(
                              SolarIconsOutline.altArrowRight,
                              size: 14,
                              color: GreenWhite.onNight,
                            ),
                          ],
                        ),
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
    required this.memory,
    required this.id,
    required this.value,
    required this.show,
  });

  final Color color;
  final String label;

  final CountUpMemory memory;

  /// Which figure this is, for [CountUp].
  final String id;
  final num value;
  final String Function(num) show;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 5),
      Text(
        '$label ',
        style: const TextStyle(fontSize: 13, color: GreenWhite.onNightMuted),
      ),
      CountUp(
        memory: memory,
        id: id,
        value: value,
        builder: (n) => Text(
          show(n),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: GreenWhite.onNight,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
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
    padding: const EdgeInsets.fromLTRB(0, 20, 0, 11),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: GreenWhite.ink,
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
    // 36 to tap, not 29 (one hand, owner 2026-12-24).
    child: SizedBox(
      height: 36,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: GreenWhite.greenInk,
            ),
          ),
          const Icon(
            SolarIconsOutline.altArrowRight,
            size: 14,
            color: GreenWhite.greenInk,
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
    color: GreenWhite.surface,
    // Material resets the text style: keep the board's line height.
    textStyle: DefaultTextStyle.of(context).style,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: GreenWhite.line),
    ),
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
    padding: const EdgeInsets.fromLTRB(14, 11, 14, 4),
    child: Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 5),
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
        padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
        child: Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
            ),
            const SizedBox(width: 11),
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
                      color: GreenWhite.ink,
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
                        color: GreenWhite.inkMuted,
                      ),
                    ),
                  ],
                  if (order.workedBy.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(
                      key: Key('home-job-tech-${order.id}'),
                      children: [
                        const Icon(
                          SolarIconsOutline.userRounded,
                          size: 12,
                          color: GreenWhite.inkMuted,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            order.outsideOnly
                                ? context.l10n.technicianOutside(order.workedBy)
                                : personLabel(context, order.technician),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: GreenWhite.inkMuted,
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
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Forest.readyBg,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      l10n.paid,
                      style: const TextStyle(
                        fontSize: 11,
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
                      color: GreenWhite.ink,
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
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.homeNothingNeedsAction,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: GreenWhite.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.homeBenchClear,
                style: const TextStyle(
                  fontSize: 13,
                  color: GreenWhite.inkMuted,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('home-empty-new-repair'),
                style: FilledButton.styleFrom(
                  backgroundColor: GreenWhite.green,
                  foregroundColor: GreenWhite.onGreen,
                  minimumSize: const Size(0, 44),
                  shape: const StadiumBorder(),
                ),
                onPressed: () =>
                    startQuickAction(context, QuickAction.serviceOrder),
                icon: const Icon(SolarIconsOutline.addCircle, size: 18),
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
          title: l10n.homeRowEnquiries,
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
              ? SolarIconsOutline.boxMinimalistic
              : SolarIconsOutline.bill,
          title: tile == BoardTile.lowStock
              ? l10n.homeRowLowStock
              : l10n.homeRowPendingBills,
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
          title: l10n.homeRowCreditDue,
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
                  ? const Border(bottom: BorderSide(color: GreenWhite.line))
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
      color: GreenWhite.ink,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
        child: Row(
          children: [
            Icon(icon, size: 20, color: GreenWhite.greenInk),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 14, color: GreenWhite.ink),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: GreenWhite.inkMuted,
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
            const SizedBox(width: 6),
            const Icon(
              SolarIconsOutline.altArrowRight,
              size: 16,
              color: GreenWhite.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}
