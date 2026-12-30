import '../../widgets/pay_fields.dart';
import '../../widgets/field_help.dart';
import '../../../domain/shops/permissions.dart';
import '../../../data/firestore_errors.dart' show plainError;

import 'package:solar_icons/solar_icons.dart';

import '../../../domain/settings/shop_settings.dart';
import '../../../data/supplier_repository.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../suppliers/suppliers_screen.dart'
    show PurchaseDraft, addSupplierPurchase;
import '../suppliers/supplier_detail_screen.dart' show openSupplier;
import '../../../data/settings_repository.dart';
import '../../widgets/contact_person_form.dart';
import '../../widgets/pay_row.dart' show usualPayHere;
import '../../widgets/pay_note.dart';
import '../../widgets/pay_tiles.dart';
import '../../widgets/supplier_message.dart';

import 'package:go_router/go_router.dart';

import '../../../data/service_repository.dart';
import '../../../data/sales_repository.dart';
import '../../widgets/remove_record.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import '../../../domain/common/dates.dart';
import '../../../app/auth_state.dart';
import '../../../app/nav.dart';

import '../../widgets/detail_layout.dart';
import '../../widgets/photo_strip.dart';
import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../widgets/record_refs.dart';

import '../../../data/label_repository.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/record_label.dart';
import '../../widgets/more_sheet.dart';
import '../../widgets/shop_ui.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../../data/print_server.dart';
import '../../../data/product_repository.dart';
import '../../../domain/labels/label_target.dart';
import '../../../domain/common/money.dart';
import '../../../domain/products/compatible_models.dart';
import '../../../domain/products/product.dart';
import '../../../domain/products/stock_level.dart';
import '../../../domain/products/stock_movement.dart';
import '../../../l10n/rule_messages.dart';
import 'product_form_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/display_labels.dart';
import '../../widgets/margins.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/busy.dart';
import '../../widgets/label_print_sheet.dart';
import '../../../domain/printing/sticker_layout.dart';
import '../../widgets/loading.dart';
import '../../widgets/page_buttons.dart';
import '../../theme/shop_icons.dart';
import '../second_hand/stock_badges.dart' show ProfitPill;

/// The Suppliers pages are the owner's (router: admin only).
bool _canOpenSuppliers(BuildContext context) {
  try {
    return context.read<AuthState>().can(Perm.suppliers);
  } on ProviderNotFoundException {
    return false;
  }
}

