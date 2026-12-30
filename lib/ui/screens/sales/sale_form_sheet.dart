import '../../widgets/big_box.dart';
import '../../widgets/marked_text.dart';
import '../../widgets/easy_numbers.dart';
import '../../widgets/shake.dart';
import '../../widgets/field_help.dart';
import '../../../domain/shops/permissions.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/plain_notes.dart';
import '../../widgets/shop_picture.dart';
import '../../widgets/margins.dart';
import '../products/missing_cost.dart' show askProductCost;
import '../../widgets/discard_guard.dart';

import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../widgets/contact_buttons.dart';
import '../../../domain/common/contact_links.dart';
import 'bill_print.dart';
import '../service/technician_picker.dart';

import '../../widgets/input_rules.dart';
import '../../../l10n/value_labels.dart';
import '../../../l10n/display_labels.dart' show serviceStatusLabel;

import 'package:provider/provider.dart';

import '../../../data/settings_repository.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../data/bill_enquiries.dart';
import '../../../data/bill_exchange.dart';
import '../../../data/bill_points.dart';
import '../../../data/customer_repository.dart';
import '../../../data/enquiry_repository.dart';
import '../../widgets/customer_picker.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/shop_ui.dart';
import '../../../data/offline_write.dart' show NeedsInternet;
import '../../../data/bill_repairs.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../data/shop_repository.dart';
import '../../../app/auth_state.dart';
import '../../../data/product_repository.dart';
import '../../../data/second_hand_repository.dart';
import '../../../domain/common/form_draft.dart';
import '../../../domain/common/money.dart';
import '../../../domain/customers/customer.dart';
import '../../../domain/customers/wallet.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/inventory/stock_list.dart';
import '../../../domain/products/product.dart';
import '../../../domain/products/product_list.dart';
import '../../../domain/sales/payment_methods.dart';
import '../../../domain/sales/card_charge.dart';
import '../../widgets/card_charge_text.dart';
import '../../../domain/sales/repair_line.dart';
import '../../../data/label_repository.dart';
import '../../../domain/labels/label_entry.dart';
import '../../../domain/labels/label_target.dart';
import '../../../domain/service/order_state.dart';
import '../../../domain/service/repair_for_bill.dart';
import '../../../domain/service/service_order.dart';
import '../../widgets/barcode_scan.dart';
import '../../../domain/settings/after_saving.dart';
import '../../widgets/after_saving.dart';
import '../ratings/rating_button.dart';
import '../service/hand_over_page.dart' show openHandOver;
import '../service/repair_for_bill_page.dart' show openRepairForBill;
import '../../../domain/sales/exchange.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/sales/sale_item.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/pay_fields.dart';
import '../../widgets/pay_row.dart';
import '../../widgets/pay_note.dart';
import '../../widgets/pay_tiles.dart';
import '../../widgets/small_form.dart';
import '../../widgets/step_title.dart';
import '../../widgets/typing_to_top.dart';
import '../second_hand/second_hand_form_sheet.dart'
    show ExchangeSeller, openPurchaseSheet;
import 'exchange_picker.dart';
import 'finance_form.dart';
import 'sale_discount_sheet.dart';
import '../../widgets/discount_sheet.dart' show DiscountTyped;
import '../../widgets/form_jump.dart';
import '../../widgets/form_steps.dart';
import '../../widgets/scan_many.dart';
import '../../../domain/sales/scan_to_bill.dart';
import '../../theme/app_theme.dart';
import '../../theme/label_above_border.dart' show boxIcon;
import '../../theme/form_look.dart';
import '../../widgets/more_sheet.dart';
import '../../theme/shop_icons.dart';

/// RAISING A BILL
///
/// Four sections, the order the counter works in: customer, items, payment,
/// summary.
///
/// The rule that shapes this screen: **nothing moves until Complete.** Adding
/// a handset to the bill does not mark it sold, and closing the sheet leaves
/// the shelf exactly as it was. "Complete sale" is one step that takes the
/// wallet payment, marks the handsets sold and assigns the invoice number —
/// and refuses the lot if a handset has gone out from under the bill
/// meanwhile.
///
/// Only sellable stock reaches the picker. The rest is still loaded, so a
/// handset that is on the bench or already sold can say so rather than
/// appearing not to exist.
/// Answers the completed bill, or null when it was closed or only drafted.
///
/// [visitRepairs]: the ids of a visit's other Ready repairs, picked on the
/// hand-over page of the first one (flow review 15). A new bill takes each
/// through the Repair button's steps once it is open.
Future<Sale?> openSaleSheet(
  BuildContext context, {
  Sale? existing,
  List<SaleItem> initialItems = const [],
  String initialPhone = '',
  String initialName = '',
  List<String> visitRepairs = const [],
}) async {
  // Making bills is a role switch (permissions.dart).
  if (!mayOrSay(context, Perm.billMake)) return null;
  final sales = context.read<SalesRepository>();
  final stock = context.read<SecondHandRepository>();
  final productsRepo = context.read<ProductRepository>();
  final customers = context.read<CustomerRepository>();
  final drafts = context.read<DraftStore>();
  // Optional: the discount types and wallet points come from it.
  SettingsRepository? settings;
  try {
    settings = context.read<SettingsRepository>();
  } on ProviderNotFoundException {
    settings = null;
  }
  // Optional: the repairs a bill hands back (owner, 2026-12-24).
  ServiceRepository? repairs;
  try {
    repairs = context.read<ServiceRepository>();
  } on ProviderNotFoundException {
    repairs = null;
  }
  final done = await showModalBottomSheet<Object>(
    context: context,
    isScrollControlled: true,
    // No swipe-down close: a slip of the thumb lost a half-filled form
    // (owner, 2026-12-17). Back, a tap outside and the X close it, and
    // they ask first once something was typed (DiscardGuard.guardClose).
    showDragHandle: false,
    enableDrag: false,
    useSafeArea: true,
    // Over the whole app, not inside the tab, so the bottom bar does not
    // sit under the form's own buttons.
    useRootNavigator: true,
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider<SalesRepository>.value(value: sales),
        ChangeNotifierProvider<SecondHandRepository>.value(value: stock),
        ChangeNotifierProvider<ProductRepository>.value(value: productsRepo),
        ChangeNotifierProvider<CustomerRepository>.value(value: customers),
        Provider<DraftStore>.value(value: drafts),
        if (settings != null)
          ChangeNotifierProvider<SettingsRepository>.value(value: settings),
        if (repairs != null)
          ChangeNotifierProvider<ServiceRepository>.value(value: repairs),
      ],
      child: FractionallySizedBox(
        heightFactor: 0.95,
        child: GreenWhiteForm(
          // Less green, as Buy phone and Repair (owner, 2026-12-29).
          calm: true,
          child: SaleForm(
            existing: existing,
            initialItems: initialItems,
            initialPhone: initialPhone,
            initialName: initialName,
            visitRepairs: visitRepairs,
          ),
        ),
      ),
    ),
  );
  if (done is Sale && context.mounted) {
    // One sheet after the bill: print it, send it, thank them, or start
    // the next one (owner, 2026-12-20).
    await showBillDoneSheet(context, done, fromBillPage: existing != null);
  }
  return done is Sale ? done : null;
}

/// The WhatsApp thank-you for a bill, with what is still owed on it (18 Dec
/// list, 23). A finance company's share is not the customer's to pay.
String thankYouSaleText(
  AppLocalizations l10n, {
  required String shop,
  required Sale sale,
}) {
  // What the customer paid: the card charge is part of it.
  final amount = rupees(sale.total + sale.cardCharge);
  return !sale.isFinanced && sale.stillOwed > 0
      ? l10n.thankYouSaleOwed(
          shop,
          sale.invoiceNumber,
          amount,
          rupees(sale.stillOwed),
        )
      : l10n.thankYouSale(shop, sale.invoiceNumber, amount);
}

/// The repair this bill gave back, or null: the last one when it has more.
ServiceOrder? _givenBackOn(BuildContext context, Sale sale) {
  try {
    final repairs = context.read<ServiceRepository>();
    return sale.repairLines
        .map((l) => repairs.byId(l.recordId ?? ''))
        .nonNulls
        .where((o) => o.closed && !o.isShopStock)
        .lastOrNull;
  } on ProviderNotFoundException {
    return null;
  }
}

/// "BILL DONE": WHAT THE COUNTER DOES NEXT
///
/// Print the bill, send its PDF, say thank you on WhatsApp (when there is a
/// number), or start a new bill. The sheet stays up after printing or
/// sending, so more than one can be done; New bill closes it and opens an
/// empty bill. "Open the bill" goes to its page, except when the form was
/// opened from that page (finishing a draft): it is already there.
///
/// Settings > After saving: a step set to go by itself is done before the
/// sheet, one that is off has no button here. A bill with a repair on it
/// prints as the repair given back says, and can ask for its rating.
Future<void> showBillDoneSheet(
  BuildContext context,
  Sale sale, {
  bool fromBillPage = false,
}) async {
  final l10n = context.l10n;
  String shop = '';
  try {
    shop = context.read<AuthState>().shopName ?? '';
  } on ProviderNotFoundException {
    shop = '';
  }
  final thanks = whatsAppUri(
    sale.customerPhone,
    thankYouSaleText(l10n, shop: shop, sale: sale),
  );
  final router = GoRouter.maybeOf(context);
  final given = _givenBackOn(context, sale);
  final print = afterDo(
    context,
    sale.repairLines.isEmpty ? AfterStep.billPrint : AfterStep.backPrint,
  );
  final thank = afterDo(context, AfterStep.billWhatsApp);
  final share = afterDo(context, AfterStep.billShare);
  final rate = afterDo(context, AfterStep.backRating);
  final rating = given == null ? null : RatingButton(order: given);
  final canRate = rating != null && rating.canSendLink(context);
  // A bill waiting for the internet has no number yet: nothing goes by
  // itself.
  if (sale.completed && !sale.pendingCompletion) {
    if (print == AfterDo.auto) await printBill(context, sale, straight: true);
    if (thank == AfterDo.auto && thanks != null && context.mounted) {
      await awayAndBack(() => openContactLink(context, thanks));
    }
    if (share == AfterDo.auto && context.mounted) {
      await awayAndBack(() => shareBill(context, sale));
    }
    if (rate == AfterDo.auto && canRate && context.mounted) {
      await awayAndBack(() => rating.sendLink(context));
    }
    if (!context.mounted) return;
  }
  final next = await showInputSheet<String>(
    context: context,
    builder: (sheet) => InputSheet(
      key: const Key('bill-done'),
      picture: const ShopPicture(Picture.success, width: 180),
      title: Text(sheet.l10n.billsDoneTitle),
      closable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${sale.invoiceNumber} — ${rupees(sale.total + sale.cardCharge)}'
            '${sale.balanceDue > 0 ? sheet.l10n.billStillOwed(formatIndianNumber(sale.balanceDue)) : ''}',
            key: const Key('bill-done-summary'),
          ),
          if (router != null && !fromBillPage)
            TextButton(
              key: const Key('saved-open'),
              onPressed: () => Navigator.of(sheet).pop('open'),
              child: Text(sheet.l10n.shdOpenBill),
            ),
        ],
      ),
      actions: [
        TextButton.icon(
          key: const Key('bill-done-new'),
          onPressed: () => Navigator.of(sheet).pop('new'),
          icon: const Icon(SolarIconsOutline.addCircle),
          label: Text(sheet.l10n.shortcutNewBill),
        ),
        if (canRate && rate != AfterDo.off)
          OutlinedButton.icon(
            key: const Key('bill-done-rating'),
            onPressed: () => rating.sendLink(context),
            icon: const Icon(ShopIcons.whatsapp),
            label: Text(sheet.l10n.askForRating),
          ),
        if (thanks != null && thank != AfterDo.off)
          OutlinedButton.icon(
            key: const Key('bill-done-thanks'),
            onPressed: () => openContactLink(context, thanks),
            icon: const Icon(ShopIcons.whatsapp),
            label: Text(sheet.l10n.billsDoneThanks),
          ),
        if (share != AfterDo.off)
          OutlinedButton.icon(
            key: const Key('bill-done-share'),
            onPressed: () => shareBill(context, sale),
            icon: const Icon(SolarIconsOutline.share),
            label: Text(sheet.l10n.billsDoneShare),
          ),
        if (print != AfterDo.off)
          FilledButton.icon(
            key: const Key('bill-done-print'),
            onPressed: () => printBill(context, sale),
            icon: const Icon(SolarIconsOutline.printer),
            label: Text(sheet.l10n.printInvoice),
          ),
      ],
    ),
  );
  if (!context.mounted) return;
  if (next == 'open') {
    router?.go('/sales/${sale.id}');
  } else if (next == 'new') {
    // Not waited for: whoever opened this bill carries on with it.
    unawaited(openSaleSheet(context));
  }
}

class SaleForm extends StatefulWidget {
  const SaleForm({
    super.key,
    this.existing,
    this.initialItems = const [],
    this.initialPhone = '',
    this.initialName = '',
    this.visitRepairs = const [],
  });

  /// The customer a new bill starts with (from an enquiry).
  final String initialPhone;
  final String initialName;

  final Sale? existing;

  /// Lines a new bill starts with — the handset whose page "Sell" was
  /// pressed on.
  final List<SaleItem> initialItems;

  /// The ids of the same visit's other Ready repairs to put on a new bill,
  /// each through its own hand-over first (flow review 15).
  final List<String> visitRepairs;

  @override
  State<SaleForm> createState() => _SaleFormState();
}

class _SaleFormState extends State<SaleForm> with DiscardGuard<SaleForm> {
  @override
  String formState() => formFingerprint(_asSale().toMap());

  final _phone = GroupedDigitsController.phone();
  final _name = TextEditingController();
  final _address = TextEditingController();

  /// Anything to remember about the bill (S4). Optional.
  final _notes = TextEditingController();
  final _payNote = TextEditingController();

  /// Starts empty: the counter types what came in, or taps "All ₹X" (owner,
  /// 2026-12-24; flow review 24). Empty reads as nothing paid, which
  /// Complete asks about.
  final _paid = MoneyBoxController();

  /// What "All ₹X" put in the box; null when it was not tapped or
  /// something else has been typed since. While it stands, the box follows
  /// the bill if a line or the wallet changes.
  String? _filled;

  /// How many times Next or Complete was refused: a wrong amount shakes.
  int _refused = 0;

  /// How many times the form was started over: a line taken off before that
  /// does not come back with Undo.
  int _startedOver = 0;
  final _wallet = MoneyBoxController();

  /// A discount on the whole bill (fix prompt 108, B8): amount, why, who.
  num _billDiscount = 0;
  String _billDiscountReason = '';
  String _billDiscountBy = '';

  /// How that discount was given, and the percent or the price agreed that
  /// was typed (0 in rupees): a percent follows the lines when they change,
  /// a price agreed stays the price (B-6 of 23 December).
  DiscountTyped _billDiscountKind = DiscountTyped.rupees;
  num _billDiscountTyped = 0;

  /// The company last picked on this form: Finance tapped again comes back
  /// to it. A new bill starts with none picked; the company is tapped, as
  /// every money choice is (owner, 24 December; flow review 24).
  String? _company;

  /// Complete is under way: a second tap does nothing, and a new customer
  /// is not filed twice before the busy cover is up.
  bool _completing = false;

  /// Completing was tried and ended in an error: part of it may have gone
  /// through (a phone marked sold). Closing the form then keeps the bill as
  /// a draft rather than throwing it away out of sight.
  bool _completeTried = false;

  /// Whose wallet the wallet box was typed for: another customer, or none,
  /// empties it (its box is hidden then, and Complete was refused with no
  /// way to fix it).
  String? _walletFor;

  /// The finance company's loan / application number (B10).
  final _financeRef = TextEditingController();

  /// "No number yet" ticked: the loan number is not skipped by accident
  /// (owner, 2026-12-24); without it the company's payment cannot be
  /// matched on Finance to receive.
  bool _noFinanceRef = false;

  /// Split: how much came in by each way.
  final _split = {
    for (final m in const ['Cash', 'UPI', 'Card']) m: MoneyBoxController(),
  };

  /// Financed: how the down payment was paid, through the one pay row
  /// (flow review 40): tapped, never assumed (owner, 2026-12-24), or split
  /// in cash and UPI (change A).
  final _down = PayChoice();

  /// The down payment's way as the bill keeps it: as the bill's own way, a
  /// kept draft with none tapped yet is written as cash.
  String get _downMethod => _down.method ?? 'Cash';

  /// The kind of card paid with, for the card charge: 'Debit' or 'Credit'.
  /// Nothing picked until tapped (owner, 2026-12-24): a credit card swiped
  /// with Debit left on was charged at the debit rate.
  String? _cardKind;

  /// How the change from a repair's advance goes back (flow review 38):
  /// Cash or UPI, tapped, nothing picked until then.
  String? _changeWay;
  static const _changeWays = ['Cash', 'UPI'];

  /// The customer's old phone, given in exchange (exchange.dart).
  ExchangePhone? _exchange;

  /// How the part of its price above the bill goes to them: tapped.
  String? _extraWay;

  final _items = <SaleItem>[];

  /// Who made the sale: whoever is signed in, unless another is picked.
  String _soldBy = '';
  String _soldByUid = '';

  /// The discount type picked for this bill ("Family"), or null.
  String? _discountType;

