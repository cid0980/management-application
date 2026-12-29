import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/rise_in.dart';
import '../../../app/nav.dart';
import 'page_finder.dart';
import '../../../data/live_window.dart' show mergedById;
import '../../../data/recent_records.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';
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
import '../../widgets/shop_ui.dart' show SearchMemory;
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
        title: TextField(
          key: const Key('global-search'),
          controller: _query,
          autofocus: true,
          textInputAction: TextInputAction.search,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: l10n.searchEverythingHint,
            prefixIcon: const Icon(SolarIconsOutline.magnifier),
            suffixIcon: q.isEmpty
                ? null
                : IconButton(
                    tooltip: l10n.clear,
                    icon: const Icon(SolarIconsOutline.closeCircle),
                    onPressed: () => setState(_query.clear),
                  ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    l10n.searchPages,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                for (final (title, icon, route) in pages)
                  ListTile(
                    key: Key('page-$route'),
                    leading: Icon(icon),
                    title: Text(title),
                    trailing: const Icon(SolarIconsOutline.altArrowRight),
                    onTap: () => openPage(context, route),
                  ),
              ],
              for (final g in groups) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    '${kindLabel(l10n, g.kind)} · ${g.total}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                for (final h in g.hits) _HitTile(h),
                if (g.more > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      l10n.searchMore(g.more),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ]),
          );
  }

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
}

class _HitTile extends StatelessWidget {
  const _HitTile(this.hit, {this.prefix = 'hit'});

  final SearchHit hit;
  final String prefix;

  /// The same words as on the record's own list.
  String _statusWords(BuildContext context) => switch (hit.kind) {
    _ when hit.status.isEmpty => '',
    HitKind.repair => serviceStatusLabel(context, hit.status),
    HitKind.phone => stockStateLabel(context, hit.status),
    _ => shopValue(context, hit.status),
  };

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('$prefix-${hit.kind.name}-${hit.id}'),
    leading: Icon(_SearchResultsState.kindIcon(hit.kind)),
    title: Text(hit.title),
    subtitle: Text(
      [
        hit.subtitle,
        _statusWords(context),
      ].where((s) => s.isNotEmpty).join(' · '),
    ),
    trailing: hit.exact
        ? const Icon(SolarIconsBold.checkCircle, size: 18)
        : null,
    // Opened over Search, so Back comes back to the list.
    onTap: () => openPage(context, hit.route),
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
        for (final h in hits) _HitTile(h, prefix: 'recent'),
      ]),
    );
  }
}
