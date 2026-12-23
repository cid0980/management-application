import '../../../data/settings_repository.dart';
import '../../../domain/sales/card_charge.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../widgets/card_charge_text.dart';

import 'package:solar_icons/solar_icons.dart';

import '../../widgets/busy_button.dart';

import 'package:flutter/material.dart';

import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/customer_repository.dart';
import '../../../data/last_payment_method.dart';
import '../../../data/offline_write.dart';
import '../../../data/service_repository.dart';
import '../../../domain/customers/customer.dart';
import '../../../domain/customers/wallet.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/checkup/checkup_code.dart';
import '../../../domain/service/checklist.dart';
import '../../widgets/checkup_scan.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/value_labels.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/form_jump.dart';
import '../../widgets/discard_guard.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/discount_sheet.dart';
import '../../widgets/input_sheet.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/margins.dart';
import 'service_detail_screen.dart' show OutsidePersonRow;
import '../../widgets/bar_safe_area.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/usual_price.dart';

/// Opens the hand-over page for [orderId] over the whole app.
///
/// Answers true when the phone was handed back.
Future<bool> openHandOver(BuildContext context, String orderId) async {
  final repo = context.read<ServiceRepository>();
  final done = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider<ServiceRepository>.value(
        value: repo,
        child: HandOverPage(orderId: orderId),
      ),
    ),
  );
  return done == true;
}

/// HANDING THE PHONE BACK — ITS OWN PAGE
///
/// The checklist used to sit at the very bottom of the repair page, under
/// the money and the dates, where nobody found it; "Hand the phone back"
/// then refused with a list of what was unticked. Now the button opens this
/// page, which is the whole hand-over in the order it happens at the
/// counter:
///
/// 1. **Check the phone** — every pre-delivery check, big rows, a count.
/// 2. **What they pay** — the price (the estimate filled in), the advance
///    already taken, and what is left to collect.
/// 3. **How they paid** — Cash, UPI or card, when anything is left to pay.
///
/// One button at the bottom. Pressed with something missed, it scrolls to
/// the first unticked check (or the price) and marks it red, rather than
/// refusing from a distance.
class HandOverPage extends StatefulWidget {
  const HandOverPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<HandOverPage> createState() => _HandOverPageState();
}