  ShopSettings? get _settings {
    try {
      return context.read<SettingsRepository>().settings;
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// The shop's discount groups once they are known for sure; null while
  /// settings are still loading, could not be read, or are not there.
  Map<String, num>? get _knownGroups {
    try {
      final repo = context.read<SettingsRepository>();
      if (repo.loading || repo.error != null) return null;
      return repo.settings.discountTypes;
    } on ProviderNotFoundException {
      return null;
    }
  }

  static DiscountTyped _kindOf(String mode) => switch (mode) {
    'percent' => DiscountTyped.percent,
    'finalPrice' => DiscountTyped.finalPrice,
    _ => DiscountTyped.rupees,
  };

  /// Each handset line with the phone's name, IMEI and label as its record
  /// has them now; the price agreed and the discount stay.
  void _refreshHandsets() {
    final devices = _readOr<SecondHandRepository, SecondHandRepository?>(
      (r) => r,
      null,
    );
    if (devices == null) return;
    for (var i = 0; i < _items.length; i++) {
      final line = _items[i];
      if (line.source != LineSource.secondHand) continue;
      final d = devices.byId(line.recordId ?? '');
      if (d == null) continue;
      _items[i] = line.copyWith(
        description: d.title,
        imei: d.imei,
        labelNumber: d.labelNumber,
      );
    }
  }

  /// The discount typed on each line by hand, kept beside [_items]: a group
  /// discount never wipes it (report 2, #3).
  final _ownDiscount = <num>[];

  num _ownAt(int i) =>
      i < _ownDiscount.length ? _ownDiscount[i] : _items[i].discount;

  /// A line with the picked group's percent off, or its own typed discount
  /// when that is larger; no group: its own discount.
  SaleItem _discounted(SaleItem item, {num? own}) =>
      _discountedBy(_discountType, item, own ?? item.discount);

  SaleItem _discountedBy(String? type, SaleItem item, num mine) {
    if (type == null) return item.copyWith(discount: mine);
    final pct = _settings?.discountTypes[type] ?? 0;
    final group = roundMoney(item.gross * pct / 100);
    return item.copyWith(discount: group > mine ? group : mine);
  }

  void _addLine(SaleItem item) {
    _ownDiscount.add(item.discount);
    _items.add(_discounted(item));
    // A product with no cost price: the owner is asked for it once, as it
    // goes on the bill (owner, 2026-12-24), or its whole price counts as
    // profit. Staff cannot see cost; theirs wait on the Products page.
    final id = item.recordId ?? '';
    if (item.source == LineSource.product &&
        id.isNotEmpty &&
        item.costPrice <= 0 &&
        !_costAsked.contains(id) &&
        canSeeMargins(context, listen: false)) {
      _costAsked.add(id);
      WidgetsBinding.instance.addPostFrameCallback((_) => _askLineCost(id));
    }
  }

  /// Products already asked about on this bill: asked once each.
  final _costAsked = <String>{};

  Future<void> _askLineCost(String productId) async {
    if (!mounted) return;
    final product = _readOr<ProductRepository, Product?>(
      (r) => r.byId(productId),
      null,
    );
    if (product == null || product.costPrice > 0) return;
    final cost = await askProductCost(context, product);
    if (!mounted || cost == null || cost <= 0) return;
    setState(() {
      for (var i = 0; i < _items.length; i++) {
        final line = _items[i];
        if (line.source == LineSource.product && line.recordId == productId) {
          _items[i] = line.withCostPrice(cost);
        }
      }
    });
    _recompute();
  }

  void _pickDiscount(String? type) {
    setState(() {
      _discountType = type;
      for (var i = 0; i < _items.length; i++) {
        _items[i] = _discounted(_items[i], own: _ownAt(i));
      }
    });
    _recompute();
  }

  Customer? _customer;

  /// What is typed in the customer search box and not picked yet.
  final _customerQuery = TextEditingController();
  String _method = 'Cash';

  /// "Paid by" was tapped (owner, 2026-12-24): a new bill no longer copies
  /// the last bill's way, so a cash customer is never given the card charge
  /// of the bill before. Complete waits for a tap. [_method] is only a
  /// stand-in for the sums until then.
  bool _methodPicked = false;

  /// A customer in another state: GST prints as IGST. Asked only when the
  /// shop charges GST at all ([_shopChargesGst]).
  bool _interState = false;
  bool _shopChargesGst = false;
  SaleValidation _result = const SaleValidation({}, {});
  bool _submitted = false;

  /// The step on screen: 0 the bill, 1 the payment.
  int _step = 0;

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  /// The bill step's Next was pressed: its boxes say what is missing from
  /// then on, as after Complete.
  bool _triedBill = false;

  /// Next: the bill step is checked the way Complete checks it (who it is
  /// for, what is on it), and the form stays on it, at the first thing
  /// missing, until it is filled (owner, 2026-12-25).
  Future<void> _next() async {
    _recompute();
    final here = [
      for (final k in _result.errors.keys)
        if (_stepOf(k) == 0) k,
    ];
    setState(() => _triedBill = true);
    if (here.isEmpty) {
      _goTo(1);
      return;
    }
    final said = ScaffoldMessenger.of(context);
    final firstError = _worded(ruleText(context, _result.errors[here.first]!));
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final jumped = await jumpToFirstError(context, [
      for (final k in here)
        Key(k == 'customer' ? 'sale-customerSearch' : 'sale-$k'),
    ]);
    if (mounted) setState(() => _refused++);
    if (!jumped) said.showSnackBar(SnackBar(content: Text(firstError)));
  }

  /// The step a rule's field is on: who and what on the bill, the rest on
  /// the payment.
  static int _stepOf(String rule) =>
      rule == 'customer' || rule == 'items' ? 0 : 1;

  /// The camera stays open: every phone or product scanned goes onto the
  /// bill at once, and Done closes it (owner, 2026-12-24: "keep scanning
  /// while showing the product picked and a done button on right").
  Future<void> _scanOntoBill() async {
    FocusManager.instance.primaryFocus?.unfocus();
    _scannedRepair = null;
    await scanMany(
      context,
      title: context.l10n.saleScanNext,
      onCode: _takeScan,
    );
    // A repair's sticker (or its job number, or the phone's IMEI) closed
    // the camera: it goes on the way the Repair button puts one on, with
    // the hand-over checks and costs first (flow review #27).
    final job = _scannedRepair;
    _scannedRepair = null;
    final repo = _repairsOrNull();
    if (job == null || repo == null || !mounted) return;
    await _readyAndAdd(repo, job);
  }

  /// The repair a scan found, waiting for the camera to close.
  ServiceOrder? _scannedRepair;

  /// One code from the camera: onto the bill, or why not.
  FutureOr<ScanStep> _takeScan(String code) {
    final l10n = context.l10n;
    final found = findForBill(
      code,
      devices: _readOr<SecondHandRepository, Iterable<SecondHandDevice>>(
        (r) => r.devices,
        const [],
      ),
      products: _readOr<ProductRepository, Iterable<Product>>(
        (r) => r.products,
        const [],
      ),
    );
    switch (found) {
      case BillScanHandset(:final device):
        final already = _items.any(
          (i) => i.source == LineSource.secondHand && i.recordId == device.id,
        );
        if (already) {
          return ScanStep(l10n.saleScanAlready(device.title), problem: true);
        }
        setState(() => _addLine(handsetLine(device)));
        _linesChanged();
        return ScanStep(l10n.saleScanAdded(device.title), added: device.title);
      case BillScanProduct(:final product):
        // One piece a scan; the same product scanned again is one more on
        // its line, never more than the shelf has.
        final onBill = productQuantities(Sale(id: 'x', items: _items));
        if (product.stockCount - (onBill[product.id] ?? 0) <= 0) {
          return ScanStep(l10n.saleScanNoneLeft(product.title), problem: true);
        }
        final at = _items.indexWhere(
          (i) => i.source == LineSource.product && i.recordId == product.id,
        );
        setState(() {
          if (at >= 0) {
            _items[at] = _discounted(
              _items[at].copyWith(quantity: _items[at].quantity + 1),
              own: _ownAt(at),
            );
          } else {
            _addLine(
              SaleItem(
                description: product.title,
                unitPrice: product.sellingPrice,
                quantity: 1,
                source: LineSource.product,
                recordId: product.id,
                labelNumber: product.labelNumber,
                // What a piece cost on the day, for the bill's profit (S12).
                costPrice: product.costPrice,
              ),
            );
          }
        });
        _linesChanged();
        return ScanStep(
          l10n.saleScanAdded(product.title),
          added: product.title,
        );
      case BillScanNotSellable(:final device):
        // In the shop, but not to be sold now: why, as the stock picker
        // says it (B-10).
        final why = device.isSold
            ? l10n.alreadySold
            : device.needsPrice && !device.isBeingRepaired
            ? l10n.waitsForPrice
            : l10n.onBenchNotReady;
        return ScanStep(
          l10n.saleScanCannotSell(device.title, why),
          problem: true,
        );
      case BillScanNothing(:final code):
        // Not a phone or a product: perhaps a repair, by the same lookup
        // as the Repair button's scan (flow review #27).
        final repo = _repairsOrNull();
        if (repo == null) {
          return ScanStep(l10n.saleScanNothing(code), problem: true);
        }
        ScanStep? repair(String? labelId) {
          final r = _repairForCode(repo, code, labelId: labelId);
          if (r.why case final why?) return ScanStep(why, problem: true);
          final job = r.job;
          if (job == null) return null;
          _scannedRepair = job;
          return ScanStep(
            l10n.saleScanRepairFound(job.orderNumber),
            closes: true,
          );
        }

        final here = repair(_repairLabelOf(code));
        if (here != null) return here;
        // Perhaps an older sticker, which this phone no longer keeps: the
        // server knows them all (R-142).
        return _askRepairLabel(code).then(
          (id) =>
              (id == null || !mounted ? null : repair(id)) ??
              ScanStep(l10n.saleScanNothing(code), problem: true),
        );
    }
  }

  /// [_repairLabelOf], asking the server for a sticker this phone does not
  /// keep. Null when it is not a repair's, or the server cannot be reached.
  Future<String?> _askRepairLabel(String code) async {
    final here = _repairLabelOf(code);
    if (here != null) return here;
    final number = int.tryParse(code.trim());
    final labels = _readOr<LabelRepository, LabelRepository?>((r) => r, null);
    if (number == null || labels == null) return null;
    try {
      final entry = await labels
          .fetch(number)
          .timeout(const Duration(seconds: 6));
      return entry != null && entry.kind == LabelTargetKind.service
          ? entry.recordId
          : null;
    } catch (_) {
      // Not reachable: the job number and IMEI still answer.
      return null;
    }
  }

  /// The job a repair sticker [code] is on, from the stickers this phone
  /// keeps (the camera cannot wait for the server). Null when it is not one.
  String? _repairLabelOf(String code) {
    final number = int.tryParse(code.trim());
    if (number == null) return null;
    final entry = _readOr<LabelRepository, LabelEntry?>(
      (r) => r.byNumber(number),
      null,
    );
    return entry != null && entry.kind == LabelTargetKind.service
        ? entry.recordId
        : null;
  }

  /// A scanned code as a repair for this bill, the one lookup both scans
  /// use: its sticker ([labelId]), its job number or the phone's IMEI. The
  /// job when it can go on; the words for why not when it cannot; neither
  /// when no repair has the code.
  ({ServiceOrder? job, String? why}) _repairForCode(
    ServiceRepository repo,
    String code, {
    String? labelId,
  }) {
    final found = findRepairForBill(code, repo.orders, labelRecordId: labelId);
    return switch (found) {
      RepairScanNothing() => (job: null, why: null),
      RepairScanFound(:final order) => switch (repairBillBlock(
        order,
        onThisBill: _repairIdsOnBill,
        waiting: _repairsOnWaitingBills(),
      )) {
        null => (job: order, why: null),
        final RepairBillBlock block => (
          job: null,
          why: _repairBlockWords(block, order),
        ),
      },
    };
  }

  /// The most line [i] can take of its product: what is on the shelf less
  /// the other lines of it on this bill. Null when it is not a product (no
  /// shelf to count) or the product is not known here.
  int? _mostOf(int i) {
    final line = _items[i];
    if (line.source != LineSource.product) return null;
    final product = _readOr<ProductRepository, Product?>(
      (r) => r.byId(line.recordId ?? ''),
      null,
    );
    if (product == null) return null;
    final onBill = productQuantities(Sale(id: 'x', items: _items));
    final others = (onBill[product.id] ?? 0) - line.effectiveQuantity;
    return product.stockCount - others;
  }

  /// A repository from above the form, or [fallback] when there is none (a
  /// test pumping the form bare).
  T _readOr<R, T>(T Function(R) read, T fallback) {
    try {
      return read(context.read<R>());
    } on ProviderNotFoundException {
      return fallback;
    }
  }

  String get _draftKey => draftKey('sale', id: widget.existing?.id);

  @override
  void initState() {
    super.initState();
    for (final c in [_phone, _name, _paid, _wallet, ..._split.values]) {
      c.addListener(_recompute);
    }
    // A new bill, or a draft saved without a name (INV-20261201-001, report
    // 2 #24): whoever is signed in took it, until somebody picks otherwise.
    if (widget.existing == null || widget.existing!.soldBy.trim().isEmpty) {
      try {
        final me = context.read<AuthState>().user;
        _soldBy = me?.label ?? '';
        _soldByUid = me?.uid ?? '';
      } on ProviderNotFoundException {
        // Pumped bare in a test.
      }
    }
    final e = widget.existing;
    if (e != null) {
      _phone.text = e.customerPhone;
      if (e.soldBy.trim().isNotEmpty) {
        _soldBy = e.soldBy;
        _soldByUid = e.soldByUid;
      }
      _billDiscount = e.billDiscount;
      _billDiscountReason = e.billDiscountReason;
      _billDiscountBy = e.billDiscountBy;
      _billDiscountKind = _kindOf(e.billDiscountMode);
      _billDiscountTyped = e.billDiscountValue;
      if (e.financeRef.isNotEmpty) {
        _financeRef.text = e.financeRef;
      }
      _name.text = e.customerName;
      // The address and notes the draft was kept with (S3, S4).
      _address.text = e.customerAddress;
      _notes.text = e.notes;
      _payNote.text = e.paymentNote;
      // The discount group it was kept with (S14). Its percent is already
      // on the lines.
      _discountType = e.discountGroup.isEmpty ? null : e.discountGroup;
      // A bill shows exactly what was paid, 0 included.
      final counter = e.paidBy?.values.fold<num>(0, (a, b) => a + b);
      _paid.text =
          e.status == SaleStatus.draft &&
              (e.paidBy == null || (counter ?? 0) <= 0)
          // A draft with nothing taken yet starts empty, as a new bill does.
          ? ''
          : '${roundMoney(counter ?? (e.amountPaid - e.walletUsed))}';
      if (e.paymentMethod == 'Split') {
        for (final m in e.paidBy?.entries ?? const <MapEntry<String, num>>[]) {
          _split[m.key]?.text = '${m.value}';
        }
        _paid.text = '';
      }
      if ((isFinanceMethod(e.paymentMethod) || e.paymentMethod == _finance) &&
          (e.paidBy?.isNotEmpty ?? false)) {
        final ways = e.paidBy!;
        if (ways.length > 1) {
          // Split in cash and UPI: each part back in its box.
          _down.method = kSplitWay;
          _down.cash.text = ways['Cash'] == null ? '' : '${ways['Cash']}';
          _down.upi.text = ways['UPI'] == null ? '' : '${ways['UPI']}';
        } else {
          _down.method = ways.keys.first;
        }
      }
      _wallet.text = e.walletUsed == 0 ? '' : e.walletUsed.toString();
      _method = e.paymentMethod;
      _methodPicked = true;
      if (e.status == SaleStatus.draft &&
          e.paymentMethod == 'Cash' &&
          (counter ?? 0) <= 0) {
        // Kept before anything was paid. Cash is also what a bill holds when
        // no way was tapped, so it is asked as on a new bill: the shop's
        // usual way, else nothing picked.
        _methodPicked = false;
        _startOnUsualWay();
      }
      if (isFinanceMethod(_method)) _company = _method;
      if (kCardKinds.contains(e.cardKind)) _cardKind = e.cardKind;
      if (_changeWays.contains(e.repairChangeMethod)) {
        _changeWay = e.repairChangeMethod;
      }
      _interState = e.interState;
      _exchange = e.exchange;
      final extraWay = e.exchange?.extraWay ?? '';
      if (extraWay.isNotEmpty) _extraWay = extraWay;
      _items.addAll(e.items);
      if (e.status == SaleStatus.draft) _refreshRepairLines();
      // What was typed by hand on each line, kept on the line since 23
      // December (R-41). Older drafts: a line holding just the group's
      // percent was not typed by hand: taken for that, it stayed on when the
      // group came off.
      final pct = _settings?.discountTypes[_discountType];
      _ownDiscount.addAll(
        e.items.map(
          (i) =>
              i.ownDiscount ??
              (pct != null && i.discount == roundMoney(i.gross * pct / 100)
                  ? 0
                  : i.discount),
        ),
      );
      // A group the shop has since taken out of Settings comes off cleanly,
      // with its money, rather than staying on as a bare name.
      final groups = _knownGroups;
      final group = _discountType;
      if (group != null && groups != null && !groups.containsKey(group)) {
        _discountType = null;
        for (var i = 0; i < _items.length; i++) {
          _items[i] = _items[i].copyWith(discount: _ownAt(i));
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            SnackBar(content: Text(context.l10n.saleGroupGone(group))),
          );
        });
      }
      // The phone as it is now: an IMEI corrected since the draft was kept
      // is the one the bill prints (B-11).
      if (e.status == SaleStatus.draft) {
        _refreshHandsets();
        _refreshExchange();
      }
    } else {
      _items.addAll(widget.initialItems);
      _ownDiscount.addAll(widget.initialItems.map((i) => i.discount));
      _phone.text = widget.initialPhone;
      _name.text = widget.initialName;
      // Nothing picked (owner, 2026-12-24): it used to start on where the
      // last bill on this phone was paid (2026-12-14). Since 29 December it
      // starts on the shop's usual way to pay when the owner set one (never
      // Split or Finance); the amount box still starts empty.
      _startOnUsualWay();
    }
    // The visit's other phones picked on the hand-over page, once the bill
    // is on screen (flow review 15): a bill kept earlier too (R-147).
    if (widget.visitRepairs.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _addVisitRepairs();
      });
    }
    // A customer the book already has (opened from their page or an
    // enquiry): their address, when the bill has none (S3).
    if (_address.text.trim().isEmpty) {
      final known = _bookMatch;
      if (known != null && known.address.trim().isNotEmpty) {
        _address.text = known.address;
      }
    }
    if (e == null || e.status == SaleStatus.draft) _fitPaidBox();
    _recompute();
    _loadShopGst();
    // A new bill is kept on the phone as it is filled (flow review 37).
    _drafts = _readOr<DraftStore, DraftStore?>((r) => r, null);
    if (e == null) {
      _fresh = _draftValues();
      if (_openedPlain) {
        _readKeptBill();
      } else {
        _draftLoaded = true;
      }
    }
  }

  /// Each repair line with its job's advance and price as they stand now:
  /// an advance taken since the bill was kept was paid before too, and a
  /// price changed on the repair page since wins (flow review #14).
  void _refreshRepairLines() {
    final jobs = _repairsOrNull();
    if (jobs == null) return;
    for (var i = 0; i < _items.length; i++) {
      final line = _items[i];
      if (!line.isRepair) continue;
      final job = jobs.byId(line.recordId ?? '');
      final now = (job?.advancePaid ?? 0) > 0 ? job!.advancePaid : 0;
      if (job != null && now != line.paidBefore) {
        _items[i] = line.withPaidBefore(now);
      }
      if (job != null) {
        final fresh = repairSaleLine(job);
        if (fresh.unitPrice != _items[i].unitPrice) {
          _items[i] = _items[i].withUnitPrice(fresh.unitPrice);
        }
      }
    }
  }

  // ── A new bill kept on the phone (flow review 37) ─────────────────────
  //
  // As the repair and Buy phone forms do: what is typed on a new bill is
  // written to the phone as it changes, so a call, the camera or the phone
  // closing the app loses nothing. The next plain New sale carries on with
  // it, said on top with Start fresh. It is cleared once the bill is made,
  // kept as a draft bill, or Start fresh is pressed.

  /// Where the drafts live; null when the form is pumped bare.
  DraftStore? _drafts;

  /// The kept bill has been read (or there was none to read): nothing is
  /// written before, or the first change would write over it.
  bool _draftLoaded = false;

  /// The bill was made, kept as a draft bill, or thrown away: nothing more
  /// is written.
  bool _draftDone = false;

  /// This sitting has written a kept bill.
  bool _wroteDraft = false;

  /// Opened carrying on from a kept bill: said on top, with Start fresh.
  bool _resumed = false;

  /// The form as a plain new bill starts: what Start fresh goes back to.
  Map<String, Object?> _fresh = const {};

  /// The last kept bill written, so the same is not written again.
  String _lastKept = '';

  /// Opened plain (New sale), not from a phone, an enquiry or a customer:
  /// only then is a kept bill carried on with, so yesterday's half bill
  /// never lands on the phone just opened to sell.
  bool get _openedPlain =>
      widget.existing == null &&
      widget.initialItems.isEmpty &&
      widget.initialPhone.trim().isEmpty &&
      widget.initialName.trim().isEmpty;

  /// Something was put on the bill: worth keeping.
  bool get _hasBillWork =>
      _items.isNotEmpty ||
      _exchange != null ||
      _phone.text.trim().isNotEmpty ||
      _name.text.trim().isNotEmpty ||
      _customerQuery.text.trim().isNotEmpty;

  Map<String, Object?> _draftValues() => {
    'phone': _phone.text,
    'name': _name.text,
    'address': _address.text,
    'notes': _notes.text,
    'payNote': _payNote.text,
    'customerQuery': _customerQuery.text,
    'customerId': _customer?.id ?? '',
    'paid': _paid.plain,
    'filled': _filled ?? '',
    'wallet': _wallet.plain,
    'financeRef': _financeRef.text,
    'noFinanceRef': _noFinanceRef,
    'split': {for (final e in _split.entries) e.key: e.value.plain},
    'downMethod': _down.method ?? '',
    'cardKind': _cardKind ?? '',
    'method': _method,
    'methodPicked': _methodPicked,
    'company': _company,
    'billDiscount': _billDiscount,
    'billDiscountReason': _billDiscountReason,
    'billDiscountBy': _billDiscountBy,
    'billDiscountKind': _billDiscountKind.name,
    'billDiscountTyped': _billDiscountTyped,
    'discountType': _discountType ?? '',
    'soldBy': _soldBy,
    'soldByUid': _soldByUid,
    'interState': _interState,
    'exchange': _exchange?.toMap(),
    'extraWay': _extraWay ?? '',
    'items': [for (final i in _items) i.toMap()],
    'ownDiscount': [for (var i = 0; i < _items.length; i++) _ownAt(i)],
    'step': _step,
  };

  /// Fills the form from [v] (a kept bill, or [_fresh]). Inside setState.
  void _applyDraftValues(Map<String, Object?> v) {
    String text(String key) => (v[key] ?? '').toString();
    num amount(String key) => asAmount(v[key]);
    _phone.text = text('phone');
    _name.text = text('name');
    _address.text = text('address');
    _notes.text = text('notes');
    _payNote.text = text('payNote');
    _customerQuery.text = text('customerQuery');
    final id = text('customerId');
    _customer = id.isEmpty
        ? null
        : _readOr<CustomerRepository, Customer?>((r) => r.byId(id), null);
    _paid.text = text('paid');
    final filled = text('filled');
    _filled = filled.isEmpty ? null : filled;
    _wallet.text = text('wallet');
    _financeRef.text = text('financeRef');
    _noFinanceRef = v['noFinanceRef'] == true;
    final split = v['split'];
    for (final e in _split.entries) {
      e.value.text = split is Map ? (split[e.key] ?? '').toString() : '';
    }
    final down = text('downMethod');
    _down.method = down.isEmpty ? null : down;
    final card = text('cardKind');
    _cardKind = kCardKinds.contains(card) ? card : null;
    final method = text('method');
    if (method.isNotEmpty) _method = method;
    _methodPicked = v['methodPicked'] == true;
    final company = text('company');
    if (company.isNotEmpty) _company = company;
    _billDiscount = amount('billDiscount');
    _billDiscountReason = text('billDiscountReason');
    _billDiscountBy = text('billDiscountBy');
    _billDiscountKind =
        DiscountTyped.values.asNameMap()[text('billDiscountKind')] ??
        DiscountTyped.rupees;
    _billDiscountTyped = amount('billDiscountTyped');
    final group = text('discountType');
    _discountType = group.isEmpty ? null : group;
    final soldBy = text('soldBy');
    if (soldBy.isNotEmpty) {
      _soldBy = soldBy;
      _soldByUid = text('soldByUid');
    }
    _interState = v['interState'] == true;
    _items
      ..clear()
      ..addAll([
        if (v['items'] case final Iterable<Object?> lines)
          for (final line in lines)
            if (line is Map)
              SaleItem.fromMap({
                for (final e in line.entries) '${e.key}': e.value,
              }),
      ]);
    final own = v['ownDiscount'];
    _ownDiscount
      ..clear()
      ..addAll([
        for (var i = 0; i < _items.length; i++)
          own is List && i < own.length ? asAmount(own[i]) : _items[i].discount,
      ]);
    final step = v['step'];
    _step = step is num ? step.toInt().clamp(0, 1) : 0;
    _exchange = ExchangePhone.from(v['exchange']);
    final extraWay = text('extraWay');
    _extraWay = kExchangeExtraWays.contains(extraWay) ? extraWay : null;
    // The phones and repairs as they are now, as a kept draft bill does.
    _refreshHandsets();
    _refreshExchange();
    _refreshRepairLines();
  }

  /// Reads the bill kept on this phone and carries on with it.
  Future<void> _readKeptBill() async {
    final store = _drafts;
    try {
      if (store == null || !_openedPlain) return;
      final kept = await store.read(_draftKey);
      if (kept == null || kept.isEmpty || !mounted) return;
      setState(() {
        _applyDraftValues(kept.values);
        _resumed = true;
      });
      _lastKept = jsonEncode(kept.values);
    } finally {
      _draftLoaded = true;
    }
    if (!mounted) return;
    _recompute();
    // What came back is where this sitting starts.
    rememberStart();
  }

  /// Writes the new bill to the phone as it is now (or clears it when
  /// nothing is on it any more).
  void _keepOnPhone() {
    final store = _drafts;
    if (store == null ||
        widget.existing != null ||
        !_draftLoaded ||
        _draftDone ||
        !mounted) {
      return;
    }
    if (_hasBillWork && (changedSinceOpen || _resumed)) {
      final values = _draftValues();
      final text = jsonEncode(values);
      if (text == _lastKept) return;
      _lastKept = text;
      _wroteDraft = true;
      store.write(_draftKey, values);
    } else if (!_hasBillWork && (_wroteDraft || _resumed)) {
      _lastKept = '';
      store.clear(_draftKey);
    }
  }

  /// "Start fresh": the kept bill goes, and the form is a new bill again.
  Future<void> _startFresh() async {
    await _drafts?.clear(_draftKey);
    if (!mounted) return;
    _lastKept = '';
    _wroteDraft = false;
    _startedOver++;
    setState(() {
      _applyDraftValues(_fresh);
      _resumed = false;
      _submitted = false;
      _triedBill = false;
    });
    _recompute();
    rememberStart();
  }

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _keepOnPhone();
  }

  @override
  bool get keepsDraftOnClose => widget.existing == null;

  /// Whether this shop prints GST: a GSTIN and a rate. Read once; without a
  /// shop record (offline, tests) the IGST question is simply not asked.
  Future<void> _loadShopGst() async {
    try {
      final shops = context.read<ShopRepository?>();
      final id = context.read<AuthState>().shopId;
      if (shops == null || id == null || id.isEmpty) return;
      final shop = await shops.load(id);
      if (!mounted || shop == null) return;
      setState(
        () =>
            _shopChargesGst = shop.gstin.trim().isNotEmpty && shop.gstRate > 0,
      );
    } catch (_) {
      // No shop record to read: no GST question.
    }
  }

  @override
  void dispose() {
    _customerQuery.dispose();
    _phone.dispose();
    _name.dispose();
    _address.dispose();
    _notes.dispose();
    _payNote.dispose();
    _paid.dispose();
    _wallet.dispose();
    _financeRef.dispose();
    for (final c in _split.values) {
      c.dispose();
    }
    _down.dispose();
    super.dispose();
  }

  /// Somebody chosen from the book, by number or by name.
  void _pickCustomer(Customer c) {
    setState(() {
      _customer = c;
      _name.text = c.name;
      _phone.text = c.phone;
      // Theirs, kept on them: edit it here and it is updated.
      _address.text = c.address;
    });
    _recompute();
  }

  /// The customer for the number typed: the one picked, or the one the book
  /// already has on that number (FM #18).
  Customer? get _bookMatch {
    if (_customer != null) return _customer;
    try {
      return findByPhone(
        context.read<CustomerRepository>().customers,
        _phone.text,
      );
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// The customer box was left empty: a walk-in, the bill carries nobody
  /// (owner, 2026-12-23: no button for it). Allowed only on a bill paid in
  /// full with no phone, IMEI, wallet or finance; see `walkInRefusal`. A
  /// name typed and never picked is not a walk-in: the bill asks for it.
  bool get _isWalkIn =>
      _customer == null &&
      _phone.text.trim().isEmpty &&
      _name.text.trim().isEmpty &&
      _customerQuery.text.trim().isEmpty;

  /// A phone or an IMEI is on the bill, so somebody must be named.
  bool get _needsCustomer =>
      _exchange != null ||
      _items.any(
        (i) =>
            i.source == LineSource.secondHand ||
            i.isRepair ||
            (i.imei ?? '').trim().isNotEmpty,
      );

  /// Still the number the draft was saved with: a changed one is another
  /// person, who does not get the old customer's link (B-8).
  bool get _sameNumber =>
      keepsCustomerLink(widget.existing?.customerPhone, _phone.text);

  Sale _asSale() => Sale(
    id: widget.existing?.id ?? 'new',
    invoiceNumber: widget.existing?.invoiceNumber ?? '',
    customerId: _isWalkIn
        ? null
        : _bookMatch?.id ?? (_sameNumber ? widget.existing?.customerId : null),
    customerName: _isWalkIn
        ? ''
        : _customer?.name ??
              (_name.text.trim().isNotEmpty
                  ? _name.text.trim()
                  : _bookMatch?.name ??
                        (_sameNumber ? widget.existing?.customerName : null) ??
                        ''),
    customerPhone: _phone.text.trim(),
    customerAddress: _isWalkIn ? '' : _address.text.trim(),
    walkIn: _isWalkIn,
    // With a group on, what was typed by hand on each line goes with it, so
    // the group can come off again exactly (R-41).
    items: [
      for (var i = 0; i < _items.length; i++)
        _items[i].withOwnDiscount(_discountType == null ? null : _ownAt(i)),
    ],
    paymentMethod: _method,
    amountPaid: _payment.amountPaid,
    paidBy: _payment.paidBy,
    walletUsed: asAmount(_wallet.text),
    interState: _interState,
    // Kept as they are: the form does not edit them, and a bill re-saved
    // without them wrote them away (S4).
    refund: widget.existing?.refund,
    collections: widget.existing?.collections ?? const [],
    notes: _notes.text.trim(),
    paymentNote: _payNote.text.trim(),
    discountGroup: _discountType ?? '',
    status: widget.existing?.status ?? SaleStatus.draft,
    completedAt: widget.existing?.completedAt,
    createdAt: widget.existing?.createdAt,
    soldBy: _soldBy,
    soldByUid: _soldByUid,
    financeRef: _onFinance ? _financeRef.text.trim() : '',
    billDiscount: _billDiscount,
    billDiscountReason: _billDiscountReason,
    billDiscountBy: _billDiscountBy,
    billDiscountMode: _keepsHowTyped ? _billDiscountKind.name : '',
    billDiscountValue: _keepsHowTyped ? _billDiscountTyped : 0,
    // Still waiting for the internet: kept so (B-3). Kept as a draft, it
    // dropped out of the queue and never completed.
    pendingCompletion: widget.existing?.pendingCompletion ?? false,
    // The day it was made, while it still waits (flow review 21). A bill
    // that is no longer waiting completes on the day it is completed.
    pendingSince: widget.existing?.pendingCompletion == true
        ? widget.existing?.pendingSince
        : null,
    cardCharge: _cardCharge,
    // The card picked is kept while its question is asked, a draft with
    // nothing paid yet too: it reopened as Debit.
    cardKind: _cardCharge > 0 || _asksCard ? _cardKind ?? '' : '',
    cardChargePct: _cardCharge > 0 ? _cardPct : 0,
    // A repair's advance pays the whole bill first; only what is left over
    // goes back, the way tapped (flow review 38).
    advancePaysBill: true,
    repairChangeMethod: _repairChange > 0 ? _changeWay ?? '' : '',
    exchange: _exchange?.copyWith(
      extraWay: _exchangeExtra > 0 ? _extraWay ?? '' : '',
    ),
  );

  /// The whole-bill discount was given as a percent or a price agreed, which
  /// the bill keeps.
  bool get _keepsHowTyped =>
      _billDiscount > 0 && _billDiscountKind != DiscountTyped.rupees;

  /// Card money is taken at the counter: paid by card, or a split with a
  /// card part, or a financed bill's down payment by card.
  bool get _byCard =>
      _method == 'Card' ||
      _method == 'Split' ||
      (_onFinance && _down.method == 'Card' && asAmount(_paid.text) > 0);

  /// The rate for the card picked: the one this bill was saved at when it
  /// is the same card, else the shop's rate today.
  num get _cardPct {
    final e = widget.existing;
    if (e != null && e.cardKind == _cardKind && e.cardChargePct > 0) {
      return e.cardChargePct;
    }
    final kind = _cardKind;
    if (kind == null) return 0;
    return _settings?.cardPct(kind) ?? 0;
  }

  /// "Which card?" is asked: money by card and a rate set (or this bill
  /// already has a charge).
  bool get _asksCard =>
      _byCard &&
      ((_settings?.chargesForCards ?? false) ||
          (widget.existing?.cardChargePct ?? 0) > 0);

  /// The rate that applies to what is typed now: only when card money is
  /// asked about.
  num get _activePct => _asksCard ? _cardPct : 0;

  /// The part of the bill paid by card, from what was typed (owner,
  /// 2026-12-22: the bill amount is typed, the app adds the charge). Typed
  /// as the card machine shows it, with the charge in, it is the same
  /// payment: the charge is never read as change to give back.
  /// [others] is what cash and UPI pay on a split bill.
  String _cardGoods(String typed, {num others = 0}) {
    final pct = _activePct;
    if (pct <= 0 || typed.trim().isEmpty) return typed;
    final owed = roundMoney(_owedAtCounter - others);
    final amount = asAmount(typed);
    return owed > 0 &&
            amount > owed &&
            amount <= roundMoney(owed + cardChargeFor(owed, pct))
        ? '$owed'
        : typed;
  }

  /// Card charge (owner, 2026-12-22, look A): which card, each with the
  /// shop's rate; the charge is a line in the summary below.
  List<Widget> _whichCard() => [
    if (_asksCard) ...[
      Text(
        context.l10n.whichCard,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 6),
      ChoiceRow<String>(
        key: const Key('sale-card-kind'),
        values: kCardKinds,
        selected: _cardKind,
        labelOf: (k) => context.l10n.cardChip(
          cardKindName(context.l10n, k),
          pctText(
            widget.existing?.cardKind == k &&
                    (widget.existing?.cardChargePct ?? 0) > 0
                ? widget.existing!.cardChargePct
                : _settings?.cardPct(k) ?? 0,
          ),
        ),
        keyOf: (k) => Key('sale-card-$k'),
        onPicked: (k) {
          setState(() => _cardKind = k);
          _recompute();
        },
      ),
      if (_submitted && _asksCard && _cardKind == null)
        KeyedSubtree(
          key: const Key('sale-cardKind'),
          child: _ErrorText(context.l10n.pickWhichCard),
        ),
      const SizedBox(height: 10),
    ],
  ];

  /// The card charge on this bill: on the card money kept, after any change.
  num get _cardCharge =>
      _byCard ? cardChargeFor(_payment.paidBy['Card'] ?? 0, _cardPct) : 0;

  /// More typed than the bill, and not in cash.
  bool get _overByCardOrUpi =>
      _methodPicked &&
      (_method == 'UPI' || _method == 'Card') &&
      _payment.change > 0;

  /// What the typed boxes come to: paid, by method, and any change.
  BillPayment get _payment => settleBill(
    total: billTotals(_items, billDiscount: _billDiscount).total,
    // The advance on a repair on this bill was paid before: like the
    // wallet, it is paid but not counter money (repair_line.dart).
    // Finance with no company yet is worked out as a financed bill; the
    // company is still asked before Complete (flow review 24).
    method: _method == _finance ? kFinanceProviders.first : _method,
    // A box wiped clean reads as the 0 it started with, never as paid in full.
    typed: _paid.text.trim().isEmpty
        ? '0'
        : _method == 'Card'
        ? _cardGoods(_paid.text)
        : _paid.text,
    wallet: asAmount(_wallet.text) + _repairAdvance + _exchangePays,
    splitTyped: {
      for (final e in _split.entries)
        e.key: e.key == 'Card'
            ? _cardGoods(
                e.value.text,
                others:
                    asAmount(_split['Cash']?.text) +
                    asAmount(_split['UPI']?.text),
              )
            : e.value.text,
    },
    downPaymentMethod: _downMethod,
    downSplit: _down.isSplit
        ? {'Cash': _down.cash.text, 'UPI': _down.upi.text}
        : const {},
  );

  /// What is owed at the counter: the bill less what the wallet covers.
  num get _owedAtCounter {
    final owed =
        billTotals(_items, billDiscount: _billDiscount).total -
        asAmount(_wallet.text) -
        _repairAdvance -
        _exchangePays;
    return owed < 0 ? 0 : owed;
  }

  /// Only what the old phone's sums need of the bill.
  Sale get _exchangeSums => Sale(
    id: 'x',
    items: _items,
    billDiscount: _billDiscount,
    advancePaysBill: true,
    exchange: _exchange,
  );

  /// What the old phone pays of this bill, and what is left of its price.
  num get _exchangePays => _exchange == null ? 0 : _exchangeSums.exchangePays;
  num get _exchangeExtra => _exchange == null ? 0 : _exchangeSums.exchangeExtra;

  /// The advance already paid on the repairs on this bill: it pays the
  /// whole bill, not only its own repair (flow review 38).
  num get _repairAdvance =>
      repairAdvanceOf(_items, billDiscount: _billDiscount, wholeBill: true);

  /// What goes back from the repairs' advances once the bill is paid.
  num get _repairChange =>
      repairChangeOf(_items, billDiscount: _billDiscount, wholeBill: true);

  /// The repairs, or null where there are none (some tests).
  ServiceRepository? _repairsOrNull() {
    try {
      return context.read<ServiceRepository>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// The enquiries, or null where there are none (some tests).
  EnquiryRepository? _enquiriesOrNull() {
    try {
      return context.read<EnquiryRepository>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// The row's word for every finance company.
  static const _finance = 'Finance';

  /// A new bill: Paid by, the down payment and the change given back start
  /// on the shop's usual way to pay ([usualPayAt]), by card with its kind
  /// where the shop has a card charge. Nothing set: nothing picked.
  void _startOnUsualWay() {
    final settings = _settings;
    final usual = usualPayAt(settings);
    if (usual != null) {
      _method = usual.method;
      _methodPicked = true;
      if (settings?.chargesForCards ?? false) _cardKind = usual.cardKind;
    }
    _down.method = usual?.method;
    _changeWay = usualPayAt(settings, ways: _changeWays)?.method;
    _extraWay = usualPayAt(settings, ways: kExchangeExtraWays)?.method;
  }

  void _pickMethod(String method) {
    setState(() {
      _method = method;
      _methodPicked = true;
    });
    _fitPaidBox();
    _recompute();
  }

  /// A name over a box or a row on the payment step: all start at the same
  /// place on the left.
  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );

  /// Finance is picked: a company ([isFinanceMethod]), or [_finance] while
  /// no company is picked yet.
  bool get _onFinance => isFinanceMethod(_method) || _method == _finance;

  /// One box, one amount: neither a split nor a financed bill.
  bool get _paidInOneBox => _method != 'Split' && !_onFinance;

  /// A down payment box starts empty ("empty means none"), and so does the
  /// counter's box. An amount typed stays when the method changes.
  void _fitPaidBox() {
    if (_onFinance) {
      if (_filled != null || asAmount(_paid.text) == 0) {
        // The whole bill is not a down payment.
        _filled = null;
        _paid.clear();
      }
    }
  }

  /// What can be missing or wrong in the Finance small form.
  static const _financeRules = [
    'paymentMethod',
    'amountPaid',
    'downMethod',
    'financeRef',
  ];

  /// The down payment, how it was paid and the loan number, on the line.
  String get _financeWords {
    final l10n = context.l10n;
    final down = asAmount(_paid.text);
    return [
      if (down > 0)
        [
          '${l10n.downPaymentAtCounter} ${rupees(down)}',
          if (_down.isSplit)
            for (final (way, box) in [('Cash', _down.cash), ('UPI', _down.upi)])
              if (asAmount(box.text) > 0)
                '${shopValue(context, way)} ${rupees(asAmount(box.text))}',
          if (!_down.isSplit && _down.method != null)
            shopValue(context, _down.method!),
        ].join(' · '),
      if (_financeRef.text.trim().isNotEmpty)
        '${l10n.financeRefLabel} ${_financeRef.text.trim()}'
      else if (_noFinanceRef)
        l10n.financeNoRefYet,
    ].join('\n');
  }

  /// Cash, UPI and Card on one bill, in a small form over this one (owner,
  /// 2026-12-29). Split is picked with it, so Cancel leaves the old way.
  Future<void> _editSplit() async {
    final owed = _owedAtCounter;
    final typed = await showInputSheet<SplitTyped>(
      context: context,
      askBeforeClose: true,
      builder: (sheet) => SplitForm(
        keyPrefix: 'sale',
        cash: _split['Cash']!.text,
        upi: _split['UPI']!.text,
        card: _split['Card']!.text,
        subtitle: '${context.l10n.total}: ${rupees(owed)}',
        // More than the bill is not stopped: change is given back, and the
        // card part may have its charge in it.
        summary: (total) => total < owed
            ? (
                words: sheet.l10n.staysOwed(rupees(roundMoney(owed - total))),
                waiting: true,
              )
            : (words: '${sheet.l10n.paid}: ${rupees(total)}', waiting: false),
      ),
    );
    if (typed == null || !mounted) return;
    _split['Cash']!.text = typed.cash;
    _split['UPI']!.text = typed.upi;
    _split['Card']!.text = typed.card;
    _pickMethod(kSplitWay);
  }

  /// The company, the down payment and the loan number (finance_form.dart).
  /// Finance is picked with it, so Cancel leaves the old way.
  Future<void> _editFinance() async {
    final typed = await showInputSheet<FinanceTyped>(
      context: context,
      askBeforeClose: true,
      builder: (_) => FinanceForm(
        start: (
          company: _company ?? '',
          // The whole bill filled in with "All" is not a down payment.
          down: _filled != null || asAmount(_paid.text) == 0
              ? ''
              : _paid.text.trim(),
          downWay: _down.method,
          downCash: _down.cash.text.trim(),
          downUpi: _down.upi.text.trim(),
          ref: _financeRef.text.trim(),
          noRef: _noFinanceRef,
        ),
        total: billTotals(_items, billDiscount: _billDiscount).total,
        owed: _owedAtCounter,
        tried: _submitted && _onFinance,
      ),
    );
    if (typed == null || !mounted) return;
    _company = typed.company.isEmpty ? null : typed.company;
    _down.method = typed.downWay;
    _down.cash.text = typed.downCash;
    _down.upi.text = typed.downUpi;
    _financeRef.text = typed.ref;
    _noFinanceRef = typed.noRef;
    // The way first: the amount is a down payment only on finance.
    _filled = null;
    _method = _company ?? _finance;
    _methodPicked = true;
    _paid.text = typed.down;
    _pickMethod(_method);
  }

  void _fillExact() {
    _filled = _paid.plain;
    _recompute();
  }

  void _recompute() {
    if (_filled != null && _paid.plain != _filled) _filled = null;
    if (_filled != null && _paidInOneBox) {
      final owed = _owedAtCounter;
      final exact = owed == owed.truncate() ? '${owed.truncate()}' : '$owed';
      if (_paid.plain != exact) {
        // Set first: changing the box runs this again.
        _filled = exact;
        _paid.text = exact;
      }
    }
    // A different number typed: the picked customer no longer applies, or
    // the bill would be saved under them.
    final picked = _customer;
    if (picked != null &&
        normalizePhone(_phone.text) != normalizePhone(picked.phone)) {
      _customer = null;
    }
    // The wallet box was for somebody else (or nobody now): emptied, as its
    // box is hidden and Complete could not be fixed (B-9).
    final owner = _bookMatch?.id;
    if (_walletFor != null &&
        owner != _walletFor &&
        _wallet.text.trim().isNotEmpty) {
      _walletFor = owner;
      // Runs this again.
      _wallet.clear();
      return;
    }
    _walletFor = owner;
    final checked = validateSale(_asSale());
    final errors = {...checked.errors};
    // How they pay is tapped, never assumed (owner, 2026-12-24); by card,
    // which card too.
    // Nothing to ask when the old phone pays it all.
    final coveredByPhone = _exchangePays > 0 && _owedAtCounter <= 0;
    if (!_methodPicked && !coveredByPhone) {
      errors['paymentMethod'] = '#pickMethod';
    }
    // Finance with no company tapped yet (flow review 24).
    if (_methodPicked && _method == _finance) {
      errors['paymentMethod'] = '#pickCompany';
    }
    if (_methodPicked && _asksCard && _cardKind == null) {
      errors['cardKind'] = '#pickCard';
    }
    // A down payment's way is tapped too (flow review 40).
    if (_methodPicked &&
        isFinanceMethod(_method) &&
        asAmount(_paid.text) > 0 &&
        _down.method == null) {
      errors['downMethod'] = '#pickMethod';
    }
    if (_methodPicked &&
        _onFinance &&
        _financeRef.text.trim().isEmpty &&
        !_noFinanceRef) {
      errors['financeRef'] = '#financeRef';
    }
    // The wallet box against what this customer's wallet holds.
    final holds = _bookMatch?.walletBalance ?? 0;
    if (asAmount(_wallet.text) > holds) {
      // Worded in build: this also runs from initState.
      errors['walletUsed'] = '#walletHolds:$holds';
    }
    // Split says how much by each way, or it is not a payment at all.
    if (_method == 'Split' &&
        _split.values.every((c) => asAmount(c.text) == 0)) {
      errors['amountPaid'] = '#split';
    }
    // Change from a repair's advance: how it goes back is tapped, as for
    // the other refunds (flow review 38).
    if (_repairChange > 0 && _changeWay == null) {
      errors['repairChange'] = '#changeWay';
    }
    // The old phone is worth more than the bill: how the rest is given.
    if (_exchangeExtra > 0 && _extraWay == null) {
      errors['exchangeExtra'] = '#changeWay';
    }
    // A down payment bigger than the bill leaves nothing to finance (#34).
    if (_onFinance &&
        asAmount(_paid.text) > _asSale().total &&
        _paid.text.trim().isNotEmpty) {
      errors['amountPaid'] = 'The down payment cannot be more than the bill';
    }
    setState(() => _result = SaleValidation(errors, checked.warnings));
  }

  /// The form's own messages, worded in the phone's language.
  String _worded(String code) {
    final l10n = context.l10n;
    if (code == '#split') return l10n.splitSayHowMuch;
    if (code == '#pickMethod') return l10n.pickHowPaid;
    if (code == '#changeWay') return l10n.changeBackPickWay;
    if (code == '#pickCompany') return l10n.pickFinanceCompany;
    if (code == '#pickCard') return l10n.pickWhichCard;
    if (code == '#financeRef') return l10n.financeRefNeeded;
    if (code.startsWith(kWalkInCode)) {
      return switch (code.substring(kWalkInCode.length)) {
        'owed' => l10n.billsWalkInOwed,
        'wallet' => l10n.billsWalkInWallet,
        'financed' => l10n.billsWalkInFinanced,
        _ => l10n.billsWalkInPhone,
      };
    }
    if (!code.startsWith('#')) return ruleText(context, code);
    if (code.startsWith('#walletHolds:')) {
      return l10n.walletHoldsOnly(
        formatIndianNumber(asAmount(code.split(':').last)),
      );
    }
    return code;
  }

  /// A draft with nothing in the paid box: nothing paid yet, and 0 again
  /// when it is reopened.
  Sale _draftSale() {
    final sale = _asSale();
    if (_method != 'Split' && asAmount(_paid.text) == 0) {
      // Written as empty, not left out: left out, a split saved earlier
      // stayed on the stored bill (S1).
      final map = sale.toMap()..['paidBy'] = <String, num>{};
      // A bill waiting for the internet completes from what is stored: what
      // the wallet, an advance or an old phone paid stays on it, or the
      // customer would owe it again (R-101).
      if (!sale.pendingCompletion) map['amountPaid'] = 0;
      return Sale.fromMap(sale.id, map);
    }
    return sale;
  }

  /// How far below its cost [item] is priced, for people allowed to see
  /// cost; null otherwise.
  num? _belowCost(SaleItem item) {
    final cost = _costOf(item);
    if (cost == null) return null;
    final short = cost - item.total;
    return short > 0 ? roundMoney(short) : null;
  }

  /// Priced under what it cost the shop, for people who may NOT see cost
  /// (flow review 23, owner 29 Dec): a yes or no only. They are told "This
  /// price is too low. Ask the owner." with no amount, so no cost is ever
  /// handed to a widget they see. A warning, as [_belowCost] is: the sale
  /// still goes through.
  bool _tooLow(SaleItem item) {
    if (canSeeMargins(context)) return false;
    final cost = _shopCostOf(item);
    return cost != null && cost > item.total;
  }

  /// What the whole bill cost the shop: null when any line's cost is not
  /// known (a typed item), as the profit would be wrong, and for a shop that
  /// charges GST, where part of the price is tax.
  num? get _billCost => canSeeMargins(context) ? _billShopCost : null;

  /// [_billCost] whoever asks. For people who may not see cost it only
  /// becomes the yes or no of [_billTooLow].
  num? get _billShopCost {
    if (_shopChargesGst) return null;
    num sum = 0;
    for (final item in _items) {
      final cost = _shopCostOf(item);
      if (cost == null) return null;
      sum += cost;
    }
    return sum;
  }

  /// For people who may not see cost: whether the bill at a total typed in
  /// the discount box is under what the shop paid (flow review 23). A yes or
  /// no, never the cost itself. Null for people who see the cost (they get
  /// the amount instead) and when the cost is not known.
  bool Function(num after)? get _billTooLow {
    if (canSeeMargins(context)) return null;
    final cost = _billShopCost;
    if (cost == null) return null;
    return (after) => after < cost;
  }

  /// What [item] cost the shop, all its pieces; null when not known or the
  /// person may not see it.
  num? _costOf(SaleItem item) =>
      canSeeMargins(context) ? _shopCostOf(item) : null;

  /// [_costOf] whoever asks: for [_tooLow] and [_billShopCost] only, which
  /// never show it.
  num? _shopCostOf(SaleItem item) {
    final id = item.recordId ?? '';
    if (id.isEmpty) return null;
    num? cost;
    try {
      cost = switch (item.source) {
        LineSource.secondHand =>
          context.read<SecondHandRepository>().byId(id)?.costing.totalCost,
        LineSource.product => () {
          final p = context.read<ProductRepository>().byId(id);
          return p == null ? null : p.costPrice * item.effectiveQuantity;
        }(),
        _ => null,
      };
    } on ProviderNotFoundException {
      return null;
    }
    return cost == null || cost <= 0 ? null : cost;
  }

  Sale _withId(Sale sale) => sale.id != 'new'
      ? sale
      : Sale.fromMap(_newId, {
          ...sale.toMap(),
          'createdAt': _newAt.toIso8601String(),
        });

  /// A new bill's id: one for as long as the form is open, so pressing
  /// Complete again after a failed try is the same bill, not a second one
  /// that takes the stock and the wallet money again (B-5).
  final DateTime _newAt = DateTime.now();
  late final String _newId = 's-${_newAt.millisecondsSinceEpoch}';

  /// Saved as a draft. Deliberately moves nothing: the shelf is left exactly
  /// as it was, so an abandoned bill costs the shop nothing.
  Future<void> _saveDraft() async {
    final repo = context.read<SalesRepository>();
    final drafts = context.read<DraftStore>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final stored = await guardSave(
      context,
      () => repo.saveDraft(_withId(_draftSale())),
    );
    if (stored == null) {
      return;
    }
    _draftDone = true;
    await drafts.clear(_draftKey);
    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        // Still waiting for the internet: it completes by itself (B-3).
        content: Text(
          stored.pendingCompletion
              ? context.l10n.billQueuedOffline
              : _completeTried
              ? context.l10n.saleKeptAfterTry
              : context.l10n.keptAsDraftItems(stored.pieces),
        ),
      ),
    );
  }

  /// The one step that moves stock. One at a time: a second tap while it
  /// goes does nothing (before the busy cover was up, a quick second tap
  /// filed a new customer twice).
  Future<void> _complete() async {
    if (_completing) return;
    _completing = true;
    try {
      await _completeOnce();
    } finally {
      _completing = false;
    }
  }

  Future<void> _completeOnce() async {
    // The phones as their records are now (an IMEI corrected meanwhile).
    setState(() {
      _refreshHandsets();
      _refreshExchange();
    });
    // Not as "waiting for internet": that is said only if it has to wait.
    var sale = _withId(_asSale()).copyWith(pendingCompletion: false);
    _recompute();
    final result = _result;
    setState(() => _submitted = true);
    if (!result.isValid) {
      // To the step, then the thing, that needs something; its error is
      // under it.
      final firstError = _worded(ruleText(context, result.errors.values.first));
      final said = ScaffoldMessenger.of(context);
      final step = _stepOf(result.errors.keys.first);
      if (step != _step) {
        _goTo(step);
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted) return;
      }
      final jumped = await jumpToFirstError(
        context,
        result.errors.keys.map(
          (rule) => Key(switch (rule) {
            'customer' => 'sale-customerSearch',
            // In the small forms: their lines on the bill.
            _ when _onFinance && _financeRules.contains(rule) => 'sale-finance',
            'amountPaid' when _method == 'Split' => 'sale-split',
            'amountPaid' => 'sale-paid',
            'walletUsed' => 'sale-wallet',
            _ => 'sale-$rule',
          }),
        ),
      );
      if (mounted) setState(() => _refused++);
      if (!jumped) said.showSnackBar(SnackBar(content: Text(firstError)));
      return;
    }

    // The box starts at 0. A bill completed with it untouched would put the
    // whole amount in Due Payments, so that is asked, not assumed.
    if (_paidInOneBox && asAmount(_paid.text) == 0 && sale.balanceDue > 0) {
      final owed = rupees(sale.balanceDue);
      final yes = await confirmSheet(
        context,
        title: context.l10n.nothingPaidTitle,
        body: context.l10n.nothingPaidBody(owed),
        yes: context.l10n.nothingPaidYes,
        no: context.l10n.nothingPaidNo,
        yesKey: const Key('sale-owed-yes'),
        destructive: false,
      );
      if (!yes || !mounted) return;
    } else if (sale.balanceDue > 0) {
      // Part paid, by any way, a split too (owner, 2026-12-24): what stays
      // owed is asked about, not left to a note under the button.
      final owed = rupees(sale.balanceDue);
      final yes = await confirmSheet(
        context,
        title: context.l10n.partOwedTitle(owed),
        body: context.l10n.partOwedBody(owed),
        yes: context.l10n.nothingPaidYes,
        no: context.l10n.nothingPaidNo,
        yesKey: const Key('sale-short-yes'),
        destructive: false,
      );
      if (!yes || !mounted) return;
    }

    // A bill that comes to nothing (a discount as big as the bill, a price
    // of 0) is asked about too, not completed quietly (B-6).
    if (sale.items.isNotEmpty && sale.total <= 0) {
      final yes = await confirmSheet(
        context,
        title: context.l10n.zeroBillTitle,
        body: context.l10n.zeroBillBody,
        yes: context.l10n.zeroBillYes,
        no: context.l10n.nothingPaidNo,
        yesKey: const Key('sale-zero-yes'),
        destructive: false,
      );
      if (!yes || !mounted) return;
    }

    final repo = context.read<SalesRepository>();
    final drafts = context.read<DraftStore>();
    final customers = context.read<CustomerRepository>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repairs = _repairsOrNull();
    final asked = _enquiriesOrNull();
    final stockPhones = context.read<SecondHandRepository>();

    // A repair on the bill that went out another way meanwhile (on another
    // phone, on another bill) is said, and nothing is written.
    if (repairs != null) {
      for (final line in sale.repairLines) {
        final problem = repairLineProblem(
          repairs.byId(line.recordId ?? ''),
          sale.id,
        );
        if (problem != null) {
          messenger.showSnackBar(
            SnackBar(content: Text(ruleText(context, problem))),
          );
          return;
        }
      }
    }

    // A walk-in who is not in the book joins it now, so the bill carries
    // their record and shows on their page (S5). Someone already in the book
    // is filed after the bill, as before (their address kept on them).
    var filedFirst = false;
    if (sale.customerId == null && sale.customerPhone.trim().isNotEmpty) {
      final filed = await fileCustomer(
        customers,
        name: sale.customerName,
        phone: sale.customerPhone,
        address: _address.text,
      );
      if (filed != null) {
        sale = sale.copyWith(customerId: filed.id);
        filedFirst = true;
      }
      if (!mounted) return;
    }

    // No internet: the invoice number and the stock move need the server.
    // Keep the bill on the phone and let it complete itself when the
    // connection is back (pending_bills.dart), instead of turning the
    // customer away.
    var queued = false;
    final outcome = await guardSave<SaleCompletion?>(
      context,
      () async {
        try {
          // Waited for to its end (it gives up by itself when the server
          // cannot be reached). Cut off after 15 seconds it went on behind
          // the draft saved here, and one bill could be made twice (B-5).
          return await repo.completeSale(sale);
        } on FirebaseException catch (e) {
          if (e.code != 'unavailable' && e.code != 'deadline-exceeded') {
            rethrow;
          }
        } on NeedsInternet {
          // The same, said by a step that waits for internet.
        }
        queued = true;
        return null;
      },
      // Never cut off by the guard's clock either: "Not confirmed" while it
      // went on out of sight let the bill be thrown away or made again,
      // taking the stock twice (B-1 of 23 December).
      timeout: null,
    );
    if (queued) {
      if (!mounted) return;
      final kept = await guardSave(
        context,
        () => repo.saveDraft(
          sale.copyWith(
            pendingCompletion: true,
            // Dated and counted on this day when it completes later; a bill
            // that waited before keeps its first time (flow review 21).
            pendingSince: sale.pendingSince ?? DateTime.now(),
          ),
        ),
      );
      if (kept == null) return;
      _draftDone = true;
      await drafts.clear(_draftKey);
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text(context.l10n.billQueuedOffline),
        ),
      );
      return;
    }
    if (outcome == null) {
      // It stopped with an error, perhaps half way: the same bill (same
      // id) is what is tried again, and closing the form keeps it.
      _completeTried = true;
      return;
    }
    if (!outcome.completed) {
      // Nothing was written. The message names the handset that went out from
      // under the bill, so the counter can take it off and try again.
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(ruleText(context, outcome.message!))),
      );
      return;
    }
    _draftDone = true;
    await drafts.clear(_draftKey);
    // The repairs on it go back to their owner now: each job gets its
    // charge and the bill's number (bill_repairs.dart). One that cannot is
    // finished by the waiting-bills step as soon as it can.
    if (repairs != null && outcome.sale!.repairLines.isNotEmpty) {
      final missed = await handBackRepairsOnBill(repairs, outcome.sale!);
      // A job the hand-back refused is said, not dropped (R-111): the bill
      // is saved, the repair still reads open.
      if (mounted && missed.isNotEmpty) {
        messenger.showSnackBar(
          SnackBar(
            showCloseIcon: true,
            duration: const Duration(seconds: 10),
            content: Text(context.l10n.repairNotHandedBack(missed.join(', '))),
          ),
        );
      }
    }
    // The old phone is paid for by this bill now. One that could not be
    // written is done by the waiting-bills step as soon as it can.
    if (outcome.sale!.exchange != null) {
      try {
        await settleExchange(stockPhones, customers, outcome.sale!);
      } catch (_) {
        // The bill is made either way.
      }
    }
    // A phone they asked for, sold to them: their open enquiry is Won with
    // this bill's number, however the phone got on the bill (flow review
    // #4).
    if (asked != null) {
      unawaited(
        closeEnquiriesOnBill(
          asked,
          stockPhones,
          outcome.sale!,
        ).then((_) {}, onError: (_) {}),
      );
    }
    // Wallet points on what was paid now, for a customer with a record.
    unawaited(
      givePoints(
        customers: customers,
        settings: _settings,
        done: outcome.sale!,
      ).then((_) {}, onError: (_) {}),
    );
    // A buyer already in the book: an address typed here is kept on them,
    // after the bill, unawaited.
    if (!filedFirst && sale.customerPhone.trim().isNotEmpty) {
      unawaited(
        fileCustomer(
          customers,
          name: sale.customerName,
          phone: sale.customerPhone,
          address: _address.text,
        ),
      );
    }
    if (!mounted) return;
    // The "Bill done" sheet follows (openSaleSheet): print, send, thank
    // them, or a new bill.
    navigator.pop(outcome.sale);
  }

  @override
  Widget build(BuildContext context) {
    final sale = _asSale();
    final totals = sale.totals;
    // What the finance company pays: all that is not paid at the counter or
    // from the wallet.
    final financed = roundMoney(
      sale.amountPaid < sale.total ? sale.total - sale.amountPaid : 0,
    );
    final errors = {
      for (final e in ruleTexts(context, _result.errors).entries)
        if (_submitted || _triedBill && _stepOf(e.key) == 0)
          e.key: _worded(e.value),
    };
    // The wallet box is checked as it is typed, not only on Complete.
    final walletProblem = _result.errors['walletUsed'];
    if (walletProblem != null && walletProblem.startsWith('#')) {
      errors['walletUsed'] = _worded(walletProblem);
    }
    final walletBalance = _bookMatch?.walletBalance ?? 0;
    final payment = _payment;

    final labels = [context.l10n.saleStepBill, context.l10n.saleStepPayment];
    final titles = [context.l10n.saleStepBillQ, context.l10n.saleStepPaymentQ];
    final problems = {
      for (final k in _result.errors.keys)
        if (_submitted || _triedBill && _stepOf(k) == 0) _stepOf(k),
    };
    final steps = <List<Widget>>[
      [
        // Carried on from a bill kept on this phone, as Buy phone says it
        // (flow review 37).
        if (_resumed)
          Card(
            key: const Key('sale-resumed'),
            margin: const EdgeInsets.only(bottom: 12),
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: ListTile(
              leading: const Icon(SolarIconsOutline.history),
              title: Text(context.l10n.saleResumed),
              trailing: TextButton(
                key: const Key('sale-start-fresh'),
                onPressed: _startFresh,
                child: Text(context.l10n.startFresh),
              ),
            ),
          ),
        // Scan a phone or product: it goes straight onto the bill (B).
        Container(
          key: const Key('sale-scan-row'),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: BoxDecoration(
            // Grey where the form is calm, as Buy phone's scan card.
            color: context.look.calm ? context.look.track : context.look.brand,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Icon(
                ShopIcons.scan,
                size: 24,
                color: context.look.calm
                    ? context.look.ink
                    : context.look.brandMark,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.saleScanTitle,
                      style: TextStyle(
                        color: context.look.calm
                            ? context.look.ink
                            : context.look.onBrand,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      context.l10n.saleScanBody,
                      style: TextStyle(
                        color: context.look.calm
                            ? context.look.inkMuted
                            : context.look.onBrandMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const Key('sale-scan'),
                style: FilledButton.styleFrom(
                  backgroundColor: context.look.calm
                      ? context.look.ink
                      : context.look.brandPill,
                  foregroundColor: context.look.calm
                      ? context.look.onBrand
                      : context.look.onBrandPill,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontSize: 12),
                ),
                onPressed: _scanOntoBill,
                child: Text(context.l10n.tabScan),
              ),
            ],
          ),
        ),
        _Section(null, [
          CustomerPicker(
            keyPrefix: 'sale',
            nameController: _name,
            phoneController: _phone,
            addressController: _address,
            errorText: errors['customer'],
            onPicked: _pickCustomer,
            onCleared: () {
              setState(() => _customer = null);
              _recompute();
            },
            // A quick sale with nobody named (a cover, a charger): the box
            // is left empty. A phone on the bill needs somebody.
            queryController: _customerQuery,
            required: _needsCustomer,
            hint: _needsCustomer ? null : context.l10n.billsWalkInLeaveEmpty,
          ),
        ]),
        _Section(
          context.l10n.items,
          required: true,
          trailing: _items.isEmpty
              ? null
              : context.l10n.saleLinesPieces(
                  _items.length,
                  _items.fold<int>(0, (a, i) => a + i.quantity),
                ),
          [
            if (_items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  key: const Key('sale-lines'),
                  color: AppTheme.surface,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: context.look.stepOff),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < _items.length; i++) ...[
                        if (i > 0)
                          Divider(height: 1, color: context.look.stepOff),
                        _LineTile(
                          item: _items[i],
                          belowCost: _belowCost(_items[i]),
                          tooLow: _tooLow(_items[i]),
                          // Bargained at the counter: the price or a discount on this
                          // line, in a sheet (report #8).
                          onEdit: () async {
                            final edited = await showInputSheet<SaleItem>(
                              context: context,
                              builder: (_) => _EditLineSheet(
                                item: _items[i],
                                maxQuantity: _mostOf(i),
                              ),
                            );
                            if (edited == null || !mounted) return;
                            // Only the price changed: the picked group's percent follows
                            // it, and is not taken for one typed by hand (R-41).
                            setState(() {
                              if (_discountType != null &&
                                  edited.discount == _items[i].discount) {
                                _items[i] = _discounted(edited, own: _ownAt(i));
                                return;
                              }
                              _items[i] = edited;
                              // Typed by hand on the line: that is its own discount.
                              while (_ownDiscount.length <= i) {
                                _ownDiscount.add(0);
                              }
                              _ownDiscount[i] = edited.discount;
                            });
                            _linesChanged();
                          },
                          onRemove: () => _removeLine(i),
                        ),
                      ],
                      // The discount closes the card: one line, everything
                      // about it behind one tap (owner, 2026-12-23).
                      ..._discountLines(),
                      ..._exchangeLines(),
                    ],
                  ),
                ),
              ),
            // What goes on the bill: three real buttons, not links.
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: _AddRow(
                // Big while the bill is empty, small once it is not.
                small: _items.isNotEmpty,
                tiles: [
                  ActionTile(
                    key: const Key('sale-add-stock'),
                    icon: SolarIconsOutline.smartphone,
                    label: context.l10n.tileFromStock,
                    onTap: _addFromStock,
                  ),
                  ActionTile(
                    key: const Key('sale-add-product'),
                    icon: SolarIconsOutline.boxMinimalistic,
                    label: context.l10n.tileProduct,
                    onTap: _addProduct,
                  ),
                  // A repair, picked like a phone or a product (owner,
                  // 2026-12-24). Only where the repairs are to hand.
                  if (_repairsOrNull() != null)
                    ActionTile(
                      key: const Key('sale-add-repair'),
                      icon: SolarIconsOutline.sledgehammer,
                      label: context.l10n.tileRepair,
                      onTap: _addRepair,
                    ),
                  ActionTile(
                    key: const Key('sale-add-line'),
                    icon: SolarIconsOutline.addCircle,
                    label: context.l10n.tileOtherItem,
                    onTap: _addManual,
                  ),
                ],
              ),
            ),
            if (errors.containsKey('items'))
              KeyedSubtree(
                key: const Key('sale-items'),
                child: _ErrorText(errors['items']!),
              ),
          ],
        ),
      ],
      [
        _Section(context.l10n.takenBy, [
          TechnicianPicker(
            key: const Key('sale-sold-by'),
            uid: _soldByUid,
            name: _soldBy,
            onPicked: (uid, name) => setState(() {
              _soldByUid = uid;
              _soldBy = name;
            }),
          ),
        ]),
        _Section(null, [
          // How they pay, all in sight: square tiles, as in Buy phone and
          // Repair (owner, 2026-12-29). Split and Finance have more to fill
          // in: a small form over this one. The company is what is saved.
          _heading(context.l10n.salePaidBy),
          PayTiles(
            key: const Key('sale-method'),
            ways: const [...kDirectPaymentMethods, _finance],
            picked: !_methodPicked
                ? null
                : _onFinance
                ? _finance
                : _method,
            keyOf: (m) => Key('sale-method-$m'),
            onPicked: (m) => switch (m) {
              kSplitWay => unawaited(_editSplit()),
              _finance => unawaited(_editFinance()),
              _ => _pickMethod(m),
            },
          ),
          if (_methodPicked) PayNoteBox(name: 'sale', controller: _payNote),
          // No company yet: said on the Finance line.
          if (errors['paymentMethod'] case final e? when !_onFinance)
            KeyedSubtree(
              key: const Key('sale-paymentMethod'),
              child: _ErrorText(e),
            ),
          const SizedBox(height: 14),
          if (_onFinance) ...[
            SmallFormLine(
              key: const Key('sale-finance'),
              title: isFinanceMethod(_method)
                  ? _method
                  : shopValue(context, _finance),
              value: _financeWords,
              lines: null,
              action: context.l10n.edit,
              // The first thing missing in it.
              error: [for (final k in _financeRules) ?errors[k]].firstOrNull,
              onTap: _editFinance,
            ),
            if (_asksCard) const SizedBox(height: 14),
          ] else if (_method == 'Split' && _methodPicked) ...[
            // How much came in by each way: each goes to its own row in
            // Reports, cash into the drawer figure.
            SmallFormLine(
              key: const Key('sale-split'),
              title: shopValue(context, kSplitWay),
              value: [
                for (final e in _split.entries)
                  if (asAmount(e.value.text) > 0)
                    '${shopValue(context, e.key)} '
                        '${rupees(asAmount(e.value.text))}',
              ].join(' · '),
              action: context.l10n.edit,
              error: errors['amountPaid'],
              onTap: _editSplit,
            ),
            if (_asksCard) const SizedBox(height: 14),
          ],
          // By card: which card, for its charge.
          ..._whichCard(),
          if (_paidInOneBox) ...[
            const SizedBox(height: 8),
            // Starts empty with "All ₹X" under it, as every pay box does
            // (owner, 24 December; flow review 24).
            AmountWithAll(
              amount: _owedAtCounter,
              controller: _paid,
              allKey: const Key('sale-fill-exact'),
              onFilled: _fillExact,
              field: Shake(
                tries: _refused,
                wrong: errors['amountPaid'] != null,
                child: BigBox(
                  controller: _paid,
                  money: true,
                  child: Builder(
                    builder: (context) => TextField(
                      textInputAction: TextInputAction.next,
                      key: const Key('sale-paid'),
                      // Typing over a 0, not after it.
                      onTap: () {
                        if (_paid.text.trim().isNotEmpty &&
                            asAmount(_paid.text) == 0) {
                          _paid.selection = TextSelection(
                            baseOffset: 0,
                            extentOffset: _paid.text.length,
                          );
                        }
                      },
                      inputFormatters: commaMoneyInput(),
                      controller: _paid,
                      keyboardType: moneyKeyboard,
                      // Money is written big, as in Buy phone and Repair.
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                      decoration: InputDecoration(
                        label: FieldLabel(context.l10n.paidAtTheCounter),
                        prefixText: '₹ ',
                        errorText: errors['amountPaid'],
                        hintText: '0',
                        helperText:
                            sale.balanceDue > 0 && _paid.text.trim().isNotEmpty
                            ? context.l10n.staysOwed(rupees(sale.balanceDue))
                            // Over by cash is change; by UPI or card it is most
                            // likely a wrong key (18 Dec list, 10).
                            : _overByCardOrUpi
                            ? context.l10n.payMoreThanBill(
                                rupees(_payment.change),
                              )
                            : null,
                        helperMaxLines: 2,
                        helperStyle:
                            _overByCardOrUpi ||
                                sale.balanceDue > 0 &&
                                    _paid.text.trim().isNotEmpty
                            ? const TextStyle(
                                color: Color(0xFFB45309),
                                fontWeight: FontWeight.w600,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          // What to key into the card machine: the amount typed and its
          // charge (owner, 2026-12-22).
          if (sale.cardCharge > 0) ...[
            const SizedBox(height: 8),
            Text(
              '${context.l10n.onCardMachine}: '
              '${rupees(sale.onCardMachine)}',
              key: const Key('sale-card-machine'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
          const SizedBox(height: 10),
          if (walletBalance > 0) ...[
            BigBox(
              controller: _wallet,
              child: TextField(
                textInputAction: TextInputAction.next,
                key: const Key('sale-wallet'),
                inputFormatters: commaMoneyInput(),
                controller: _wallet,
                keyboardType: moneyKeyboard,
                decoration: InputDecoration(
                  label: FieldLabel(context.l10n.ofWhichFromWallet),
                  errorText: errors['walletUsed'],
                  // A wallet with 300 against a 500 bill covers 300, and the
                  // rest is taken another way. All-or-nothing is how staff
                  // stopped using the wallet at all.
                  helperText: context.l10n.walletCovers(
                    formatIndianNumber(walletBalance),
                    formatIndianNumber(
                      walletCoverage(
                        walletBalance,
                        totals.total - _exchangePays,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          // Wallet points, always in sight: what this bill puts on the
          // customer's wallet, or that points are off (Settings > Money).
          Builder(
            builder: (context) {
              final rules = _settings;
              if (rules == null) return const SizedBox.shrink();
              // On what is paid now, as the points themselves are.
              final earn = rules.rewardFor(
                _payment.paidBy.values.fold<num>(0, (a, b) => a + b),
              );
              // Points switched off: nothing to say on a bill (no
              // explaining note sits on a page; owner, 2026-12-29).
              if (rules.rewardEvery <= 0) return const SizedBox.shrink();
              // Nothing goes to the wallet: nothing said.
              if (_bookMatch != null && earn <= 0) {
                return const SizedBox.shrink();
              }
              final text = _bookMatch == null
                  ? context.l10n.pointsNeedCustomer
                  : context.l10n.pointsThisBill(rupees(earn));
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const Icon(SolarIconsOutline.wallet, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        text,
                        key: const Key('sale-points'),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (_shopChargesGst)
            SwitchListTile(
              key: const Key('sale-inter-state'),
              contentPadding: EdgeInsets.zero,
              title: HelpTitle(
                text: context.l10n.igstTitle,
                help: context.l10n.igstHint,
                style: Theme.of(context).textTheme.bodyLarge,
                size: 18,
                beside: true,
              ),
              value: _interState,
              onChanged: (v) {
                setState(() => _interState = v);
                _recompute();
              },
            ),
        ]),
        // The bill in a white card, no heading over it (the boards).
        Container(
          key: const Key('sale-summary'),
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: context.look.greenWhite
                ? Border.all(color: context.look.line)
                : null,
          ),
          child: Column(
            children: [
              _SummaryRow(context.l10n.items, '${sale.pieces}'),
              _SummaryRow(context.l10n.gross, rupees(totals.gross)),
              _SummaryRow(context.l10n.discount, rupees(totals.discount)),
              const Divider(height: 14),
              _SummaryRow(context.l10n.total, rupees(totals.total), bold: true),
              // The old phone, and what is left for them to pay.
              if (_exchange case final old?) ...[
                _SummaryRow(
                  context.l10n.exchangeNamed(old.title),
                  '− ${rupees(old.value)}',
                  key: const Key('sale-exchange'),
                ),
                if (_exchangeExtra > 0)
                  _SummaryRow(
                    context.l10n.changeGiveBack,
                    rupees(_exchangeExtra),
                    key: const Key('sale-exchange-extra'),
                    bold: true,
                  )
                else
                  _SummaryRow(
                    context.l10n.exchangeCustomerPays,
                    rupees(
                      roundMoney(
                        totals.total - sale.repairAdvance - sale.exchangePays,
                      ),
                    ),
                    key: const Key('sale-exchange-pays'),
                    bold: true,
                  ),
              ],
              // The card charge, its own line, then what the card pays.
              if (sale.cardCharge > 0) ...[
                _SummaryRow(
                  cardChargeWords(
                    context.l10n,
                    sale.cardKind,
                    sale.cardChargePct,
                  ),
                  '+ ${rupees(sale.cardCharge)}',
                  key: const Key('sale-card-charge'),
                ),
                _SummaryRow(
                  context.l10n.onCardMachine,
                  // The card's part only, on a split or part-paid bill too
                  // (R-98).
                  rupees(sale.onCardMachine),
                  key: const Key('sale-sum-card'),
                  bold: true,
                ),
              ],
              // With the card charge in it, so it matches the line above.
              _SummaryRow(
                context.l10n.paid,
                // The old phone has its own line above.
                rupees(roundMoney(sale.paidWithCharge - sale.exchangePays)),
                key: const Key('sale-sum-paid'),
              ),
              if (sale.isFinanced)
                _SummaryRow(
                  context.l10n.financePays(_method),
                  rupees(financed),
                  key: const Key('sale-sum-finance'),
                ),
              if (sale.walletUsed > 0)
                _SummaryRow(
                  context.l10n.fromTheWallet,
                  rupees(sale.walletUsed),
                ),
              // Paid on the repair before: not taken again.
              if (sale.repairAdvance > 0)
                _SummaryRow(
                  context.l10n.repairAdvancePaid,
                  '− ${rupees(sale.repairAdvance)}',
                  key: const Key('sale-repair-advance'),
                ),
              // An advance bigger than the whole bill: the rest goes back to
              // the customer, the way tapped under it (flow review 38).
              if (_repairChange > 0)
                _SummaryRow(
                  context.l10n.changeGiveBack,
                  rupees(_repairChange),
                  key: const Key('sale-repair-change'),
                  bold: true,
                ),
              // More handed over than the bill: the difference goes back and
              // is not counted as takings.
              if (payment.change > 0)
                _SummaryRow(
                  context.l10n.changeToGiveBack,
                  rupees(payment.change),
                  bold: true,
                ),
              _SummaryRow(
                sale.isFinanced
                    ? context.l10n.customerOwes
                    : context.l10n.balance,
                rupees(sale.balanceDue),
                bold: sale.balanceDue > 0,
              ),
            ],
          ),
        ),
        // The change from a repair's advance: Cash or UPI, tapped, as an
        // advance lowered on the repair asks it (flow review 38).
        if (_repairChange > 0) ...[
          const SizedBox(height: 12),
          Text(
            context.l10n.repAdvanceBackHow(rupees(_repairChange)),
            key: const Key('sale-change-how'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          PayTiles(
            ways: _changeWays,
            picked: _changeWay,
            keyOf: (m) => Key('sale-change-way-$m'),
            onPicked: (m) {
              setState(() => _changeWay = m);
              _recompute();
            },
          ),
          if (errors['repairChange'] case final e?)
            KeyedSubtree(
              key: const Key('sale-repairChange'),
              child: _ErrorText(e),
            ),
        ],
        // Their old phone costs more than the bill: how the rest goes to
        // them, tapped.
        if (_exchangeExtra > 0) ...[
          const SizedBox(height: 12),
          Text(
            context.l10n.exchangeExtraHow(rupees(_exchangeExtra)),
            key: const Key('sale-exchange-how'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          PayTiles(
            ways: kExchangeExtraWays,
            picked: _extraWay,
            keyOf: (m) => Key('sale-exchange-way-$m'),
            onPicked: (m) {
              setState(() => _extraWay = m);
              _recompute();
            },
          ),
          if (errors['exchangeExtra'] case final e?)
            KeyedSubtree(
              key: const Key('sale-exchangeExtra'),
              child: _ErrorText(e),
            ),
        ],
        // Never stop a sale. A financed bill's own line is under its down
        // payment.
        PlainNotes([
          for (final w in _result.warnings.entries)
            // Nor while its company is still to tap (flow review 24).
            if (!(w.key == 'paymentMethod' && _onFinance)) w.value,
        ]),
        // Anything to remember about the bill (S4). Optional; shown on the
        // bill page.
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: BigBox(
            controller: _notes,
            lines: 3,
            child: TextField(
              key: const Key('sale-notes'),
              controller: _notes,
              minLines: 1,
              maxLines: 3,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                prefixIcon: const Icon(SolarIconsOutline.notes, size: 20),
                label: FieldLabel(context.l10n.notes),
              ),
            ),
          ),
        ),
      ],
    ];
    final pieces = _items.fold<int>(0, (a, i) => a + i.effectiveQuantity);
    final wide = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
      padding: const EdgeInsets.symmetric(horizontal: 10),
    );

    final wholeForm = Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // TWO STEPS (owner's pick B, 2026-12-08): the bill, then how it
            // is paid. Everything of the one long form is on one of them.
            FormSheetHeader(
              title: widget.existing == null
                  ? context.l10n.newSaleTitle
                  : context.l10n.editBill,
              step: _step,
              steps: steps.length,
              // A new bill is kept on the phone as it is filled (flow review
              // 37); an edit of a saved bill is not.
              draftSaved: widget.existing == null,
              // A new bill: the X keeps it on the phone, as on the repair
              // and Buy phone forms.
              closeLabel: widget.existing == null
                  ? MaterialLocalizations.of(context).closeButtonTooltip
                  : null,
              onClose: _discard,
              bar: FormStepBar(
                step: _step,
                labels: labels,
                problems: problems,
                onTap: _goTo,
              ),
            ),
            Expanded(
              // The box being typed in goes to the top, as in Buy phone and
              // Repair (owner, 2026-12-29).
              child: TypingToTop(
                builder: (context, room) => ListView(
                  key: ValueKey('sale-step-$_step'),
                  padding: EdgeInsets.fromLTRB(16, 6, 16, 24 + room),
                  children: [
                    // The scan row, where a step has one, comes first; then
                    // the step's question (the boards, 2026-12-08).
                    if (_step == 0) steps[0].first,
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: StepTitle(
                        key: Key('sale-step-title-$_step'),
                        icon: _step == 0
                            ? SolarIconsOutline.user
                            : SolarIconsOutline.wallet,
                        title: titles[_step],
                      ),
                    ),
                    ...(_step == 0 ? steps[0].skip(1) : steps[_step]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // A white bar under the form, as on the boards.
      bottomNavigationBar: FormFooter(
        child: _step == 0
            ? Row(
                children: [
                  // Never so wide that Next loses its words (Tamil).
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 130),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            text: context.l10n.itemsCount(pieces),
                            children: [
                              // The price before the discount, struck through.
                              if (totals.discount > 0) ...[
                                const TextSpan(text: '  '),
                                TextSpan(
                                  text: rupees(totals.gross),
                                  style: const TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          rupees(_barTotal(totals.total)),
                          key: const Key('sale-bar-total'),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: FilledButton(
                      key: const Key('sale-next'),
                      style: wide,
                      onPressed: _next,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              context.l10n.wizNextTo(labels[1]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(SolarIconsOutline.altArrowRight),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            // How it is paid only once it is picked: it said
                            // "Cash" with no way picked yet (R-152).
                            [
                              context.l10n.itemsCount(pieces),
                              if (_methodPicked) shopValue(context, _method),
                            ].join(' · '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        Text(
                          '${context.l10n.total}  ',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(
                          rupees(_barTotal(totals.total)),
                          key: const Key('sale-bar-total'),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FormSaveRow(
                    onBack: () => _goTo(0),
                    more: [
                      MoreAction(
                        key: 'sale-keep-draft',
                        icon: SolarIconsOutline.document,
                        label: context.l10n.keepAsDraft,
                        onTap: _saveDraft,
                      ),
                    ],
                    main: FilledButton.icon(
                      key: const Key('sale-complete'),
                      style: wide,
                      onPressed: _complete,
                      icon: const Icon(SolarIconsOutline.checkCircle, size: 20),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(context.l10n.completeSale, maxLines: 1),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
    return guardClose(wholeForm, onClose: _discard);
  }

  Future<void> _addFromStock() async {
    var scan = false;
    final picked = await showModalBottomSheet<SecondHandDevice>(
      context: context,
      isScrollControlled: true,
      // Below the status bar, with a handle, sized to what it lists.
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheet) => ChangeNotifierProvider<SecondHandRepository>.value(
        value: context.read<SecondHandRepository>(),
        // What is already on this bill is not offered again.
        child: _StockPicker(
          onBill: {
            for (final i in _items)
              if (i.source == LineSource.secondHand) ?i.recordId,
            // Nor the one they are giving.
            ?_exchange?.phoneId,
          },
          // The scanner beside the search: the list closes, the camera
          // opens and stays open (owner, 2026-12-24).
          onScan: () {
            scan = true;
            Navigator.of(sheet).pop();
          },
        ),
      ),
    );
    if (scan && mounted) return _scanOntoBill();
    if (picked == null || !mounted) return;
    setState(() => _addLine(handsetLine(picked)));
    _linesChanged();
  }

  Future<void> _addProduct() async {
    var scan = false;
    final picked = await showModalBottomSheet<SaleItem>(
      context: context,
      isScrollControlled: true,
      // Below the status bar, with a handle, sized to what it lists.
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheet) => ChangeNotifierProvider<ProductRepository>.value(
        value: context.read<ProductRepository>(),
        child: _ProductPicker(
          onBill: productQuantities(Sale(id: 'x', items: _items)),
          onScan: () {
            scan = true;
            Navigator.of(sheet).pop();
          },
        ),
      ),
    );
    if (scan && mounted) return _scanOntoBill();
    if (picked == null || !mounted) return;
    setState(() => _addLine(picked));
    _linesChanged();
  }

  /// The X: a bill with something on it is not thrown away on one tap
  /// (report #13).
  Future<void> _discard() async {
    // Completing was tried and stopped with an error, perhaps half way (a
    // phone already marked sold for it): the bill is kept as a draft, where
    // it can be finished or cancelled, never thrown away out of sight.
    if (_completeTried && widget.existing == null) return _saveDraft();
    // Editing a saved bill: asks only when something was changed.
    if (widget.existing != null) return closeForm();
    // A new bill: the one question the repair and Buy phone forms ask,
    // "Leave this form?", and leaving keeps it on the phone; the next New
    // sale carries on with it, with Start fresh (flow review 37). Nothing
    // new since it opened: it stays as it was.
    if (!_hasBillWork || !changedSinceOpen) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    return askToLeave(
      onLeave: () async {
        _keepNow();
        if (mounted) Navigator.of(context).pop();
      },
    );
  }

  /// Writes the new bill to the phone now, as it is.
  void _keepNow() {
    final store = _drafts;
    if (store == null || widget.existing != null || _draftDone) return;
    if (!_hasBillWork) return;
    final values = _draftValues();
    _lastKept = jsonEncode(values);
    _wroteDraft = true;
    store.write(_draftKey, values);
  }

  /// The discount on the bill: "Add discount", or what is on now with its
  /// own ✕. An old bill may hold a group and a whole-bill one: both show.
  List<Widget> _discountLines() {
    final l10n = context.l10n;
    final group = _discountType;
    final pct = _settings?.discountTypes[group];
    final onLines = _items.fold<num>(0, (a, i) => a + i.gross - i.total);
    // The group's own part: what each line has off beyond what was typed
    // on it by hand (those show on their own lines).
    num groupPart = 0;
    for (var i = 0; i < _items.length; i++) {
      final cut = _items[i].gross - _items[i].total;
      final own = _ownAt(i);
      groupPart += cut - (own < cut ? own : cut);
    }
    final whole = billTotals(_items, billDiscount: _billDiscount).discount;
    return [
      Divider(height: 1, color: context.look.stepOff),
      if (group != null)
        _DiscountLine(
          key: const Key('sale-group-discount-line'),
          label: pct == null ? group : '$group $pct%',
          amount: roundMoney(groupPart),
          onTap: _askDiscount,
          removeKey: const Key('sale-group-discount-remove'),
          onRemove: () => _pickDiscount(null),
        ),
      if (_billDiscount > 0)
        _DiscountLine(
          key: const Key('sale-bill-discount-line'),
          label: _billDiscountReason.isEmpty
              ? l10n.billDiscountBy
              : _billDiscountReason,
          amount: whole - onLines,
          onTap: _askDiscount,
          removeKey: const Key('sale-bill-discount-remove'),
          onRemove: () {
            setState(_clearBillDiscount);
            _recompute();
          },
        ),
      // The customer gives their old phone for the one they buy: once a
      // phone is on the bill, and one on each bill. Beside the discount, as
      // both bring the price down; under the add buttons it was out of sight
      // (owner, 2026-12-30).
      if (group == null && _billDiscount <= 0)
        if (_canExchange)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _HalfLine(
                    key: const Key('sale-bill-discount'),
                    icon: SolarIconsOutline.tagPrice,
                    label: l10n.discountAdd,
                    onTap: _askDiscount,
                  ),
                ),
                VerticalDivider(width: 1, color: context.look.stepOff),
                Expanded(
                  child: _HalfLine(
                    key: const Key('sale-add-exchange'),
                    icon: SolarIconsOutline.smartphoneUpdate,
                    label: l10n.exchangeAdd,
                    onTap: _addExchange,
                  ),
                ),
              ],
            ),
          )
        else
          _DiscountLine(
            key: const Key('sale-bill-discount'),
            label: l10n.discountAdd,
            onTap: _askDiscount,
          )
      else if (_canExchange) ...[
        Divider(height: 1, color: context.look.stepOff),
        _DiscountLine(
          key: const Key('sale-add-exchange'),
          icon: SolarIconsOutline.smartphoneUpdate,
          label: l10n.exchangeAdd,
          onTap: _addExchange,
        ),
      ],
    ];
  }

  /// What the customer pays: the bill less their old phone.
  num _barTotal(num total) => roundMoney(total + _cardCharge - _exchangePays);

  /// "Exchange a phone" shows: a phone is on the bill, none is given for it
  /// yet, and this person may buy phones.
  bool get _canExchange =>
      _exchange == null &&
      _items.any((i) => i.source == LineSource.secondHand) &&
      canDo(context, Perm.phoneBuy);

  /// The old phone as its record is now: its price may have been corrected,
  /// or part of it paid. One that is gone, given back or paid for comes off.
  void _refreshExchange() {
    final old = _exchange;
    if (old == null) return;
    final device = _readOr<SecondHandRepository, SecondHandDevice?>(
      (r) => r.loading ? null : r.byId(old.phoneId),
      null,
    );
    if (device == null) return;
    final now = ExchangePhone.of(device);
    _exchange = now.value <= 0 ? null : now;
  }

  /// The customer's old phone: one of theirs the shop has not paid for yet,
  /// or a new one through the Buy phone form. This bill stays open under it.
  Future<void> _addExchange() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!mayOrSay(context, Perm.phoneBuy)) return;
    final stock = context.read<SecondHandRepository>();
    final phone = normalizePhone(_customer?.phone ?? _phone.text);
    final waiting = phonesToExchange(
      stock.devices,
      customerId: _bookMatch?.id ?? '',
      samePhone: (p) => samePhone(p, phone),
      taken: _readOr<SalesRepository, Set<String>>(
        (r) => {
          for (final i in _items) ?i.recordId,
          for (final s in r.sales)
            if (s.id != widget.existing?.id && !s.cancelled)
              ?s.exchange?.phoneId,
        },
        const {},
      ),
    );
    SecondHandDevice? picked;
    if (waiting.isNotEmpty) {
      final answer = await pickExchangePhone(context, waiting);
      if (answer == null || !mounted) return;
      picked = answer.phone;
    }
    picked ??= await openPurchaseSheet(
      context,
      exchange: ExchangeSeller(
        name: (_customer?.name ?? _name.text).trim(),
        phone: phone,
        address: _address.text.trim(),
      ),
    );
    if (picked == null || !mounted) return;
    final device = stock.byId(picked.id) ?? picked;
    // The bill was for nobody yet: it is the seller's.
    if (_isWalkIn && device.sellerPhone.isNotEmpty) {
      final known = _readOr<CustomerRepository, Customer?>(
        (r) => findByPhone(r.customers, device.sellerPhone),
        null,
      );
      if (known != null) {
        _pickCustomer(known);
      } else {
        _phone.text = device.sellerPhone;
        _name.text = device.sellerName;
        _address.text = device.sellerAddress;
      }
    }
    setState(() => _exchange = ExchangePhone.of(device));
    _recompute();
  }

  /// The old phone on the bill, under the discount, with its own ✕.
  List<Widget> _exchangeLines() {
    final old = _exchange;
    if (old == null) return const [];
    return [
      Divider(height: 1, color: context.look.stepOff),
      ExchangeLine(
        key: const Key('sale-exchange-line'),
        phone: old,
        onRemove: () {
          setState(() => _exchange = null);
          _recompute();
          // Its record stays: the shop has the phone, and has not paid.
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            SnackBar(content: Text(context.l10n.exchangeTakenOff(old.title))),
          );
        },
      ),
    ];
  }

  void _clearBillDiscount() {
    _billDiscount = 0;
    _billDiscountReason = '';
    _billDiscountBy = '';
    _billDiscountKind = DiscountTyped.rupees;
    _billDiscountTyped = 0;
  }

  /// A line was added, changed or taken off: the whole-bill discount
  /// follows, then everything is worked out again. Answers what the counter
  /// is told about the discount; [tell] false leaves the telling to the
  /// caller.
  String? _linesChanged({bool tell = true}) {
    String? told;
    setState(() => told = _followBillDiscount());
    final words = told;
    if (tell && words != null) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(words)));
    }
    _recompute();
    return words;
  }

  /// Taken off at once, with Undo for a few seconds: it goes back to its
  /// place, and the whole-bill discount to what it was (owner, 2026-12-30).
  void _removeLine(int i) {
    ({num off, String why, String by, DiscountTyped kind, num typed})
    discount() => (
      off: _billDiscount,
      why: _billDiscountReason,
      by: _billDiscountBy,
      kind: _billDiscountKind,
      typed: _billDiscountTyped,
    );
    final item = _items[i];
    final own = _ownAt(i);
    final before = discount();
    final form = _startedOver;
    setState(() {
      _items.removeAt(i);
      if (i < _ownDiscount.length) _ownDiscount.removeAt(i);
    });
    // Said in the same bar: one of its own would wait behind the Undo.
    final told = _linesChanged(tell: false);
    final after = discount();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.costRemoved(item.description)),
              if (told != null) Text(told),
            ],
          ),
          action: SnackBarAction(
            key: const Key('sale-line-undo'),
            label: context.l10n.taskUndo,
            onPressed: () {
              if (!mounted || _startedOver != form) return;
              // Put on again by hand meanwhile: one phone is never on twice.
              final id = item.recordId ?? '';
              if (id.isNotEmpty &&
                  _items.any(
                    (x) => x.source == item.source && x.recordId == id,
                  )) {
                return;
              }
              setState(() {
                final at = i.clamp(0, _items.length);
                while (_ownDiscount.length < at) {
                  _ownDiscount.add(_ownAt(_ownDiscount.length));
                }
                _items.insert(at, _discounted(item, own: own));
                _ownDiscount.insert(at, own);
                if (discount() == after) {
                  _billDiscount = before.off;
                  _billDiscountReason = before.why;
                  _billDiscountBy = before.by;
                  _billDiscountKind = before.kind;
                  _billDiscountTyped = before.typed;
                }
              });
              _linesChanged();
            },
          ),
        ),
      );
  }

  /// The whole-bill discount against the lines as they are now (B-6): a
  /// percent is that percent of them; a price agreed stays the price, and
  /// comes off when the lines fall below it; rupees stay, but never more
  /// than the lines. Answers what the counter is told, or null.
  String? _followBillDiscount() {
    if (_billDiscount <= 0 && _billDiscountKind == DiscountTyped.rupees) {
      return null;
    }
    final lines = billTotals(_items).total;
    switch (_billDiscountKind) {
      case DiscountTyped.percent:
        _billDiscount = (lines * _billDiscountTyped / 100).roundToDouble();
        return null;
      case DiscountTyped.finalPrice:
        final off = roundMoney(lines - _billDiscountTyped);
        if (off > 0) {
          _billDiscount = off;
          return null;
        }
        final price = _billDiscountTyped;
        _clearBillDiscount();
        return lines > 0
            ? context.l10n.saleDiscountUnderPrice(rupees(price))
            : null;
      case DiscountTyped.rupees:
        if (_billDiscount <= lines) return null;
        if (lines <= 0) {
          _clearBillDiscount();
          return null;
        }
        _billDiscount = lines;
        return context.l10n.saleDiscountCapped(rupees(lines));
    }
  }

  /// Every kind of discount in one box: a group's percent, or an own amount
  /// on the whole bill, never more than the lines come to, always with a
  /// reason, and the person who gave it kept (B8). One kind at a time: the
  /// one picked takes the other's place. Closed, nothing changes.
  Future<void> _askDiscount() async {
    if (!mayOrSay(context, Perm.billDiscount)) return;
    // A whole-bill discount stands in for the group's percent, so the most
    // it can be is what the lines come to without it.
    num totalWith(String? type) => billTotals([
      for (var i = 0; i < _items.length; i++)
        _discountedBy(type, _items[i], _ownAt(i)),
    ]).total;
    final gross = billTotals(_items).gross;
    final types = _settings?.discountTypes ?? const <String, num>{};
    String who = _soldBy;
    try {
      who = context.read<AuthState>().user?.label ?? _soldBy;
    } on ProviderNotFoundException {
      // Pumped bare in a test.
    }
    final picked = await showInputSheet<Object>(
      context: context,
      builder: (_) => SaleDiscountSheet(
        groups: [
          for (final e in types.entries)
            (
              name: e.key,
              percent: e.value,
              off: gross - totalWith(e.key),
              total: totalWith(e.key),
            ),
        ],
        picked: _discountType,
        max: totalWith(null),
        amount: _billDiscount,
        reason: _billDiscountReason,
        cost: _billCost,
        tooLow: _billTooLow,
        kind: _billDiscountKind,
        typed: _billDiscountTyped,
      ),
    );
    if (picked == null || !mounted) return;
    if (picked is String) {
      _clearBillDiscount();
      _pickDiscount(picked);
    } else if (picked is (num, String, DiscountTyped, num)) {
      _billDiscount = picked.$1;
      _billDiscountReason = picked.$2;
      _billDiscountBy = who;
      // A percent or a price agreed is kept as that, so it follows the lines.
      _billDiscountKind = picked.$3;
      _billDiscountTyped = picked.$3 == DiscountTyped.rupees ? 0 : picked.$4;
      _pickDiscount(null);
    } else if (picked is (num, String)) {
      _billDiscount = picked.$1;
      _billDiscountReason = picked.$2;
      _billDiscountBy = who;
      _billDiscountKind = DiscountTyped.rupees;
      _billDiscountTyped = 0;
      _pickDiscount(null);
    }
  }

  /// A REPAIR ON THE BILL (owner, 2026-12-24)
  ///
  /// Picked from the open repairs, with a search, the repair list's
  /// filters and a scan. A Ready one goes through the hand-over steps
  /// (checks, then costs), the same as from its own page; one not ready
  /// opens its page over this form to be made ready and handed over. Only
  /// then does its line go on, so the checks and costs are never skipped.
  /// This form stays open underneath the whole time, as it was filled.
  Future<void> _addRepair() async {
    final repo = _repairsOrNull();
    if (repo == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    var scan = false;
    final picked = await showModalBottomSheet<ServiceOrder>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheet) => ChangeNotifierProvider<ServiceRepository>.value(
        value: repo,
        child: _RepairPicker(
          onBill: _repairIdsOnBill,
          waiting: _repairsOnWaitingBills(),
          kept: _readOr<SalesRepository, Set<String>>(
            (r) => repairsOnOpenBills(r.sales, except: widget.existing?.id),
            const {},
          ),
          onScan: () {
            scan = true;
            Navigator.of(sheet).pop();
          },
        ),
      ),
    );
    if (!mounted) return;
    var job = picked;
    if (scan) job = await _scanRepair(repo);
    if (job == null || !mounted) return;
    await _readyAndAdd(repo, job);
  }

  /// THE VISIT'S OTHER PHONES (flow review 15)
  ///
  /// Picked on the first phone's hand-over page with one tap. Each goes on
  /// the way the Repair button puts one on: the already-on-a-bill checks,
  /// the other-customer question, its own checks and costs. One after
  /// another; one left with Back on its hand-over page is not added, and the
  /// next one still comes.
  Future<void> _addVisitRepairs() async {
    final repo = _repairsOrNull();
    if (repo == null) return;
    for (final id in widget.visitRepairs) {
      if (!mounted) return;
      final job = repo.byId(id);
      if (job == null) continue;
      final why = repairBillBlock(
        job,
        onThisBill: _repairIdsOnBill,
        waiting: _repairsOnWaitingBills(),
      );
      if (why != null) {
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text(_repairBlockWords(why, job))));
        continue;
      }
      await _readyAndAdd(repo, job);
    }
  }

  /// The jobs already on this bill.
  Set<String> get _repairIdsOnBill => {
    for (final i in _items)
      if (i.isRepair) ?i.recordId,
  };

  /// The jobs on bills waiting on this phone for the internet.
  Set<String> _repairsOnWaitingBills() => _readOr<SalesRepository, Set<String>>(
    (r) => {
      for (final s in r.sales)
        if (s.pendingCompletion && s.id != widget.existing?.id)
          for (final l in s.repairLines) ?l.recordId,
    },
    const {},
  );

  /// One code from the camera: the repair's sticker, its job number or the
  /// phone's IMEI. Null, with the reason said, when it cannot go on.
  Future<ServiceOrder?> _scanRepair(ServiceRepository repo) async {
    final code = await scanOneBarcode(context);
    if (code == null || code.trim().isEmpty || !mounted) return null;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    // A repair's sticker carries its label number: the registry says which
    // job it is on.
    final labelId = await _askRepairLabel(code);
    if (!mounted) return null;
    final found = _repairForCode(repo, code, labelId: labelId);
    if (found.job case final job?) return job;
    messenger?.showSnackBar(
      SnackBar(content: Text(found.why ?? l10n.repairScanNothing(code))),
    );
    return null;
  }

  String _repairBlockWords(RepairBillBlock why, ServiceOrder o) {
    final l10n = context.l10n;
    return switch (why) {
      RepairBillBlock.closed => l10n.repairScanClosed(o.orderNumber),
      RepairBillBlock.shopStock => l10n.repairShopPhoneNoBill,
      RepairBillBlock.onAnotherBill => l10n.repairScanOnBill(o.orderNumber),
      RepairBillBlock.billWaiting => l10n.repairOnWaitingBill,
      RepairBillBlock.onThisBill => l10n.alreadyOnBill,
    };
  }

  /// [job] through the hand-over steps, then onto this bill.
  Future<void> _readyAndAdd(ServiceRepository repo, ServiceOrder job) async {
    // Another customer's repair on this bill: asked once, since their
    // advance, due and points would move to this bill's customer (flow
    // review #11). The bill's own customer's repairs go on with no question.
    final billPhone = normalizePhone(_customer?.phone ?? _phone.text);
    final jobPhone = normalizePhone(job.customerPhone);
    if (!_isWalkIn &&
        billPhone.isNotEmpty &&
        jobPhone.isNotEmpty &&
        billPhone != jobPhone) {
      final l10n = context.l10n;
      final billName = (_customer?.name ?? _name.text).trim();
      final yes = await confirmSheet(
        context,
        title: l10n.repairOtherCustomer(
          job.customerName.trim().isEmpty
              ? job.customerPhone
              : job.customerName,
          billName.isEmpty ? billPhone : billName,
        ),
        yes: l10n.repairOtherCustomerYes,
        no: l10n.answerNo,
        yesKey: const Key('repair-other-customer-yes'),
        destructive: false,
      );
      if (!yes || !mounted) return;
    }
    final done = isReady(job.status)
        ? await openHandOver(context, job.id, forBill: true)
        : await openRepairForBill(context, job.id);
    if (!done || !mounted) return;
    final now = repo.byId(job.id) ?? job;
    // Gone out another way meanwhile (on another phone): said, not added.
    final why = repairBillBlock(
      now,
      onThisBill: _repairIdsOnBill,
      waiting: _repairsOnWaitingBills(),
    );
    if (why != null) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(_repairBlockWords(why, now))));
      return;
    }
    // The bill was for nobody yet: it is the repair's customer.
    if (_isWalkIn && now.customerPhone.trim().isNotEmpty) {
      final known = _readOr<CustomerRepository, Customer?>(
        (r) => findByPhone(r.customers, now.customerPhone),
        null,
      );
      if (known != null) {
        _pickCustomer(known);
      } else {
        setState(() {
          _phone.text = now.customerPhone;
          _name.text = now.customerName;
        });
      }
    }
    setState(() => _addLine(repairSaleLine(now)));
    _linesChanged();
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(context.l10n.repairAddedToBill(now.orderNumber))),
    );
  }

  Future<void> _addManual() async {
    final item = await showInputSheet<SaleItem>(
      context: context,
      builder: (_) => const _ManualLineDialog(),
    );
    if (item == null || !mounted) return;
    setState(() => _addLine(item));
    _linesChanged();
  }
}

/// THE STOCK PICKER
///
/// Only sellable handsets can be picked. The rest are still SHOWN, greyed and
/// labelled — a handset on the bench or already sold has to be able to explain
/// itself, because a device that simply does not appear is one staff re-enter
/// as a new purchase.
class _StockPicker extends StatefulWidget {
  const _StockPicker({this.onBill = const {}, this.onScan});

  /// Handsets already on this bill.
  final Set<String> onBill;

  /// The scan button at the end of the search box.
  final VoidCallback? onScan;

  @override
  State<_StockPicker> createState() => _StockPickerState();
}

class _StockPickerState extends State<_StockPicker> {
  String _query = '';

  /// '' is every brand.
  String _brand = '';

  Set<String> get onBill => widget.onBill;

  @override
  Widget build(BuildContext context) {
    final devices = context.watch<SecondHandRepository>().devices;
    final brands = groupsByCount([
      for (final d in devices)
        if (d.isSellable) d.brand,
    ]);
    final all = [
      for (final d in phonesNewestFirst(devices))
        if (d.matches(_query) &&
            (_brand.isEmpty ||
                d.brand.trim().toLowerCase() == _brand.toLowerCase()))
          d,
    ];
    final sellable = [
      for (final d in all)
        if (d.isSellable && !onBill.contains(d.id)) d,
    ];
    final rest = [
      for (final d in all)
        if (!d.isSellable || onBill.contains(d.id)) d,
    ];

    return _PickerFrame(
      title: context.l10n.inStock,
      searchKey: const Key('pick-stock-search'),
      searchHint: context.l10n.searchStock,
      onScan: widget.onScan,
      scanKey: const Key('pick-stock-scan'),
      onSearch: (q) => setState(() => _query = q),
      filters: brands.length < 2
          ? null
          : ChoiceRow<String>(
              values: ['', ...brands],
              selected: _brand,
              labelOf: (b) => b.isEmpty ? context.l10n.all : b,
              keyOf: (b) => Key('pick-brand-${b.isEmpty ? 'all' : b}'),
              onPicked: (b) => setState(() => _brand = b),
            ),
      children: [
        if (sellable.isEmpty)
          Text(context.l10n.nothingSellable)
        else
          for (final d in sellable)
            PickTile(
              key: Key('pick-${d.id}'),
              icon: SolarIconsOutline.smartphone,
              title: d.title,
              price: rupees(d.askingPrice),
              subtitle: [
                if (d.grade != null) context.l10n.gradeNamed('${d.grade}'),
                if (d.imei.isNotEmpty) 'IMEI ${d.imei}',
              ].join(' · '),
              onTap: () => Navigator.of(context).pop(d),
            ),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.notSellable,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const Divider(),
          for (final d in rest)
            PickTile(
              icon: SolarIconsOutline.smartphone,
              title: d.title,
              // Says why, rather than being absent.
              subtitle: onBill.contains(d.id)
                  ? context.l10n.alreadyOnBill
                  : d.isSold
                  ? context.l10n.alreadySold
                  : d.needsPrice && !d.isBeingRepaired
                  ? context.l10n.waitsForPrice
                  : context.l10n.onBenchNotReady,
            ),
        ],
      ],
    );
  }
}

/// THE REPAIR PICKER (owner, 2026-12-24)
///
/// The repairs still in the shop, newest first, with the repair list's
/// filters (Open, Ready, Late, each status) and a scan at the end of the
/// search box. A Ready job says "Hand over": its checks and costs come
/// next, then it is on the bill. One not ready says "Make ready": its page
/// opens over the bill. One that cannot go on this bill is still listed,
/// greyed, and says why.
class _RepairPicker extends StatefulWidget {
  const _RepairPicker({
    this.onBill = const {},
    this.waiting = const {},
    this.kept = const {},
    this.onScan,
  });

  /// Jobs already on this bill.
  final Set<String> onBill;

  /// Jobs on bills waiting for the internet.
  final Set<String> waiting;

  /// Jobs on bills kept as a draft: said on their row, still picked.
  final Set<String> kept;

  final VoidCallback? onScan;

  @override
  State<_RepairPicker> createState() => _RepairPickerState();
}

class _RepairPickerState extends State<_RepairPicker> {
  String _query = '';

  /// Ready first when there are any: those are the ones to bill.
  String? _tab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final all = context.watch<ServiceRepository>().orders;
    final now = DateTime.now();
    final counts = billRepairCounts(all, query: _query, now: now);
    final tab = _tab ?? ((counts['Ready'] ?? 0) > 0 ? 'Ready' : 'Open');
    final rows = repairsForBill(all, tab: tab, query: _query, now: now);
    String chip(String t) {
      final name = switch (t) {
        'Overdue' => l10n.chipLate,
        'Ready' => l10n.chipReady,
        'Awaiting Customer Approval' => l10n.chipWaitingOk,
        'Parts Awaiting' => l10n.chipPartsAwaiting,
        _ => serviceStatusLabel(context, t),
      };
      return '$name ${counts[t] ?? 0}';
    }

    final free = <ServiceOrder>[];
    final blocked = <(ServiceOrder, RepairBillBlock)>[];
    for (final o in rows) {
      final why = repairBillBlock(
        o,
        onThisBill: widget.onBill,
        waiting: widget.waiting,
      );
      if (why == null) {
        free.add(o);
      } else {
        blocked.add((o, why));
      }
    }
    String about(ServiceOrder o) => [
      o.orderNumber,
      if (o.customerName.trim().isNotEmpty) o.customerName.trim(),
      serviceStatusLabel(context, o.status),
    ].join(' · ');
    String title(ServiceOrder o) {
      final what = o.complaints.where((c) => c.trim().isNotEmpty).join(', ');
      final device = o.device.isEmpty ? o.title : o.device;
      return what.isEmpty ? device : '$device ($what)';
    }

    return _PickerFrame(
      title: l10n.pickRepairTitle,
      searchKey: const Key('pick-repair-search'),
      searchHint: l10n.searchServiceOrders,
      onScan: widget.onScan,
      scanKey: const Key('pick-repair-scan'),
      onSearch: (q) => setState(() => _query = q),
      filters: ChoiceRow<String>(
        values: kBillRepairTabs,
        selected: tab,
        labelOf: chip,
        keyOf: (t) => Key('pick-repair-tab-$t'),
        onPicked: (t) => setState(() => _tab = t),
      ),
      children: [
        if (free.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              _query.trim().isEmpty
                  ? l10n.pickRepairNone
                  : l10n.noMatchFor(_query.trim()),
              key: const Key('pick-repair-empty'),
            ),
          )
        else
          for (final o in free)
            PickTile(
              key: Key('pick-repair-${o.id}'),
              icon: SolarIconsOutline.sledgehammer,
              title: title(o),
              price: rupees(o.chargeBeforeDiscount),
              // Said before a second bill is built for it (R-147).
              subtitle: widget.kept.contains(o.id)
                  ? '${about(o)}\n${l10n.repairOnKeptBill}'
                  : about(o),
              actionLabel: isReady(o.status)
                  ? l10n.pickRepairHandOver
                  : l10n.pickRepairMakeReady,
              actionIcon: isReady(o.status)
                  ? SolarIconsOutline.checkCircle
                  : SolarIconsOutline.altArrowRight,
              onTap: () => Navigator.of(context).pop(o),
            ),
        if (blocked.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            l10n.pickRepairCannot,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const Divider(),
          for (final (o, why) in blocked)
            PickTile(
              key: Key('pick-repair-${o.id}'),
              icon: SolarIconsOutline.sledgehammer,
              title: title(o),
              subtitle: switch (why) {
                RepairBillBlock.onAnotherBill => l10n.repairScanOnBill(
                  o.orderNumber,
                ),
                RepairBillBlock.closed => l10n.repairScanClosed(o.orderNumber),
                RepairBillBlock.onThisBill =>
                  '${o.orderNumber} · ${l10n.alreadyOnBill}',
                RepairBillBlock.billWaiting =>
                  '${o.orderNumber} · ${l10n.repairOnWaitingBill}',
                RepairBillBlock.shopStock =>
                  '${o.orderNumber} · ${l10n.repairShopPhoneNoBill}',
              },
            ),
        ],
      ],
    );
  }
}

/// A picker sheet: its title, a search box, then the list — as tall as the
/// list needs and no taller, scrolling when it is long.
class _PickerFrame extends StatelessWidget {
  const _PickerFrame({
    required this.title,
    required this.searchKey,
    required this.searchHint,
    required this.onSearch,
    required this.children,
    this.filters,
    this.onScan,
    this.scanKey,
  });

  /// A scan button at the end of the search box, when given.
  final VoidCallback? onScan;
  final Key? scanKey;

  final String title;
  final Key searchKey;
  final String searchHint;
  final ValueChanged<String> onSearch;
  final List<Widget> children;

  /// Brands or categories, in one sideways row under the search box.
  final Widget? filters;

  @override
  Widget build(BuildContext context) => Padding(
    // Clear of the keyboard while searching.
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            textInputAction: TextInputAction.search,
            key: searchKey,
            onChanged: onSearch,
            decoration: InputDecoration(
              hintText: searchHint,
              prefixIcon: boxIcon(
                const Icon(SolarIconsOutline.magnifier, size: 20),
              ),
              suffixIcon: onScan == null
                  ? null
                  : boxIcon(
                      IconButton(
                        key: scanKey,
                        tooltip: context.l10n.tabScan,
                        icon: Icon(
                          ShopIcons.scan,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        onPressed: onScan,
                      ),
                    ),
            ),
          ),
        ),
        if (filters != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: filters,
          ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            // Clear of the phone's own bottom bar too.
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              16 + MediaQuery.paddingOf(context).bottom,
            ),
            children: children,
          ),
        ),
      ],
    ),
  );
}

/// THE PRODUCT PICKER
///
/// Only products with something on the shelf can be picked. The rest are
/// still SHOWN and labelled out of stock — the same rule as the handset
/// picker: a product that simply does not appear is one somebody adds a
/// second record for.
///
/// The quantity is asked for here (and can be changed on the line after, in
/// its editor), capped at what is on the shelf. The sale would refuse an
/// over-count at completion anyway, but finding that out after the customer
/// has been told a total is the wrong moment.
class _ProductPicker extends StatefulWidget {
  const _ProductPicker({this.onBill = const {}, this.onScan});

  /// How many of each product the bill already takes.
  final Map<String, int> onBill;

  /// The scan button at the end of the search box.
  final VoidCallback? onScan;

  @override
  State<_ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends State<_ProductPicker> {
  String _query = '';

  /// '' is every category.
  String _category = '';

  Map<String, int> get onBill => widget.onBill;

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductRepository>().products;
    final categories = groupsByCount([
      for (final p in products)
        if (p.isSellable && p.stockCount > 0) p.category,
    ]);
    final all = [
      for (final p in productsFound(products, _query))
        if ((_category.isEmpty || p.category.trim() == _category)) p,
    ];
    // "Left" is what is on the shelf less what this bill already takes.
    int left(Product p) => p.stockCount - (onBill[p.id] ?? 0);
    final available = [
      for (final p in sellableProducts(all))
        if (left(p) > 0) p,
    ];
    final rest = [
      for (final p in all)
        if (!p.isSellable || left(p) <= 0) p,
    ];

    return _PickerFrame(
      title: context.l10n.onTheShelf,
      searchKey: const Key('pick-product-search'),
      searchHint: context.l10n.searchProducts,
      onScan: widget.onScan,
      scanKey: const Key('pick-product-scan'),
      onSearch: (q) => setState(() => _query = q),
      filters: categories.length < 2
          ? null
          : ChoiceRow<String>(
              values: ['', ...categories],
              selected: _category,
              labelOf: (c) =>
                  c.isEmpty ? context.l10n.all : shopValue(context, c),
              keyOf: (c) => Key('pick-category-${c.isEmpty ? 'all' : c}'),
              onPicked: (c) => setState(() => _category = c),
            ),
      children: [
        if (available.isEmpty)
          Text(context.l10n.nothingInNewGoods)
        else
          for (final p in available)
            PickTile(
              key: Key('pick-product-${p.id}'),
              icon: SolarIconsOutline.boxMinimalistic,
              title: p.title,
              price: rupees(p.sellingPrice),
              subtitle: [
                context.l10n.leftCount(left(p)),
                if (p.category.isNotEmpty) shopValue(context, p.category),
              ].join(' · '),
              under: FitsLine.of(p, _query),
              onTap: () async {
                final quantity = await showInputSheet<int>(
                  context: context,
                  builder: (_) =>
                      _QuantityDialog(product: p, available: left(p)),
                );
                if (quantity == null || !context.mounted) return;
                Navigator.of(context).pop(
                  SaleItem(
                    description: p.title,
                    // Copied at bill time: a price corrected next week must
                    // not change a bill already given to a customer.
                    unitPrice: p.sellingPrice,
                    quantity: quantity,
                    source: LineSource.product,
                    recordId: p.id,
                    labelNumber: p.labelNumber,
                    // What a piece cost on the day, for the bill's profit
                    // (S12).
                    costPrice: p.costPrice,
                  ),
                );
              },
            ),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.tabOutOfStock,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const Divider(),
          for (final p in rest)
            PickTile(
              icon: SolarIconsOutline.boxMinimalistic,
              title: p.title,
              // Says why, rather than being absent.
              subtitle: p.isSellable
                  ? context.l10n.allOnThisBill
                  : context.l10n.noneOnTheShelf,
              under: FitsLine.of(p, _query),
            ),
        ],
      ],
    );
  }
}

