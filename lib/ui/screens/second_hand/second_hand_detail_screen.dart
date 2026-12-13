import 'package:solar_icons/solar_icons.dart';

import '../../../domain/inventory/imei_reuse.dart';
import '../../../domain/printing/print_look.dart';
import '../../../l10n/value_labels.dart';
import '../../../domain/common/dates.dart';
import '../../../data/firestore_errors.dart';
import '../../../l10n/rule_messages.dart';

import 'package:flutter/material.dart';

import '../../widgets/money_ledger.dart';

import '../../widgets/photo_strip.dart';
import '../../widgets/shop_photo_image.dart';
import '../../../data/signatures.dart';
import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../app/nav.dart';

import '../../../data/label_repository.dart';
import '../../widgets/fact_icons.dart';
import '../../widgets/more_sheet.dart';
import '../../widgets/shop_ui.dart';
import '../../../domain/inventory/stock_list.dart';
import '../../widgets/print_errors.dart';
import '../../widgets/empty_state.dart';
import '../../../data/print_server.dart';
import '../../../data/second_hand_repository.dart';
import '../../../domain/inventory/purchase_costing.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/purchase_validation.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/inventory/stock_repair.dart';
import '../../../domain/labels/label_target.dart';
import '../../theme/app_theme.dart';
import '../../theme/forest.dart';
import 'second_hand_form_sheet.dart';
import 'send_stock_to_repair.dart';
import '../../widgets/issue_picker.dart';
import '../../../data/service_repository.dart';
import '../../../domain/service/order_validation.dart';
import 'stock_badges.dart';
import '../../../l10n/l10n.dart';
import '../../../app/auth_state.dart';
import '../../../data/printing/documents.dart';
import '../../printing/print_sheet.dart';
import '../../widgets/margins.dart';
import '../sales/sale_form_sheet.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/busy.dart';
import '../../widgets/loading.dart';
import '../../theme/label_above_border.dart' show boxIcon;

/// ONE PURCHASE RECORD
///
/// What the shop owns, what it cost, what state it is in, and the three things
/// anyone does from here: move it on or off the bench, record it going out,
/// print the declaration.
///
/// The transitions are the repository's, not this screen's. The detail page,
/// the sale and a scan all have to agree about what selling a handset does, so
/// only one of them is allowed to decide.
class SecondHandDetailScreen extends StatelessWidget {
  const SecondHandDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SecondHandRepository>();
    final device = repo.byId(id);

    if (device == null) {
      if (repo.loading) {
        return LoadingWords(first: context.l10n.loadingRecord, record: true);
      }
      // Older than the live list keeps: ask the server before saying it
      // is gone.
      return FetchingRecord(
        fetch: () => repo.fetchById(id),
        notFound: EmptyState(
          icon: SolarIconsOutline.magnifier,
          title: context.l10n.noSecondHandRecord(id),
          detail: context.l10n.deletedLabelNote,
        ),
      );
    }

    final computed = device.computedGrade;
    final declaration = validateDeclaration(device);

