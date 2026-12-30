import 'package:flutter/foundation.dart' show listEquals;

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/checkup/checkup_code.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/sales/repair_line.dart';
import '../../../domain/service/checklist.dart';
import '../../../domain/service/repair_for_bill.dart' show visitReadyForBill;
import '../../../domain/service/raw_buy.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../../l10n/value_labels.dart';
import '../../theme/app_theme.dart';
import '../../widgets/raw_suppliers.dart';
import '../../widgets/field_help.dart';
import '../../widgets/bar_safe_area.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/checkup_scan.dart';
import '../../widgets/discard_guard.dart';
import '../../widgets/form_jump.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/no_cost_chip.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/usual_price.dart';
import '../sales/sale_form_sheet.dart' show openSaleSheet;
import 'service_detail_screen.dart' show OutsidePersonRow;
import '../../widgets/shop_sound.dart';

/// Opens the hand-over page for [orderId] over the whole app.
///
/// Answers true when the phone was handed back.
///
/// [forBill]: opened from a sale being made (owner, 2026-12-24). The same
/// checks and costs, but the last button adds the repair to that sale
/// instead of opening a new bill, and answers true once both are saved.
Future<bool> openHandOver(
  BuildContext context,
  String orderId, {
  bool forBill = false,
}) async {
  final repo = context.read<ServiceRepository>();
  final done = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider<ServiceRepository>.value(
        value: repo,
        child: HandOverPage(orderId: orderId, forBill: forBill),
      ),
    ),
  );
  // A page taken out from under a new bill (flow review 18) answers
  // nothing: the job closed on a bill is what says it went back.
  return done == true || (!forBill && (repo.byId(orderId)?.onBill ?? false));
}

/// HANDING THE PHONE BACK — CHECK IT, COST IT, THEN BILL IT
///
/// Two steps, one screen each, in the order it happens at the counter
/// (owner, 2026-12-24: the costs sat under the checks and Make the bill was
/// pressed without seeing them):
///
/// 1. **Check the phone** — every pre-delivery check, big rows, a count.
///    Every one has to be ticked before Next.
/// 2. **What the job cost** — raw material and outside labour, for
///    everyone who hands a phone back (a technician may have bought the
///    part), never the profit. Both boxes are needed: a job with none is
///    one tap on "No cost", so a cost is never skipped by accident.
/// 3. **Make the bill** — the bill form opens with the repair on it as a
///    line and the customer filled in. The price, a discount, the wallet
///    and how it was paid are all the bill's, and phones or products can go
///    on the same bill. The advance already taken shows there as paid
///    before. Completing the bill hands the phone back (repair_line.dart).
///
/// The shop's own phone is not billed: the checks are all it needs.
///
/// A visit with more phones Ready (flow review 15): the costs step says so,
/// with one chip to put them on the same bill. Nothing is added without
/// that tap, and each one still goes through its own checks and costs on
/// the bill, the steps the bill's Repair button uses.
///
/// One button at the bottom. Pressed with a check missed, it scrolls to
/// the first unticked one and marks it red, rather than refusing from a
/// distance.
class HandOverPage extends StatefulWidget {
  const HandOverPage({super.key, required this.orderId, this.forBill = false});

  final String orderId;

  /// Opened from a sale being made: the last button puts the repair on
  /// that sale (the page closes with true) rather than opening a new bill.
  final bool forBill;

  @override
  State<HandOverPage> createState() => _HandOverPageState();
}