class _QuantityDialog extends StatefulWidget {
  const _QuantityDialog({required this.product, required this.available});

  final Product product;

  /// On the shelf, less what this bill already takes.
  final int available;

  @override
  State<_QuantityDialog> createState() => _QuantityDialogState();
}

class _QuantityDialogState extends State<_QuantityDialog> {
  final _controller = TextEditingController(text: '1');

  /// Said under the box instead of quietly changing the number.
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InputSheet(
    title: Text(widget.product.title),
    content: BigBox(
      controller: _controller,
      child: TextField(
        textInputAction: TextInputAction.next,
        key: const Key('sale-product-quantity'),
        inputFormatters: wholeNumberInput(maxDigits: 4),
        controller: _controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          label: FieldLabel(context.l10n.howMany),
          helperText: context.l10n.onShelfCount(widget.available),
          errorText: _error,
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        onPressed: () {
          final asked = int.tryParse(_controller.text.trim()) ?? 0;
          // Said, not quietly changed: 9 asked with 5 on the shelf is a
          // question for the person at the counter.
          if (asked < 1) {
            setState(() => _error = context.l10n.quantityAtLeastOne);
            return;
          }
          if (asked > widget.available) {
            setState(
              () => _error = context.l10n.onlyLeftCount(widget.available),
            );
            return;
          }
          Navigator.of(context).pop(asked);
        },
        key: const Key('sale-quantity-add'),
        child: Text(context.l10n.add),
      ),
    ],
  );
}

