import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/search_box.dart';
import '../../widgets/rise_in.dart';
import '../../../app/nav.dart';
import 'page_finder.dart';
import '../../../data/live_window.dart' show mergedById;
import '../../../data/recent_records.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/service/order_state.dart' show isClosed;
import '../../../domain/enquiries/enquiry.dart';
import '../../../domain/inventory/second_hand_device.dart';

import '../../../data/customer_repository.dart';
import '../../../data/enquiry_repository.dart';
import '../../../data/product_repository.dart';
import '../../../data/sales_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/search/global_search.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/display_labels.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/value_labels.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading.dart';
import '../../widgets/marked_text.dart';
import '../../widgets/shop_ui.dart' show SearchMemory, StatusPill;
import '../../widgets/total_box.dart' show SoftIcon;
import '../../theme/app_theme.dart';
import '../../theme/green_white.dart';
import '../../../domain/common/money.dart' show rupees;
import '../../../domain/inventory/stock_state.dart';
import '../../shell/plus_room.dart';

/// SEARCH EVERYTHING — `/search`
///
/// The box at the top of Home. Type a name, a phone number, an IMEI, a job
/// or bill number, or a label, and every area answers at once; a row opens
/// the record itself. The rules are in `global_search.dart`.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController(text: SearchMemory.read('global'));

  @override
  void initState() {
    super.initState();
    // Open a result and come back: the words are still here.
    _query.addListener(() => SearchMemory.write('global', _query.text));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final q = _query.text;
    return Scaffold(
      // Under the shell's own top bar: the box sits in a navy block, white,
      // the same shape as Home's search.
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 72,
        titleSpacing: 16,
        title: SearchBox(
          fieldKey: const Key('global-search'),
          controller: _query,
          autofocus: true,
          hint: l10n.searchEverythingHint,
          onClear: q.isEmpty ? null : () => setState(_query.clear),
          onChanged: (_) => setState(() {}),
        ),
      ),
      body: SearchResults(
        query: q,
        // On to the bar, under the +: its room after the last row.
        padding: PlusRoom.under(context, const EdgeInsets.only(bottom: 24)),
      ),
    );
  }
}

/// What [query] finds, under a search box: the Search page's own and Home's,
/// so both find the same things. With nothing typed, the records opened
/// lately.
class SearchResults extends StatefulWidget {
  const SearchResults({
    super.key,
    required this.query,
    this.padding = const EdgeInsets.only(bottom: 24),
  });

  final String query;

  /// Round the list, so its last row clears what floats over it.
  final EdgeInsets padding;

  static String kindLabel(AppLocalizations l10n, HitKind k) => switch (k) {
    HitKind.repair => l10n.tabRepairs,
    HitKind.phone => l10n.tabMobiles,
    HitKind.bill => l10n.navSales,
    HitKind.customer => l10n.navCustomers,
    HitKind.product => l10n.navProducts,
    HitKind.enquiry => l10n.navEnquiries,
  };

  static IconData kindIcon(HitKind k) => switch (k) {
    HitKind.repair => SolarIconsOutline.sledgehammer,
    HitKind.phone => SolarIconsOutline.smartphone,
    HitKind.bill => SolarIconsOutline.billList,
    HitKind.customer => SolarIconsOutline.user,
    HitKind.product => SolarIconsOutline.boxMinimalistic,
    HitKind.enquiry => SolarIconsOutline.chatRoundDots,
  };

  @override
  State<SearchResults> createState() => _SearchResultsState();
}

class _SearchResultsState extends State<SearchResults> {
  /// Records outside the live lists, found on the server for a job number,
  /// bill number, phone number or IMEI nothing on the phone matched.
  List<ServiceOrder> _olderOrders = const [];
  List<Sale> _olderSales = const [];
  List<SecondHandDevice> _olderDevices = const [];
  List<Enquiry> _olderEnquiries = const [];
  String? _askedFor;
  bool _asking = false;

  /// A job or bill number, or a phone number: worth asking the server.
  static bool _worthAsking(String q) {
    final t = q.trim();
    return t.length >= 5 &&
        RegExp(r'^[A-Za-z0-9-]+$').hasMatch(t) &&
        RegExp(r'\d{3}').hasMatch(t);
  }