/// ONE PRODUCT
///
/// Where stock actually changes, and the only place it can. Four buttons, and
/// each is a movement with a reason: received, sold off the shelf without a
/// bill, damaged, or a stock-take correction.
///
/// The history under them is the point. "The system says three and I have
/// counted five" is the question this page exists to answer, and a count with
/// no history has nothing to say to it.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ProductRepository>();
    final product = repo.byId(id);

    if (product == null) {
      if (repo.loading) {
        return LoadingWords(first: context.l10n.loadingRecord, record: true);
      }
      return EmptyState(
        icon: SolarIconsOutline.magnifier,
        title: context.l10n.noProduct(id),
        detail: context.l10n.deletedShelfLabelNote,
      );
    }

    final theme = Theme.of(context);
    final history = repo.history(id);
    final ledger = countFromMovements(history);
    final suggested = product.suggestedOrder;

    return Scaffold(
      body: DetailList(
        padding: const EdgeInsets.all(16),
        children: [
          // Layout B, as on the handset page (owner, 2026-12-13): the
          // photos on top, the summary over their edge, the rest folded.
          DetailHero(
            photos: product.photos,
            icon: SolarIconsOutline.boxMinimalistic,
            photosKey: const Key('product-hero'),
            summaryKey: const Key('product-summary'),
            summary: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SummaryTitle(product.title),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _LevelPill(level: product.level),
                    if (product.labelNumber != null)
                      StatusPill(
                        context.l10n.labelNamed('${product.labelNumber}'),
                        color: AppTheme.textSecondary,
                        soft: GreenWhite.surfaceMuted,
                        icon: SolarIconsOutline.qrCode,
                      ),
                    if (product.hidden)
                      StatusPill(
                        context.l10n.recHiddenPill,
                        color: AppTheme.textSecondary,
                        soft: GreenWhite.surfaceMuted,
                        icon: SolarIconsOutline.eyeClosed,
                      ),
                  ],
                ),
              ],
            ),
          ),
          FactBoxes([
            (
              context.l10n.inStock,
              '${product.stockCount.toInt()}',
              danger: product.level == StockLevel.outOfStock,
            ),
            (context.l10n.variant, product.variant, danger: false),
            (context.l10n.colour, product.colour, danger: false),
          ]),
          NightAmount(
            keyName: 'money',
            label: context.l10n.sellingPrice,
            amount: rupees(product.sellingPrice),
            side: [
              if (canSeeMargins(context)) ...[
                Text('${context.l10n.costPrice} ${rupees(product.costPrice)}'),
                const SizedBox(height: 4),
                ProfitPill(profit: product.unitProfit),
              ],
            ],
            child: FactBlock(context.l10n.money, {
              if (canSeeMargins(context))
                context.l10n.costPrice: rupees(product.costPrice),
              context.l10n.sellingPrice: rupees(product.sellingPrice),
              if (product.mrp > 0)
                context.l10n.printedMaximum: rupees(product.mrp),
              if (canSeeMargins(context))
                context.l10n.profitPerUnit: rupees(product.unitProfit),
              if (canSeeMargins(context))
                context.l10n.stockAtCost: rupees(product.stockCost),
              context.l10n.stockAtRetail: rupees(product.stockValue),
            }),
          ),
          if (product.needsOrdering)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Card(
                margin: EdgeInsets.zero,
                color: theme.colorScheme.tertiaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    product.level == StockLevel.outOfStock
                        // Zero is a sale the shop cannot make today, not
                        // "nearly gone".
                        ? context.l10n.outOfStockCannotSell
                        : '${context.l10n.atOrBelowReorder('${product.reorderLevel}')}'
                              '${suggested != null && suggested > 0 ? ' · ${context.l10n.suggestedOrder} $suggested' : ''}',
                  ),
                ),
              ),
            ),
          if (ledger != product.stockCount && history.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                // The stored count is what the till reads; the history is what
                // it should add up to. Saying they disagree is more use than
                // picking one to believe.
                context.l10n.historyDisagreesStock(
                  '$ledger',
                  '${product.stockCount}',
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          // Low or out: one tap to tell the supplier, with the number to ask
          // for. WhatsApp opens with the message written; the last tap is
          // the shop's own.
          if (product.needsOrdering) _AskSupplier(product: product),
          // The supplier opens their page (U17); the Suppliers pages are the
          // owner's, so the link is too.
          if (product.supplier.trim().isNotEmpty && _canOpenSuppliers(context))
            Padding(
              padding: const EdgeInsets.only(bottom: ButtonGap.between),
              child: WideButton(
                key: const Key('product-open-supplier'),
                onPressed: () => openSupplier(context, product.supplier.trim()),
                icon: SolarIconsOutline.delivery,
                label: '${context.l10n.supplier}: ${product.supplier}',
              ),
            ),
          FoldGroup(
            children: [
              FoldRow(
                keyName: 'what',
                icon: SolarIconsOutline.boxMinimalistic,
                title: context.l10n.whatItIs,
                summary: [
                  product.brand,
                  product.category,
                ].where((p) => p.isNotEmpty).join(' · '),
                child: FactBlock(context.l10n.whatItIs, {
                  context.l10n.name: product.name,
                  context.l10n.brand: product.brand,
                  context.l10n.category: product.category.isEmpty
                      ? context.l10n.notCategorised
                      : product.category,
                  context.l10n.variant: product.variant,
                  context.l10n.compatibleModels: modelListText(
                    product.compatibleModels,
                  ),
                  context.l10n.colour: product.colour,
                  'SKU': product.sku,
                  context.l10n.supplier: product.supplier,
                }),
              ),
              FoldRow(
                keyName: 'reorder',
                icon: SolarIconsOutline.refresh,
                title: context.l10n.reordering,
                summary: product.reorderLevel > 0
                    ? '${product.reorderLevel}'
                    : context.l10n.noReorderLevelSet,
                child: FactBlock(context.l10n.reordering, {
                  context.l10n.reorderLevel: product.reorderLevel > 0
                      ? '${product.reorderLevel}'
                      // Nothing invents one, so the page says plainly what that
                      // means.
                      : context.l10n.noReorderLevelSet,
                  if (product.reorderQuantity > 0)
                    context.l10n.reorderQuantityLabel:
                        '${product.reorderQuantity}',
                  if (suggested != null)
                    context.l10n.suggestedOrder: '$suggested',
                }),
              ),
              if (product.notes.isNotEmpty)
                FoldRow(
                  keyName: 'notes',
                  icon: SolarIconsOutline.document,
                  title: context.l10n.notes,
                  summary: product.notes.split('\n').first,
                  child: FactBlock(context.l10n.notes, {'': product.notes}),
                ),
              // Adding a photo works as before, from here; the photos
              // themselves are on top.
              FoldRow(
                keyName: 'photos',
                icon: SolarIconsOutline.gallery,
                title: context.l10n.photos,
                summary: '${product.photos.length}',
                child: PhotoStrip(
                  keyPrefix: 'product-photo',
                  photos: product.photos,
                  slots: 2,
                  onAdd: (url) => repo.save(
                    product.copyWith(photos: [...product.photos, url]),
                  ),
                ),
              ),
              FoldRow(
                keyName: 'history',
                icon: SolarIconsOutline.history,
                title: context.l10n.stockHistory,
                summary: history.isEmpty
                    ? context.l10n.noStockHistory
                    : '${history.length}',
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          context.l10n.stockHistory,
                          style: theme.textTheme.titleSmall,
                        ),
                        const Divider(),
                        if (history.isEmpty)
                          Text(
                            context.l10n.noStockHistory,
                            style: theme.textTheme.bodySmall,
                          )
                        else
                          for (final move in history)
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              // Sold on a bill: opens that bill (S10). The bill
                              // page finds an older bill on the server.
                              onTap:
                                  move.kind == StockMoveKind.sold &&
                                      (move.reference ?? '').isNotEmpty
                                  ? () => openPage(
                                      context,
                                      '/sales/${move.reference}',
                                    )
                                  : null,
                              leading: Icon(
                                move.signed > 0
                                    ? SolarIconsOutline.arrowDown
                                    : SolarIconsOutline.arrowUp,
                              ),
                              title: Text(stockMoveLabel(context, move.kind)),
                              subtitle: Text(
                                [
                                  // "Sold on INV-…", not the bill's internal id (FM #32).
                                  ruleText(
                                    context,
                                    withRecordNumber(
                                      context,
                                      move.reason,
                                      move.reference,
                                    ),
                                  ),
                                  // When, and by whom (#41).
                                  [
                                    if (move.at != null)
                                      formatDayTime(move.at!),
                                    if ((move.by ?? '').isNotEmpty)
                                      context.l10n.historyBy(move.by!),
                                  ].join(' · '),
                                ].where((p) => p.isNotEmpty).join('\n'),
                              ),
                              trailing: Text(
                                '${move.signed > 0 ? '+' : '−'}${move.quantity}',
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 90),
        ],
      ),
      bottomNavigationBar: _Actions(product: product),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StepBar(
      key: const Key('product-actions'),
      moreKey: const Key('product-more'),
      moreTitle: l10n.moreProductTitle,
      main: StepAction(
        key: 'product-receive',
        icon: SolarIconsOutline.addCircle,
        label: l10n.receive,
        onTap: () => _move(context, StockMoveKind.received),
      ),
      more: [
        MoreAction(
          key: 'product-stocktake',
          icon: SolarIconsOutline.clipboardCheck,
          label: l10n.stockTake,
          onTap: () => _stockTake(context),
        ),
        MoreAction(
          key: 'product-damaged',
          icon: SolarIconsOutline.trashBinMinimalistic,
          label: l10n.damaged,
          onTap: () => _move(context, StockMoveKind.damaged),
        ),
        if (product.supplier.trim().isNotEmpty)
          MoreAction(
            key: 'message-supplier',
            icon: ShopIcons.whatsapp,
            label: l10n.messageSupplierName(product.supplier),
            onTap: () => messageSupplier(
              context,
              supplier: product.supplier,
              products: [product],
            ),
          ),
        MoreAction(
          key: 'product-edit',
          icon: SolarIconsOutline.pen,
          label: l10n.edit,
          onTap: () => openProductSheet(context, existing: product),
        ),
        MoreAction(
          key: 'product-label',
          icon: SolarIconsOutline.qrCode,
          label: product.labelNumber == null
              ? l10n.assignAndPrintLabel
              : l10n.reprintLabel('${product.labelNumber}'),
          onTap: () => _label(context),
        ),
        // Owner only: deleted when nothing uses it, hidden once it has been
        // sold or fitted (owner's choice, 1 Dec).
        if (_isAdmin(context))
          removeRecordAction(
            context,
            name: product.title,
            hidden: product.hidden,
            inUse: () async => _inUse(context),
            onDelete: () async {
              final repo = context.read<ProductRepository>();
              final router = GoRouter.maybeOf(context);
              await repo.save(product.copyWith(deleted: true));
              router?.go('/products');
            },
            onHide: () => context.read<ProductRepository>().save(
              product.copyWith(hidden: true),
            ),
            onUnhide: () => context.read<ProductRepository>().save(
              product.copyWith(hidden: false),
            ),
          ),
      ],
    );
  }

  static bool _isAdmin(BuildContext context) {
    try {
      return context.read<AuthState>().can(Perm.deleteRecords);
    } on ProviderNotFoundException {
      return false;
    }
  }

  /// Sold on a bill, fitted on a repair, or returned: the product's own
  /// history says so for all time.
  bool _inUse(BuildContext context) {
    final history = context.read<ProductRepository>().history(product.id);
    if (history.any(
      (m) =>
          m.kind == StockMoveKind.sold ||
          m.kind == StockMoveKind.usedOnRepair ||
          m.kind == StockMoveKind.returned,
    )) {
      return true;
    }
    try {
      if (context.read<SalesRepository>().sales.any(
        (s) => s.items.any((i) => i.recordId == product.id),
      )) {
        return true;
      }
    } on ProviderNotFoundException {
      // Not provided in a test.
    }
    try {
      if (context.read<ServiceRepository>().orders.any(
        (o) => o.partsUsed.any((p) => p.productId == product.id),
      )) {
        return true;
      }
    } on ProviderNotFoundException {
      // Not provided in a test.
    }
    return false;
  }

  Future<void> _move(BuildContext context, StockMoveKind kind) async {
    final repo = context.read<ProductRepository>();
    final messenger = ScaffoldMessenger.of(context);

    // The owner's delivery is a purchase: the Suppliers page's one purchase
    // sheet, with this product picked. It moves the stock, sets the cost
    // and asks what was paid, tapped (flow review #10). Staff count it in
    // with no cost, as before.
    if (kind == StockMoveKind.received && _ownerWithSuppliers(context)) {
      await addSupplierPurchase(
        context,
        supplier: product.supplier,
        product: product.title,
      );
      return;
    }

    final picked = await showInputSheet<_MoveResult>(
      context: context,
      askBeforeClose: true,
      builder: (_) => _MovementDialog(
        kind: kind,
        onShelf: product.stockCount,
        supplier: product.supplier,
      ),
    );
    if (picked == null) {
      return;
    }
    final movement = picked.move;

    if (!context.mounted) return;
    // Who did it, for the history (#41).
    String who = '';
    try {
      who = context.read<AuthState>().user?.label ?? '';
    } on ProviderNotFoundException {
      who = '';
    }
    final result = await guardSave(
      context,
      () => repo.move(
        product.id,
        StockMovement(
          kind: movement.kind,
          quantity: movement.quantity,
          reason: movement.reason,
          reference: movement.reference,
          at: movement.at ?? DateTime.now(),
          by: (movement.by ?? '').isNotEmpty ? movement.by : who,
        ),
      ),
    );
    if (result == null) {
      return;
    }
    if (!context.mounted) return;
    // A delivery with a cost is a purchase from that supplier: what it
    // came to, and what was paid now. The rest stays owed.
    final cost = picked.cost;
    if (result.allowed && cost != null) {
      try {
        final suppliers = context.read<SupplierRepository>();
        await suppliers.add(
          cost.toPurchase(
            id: suppliers.newId(),
            byName: who,
            productName: '${product.name} × ${movement.quantity}',
          ),
        );
      } on ProviderNotFoundException {
        // No supplier ledger here (a test, the tour): the stock still went in.
      } catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(plainError(e))));
      }
    }
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.allowed
              ? context.l10n.nowOnTheShelf('${result.newCount}')
              // A refusal is an ordinary thing at a counter: the count is
              // untouched and the message says what to do instead.
              : ruleText(context, result.message!),
        ),
      ),
    );
  }

  Future<void> _stockTake(BuildContext context) async {
    final repo = context.read<ProductRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final l10n = context.l10n;

    final counted = await showInputSheet<int>(
      context: context,
      builder: (_) => _StockTakeDialog(recorded: product.stockCount),
    );
    if (counted == null) {
      return;
    }

    if (!context.mounted) return;
    final result = await guardSave(
      context,
      () => repo.stockTake(
        product.id,
        counted: counted,
        reason: 'Counted $counted on the shelf',
      ),
    );
    if (result == null) {
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.allowed
              ? counted == product.stockCount
                    // Nothing moved, so nothing was written — and saying so is
                    // better than a line in the history that looks like a change.
                    ? l10n.stockCountMatched
                    : l10n.stockCorrectedTo(counted)
              : ruleTextIn(lang, result.message!),
        ),
      ),
    );
  }

  /// Through the registry, which is the only thing that mints a number.
  /// "Printing…" over the screen while the label goes out.
  /// Which design and how many copies are asked first; closing that sheet
  /// prints nothing.
  Future<void> _label(BuildContext context) async {
    final choice = await pickLabelPrint(context, StickerUse.product);
    if (choice == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final stopped = context.l10n.printStopped;
    await whileBusy(
      context,
      _sendLabel(context, choice),
      label: context.l10n.printingNow,
      // Cancel always says so: the sticker can be printed again from here.
      onCancel: () {
        messenger.showSnackBar(
          SnackBar(
            content: Text(stopped),
            persist: true,
            showCloseIcon: true,
            duration: const Duration(minutes: 10),
          ),
        );
      },
    );
  }

  Future<void> _sendLabel(BuildContext context, LabelPrintChoice choice) async {
    final labels = context.read<LabelRepository>();
    final printer = context.read<PrintServer>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    // Never silent: a number that could not be given is said (record_label).
    final result = await sendRecordLabel(
      labels: labels,
      printer: printer,
      kind: LabelTargetKind.product,
      recordId: product.id,
      lang: lang,
      job: (entry, view) => LabelPrintJob(
        number: entry.number,
        title: view?.title ?? product.title,
        subtitle: view?.subtitle ?? '',
        price: view?.price ?? product.sellingPrice,
      ),
      choice: choice,
      known: product.labelNumber,
    );
    showRecordLabelMessage(messenger, l10n, result);
  }
}

