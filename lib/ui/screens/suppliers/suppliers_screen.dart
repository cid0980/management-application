import 'package:solar_icons/solar_icons.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:provider/provider.dart';

import '../../widgets/field_help.dart';
import '../../widgets/rise_in.dart';
import '../../../app/auth_state.dart';
import '../../../data/offline_write.dart' show refuseHalfSplitOffline;
import '../../../data/product_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../data/supplier_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/common/search.dart';
import '../../../domain/products/product.dart';
import '../../../domain/products/stock_movement.dart';
import '../../../domain/settings/shop_settings.dart' show OptionKind;
import '../../../domain/suppliers/supplier_purchase.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/app_localizations.dart';
import '../../../data/firestore_errors.dart' show kErrGone;
import '../../../l10n/value_labels.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/pay_fields.dart';
import '../../widgets/card_charge_picker.dart' show MoneyTaken;
import '../../widgets/money_sheet.dart';
import '../../widgets/pay_row.dart';
import '../../widgets/save_guard.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/page_top.dart';
import '../../theme/green_white.dart';
import '../../widgets/empty_state.dart';
import 'supplier_detail_screen.dart' show openSupplier;
import '../../../domain/common/phone.dart' show formatPhone;
import '../../widgets/contact_buttons.dart'
    show SwipeGrip, SwipeToContact, shopNameOf;
import '../../../domain/common/contact_links.dart' show callUri;
import '../../widgets/contact_person_form.dart';
import '../../shell/plus_room.dart';

