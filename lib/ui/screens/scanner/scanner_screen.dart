import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../widgets/field_help.dart';
import '../../widgets/rise_in.dart';
import '../../../domain/common/money.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/label_repository.dart';
import '../../../data/product_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/labels/shop_match.dart';
import '../../../domain/products/product.dart';
import '../../../domain/service/service_order.dart';
import '../../widgets/shop_ui.dart' show FieldLabel, PickTile;
import '../../../domain/devices/tac_registry.dart';
import '../../../domain/inventory/imei.dart';
import '../../../domain/labels/intake_prefill.dart';
import '../../../domain/labels/label_entry.dart';
import '../../../domain/labels/scan_resolution.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/display_labels.dart';
import '../../widgets/barcode_scan.dart';
import '../../shell/plus_room.dart';
import '../../widgets/page_buttons.dart';
import '../second_hand/send_stock_to_repair.dart';
import '../../theme/shop_icons.dart';

/// THE SCANNER
///
/// Three modes, because the scanner is used for three jobs: find the record a
/// sticker belongs to, take a phone in for repair, or buy one. The mode decides
/// what a scan *does*; it never decides what the code *is*.
///
/// That separation is the fix for the bug this page is named after. Scanning
/// the back of a phone in label mode used to return "not found", staff read it
/// as "the sticker was never printed", and printed a second one. Now the code
/// is classified first — 14 to 16 digits is an IMEI, full stop — so label mode
/// can answer "that is an IMEI, did you mean to start an intake".
///
/// **Typing the number is a first-class way in, not a fallback.** Stickers get
/// scratched, phones get scanned through a case, and the camera needs a
/// permission that is not always there. Someone holding a label can always
/// read the number out.
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key, this.code});

  /// A code the camera has already read (Home's scan button): looked up as
  /// soon as the page opens.
  final String? code;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final _code = TextEditingController();
  ScannerMode _mode = ScannerMode.label;
  ScanOutcome? _outcome;

  /// What the shop's own records have for the code: asked before the model
  /// table is shown, so a phone that is here opens its page (owner,
  /// 2026-12-24).
  ShopMatch? _match;

  /// Waiting on the server for an older label or the phone model.
  bool _looking = false;

  /// The answer, scrolled into view once it is there. On a phone the
  /// keyboard covers the bottom of the page, and an answer drawn under it
  /// looked as if "Look it up" did nothing (owner, 17 Dec 2026).
  final _answerKey = GlobalKey();

  /// The longest a look-up waits on the server before answering from what
  /// is on the phone.
  static const _patience = Duration(seconds: 8);

  @override
  void initState() {
    super.initState();
    final read = widget.code?.trim() ?? '';
    if (read.isEmpty) return;
    _code.text = read;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scan();
    });
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    if (_looking) return;
    FocusScope.of(context).unfocus();
    setState(() => _looking = true);
    try {
      await _lookUp();
    } finally {
      if (mounted) setState(() => _looking = false);
    }
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final answer = _answerKey.currentContext;
      if (answer == null || !answer.mounted) return;
      Scrollable.ensureVisible(
        answer,
        duration: const Duration(milliseconds: 300),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  Future<void> _lookUp() async {
    final repo = context.read<LabelRepository>();
    final tacs = context.read<TacRegistry>();
    // Only the latest labels are kept on the phone: an older sticker is
    // fetched from the server first. Offline, it resolves from what is here.
    final number = int.tryParse(_code.text.trim());
    if (number != null &&
        _code.text.trim().length <= 8 &&
        repo.byNumber(number) == null) {
      try {
        await repo.fetch(number).timeout(_patience);
      } catch (_) {
        // Not reachable: resolveScan says "not a label we know".
      }
      if (!mounted) return;
    }
    // An IMEI: ask the model table first (one document read), so the result
    // can name the phone. A table that cannot be reached just does not.
    if (looksLikeImei(_code.text)) {
      try {
        await tacs.find(_code.text).timeout(_patience);
      } catch (_) {
        // Too slow or unreachable: the answer comes without the model.
      }
      if (!mounted) return;
    }
    final match = await _inShop(_code.text);
    if (!mounted) return;
    setState(() {
      _match = match;
      _outcome = resolveScan(
        _code.text,
        mode: _mode,
        lookupLabel: repo.byNumber,
        liveRecord: repo.liveRecordFor,
        tacs: tacs,
      );
    });
  }

  /// A store from above the page, or [fallback] when the page is pumped
  /// without it (a test).
  T _readOr<R, T>(T Function(R) read, T fallback) {
    try {
      return read(context.read<R>());
    } on ProviderNotFoundException {
      return fallback;
    }
  }

  /// The shop's phones, repairs and products that answer to [raw]. An older
  /// phone is asked of the server too; offline, what is on this phone.
  Future<ShopMatch> _inShop(String raw) async {
    final devices = <SecondHandDevice>[
      ..._readOr<SecondHandRepository, Iterable<SecondHandDevice>>(
        (r) => r.devices,
        const [],
      ),
    ];
    if (looksLikeImei(raw)) {
      final stock = _readOr<SecondHandRepository, SecondHandRepository?>(
        (r) => r,
        null,
      );
      if (stock != null) {
        try {
          devices.addAll(
            await stock.fetchOlder(imei: normalizeImei(raw)).timeout(_patience),
          );
        } catch (_) {
          // Not reachable: what is on this phone answers.
        }
      }
    }
    return findInShop(
      raw,
      devices: devices,
      repairs: _readOr<ServiceRepository, Iterable<ServiceOrder>>(
        (r) => r.orders,
        const [],
      ),
      products: _readOr<ProductRepository, Iterable<Product>>(
        (r) => r.products,
        const [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: PlusRoom.under(context, const EdgeInsets.all(16)),
      children: riseEach([
        SegmentedButton<ScannerMode>(
          segments: [
            for (final mode in ScannerMode.values)
              ButtonSegment(
                value: mode,
                label: Text(scannerModeLabel(context, mode)),
              ),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() {
            _mode = s.first;
            // The previous result belonged to the previous question.
            _outcome = null;
            _match = null;
          }),
        ),
        const SizedBox(height: 8),
        Text(scannerModeHint(context, _mode), style: theme.textTheme.bodySmall),
        const SizedBox(height: 16),
        // The camera reads the code and hands it to the same resolveScan as
        // the box below, so nothing about what a code means lives in the
        // camera path.
        FilledButton.icon(
          key: const Key('scan-camera'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(64),
            shape: const StadiumBorder(),
          ),
          onPressed: () async {
            final code = await scanOneBarcode(context);
            if (code == null || !mounted) return;
            _code.text = code;
            _scan();
          },
          icon: const Icon(ShopIcons.scan, size: 28),
          label: Text(context.l10n.scanWithCamera),
        ),
        const SizedBox(height: 16),
        Text(context.l10n.scanOrType, style: theme.textTheme.bodySmall),
        const SizedBox(height: 16),
        HelpAbove(
          title: context.l10n.labelNumberOrImei,
          body: context.l10n.labelIsFiveDigits,
          child: TextField(
            key: const Key('scan-code'),
            controller: _code,
            keyboardType: TextInputType.number,
            // Already read by the camera: no keyboard over the answer.
            autofocus: (widget.code ?? '').trim().isEmpty,
            decoration: InputDecoration(
              label: FieldLabel(context.l10n.labelNumberOrImei),
            ),
            onSubmitted: (_) => _scan(),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('scan-go'),
          onPressed: _looking ? null : _scan,
          icon: _looking
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(SolarIconsOutline.magnifier),
          label: Text(context.l10n.lookItUp),
        ),
        const SizedBox(height: 16),
        if (_outcome != null)
          KeyedSubtree(
            key: _answerKey,
            child: _Result(
              outcome: _outcome!,
              mode: _mode,
              match: _match ?? const ShopMatch(),
            ),
          ),
      ]),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.outcome,
    required this.mode,
    required this.match,
  });

  final ScanOutcome outcome;
  final ScannerMode mode;
  final ShopMatch match;

  @override
  Widget build(BuildContext context) {
    // A product's barcode is not a label and not an IMEI: the product
    // itself answers, instead of "not a number this shop uses".
    final product = match.product;
    if (product != null &&
        outcome is! ScanOpensRecord &&
        outcome is! ScanIsImei) {
      return _ProductFound(product: product);
    }
    return switch (outcome) {
      ScanOpensRecord(:final view) => _LabelResult(view: view),
      ScanUnknownLabel(:final number) => _Message(
        icon: SolarIconsOutline.questionCircle,
        title: context.l10n.labelNotInRegistry('$number'),
        // The number is on the sticker and is what someone will quote down
        // the phone, so it is said back plainly.
        detail: context.l10n.nothingPrintedUnder,
        action: FilledButton(
          onPressed: () => context.go('/admin/labels'),
          child: Text(context.l10n.openTheRegistry),
        ),
      ),
      ScanIsImei() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The shop's own records first: the phone that is here, the one
          // it had, the repairs on it. The model table comes after.
          _ShopFound(match: match),
          const SizedBox(height: 12),
          _ImeiResult(
            result: outcome as ScanIsImei,
            mode: mode,
            inShop: match.inShop != null,
            inShopDevice: match.inShop,
            openRepair: match.repairs
                .where((o) => !o.closed)
                .fold<ServiceOrder?>(null, (first, o) => first ?? o),
            shopModel: shopModelFor(match),
          ),
        ],
      ),
      ScanUnreadable(:final raw) => _Message(
        icon: SolarIconsOutline.forbiddenCircle,
        title: context.l10n.notANumberShopUses,
        detail: raw.isEmpty
            ? context.l10n.nothingWasScanned
            : context.l10n.scannedNeither(raw),
      ),
    };
  }
}

/// A label that resolved.
class _LabelResult extends StatelessWidget {
  const _LabelResult({required this.view});

  final LabelView view;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entry = view.entry;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.labelNamed('${entry.number}'),
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: 4),
            Text(
              view.title.isEmpty ? context.l10n.noTitleOnLabel : view.title,
              style: theme.textTheme.titleMedium,
            ),
            if (view.subtitle.isNotEmpty) Text(view.subtitle),
            const SizedBox(height: 8),
            Text(
              [
                if (entry.kind != null) labelKindLabel(context, entry.kind),
                if (view.price != null) rupees(view.price),
                if (view.status.isNotEmpty) view.status,
              ].join(' · '),
            ),
            if (view.isStale)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  // The sticker says one thing and the screen says another.
                  // Which is right is not something to leave to a guess.
                  context.l10n.changedSinceStickerFields(
                    view.staleFields.join(', '),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            if (!view.recordExists)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  entry.kind == null
                      ? context.l10n.printedByNewerBuild
                      // The copy on the entry is why this resolves at all.
                      : context.l10n.recordBehindLabelGone,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 12),
            if (view.canOpen)
              WideButton(
                key: const Key('scan-open'),
                filled: true,
                // The record itself, not a summary: staff scan a label because
                // they are holding the phone and have something to do about it.
                onPressed: () => context.go(view.route!),
                icon: SolarIconsOutline.squareArrowRightUp,
                label: context.l10n.openTheKind(
                  labelKindLabel(context, entry.kind).toLowerCase(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// An IMEI. In an intake mode this starts the form; in label mode it is the
/// answer that used to be "not found".
class _ImeiResult extends StatelessWidget {
  const _ImeiResult({
    required this.result,
    required this.mode,
    this.inShop = false,
    this.inShopDevice,
    this.openRepair,
    this.shopModel,
  });

  /// The shop's own phone with this IMEI, when it is in the shop: it goes to
  /// the bench through the one Send to repair step, never as a customer job
  /// (flow review #9).
  final SecondHandDevice? inShopDevice;

  /// An open repair on this IMEI: opened, not made a second time.
  final ServiceOrder? openRepair;

  final ScanIsImei result;
  final ScannerMode mode;

  /// The phone is in the shop now: its page is the main act (above), and
  /// buying it again is not offered.
  final bool inShop;

  /// The brand and model the shop's own records give this phone: what was
  /// checked in the hand, so it goes to the form before the model table's.
  final ({String brand, String model})? shopModel;

  /// What travels to the intake form. A TAC the table does not know sends the
  /// IMEI alone — the form opens either way, just with less filled in.
  String get _query => IntakePrefill.toQuery(
    imei: result.imei,
    brand: (shopModel?.brand ?? '').isNotEmpty
        ? shopModel!.brand
        : result.device?.brand,
    model: (shopModel?.model ?? '').isNotEmpty
        ? shopModel!.model
        : result.device?.model,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final device = result.device;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('IMEI ${result.imei}', style: theme.textTheme.titleMedium),
            if (result.tac != null)
              Text('TAC ${result.tac}', style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(
              device == null
                  // The ordinary case. The form opens anyway, just with less
                  // filled in.
                  ? context.l10n.notInDeviceTable
                  : context.l10n.looksLikeDevice(device.device),
            ),
            if (result.wasLookingForALabel)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  // This sentence is the whole reason the page classifies
                  // before it looks anything up.
                  context.l10n.factoryImeiIntake,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 12),
            // Main act full width, the other right under it (owner,
            // 2026-12-22). Not in the shop: Buy leads. In the shop: the
            // phone's page (above) leads, and only a repair is offered here.
            if (!inShop) ...[
              WideButton(
                key: const Key('scan-intake-purchase'),
                filled: true,
                // The query is built by the module that also reads it, so
                // the two cannot drift apart.
                onPressed: () => context.go('/inventory/second-hand$_query'),
                icon: SolarIconsOutline.smartphone,
                label: context.l10n.buyThisHandset,
              ),
              const SizedBox(height: ButtonGap.between),
            ],
            if (openRepair case final job?)
              WideButton(
                key: const Key('open-repair-job'),
                onPressed: () => context.go('/service/${job.id}'),
                icon: SolarIconsOutline.squareArrowRightUp,
                label: context.l10n.benchOpenJob,
              )
            else if (inShopDevice case final phone?)
              WideButton(
                key: const Key('make-repair-job'),
                onPressed: () => sendStockToRepair(context, phone),
                icon: SolarIconsOutline.addCircle,
                label: context.l10n.benchMakeJob,
              )
            else
              WideButton(
                key: const Key('scan-intake-service'),
                onPressed: () => context.go('/service$_query'),
                icon: SolarIconsOutline.sledgehammer,
                label: context.l10n.startARepair,
              ),
          ],
        ),
      ),
    );
  }
}