/// Owns its controllers, because the dialog's widgets keep rebuilding while
/// the route animates out.
class _MovementDialog extends StatefulWidget {
  const _MovementDialog({
    required this.kind,
    required this.onShelf,
    this.supplier = '',
  });

  final StockMoveKind kind;
  final int onShelf;

  /// The product's usual supplier: a delivery is assumed to come from them.
  final String supplier;

  @override
  State<_MovementDialog> createState() => _MovementDialogState();
}

/// What the movement sheet hands back: the stock movement, and (for a
/// delivery the owner put a cost on) the purchase to record with it.
class _MoveResult {
  const _MoveResult(this.move, this.cost);

  final StockMovement move;
  final PurchaseDraft? cost;
}

class _MovementDialogState extends State<_MovementDialog> {
  final _quantity = TextEditingController();
  final _reason = TextEditingController();
  final _cost = TextEditingController();
  final _paid = TextEditingController();
  final _payNote = TextEditingController();
  late String _supplier = widget.supplier.trim();

  /// How the paid-now part went: the shop's usual way to pay (owner,
  /// 2026-12-29), else nothing: tapped (owner, 2026-12-30).
  late String? _method = usualPayHere(context)?.method;
  String? _methodError;
  String? _costError;

  /// Only the owner sees what the supplier is owed.
  bool get _canCost {
    try {
      context.read<SupplierRepository>();
      return context.read<AuthState>().can(Perm.stockInCost);
    } on ProviderNotFoundException {
      return false;
    }
  }