  void _askServer(String q) {
    if (_askedFor == q) return;
    _askedFor = q;
    final service = _maybe<ServiceRepository>(context, listen: false);
    final sales = _maybe<SalesRepository>(context, listen: false);
    final stock = _maybe<SecondHandRepository>(context, listen: false);
    final enquiries = _maybe<EnquiryRepository>(context, listen: false);
    if (service?.liveSince == null &&
        sales?.liveSince == null &&
        stock?.liveSince == null &&
        enquiries?.liveSince == null) {
      return;
    }
    final t = q.trim();
    setState(() => _asking = true);
    Future.wait([
          service?.fetchOlder(number: t, phone: t) ??
              Future.value(const <ServiceOrder>[]),
          sales?.fetchOlder(number: t, phone: t) ??
              Future.value(const <Sale>[]),
          stock?.fetchOlder(sellerPhone: t, imei: t) ??
              Future.value(const <SecondHandDevice>[]),
          enquiries?.fetchOlder(phone: t) ?? Future.value(const <Enquiry>[]),
        ])
        .then((r) {
          if (!mounted || _askedFor != q) return;
          setState(() {
            _olderOrders = r[0] as List<ServiceOrder>;
            _olderSales = r[1] as List<Sale>;
            _olderDevices = r[2] as List<SecondHandDevice>;
            _olderEnquiries = r[3] as List<Enquiry>;
            _asking = false;
          });
        })
        .catchError((Object _) {
          if (mounted) setState(() => _asking = false);
        });
  }

  static T? _maybe<T>(BuildContext context, {bool listen = true}) {
    try {
      return Provider.of<T>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final q = widget.query;
    final groups = searchEverything(
      q,
      orders: mergedById([
        _maybe<ServiceRepository>(context)?.orders ?? const <ServiceOrder>[],
        if (_askedFor == q) _olderOrders,
      ], (o) => o.id),
      devices: mergedById([
        _maybe<SecondHandRepository>(context)?.devices ??
            const <SecondHandDevice>[],
        if (_askedFor == q) _olderDevices,
      ], (d) => d.id),
      sales: mergedById([
        _maybe<SalesRepository>(context)?.sales ?? const <Sale>[],
        if (_askedFor == q) _olderSales,
      ], (b) => b.id),
      customers: _maybe<CustomerRepository>(context)?.customers ?? const [],
      products: _maybe<ProductRepository>(context)?.products ?? const [],
      enquiries: mergedById([
        _maybe<EnquiryRepository>(context)?.enquiries ?? const <Enquiry>[],
        if (_askedFor == q) _olderEnquiries,
      ], (e) => e.id),
    );
    final pages = pagesFor(context, q).take(5).toList();
    // Nothing here for a number: the record may be older than the phone
    // keeps. Ask the server, once per query.
    if (groups.isEmpty && _worthAsking(q) && _askedFor != q) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.query == q) _askServer(q);
      });
    }
    return q.trim().isEmpty
        ? _Recent(
            hits: recentHits(
              _maybe<RecentRecords>(context)?.routes ?? const [],
              orders: _maybe<ServiceRepository>(context)?.orders ?? const [],
              devices:
                  _maybe<SecondHandRepository>(context)?.devices ?? const [],
              sales: _maybe<SalesRepository>(context)?.sales ?? const [],
              customers:
                  _maybe<CustomerRepository>(context)?.customers ?? const [],
              products:
                  _maybe<ProductRepository>(context)?.products ?? const [],
              enquiries:
                  _maybe<EnquiryRepository>(context)?.enquiries ?? const [],
            ),
            padding: widget.padding,
            onClear: () =>
                _maybe<RecentRecords>(context, listen: false)?.clear(),
          )
        : groups.isEmpty && pages.isEmpty && _asking
        ? LoadingWords(first: context.l10n.loadingSearch)
        : groups.isEmpty && pages.isEmpty
        ? EmptyState(
            icon: SolarIconsOutline.magnifier,
            title: l10n.noMatchFor(q),
          )
        : ListView(
            padding: widget.padding,
            children: riseEach([
              if (pages.isNotEmpty) ...[
                _Heading(l10n.searchPages),
                for (final (title, icon, route) in pages)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 9),
                    child: _Card(
                      key: Key('page-$route'),
                      icon: icon,
                      title: title,
                      end: const Icon(
                        SolarIconsOutline.altArrowRight,
                        size: 18,
                        color: GreenWhite.greenInk,
                      ),
                      onTap: () => openPage(context, route),
                    ),
                  ),
              ],
              for (final g in groups) ...[
                _Heading(SearchResults.kindLabel(l10n, g.kind), g.total),
                for (final h in g.hits) SearchHitTile(h, query: q),
                if (g.more > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Text(
                      l10n.searchMore(g.more),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ]),
          );
  }
}

/// ONE RESULT, A WHITE CARD (look R1, owner, 30 Dec 2026)
///
/// What it is on the left, its money and where it stands on the right. The
/// one whose number was typed in full has a thick green line.
class SearchHitTile extends StatelessWidget {
  const SearchHitTile(
    this.hit, {
    super.key,
    this.prefix = 'hit',
    this.query = '',
    this.side = 16,
  });