    return Scaffold(
      body: DetailList(
        // Folded rows sit closer than full cards (layout B).
        gap: 8,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          // Layout B (owner's pick, 2026-12-13): the photo on top, the
          // summary card over its edge, then each section folded to a line.
          _Hero(device: device),
          const SizedBox(height: 12),
          _OwedLine(device: device),
          // On the bench: where the job is, and the way to it.
          if (device.isBeingRepaired) _BenchCard(device: device),
          // The same phone, sold before and bought again (fix prompt 108, B7).
          _SoldBefore(device: device),
          _BatchCard(device: device, batch: batchOf(device, repo.devices)),
          _Fold(
            keyName: 'money',
            title: context.l10n.money,
            summary: canSeeMargins(context)
                ? '${context.l10n.totalCost} ${rupees(device.costing.totalCost)}'
                : rupees(
                    device.isSold
                        ? device.soldPrice
                        : device.costing.askingPrice,
                  ),
            child: _MoneyCard(device: device),
          ),
          _Fold(
            keyName: 'device',
            title: context.l10n.device,
            summary: device.imei.length > 8
                ? 'IMEI ${device.imei.substring(0, 8)}…'
                : device.imei,
            child: FactBlock(
              context.l10n.device,
              icon: SolarIconsOutline.smartphone,
              {
                context.l10n.brand: device.brand,
                context.l10n.model: device.model,
                if (device.ram.isNotEmpty) context.l10n.optionRam: device.ram,
                if (device.rom.isNotEmpty) context.l10n.optionRom: device.rom,
                // A record from before RAM and storage were asked apart.
                if (device.ram.isEmpty && device.rom.isEmpty)
                  context.l10n.fieldVariant: device.variant,
                context.l10n.colour: device.colour,
                'IMEI': device.imei,
                if (device.imei2.isNotEmpty) context.l10n.imei2: device.imei2,
                if (device.serial.isNotEmpty)
                  context.l10n.serial: device.serial,
              },
            ),
          ),
          if (device.repairs.isNotEmpty)
            _Fold(
              keyName: 'repairs',
              title: context.l10n.repairs,
              summary: '${device.repairs.length}',
              child: FactBlock(
                context.l10n.repairs,
                icon: SolarIconsOutline.sledgehammer,
                ownLabelIcon: SolarIconsOutline.sledgehammer,
                {
                  // What each cost, only for those who may see costs.
                  for (final r in device.repairs)
                    r.description: canSeeMargins(context)
                        ? rupees(r.amount)
                        : ' ',
                },
              ),
            ),
          _Fold(
            keyName: 'condition',
            title: context.l10n.condition,
            summary: computed.faults.isEmpty
                ? context.l10n.noFaults
                : context.l10n.faultsFound(computed.faults.join(', ')),
            danger: computed.faults.isNotEmpty,
            child: FactBlock(
              context.l10n.condition,
              icon: SolarIconsOutline.clipboardCheck,
              {
                context.l10n.storedGrade:
                    device.grade ?? context.l10n.notGraded,
                if (device.batteryHealth != null)
                  context.l10n.batteryHealthLabel.replaceAll(' %', ''): context
                      .l10n
                      .batteryHealthValue(device.batteryHealth!),
                context.l10n.fromTheChecklist: computed.grade,
                if (device.gradeOverridden)
                  context.l10n.setByHand: context.l10n.yes,
                context.l10n.checklistTitle: computed.faults.isEmpty
                    ? context.l10n.noFaults
                    : context.l10n.faultsFound(computed.faults.join(', ')),
                for (final e in device.gradeDetails.entries)
                  switch (e.key) {
                    kWarrantyExpiry => context.l10n.warrantyExpiry,
                    kAccessories => context.l10n.accessoriesIncluded,
                    _ => context.l10n.notesFeatures,
                  }: e.value,
              },
            ),
          ),
          _Fold(
            keyName: 'seller',
            title: context.l10n.seller,
            summary: device.sellerName.isNotEmpty
                ? device.sellerName
                : device.sellerPhone,
            child: FactBlock(
              context.l10n.seller,
              icon: SolarIconsOutline.user,
              {
                context.l10n.name: device.sellerName,
                context.l10n.shopPhone: device.sellerPhone,
                if (device.sellerAltPhone.isNotEmpty)
                  context.l10n.fieldAltPhone: device.sellerAltPhone,
                if (device.sellerAddress.isNotEmpty)
                  context.l10n.address: device.sellerAddress,
                if (device.supplier.isNotEmpty)
                  context.l10n.fieldSupplier: device.supplier,
                if (device.purchasedAt != null)
                  context.l10n.purchaseDate: formatDay(device.purchasedAt!),
                context.l10n.idProof: device.sellerIdProof.isNotEmpty
                    ? device.sellerIdProof
                    : device.hasIdProof
                    ? context.l10n.idProofPhotosOnly
                    : context.l10n.notRecorded,
              },
            ),
          ),
          // Adding or removing a photo works as before, from here.
          _Fold(
            keyName: 'photos',
            title: context.l10n.photos,
            summary: '${device.photos.length}',
            child: PhotoStrip(
              keyPrefix: 'device-photo',
              photos: device.photos,
              onAdd: device.isSold
                  ? null
                  : (url) => repo.save(
                      device.copyWith(photos: [...device.photos, url]),
                    ),
            ),
          ),
          // What the seller signed and showed: the proof, not a yes/no.
          _Fold(
            keyName: 'declaration',
            title: context.l10n.declarationTitle,
            summary: (device.sellerSignature ?? '').isEmpty
                ? context.l10n.notSigned
                : context.l10n.signed,
            danger: (device.sellerSignature ?? '').isEmpty,
            child: _DeclarationCard(device: device),
          ),
          if (device.notes.isNotEmpty)
            _Fold(
              keyName: 'notes',
              title: context.l10n.notes,
              summary: device.notes.split('\n').first,
              child: FactBlock(
                context.l10n.notes,
                icon: SolarIconsOutline.document,
                {'': device.notes},
              ),
            ),
        ],
      ),
      bottomNavigationBar: _Actions(device: device, declaration: declaration),
    );
  }
}

/// The money, with the answer first: what it sells for and what the shop
/// makes. The working sits underneath for whoever wants to check it.
class _MoneyCard extends StatelessWidget {
  const _MoneyCard({required this.device});

  final SecondHandDevice device;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final costing = device.costing;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final realised = costing.realisedProfit;