  bool _opened = false;

  /// The stock rules' answer, said in the sheet with what was typed kept
  /// (FM #52), against the field it is about.
  String? _quantityError;
  String? _reasonError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    // Here, not in initState: the words are not there yet then (B-2).
    // A delivery of this product is most likely from its supplier: said in
    // the reason already, and changed by picking another below.
    if (widget.kind == StockMoveKind.received &&
        widget.supplier.trim().isNotEmpty) {
      _reason.text = _fromSupplier(widget.supplier.trim());
    }
  }

  /// A new supplier, in the one form for it.
  Future<void> _addSupplier(String typed) async {
    final name = await addContactPerson(
      context,
      ContactKind.supplier,
      settings: context.read<SettingsRepository>(),
      typed: typed,
    );
    if (name == null || !mounted) return;
    setState(() {
      _supplier = name;
      _reason.text = _fromSupplier(name);
      _reasonError = null;
    });
  }

  String _fromSupplier(String name) => context.l10n.receivedFromSupplier(name);

  @override
  void dispose() {
    _quantity.dispose();
    _reason.dispose();
    _cost.dispose();
    _paid.dispose();
    _payNote.dispose();
    super.dispose();
  }

  /// Something typed: closing would lose it (flow review 47). The reason
  /// filled in from the supplier is not typed.
  bool get _typed {
    final reason = _reason.text.trim();
    return [_quantity, _cost, _paid].any((c) => c.text.trim().isNotEmpty) ||
        (reason.isNotEmpty &&
            (_supplier.isEmpty || reason != _fromSupplier(_supplier)));
  }

  @override
  Widget build(BuildContext context) =>
      AskBeforeClose(typed: () => _typed, child: _sheet(context));

  Widget _sheet(BuildContext context) => InputSheet(
    title: Text(stockMoveLabel(context, widget.kind)),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      // A two-line message pushes the next box down instead of running into
      // its label (#40).
      spacing: 14,
      children: [
        BigBox(
          controller: _quantity,
          child: TextField(
            textInputAction: TextInputAction.next,
            key: const Key('move-quantity'),
            inputFormatters: wholeNumberInput(
              maxDigits: 5,
              onRefused: () => setState(
                () => _quantityError = context.l10n.wholeNumbersOnly,
              ),
            ),
            controller: _quantity,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: context.l10n.howMany,
              helperText: context.l10n.onShelfCount(widget.onShelf),
              errorText: _quantityError,
              errorMaxLines: 3,
            ),
            // "Whole numbers only" stays up after the next digit, or 1.5
            // would quietly become 15 (report 2 #10).
            onChanged: (v) {
              if (_quantityError != context.l10n.wholeNumbersOnly ||
                  v.isEmpty) {
                setState(() => _quantityError = null);
              }
            },
          ),
        ),
        // Stock coming in: from which supplier, one tap (their name goes into
        // the reason, so the history says who it came from).
        if (widget.kind == StockMoveKind.received) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              context.l10n.fromWhichSupplier,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          PickRow(
            keyPrefix: 'move-supplier',
            values: context
                .watch<SettingsRepository>()
                .settings
                .list(OptionKind.suppliers)
                .sorted,
            addLabel: (v) => context.l10n.addNamed('"$v"'),
            onNew: () => _addSupplier(''),
            onAdd: _addSupplier,
            onPicked: (v) => setState(() {
              _supplier = v;
              _reason.text = _fromSupplier(v);
              _reasonError = null;
            }),
          ),
          // What it cost and what was paid now: the rest is owed to them.
          if (_canCost) ...[
            HelpAbove(
              title: context.l10n.receiveCostTitle,
              body: context.l10n.receiveCostHelp,
              child: BigBox(
                controller: _cost,
                child: TextField(
                  key: const Key('move-cost'),
                  controller: _cost,
                  keyboardType: moneyKeyboard,
                  inputFormatters: moneyInput(),
                  decoration: InputDecoration(
                    label: FieldLabel(context.l10n.receiveCostTitle),
                    prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                    errorText: _costError,
                  ),
                  onChanged: (_) => setState(() => _costError = null),
                ),
              ),
            ),
            if (asAmount(_cost.text) > 0) ...[
              HelpAbove(
                title: context.l10n.purchasePaidNow,
                body: context.l10n.purchasePaidNowHelp,
                child: BigBox(
                  controller: _paid,
                  child: TextField(
                    key: const Key('move-paid'),
                    controller: _paid,
                    keyboardType: moneyKeyboard,
                    inputFormatters: moneyInput(),
                    decoration: InputDecoration(
                      label: FieldLabel(context.l10n.purchasePaidNow),
                      prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                    ),
                  ),
                ),
              ),
              PayTiles(
                key: const Key('move-method'),
                ways: const ['Cash', 'UPI', 'Card'],
                picked: _method,

                keyOf: (m) => Key('move-method-$m'),
                onPicked: (m) => setState(() {
                  _method = m;
                  _methodError = null;
                }),
              ),
              PickError(_methodError),
              PayNoteBox(name: 'move', controller: _payNote),
            ],
          ],
        ],
        HelpAbove(
          title: context.l10n.why,
          body: context.l10n.requiredGoesInHistory,
          child: BigBox(
            controller: _reason,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: const Key('move-reason'),
              controller: _reason,
              decoration: InputDecoration(
                prefixIcon: const Icon(SolarIconsOutline.notes, size: 20),
                label: FieldLabel(context.l10n.why, required: true),
                // "Why is the count three" has no answer if the lines in the
                // history do not say.
                errorText: _reasonError,
                errorMaxLines: 3,
              ),
              onChanged: (_) => setState(() => _reasonError = null),
            ),
          ),
        ),
        // The usual reasons, one tap each; anything else can be typed.
        PickRow(
          keyPrefix: 'move-why',
          typed: _reason.text,
          // Stock coming in and stock going out have their own reasons
          // (report 2 #26).
          values: widget.kind == StockMoveKind.received
              ? [
                  context.l10n.reasonNewStock,
                  context.l10n.reasonReturnedByCustomer,
                  context.l10n.reasonCountedAgain,
                ]
              : [
                  context.l10n.reasonDamaged,
                  context.l10n.reasonLost,
                  context.l10n.reasonCountedAgain,
                  context.l10n.reasonBackToSupplier,
                ],
          // A picked reason answers the "why?" message too (report 2 #9).
          onPicked: (v) => setState(() {
            _reason.text = v;
            _reasonError = null;
          }),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        key: const Key('move-confirm'),
        onPressed: () {
          final move = StockMovement(
            kind: widget.kind,
            quantity: int.tryParse(_quantity.text.trim()) ?? 0,
            reason: _reason.text.trim(),
          );
          // The same rules the store applies, asked before closing.
          final check = applyStockMove(widget.onShelf, move);
          if (!check.allowed) {
            final said = ruleText(
              context,
              kStockRefusalMessages[check.refusal]!,
            );
            setState(() {
              if (check.refusal == StockRefusal.noReason) {
                _reasonError = said;
              } else {
                _quantityError = said;
              }
            });
            return;
          }
          PurchaseDraft? cost;
          final amount = asAmount(_cost.text);
          if (widget.kind == StockMoveKind.received && amount > 0) {
            final paid = asAmount(_paid.text);
            if (_supplier.isEmpty) {
              setState(() => _costError = context.l10n.purchaseNeedSupplier);
              return;
            }
            if (paid > amount) {
              setState(() => _costError = context.l10n.purchasePaidTooMuch);
              return;
            }
            if (paid > 0 && _method == null) {
              setState(() => _methodError = context.l10n.pickHowPaid);
              return;
            }
            cost = PurchaseDraft(
              supplier: _supplier,
              amount: amount,
              paidNow: paid,
              method: _method ?? '',
              invoiceNo: '',
              payNote: paid > 0 ? _payNote.text.trim() : '',
            );
          }
          Navigator.of(context).pop(_MoveResult(move, cost));
        },
        child: Text(context.l10n.record),
      ),
    ],
  );
}