/// SUPPLIERS: WHAT WAS BOUGHT, WHAT WAS PAID, WHAT IS STILL OWED
///
/// One card per supplier with the three numbers, and under it every purchase
/// with what is still due on it. A purchase is added here or by receiving
/// stock on a product; a payment is money out on its day (Reports counts it).
class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  String _query = SearchMemory.read('suppliers');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final repo = context.watch<SupplierRepository>();
    SettingsRepository? settings;
    try {
      settings = context.watch<SettingsRepository>();
    } on ProviderNotFoundException {
      settings = null;
    }
    // Every supplier with a purchase, then the ones on the shop's list with
    // none yet (added with the form, or from a product).
    final listed = withListedSuppliers(
      supplierBalances(repo.purchases),
      settings?.settings.list(OptionKind.suppliers).values ?? const [],
    );
    // Phones still to pay for count here as they do on the supplier's own
    // page (R-141).
    List<SupplierBalance> balances;
    try {
      balances = withPhonesOwed(listed, [
        for (final d in context.watch<SecondHandRepository>().devices)
          (d.supplier, d.owedToSeller),
      ]);
    } on ProviderNotFoundException {
      balances = listed;
    }
    final phonesOwed = roundMoney(
      balances.fold<num>(0, (t, b) => t + b.phonesDue),
    );
    final owed = roundMoney(totalOwedToSuppliers(repo.purchases) + phonesOwed);
    final owing = balances.where((b) => b.allDue > 0).length;
    // The search box finds a supplier by name, or by a bill number, product
    // or note on one of their purchases. The total above stays everyone's.
    final shown = balances
        .where(
          (b) => matchesQuery(_query, [
            b.name,
            settings?.settings.supplierPhone(b.name) ?? '',
            settings?.settings.supplierNote(b.name) ?? '',
            for (final p in b.purchases) ...[
              p.invoiceNo,
              p.productName,
              p.note,
            ],
          ]),
        )
        .toList();
    final searching = _query.trim().isNotEmpty;
    return Scaffold(
      body: repo.loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                // Out of the way while searching, so the keyboard leaves
                // room for what is found.
                if (!searching)
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const PageTop(),
                        _OwedTop(
                          owed: owed,
                          owing: owing,
                          phonesOwed: phonesOwed,
                          paid: roundMoney(
                            balances.fold<num>(0, (t, b) => t + b.paid),
                          ),
                        ),
                      ],
                    ),
                  ),
                SliverToBoxAdapter(
                  key: const ValueKey('suppliers-buttons'),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
                    child: Row(
                      children: [
                        // The daily job, green; a new supplier is added now
                        // and then.
                        Expanded(
                          child: FilledButton.icon(
                            key: const Key('suppliers-new'),
                            onPressed: () => addSupplierPurchase(context),
                            icon: const Icon(SolarIconsOutline.boxMinimalistic),
                            label: Text(l10n.newPurchase),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            key: const Key('suppliers-add'),
                            style: FilledButton.styleFrom(
                              backgroundColor: GreenWhite.night,
                              foregroundColor: GreenWhite.onNight,
                            ),
                            onPressed: () => addOrEditSupplier(context),
                            icon: const Icon(SolarIconsOutline.userPlus),
                            label: Text(l10n.contactAddSupplier),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Stays put while the list scrolls (owner, 2026-12-22).
                if (balances.isNotEmpty)
                  PinnedHeaderSliver(
                    key: const ValueKey('suppliers-search'),
                    child: NavySearchBlock(
                      fieldKey: const Key('supplier-search'),
                      memoryKey: 'suppliers',
                      hint: l10n.searchEverythingHint,
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                SliverPadding(
                  key: const ValueKey('suppliers-list'),
                  padding: PlusRoom.under(
                    context,
                    const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  ),
                  sliver: SliverList.list(
                    children: riseEach([
                      // Nothing bought yet (suppliers on the list may still
                      // show, with nothing owed).
                      if (repo.purchases.isEmpty && phonesOwed == 0)
                        EmptyState(
                          key: const Key('suppliers-none'),
                          icon: SolarIconsOutline.delivery,
                          title: l10n.suppliersNone,
                        ),
                      if (balances.isNotEmpty && shown.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.noMatchFor(_query),
                            key: const Key('supplier-no-match'),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      for (final (i, b) in shown.indexed)
                        _SupplierRow(
                          balance: b,
                          green: i.isOdd,
                          phone: settings?.settings.supplierPhone(b.name) ?? '',
                          note: settings?.settings.supplierNote(b.name) ?? '',
                        ),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }
}

/// What the shop owes its suppliers, in the biggest letters on the page, and
/// how much of everything bought is paid.
class _OwedTop extends StatelessWidget {
  const _OwedTop({
    required this.owed,
    required this.owing,
    required this.phonesOwed,
    required this.paid,
  });

  final num owed;
  final int owing;
  final num phonesOwed;
  final num paid;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const small = TextStyle(fontSize: 14, color: GreenWhite.inkMuted);
    const legend = TextStyle(
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
      color: GreenWhite.ink,
    );
    Widget part(Color color, String words) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(words, style: legend),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            key: const Key('suppliers-total'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: owed > 0
                ? [
                    Text(l10n.suppliersOweLabel(owing), style: small),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        rupees(owed),
                        style: const TextStyle(
                          fontSize: 44,
                          height: 1.15,
                          letterSpacing: -1,
                          fontWeight: FontWeight.w700,
                          color: GreenWhite.ink,
                        ),
                      ),
                    ),
                    if (phonesOwed > 0)
                      Text(
                        l10n.supplierPhonesPart(rupees(phonesOwed)),
                        style: small,
                      ),
                  ]
                : [
                    Text(
                      l10n.suppliersNothingOwed,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.greenInk,
                      ),
                    ),
                  ],
          ),
          if (paid + owed > 0) ...[
            const SizedBox(height: 10),
            PaidBar(paid: paid, owed: owed, height: 12),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 16,
              runSpacing: 4,
              children: [
                part(GreenWhite.green, '${l10n.supplierPaid} ${rupees(paid)}'),
                if (owed > 0)
                  part(
                    GreenWhite.night,
                    '${l10n.supplierOwed} ${rupees(owed)}',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One supplier: who, how much is owed, how much of what was bought is paid,
/// and every purchase with its Pay.
class _SupplierRow extends StatelessWidget {
  const _SupplierRow({
    required this.balance,
    required this.green,
    this.phone = '',
    this.note = '',
  });

  final SupplierBalance balance;
  final bool green;

  /// Their number and note, kept with them in the shop's settings.
  final String phone;
  final String note;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final since = balance.owedSince;
    const small = TextStyle(
      fontSize: 13.5,
      height: 1.35,
      color: GreenWhite.inkMuted,
    );
    final owes = balance.allDue > 0;
    return DecoratedBox(
      key: Key('supplier-${balance.name}'),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: GreenWhite.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The name opens the supplier's own page (their number, every
            // purchase); the purchases below still open on a tap here too.
            // Right rings them, left opens WhatsApp; only who it is slides.
            SwipeToContact(
              id: 'supplier-${balance.name}',
              phone: phone,
              message: () => l10n.waHello(balance.name, shopNameOf(context)),
              child: Material(
                color: GreenWhite.surface,
                child: InkWell(
                  key: Key('supplier-open-${balance.name}'),
                  onTap: () => openSupplier(context, balance.name),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        LetterDot(balance.name, green: green),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                balance.name,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w600,
                                  color: GreenWhite.ink,
                                ),
                              ),
                              if (phone.isNotEmpty || note.isNotEmpty)
                                Text(
                                  [
                                    if (phone.isNotEmpty) formatPhone(phone),
                                    note,
                                  ].where((t) => t.isNotEmpty).join(' · '),
                                  key: Key('supplier-contact-${balance.name}'),
                                  style: small,
                                ),
                              Text(
                                since != null
                                    ? l10n.supplierOwedSince(formatDay(since))
                                    : l10n.supplierBuys(
                                        '${balance.purchases.length}',
                                      ),
                                style: since == null
                                    ? small
                                    : small.copyWith(color: GreenWhite.lossInk),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              rupees(balance.allDue),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: owes
                                    ? GreenWhite.ink
                                    : GreenWhite.greenInk,
                              ),
                            ),
                            Text(
                              owes || balance.purchases.isEmpty
                                  ? l10n.supplierOwed
                                  : l10n.supplierSettled,
                              style: small,
                            ),
                          ],
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          SolarIconsOutline.altArrowRight,
                          size: 18,
                          color: GreenWhite.inkMuted,
                        ),
                        if (callUri(phone) != null) ...[
                          const SizedBox(width: 6),
                          const SwipeGrip(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (balance.purchases.isNotEmpty) ...[
              PaidBar(paid: balance.paid, owed: balance.allDue),
              const SizedBox(height: 6),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Text(
                    '${l10n.supplierPaid} ${rupees(balance.paid)}',
                    style: small,
                  ),
                  Text(
                    '${l10n.supplierBought} ${rupees(balance.bought)}',
                    style: small,
                  ),
                ],
              ),
            ],
            if (balance.phonesDue > 0)
              Padding(
                key: Key('supplier-phones-due-${balance.name}'),
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.supplierPhonesPart(rupees(balance.phonesDue)),
                  style: small,
                ),
              ),
            for (final p in balance.purchases)
              supplierPurchaseTile(
                context,
                p,
                padding: const EdgeInsets.only(left: 54),
                onTap: () => openPurchase(context, p.id),
              ),
          ],
        ),
      ),
    );
  }
}

/// The purchase, its payments, and the button to pay what is left.
Future<void> openPurchase(BuildContext context, String id) async {
  final repo = context.read<SupplierRepository>();
  final p = repo.byId(id);
  if (p == null) return;
  final l10n = context.l10n;
  final pay = await showInputSheet<bool>(
    context: context,
    builder: (ctx) => InputSheet(
      title: Text(p.supplier),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            [
              if (p.productName.isNotEmpty) p.productName,
              if (p.invoiceNo.isNotEmpty) p.invoiceNo,
              formatDay(p.boughtAt),
            ].join(' · '),
          ),
          const SizedBox(height: 10),
          _Line(l10n.supplierBought, rupees(p.amount)),
          _Line(l10n.supplierPaid, rupees(p.paid)),
          _Line(l10n.supplierOwed, rupees(p.due), bold: true),
          const Divider(height: 22),
          Text(
            l10n.supplierPaymentsTitle,
            style: Theme.of(ctx).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          if (p.payments.isEmpty)
            Text(l10n.supplierNoPayments)
          else
            for (final pay in p.payments)
              _Line(
                '${formatDay(pay.at)} · ${shopValue(ctx, pay.method)}'
                '${pay.note.isEmpty ? '' : '\n${pay.note}'}',
                rupees(pay.amount),
              ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(MaterialLocalizations.of(ctx).closeButtonLabel),
        ),
        if (!p.settled)
          FilledButton(
            key: const Key('purchase-pay'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.paySupplier),
          ),
      ],
    ),
  );
  if (pay == true && context.mounted) {
    await paySupplier(context, p);
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          value,
          style: TextStyle(fontWeight: bold ? FontWeight.w800 : null),
        ),
      ],
    ),
  );
}