class _HandOverPageState extends State<HandOverPage>
    with DiscardGuard<HandOverPage> {
  // The ticks save as they are tapped; the price and how it was paid do not,
  // so Back asks before losing them (like report 2 #8).
  @override
  String formState() =>
      '${_price.text}|$_method|$_changeMethod|${_raw.text}|${_outside.text}|'
      '$_outsideBy|$_credit|${_paidNow.text}|$_discount|$_discountReason|'
      '${_wallet.text}|${_splitCash.text}';

  late final TextEditingController _price;
  late final TextEditingController _raw;
  late final TextEditingController _outside;

  /// Who did the outside work, picked beside its cost.
  String _outsideBy = '';

  /// The outside cost is less than the outside person was already paid.
  String? _outsideError;

  /// The "Keep as usual price" tick: null until touched.
  bool? _keepUsual;

  /// What they pay now when part is left due (blank = nothing now).
  final _paidNow = TextEditingController();

  /// Paid in two ways (Split): the cash part; the rest is UPI.
  final _splitCash = TextEditingController();
  bool _splitError = false;

  /// Part (or none) of the balance is left on their account.
  bool _credit = false;
  bool _paidTooMuch = false;

  /// How the balance is paid: where this phone's counter last took a
  /// repair's money, not always Cash.
  String _method = LastPaymentMethod.of(LastPaymentMethod.repairPay);

  /// How the change went back (report 2, #2): asked, Cash first.
  String _changeMethod = 'Cash';

  /// Paid by card: which card, for the card charge (owner, 2026-12-22).
  String _cardKind = 'Debit';

  /// The shop's settings, or null where there are none (some tests).
  ShopSettings? get _shop {
    try {
      return context.read<SettingsRepository>().settings;
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// The card charge rate for what is paid now: only by card.
  num get _cardPct => _method == 'Card' ? _shop?.cardPct(_cardKind) ?? 0 : 0;

  /// The checkup scanned off the phone: it ticks the lines it answers. The
  /// ticks are saved like any other; this is only to say what it found.
  PhoneCheckup? _checkup;

  HandOverFinding? _finding(ChecklistEntry line) => switch (_checkup) {
    final checkup? => handOverFinding(
      checkup,
      handOverTestFor(line.item, _shop?.checklistTests ?? const {}),
    ),
    null => null,
  };

  Future<void> _scanCheckup(
    ServiceOrder order,
    List<ChecklistEntry> entries,
  ) async {
    final repo = context.read<ServiceRepository>();
    final checkup = await scanCheckup(
      context,
      brand: order.brand,
      model: order.model,
    );
    if (checkup == null || !mounted) return;
    setState(() => _checkup = checkup);
    // Only ever ticks: a line a person ticked stays, whatever it found, and
    // the finding is said under it.
    for (final e in entries) {
      if (_finding(e)?.passed != true) continue;
      if (repo.byId(order.id)?.checklist[e.key] == true) continue;
      await repo.setCheck(order.id, e.key, ticked: true);
      if (!mounted) return;
    }
  }

  bool _showMissing = false;
  bool _priceMissing = false;

  /// Taken off the charge, with why (owner, 2026-12-17). The price box is
  /// the charge before it; what is charged is the two together.
  num _discount = 0;
  String _discountReason = '';

  /// The price was lowered below the discount after it was given.
  bool _discountTooMuch = false;

  /// Paid from the customer's wallet, as on a sale (owner, 2026-12-17).
  final _wallet = TextEditingController();
  String? _walletError;
  bool _busy = false;

  /// Whether this person sees costs; read while building (it watches).
  bool _margins = true;

  @override
  void initState() {
    super.initState();
    final order = context.read<ServiceRepository>().byId(widget.orderId);
    // The charge before any discount: what was charged and what came off.
    _discount = order?.discount ?? 0;
    _discountReason = order?.discountReason ?? '';
    final p = (order?.finalPrice ?? order?.estimatedPrice ?? 0) + _discount;
    // A charge below zero (set before the rule existed) is not offered.
    _price = TextEditingController(text: p <= 0 ? '' : '$p');
    // What the job cost beyond stock parts: filled in right here, where the
    // charge is, instead of in the edit form.
    _raw = TextEditingController(
      text: (order?.rawMaterialCost ?? 0) <= 0
          ? ''
          : '${order!.rawMaterialCost}',
    );
    _outside = TextEditingController(
      text: (order?.outsideLabourCost ?? 0) <= 0
          ? ''
          : '${order!.outsideLabourCost}',
    );
    _outsideBy = order?.outsideLabourBy ?? '';
  }

  @override
  void dispose() {
    _price.dispose();
    _raw.dispose();
    _outside.dispose();
    _paidNow.dispose();
    _splitCash.dispose();
    _wallet.dispose();
    super.dispose();
  }

  /// The customer in the book this job belongs to, for their wallet: by the
  /// record it was filed under, else by the number.
  Customer? _customerOf(ServiceOrder order) {
    try {
      final book = context.read<CustomerRepository>();
      final id = order.customerId ?? '';
      return (id.isEmpty ? null : book.byId(id)) ??
          book.byPhone(order.customerPhone);
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// Who is handing it over, kept with the discount.
  String _me() {
    try {
      return context.read<AuthState>().user?.label ?? '';
    } on ProviderNotFoundException {
      return '';
    }
  }

  Future<void> _askDiscount(num charge) async {
    final title = context.l10n.handOverDiscountTitle;
    final picked = await showInputSheet<(num, String)>(
      context: context,
      builder: (_) => DiscountSheet(max: charge, title: title),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _discount = picked.$1;
      _discountReason = picked.$2;
      _discountTooMuch = false;
    });
  }

  /// "6 passed", "1 not working", "6 to check by hand".
  List<String> _checkupCounts(List<ChecklistEntry> entries) {
    if (_checkup == null) return const [];
    final found = [for (final e in entries) _finding(e)];
    final passed = found.where((f) => f?.passed == true).length;
    final broken = found.where((f) => f?.broken.isNotEmpty == true).length;
    final hand = entries.length - passed - broken;
    return [
      context.l10n.ckPassed(passed),
      if (broken > 0) context.l10n.notWorkingCount(broken),
      if (hand > 0) context.l10n.ckByHandCount(hand),
    ];
  }

  /// What the wallet may pay: nothing on a phone already handed back once,
  /// or with no customer in the book holding credit.
  num _walletBalance(ServiceOrder order) {
    if (order.isShopStock || order.completedAt != null) return 0;
    return _customerOf(order)?.walletBalance ?? 0;
  }

  Future<void> _handOver(
    ServiceOrder order,
    List<ChecklistEntry> entries,
  ) async {
    final repo = context.read<ServiceRepository>();
    final navigator = Navigator.of(context);
    final margins = _margins;
    final unticked = [
      for (final e in entries)
        if (order.checklist[e.key] != true) e,
    ];
    final priceText = _price.text.trim();
    // The shop's own phone: checks only, nothing is charged.
    final stock = order.isShopStock;
    setState(() {
      _showMissing = unticked.isNotEmpty;
      _priceMissing = !stock && priceText.isEmpty;
    });
    if (unticked.isNotEmpty) {
      await jumpToFirstError(context, [
        for (final e in unticked) Key('handover-${e.key}'),
      ]);
      return;
    }
    if (!stock && priceText.isEmpty) {
      await jumpToFirstError(context, const [Key('handover-price')]);
      return;
    }
    final charge = asAmount(priceText);
    // A discount bigger than the charge, after the charge was lowered.
    if (!stock && _discount > charge) {
      setState(() => _discountTooMuch = true);
      await jumpToFirstError(context, const [Key('handover-discount-line')]);
      return;
    }
    final discount = stock ? 0 : _discount;
    final price = roundMoney(charge - discount);
    final owedBefore = (price - order.advancePaid) < 0
        ? 0
        : price - order.advancePaid;
    // Part paid from the customer's wallet, never more than it holds or than
    // is owed.
    final balance = _walletBalance(order);
    final customer = balance > 0 ? _customerOf(order) : null;
    final num fromWallet = balance > 0 && owedBefore > 0
        ? asAmount(_wallet.text)
        : 0;
    final walletProblem = _walletProblem(fromWallet, balance, owedBefore);
    if (walletProblem != null) {
      setState(() => _walletError = walletProblem);
      await jumpToFirstError(context, const [Key('handover-wallet')]);
      return;
    }
    // What they pay of the balance now; the rest, if any, stays due.
    final owed = roundMoney(owedBefore - fromWallet);
    final num? paidNow = _credit && owed > 0 ? asAmount(_paidNow.text) : null;
    if (paidNow != null && paidNow > owed) {
      setState(() => _paidTooMuch = true);
      await jumpToFirstError(context, const [Key('handover-paid-now')]);
      return;
    }
    // Paid in two ways: the cash part must leave something for UPI.
    final splitting = !stock && _method == 'Split' && (paidNow ?? owed) > 0;
    final num splitCash = splitting ? asAmount(_splitCash.text) : 0;
    if (splitting &&
        pickupSplitParts(paidNow: paidNow ?? owed, cash: splitCash).isEmpty) {
      setState(() => _splitError = true);
      await jumpToFirstError(context, const [Key('handover-split-cash')]);
      return;
    }
    // Not less than the outside person was already paid, asked before
    // anything is written (as the Costs sheet does).
    if (!stock && margins && asAmount(_outside.text) < order.outsideLabourPaid) {
      setState(
        () => _outsideError = ruleText(
          context,
          outsideCostBelowPaid(order.outsideLabourPaid),
        ),
      );
      await jumpToFirstError(context, const [Key('handover-outside')]);
      return;
    }
    final who = _me();
    final settings = settingsOrNull(context);
    final customers = fromWallet > 0
        ? context.read<CustomerRepository>()
        : null;
    setState(() => _busy = true);
    final result = await guardSave(context, () async {
      // Known to be offline: what must wait for internet is refused here,
      // before the price and the costs are written, so nothing is left
      // half-saved. Part paid now, the rest left due, goes through.
      if (ShopOnline.isOffline) {
        if (fromWallet > 0) {
          throw kWalletRefusalMessages[WalletRefusal.needsInternet]!;
        }
        if (!stock &&
            handOverClears(
              order.copyWith(finalPrice: price),
              paidNow,
              wallet: fromWallet,
            )) {
          throw const NeedsInternet(kNeedsInternetClosingPayment);
        }
      }
      // The price is not written here any more: it goes with the hand-over
      // (complete), in one write with the discount. Written first, a later
      // step that failed left the lower price with no discount, and the
      // discount could be given twice.
      // Only the people who see costs are shown (and so change) them.
      if (!stock && margins) {
        final raw = asAmount(_raw.text);
        final outside = asAmount(_outside.text);
        final byChanged = _outsideBy.trim() != order.outsideLabourBy;
        if (raw != order.rawMaterialCost ||
            outside != order.outsideLabourCost ||
            byChanged) {
          await repo.setCosts(
            order.id,
            // Only what was changed here: the other cost stays as the job
            // has it now, not as this page last saw it.
            rawMaterial: raw != order.rawMaterialCost ? raw : null,
            outsideLabour: outside != order.outsideLabourCost ? outside : null,
            // Only sent when it changed, as before for the two amounts.
            outsideBy: byChanged ? _outsideBy.trim() : null,
          );
        }
      }
      // The wallet first, as a sale does: it can refuse, and then nothing
      // is handed back. If the hand-over does not go through after it, the
      // amount is put back.
      if (fromWallet > 0) {
        final moved = await customers!.moveWallet(
          customer!.id,
          WalletMove(
            kind: WalletMoveKind.debit,
            amount: fromWallet,
            reason: 'Against this repair',
            reference: order.id,
            by: who,
          ),
        );
        if (!moved.allowed) throw moved.refusalMessage!;
      }
      Future<void> putBack() async {
        if (fromWallet <= 0) return;
        await customers!.moveWallet(
          customer!.id,
          WalletMove(
            kind: WalletMoveKind.credit,
            amount: fromWallet,
            reason: 'Repair not handed back, wallet amount put back',
            reference: order.id,
            by: who,
          ),
        );
      }

      try {
        final check = await repo.complete(
          order.id,
          finalPrice: stock ? null : price,
          method: _method,
          changeMethod: _changeMethod,
          paidNow: paidNow,
          walletUsed: fromWallet,
          discount: discount,
          discountReason: discount > 0 ? _discountReason : '',
          discountBy: discount > 0 ? who : '',
          cardKind: _cardKind,
          cardChargePct: stock ? 0 : _cardPct,
          splitCash: splitCash,
        );
        if (!check.allowed) await putBack();
        return check;
      } catch (_) {
        await putBack();
        rethrow;
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (result != null && result.allowed) {
      // A split is not remembered: the next payment starts on one way.
      if (!stock && owed > 0 && (paidNow ?? owed) > 0 && _method != 'Split') {
        LastPaymentMethod.remember(
          LastPaymentMethod.repairPay,
          _method,
        ).ignore();
      }
      // The outside person's usual price for this problem, when the tick
      // says so; nothing waits on it.
      if (!stock && margins) {
        keepUsualPriceIfTicked(
          settings,
          person: _outsideBy,
          problems: order.complaints,
          price: asAmount(_outside.text),
          keep: _keepUsual,
        ).ignore();
      }
      navigator.pop(true);
    }
  }

  /// Why [fromWallet] cannot be taken, or null when it can.
  String? _walletProblem(num fromWallet, num balance, num owed) {
    final l10n = context.l10n;
    if (fromWallet > balance) {
      return l10n.walletHoldsOnly(formatIndianNumber(balance));
    }
    if (fromWallet > owed) return l10n.handOverWalletTooMuch(rupees(owed));
    return null;
  }

  @override
  Widget build(BuildContext context) {
    _margins = canSeeMargins(context);
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final repo = context.watch<ServiceRepository>();
    final order = repo.byId(widget.orderId);
    final entries = checklistEntries(repo.checklistItems);

    if (order == null) {
      return Scaffold(appBar: AppBar(title: Text(l10n.handThePhoneBack)));
    }
    final ticked = entries.where((e) => order.checklist[e.key] == true).length;
    final allTicked = ticked == entries.length;
    final charge = asAmount(_price.text);
    // What is charged: the charge less the discount.
    final price = charge - _discount < 0 ? 0 : roundMoney(charge - _discount);
    final owedBefore = (price - order.advancePaid) < 0
        ? 0
        : price - order.advancePaid;
    final walletBalance = _walletBalance(order);
    final num fromWallet = walletBalance > 0 && owedBefore > 0
        ? asAmount(_wallet.text)
        : 0;
    final walletError =
        _walletError ?? _walletProblem(fromWallet, walletBalance, owedBefore);
    final toCollect = owedBefore - fromWallet < 0
        ? 0
        : roundMoney(owedBefore - fromWallet);
    // Part (or none) paid now: what is left stays due on their account.
    final paidNowValue = _credit && toCollect > 0
        ? asAmount(_paidNow.text)
        : toCollect;
    final leftDue = toCollect > paidNowValue ? toCollect - paidNowValue : 0;
    // More was taken in advance than the charge: the difference goes back.
    final giveBack = order.advancePaid > price ? order.advancePaid - price : 0;
    final error = theme.colorScheme.error;

    Widget step(int n, String title, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: theme.colorScheme.primary,
            child: Text(
              '$n',
              style: TextStyle(
                color: theme.colorScheme.onPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
          ?trailing,
        ],
      ),
    );

    final wholeForm = Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('form-close'),
          icon: const Icon(SolarIconsOutline.arrowLeft),
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: closeForm,
        ),
        title: Text(l10n.handThePhoneBack),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Which phone, and whose.
          Card(
            child: ListTile(
              leading: const Icon(SolarIconsOutline.smartphone),
              title: Text(
                order.device.isEmpty ? order.orderNumber : order.device,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                [
                  order.orderNumber,
                  if (order.customerName.isNotEmpty) order.customerName,
                  if (order.customerPhone.isNotEmpty) order.customerPhone,
                ].join(' · '),
              ),
            ),
          ),

          step(
            1,
            l10n.handOverCheck,
            trailing: Text(
              l10n.checksTicked(ticked, entries.length),
              key: const Key('handover-count'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: allTicked ? context.shopColors.good : null,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (entries.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: LinearProgressIndicator(
                value: ticked / entries.length,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          if (entries.isNotEmpty) ...[
            const SizedBox(height: 10),
            CheckupCard(
              checkup: _checkup,
              counts: _checkupCounts(entries),
              onScan: () => _scanCheckup(order, entries),
            ),
          ],
          if (entries.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: BoxAction(
                key: const Key('handover-tick-all'),
                // One press ticks every check that is still open; when all
                // are ticked, the same press clears them again.
                onPressed: () async {
                  for (final e in entries) {
                    final isTicked = order.checklist[e.key] == true;
                    if (isTicked == allTicked) {
                      await repo.setCheck(order.id, e.key, ticked: !allTicked);
                    }
                  }
                },
                label: allTicked ? l10n.importUntickAll : l10n.importTickAll,
              ),
            ),
          const SizedBox(height: 6),
          if (entries.isEmpty)
            Text(l10n.noChecklistConfigured, style: theme.textTheme.bodySmall)
          else
            Card(
              child: Column(
                children: [
                  for (final e in entries)
                    _CheckRow(
                      key: Key('handover-${e.key}'),
                      label: shopValue(context, e.item),
                      ticked: order.checklist[e.key] == true,
                      missing: _showMissing && order.checklist[e.key] != true,
                      finding: _finding(e),
                      onChanged: (v) =>
                          repo.setCheck(order.id, e.key, ticked: v),
                    ),
                ],
              ),
            ),
          if (_showMissing && !allTicked)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(
                l10n.handOverChecksLeft(entries.length - ticked),
                style: TextStyle(color: error, fontWeight: FontWeight.w600),
              ),
            ),

          if (!order.isShopStock) ...[
            step(2, l10n.handOverPay),
            // No internet: say beforehand what will and will not go through,
            // rather than at the last tap.
            if (order.completedAt == null)
              ValueListenableBuilder<bool>(
                valueListenable: ShopOnline.offline,
                builder: (context, offline, _) => !offline
                    ? const SizedBox.shrink()
                    : Padding(
                        key: const Key('handover-offline'),
                        padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              SolarIconsOutline.cloudCross,
                              size: 20,
                              color: error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.repairsHandOverOffline,
                                style: TextStyle(
                                  color: error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            TextField(
              textInputAction: TextInputAction.next,
              key: const Key('handover-price'),
              controller: _price,
              keyboardType: moneyKeyboard,
              inputFormatters: moneyInput(),
              style: theme.textTheme.headlineSmall,
              onChanged: (_) => setState(() {
                _priceMissing = false;
                _discountTooMuch = false;
              }),
              decoration: InputDecoration(
                label: FieldLabel(
                  _discount > 0 ? l10n.chargeBeforeDiscount : l10n.finalPrice,
                  required: true,
                ),
                prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                helperText: l10n.zeroIsAllowed,
                errorText: _priceMissing ? l10n.handOverNeedPrice : null,
              ),
            ),
            const SizedBox(height: 8),
            // A discount on the charge, with why, as on a sale's bill.
            if (_discount > 0) ...[
              Row(
                key: const Key('handover-discount-line'),
                children: [
                  Expanded(
                    child: Text(
                      l10n.handOverDiscountLine(
                        rupees(_discount),
                        _discountReason,
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _discountTooMuch ? error : null,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('handover-discount-remove'),
                    tooltip: l10n.handOverDiscountRemove,
                    icon: const Icon(SolarIconsOutline.closeCircle),
                    onPressed: () => setState(() {
                      _discount = 0;
                      _discountReason = '';
                      _discountTooMuch = false;
                    }),
                  ),
                ],
              ),
              if (_discountTooMuch)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l10n.handOverDiscountTooMuch,
                    style: TextStyle(color: error, fontWeight: FontWeight.w600),
                  ),
                ),
            ] else if (charge > 0)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: NewChip(
                  key: const Key('handover-discount'),
                  icon: SolarIconsOutline.tagPrice,
                  label: l10n.handOverDiscount,
                  onPressed: () => _askDiscount(charge),
                ),
              ),
            const SizedBox(height: 8),
            // What it cost the shop, here beside what is charged: the owner
            // sees the profit as the two numbers are typed.
            if (_margins) ...[
              const SizedBox(height: 4),
              Text(l10n.handOverCostsHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              TextField(
                key: const Key('handover-raw'),
                controller: _raw,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.rawMaterial,
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('handover-outside'),
                controller: _outside,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                onChanged: (_) => setState(() => _outsideError = null),
                decoration: InputDecoration(
                  labelText: l10n.outsideLabour,
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                  errorText: _outsideError,
                  errorMaxLines: 2,
                ),
              ),
              const SizedBox(height: 8),
              OutsidePersonRow(
                value: _outsideBy,
                onChanged: (v) => setState(() {
                  _outsideBy = v;
                  fillUsualPrice(
                    context,
                    person: v,
                    problems: order.complaints,
                    cost: _outside,
                  );
                }),
              ),
              UsualPriceBox(
                person: _outsideBy,
                problems: order.complaints,
                cost: _outside.text,
                keep: _keepUsual,
                onKeepChanged: (v) => setState(() => _keepUsual = v),
                onUse: (v) =>
                    setState(() => _outside.text = formatMoneyInput(v)),
              ),
              const SizedBox(height: 8),
              _MoneyLine(
                l10n.profitMade,
                rupees(
                  price -
                      asAmount(_raw.text) -
                      asAmount(_outside.text) -
                      order.partsCost,
                ),
                key: const Key('handover-profit'),
                bold: true,
              ),
              const SizedBox(height: 8),
            ],
            if (_discount > 0)
              _MoneyLine(
                l10n.repairDiscount,
                '- ${rupees(_discount)}',
                key: const Key('handover-discount-money'),
              ),
            if (order.advancePaid > 0)
              _MoneyLine(l10n.advancePaid, '- ${rupees(order.advancePaid)}'),
            // Part paid from their wallet, as on a sale: shown only when the
            // customer has credit and something is owed.
            if (walletBalance > 0 && owedBefore > 0) ...[
              const SizedBox(height: 6),
              TextField(
                key: const Key('handover-wallet'),
                controller: _wallet,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                onChanged: (_) => setState(() => _walletError = null),
                decoration: InputDecoration(
                  labelText: l10n.ofWhichFromWallet,
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                  helperText: l10n.walletCovers(
                    formatIndianNumber(walletBalance),
                    formatIndianNumber(
                      walletCoverage(walletBalance, owedBefore),
                    ),
                  ),
                  errorText: walletError,
                ),
              ),
              const SizedBox(height: 6),
            ],
            if (fromWallet > 0 && walletError == null)
              _MoneyLine(
                l10n.paidFromWallet,
                '- ${rupees(fromWallet)}',
                key: const Key('handover-wallet-money'),
              ),
            if (giveBack > 0)
              _MoneyLine(
                l10n.changeGiveBack,
                rupees(giveBack),
                key: const Key('handover-give-back'),
                bold: true,
              )
            else
              _MoneyLine(
                l10n.handOverToCollect,
                rupees(toCollect),
                key: const Key('handover-to-collect'),
                bold: true,
              ),

            // Change to hand back: asked how, as Cancel does (report 2, #2).
            if (giveBack > 0) ...[
              step(3, l10n.changeHowGiven),
              ChoiceRow<String>(
                key: const Key('handover-change-method'),
                values: const ['Cash', 'UPI', 'Card'],
                selected: _changeMethod,
                labelOf: (m) => shopValue(context, m),
                keyOf: (m) => Key('handover-change-$m'),
                onPicked: (m) => setState(() => _changeMethod = m),
              ),
            ],
            // A shop gives credit: the customer may take the phone and pay
            // part now and the rest later. It stays on their account, on
            // Due payments and Home, until it is collected.
            if (toCollect > 0) ...[
              const SizedBox(height: 8),
              ChoiceRow<bool>(
                key: const Key('handover-credit'),
                values: const [false, true],
                selected: _credit,
                labelOf: (v) =>
                    v ? l10n.handOverPartDue : l10n.handOverPaidFull,
                keyOf: (v) => Key(v ? 'handover-part-due' : 'handover-full'),
                onPicked: (v) => setState(() {
                  _credit = v;
                  _paidTooMuch = false;
                }),
              ),
              if (_credit) ...[
                const SizedBox(height: 10),
                TextField(
                  key: const Key('handover-paid-now'),
                  controller: _paidNow,
                  keyboardType: moneyKeyboard,
                  inputFormatters: moneyInput(),
                  onChanged: (_) => setState(() => _paidTooMuch = false),
                  decoration: InputDecoration(
                    labelText: l10n.handOverPayingNow,
                    hintText: '0',
                    prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                    errorText: _paidTooMuch || paidNowValue > toCollect
                        ? l10n.handOverPaidTooMuch
                        : null,
                  ),
                ),
                const SizedBox(height: 6),
                _MoneyLine(
                  l10n.handOverLeftDue(rupees(leftDue)),
                  '',
                  key: const Key('handover-left-due'),
                  bold: true,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    l10n.handOverLeftDueHint,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ],
            if (toCollect > 0 && paidNowValue > 0) ...[
              step(3, l10n.handOverHowPaid),
              ChoiceRow<String>(
                key: const Key('handover-method'),
                // Split: part in cash, the rest by UPI, as an advance can
                // be (owner, 2026-12-22).
                values: const ['Cash', 'UPI', 'Card', 'Split'],
                selected: _method,
                labelOf: (m) => shopValue(context, m),
                keyOf: (m) => Key('handover-pay-$m'),
                onPicked: (m) => setState(() {
                  _method = m;
                  _splitError = false;
                }),
              ),
              if (_method == 'Split') ...[
                const SizedBox(height: 10),
                TextField(
                  key: const Key('handover-split-cash'),
                  controller: _splitCash,
                  keyboardType: moneyKeyboard,
                  inputFormatters: moneyInput(),
                  onChanged: (_) => setState(() => _splitError = false),
                  decoration: InputDecoration(
                    labelText: shopValue(context, 'Cash'),
                    hintText: '0',
                    prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                    errorText: _splitError
                        ? l10n.repairsSplitCashError(rupees(paidNowValue))
                        : null,
                    errorMaxLines: 2,
                  ),
                ),
                // Said as one sentence from the two numbers (owner,
                // 2026-12-22: the app talks, by fixed rules): "₹800 in cash
                // and ₹400 by UPI." Until the cash part fits, the plain line.
                Builder(
                  builder: (context) {
                    final parts = pickupSplitParts(
                      paidNow: paidNowValue,
                      cash: asAmount(_splitCash.text),
                    );
                    if (parts.length == 2) {
                      return _MoneyLine(
                        l10n.repairsSplitSays(
                          rupees(parts.first.amount),
                          rupees(parts.last.amount),
                        ),
                        '',
                        key: const Key('handover-split-upi'),
                        bold: true,
                      );
                    }
                    final rest = paidNowValue - asAmount(_splitCash.text);
                    return _MoneyLine(
                      l10n.repairsSplitUpiRest,
                      rupees(rest > 0 ? rest : 0),
                      key: const Key('handover-split-upi'),
                    );
                  },
                ),
              ],
              // Card charge (owner, 2026-12-22, look A): which card, then
              // the charge and what the card pays, on what is paid now.
              if (_method == 'Card' && (_shop?.chargesForCards ?? false)) ...[
                const SizedBox(height: 10),
                Text(l10n.whichCard, style: theme.textTheme.titleSmall),
                const SizedBox(height: 6),
                ChoiceRow<String>(
                  key: const Key('handover-card-kind'),
                  values: kCardKinds,
                  selected: _cardKind,
                  labelOf: (k) => l10n.cardChip(
                    cardKindName(l10n, k),
                    pctText(_shop?.cardPct(k) ?? 0),
                  ),
                  keyOf: (k) => Key('handover-card-$k'),
                  onPicked: (k) => setState(() => _cardKind = k),
                ),
                if (cardChargeFor(paidNowValue, _cardPct) > 0) ...[
                  const SizedBox(height: 6),
                  _MoneyLine(
                    cardChargeWords(l10n, _cardKind, _cardPct),
                    '+ ${rupees(cardChargeFor(paidNowValue, _cardPct))}',
                    key: const Key('handover-card-charge'),
                  ),
                  _MoneyLine(
                    l10n.toPayWithCard,
                    rupees(
                      paidNowValue + cardChargeFor(paidNowValue, _cardPct),
                    ),
                    key: const Key('handover-card-total'),
                    bold: true,
                  ),
                ],
              ],
            ],
          ],
        ],
      ),
      bottomNavigationBar: BarSafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 56,
            child: BusyButton(
              key: const Key('handover-confirm'),
              // Never greyed out: pressed with something missed, it goes
              // to it.
              busy: _busy,
              busyLabel: l10n.savingNow,
              onPressed: () => _handOver(order, entries),
              icon: SolarIconsOutline.checkCircle,
              label: allTicked
                  ? order.isShopStock
                        ? l10n.stockChecksDone
                        : (toCollect > 0
                              ? (leftDue > 0
                                    ? l10n.handOverLeaveDue(rupees(leftDue))
                                    : l10n.handOverAndCollect(
                                        // What the card machine must take:
                                        // the charge is in it.
                                        rupees(
                                          paidNowValue +
                                              (_method == 'Card'
                                                  ? cardChargeFor(
                                                      paidNowValue,
                                                      _cardPct,
                                                    )
                                                  : 0),
                                        ),
                                      ))
                              : l10n.handOverButton)
                  : l10n.handOverChecksLeft(entries.length - ticked),
            ),
          ),
        ),
      ),
    );
    return guardClose(wholeForm, onClose: closeForm);
  }
}

/// One check: a big row, the whole width taps it. Red when it was missed.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    super.key,
    required this.label,
    required this.ticked,
    required this.missing,
    this.finding,
    required this.onChanged,
  });

  final String label;
  final bool ticked;
  final bool missing;

  /// What a scanned checkup said about this line; null for one by hand.
  final HandOverFinding? finding;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = theme.colorScheme.error;
    final found = finding;
    String names(List<PhonePart> parts) =>
        parts.map((p) => phonePartLabel(context, p)).join(', ');
    final broken = found != null && found.broken.isNotEmpty;
    // A fault stays said even on a line somebody ticked; "not tested" only
    // until they have.
    final (String, Color)? note = broken
        ? (context.l10n.ckBroken(names(found.broken)), error)
        : found != null && found.notChecked.isNotEmpty && !ticked
        ? (
            context.l10n.ckNotTested(names(found.notChecked)),
            context.shopColors.wait,
          )
        : null;
    return CheckboxListTile(
      value: ticked,
      onChanged: (v) => onChanged(v == true),
      controlAffinity: ListTileControlAffinity.leading,
      tileColor: missing ? error.withValues(alpha: 0.07) : null,
      side: missing ? BorderSide(color: error, width: 2) : null,
      title: Text(
        label,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: missing ? error : null,
          decoration: ticked ? TextDecoration.lineThrough : null,
          decorationColor: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: switch (note) {
        (final words, final colour) => Text(
          words,
          style: TextStyle(fontSize: 13, height: 1.35, color: colour),
        ),
        null => null,
      },
    );
  }
}

class _MoneyLine extends StatelessWidget {
  const _MoneyLine(this.label, this.value, {super.key, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: bold ? FontWeight.w800 : FontWeight.w400);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