/// What the shop's own records have for a scanned IMEI.
class _ShopFound extends StatelessWidget {
  const _ShopFound({required this.match});

  final ShopMatch match;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final here = match.inShop;
    if (match.isEmpty) {
      return Text(
        l10n.scanNotInShop,
        key: const Key('scan-not-in-shop'),
        style: theme.textTheme.titleMedium,
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (here != null) ...[
              Text(l10n.scanInShop, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              PickTile(
                icon: SolarIconsOutline.smartphone,
                title: here.title,
                price: here.askingPrice > 0 ? rupees(here.askingPrice) : null,
                subtitle: phoneStateLabel(context, here),
                onTap: () => context.go('/inventory/second-hand/${here.id}'),
              ),
              WideButton(
                key: const Key('scan-open-phone'),
                filled: true,
                onPressed: () =>
                    context.go('/inventory/second-hand/${here.id}'),
                icon: SolarIconsOutline.squareArrowRightUp,
                label: l10n.scanOpenPhone,
              ),
            ],
            if (match.hadBefore.isNotEmpty) ...[
              if (here != null) const SizedBox(height: 12),
              Text(l10n.scanHadBefore, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              for (final d in match.hadBefore.take(3))
                PickTile(
                  key: Key('scan-had-${d.id}'),
                  icon: SolarIconsOutline.smartphone,
                  title: d.title,
                  subtitle: phoneStateLabel(context, d),
                  onTap: () => context.go('/inventory/second-hand/${d.id}'),
                ),
            ],
            if (match.repairs.isNotEmpty) ...[
              if (here != null || match.hadBefore.isNotEmpty)
                const SizedBox(height: 12),
              Text(l10n.scanRepairsBefore, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              for (final o in match.repairs.take(3))
                PickTile(
                  key: Key('scan-repair-${o.id}'),
                  icon: SolarIconsOutline.sledgehammer,
                  title: o.title,
                  subtitle: [
                    if (o.customerName.trim().isNotEmpty) o.customerName,
                    serviceStatusLabel(context, o.status),
                  ].join(' · '),
                  onTap: () => context.go('/service/${o.id}'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A product's barcode: the product, and its page.
class _ProductFound extends StatelessWidget {
  const _ProductFound({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.scanProductFound, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            PickTile(
              icon: SolarIconsOutline.boxMinimalistic,
              title: product.title,
              price: rupees(product.sellingPrice),
              subtitle: l10n.leftCount(product.stockCount),
              onTap: () => context.go('/products/${product.id}'),
            ),
            WideButton(
              key: const Key('scan-open-product'),
              filled: true,
              onPressed: () => context.go('/products/${product.id}'),
              icon: SolarIconsOutline.squareArrowRightUp,
              label: l10n.scanOpenProduct,
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.detail,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            if (detail != null) ...[
              const SizedBox(height: 8),
              Text(detail!, style: theme.textTheme.bodySmall),
            ],
            if (action != null) ...[const SizedBox(height: 12), action!],
          ],
        ),
      ),
    );
  }
}