    Widget line(String label, String value, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          if (factLabelIcon(context.l10n, label) case final icon?) ...[
            Icon(icon, size: 20, color: AppTheme.textSecondary),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(label, style: muted)),
          Text(value, style: style ?? theme.textTheme.bodyMedium),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              device.isSold
                  ? context.l10n.soldPrice
                  : context.l10n.fieldAskingPrice,
              style: muted,
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    rupees(
                      device.isSold ? device.soldPrice : costing.askingPrice,
                    ),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                // Null, not zero: a handset still on the shelf has made
                // nothing yet, so it shows what it is expected to make.
                if (canSeeMargins(context))
                  ProfitPill(profit: realised ?? costing.expectedProfit),
              ],
            ),
            if (canSeeMargins(context)) ...[
              const Divider(height: 24),
              // Each payment to the seller: how much, how, and the day.
              MoneyLedger(
                title: context.l10n.ledgerToSeller,
                entries: [
                  for (final p in device.paymentsToSeller)
                    LedgerEntry(
                      what: context.l10n.ledgerPurchase,
                      amount: p.amount,
                      method: p.method,
                      at: p.at,
                    ),
                ],
                totalLabel: context.l10n.paidToSeller,
                remainingLabel: context.l10n.ledgerStillToPay,
                remaining: device.owedToSeller,
              ),
              const Divider(height: 24),
              line(context.l10n.repairs, rupees(costing.repairTotal)),
              line(context.l10n.otherCosts, rupees(costing.otherCost)),
              line(
                context.l10n.totalCost,
                rupees(costing.totalCost),
                style: theme.textTheme.titleSmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The red line of a part-paid purchase: what the seller is still owed. The
/// button that pays it is in More.
class _OwedLine extends StatelessWidget {
  const _OwedLine({required this.device});

  final SecondHandDevice device;

  @override
  Widget build(BuildContext context) {
    if (device.owedToSeller <= 0) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.zero,
      child: Text(
        context.l10n.owedToSellerLine(rupees(device.owedToSeller)),
        key: const Key('owed-to-seller'),
        style: TextStyle(
          color: Theme.of(context).colorScheme.error,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// THE FOOT OF A PHONE'S PAGE: one button, then More.
///
/// In stock: sell it (a bill with this handset already on it). On the bench:
/// repair done. Sold: print the declaration again. Everything else is a row
/// in More.
class _Actions extends StatelessWidget {
  const _Actions({required this.device, required this.declaration});

  final SecondHandDevice device;
  final ValidationResult declaration;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<SecondHandRepository>();
    final l10n = context.l10n;

    final printDeclaration = MoreAction(
      key: 'tile-declaration',
      icon: SolarIconsOutline.printer,
      label: l10n.tileDeclaration,
      // Printing is offered either way: the message explains what is
      // missing, which is more use than a disabled button.
      onTap: () => _printDeclaration(context),
    );

    // Selling makes a bill, with this handset already on it: the bill is
    // what puts the money in today's takings, records who bought it and how
    // they paid, and marks it sold.
    final StepAction main = device.isSold
        ? StepAction(
            key: 'phone-print-declaration',
            icon: SolarIconsOutline.printer,
            label: l10n.tileDeclaration,
            onTap: printDeclaration.onTap,
          )
        : device.isBeingRepaired
        ? StepAction(
            key: 'phone-repair-done',
            icon: SolarIconsOutline.checkCircle,
            label: l10n.tileRepairDone,
            // Done: what it cost, and the price it now sells for, in one go.
            onTap: () => _repairDone(context, repo),
            positive: true,
          )
        : StepAction(
            key: 'sell-make-bill',
            icon: SolarIconsOutline.bag4,
            label: l10n.sellMakeBill,
            // Green: this is money coming in.
            positive: true,
            onTap: () =>
                openSaleSheet(context, initialItems: [handsetLine(device)]),
          );

    return StepBar(
      key: const Key('phone-actions'),
      moreKey: const Key('phone-more'),
      moreTitle: l10n.morePhoneTitle,
      main: main,
      more: [
        // Bought with an advance: pay the seller part or all, money out on
        // its day.
        if (device.owedToSeller > 0)
          MoreAction(
            key: 'pay-seller',
            icon: SolarIconsOutline.banknote,
            label: l10n.paySeller,
            onTap: () => _paySeller(context, repo),
          ),
        if (!device.isSold) ...[
          if (!device.isBeingRepaired)
            MoreAction(
              key: 'tile-repair',
              icon: SolarIconsOutline.sledgehammer,
              label: l10n.tileRepair,
              onTap: () => _sendToRepair(context, repo),
            ),
          MoreAction(
            key: 'tile-edit',
            icon: SolarIconsOutline.pen,
            label: l10n.edit,
            onTap: () => openPurchaseSheet(context, existing: device),
          ),
        ],
        // Through the registry, which is the only thing that mints a number.
        // This screen cannot invent one. A sold phone gets no new sticker
        // (FM #36); one it already has can still be printed again.
        if (!device.isSold || device.labelNumber != null)
          MoreAction(
            key: 'tile-label',
            icon: SolarIconsOutline.qrCode,
            label: device.labelNumber == null
                ? l10n.tileLabel
                : l10n.tileLabelNumber('${device.labelNumber}'),
            onTap: () => _label(context),
          ),
        if (!device.isSold) printDeclaration,
        // Sold some other way — to a dealer, at a mela — with no bill from
        // this shop.
        if (!device.isSold)
          MoreAction(
            key: 'sold-without-bill',
            icon: SolarIconsOutline.shop_2,
            label: l10n.soldElsewhere,
            destructive: true,
            onTap: () => _markSold(context, repo),
          ),
      ],
    );
  }

  void _printDeclaration(BuildContext context) {
    if (!declaration.isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ruleText(context, declaration.errors.values.first)),
        ),
      );
      return;
    }
    showPrintSheet(
      context,
      paper: PrintDoc.declaration,
      title: context.l10n.printDeclarationTitle,
      fileName: 'declaration-${device.id}',
      build: (shop, _) => buildPurchaseDeclarationPdf(
        device: device,
        // Every phone bought from this seller in the same go.
        batch: batchOf(device, context.read<SecondHandRepository>().devices),
        shop: shop,
        staffName: context.read<AuthState>().user?.label ?? '',
        // The terms are the shop's own (Settings > Bill and print
        // details), in English on paper whatever the app's language.
      ),
    );
  }

  /// Back from the bench: what the repair cost goes on the phone's cost, and
  /// the selling price moves with it (old price + repair, so the profit
  /// stays) unless changed here. Before, the bench was a switch: the cost
  /// went in somewhere else, if at all, and the price never moved — every
  /// repair came straight out of the profit.
  /// The shop's own phone goes to the bench as a job in Repairs: the
  /// technician is told, and the checklist is ticked there like any job.
  Future<void> _sendToRepair(BuildContext context, SecondHandRepository repo) =>
      sendStockToRepair(context, device);

  Future<void> _repairDone(
    BuildContext context,
    SecondHandRepository repo,
  ) async {
    // Its job in Repairs, if it went through one: the checks come first,
    // then that job is closed with the phone.
    final service = context.read<ServiceRepository>();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final job = service.orders
        .where((o) => o.stockDeviceId == device.id && !o.closed)
        .firstOrNull;
    if (job != null) {
      final check = canComplete(job, checklistItems: service.checklistItems);
      if (!check.allowed) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.stockRepairNeedsChecks),
              action: SnackBarAction(
                label: l10n.openSaved,
                onPressed: () => router.go('/service/${job.id}'),
              ),
            ),
          );
        return;
      }
    }
    // What its job in Repairs used (stock parts, material, outside labour)
    // went into this phone: it goes on the phone's cost, once.
    final costJob = jobNotYetCosted(device, service.orders);
    final fromJob = costJob == null ? null : jobRepairCost(costJob);
    final result = await showInputSheet<(String, num, num)>(
      context: context,
      builder: (_) => _RepairDoneSheet(
        device: device,
        showMargins: canSeeMargins(context),
        fromJob: fromJob,
        jobWork: (job ?? costJob)?.complaints ?? const [],
      ),
    );
    if (result == null || !context.mounted) return;
    final (what, cost, price) = result;
    await _run(context, () async {
      await repo.save(
        device.copyWith(
          repairs: [
            ...device.repairs,
            ?fromJob,
            if (cost > 0) RepairCost(description: what, amount: cost),
          ],
          askingPrice: price,
        ),
      );
      await repo.setRepairing(device.id, repairing: false);
      if (job != null) await service.complete(job.id);
    }, context.l10n.backOnTheShelf);
  }

  Future<void> _paySeller(
    BuildContext context,
    SecondHandRepository repo,
  ) async {
    final paid = await showInputSheet<(num, String)>(
      context: context,
      builder: (_) => _PaySellerSheet(owed: device.owedToSeller),
    );
    if (paid == null || !context.mounted) return;
    final (amount, method) = paid;
    // Added to the record as it stands now, not to the copy on this screen.
    await _run(
      context,
      () => repo.addSellerPayment(
        device.id,
        SellerPayment(amount: amount, method: method, at: DateTime.now()),
      ),
      context.l10n.paidSeller,
    );
  }

  Future<void> _markSold(
    BuildContext context,
    SecondHandRepository repo,
  ) async {
    final sold = await showInputSheet<(num, String)>(
      context: context,
      builder: (_) => _SoldPriceDialog(askingPrice: device.askingPrice),
    );
    if (sold == null || !context.mounted) return;
    final (price, method) = sold;
    // How it was paid goes on the record, so Reports count the money in.
    await _run(
      context,
      () => repo.markSold(device.id, soldPrice: price, method: method),
      context.l10n.markedSold,
    );
  }

  /// Assign a label, or print the one this handset already has again.
  ///
  /// A record that already has a label keeps its number: a second number for
  /// one handset is a second sticker that resolves somewhere the first did
  /// not. So this either assigns or reprints, never both.
  /// "Printing…" over the screen while the label goes out.
  Future<void> _label(BuildContext context) => whileBusy(
    context,
    _sendLabel(context),
    label: context.l10n.printingNow,
    onCancel: () {},
  );

  Future<void> _sendLabel(BuildContext context) async {
    final labels = context.read<LabelRepository>();
    final printer = context.read<PrintServer>();
    final messenger = ScaffoldMessenger.of(context);

    final assignment = await labels.assign(
      LabelTargetKind.secondHand,
      device.id,
    );
    if (!assignment.ok) {
      messenger.showSnackBar(SnackBar(content: Text(assignment.error!)));
      return;
    }
    final entry = assignment.entry!;
    if (assignment.alreadyLabelled) {
      await labels.markReprinted(entry.number);
    }

    final view = labels.resolve(entry.number);
    if (!context.mounted) return;
    final printL10n = context.l10n;
    final result = await printer.printLabel(
      LabelPrintJob(
        number: entry.number,
        title: view?.title ?? device.title,
        subtitle: view?.subtitle ?? '',
        price: view?.price ?? device.askingPrice,
        imei: device.imei,
        grade: device.grade ?? '',
      ),
    );

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.sent
              ? assignment.alreadyLabelled
                    ? printL10n.labelSentAgain('${entry.number}')
                    : printL10n.labelAssignedSent('${entry.number}')
              // The number is assigned either way: a failed print is not a failed
              // assignment, and reassigning would burn a second number.
              : printL10n.labelStillIs(
                  printErrorText(printL10n, result.error!),
                  '${entry.number}',
                ),
        ),
      ),
    );
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String done,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    try {
      await action();
      if (done.isNotEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(done)));
      }
    } on SoldDeviceLocked catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ruleTextIn(lang, plainError(e)))),
      );
    } on SellerPaymentRefused catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ruleTextIn(lang, e.message))),
      );
    }
  }
}

