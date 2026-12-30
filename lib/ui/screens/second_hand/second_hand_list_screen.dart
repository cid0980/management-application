import '../../widgets/rise_in.dart';
import '../../../data/shop_photos.dart';

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../widgets/shop_photo_image.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/second_hand_repository.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/labels/intake_prefill.dart';
import '../../../domain/inventory/stock_list.dart';
import '../../../domain/inventory/stock_state.dart' show kAvailable;
import '../../theme/app_theme.dart';
import '../../widgets/field_help.dart';
import 'purchase_drafts.dart';
import 'second_hand_form_sheet.dart';
import 'stock_badges.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/display_labels.dart';
import '../../../domain/common/contact_links.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/margins.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shop_ui.dart';
import '../../../domain/common/money.dart';
import '../../widgets/loading.dart';
import '../../widgets/tab_header.dart';
import '../../theme/green_white.dart';

/// THE STOCK LIST
///
/// Three tabs, because the shop has three answers to "can I sell this", and a
/// search box over everything printed on the row — including the IMEI and the
/// label number, which is what someone holding the phone actually has to go
/// on.
///
/// Which rows appear, in what order, and what the tab counts say are all in
/// `stock_list.dart`. This widget draws them.
class SecondHandListScreen extends StatefulWidget {
  const SecondHandListScreen({super.key});

  @override
  State<SecondHandListScreen> createState() => _SecondHandListScreenState();
}

class _SecondHandListScreenState extends State<SecondHandListScreen> {
  StockTab _tab = SearchMemory.filter(
    'mobiles',
    StockTab.values,
    StockTab.available,
  );