class _StockTakeDialog extends StatefulWidget {
  const _StockTakeDialog({required this.recorded});

  final int recorded;

  @override
  State<_StockTakeDialog> createState() => _StockTakeDialogState();
}

class _StockTakeDialogState extends State<_StockTakeDialog> {
  late final _controller = TextEditingController(
    text: widget.recorded.toString(),
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InputSheet(
    title: Text(context.l10n.stockTake),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.recordedCount('${widget.recorded}')),
        const SizedBox(height: 8),
        HelpAbove(
          title: context.l10n.countedOnShelf,
          body: context.l10n.differenceGoesInHistory,
          child: BigBox(
            controller: _controller,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: const Key('stocktake-counted'),
              inputFormatters: wholeNumberInput(
                maxDigits: 5,
                onRefused: () =>
                    setState(() => _error = context.l10n.wholeNumbersOnly),
              ),
              controller: _controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                label: FieldLabel(context.l10n.countedOnShelf),
                // The difference is recorded rather than the count being
                // overwritten, so the fact that it was ever wrong survives.
                errorText: _error,
              ),
              onChanged: (v) {
                if (_error != context.l10n.wholeNumbersOnly || v.isEmpty) {
                  setState(() => _error = null);
                }
              },
            ),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        key: const Key('stocktake-confirm'),
        onPressed: () {
          final counted = int.tryParse(_controller.text.trim());
          // 0 is a real count (the shelf is empty); nothing typed is not.
          if (counted == null) {
            setState(() => _error = context.l10n.stocktakeTypeCount);
            return;
          }
          Navigator.of(context).pop(counted);
        },
        child: Text(context.l10n.correctIt),
      ),
    ],
  );
}