/// The dialog owns its own controller.
///
/// It has to: the dialog's widgets keep rebuilding while the route animates
/// out, so a controller disposed by the caller the moment it pops is used
/// after being disposed.
class _SoldPriceDialog extends StatefulWidget {
  const _SoldPriceDialog({required this.askingPrice});

  final num askingPrice;

  @override
  State<_SoldPriceDialog> createState() => _SoldPriceDialogState();
}

class _SoldPriceDialogState extends State<_SoldPriceDialog> {
  late final _controller = TextEditingController(
    text: widget.askingPrice.toString(),
  );

  /// How the money came in: it is money in on the Reports page.
  String _method = 'Cash';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InputSheet(
      title: Text(context.l10n.whatDidItGoOutAt),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          TextField(
            textInputAction: TextInputAction.next,
            key: const Key('sold-price'),
            inputFormatters: moneyInput(),
            controller: _controller,
            keyboardType: moneyKeyboard,
            decoration: InputDecoration(labelText: context.l10n.soldPrice),
          ),
          Text(
            context.l10n.soldHowPaid,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          ChoiceRow<String>(
            key: const Key('sold-how'),
            values: const ['Cash', 'UPI'],
            selected: _method,
            labelOf: (m) => shopValue(context, m),
            keyOf: (m) => Key('sold-how-$m'),
            onPicked: (m) => setState(() => _method = m),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          // The asking price is only the default. What it actually went out at
          // is the figure Reports may use, so it is asked for every time.
          onPressed: () =>
              Navigator.of(context).pop((asAmount(_controller.text), _method)),
          child: Text(context.l10n.markSold),
        ),
      ],
    );
  }
}