  /// The strip's Show: only the phones waiting for a selling price.
  bool _waitingOnly = false;
  String _query = SearchMemory.read('mobiles');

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
      if (mounted) openPurchaseSheet(context, prefill: prefill);
    });
  }

  @override
  Widget build(BuildContext context) {
    _maybeOpenFromScan();
    final repo = context.watch<SecondHandRepository>();
    final l10n = context.l10n;

    final all = repo.devices;
    final counts = stockTabCounts(all, query: _query);
    // Phones bought with no selling price wait for an admin to set one
    // (owner, 2026-12-21): a strip on top says how many, Show lists them.
    final waiting = [
      for (final d in stockRows(all, tab: StockTab.all, query: _query))
        if (d.needsPrice) d,
    ];
    final waitingOnly = _waitingOnly && waiting.isNotEmpty;
    final rows = waitingOnly
        ? waiting
        : stockRows(all, tab: _tab, query: _query);
    final value = stockValue(all);
    final now = DateTime.now();

    final Widget body;
    if (repo.error != null) {
      // A failed load says so. An empty shelf and a broken query look
      // identical otherwise, and staff read both as "no stock".
      body = ErrorState(
        title: l10n.stockCouldNotBeLoaded,
        detail: repo.error!,
        onRetry: repo.load,
      );
    } else if (repo.loading && all.isEmpty) {
      body = LoadingWords(first: context.l10n.loadingPhones);
    } else {
      body = FadeIn(
        child: ListView(
          // Clear of the Buy phone button, so the last phone can be tapped.
          // The page runs on under the floating dock.
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            MediaQuery.paddingOf(context).bottom + 120,
          ),
          children: riseEach([
            Row(
              children: [
                Expanded(
                  child: _Segments(
                    key: const Key('mobiles-tabs'),
                    children: [
                      // All first in every filter bar (owner, 2026-12-12).
                      for (final t in const [
                        StockTab.all,
                        StockTab.available,
                        StockTab.sold,
                      ])
                        _Segment(
                          key: Key('stock-tab-${t.name}'),
                          label: stockTabLabel(context, t),
                          count: counts[t] ?? 0,
                          selected: t == _tab && !waitingOnly,
                          onTap: () => setState(() {
                            SearchMemory.keepFilter('mobiles', t.name);
                            _tab = t;
                            _waitingOnly = false;
                          }),
                        ),
                    ],
                  ),
                ),
                HelpButton(
                  title: l10n.helpStockTabsTitle,
                  body: l10n.helpStockTabs,
                  icon: SolarIconsOutline.infoCircle,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const PurchaseDraftsLine(),
            if (waiting.isNotEmpty)
              _WaitingForPriceLine(
                phones: waiting,
                showing: waitingOnly,
                onTap: () => setState(() => _waitingOnly = !waitingOnly),
              ),
            if (rows.isEmpty)
              EmptyState(
                icon: _query.isEmpty
                    ? SolarIconsOutline.smartphone
                    : SolarIconsOutline.magnifier,
                title: _query.isEmpty
                    ? l10n.nothingInTab(stockTabLabel(context, _tab))
                    : l10n.noMatchFor(_query),
                detail: _query.isEmpty
                    ? l10n.takeAHandsetIn
                    : l10n.stockSearchCovers,
              )
            else
              for (final (i, d) in rows.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                // Right rings, left writes on WhatsApp (owner, 2026-12-22):
                // the seller while the phone is here, the buyer once sold.
                SwipeToContact(
                  id: d.id,
                  phone: d.isSold ? d.buyerPhone : d.sellerPhone,
                  outline: GreenWhite.line,
                  message: () => l10n.waHello(
                    d.isSold ? d.buyerName : d.sellerName,
                    shopNameOf(context),
                  ),
                  child: _StockCard(device: d, now: now),
                ),
              ],
          ]),
        ),
      );
    }

    final margins = canSeeMargins(context);
    // Green and white: the owner's pick D (2026-12-15), this page only.
    return Scaffold(
      backgroundColor: GreenWhite.page,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabHeader(
            key: const Key('mobiles-search'),
            title: l10n.tabMobiles,
            look: TabHeaderLook.greenWhite,
            location: '/inventory/second-hand',
            memoryKey: 'mobiles',
            hint: l10n.searchStock,
            onChanged: (v) => setState(() => _query = v),
            // What the shop's money is in: everything on the shelf and on
            // the bench — not the same number as the In stock tab, so it
            // says "on hand". Cost and profit are the owner's.
            summaryKey: const Key('mobiles-summary'),
            // Two lines, each made smaller before it is ever cut: on one the
            // profit at the end was lost (owner, 2026-12-15).
            summary: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${l10n.tabHeaderOnHand(value.count)} · ',
                        ),
                        // The asking total says what it is (it read as a bare
                        // "₹0" after the restyle).
                        headerFigure(
                          l10n.stockSellingFor(
                            formatIndianNumber(value.asking),
                          ),
                          color: GreenWhite.ink,
                        ),
                      ],
                    ),
                    maxLines: 1,
                  ),
                ),
                if (margins)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: l10n.tabHeaderPaid(
                              formatIndianNumber(value.cost),
                            ),
                          ),
                          if (value.count > 0) ...[
                            const TextSpan(text: ' · '),
                            headerFigure(
                              '${value.expectedProfit < 0 ? '−' : '+'}'
                              '${rupees(value.expectedProfit.abs())}',
                              color: value.expectedProfit < 0
                                  ? GreenWhite.lossInk
                                  : GreenWhite.greenInk,
                            ),
                          ],
                        ],
                      ),
                      maxLines: 1,
                    ),
                  ),
              ],
            ),
            // Buy phone is the + above the bottom bar (see ActionDial).
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// In stock / Sold / All as one white bar, the open one dark.
class _Segments extends StatelessWidget {
  const _Segments({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: GreenWhite.surface,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Row(
      children: [
        for (final (i, c) in children.indexed) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(child: c),
        ],
      ],
    ),
  );
}

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = selected ? GreenWhite.onGreen : GreenWhite.ink;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? GreenWhite.green : GreenWhite.surfaceMuted,
        shape: const StadiumBorder(side: BorderSide(color: GreenWhite.edge)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: label,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: '  $count',
                      style: TextStyle(
                        fontSize: 12,
                        color: selected
                            ? GreenWhite.onGreen.withValues(alpha: 0.85)
                            : GreenWhite.inkMuted,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                style: TextStyle(fontSize: 14, color: ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One phone: its picture with the grade on it, the name and memory, the
/// IMEI and label, the price — and, for the owner, cost and profit — and how
/// long it has been in the shop.
class _StockCard extends StatelessWidget {
  const _StockCard({required this.device, required this.now});

  final SecondHandDevice device;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colours = context.shopColors;
    final l10n = context.l10n;
    final costing = device.costing;
    final grade = device.grade;
    final photo = device.frontPhoto;
    // The form still records a placeholder for a photo slot; only a real web
    // address is drawn as a picture.
    final hasPicture = photo != null && isShopPhoto(photo);
    final margins = canSeeMargins(context);
    final days = daysInStock(device, now);
    final stale = isStale(device, now);
    // The canvas's A and C (owner, 2026-12-15); B a deeper green, D red.
    final gradeColour = switch (grade) {
      'A' || 'A+' => GreenWhite.green,
      'B' => GreenWhite.greenInk,
      'C' => GreenWhite.gradeC,
      _ => colours.stop,
    };

    const small = TextStyle(fontSize: 12, color: GreenWhite.inkMuted);
    // Line 2 is colour and IMEI only; the label stays findable by search
    // and on the phone's own page (owner, 2026-12-09).
    final details = [if (device.colour.isNotEmpty) device.colour].join(' · ');

    // Three lines: what it is, how to find it, what it sells for — so a
    // phone screen shows five or six handsets at once.
    // Board Mobiles: white, radius 16, the board's line height; a thin
    // outline now the page is white too (pick D).
    // Square: the swipe around it gives the card its round corners and its
    // outline, so the colour slides out of the same card (as on Repairs).
    return Material(
      // Square: the swipe around it gives the card its corners and its line,
      // so the colour slides out of the same card.
      color: GreenWhite.surface,
      textStyle: theme.textTheme.bodyMedium?.copyWith(height: 1.21),
      child: InkWell(
        onTap: () => context.go('/inventory/second-hand/${device.id}'),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Board Mobiles: a 64 x 72 picture.
                  SizedBox(
                    width: 64,
                    height: 72,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        color: GreenWhite.surfaceMuted,
                        foregroundDecoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: GreenWhite.edge),
                        ),
                        // The front photo, so the phone is known at a
                        // glance. Downloaded once and kept on the phone
                        // (PhotoBytes), not again on every scroll.
                        child: hasPicture
                            ? ShopPhotoImage(
                                photo,
                                key: Key('stock-thumb-${device.id}'),
                              )
                            : const Center(
                                child: Icon(
                                  SolarIconsOutline.smartphone,
                                  size: 24,
                                  color: Color(0xFF6FA862),
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          // "iPhone 13 · 128 GB": the storage after a dot.
                          [
                            [
                              device.brand,
                              device.model,
                            ].where((p) => p.isNotEmpty).join(' '),
                            if (device.memory.isNotEmpty) device.memory,
                          ].where((p) => p.isNotEmpty).join(' · '),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        // Label · colour · IMEI on one line (owner, 2026-12-09):
                        // the whole IMEI when it fits, else its first 8 digits.
                        if (details.isNotEmpty || device.imei.isNotEmpty)
                          LayoutBuilder(
                            builder: (context, box) {
                              String line(String imei) => [
                                if (details.isNotEmpty) details,
                                if (imei.isNotEmpty) 'IMEI $imei',
                              ].join(' · ');
                              double width(String t) {
                                final painter = TextPainter(
                                  text: TextSpan(text: t, style: small),
                                  textDirection: Directionality.of(context),
                                  textScaler: MediaQuery.textScalerOf(context),
                                  maxLines: 1,
                                )..layout();
                                final w = painter.width;
                                painter.dispose();
                                return w;
                              }

                              var text = line(device.imei);
                              if (width(text) > box.maxWidth &&
                                  device.imei.length > 8) {
                                text = line('${device.imei.substring(0, 8)}…');
                              }
                              // Still too long: shrink a little rather than cut
                              // the 8 digits.
                              return FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(text, maxLines: 1, style: small),
                              );
                            },
                          ),
                        const SizedBox(height: 4),
                        if (device.givenBack)
                          StateChip(status: device.status, givenBack: true)
                        else if (device.isSold)
                          // Realised, not expected: what it actually went out at.
                          Text(
                            margins
                                ? l10n.soldMade(
                                    formatIndianNumber(device.soldPrice ?? 0),
                                    formatIndianNumber(
                                      costing.realisedProfit ?? 0,
                                    ),
                                  )
                                : l10n.soldFor(
                                    formatIndianNumber(device.soldPrice ?? 0),
                                  ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colours.done,
                            ),
                          )
                        else ...[
                          // The price on its own line, the small facts under it
                          // (board Mobiles).
                          if (device.needsPrice)
                            Text(
                              l10n.noPriceYet,
                              key: Key('no-price-${device.id}'),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: colours.wait,
                              ),
                            )
                          else
                            Text(
                              rupees(costing.askingPrice),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // No price yet, no profit to show: it read as
                              // a loss of the whole cost (R-116).
                              if (margins && !device.needsPrice)
                                ProfitPill(profit: costing.expectedProfit),
                              if (device.batteryHealth != null)
                                _BatteryPill(percent: device.batteryHealth!),
                              // On the shelf it goes without saying; any other
                              // state is said in words.
                              if (device.needsPrice)
                                StatusPill(
                                  l10n.needsPrice,
                                  color: colours.wait,
                                  soft: colours.waitSoft,
                                  icon: SolarIconsOutline.tagPrice,
                                ),
                              // On the shelf it goes without saying; any other
                              // state (being repaired) is said in words.
                              if (device.stockState != kAvailable)
                                StateChip(status: device.status),
                              // Bought with "Seller has no ID" tapped
                              // (owner, 2026-12-24).
                              if (device.sellerHadNoId && !device.hasIdProof)
                                StatusPill(
                                  l10n.sellerNoIdBadge,
                                  key: Key('no-id-${device.id}'),
                                  color: colours.wait,
                                  soft: colours.waitSoft,
                                  icon: SolarIconsOutline.userCross,
                                ),
                              if (days != null)
                                StatusPill(
                                  l10n.stockDays(days),
                                  // Board: slate while fresh, amber once stale.
                                  color: stale
                                      ? colours.wait
                                      : const Color(0xFF1F7A12),
                                  soft: stale
                                      ? colours.waitSoft
                                      : GreenWhite.soft,
                                  icon: SolarIconsOutline.clockCircle,
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (callUri(
                        device.isSold ? device.buyerPhone : device.sellerPhone,
                      ) !=
                      null) ...[
                    const SizedBox(width: 8),
                    const SizedBox(
                      height: 72,
                      child: Center(child: SwipeGrip()),
                    ),
                  ],
                ],
              ),
            ),
            // The grade fills the card's own corner, over the picture's
            // edge; the card's clip gives it the curve, so they always fit.
            if (grade != null)
              Positioned(
                left: 0,
                top: 0,
                child: Container(
                  key: Key('stock-grade-${device.id}'),
                  constraints: const BoxConstraints(minWidth: 26),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
                  decoration: BoxDecoration(
                    color: gradeColour,
                    borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(10),
                    ),
                  ),
                  child: Text(
                    grade,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Battery health, green when good, amber when it wants a mention, red when
/// the battery will need replacing soon.
class _BatteryPill extends StatelessWidget {
  const _BatteryPill({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final c = context.shopColors;
    final (Color fg, Color soft) = percent >= 85
        ? (c.good, c.goodSoft)
        : percent >= 75
        ? (c.wait, c.waitSoft)
        : (c.stop, c.stopSoft);
    return StatusPill(
      '$percent%',
      color: fg,
      soft: soft,
      icon: SolarIconsOutline.batteryHalf,
    );
  }
}

/// "2 phones wait for a price": the same strip as the kept drafts above it,
/// in amber. Tapped, the list shows only those phones; tapped again, or a tab
/// tapped, it goes back (owner's pick C, 2026-12-21).
class _WaitingForPriceLine extends StatelessWidget {
  const _WaitingForPriceLine({
    required this.phones,
    required this.showing,
    required this.onTap,
  });

  final List<SecondHandDevice> phones;
  final bool showing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colours = context.shopColors;
    final names = phones.map((d) => d.title).join(', ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: colours.waitSoft,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: const Key('waiting-for-price'),
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            child: Row(
              children: [
                Icon(SolarIconsOutline.tagPrice, size: 20, color: colours.wait),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.phonesWaitForPrice(phones.length),
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: colours.wait,
                        ),
                      ),
                      Text(
                        names,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: GreenWhite.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  showing ? l10n.showAllPhones : l10n.showWord,
                  key: const Key('waiting-for-price-show'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colours.wait,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