class _LineTile extends StatelessWidget {
  const _LineTile({
    required this.item,
    required this.onRemove,
    required this.onEdit,
    this.belowCost,
    this.tooLow = false,
  });

  final SaleItem item;

  /// How far under its cost this line sells; null when it does not, or the
  /// person may not see cost.
  final num? belowCost;

  /// Sells under its cost, for a person who may not see cost: said with no
  /// amount (flow review 23).
  final bool tooLow;
  final VoidCallback onRemove;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final cut = item.gross - item.total;
    const small = TextStyle(fontSize: 12, color: AppTheme.textSecondary);
    const mark = BoxConstraints.tightFor(width: 40, height: 40);
    return InkWell(
      onTap: onEdit,
      child: Padding(
        // Clear of the card's edge (it sat on it on the phone).
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (item.imei != null && item.imei!.isNotEmpty)
                    Text('IMEI ${item.imei}', style: small),
                  Text(
                    '${rupees(item.unitPrice)} × ${item.effectiveQuantity}',
                    style: small,
                  ),
                  const SizedBox(height: 2),
                  _CutPrice(before: item.gross, now: item.total, cut: cut > 0),
                  // Priced under what it cost the shop (report 2 #25).
                  if (belowCost != null)
                    Text(
                      context.l10n.belowCost(rupees(belowCost)),
                      key: const Key('line-below-cost'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  // The same spot and look for people who may not see
                  // cost, with no amount (flow review 23).
                  else if (tooLow)
                    Text(
                      context.l10n.priceTooLowAskOwner,
                      key: const Key('line-too-low'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
            // One over the other, so the name has the width (owner,
            // 2026-12-23).
            Column(
              children: [
                IconButton(
                  tooltip: context.l10n.changePrice,
                  constraints: mark,
                  style: softIconLook(context),
                  padding: EdgeInsets.zero,
                  icon: const Icon(SolarIconsOutline.pen, size: 20),
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: context.l10n.removeLine,
                  constraints: mark,
                  style: softIconLook(context, danger: true),
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    SolarIconsOutline.trashBinMinimalistic,
                    size: 20,
                  ),
                  onPressed: onRemove,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A price; with a discount on, the one before it struck through first.
class _CutPrice extends StatelessWidget {
  const _CutPrice({required this.before, required this.now, required this.cut});

  final num before;
  final num now;
  final bool cut;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (cut)
        Text(
          rupees(before),
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
            decoration: TextDecoration.lineThrough,
          ),
        ),
      Text(
        rupees(now),
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    ],
  );
}

/// The last row of the items card: "Add discount", or the discount that is
/// on, tinted, with its amount and a ✕.
class _DiscountLine extends StatelessWidget {
  const _DiscountLine({
    super.key,
    required this.label,
    required this.onTap,
    this.amount,
    this.onRemove,
    this.removeKey,
    this.icon = SolarIconsOutline.tagPrice,
  });

  final IconData icon;

  final String label;
  final num? amount;
  final VoidCallback onTap;
  final VoidCallback? onRemove;
  final Key? removeKey;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final style = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: look.accentInk,
    );
    return Material(
      color: onRemove == null ? Colors.transparent : look.soft,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.only(left: 14, right: 4),
            child: Row(
              children: [
                Icon(icon, size: 20, color: look.accentInk),
                const SizedBox(width: 10),
                Expanded(child: Text(label, style: style)),
                if (amount case final a?) ...[
                  const SizedBox(width: 8),
                  Text('− ${rupees(a)}', style: style),
                ],
                if (onRemove != null)
                  IconButton(
                    key: removeKey,
                    tooltip: context.l10n.discountRemove,
                    style: softIconLook(context, danger: true),
                    icon: const Icon(SolarIconsOutline.closeCircle, size: 20),
                    onPressed: onRemove,
                  )
                else
                  // It opens the discounts: an arrow says so.
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(
                      SolarIconsOutline.altArrowRight,
                      size: 18,
                      color: look.accentInk,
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

/// One half of the items card's last row: Add discount, Exchange a phone.
class _HalfLine extends StatelessWidget {
  const _HalfLine({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 20, color: context.look.accentInk),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: context.look.accentInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Phone, Product, Other item: big tiles while the bill is empty, small
/// buttons under the items once it is not.
class _AddRow extends StatelessWidget {
  const _AddRow({required this.small, required this.tiles});

  final bool small;
  final List<ActionTile> tiles;

  @override
  Widget build(BuildContext context) {
    if (!small) return ActionTileRow(tiles: tiles);
    // Each button keeps its own icon, as on the big tiles (owner,
    // 2026-12-24: the small ones only had a plus). Four go two to a row,
    // so their words stay whole.
    Widget button(ActionTile t) => OutlinedButton(
      key: t.key,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      onPressed: t.onTap,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          spacing: 6,
          children: [
            Icon(t.icon, size: 18),
            Text(t.label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
    final perRow = tiles.length > 3 ? 2 : tiles.length;
    final rows = <List<ActionTile>>[
      for (var i = 0; i < tiles.length; i += perRow)
        tiles.sublist(i, i + perRow > tiles.length ? tiles.length : i + perRow),
    ];
    return Column(
      spacing: 8,
      children: [
        for (final row in rows)
          Row(
            spacing: 8,
            children: [
              for (final t in row) Expanded(child: button(t)),
              // A short last row keeps its buttons the same width.
              for (var k = row.length; k < perRow; k++)
                const Expanded(child: SizedBox()),
            ],
          ),
      ],
    );
  }
}

/// One line's price, discount and quantity, changed at the counter. A
/// handset is one of one, so it has no quantity box.
class _EditLineSheet extends StatefulWidget {
  const _EditLineSheet({required this.item, this.maxQuantity});

  final SaleItem item;

  /// The most a product line can take: what is on the shelf for it. Null:
  /// no shelf to count (a typed item).
  final int? maxQuantity;

  @override
  State<_EditLineSheet> createState() => _EditLineSheetState();
}

class _EditLineSheetState extends State<_EditLineSheet> {
  late final _price = MoneyBoxController(
    text: formatIndianNumber(widget.item.unitPrice),
  );
  late final _discount = MoneyBoxController(
    text: widget.item.discount > 0
        ? formatIndianNumber(widget.item.discount)
        : '',
  );
  late final _quantity = TextEditingController(
    text: '${widget.item.effectiveQuantity}',
  );

  /// Why the price came down or a discount went on (owner, 2026-12-24),
  /// as the bill-wide discount asks.
  late final _why = TextEditingController(text: widget.item.discountReason);
  String? _priceError;
  String? _discountError;
  String? _qtyError;
  String? _whyError;

  bool get _hasQuantity =>
      widget.item.source != LineSource.secondHand && !widget.item.isRepair;

  @override
  void dispose() {
    _price.dispose();
    _discount.dispose();
    _quantity.dispose();
    _why.dispose();
    super.dispose();
  }

  /// The price was lowered or a discount was put on: a reason is asked.
  bool _needsWhy(num price, num discount) =>
      price < widget.item.unitPrice ||
      (discount > 0 && discount != widget.item.discount);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final qty = _hasQuantity
        ? int.tryParse(_quantity.text.trim()) ?? 0
        : widget.item.effectiveQuantity;
    final price = asAmount(_price.text);
    final discount = asAmount(_discount.text);
    final total = price * qty - discount;
    return InputSheet(
      title: Text(widget.item.description),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          // With the spacing: the name of the line stands clear of the box.
          const SizedBox.shrink(),
          BigBox(
            controller: _price,
            child: TextField(
              key: const Key('line-edit-price'),
              controller: _price,
              keyboardType: moneyKeyboard,
              inputFormatters: commaMoneyInput(),
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() => _priceError = null),
              decoration: InputDecoration(
                label: FieldLabel(l10n.priceEach, required: true),
                prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                errorText: _priceError,
              ),
            ),
          ),
          if (_hasQuantity)
            BigBox(
              controller: _quantity,
              child: TextField(
                key: const Key('line-edit-quantity'),
                controller: _quantity,
                keyboardType: TextInputType.number,
                inputFormatters: wholeNumberInput(maxDigits: 4),
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() => _qtyError = null),
                decoration: InputDecoration(
                  label: FieldLabel(l10n.quantity),
                  helperText: widget.maxQuantity == null
                      ? null
                      : l10n.onShelfCount(widget.maxQuantity!),
                  errorText: _qtyError,
                ),
              ),
            ),
          if (canDo(context, Perm.billDiscount))
            BigBox(
              controller: _discount,
              child: TextField(
                key: const Key('line-edit-discount'),
                controller: _discount,
                keyboardType: moneyKeyboard,
                inputFormatters: commaMoneyInput(),
                onChanged: (_) => setState(() => _discountError = null),
                decoration: InputDecoration(
                  label: FieldLabel(l10n.discount),
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                  errorText: _discountError,
                ),
              ),
            ),
          if (_needsWhy(price, discount) || _why.text.trim().isNotEmpty) ...[
            BigBox(
              controller: _why,
              child: TextField(
                key: const Key('line-edit-why'),
                controller: _why,
                onChanged: (_) {
                  if (_whyError != null) setState(() => _whyError = null);
                },
                decoration: InputDecoration(
                  label: FieldLabel(l10n.billDiscountWhy, required: true),
                  errorText: _whyError,
                ),
              ),
            ),
            PickRow(
              keyPrefix: 'line-edit-why',
              typed: _why.text,
              values: [
                l10n.reasonRegularCustomer,
                l10n.reasonBargained,
                l10n.reasonRoundOff,
              ],
              onPicked: (v) => setState(() {
                _why.text = v;
                _whyError = null;
              }),
            ),
          ],
          Text(
            l10n.lineTotalIs(rupees(total < 0 ? 0 : total)),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('line-edit-save'),
          onPressed: () {
            final most = widget.maxQuantity;
            setState(() {
              _priceError = price <= 0 ? l10n.priceNeeded : null;
              _qtyError = qty < 1
                  ? l10n.quantityAtLeastOne
                  : most != null && qty > most
                  ? l10n.onlyLeftCount(most < 0 ? 0 : most)
                  : null;
              _discountError = discount > price * qty
                  ? ruleText(
                      context,
                      'The discount cannot be more than the line',
                    )
                  : null;
              _whyError = _needsWhy(price, discount) && _why.text.trim().isEmpty
                  ? l10n.billDiscountNeedWhy
                  : null;
            });
            if (_priceError != null ||
                _discountError != null ||
                _qtyError != null ||
                _whyError != null) {
              return;
            }
            Navigator.of(context).pop(
              widget.item.copyWith(
                unitPrice: price,
                discount: discount,
                quantity: _hasQuantity ? qty : null,
                discountReason: _why.text.trim(),
              ),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _ManualLineDialog extends StatefulWidget {
  const _ManualLineDialog();

  @override
  State<_ManualLineDialog> createState() => _ManualLineDialogState();
}

class _ManualLineDialogState extends State<_ManualLineDialog> {
  final _description = TextEditingController();
  final _price = MoneyBoxController();
  final _quantity = TextEditingController(text: '1');

  /// A quantity of 0 is said, not quietly turned into 1.
  String? _qtyError;
  final _discount = MoneyBoxController();
  String? _discountError;

  /// What it is and its price are needed here, where they can be typed: a
  /// line with neither was refused only at Complete, where it cannot be
  /// changed, and an empty price made a ₹0 bill (B-8).
  String? _descError;
  String? _priceError;

  @override
  void dispose() {
    for (final c in [_description, _price, _quantity, _discount]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InputSheet(
    title: Text(context.l10n.addALine),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        // Room between the boxes: labels were struck through by the box
        // above.
        spacing: 14,
        children: [
          const SizedBox(height: 4),
          BigBox(
            controller: _description,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: const Key('line-description'),
              controller: _description,
              onChanged: (_) {
                if (_descError != null) setState(() => _descError = null);
              },
              decoration: InputDecoration(
                label: FieldLabel(context.l10n.whatItIsLine, required: true),
                errorText: _descError,
              ),
            ),
          ),
          BigBox(
            controller: _price,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: const Key('line-price'),
              inputFormatters: commaMoneyInput(),
              controller: _price,
              keyboardType: moneyKeyboard,
              onChanged: (_) {
                if (_priceError != null) setState(() => _priceError = null);
              },
              decoration: InputDecoration(
                label: FieldLabel(context.l10n.priceLabel, required: true),
                prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                errorText: _priceError,
              ),
            ),
          ),
          BigBox(
            controller: _quantity,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: const Key('line-quantity'),
              inputFormatters: wholeNumberInput(
                maxDigits: 4,
                onRefused: () =>
                    setState(() => _qtyError = context.l10n.wholeNumbersOnly),
              ),
              controller: _quantity,
              keyboardType: TextInputType.number,
              // "Whole numbers only" stays until the box is emptied, so 1.5
              // cannot quietly become 15; anything else goes on the next key.
              onChanged: (v) {
                if (_qtyError != null &&
                    (_qtyError != context.l10n.wholeNumbersOnly || v.isEmpty)) {
                  setState(() => _qtyError = null);
                }
              },
              decoration: InputDecoration(
                label: FieldLabel(context.l10n.quantity),
                errorText: _qtyError,
              ),
            ),
          ),
          if (canDo(context, Perm.billDiscount))
            BigBox(
              controller: _discount,
              child: TextField(
                textInputAction: TextInputAction.next,
                key: const Key('line-discount'),
                inputFormatters: commaMoneyInput(),
                controller: _discount,
                keyboardType: moneyKeyboard,
                onChanged: (_) {
                  if (_discountError != null) {
                    setState(() => _discountError = null);
                  }
                },
                decoration: InputDecoration(
                  label: FieldLabel(context.l10n.discount),
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                  errorText: _discountError,
                ),
              ),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        onPressed: () {
          final quantity = int.tryParse(_quantity.text.trim()) ?? 0;
          final named = _description.text.trim().isNotEmpty;
          final priced = asAmount(_price.text) > 0;
          if (!named || !priced) {
            setState(() {
              _descError = named
                  ? null
                  : ruleText(context, 'A line needs saying what it is');
              _priceError = priced ? null : context.l10n.priceNeeded;
            });
            return;
          }
          if (quantity < 1) {
            setState(() => _qtyError = context.l10n.quantityAtLeastOne);
            return;
          }
          // Never changed quietly: 500 typed for 50 gave the item away.
          final discount = asAmount(_discount.text);
          if (discount > asAmount(_price.text) * quantity) {
            setState(
              () => _discountError = ruleText(
                context,
                'The discount cannot be more than the line',
              ),
            );
            return;
          }
          Navigator.of(context).pop(
            SaleItem(
              description: _description.text.trim(),
              unitPrice: asAmount(_price.text),
              quantity: quantity,
              discount: asAmount(_discount.text),
            ),
          );
        },
        child: Text(context.l10n.add),
      ),
    ],
  );
}

class _Section extends StatelessWidget {
  const _Section(
    this.title,
    this.children, {
    this.required = false,
    this.trailing,
  });

  /// A few quiet words at the heading's end: how many items.
  final String? trailing;

  /// No name: the fields carry their own (the boards have no heading
  /// over them).
  final String? title;
  final List<Widget> children;
  final bool required;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (title case final t?)
        Row(
          children: [
            Expanded(child: FormSection(t, required: required)),
            if (trailing case final words?)
              Text(
                words,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
          ],
        )
      else
        const SizedBox(height: 8),
      ...children,
    ],
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.bold = false, super.key});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)
        : const TextStyle(fontSize: 12, color: AppTheme.textSecondary);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}

/// The bill line for a second-hand handset, at its asking price. One place,
/// so a line added from the stock picker and one started from the handset's
/// own page are the same line.
SaleItem handsetLine(SecondHandDevice d) => SaleItem(
  description: d.title,
  unitPrice: d.askingPrice,
  source: LineSource.secondHand,
  recordId: d.id,
  imei: d.imei,
  labelNumber: d.labelNumber,
);