/// A phone being repaired: its job in Repairs, with one button to it. A phone
/// marked as being repaired that has no job (the old switch did that) says so
/// and offers to make the job, so every phone on the bench is somewhere in
/// Repairs.
class _BenchCard extends StatelessWidget {
  const _BenchCard({required this.device});

  final SecondHandDevice device;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final job = context
        .watch<ServiceRepository>()
        .orders
        .where((o) => o.stockDeviceId == device.id && !o.closed)
        .firstOrNull;
    final theme = Theme.of(context);
    return Card(
      key: const Key('bench-card'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FactIcon(
                  SolarIconsOutline.sledgehammer,
                  meaning: l10n.benchTitle,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.benchTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        job == null
                            ? l10n.benchNoJob
                            : [
                                shopValue(context, job.status),
                                job.technician.isEmpty
                                    ? l10n.benchNoTechnician
                                    : job.technician,
                                if (job.expectedCompletionAt != null)
                                  '${l10n.promised}: ${formatDay(job.expectedCompletionAt!)}',
                              ].join(' · '),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: Key(job == null ? 'make-repair-job' : 'open-repair-job'),
              onPressed: job == null
                  ? () => sendStockToRepair(context, device)
                  : () => context.go('/service/${job.id}'),
              icon: Icon(
                job == null
                    ? SolarIconsOutline.addCircle
                    : SolarIconsOutline.squareArrowRightUp,
                size: 18,
              ),
              label: Text(job == null ? l10n.benchMakeJob : l10n.benchOpenJob),
            ),
          ],
        ),
      ),
    );
  }
}

/// The other phones bought from this seller at the same time, and a way to
/// buy one more from them.
class _BatchCard extends StatelessWidget {
  const _BatchCard({required this.device, required this.batch});

  final SecondHandDevice device;
  final List<SecondHandDevice> batch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final others = [
      for (final d in batch)
        if (d.id != device.id) d,
    ];
    final add = AddAnotherButton(
      key: const Key('batch-add'),
      label: l10n.buyAnotherFromSeller,
      onPressed: () => openPurchaseSheet(context, sameSellerAs: device),
    );
    // Alone: just the button. With other phones: the list, then the button.
    if (others.isEmpty) {
      return KeyedSubtree(key: const Key('batch-card'), child: add);
    }
    return Card(
      key: const Key('batch-card'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.boughtTogether,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              l10n.boughtTogetherCount(batch.length),
              style: theme.textTheme.bodySmall,
            ),
            for (final d in others)
              ListTile(
                key: Key('batch-${d.id}'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(SolarIconsOutline.smartphone),
                title: Text(d.title),
                // What was paid is cost: not for staff (report 2 #1).
                subtitle: canSeeMargins(context)
                    ? Text(rupees(d.purchasePrice))
                    : null,
                trailing: const Icon(SolarIconsOutline.altArrowRight),
                onTap: () => _open(context, d),
              ),
            const SizedBox(height: 8),
            add,
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, SecondHandDevice d) {
    if (GoRouter.maybeOf(context) != null) {
      openPage(context, '/inventory/second-hand/${d.id}');
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider<SecondHandRepository>.value(
            value: context.read<SecondHandRepository>(),
            child: SecondHandDetailScreen(id: d.id),
          ),
        ),
      );
    }
  }
}

