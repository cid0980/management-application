import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/nav.dart' show openPage;
import '../../../data/product_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../data/supplier_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/common/search.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/products/product.dart';
import '../../../domain/service/raw_buy.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/suppliers/supplier_purchase.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/detail_layout.dart';
import '../../widgets/shop_ui.dart' show DetailList, NavySearchBlock;
import '../../widgets/supplier_message.dart' show askSupplierNumber;
import '../../widgets/contact_person_form.dart' show addOrEditSupplier;
import 'suppliers_screen.dart'
    show addSupplierPurchase, openPurchase, supplierPurchaseTile;
import '../../shell/plus_room.dart';
import '../second_hand/owed_to_sellers_screen.dart' show OwedPhoneRow;
import '../../widgets/page_buttons.dart';

/// Opens one supplier's page. Inside the app it is the `/suppliers/<name>`
/// route, so Back and the page title work as on every details page; without
/// a router (a test) it is pushed on the navigator.
void openSupplier(BuildContext context, String name) {
  if (GoRouter.maybeOf(context) != null) {
    openPage(context, '/suppliers/${Uri.encodeComponent(name)}');
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => SupplierDetailScreen(name: name)),
  );
}

/// ONE SUPPLIER: WHAT IS OWED, HOW TO REACH THEM, EVERY PURCHASE
///
/// Layout B, as on the other details pages: the name and what is still owed
/// on top, their number to call or message (when one was saved in Settings),
/// the three numbers, then every purchase. A supplier has no record of its
/// own: the page reads the same purchases the Suppliers list groups by name.
/// A tap on a purchase opens it to pay, exactly as on the list.
class SupplierDetailScreen extends StatefulWidget {
  const SupplierDetailScreen({super.key, required this.name});

  final String name;

  @override
  State<SupplierDetailScreen> createState() => _SupplierDetailScreenState();
}

class _SupplierDetailScreenState extends State<SupplierDetailScreen> {
  /// What is typed in the purchases' search box. Not remembered: each
  /// supplier's page starts with the whole list.
  String _query = '';