/// How much was paid, and how: money out on this day.
Future<void> paySupplier(BuildContext context, SupplierPurchase p) async {
  final repo = context.read<SupplierRepository>();
  final l10n = context.l10n;
  String who = '';
  try {
    who = context.read<AuthState>().user?.label ?? '';
  } on ProviderNotFoundException {
    who = '';
  }
  final picked = await showInputSheet<List<MoneyTaken>>(
    context: context,
    askBeforeClose: true,
    builder: (_) => _PaySheet(purchase: p),
  );
  if (picked == null || picked.isEmpty || !context.mounted) return;
  final done = await guardSave(context, () async {
    try {
      // One payment, or the cash part and the UPI part of a split, each its
      // own payment on the purchase; the rest stays owed (change A).
      refuseHalfSplitOffline([for (final m in picked) m.amount], p.due);
      SupplierPurchase? saved;
      for (final part in picked) {
        saved = await repo.pay(
          p.id,
          SupplierPayment(
            amount: part.amount,
            method: part.method,
            at: DateTime.now(),
            byName: who,
            note: part.note,
          ),
        );
      }
      return saved;
    } on String catch (refused) {
      // The store's refusal (paid from another phone meanwhile, say), in
      // the shop's language (bug review 41).
      throw supplierRefusalText(l10n, refused);
    }
  });
  if (done != null && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.supplierPaymentSaved)));
  }
}

