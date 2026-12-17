import 'package:solar_icons/solar_icons.dart';

import '../../widgets/busy_button.dart';

import 'package:flutter/material.dart';

import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../../data/service_repository.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/service/checklist.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/value_labels.dart';
import '../../widgets/form_jump.dart';
import '../../widgets/discard_guard.dart';
import '../../widgets/save_guard.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/margins.dart';
import 'service_detail_screen.dart' show OutsidePersonRow;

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
      '$_outsideBy|$_credit|${_paidNow.text}';

  late final TextEditingController _price;
  late final TextEditingController _raw;
  late final TextEditingController _outside;

  /// Who did the outside work, picked beside its cost.
  String _outsideBy = '';

  /// What they pay now when part is left due (blank = nothing now).
  final _paidNow = TextEditingController();

  /// Part (or none) of the balance is left on their account.
  bool _credit = false;
  bool _paidTooMuch = false;
  String _method = 'Cash';

  /// How the change went back (report 2, #2): asked, Cash first.
  String _changeMethod = 'Cash';
  bool _showMissing = false;
  bool _priceMissing = false;
  bool _busy = false;

  /// Whether this person sees costs; read while building (it watches).
  bool _margins = true;

  @override
  void initState() {
    super.initState();
    final order = context.read<ServiceRepository>().byId(widget.orderId);
    final p = order?.finalPrice ?? order?.estimatedPrice ?? 0;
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
    super.dispose();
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
    final price = asAmount(priceText);
    // What they pay of the balance now; the rest, if any, stays due.
    final owed = (price - order.advancePaid) < 0
        ? 0
        : price - order.advancePaid;
    final num? paidNow = _credit && owed > 0 ? asAmount(_paidNow.text) : null;
    if (paidNow != null && paidNow > owed) {
      setState(() => _paidTooMuch = true);
      await jumpToFirstError(context, const [Key('handover-paid-now')]);
      return;
    }
    setState(() => _busy = true);
    final result = await guardSave(context, () async {
      if (!stock && order.finalPrice != price) {
        await repo.setFinalPrice(order.id, price);
      }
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
            rawMaterial: raw,
            outsideLabour: outside,
            // Only sent when it changed, as before for the two amounts.
            outsideBy: byChanged ? _outsideBy.trim() : null,
          );
        }
      }
      return repo.complete(
        order.id,
        method: _method,
        changeMethod: _changeMethod,
        paidNow: paidNow,
      );
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (result != null && result.allowed) navigator.pop(true);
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
    final price = asAmount(_price.text);
    final toCollect = (price - order.advancePaid) < 0
        ? 0
        : price - order.advancePaid;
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
          if (entries.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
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
                child: Text(
                  allTicked ? l10n.importUntickAll : l10n.importTickAll,
                ),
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
            TextField(
              textInputAction: TextInputAction.next,
              key: const Key('handover-price'),
              controller: _price,
              keyboardType: moneyKeyboard,
              inputFormatters: moneyInput(),
              style: theme.textTheme.headlineSmall,
              onChanged: (_) => setState(() => _priceMissing = false),
              decoration: InputDecoration(
                label: FieldLabel(l10n.finalPrice, required: true),
                prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                helperText: l10n.zeroIsAllowed,
                errorText: _priceMissing ? l10n.handOverNeedPrice : null,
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
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.outsideLabour,
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                ),
              ),
              const SizedBox(height: 8),
              OutsidePersonRow(
                value: _outsideBy,
                onChanged: (v) => setState(() => _outsideBy = v),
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
            if (order.advancePaid > 0)
              _MoneyLine(l10n.advancePaid, '- ${rupees(order.advancePaid)}'),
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
                values: const ['Cash', 'UPI', 'Card'],
                selected: _method,
                labelOf: (m) => shopValue(context, m),
                keyOf: (m) => Key('handover-pay-$m'),
                onPicked: (m) => setState(() => _method = m),
              ),
            ],
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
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
                                        rupees(paidNowValue),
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
    required this.onChanged,
  });

  final String label;
  final bool ticked;
  final bool missing;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = theme.colorScheme.error;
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