class _LevelPill extends StatelessWidget {
  const _LevelPill({required this.level});

  final StockLevel level;

  @override
  Widget build(BuildContext context) {
    final c = context.shopColors;
    final (Color fg, Color soft) = switch (level) {
      StockLevel.outOfStock => (c.stop, c.stopSoft),
      StockLevel.low => (c.wait, c.waitSoft),
      StockLevel.inStock => (c.good, c.goodSoft),
    };
    return StatusPill(stockLevelLabel(context, level), color: fg, soft: soft);
  }
}

/// The banner on a low or out-of-stock product: how few are left, what to ask
/// for, and the one button that messages the supplier.
class _AskSupplier extends StatelessWidget {
  const _AskSupplier({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final supplier = product.supplier.trim();
    final out = product.stockCount <= 0;
    return Card(
      key: const Key('ask-supplier-card'),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              supplier.isEmpty
                  ? l10n.noSupplierOnProduct
                  : out
                  ? l10n.outOfStockAskLine(supplier, product.orderQuantity)
                  : l10n.lowStockAskLine(
                      product.stockCount,
                      supplier,
                      product.orderQuantity,
                    ),
              style: theme.textTheme.titleSmall,
            ),
            if (supplier.isNotEmpty) ...[
              const SizedBox(height: 10),
              FilledButton.tonalIcon(
                key: const Key('ask-supplier'),
                onPressed: () => messageSupplier(
                  context,
                  supplier: supplier,
                  products: [product],
                ),
                icon: const Icon(ShopIcons.whatsapp),
                label: Text(l10n.messageSupplierName(supplier)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The owner, with the supplier ledger here: a delivery goes through the
/// supplier purchase sheet (flow review #10).
bool _ownerWithSuppliers(BuildContext context) {
  try {
    context.read<SupplierRepository>();
    return context.read<AuthState>().can(Perm.suppliers);
  } on ProviderNotFoundException {
    return false;
  }
}