/// A refusal the supplier store threw in English, in the shop's language.
/// Anything not known here is passed on as it is (guardSave translates the
/// app's common messages).
String supplierRefusalText(AppLocalizations l10n, String english) {
  if (english == kSupplierPayNoAmount) return l10n.amountNeeded;
  final more = kSupplierPayTooMuch.firstMatch(english);
  if (more != null) return l10n.rewardMoreThanDue(more.group(1)!);
  if (english == 'That purchase is not there any more') return kErrGone;
  return english;
}

/// What was paid on a purchase and how: the one money sheet ([MoneySheet])
/// with its words for Pay supplier.
class _PaySheet extends StatelessWidget {
  const _PaySheet({required this.purchase});

  final SupplierPurchase purchase;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MoneySheet(
      name: 'pay',
      title: l10n.paySupplier,
      intro: l10n.supplierStillOwed(purchase.supplier, rupees(purchase.due)),
      owed: purchase.due,
      amountLabel: l10n.supplierPayAmount,
      amountRequired: true,
      amountIcon: true,
      autofocus: true,
      // Said in the shop's language, not in English (bug review 41).
      check: (amount) => switch (supplierPaymentRefusal(purchase, amount)) {
        SupplierPaymentRefusal.noAmount => l10n.amountNeeded,
        SupplierPaymentRefusal.moreThanDue => l10n.rewardMoreThanDue(
          rupees(purchase.due),
        ),
        null => null,
      },
      confirm: l10n.save,
      confirmKey: const Key('pay-save'),
      rowKey: const Key('pay-method'),
      // Money out: no card charge.
      cardCharge: false,
      moneyOut: true,
    );
  }
}

/// A purchase typed in: from whom, what it came to, what was paid now.
Future<void> addSupplierPurchase(
  BuildContext context, {
  String supplier = '',
  String productName = '',
  String product = '',
}) async {
  final repo = context.read<SupplierRepository>();
  final l10n = context.l10n;
  String who = '';
  try {
    who = context.read<AuthState>().user?.label ?? '';
  } on ProviderNotFoundException {
    who = '';
  }
  // Read before any await below.
  ProductRepository? products;
  try {
    products = context.read<ProductRepository>();
  } on ProviderNotFoundException {
    products = null;
  }
  // As showInputSheet, but the sheet's own drag is off: it closed nine
  // boxes with no question. Back and a tap outside ask first when something
  // was typed (bug review 40).
  final draft = await showModalBottomSheet<PurchaseDraft>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    enableDrag: false,
    builder: (_) => SafeArea(
      top: false,
      child: PurchaseSheet(
        supplier: supplier,
        productName: productName,
        product: product,
      ),
    ),
  );
  if (draft == null || !context.mounted) return;
  final received = draft.hasProduct ? draft.stockLabel(products) : '';
  final done = await guardSave(
    context,
    () => repo.add(
      draft.toPurchase(
        id: repo.newId(),
        byName: who,
        productName: draft.hasProduct ? received : null,
      ),
    ),
  );
  if (done == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  if (!draft.hasProduct || products == null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.supplierPurchaseSaved)));
    return;
  }
  // Into stock: a new product is made first, then what was bought comes in
  // as a delivery from this supplier (its history says where it came from).
  // Failing here does not undo the purchase, which is already on the ledger:
  // Receive on the product's page does the same.
  final reason = l10n.receivedFromSupplier(draft.supplier);
  try {
    final id = draft.productId.isNotEmpty
        ? draft.productId
        : (await products.save(
            Product.fromMap('p-${DateTime.now().millisecondsSinceEpoch}', {
              ...Product(
                id: 'new',
                name: draft.newProductName,
                supplier: draft.supplier,
                costPrice: draft.unitCost,
                sellingPrice: draft.sellingPrice,
              ).toMap(),
              'createdAt': DateTime.now().toIso8601String(),
            }),
          )).id;
    await products.move(
      id,
      StockMovement(
        kind: StockMoveKind.received,
        quantity: draft.quantity,
        reason: reason,
        at: DateTime.now(),
        by: who.isEmpty ? null : who,
      ),
    );
    // What one piece cost on this purchase is the product's cost from now
    // on, so a bill's profit and the product page say what was really paid
    // (flow review #10).
    final had = products.byId(id);
    if (had != null &&
        draft.productId.isNotEmpty &&
        draft.unitCost > 0 &&
        had.costPrice != draft.unitCost) {
      await products.save(had.copyWith(costPrice: draft.unitCost));
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          l10n.purchaseStockAdded(draft.quantity, draft.stockName(products)),
        ),
      ),
    );
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.purchaseStockFailed)));
  }
}

