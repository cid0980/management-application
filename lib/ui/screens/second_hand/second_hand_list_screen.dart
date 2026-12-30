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
    final now = DateTime.now();
    final counts = stockTabCounts(all, query: _query, now: now);
    // Phones bought with no selling price wait for an admin to set one
    // (owner, 2026-12-21): a strip on top says how many, Show lists them.
    final waiting = [
      for (final d in stockRows(all, tab: StockTab.all, query: _query))
        if (d.needsPrice) d,
    ];
    final waitingOnly = _waitingOnly && waiting.isNotEmpty;
    final rows = waitingOnly
        ? waiting
        : stockRows(all, tab: _tab, query: _query, now: now);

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
                        StockTab.keptLong,
                      ])
                        _Segment(
                          key: Key('stock-tab-${t.name}'),
                          label: stockTabLabel(context, t),
                          count: counts[t] ?? 0,
                          warn: t == StockTab.keptLong && (counts[t] ?? 0) > 0,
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
            // Buy phone is the + above the bottom bar (see ActionDial).
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// All / In stock / Sold / Kept long in one row that slides when it is too
/// long for the phone.
class _Segments extends StatelessWidget {
  const _Segments({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final (i, c) in children.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          c,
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
    this.warn = false,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;

  /// Red words and line: phones that have sat too long.
  final bool warn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = selected
        ? GreenWhite.onGreen
        : warn
        ? GreenWhite.lossInk
        : GreenWhite.ink;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? GreenWhite.green : GreenWhite.surfaceMuted,
        shape: StadiumBorder(
          side: BorderSide(
            color: warn && !selected
                ? GreenWhite.lossInk.withValues(alpha: 0.45)
                : GreenWhite.edge,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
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
                            : warn
                            ? GreenWhite.lossInk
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

/// One phone (owner's look Q1, 2026-12-30): a big photo down the left side
/// with the grade on its corner, the name, RAM and storage in their own
/// boxes, the price with its profit beside it, and one small line. Only what
/// is wrong gets a colour. The IMEI and the label are found by search and
/// stand on the phone's own page.
class _StockCard extends StatelessWidget {
  const _StockCard({required this.device, required this.now});

  final SecondHandDevice device;
  final DateTime now;

  static const double _photoWidth = 116;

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
    final onHand = !device.isSold && !device.givenBack;
    final days = onHand ? daysInStock(device, now) : null;
    final stale = isStale(device, now);
    final battery = onHand ? device.batteryHealth : null;
    final batteryLow = battery != null && battery < 85;
    final canSwipe =
        callUri(device.isSold ? device.buyerPhone : device.sellerPhone) != null;
    // The canvas's A and C (owner, 2026-12-15); B a deeper green, D red.
    final gradeColour = switch (grade) {
      'A' || 'A+' => GreenWhite.green,
      'B' => GreenWhite.greenInk,
      'C' => GreenWhite.gradeC,
      _ => colours.stop,
    };
    final name = [
      device.brand,
      device.model,
    ].where((p) => p.isNotEmpty).join(' ');
    // The small line: nothing in it is wrong, so none of it has a colour.
    final quiet = [
      if (device.colour.isNotEmpty) device.colour,
      if (days != null && !stale) l10n.stockDays(days),
      if (battery != null && !batteryLow) l10n.batteryHealthValue(battery),
    ].join(' · ');
    final warnings = [
      if (onHand && device.needsPrice)
        StatusPill(
          l10n.needsPrice,
          color: colours.wait,
          soft: colours.waitSoft,
          icon: SolarIconsOutline.tagPrice,
        ),
      if (device.givenBack)
        StateChip(status: device.status, givenBack: true)
      // On the shelf it goes without saying; being repaired is said.
      else if (onHand && device.stockState != kAvailable)
        StateChip(status: device.status),
      if (batteryLow) _BatteryPill(percent: battery),
      if (stale && days != null)
        StatusPill(
          l10n.stockDays(days),
          color: colours.wait,
          soft: colours.waitSoft,
          icon: SolarIconsOutline.clockCircle,
        ),
      // Bought with "Seller has no ID" tapped (owner, 2026-12-24).
      if (onHand && device.sellerHadNoId && !device.hasIdProof)
        StatusPill(
          l10n.sellerNoIdBadge,
          key: Key('no-id-${device.id}'),
          color: colours.wait,
          soft: colours.waitSoft,
          icon: SolarIconsOutline.userCross,
        ),
    ];

    // Square: the swipe around it gives the card its corners and its line,
    // so the colour slides out of the same card.
    return Material(
      color: GreenWhite.surface,
      textStyle: theme.textTheme.bodyMedium?.copyWith(height: 1.21),
      child: InkWell(
        onTap: () => context.go('/inventory/second-hand/${device.id}'),
        child: Stack(
          children: [
            // As tall as the words beside it.
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: _photoWidth,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  border: BorderDirectional(
                    end: BorderSide(color: GreenWhite.line),
                  ),
                ),
                // The front photo, so the phone is known at a glance.
                // Downloaded once and kept on the phone (PhotoBytes), not
                // again on every scroll.
                child: hasPicture
                    ? ShopPhotoImage(
                        photo,
                        key: Key('stock-thumb-${device.id}'),
                      )
                    : const Center(
                        child: Icon(
                          SolarIconsOutline.smartphone,
                          size: 34,
                          color: GreenWhite.greenInk,
                        ),
                      ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 118,
                minWidth: double.infinity,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  _photoWidth + 12,
                  11,
                  18,
                  11,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.ink,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (device.memory.isNotEmpty) ...[
                      const SizedBox(height: 7),
                      _MemoryBoxes(device),
                    ],
                    const SizedBox(height: 8),
                    if (device.isSold)
                      // Realised, not expected: what it actually went out at.
                      Text(
                        margins
                            ? l10n.soldMade(
                                formatIndianNumber(device.soldPrice ?? 0),
                                formatIndianNumber(costing.realisedProfit ?? 0),
                              )
                            : l10n.soldFor(
                                formatIndianNumber(device.soldPrice ?? 0),
                              ),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: GreenWhite.ink,
                        ),
                      )
                    else if (onHand && device.needsPrice)
                      Text(
                        l10n.noPriceYet,
                        key: Key('no-price-${device.id}'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: colours.wait,
                        ),
                      )
                    else if (onHand)
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            rupees(costing.askingPrice),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: GreenWhite.ink,
                            ),
                          ),
                          // No price yet, no profit to show: it read as a
                          // loss of the whole cost (R-116).
                          if (margins)
                            ProfitPill(profit: costing.expectedProfit),
                        ],
                      ),
                    if (quiet.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        quiet,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: GreenWhite.inkMuted,
                        ),
                      ),
                    ],
                    if (warnings.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(spacing: 4, runSpacing: 4, children: warnings),
                    ],
                  ],
                ),
              ),
            ),
            // The card slides: right rings, left writes on WhatsApp.
            if (canSwipe)
              const PositionedDirectional(
                end: 7,
                top: 0,
                bottom: 0,
                child: Center(child: SwipeGrip()),
              ),
            // The grade fills the card's own corner, over the picture's
            // edge; the card's clip gives it the curve, so they always fit.
            if (grade != null)
              Positioned(
                left: 0,
                top: 0,
                child: Container(
                  key: Key('stock-grade-${device.id}'),
                  constraints: const BoxConstraints(minWidth: 28),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.fromLTRB(9, 3, 9, 4),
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
                      fontSize: 13,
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

/// RAM and storage, each in a box with its name. A record from before the two
/// were asked apart has one answer, so one box.
class _MemoryBoxes extends StatelessWidget {
  const _MemoryBoxes(this.device);

  final SecondHandDevice device;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // An old "8/128" says both; anything else stays as it was written.
    final both = device.ram.isEmpty && device.rom.isEmpty
        ? RegExp(
            r'^(\d+)\s*(?:GB)?\s*/\s*(\d+)\s*(?:GB)?$',
            caseSensitive: false,
          ).firstMatch(device.memory.trim())
        : null;
    final boxes = both != null
        ? [(l10n.optionRam, '${both[1]}GB'), (l10n.stkStorage, '${both[2]}GB')]
        : device.ram.isEmpty && device.rom.isEmpty
        ? [(l10n.fieldVariant, device.memory)]
        : [
            if (device.ram.isNotEmpty) (l10n.optionRam, device.ram),
            if (device.rom.isNotEmpty) (l10n.stkStorage, device.rom),
          ];
    return Row(
      children: [
        for (final (i, (label, value)) in boxes.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(9, 4, 6, 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: GreenWhite.edge),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: GreenWhite.greenInk,
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: GreenWhite.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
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