  /// Room at both sides.
  final double side;

  final SearchHit hit;

  /// What was typed, marked in the phones a product fits.
  final String query;
  final String prefix;

  /// The same words and colours as on the record's own list.
  (String, Color, Color)? _state(BuildContext context) {
    final c = context.shopColors;
    final l10n = context.l10n;
    final done = (c.done, c.doneSoft), good = (c.good, c.goodSoft);
    final wait = (c.wait, c.waitSoft), stop = (c.stop, c.stopSoft);
    if (hit.status.isEmpty) return null;
    final (String words, (Color, Color) look) = switch (hit.kind) {
      HitKind.repair => (
        serviceStatusLabel(context, hit.status),
        switch (hit.status) {
          'Parts Awaiting' || 'Awaiting Customer Approval' => wait,
          final s when isClosed(s) => done,
          _ => good,
        },
      ),
      HitKind.phone => (
        stockStateLabel(context, hit.status),
        switch (hit.status) {
          kRepairing => wait,
          kSold => done,
          _ => good,
        },
      ),
      HitKind.bill => switch (hit.status) {
        kBillDraft => (l10n.draftStatus, wait),
        kBillCancelled => (l10n.cancelledStatus, done),
        kBillOwed => (l10n.reportTabOwed, stop),
        kBillDone => (l10n.doneStatus, good),
        _ => (l10n.paid, good),
      },
      _ => (shopValue(context, hit.status), good),
    };
    return (words, look.$1, look.$2);
  }

  @override
  Widget build(BuildContext context) {
    final state = _state(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(side, 0, side, 9),
      child: _Card(
        key: Key('$prefix-${hit.kind.name}-${hit.id}'),
        strong: hit.exact,
        icon: SearchResults.kindIcon(hit.kind),
        title: hit.title,
        subtitle: hit.subtitle,
        under: hit.fits.isEmpty
            ? null
            : FitsLine(models: hit.fits, query: query),
        end: hit.amount <= 0 && state == null
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (hit.amount > 0)
                    Text(
                      rupees(hit.amount),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.ink,
                      ),
                    ),
                  if (hit.amount > 0 && state != null)
                    const SizedBox(height: 4),
                  if (state case (final words, final ink, final soft))
                    // In Tamil a state can be long: it wraps, never cuts.
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 130),
                      child: StatusPill(words, color: ink, soft: soft),
                    ),
                ],
              ),
        // Opened over Search, so Back comes back to the list.
        onTap: () => openPage(context, hit.route),
      ),
    );
  }
}

/// The white box of a result: an icon, two lines, and what is at the end.
class _Card extends StatelessWidget {
  const _Card({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle = '',
    this.under,
    this.end,
    this.strong = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? under;
  final Widget? end;
  final bool strong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: GreenWhite.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: strong
          ? const BorderSide(color: GreenWhite.green, width: 2)
          : const BorderSide(color: GreenWhite.edge),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SoftIcon(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: GreenWhite.ink,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: GreenWhite.inkMuted,
                      ),
                    ),
                  ],
                  ?under,
                ],
              ),
            ),
            if (end case final end?) ...[const SizedBox(width: 10), end],
          ],
        ),
      ),
    ),
  );
}

/// A group's name with how many were found at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.name, [this.count]);

  final String name;
  final int? count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: GreenWhite.ink,
            ),
          ),
        ),
        if (count case final n?)
          Text(
            '$n',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: GreenWhite.inkMuted,
            ),
          ),
      ],
    ),
  );
}

/// Before anything is typed: the records opened lately, or what Search does
/// when there are none yet.
class _Recent extends StatelessWidget {
  const _Recent({
    required this.hits,
    required this.onClear,
    required this.padding,
  });

  final List<SearchHit> hits;
  final VoidCallback onClear;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (hits.isEmpty) {
      return EmptyState(
        icon: SolarIconsOutline.magnifier,
        title: l10n.searchEverythingTitle,
        detail: l10n.searchEverythingDetail,
      );
    }
    return ListView(
      key: const Key('recent-list'),
      padding: padding,
      children: riseEach([
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 0),
          child: Row(
            children: [
              Icon(
                SolarIconsOutline.history,
                size: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.recentlyOpened,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              TextButton(
                key: const Key('recent-clear'),
                onPressed: onClear,
                child: Text(l10n.clear),
              ),
            ],
          ),
        ),
        for (final h in hits) SearchHitTile(h, prefix: 'recent'),
      ]),
    );
  }
}