/// What the purchase sheet hands back.
class PurchaseDraft {
  const PurchaseDraft({
    required this.supplier,
    required this.amount,
    required this.paidNow,
    required this.method,
    required this.invoiceNo,
    this.note = '',
    this.boughtAt,
    this.productName = '',
    this.productId = '',
    this.newProductName = '',
    this.quantity = 0,
    this.sellingPrice = 0,
    this.paidParts = const [],
    this.payNote = '',
  });

  /// The payment note on what was paid now (owner, 2026-12-29).
  final String payNote;

  final String supplier;
  final num amount;
  final num paidNow;
  final String method;
  final String invoiceNo;

  /// Paid now part in cash and part by UPI (change A): each part, as
  /// (amount, way), is its own payment. Empty: one payment of [paidNow] by
  /// [method].
  final List<(num, String)> paidParts;

  /// A line about the purchase, typed on the sheet (U14).
  final String note;

  /// The day it was bought, when not today (U14). Null: now.
  final DateTime? boughtAt;
  final String productName;

  /// What it was paid for, to go into stock: an existing product ([productId])
  /// or a new one ([newProductName], with its [sellingPrice]); [quantity] of it.
  final String productId;
  final String newProductName;
  final int quantity;
  final num sellingPrice;

  bool get hasProduct =>
      quantity > 0 && (productId.isNotEmpty || newProductName.isNotEmpty);

  /// What one cost, for a product made by this purchase.
  num get unitCost => quantity > 0 ? (amount / quantity).round() : amount;

  String stockName(ProductRepository? products) {
    if (productId.isEmpty) return newProductName;
    return products?.byId(productId)?.title ?? productName;
  }

  /// The purchase's "what it was for" line.
  String stockLabel(ProductRepository? products) =>
      '${stockName(products)} × $quantity';

  SupplierPurchase toPurchase({
    required String id,
    String byName = '',
    String? productName,
  }) {
    final now = DateTime.now();
    final day = boughtAt;
    // The day picked, at the time it was written down, so purchases on one
    // day keep the order they were entered in.
    final at = day == null
        ? now
        : DateTime(
            day.year,
            day.month,
            day.day,
            now.hour,
            now.minute,
            now.second,
          );
    return SupplierPurchase(
      id: id,
      supplier: supplier,
      amount: amount,
      boughtAt: at,
      invoiceNo: invoiceNo,
      note: note,
      productName: productName ?? this.productName,
      byName: byName,
      createdAt: now,
      payments: [
        // Paid when it was bought: dated with the purchase, not today, so
        // the cash book and Money out put it on that day (bug review 39).
        if (paidParts.isNotEmpty)
          for (final (part, way) in paidParts)
            SupplierPayment(
              amount: part,
              method: way,
              at: at,
              byName: byName,
              note: payNote,
            )
        else if (paidNow > 0)
          SupplierPayment(
            amount: paidNow,
            method: method,
            at: at,
            byName: byName,
            note: payNote,
          ),
      ],
    );
  }
}

class PurchaseSheet extends StatefulWidget {
  const PurchaseSheet({
    super.key,
    this.supplier = '',
    this.productName = '',
    this.product = '',
  });

  final String supplier;
  final String productName;

  /// A product picked already (Stock in on the product's page, flow review
  /// #10): its title, so the stock goes into it.
  final String product;

  @override
  State<PurchaseSheet> createState() => _PurchaseSheetState();
}

class _PurchaseSheetState extends State<PurchaseSheet> {
  late String _supplier = widget.supplier;
  final _amount = TextEditingController();
  final _paid = TextEditingController();
  final _invoice = TextEditingController();
  final _quantity = TextEditingController();
  final _selling = TextEditingController();
  final _note = TextEditingController();

  /// Two steps (owner, 2026-12-24): what was bought, then what was paid.
  /// Paid now, how and the day sat under the pinned Save, so a purchase
  /// could be saved as all owed without anyone seeing them.
  int _step = 0;

  /// 'none', 'all' or 'part': tapped, never assumed.
  String? _paidChoice;
  String? _paidChoiceError;

  /// Nothing picked until tapped (owner, 2026-12-24), unless the shop has a
  /// usual way to pay (owner, 2026-12-29): it starts on that.
  late final PayChoice _pay;

  @override
  void initState() {
    super.initState();
    // Read once here, not on first use: a sheet closed untouched would
    // first read it in dispose, when the settings can no longer be looked up.
    _pay = PayChoice.usualHere(context);
  }

  String? _methodError;

  /// The day it was bought; today unless changed (U14).
  DateTime _boughtOn = DateTime.now();

  /// The product it was paid for: the title of one the shop has, or the name
  /// of one to be made (then it is not in the list).
  late String _product = widget.product;
  String? _quantityError;
  String? _sellingError;
  String? _supplierError;
  String? _amountError;
  String? _paidError;

  @override
  void dispose() {
    _amount.dispose();
    _paid.dispose();
    _invoice.dispose();
    _quantity.dispose();
    _selling.dispose();
    _note.dispose();
    _pay.dispose();
    super.dispose();
  }