class _HandOverPageState extends State<HandOverPage>
    with DiscardGuard<HandOverPage> {
  // The ticks save as they are tapped; the costs do not, so Back asks
  // before losing them.
  @override
  String formState() => '${_raw.text}|${_outside.text}|$_outsideBy';

  late final TextEditingController _raw;
  late final TextEditingController _outside;

  /// Who did the outside work, picked beside its cost.
  String _outsideBy = '';

  /// The two cost boxes and the outside person as the page opened with
  /// them (R-109). Only what was changed here from these is written, so a
  /// cost or a person changed on another phone meanwhile stays.
  String _openedRaw = '';
  String _openedOutside = '';
  String _openedBy = '';

  /// The outside cost is less than the outside person was already paid.
  String? _outsideError;

  /// The "Keep as usual price" tick: null until touched.
  bool? _keepUsual;

  /// The shop's settings, or null where there are none (some tests).
  ShopSettings? get _shop {
    try {
      return context.read<SettingsRepository>().settings;
    } on ProviderNotFoundException {
      return null;
    }
  }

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
    final now = repo.byId(order.id)?.checklist ?? const {};
    final passed = {
      for (final e in entries)
        if (_finding(e)?.passed == true && now[e.key] != true) e.key: true,
    };
    if (passed.isNotEmpty) await repo.setChecks(order.id, passed);
  }

  bool _showMissing = false;
  bool _busy = false;

  /// "Add them to the bill" tapped: the visit's other Ready phones go on the
  /// same bill (flow review 15). Off until tapped.
  bool _addVisit = false;

  /// The other phones of [order]'s visit that can go on its bill: Ready,
  /// and on no bill, finished, kept or waiting (flow review 15). None from
  /// a sale being made (its Repair button adds them) or for the shop's own
  /// phone.
  List<ServiceOrder> _visitReady(ServiceOrder order, ServiceRepository repo) {
    if (widget.forBill || order.isShopStock || !order.inVisit) {
      return const [];
    }
    Set<String> held;
    try {
      held = repairsOnOpenBills(context.read<SalesRepository>().sales);
    } on ProviderNotFoundException {
      held = const {};
    }
    return visitReadyForBill(order, repo.orders, held: held);
  }

  /// 0: the checks; 1: the costs (not for the shop's own phone).
  /// The suppliers the raw material came from, and as the page opened.
  List<RawBuy> _rawFrom = const [];
  List<RawBuy> _openedRawFrom = const [];

  int _step = 0;

  /// A cost box left empty when Make the bill was pressed.
  bool _rawMissing = false;
  bool _outsideMissing = false;

  @override
  void initState() {
    super.initState();
    final order = context.read<ServiceRepository>().byId(widget.orderId);
    // What the job cost beyond stock parts: filled in right here, before
    // the bill, instead of in the edit form. A job that had none on
    // purpose starts on "No cost"; one not known yet starts empty (flow
    // review 16).
    _raw = TextEditingController(
      text: costBoxText(
        order?.rawMaterialCost ?? 0,
        none: order?.rawCostNone ?? false,
      ),
    );
    _outside = TextEditingController(
      text: costBoxText(
        order?.outsideLabourCost ?? 0,
        none: order?.outsideCostNone ?? false,
      ),
    );
    _outsideBy = order?.outsideLabourBy ?? '';
    _rawFrom = order?.rawMaterialFrom ?? const [];
    _openedRaw = _raw.text;
    _openedRawFrom = _rawFrom;
    _openedOutside = _outside.text;
    _openedBy = _outsideBy;
  }

  @override
  void dispose() {
    _raw.dispose();
    _outside.dispose();
    super.dispose();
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

  /// A bill with this job on it is waiting for the internet.
  bool _billWaiting(String orderId) {
    try {
      return context.read<SalesRepository>().sales.any(
        (s) =>
            s.pendingCompletion &&
            s.repairLines.any((l) => l.recordId == orderId),
      );
    } on ProviderNotFoundException {
      return false;
    }
  }

  Future<void> _handOver(
    ServiceOrder order,
    List<ChecklistEntry> entries,
  ) async {
    final repo = context.read<ServiceRepository>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final unticked = [
      for (final e in entries)
        if (order.checklist[e.key] != true) e,
    ];
    // The shop's own phone: checks only, nothing is charged.
    final stock = order.isShopStock;
    setState(() {
      _showMissing = unticked.isNotEmpty;
      // A check cleared meanwhile (on another phone) sends it back to them.
      if (unticked.isNotEmpty) _step = 0;
    });
    if (unticked.isNotEmpty) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      await jumpToFirstError(context, [
        for (final e in unticked) Key('handover-${e.key}'),
      ]);
      return;
    }
    // The shop's own phone: the checks are all this page does (they are
    // saved as they are tapped). Its job stays open until Repair done on the
    // phone's page, which asks the checks again, puts the job's cost on the
    // phone, takes it off the bench and closes the job, all in one (R-112).
    // Closed here, the phone stayed "being repaired".
    if (stock) {
      navigator.pop(true);
      return;
    }
    // The checks are done: on to the costs.
    if (!stock && _step == 0) {
      setState(() => _step = 1);
      ShopBuzz.move();
      return;
    }
    // Both costs are needed, "No cost" (0) included.
    if (!stock) {
      final rawEmpty = _raw.text.trim().isEmpty;
      final outsideEmpty = _outside.text.trim().isEmpty;
      setState(() {
        _rawMissing = rawEmpty;
        _outsideMissing = outsideEmpty;
      });
      if (rawEmpty || outsideEmpty) {
        await jumpToFirstError(context, [
          if (rawEmpty) const Key('handover-raw'),
          if (outsideEmpty) const Key('handover-outside'),
        ]);
        return;
      }
    }
    // What was changed on this page from what it opened with (R-109). A box
    // that opened empty (not known yet) is filled now, so it is written; a
    // 0 there is "No cost" on purpose (flow review 16).
    bool changedHere(String opened, String box) =>
        opened.trim().isEmpty || asAmount(box) != asAmount(opened);
    final rawChanged = !stock && changedHere(_openedRaw, _raw.text);
    final outsideChanged = !stock && changedHere(_openedOutside, _outside.text);
    final byChanged = !stock && _outsideBy.trim() != _openedBy.trim();
    final fromChanged = !stock && !listEquals(_rawFrom, _openedRawFrom);
    // Not less than the outside person was already paid, asked before
    // anything is written (as the Costs sheet does).
    if (outsideChanged && asAmount(_outside.text) < order.outsideLabourPaid) {
      setState(
        () => _outsideError = ruleText(
          context,
          outsideCostBelowPaid(order.outsideLabourPaid),
        ),
      );
      await jumpToFirstError(context, const [Key('handover-outside')]);
      return;
    }
    // Nor to another outside person once the one on it was paid: the money
    // would go with the new name (R-106).
    final moved = byChanged
        ? outsidePersonChangeProblem(order, _outsideBy)
        : null;
    if (moved != null) {
      setState(() => _outsideError = ruleText(context, moved));
      await jumpToFirstError(context, const [Key('handover-outside')]);
      return;
    }
    final settings = settingsOrNull(context);
    setState(() => _busy = true);
    final saved = await guardSave(context, () async {
      // Everyone who hands the phone back types the costs.
      if (!stock) {
        final raw = asAmount(_raw.text);
        final outside = asAmount(_outside.text);
        if (rawChanged || fromChanged || outsideChanged || byChanged) {
          await repo.setCosts(
            order.id,
            // Only what was changed here: the rest stays as the job has it
            // now, not as this page opened with it (R-109).
            rawMaterial: rawChanged ? raw : null,
            rawFrom: fromChanged ? _rawFrom : null,
            outsideLabour: outsideChanged ? outside : null,
            outsideBy: byChanged ? _outsideBy.trim() : null,
            rawNone: raw == 0,
            outsideNone: outside == 0,
          );
        }
      }
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (saved != true) return;
    // The outside person's usual price for this problem, when the tick
    // says so; nothing waits on it.
    if (!stock) {
      keepUsualPriceIfTicked(
        settings,
        person: _outsideBy,
        problems: order.complaints,
        price: asAmount(_outside.text),
        keep: _keepUsual,
      ).ignore();
    }
    // From a sale being made: the checks and costs are done, the repair
    // goes on that sale (its form adds the line).
    if (widget.forBill) {
      navigator.pop(true);
      return;
    }
    // The bill: the repair as a line, the customer filled in. Completing it
    // hands the phone back.
    final job = repo.byId(order.id) ?? order;
    // Already on a bill, or on one waiting for the internet: a second bill
    // would charge it twice (flow review #5). The New sale picker's check.
    if (_billWaiting(order.id) || job.onBill || job.closed) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _billWaiting(order.id)
                ? context.l10n.handOverBillWaiting
                : context.l10n.repairScanOnBill(job.orderNumber),
          ),
        ),
      );
      navigator.pop(false);
      return;
    }
    // This page, not whatever is on top once the bill is done: "New bill"
    // on the Bill done sheet opens the next bill over it (flow review 18).
    final page = ModalRoute.of(context);
    // The visit's other Ready phones, when "Add them to the bill" was
    // tapped: the bill takes each through its own hand-over (flow review
    // 15). Looked at again now, so one gone out meanwhile is not offered.
    final more = _addVisit
        ? [for (final o in _visitReady(job, repo)) o.id]
        : const <String>[];
    final kept = keptBillWith(context.read<SalesRepository>().sales, job.id);
    final bill = await openSaleSheet(
      context,
      // Kept earlier with this repair on it: that bill goes on (R-147).
      existing: kept,
      initialItems: [if (kept == null) repairSaleLine(job)],
      initialPhone: job.customerPhone,
      initialName: job.customerName,
      visitRepairs: more,
    );
    if (!mounted) return;
    void closeThisPage(bool result) {
      if (page != null && !page.isCurrent) {
        navigator.removeRoute(page);
      } else {
        navigator.pop(result);
      }
    }

    if (repo.byId(order.id)?.closed ?? false) {
      closeThisPage(true);
    } else if (_billWaiting(order.id)) {
      messenger.showSnackBar(
        SnackBar(content: Text(context.l10n.handOverBillWaiting)),
      );
      closeThisPage(false);
    } else if (billLeftRepairOpen(bill, repo.byId(order.id))) {
      // The bill went through but the job was not handed back on it
      // (R-111): said once (the bill form may have said it already), and
      // the page closes as not handed back.
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            showCloseIcon: true,
            duration: const Duration(seconds: 10),
            content: Text(context.l10n.repairNotHandedBack(job.orderNumber)),
          ),
        );
      closeThisPage(false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
    final error = theme.colorScheme.error;
    // The second step: what the job cost (never for the shop's own phone).
    final costs = _step == 1 && !order.isShopStock;
    // The visit's other phones that are Ready, said on the costs step.
    final visitReady = costs
        ? _visitReady(order, repo)
        : const <ServiceOrder>[];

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
          // On the costs, back is back to the checks.
          onPressed: costs ? () => setState(() => _step = 0) : closeForm,
        ),
        title: Text(l10n.handThePhoneBack),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (!order.isShopStock)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
              child: Text(
                l10n.wizStepOf(costs ? '2' : '1', '2'),
                key: const Key('handover-step'),
                style: theme.textTheme.bodySmall,
              ),
            ),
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

          if (!costs) ...[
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
                    await repo.setChecks(order.id, {
                      for (final e in entries)
                        if ((order.checklist[e.key] == true) == allTicked)
                          e.key: !allTicked,
                    });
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
          ],

          // What the job cost the shop, its own step before the bill, for
          // everyone who hands a phone back; never the profit.
          if (costs) ...[
            step(
              2,
              l10n.ledgerCosts,
              trailing: HelpButton(
                title: l10n.ledgerCosts,
                body: l10n.handOverCostsAll,
                size: 18,
              ),
            ),
            BigBox(
              controller: _raw,
              child: TextField(
                key: const Key('handover-raw'),
                controller: _raw,
                // Their sum once a supplier is picked.
                readOnly: _rawFrom.isNotEmpty,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() => _rawMissing = false),
                decoration: InputDecoration(
                  labelText: l10n.rawMaterial,
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                  errorText: _rawMissing ? l10n.handOverCostNeeded : null,
                ),
              ),
            ),
            NoCostChip(
              chipKey: const Key('handover-raw-none'),
              picked: _raw.text.trim() == '0',
              onTap: () => setState(() {
                // A second tap takes it back: the box is empty again and
                // has to be filled, or No cost tapped again.
                _raw.text = _raw.text.trim() == '0' ? '' : '0';
                _rawFrom = const [];
                _rawMissing = false;
              }),
            ),
            RawSuppliers(
              value: _rawFrom,
              cost: _raw,
              onChanged: (v) => setState(() {
                _rawFrom = v;
                _rawMissing = false;
              }),
            ),
            const SizedBox(height: 4),
            BigBox(
              controller: _outside,
              child: TextField(
                key: const Key('handover-outside'),
                controller: _outside,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                onChanged: (_) => setState(() {
                  _outsideError = null;
                  _outsideMissing = false;
                }),
                decoration: InputDecoration(
                  labelText: l10n.outsideLabour,
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                  errorText:
                      _outsideError ??
                      (_outsideMissing ? l10n.handOverCostNeeded : null),
                  errorMaxLines: 2,
                ),
              ),
            ),
            NoCostChip(
              chipKey: const Key('handover-outside-none'),
              picked: _outside.text.trim() == '0',
              onTap: () => setState(() {
                _outside.text = _outside.text.trim() == '0' ? '' : '0';
                _outsideMissing = false;
                _outsideError = null;
              }),
            ),
            const SizedBox(height: 8),
            OutsidePersonRow(
              value: _outsideBy,
              onChanged: (v) => setState(() {
                _outsideBy = v;
                _outsideError = null;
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
              onUse: (v) => setState(() => _outside.text = formatMoneyInput(v)),
            ),
          ],

          // The money is on the bill now.
          if (costs)
            Padding(
              key: const Key('handover-bill-hint'),
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.forBill
                          ? l10n.handOverAddHint
                          : l10n.handOverBillHint,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),

          // The visit's other Ready phones: one tap puts them on this bill
          // too, each through its own checks and costs (flow review 15).
          if (visitReady.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              key: const Key('handover-visit'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visitReady.length == 1
                          ? l10n.handOverVisitReadyOne
                          : l10n.handOverVisitReady('${visitReady.length}'),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        for (final o in visitReady)
                          o.device.isEmpty
                              ? o.orderNumber
                              : '${o.device} · ${o.orderNumber}',
                      ].join(', '),
                      style: theme.textTheme.bodySmall,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: ChoiceChip(
                        key: const Key('handover-visit-add'),
                        label: Text(
                          visitReady.length == 1
                              ? l10n.handOverVisitAddIt
                              : l10n.handOverVisitAddThem,
                        ),
                        selected: _addVisit,
                        onSelected: (_) =>
                            setState(() => _addVisit = !_addVisit),
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
              // Never greyed out: pressed with a check missed, it goes to
              // it. The bill opens only once every check is ticked.
              busy: _busy,
              busyLabel: l10n.savingNow,
              onPressed: () => _handOver(order, entries),
              icon: costs
                  ? SolarIconsOutline.bill
                  : allTicked && !order.isShopStock
                  ? SolarIconsOutline.altArrowRight
                  : SolarIconsOutline.checkCircle,
              label: costs
                  ? widget.forBill
                        ? l10n.handOverAddToBill
                        : l10n.handOverMakeBill
                  : allTicked
                  ? order.isShopStock
                        ? l10n.stockChecksDone
                        : l10n.handOverNextCosts
                  : l10n.handOverChecksLeft(entries.length - ticked),
            ),
          ),
        ),
      ),
    );
    // On the costs, Back goes back to the checks, not out of the page.
    if (costs) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop || !mounted) return;
          setState(() => _step = 0);
        },
        child: wholeForm,
      );
    }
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