/// The seller's declaration as it was made: agreed and when, the ID checked,
/// the ID card photos (loaded when tapped) and the signature itself. Before,
/// the page only said "Signed: Yes".
class _DeclarationCard extends StatelessWidget {
  const _DeclarationCard({required this.device});

  final SecondHandDevice device;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final agreed = device.agreementAcceptedAt;
    final sign = device.sellerSignature ?? '';
    final png = signatureFromDataUrl(sign);
    Widget tick(bool ok, String text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(
            ok ? SolarIconsBold.checkCircle : SolarIconsOutline.closeCircle,
            size: 20,
            color: ok ? AppTheme.action : theme.colorScheme.error,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
    final Widget? image = png != null
        ? Image.memory(png, fit: BoxFit.contain)
        : sign.startsWith('fs://')
        ? ShopPhotoImage(sign, fit: BoxFit.contain)
        : sign.startsWith('http')
        ? Image.network(sign, fit: BoxFit.contain)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Card(
          key: const Key('declaration-card'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.declarationTitle, style: theme.textTheme.titleSmall),
                tick(
                  agreed != null,
                  agreed == null
                      ? l10n.notAgreed
                      : l10n.agreedOn(formatDay(agreed)),
                ),
                tick(
                  device.idWasChecked,
                  device.idWasChecked ? l10n.idCheckedTitle : l10n.idNotChecked,
                ),
                const SizedBox(height: 12),
                Text(l10n.signed, style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppTheme.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const Key('declaration-signature'),
                    onTap: image == null
                        ? null
                        : () => Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute<void>(
                              fullscreenDialog: true,
                              builder: (_) => Scaffold(
                                backgroundColor: Colors.white,
                                appBar: AppBar(title: Text(l10n.signed)),
                                body: Center(
                                  child: InteractiveViewer(
                                    maxScale: 4,
                                    child: image,
                                  ),
                                ),
                              ),
                            ),
                          ),
                    child: SizedBox(
                      height: 110,
                      width: double.infinity,
                      child: image != null
                          ? Padding(
                              padding: const EdgeInsets.all(8),
                              child: image,
                            )
                          : Center(
                              child: Text(
                                l10n.notSigned,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        PhotoStrip(
          keyPrefix: 'idcard-photo',
          title: l10n.idCardPhotosTitle,
          photos: device.idCardPhotos,
          slots: 2,
        ),
        // More ID proofs and the seller's own photo (fix prompt 108, B5, B6).
        for (final (i, e) in device.extraIds.indexed)
          if (e.photo.isNotEmpty)
            PhotoStrip(
              keyPrefix: 'extra-id-photo-$i',
              title: e.type.isEmpty
                  ? l10n.extraIdTitle(i + 2)
                  : '${l10n.extraIdTitle(i + 2)} · ${shopValue(context, e.type)}',
              photos: [e.photo],
              slots: 1,
            ),
        if (device.sellerPhoto.isNotEmpty)
          PhotoStrip(
            keyPrefix: 'seller-photo',
            title: l10n.sellerLivePhoto,
            photos: [device.sellerPhoto],
            slots: 1,
          ),
      ],
    );
  }
}

class _RepairDoneSheet extends StatefulWidget {
  const _RepairDoneSheet({
    required this.device,
    required this.showMargins,
    this.fromJob,
    this.jobWork = const [],
  });

  final SecondHandDevice device;
  final bool showMargins;

  /// The cost of the phone's own repair job, added to it on save.
  final RepairCost? fromJob;

  /// The faults its repair job was made for: already the answer to "what
  /// was done", so they start picked instead of being asked again.
  final List<String> jobWork;

  @override
  State<_RepairDoneSheet> createState() => _RepairDoneSheetState();
}

class _RepairDoneSheetState extends State<_RepairDoneSheet> {
  /// What was done: picked from the shop's issues list, never typed.
  late List<String> _what = [...widget.jobWork];
  final _cost = TextEditingController();

  /// What the repair job already put on the phone.
  num get _jobCost => widget.fromJob?.amount ?? 0;

  late final _price = TextEditingController(
    text: _money(widget.device.askingPrice + _jobCost),
  );

  /// The price follows the cost until somebody types a price of their own.
  bool _priceTouched = false;
  String? _whatError;
  String? _priceError;

  static String _money(num v) => v == 0 ? '' : v.toString();

  @override
  void dispose() {
    _cost.dispose();
    _price.dispose();
    super.dispose();
  }

  void _costChanged(String _) {
    if (!_priceTouched) {
      _price.text = _money(
        widget.device.askingPrice + _jobCost + asAmount(_cost.text),
      );
    }
    setState(() {});
  }

  void _save() {
    final l10n = context.l10n;
    final cost = asAmount(_cost.text);
    final price = asAmount(_price.text);
    setState(() {
      _whatError = cost > 0 && _what.isEmpty ? l10n.repairDoneWhatNeeded : null;
      _priceError = price <= 0 ? l10n.repairDonePriceNeeded : null;
    });
    if (_whatError != null || _priceError != null) return;
    Navigator.of(context).pop((_what.join(', '), cost, price));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final cost = asAmount(_cost.text);
    final costNow = widget.device.costing.totalCost + _jobCost + cost;
    final profit = asAmount(_price.text) - costNow;
    return InputSheet(
      title: Text(l10n.repairDoneTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The same list as Take in a repair (Settings > Complaint
          // types): one list, tapped, not typed.
          Text(
            l10n.repairDoneWhat,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          IssuePicker(
            key: const Key('repair-done-what'),
            keyPrefix: 'repair-work',
            picked: _what,
            error: _whatError,
            onChanged: (v) => setState(() {
              _what = v;
              _whatError = null;
            }),
          ),
          const SizedBox(height: 12),
          if (widget.showMargins && widget.fromJob != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
              child: Text(
                l10n.repairDoneFromJob(rupees(_jobCost)),
                key: const Key('repair-done-from-job'),
              ),
            ),
          TextField(
            key: const Key('repair-done-cost'),
            controller: _cost,
            keyboardType: keyboardFor('askingPrice'),
            inputFormatters: inputRuleFor('askingPrice'),
            textInputAction: TextInputAction.next,
            onChanged: _costChanged,
            decoration: InputDecoration(
              labelText: widget.fromJob == null
                  ? l10n.repairDoneCost
                  : l10n.repairDoneOtherCost,
              prefixIcon: boxIcon(const Icon(SolarIconsOutline.bill)),
              prefixText: '₹ ',
            ),
          ),
          if (widget.showMargins)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(
                l10n.repairDoneCostNow(rupees(costNow)),
                key: const Key('repair-done-cost-now'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('repair-done-price'),
            controller: _price,
            keyboardType: keyboardFor('askingPrice'),
            inputFormatters: inputRuleFor('askingPrice'),
            onChanged: (_) => setState(() => _priceTouched = true),
            decoration: InputDecoration(
              labelText: l10n.repairDonePrice,
              prefixIcon: boxIcon(const Icon(SolarIconsOutline.tagPrice)),
              prefixText: '₹ ',
              helperText: _priceTouched ? null : l10n.repairDonePriceHint,
              helperMaxLines: 2,
              errorText: _priceError,
            ),
          ),
          if (widget.showMargins)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: Row(
                children: [
                  Icon(
                    SolarIconsOutline.graphUp,
                    size: 20,
                    color: profit < 0
                        ? theme.colorScheme.error
                        : AppTheme.action,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.repairDoneProfit(rupees(profit)),
                      key: const Key('repair-done-profit'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: profit < 0 ? theme.colorScheme.error : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        FilledButton.icon(
          key: const Key('repair-done-save'),
          onPressed: _save,
          icon: const Icon(SolarIconsOutline.checkCircle),
          label: Text(l10n.repairDoneSave),
        ),
      ],
    );
  }
}

/// Pay the seller what is left, or part of it.
class _PaySellerSheet extends StatefulWidget {
  const _PaySellerSheet({required this.owed});

  final num owed;

  @override
  State<_PaySellerSheet> createState() => _PaySellerSheetState();
}

class _PaySellerSheetState extends State<_PaySellerSheet> {
  late final _amount = TextEditingController(
    text: formatIndianNumber(widget.owed),
  );
  String _method = 'Cash';
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.paySellerTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('pay-seller-amount'),
            controller: _amount,
            keyboardType: moneyKeyboard,
            inputFormatters: moneyInput(),
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              label: FieldLabel(l10n.amount, required: true),
              prefixIcon: const Icon(Icons.currency_rupee, size: 20),
              errorText: _error,
              helperText: l10n.owedToSellerLine(rupees(widget.owed)),
            ),
          ),
          const SizedBox(height: 10),
          ChoiceRow<String>(
            values: const ['Cash', 'UPI'],
            selected: _method,
            labelOf: (m) => shopValue(context, m),
            onPicked: (m) => setState(() => _method = m),
          ),
        ],
      ),
      actions: [
        FilledButton.icon(
          key: const Key('pay-seller-save'),
          onPressed: () {
            final amount = asAmount(_amount.text);
            if (amount <= 0) {
              setState(() => _error = l10n.amountNeeded);
              return;
            }
            if (amount > widget.owed) {
              setState(
                () => _error = l10n.paySellerTooMuch(rupees(widget.owed)),
              );
              return;
            }
            Navigator.of(context).pop((amount, _method));
          },
          icon: const Icon(SolarIconsOutline.banknote),
          label: Text(l10n.paySeller),
        ),
      ],
    );
  }
}

/// "Sold before on 12/10/2026: open that record" when this phone (by either
/// IMEI) was sold by the shop earlier. Older records are asked for once.
class _SoldBefore extends StatefulWidget {
  const _SoldBefore({required this.device});

  final SecondHandDevice device;

  @override
  State<_SoldBefore> createState() => _SoldBeforeState();
}

class _SoldBeforeState extends State<_SoldBefore> {
  List<SecondHandDevice> _older = const [];
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    final repo = context.read<SecondHandRepository>();
    if (repo.liveSince == null) return;
    for (final n in {widget.device.imei, widget.device.imei2}) {
      if (n.trim().isEmpty) continue;
      repo
          .fetchOlder(imei: n)
          .then((d) {
            if (mounted) setState(() => _older = [..._older, ...d]);
          })
          .catchError((Object _) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SecondHandRepository>();
    final before = soldBefore(widget.device, [...repo.devices, ..._older]);
    if (before == null) return const SizedBox.shrink();
    final when = before.soldAt ?? before.purchasedAt ?? before.createdAt;
    return Card(
      key: const Key('sold-before'),
      child: ListTile(
        leading: const Icon(SolarIconsOutline.history),
        title: Text(
          context.l10n.soldBeforeOn(when == null ? '' : formatDay(when)),
        ),
        trailing: const Icon(SolarIconsOutline.altArrowRight),
        onTap: () => openPage(context, '/inventory/second-hand/${before.id}'),
      ),
    );
  }
}

/// The top of the page (layout B): the photos, big and swipeable, with the
/// summary card standing over their bottom edge.
class _Hero extends StatefulWidget {
  const _Hero({required this.device});

  final SecondHandDevice device;

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final device = widget.device;
    final l10n = context.l10n;
    final c = context.shopColors;
    const heroHeight = 230.0;
    final photos = device.photos;
    final grade = device.grade;
    final gradeColour = switch (grade) {
      'A' || 'A+' => c.good,
      'B' => c.wait,
      null => c.done,
      _ => c.stop,
    };
    final now = DateTime.now();
    final days = device.isSold ? null : daysInStock(device, now);
    final costing = device.costing;
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: heroHeight,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: ColoredBox(
              color: Forest.surfaceMuted,
              child: photos.isEmpty
                  ? const Center(
                      child: Icon(
                        SolarIconsOutline.smartphone,
                        size: 64,
                        color: Color(0xFF8A968D),
                      ),
                    )
                  : Stack(
                      children: [
                        PageView(
                          key: const Key('device-hero'),
                          onPageChanged: (i) => setState(() => _page = i),
                          children: [for (final p in photos) ShopPhotoImage(p)],
                        ),
                        if (photos.length > 1)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 40,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < photos.length; i++)
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2.5,
                                    ),
                                    width: i == _page ? 16 : 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: i == _page
                                          ? Forest.forest900
                                          : Colors.white70,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, heroHeight - 28, 10, 0),
          child: Material(
            key: const Key('device-summary'),
            color: Forest.surface,
            elevation: 2,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          device.title,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                      ),
                      if (grade != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: gradeColour,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            grade,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StateChip(status: device.status),
                      // How long it has sat here; amber after 30 days.
                      if (days != null)
                        StatusPill(
                          l10n.stockDays(days),
                          color: isStale(device, now) ? c.wait : c.done,
                          soft: isStale(device, now) ? c.waitSoft : c.doneSoft,
                          icon: SolarIconsOutline.clockCircle,
                        ),
                      if (device.labelNumber != null)
                        Text(
                          l10n.labelNamed('${device.labelNumber}'),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Forest.ink600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            rupees(
                              device.isSold
                                  ? device.soldPrice
                                  : costing.askingPrice,
                            ),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      if (canSeeMargins(context)) ...[
                        const SizedBox(width: 8),
                        ProfitPill(
                          profit:
                              costing.realisedProfit ?? costing.expectedProfit,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One section folded to a line: its name, a short answer, and an arrow.
/// A tap opens the section's full card; the arrow on it folds it again.
class _Fold extends StatefulWidget {
  const _Fold({
    required this.keyName,
    required this.title,
    required this.summary,
    required this.child,
    this.danger = false,
  });

  final String keyName;
  final String title;
  final String summary;
  final Widget child;

  /// The answer in red: something is missing (not signed, faults).
  final bool danger;

  @override
  State<_Fold> createState() => _FoldState();
}

class _FoldState extends State<_Fold> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.shopColors;
    if (_open) {
      return Stack(
        children: [
          widget.child,
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              key: Key('fold-${widget.keyName}-close'),
              tooltip: widget.title,
              icon: const Icon(SolarIconsOutline.altArrowUp, size: 20),
              onPressed: () => setState(() => _open = false),
            ),
          ),
        ],
      );
    }
    // The page's own 12 gap sits between rows; none is added here.
    return Padding(
      padding: EdgeInsets.zero,
      child: Material(
        color: Forest.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: Key('fold-${widget.keyName}'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _open = true),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 12, 15),
            child: Row(
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 13,
                      color: widget.danger ? c.stop : Forest.ink600,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  SolarIconsOutline.altArrowRight,
                  size: 18,
                  color: widget.danger ? c.stop : Forest.ink600,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