  /// Something was typed or picked: closing would lose it.
  bool get _typed =>
      _supplier.trim() != widget.supplier.trim() ||
      _product.isNotEmpty ||
      [
        _amount,
        _paid,
        _invoice,
        _quantity,
        _selling,
        _note,
        _pay.cash,
        _pay.upi,
      ].any((c) => c.text.trim().isNotEmpty);

  bool _asking = false;

  /// Back or a tap outside: closes at once when nothing was typed, else asks
  /// the forms' own question first (bug review 40).
  Future<void> _askToClose() async {
    final navigator = Navigator.of(context);
    if (!_typed) {
      navigator.pop();
      return;
    }
    if (_asking) return;
    _asking = true;
    final l10n = context.l10n;
    final sure = await confirmSheet(
      context,
      title: l10n.discardChangesTitle,
      body: l10n.discardChangesBody,
      yes: l10n.discardChangesYes,
      no: l10n.keepEditing,
      yesKey: const Key('discard-confirm'),
    );
    _asking = false;
    if (sure && mounted) navigator.pop();
  }

  Future<void> _addSupplier(SettingsRepository? settings, String typed) async {
    final name = await addContactPerson(
      context,
      ContactKind.supplier,
      settings: settings,
      typed: typed,
    );
    if (name == null || !mounted) return;
    setState(() {
      _supplier = name;
      _supplierError = null;
    });
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final picked = await pickDateSheet(
      context,
      initial: _boughtOn,
      first: DateTime(now.year - 2),
      last: now,
      title: context.l10n.purchaseDate,
    );
    if (picked == null || !mounted) return;
    setState(() => _boughtOn = picked);
  }