  String get name => widget.name;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final repo = context.watch<SupplierRepository>();
    SupplierBalance? balance;
    // Matched as the Suppliers list groups them: "ritchie  mobiles" is
    // Ritchie Mobiles (U18).
    for (final b in supplierBalances(repo.purchases)) {
      if (sameSupplierName(b.name, name)) balance = b;
    }
    String phone = '';
    String note = '';
    SettingsRepository? settings;
    try {
      settings = context.watch<SettingsRepository>();
      phone = settings.settings.supplierPhone(name);
      note = settings.settings.supplierNote(name);
    } on ProviderNotFoundException {
      phone = '';
    }
    // The products this supplier sends (U17), by the same name match.
    List<Product> products = const [];
    try {
      products = [
        for (final p in context.watch<ProductRepository>().products)
          if (sameSupplierName(p.supplier, name)) p,
      ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    } on ProviderNotFoundException {
      products = const [];
    }
    // Phones bought from them in Buy phone and not yet paid for (flow
    // review #28): owed on the phone (Owed to sellers), shown here too with
    // the same Pay seller, by the same name match.
    List<SecondHandDevice> phones = const [];
    try {
      phones = [
        for (final d in context.watch<SecondHandRepository>().devices)
          if (d.owedToSeller > 0 && sameSupplierName(d.supplier, name)) d,
      ]..sort((a, b) => _boughtAt(b).compareTo(_boughtAt(a)));
    } on ProviderNotFoundException {
      phones = const [];
    }
    final phonesOwed = roundMoney(
      phones.fold<num>(0, (t, d) => t + d.owedToSeller),
    );
    final purchases = balance?.purchases ?? const <SupplierPurchase>[];
    // A long buying history gets a box to find one bill in. The numbers
    // above stay the whole supplier's.
    final searchable = purchases.length > 5;
    final shown = purchases
        .where(
          (p) => matchesQuery(searchable ? _query : '', [
            p.invoiceNo,
            p.productName,
            p.note,
            p.amount.toString(),
            formatDay(p.boughtAt),
          ]),
        )
        .toList();
    // Their bills, and on top what is owed for phones: all the shop owes
    // them. The three numbers below stay their bills'.
    final billsDue = balance?.due ?? 0;
    final due = roundMoney(billsDue + phonesOwed);
    final since = balance?.owedSince;
    Widget stat(String label, num v, {bool bad = false}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(
            rupees(v),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: bad ? theme.colorScheme.error : null,
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      body: DetailList(
        padding: PlusRoom.under(
          context,
          const EdgeInsets.fromLTRB(16, 16, 16, 96),
        ),
        children: [
          DetailHero(
            icon: SolarIconsOutline.delivery,
            height: 150,
            summaryKey: const Key('supplier-summary'),
            summary: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SummaryTitle(name),
                const SizedBox(height: 4),
                Text(l10n.supplierOwed, style: theme.textTheme.bodySmall),
                SummaryAmount(
                  rupees(due),
                  pill: due > 0
                      ? null
                      : Text(
                          l10n.supplierSettled,
                          style: TextStyle(
                            color: context.shopColors.good,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                if (phonesOwed > 0)
                  Text(
                    l10n.supplierPhonesPart(rupees(phonesOwed)),
                    key: const Key('supplier-phones-part'),
                    style: theme.textTheme.bodySmall,
                  ),
                if (since != null)
                  Text(
                    l10n.supplierOwedSince(formatDay(since)),
                    style: theme.textTheme.bodySmall,
                  ),
                if (note.isNotEmpty)
                  Text(
                    note,
                    key: const Key('supplier-note'),
                    style: theme.textTheme.bodySmall,
                  ),
                if (phone.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  ContactButtons(
                    phone: phone,
                    message: l10n.waHello(name, shopNameOf(context)),
                  ),
                ],
                // Edit: name, number and note in one form (owner,
                // 2026-12-22). Their number alone, kept with the supplier in
                // Settings: the same place the product form keeps it (U16).
                if (settings != null) ...[
                  const SizedBox(height: ButtonGap.underBox),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: ButtonGap.between,
                      runSpacing: ButtonGap.between,
                      children: [
                        BoxAction(
                          key: const Key('supplier-edit'),
                          onPressed: () =>
                              addOrEditSupplier(context, name: name),
                          icon: SolarIconsOutline.pen,
                          label: l10n.contactEditSupplier,
                        ),
                        BoxAction(
                          key: const Key('supplier-phone-edit'),
                          onPressed: () => _editPhone(phone),
                          icon: SolarIconsOutline.phone,
                          label: phone.trim().isEmpty
                              ? l10n.supplierAddPhone
                              : l10n.supplierChangePhone,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Card(
            key: const Key('supplier-numbers'),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  stat(l10n.supplierBought, balance?.bought ?? 0),
                  stat(l10n.supplierPaid, balance?.paid ?? 0),
                  stat(l10n.supplierOwed, billsDue, bad: billsDue > 0),
                ],
              ),
            ),
          ),
          if (phones.isNotEmpty)
            Card(
              key: const Key('supplier-phones'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        l10n.supplierPhonesTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    for (final d in phones) OwedPhoneRow(device: d),
                  ],
                ),
              ),
            ),
          if (products.isNotEmpty)
            Card(
              key: const Key('supplier-products'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.supplierProductsTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    for (final p in products)
                      ListTile(
                        key: Key('supplier-product-${p.id}'),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(p.title),
                        trailing: const Icon(SolarIconsOutline.altArrowRight),
                        onTap: () => openPage(context, '/products/${p.id}'),
                      ),
                  ],
                ),
              ),
            ),
          _RawForRepairs(supplier: name),
          Card(
            key: const Key('supplier-purchases'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.supplierPurchasesTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (searchable)
                    NavySearchBlock(
                      fieldKey: const Key('supplier-purchase-search'),
                      hint: l10n.searchEverythingHint,
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  if (searchable && shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        l10n.noMatchFor(_query),
                        key: const Key('supplier-purchase-no-match'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  for (final p in shown)
                    supplierPurchaseTile(
                      context,
                      p,
                      onTap: () => openPurchase(context, p.id),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      // The page runs on under the shell's +, so this one stands above it,
      // where it stood before (PlusRoom).
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: PlusRoom.of(context)),
        child: FloatingActionButton.extended(
          key: const Key('supplier-new-purchase'),
          heroTag: 'supplier-detail-new',
          onPressed: () => addSupplierPurchase(context, supplier: name),
          icon: const Icon(SolarIconsOutline.addCircle),
          label: Text(l10n.newPurchase),
        ),
      ),
    );
  }

  static DateTime _boughtAt(SecondHandDevice d) =>
      d.purchasedAt ?? d.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

  /// Add, change or take off the supplier's number.
  Future<void> _editPhone(String now) async {
    final settings = context.read<SettingsRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final typed = await askSupplierNumber(
      context,
      supplier: name,
      initial: now,
      title: now.trim().isEmpty
          ? l10n.supplierAddPhone
          : l10n.supplierChangePhone,
      canClear: true,
    );
    if (typed == null || typed == now.trim() || !mounted) return;
    final result = await settings.setSupplierPhone(name, typed);
    if (!result.ok) {
      messenger.showSnackBar(SnackBar(content: Text(result.error!)));
    }
  }
}

/// RAW MATERIAL FOR REPAIRS (owner, 2026-12-29)
///
/// Every repair whose raw material came from this supplier, newest first,
/// and what it came to. A tap opens the repair. A record only: none of it is
/// in the three numbers or in what is owed. Nothing shows when there is none.
class _RawForRepairs extends StatefulWidget {
  const _RawForRepairs({required this.supplier});

  final String supplier;

  @override
  State<_RawForRepairs> createState() => _RawForRepairsState();
}

class _RawForRepairsState extends State<_RawForRepairs> {
  /// The jobs this phone does not keep by itself, read once.
  List<ServiceOrder> _older = const [];
  bool _failed = false;

  /// Five to start with, so a long history does not push the purchases away.
  bool _all = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final found = await context
          .read<ServiceRepository>()
          .fetchRawMaterialJobs(widget.supplier);
      if (mounted) setState(() => _older = found);
    } on ProviderNotFoundException {
      return;
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final List<ServiceOrder> live;
    try {
      live = context.watch<ServiceRepository>().orders;
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }
    // The live copy of a job wins over the one read when the page opened.
    final byId = {
      for (final o in _older) o.id: o,
      for (final o in live) o.id: o,
    };
    final jobs = [
      for (final o in byId.values)
        if (o.boughtRawFrom(widget.supplier)) o,
    ]..sort((a, b) => _day(b).compareTo(_day(a)));
    if (jobs.isEmpty && !_failed) return const SizedBox.shrink();
    num from(ServiceOrder o) => rawBuysTotal([
      for (final b in o.rawMaterialFrom)
        if (sameSupplierName(b.supplier, widget.supplier)) b,
    ]);
    final total = roundMoney(jobs.fold<num>(0, (t, o) => t + from(o)));
    return Card(
      key: const Key('supplier-raw'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.supplierRawTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (jobs.isNotEmpty)
              Text(
                l10n.supplierRawTotal(rupees(total)),
                key: const Key('supplier-raw-total'),
                style: theme.textTheme.bodySmall,
              ),
            if (_failed)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.supplierRawFailed,
                  key: const Key('supplier-raw-failed'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            for (final o in _all ? jobs : jobs.take(5))
              ListTile(
                key: Key('supplier-raw-${o.id}'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(o.title),
                subtitle: Text(formatDay(_day(o))),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      rupees(from(o)),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(SolarIconsOutline.altArrowRight, size: 18),
                  ],
                ),
                onTap: () => openPage(context, '/service/${o.id}'),
              ),
            if (!_all && jobs.length > 5)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: BoxAction(
                  key: const Key('supplier-raw-all'),
                  onPressed: () => setState(() => _all = true),
                  label: l10n.showAllPhones,
                ),
              ),
          ],
        ),
      ),
    );
  }

  static DateTime _day(ServiceOrder o) =>
      o.receivedAt ?? o.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
}