  @override
  Widget build(BuildContext context) {
    List<String> names;
    SettingsRepository? settings;
    try {
      settings = context.watch<SettingsRepository>();
      names = settings.settings.list(OptionKind.suppliers).sorted;
    } on ProviderNotFoundException {
      names = const [];
    }
    // The "paid for what" row needs the shop's products, and is left out when
    // the purchase already says what it is (made from a product's page).
    ProductRepository? products;
    try {
      products = context.watch<ProductRepository>();
    } on ProviderNotFoundException {
      products = null;
    }
    final showProduct = products != null && widget.productName.isEmpty;
    final titles = <String, Product>{};
    for (final p in products?.products ?? const <Product>[]) {
      if (p.deleted || p.hidden) continue;
      titles.putIfAbsent(p.title, () => p);
    }
    final isNew = _product.isNotEmpty && !titles.containsKey(_product);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askToClose();
      },
      child: _sheet(context, settings, names, showProduct, titles, isNew),
    );
  }

  Widget _sheet(
    BuildContext context,
    SettingsRepository? settings,
    List<String> names,
    bool showProduct,
    Map<String, Product> titles,
    bool isNew,
  ) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.newPurchase),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  l10n.purchaseSupplier,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const RequiredMark(),
            ],
          ),
          const SizedBox(height: 6),
          PickRow(
            keyPrefix: 'purchase-supplier',
            // [typed] is who is picked, not a box: a find box of its own.
            findBox: true,
            values: [
              if (_supplier.isNotEmpty && !names.contains(_supplier)) _supplier,
              ...names,
            ],
            typed: _supplier,
            addLabel: (v) => l10n.addNamed('"$v"'),
            onNew: () => _addSupplier(settings, ''),
            onAdd: (v) => _addSupplier(settings, v),
            onPicked: (v) => setState(() {
              _supplier = v;
              _supplierError = null;
            }),
          ),
          if (_supplier.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _supplier,
                key: const Key('purchase-supplier-picked'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          if (_supplierError != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _supplierError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 12),
          if (showProduct) ...[
            HelpTitle(
              text: l10n.purchaseForWhat,
              style: Theme.of(context).textTheme.titleSmall,
              help: l10n.purchaseForWhatHint,
              size: 18,
              beside: true,
            ),
            const SizedBox(height: 2),
            const SizedBox(height: 6),
            PickRow(
              keyPrefix: 'purchase-product',
              // [typed] is what is picked, not a box: a find box of its own.
              findBox: true,
              values: [if (isNew) _product, ...titles.keys],
              typed: _product,
              addLabel: (v) => l10n.addNamed('"$v"'),
              onAdd: (v) => setState(() {
                _product = v;
              }),
              onPicked: (v) => setState(() {
                // A tap on the one already marked takes it off again.
                _product = v == _product ? '' : v;
              }),
            ),
            if (_product.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  isNew ? l10n.purchaseProductNew(_product) : _product,
                  key: const Key('purchase-product-picked'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            if (_product.isNotEmpty) ...[
              BigBox(
                controller: _quantity,
                child: TextField(
                  key: const Key('purchase-quantity'),
                  controller: _quantity,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    label: FieldLabel(l10n.purchaseQuantity, required: true),
                    errorText: _quantityError,
                  ),
                  onChanged: (_) {
                    if (_quantityError != null) {
                      setState(() => _quantityError = null);
                    }
                  },
                ),
              ),
              if (isNew) ...[
                const SizedBox(height: 10),
                BigBox(
                  controller: _selling,
                  child: TextField(
                    key: const Key('purchase-selling'),
                    controller: _selling,
                    keyboardType: moneyKeyboard,
                    inputFormatters: moneyInput(),
                    decoration: InputDecoration(
                      label: FieldLabel(
                        l10n.purchaseSellingPrice,
                        required: true,
                      ),
                      prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                      errorText: _sellingError,
                    ),
                    onChanged: (_) {
                      if (_sellingError != null) {
                        setState(() => _sellingError = null);
                      }
                    },
                  ),
                ),
              ],
            ],
            const SizedBox(height: 12),
          ],
          if (_step == 0) ...[
            BigBox(
              controller: _amount,
              child: TextField(
                key: const Key('purchase-amount'),
                controller: _amount,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                decoration: InputDecoration(
                  label: FieldLabel(l10n.purchaseAmount, required: true),
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                  errorText: _amountError,
                ),
                onChanged: (_) {
                  if (_amountError != null) setState(() => _amountError = null);
                },
              ),
            ),
            const SizedBox(height: 10),
            BigBox(
              controller: _invoice,
              child: TextField(
                key: const Key('purchase-invoice'),
                controller: _invoice,
                decoration: InputDecoration(labelText: l10n.purchaseInvoice),
              ),
            ),
            const SizedBox(height: 10),
            BigBox(
              controller: _note,
              lines: 2,
              child: TextField(
                key: const Key('purchase-note'),
                controller: _note,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 2,
                minLines: 1,
                decoration: InputDecoration(labelText: l10n.notes),
              ),
            ),
          ] else ...[
            // Step 2: what was paid. The amount comes first, so the choices
            // below can be checked against it.
            Text(
              '${l10n.purchaseAmount}: ${rupees(asAmount(_amount.text))}',
              key: const Key('purchase-amount-line'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.paidNowQuestion,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            ChoiceRow<String>(
              key: const Key('purchase-paid-choice'),
              values: const ['none', 'all', 'part'],
              selected: _paidChoice,
              labelOf: (c) => switch (c) {
                'none' => l10n.paidNowNothing,
                'all' => l10n.paidNowAll,
                _ => l10n.paidNowPart,
              },
              keyOf: (c) => Key('purchase-paid-$c'),
              onPicked: (c) => setState(() {
                // Split is for a part paid now: "All" is one way.
                if (c != 'part' && _pay.isSplit) {
                  _pay.method = _pay.start;
                  _paid.text = '';
                }
                _paidChoice = c;
                _paidChoiceError = null;
                _paidError = null;
              }),
            ),
            PickError(_paidChoiceError),
            if (_paidChoice == 'all' || _paidChoice == 'part') ...[
              const SizedBox(height: 10),
              // How it was paid (the one row, flow review 40). A part paid now
              // can be split in cash and UPI: two payments, the rest owed.
              PayRow(
                name: 'purchase',
                choice: _pay,
                amount: _paidChoice == 'part' ? _paid : null,
                amountBox: _paidChoice == 'part'
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: BigBox(
                          controller: _paid,
                          child: TextField(
                            key: const Key('purchase-paid'),
                            controller: _paid,
                            keyboardType: moneyKeyboard,
                            inputFormatters: moneyInput(),
                            decoration: InputDecoration(
                              label: FieldLabel(
                                l10n.paidNowPartLabel,
                                required: true,
                              ),
                              prefixIcon: const Icon(
                                Icons.currency_rupee,
                                size: 20,
                              ),
                              errorText: _paidError,
                            ),
                            onChanged: (_) {
                              if (_paidError != null) {
                                setState(() => _paidError = null);
                              }
                            },
                          ),
                        ),
                      )
                    : null,
                split: _paidChoice == 'part',
                rowKey: const Key('purchase-method'),
                // Money out: no card charge.
                cardCharge: false,
                error: _methodError,
                amountError: _paidError,
                leftOf: stillToPay(context, asAmount(_amount.text)),
                onChanged: () => setState(() {
                  _methodError = null;
                  _paidError = null;
                }),
              ),
            ],
            const SizedBox(height: 12),
            // The day it was bought: today, or the day on an older bill.
            OutlinedButton.icon(
              key: const Key('purchase-date'),
              onPressed: _pickDay,
              icon: const Icon(SolarIconsOutline.calendar),
              label: Text('${l10n.purchaseDate}: ${formatDay(_boughtOn)}'),
            ),
          ],
        ],
      ),
      actions: [
        if (_step == 1)
          TextButton(
            key: const Key('purchase-back'),
            onPressed: () => setState(() => _step = 0),
            child: Text(l10n.wizBack),
          ),
        FilledButton(
          key: Key(_step == 0 ? 'purchase-next' : 'purchase-save'),
          onPressed: () {
            final amount = asAmount(_amount.text);
            final qty = int.tryParse(_quantity.text.trim()) ?? 0;
            final sell = asAmount(_selling.text);
            final forStock = showProduct && _product.isNotEmpty;
            if (_step == 0) {
              setState(() {
                _quantityError = forStock && qty < 1
                    ? l10n.purchaseNeedQuantity
                    : null;
                _sellingError = forStock && isNew && sell <= 0
                    ? l10n.purchaseNeedSelling
                    : null;
                _supplierError = _supplier.trim().isEmpty
                    ? l10n.purchaseNeedSupplier
                    : null;
                _amountError = amount <= 0 ? l10n.amountNeeded : null;
                if (_supplierError == null &&
                    _amountError == null &&
                    _quantityError == null &&
                    _sellingError == null) {
                  _step = 1;
                }
              });
              return;
            }
            final paid = switch (_paidChoice) {
              'all' => amount,
              'part' => _pay.amountFrom(_paid),
              _ => 0,
            };
            setState(() {
              _paidChoiceError = _paidChoice == null ? l10n.pickPaidNow : null;
              _paidError = _paidChoice == 'part' && paid <= 0
                  ? l10n.amountNeeded
                  : paid > amount
                  ? l10n.purchasePaidTooMuch
                  : null;
              _methodError = paid > 0 && _pay.method == null
                  ? l10n.pickHowPaid
                  : null;
            });
            if (_paidChoiceError != null ||
                _paidError != null ||
                _methodError != null) {
              return;
            }
            Navigator.of(context).pop(
              PurchaseDraft(
                supplier: _supplier.trim(),
                amount: amount,
                paidNow: paid,
                method: _pay.isSplit ? '' : _pay.method ?? '',
                paidParts: _pay.isSplit && paid > 0
                    ? _pay.parts(paid)
                    : const [],
                invoiceNo: _invoice.text.trim(),
                note: _note.text.trim(),
                payNote: paid > 0 ? _pay.noteText : '',
                boughtAt: _boughtOn,
                productName: widget.productName,
                productId: forStock && !isNew ? titles[_product]!.id : '',
                newProductName: forStock && isNew ? _product.trim() : '',
                quantity: forStock ? qty : 0,
                sellingPrice: forStock && isNew ? sell : 0,
              ),
            );
          },
          child: Text(_step == 0 ? l10n.wizNext : l10n.purchaseSave),
        ),
      ],
    );
  }
}

/// One purchase in a supplier's list: what it was, its day and amount, and
/// what is still due on it (or Settled). The Suppliers list and a supplier's
/// own page show the same row.
Widget supplierPurchaseTile(
  BuildContext context,
  SupplierPurchase p, {
  required VoidCallback onTap,
  EdgeInsets padding = EdgeInsets.zero,
}) {
  final l10n = context.l10n;
  return ListTile(
    key: Key('purchase-${p.id}'),
    dense: true,
    contentPadding: padding,
    title: Text(
      [
        if (p.productName.isNotEmpty) p.productName,
        if (p.invoiceNo.isNotEmpty) p.invoiceNo,
        if (p.productName.isEmpty && p.invoiceNo.isEmpty)
          l10n.supplierPurchaseWord,
      ].join(' · '),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    subtitle: Text.rich(
      TextSpan(
        text: '${formatDay(p.boughtAt)} · ${rupees(p.amount)}',
        children: [
          // Part paid: what is left of it.
          if (!p.settled && p.due != p.amount)
            TextSpan(
              text: ' · ${l10n.supplierOwed} ${rupees(p.due)}',
              style: const TextStyle(
                color: GreenWhite.lossInk,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    ),
    trailing: p.settled
        ? Text(
            l10n.supplierSettled,
            style: TextStyle(
              color: context.shopColors.good,
              fontWeight: FontWeight.w700,
            ),
          )
        // Opens the purchase, with its payments and its Pay, as a tap on the
        // row does.
        : FilledButton.icon(
            key: Key('purchase-pay-${p.id}'),
            style: FilledButton.styleFrom(
              backgroundColor: GreenWhite.night,
              foregroundColor: GreenWhite.onNight,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            onPressed: onTap,
            icon: const Icon(SolarIconsOutline.wallet, size: 17),
            label: Text(l10n.rewardPay),
          ),
    onTap: onTap,
  );
}
