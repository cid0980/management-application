import '../../widgets/lock_card.dart';
import '../../../domain/inventory/cost_check.dart';
import '../../widgets/cost_check.dart';

import 'package:solar_icons/solar_icons.dart';

import '../../../domain/inventory/imei_reuse.dart';
import '../../../l10n/value_labels.dart';
import '../../../domain/common/dates.dart';
import '../../../data/firestore_errors.dart';
import '../../../data/offline_write.dart' show NeedsInternet;
import '../../../l10n/rule_messages.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import '../../widgets/money_ledger.dart';

import '../../widgets/detail_layout.dart';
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
import '../../widgets/record_label.dart';
import '../../widgets/shop_ui.dart';
import '../../../domain/inventory/stock_list.dart';
import '../../widgets/empty_state.dart';
import '../../../data/print_server.dart';
import '../../../data/second_hand_repository.dart';
import '../../../domain/inventory/purchase_costing.dart';
import '../../../domain/common/money.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/inventory/stock_repair.dart';
import '../../../domain/service/intake_condition.dart';
import '../../../domain/labels/label_target.dart';
import '../../theme/app_theme.dart';
import '../../theme/forest.dart';
import 'second_hand_form_sheet.dart';
import '../service/intake_parts.dart' show conditionLabel;
import 'send_stock_to_repair.dart';
import 'pay_seller.dart';
import 'print_declaration.dart';
import '../../widgets/issue_picker.dart';
import '../../../data/service_repository.dart';
import '../../../domain/service/order_validation.dart';
import 'stock_badges.dart';
import 'locked_phone.dart' show lockNamesOf;
import '../suppliers/supplier_detail_screen.dart' show openSupplier;
import '../../../l10n/l10n.dart';
import '../../widgets/contact_buttons.dart' show shopNameOf;
import '../../widgets/margins.dart';
import '../sales/sale_form_sheet.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/busy.dart';
import '../../widgets/label_print_sheet.dart';
import '../../../domain/printing/sticker_layout.dart';
import '../../widgets/loading.dart';
import '../../theme/label_above_border.dart' show boxIcon;
import '../../widgets/page_buttons.dart';
import '../../widgets/pay_row.dart';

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

    return Scaffold(
      body: DetailList(
        // Folded rows sit closer than full cards (layout B).
        gap: 8,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          // Layout B (owner's pick, 2026-12-13): the photo on top, the
          // summary card over its edge, then each section folded to a line.
          _Hero(device: device),
          FactBoxes([
            if (device.ram.isEmpty && device.rom.isEmpty)
              (context.l10n.fieldVariant, device.variant, danger: false),
            (context.l10n.optionRam, device.ram, danger: false),
            (context.l10n.stkStorage, device.rom, danger: false),
            (context.l10n.colour, device.colour, danger: false),
          ]),
          NightAmount(
            keyName: 'money',
            label: device.isSold && !device.givenBack
                ? context.l10n.soldPrice
                : context.l10n.fieldAskingPrice,
            amount: device.needsPrice
                ? context.l10n.noPriceYet
                : rupees(
                    device.isSold && !device.givenBack
                        ? device.soldPrice
                        : device.costing.askingPrice,
                  ),
            side: [
              if (canSeeMargins(context)) ...[
                Text(
                  '${context.l10n.totalCost} ${rupees(device.costing.totalCost)}',
                ),
                if (!device.needsPrice) ...[
                  const SizedBox(height: 4),
                  ProfitPill(
                    profit:
                        device.costing.realisedProfit ??
                        device.costing.expectedProfit,
                  ),
                ],
              ],
            ],
            child: _MoneyCard(device: device),
          ),
          if (device.sellerName.isNotEmpty || device.sellerPhone.isNotEmpty)
            PersonCard(
              role: context.l10n.seller,
              name: device.sellerName,
              phone: device.sellerPhone,
              message: context.l10n.waHello(
                device.sellerName,
                shopNameOf(context),
              ),
              nameKey: const Key('seller-name-open'),
              onOpen: (device.sellerCustomerId ?? '').isEmpty
                  ? null
                  : () => _openRoute(
                      context,
                      '/customers/${device.sellerCustomerId}',
                    ),
            ),
          _OwedLine(device: device),
          // The laptop check found it locked when it was bought (P7).
          _LocksLine(device: device),
          // On the bench: where the job is, and the way to it.
          if (device.isBeingRepaired) _BenchCard(device: device),
          // The same phone, sold before and bought again (fix prompt 108, B7).
          _SoldBefore(device: device),
          _BatchCard(device: device, batch: batchOf(device, repo.devices)),
          FactGrid(
            imei: device.imei,
            cells: [
              FactCell(
                context.l10n.condition,
                computed.faults.isEmpty
                    ? context.l10n.noFaults
                    : context.l10n.faultsFound(computed.faults.join(', ')),
                danger: computed.faults.isNotEmpty,
                keyName: 'condition',
                child: FactBlock(
                  context.l10n.condition,
                  icon: SolarIconsOutline.clipboardCheck,
                  {
                    context.l10n.storedGrade:
                        device.grade ?? context.l10n.notGraded,
                    if (device.batteryHealth != null)
                      context.l10n.batteryHealthLabel.replaceAll(
                        ' %',
                        '',
                      ): context.l10n.batteryHealthValue(
                        device.batteryHealth!,
                      ),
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
              FactCell(
                context.l10n.lock,
                device.lockType == kScreenLockNone
                    ? context.l10n.lockNone
                    : shopValue(context, device.lockType),
                keyName: 'lock',
                child: LockCard(type: device.lockType, value: device.lockValue),
              ),
            ],
          ),
          FoldGroup(
            children: [
              FoldRow(
                keyName: 'device',
                icon: SolarIconsOutline.smartphone,
                title: context.l10n.device,
                summary: isUntestable(device.cameIn)
                    ? conditionLabel(context, device.cameIn)
                    : device.brand,
                child: FactBlock(
                  context.l10n.device,
                  icon: SolarIconsOutline.smartphone,
                  {
                    if (isUntestable(device.cameIn))
                      context.l10n.buyCameIn: conditionLabel(
                        context,
                        device.cameIn,
                      ),
                    context.l10n.brand: device.brand,
                    context.l10n.model: device.model,
                    if (device.ram.isNotEmpty)
                      context.l10n.optionRam: device.ram,
                    if (device.rom.isNotEmpty)
                      context.l10n.optionRom: device.rom,
                    // A record from before RAM and storage were asked apart.
                    if (device.ram.isEmpty && device.rom.isEmpty)
                      context.l10n.fieldVariant: device.variant,
                    context.l10n.colour: device.colour,
                    'IMEI': device.imei,
                    if (device.imei2.isNotEmpty)
                      context.l10n.imei2: device.imei2,
                    if (device.serial.isNotEmpty)
                      context.l10n.serial: device.serial,
                  },
                ),
              ),
              if (device.repairs.isNotEmpty)
                FoldRow(
                  keyName: 'repairs',
                  icon: SolarIconsOutline.sledgehammer,
                  title: context.l10n.repairs,
                  summary: '${device.repairs.length}',
                  // A list, not a map by name: two lines with the same name are
                  // two lines (P2). A line from a job in Repairs opens it.
                  child: _RepairLines(device: device),
                ),
              FoldRow(
                keyName: 'seller',
                icon: SolarIconsOutline.user,
                title: context.l10n.seller,
                summary: device.sellerName.isNotEmpty
                    ? device.sellerName
                    : device.sellerPhone,
                child: _WithLinks(
                  block: FactBlock(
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
                        context.l10n.purchaseDate: formatDay(
                          device.purchasedAt!,
                        ),
                      if (device.givenBackAt case final back?)
                        context.l10n.exchangeStateBack: formatDay(back),
                      context.l10n.idProof: device.sellerIdProof.isNotEmpty
                          ? device.sellerIdProof
                          : device.hasIdProof
                          ? context.l10n.idProofPhotosOnly
                          : device.sellerHadNoId
                          ? context.l10n.sellerNoIdLine
                          : context.l10n.notRecorded,
                      // Who at the shop bought it in (P11).
                      if (device.addedByName.isNotEmpty)
                        context.l10n.shdBoughtInBy: device.addedByName,
                    },
                  ),
                  links: [
                    // The seller's page in Customers (P4).
                    if ((device.sellerCustomerId ?? '').isNotEmpty)
                      _OpenLink(
                        keyName: 'seller-open-customer',
                        label: context.l10n.openTheCustomer,
                        onTap: () => _openRoute(
                          context,
                          '/customers/${device.sellerCustomerId}',
                        ),
                      ),
                    // The bill it was given in exchange on.
                    if (device.exchangeSaleId.isNotEmpty)
                      _OpenLink(
                        keyName: 'exchange-open-bill',
                        label: context.l10n.shdOpenBill,
                        onTap: () => _openRoute(
                          context,
                          '/sales/${device.exchangeSaleId}',
                        ),
                      ),
                    // The supplier's page (P10).
                    if (device.supplier.isNotEmpty)
                      _OpenLink(
                        keyName: 'seller-open-supplier',
                        label: context.l10n.shdOpenSupplier,
                        onTap: () => openSupplier(context, device.supplier),
                      ),
                  ],
                ),
              ),
              // Sold: when, for how much, to whom and on which bill (P3).
              if (device.isSold && !device.givenBack)
                FoldRow(
                  keyName: 'sold',
                  icon: SolarIconsOutline.bag4,
                  title: context.l10n.stateSold,
                  summary: device.buyerName.isNotEmpty
                      ? device.buyerName
                      : device.soldAt == null
                      ? rupees(device.soldPrice)
                      : formatDay(device.soldAt!),
                  child: _WithLinks(
                    block: FactBlock(
                      context.l10n.stateSold,
                      icon: SolarIconsOutline.bag4,
                      {
                        if (device.soldAt != null)
                          context.l10n.stkDate: formatDay(device.soldAt!),
                        if (device.soldPrice != null)
                          context.l10n.soldPrice: rupees(device.soldPrice),
                        if (device.soldMethod.isNotEmpty)
                          context.l10n.soldElsewhere: shopValue(
                            context,
                            device.soldMethod,
                          ),
                        if (device.soldNote.isNotEmpty)
                          context.l10n.payNote: device.soldNote,
                        context.l10n.customer: device.buyerName,
                        context.l10n.shopPhone: device.buyerPhone,
                      },
                    ),
                    links: [
                      if (device.buyerCustomerId.isNotEmpty)
                        _OpenLink(
                          keyName: 'sold-open-customer',
                          label: context.l10n.openTheCustomer,
                          onTap: () => _openRoute(
                            context,
                            '/customers/${device.buyerCustomerId}',
                          ),
                        ),
                      if (device.saleId.isNotEmpty)
                        _OpenLink(
                          keyName: 'sold-open-bill',
                          label: context.l10n.shdOpenBill,
                          onTap: () =>
                              _openRoute(context, '/sales/${device.saleId}'),
                        ),
                    ],
                  ),
                ),
              // Adding or removing a photo works as before, from here.
              FoldRow(
                keyName: 'photos',
                icon: SolarIconsOutline.gallery,
                title: context.l10n.photos,
                // Only the photos it has: an empty slot is not a photo (P1).
                summary: '${device.photoCount}',
                child: PhotoStrip(
                  keyPrefix: 'device-photo',
                  photos: device.photos,
                  slots: 2,
                  onAdd: device.isSold
                      ? null
                      : (url) {
                          // Onto the record as it is now (a batch from the
                          // gallery adds one after another), into its first
                          // empty slot, so the form still has it on the next
                          // edit (P1).
                          final now = repo.byId(device.id) ?? device;
                          return repo.save(
                            now.copyWith(
                              photos: withPhotoAdded(now.photos, url),
                            ),
                            opened: now,
                          );
                        },
                ),
              ),
              // What the seller signed and showed: the proof, not a yes/no.
              FoldRow(
                keyName: 'declaration',
                icon: SolarIconsOutline.penNewSquare,
                title: context.l10n.declarationTitle,
                summary: (device.sellerSignature ?? '').isEmpty
                    ? context.l10n.notSigned
                    : context.l10n.signed,
                danger: (device.sellerSignature ?? '').isEmpty,
                child: _DeclarationCard(device: device),
              ),
              if (device.notes.isNotEmpty)
                FoldRow(
                  keyName: 'notes',
                  icon: SolarIconsOutline.document,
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
        ],
      ),
      bottomNavigationBar: _Actions(device: device),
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
              device.isSold && !device.givenBack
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
                      device.isSold && !device.givenBack
                          ? device.soldPrice
                          : costing.askingPrice,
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
                      note: p.note,
                    ),
                ],
                totalLabel: context.l10n.paidToSeller,
                remainingLabel: context.l10n.ledgerStillToPay,
                remaining: device.owedToSeller,
              ),
              const Divider(height: 24),
              line(context.l10n.repairs, rupees(costing.repairTotal)),
              line(context.l10n.otherCosts, rupees(costing.otherCost)),
              // What each was for, when it was said.
              for (final c in device.otherCostLines)
                if (c.description.isNotEmpty)
                  line(
                    '  ${c.description}',
                    rupees(c.amount),
                    style: theme.textTheme.bodySmall,
                  ),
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

/// The red line of a part-paid purchase: what the seller is still owed.
/// Tapping it opens the same Pay seller sheet as More > Pay seller.
class _OwedLine extends StatelessWidget {
  const _OwedLine({required this.device});

  final SecondHandDevice device;

  @override
  Widget build(BuildContext context) {
    // Owner only, like the Owed to sellers page (flow review 20): it shows
    // part of what the phone cost, and paying is money out of the drawer.
    if (device.owedToSeller <= 0 || !isShopAdmin(context)) {
      return const SizedBox.shrink();
    }
    final color = Theme.of(context).colorScheme.error;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TapPill(
        key: const Key('owed-to-seller-pay'),
        onTap: () => paySeller(context, device),
        ink: color,
        ground: color.withValues(alpha: 0.08),
        label: context.l10n.owedToSellerLine(rupees(device.owedToSeller)),
        child: Text(
          context.l10n.owedToSellerLine(rupees(device.owedToSeller)),
          key: const Key('owed-to-seller'),
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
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
  const _Actions({required this.device});

  final SecondHandDevice device;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<SecondHandRepository>();
    final l10n = context.l10n;
    // Paying the seller and selling without a bill are the owner's, like
    // the Owed to sellers page (flow review 19 and 20).
    final owner = isShopAdmin(context);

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
        // No selling price yet (owner, 2026-12-21): an admin sets it here,
        // in the Buy form's Money step; staff are told it waits. "Make a
        // bill" comes back once it has a price.
        : device.needsPrice && isShopAdmin(context, listen: false)
        ? StepAction(
            key: 'phone-set-price',
            icon: SolarIconsOutline.tagPrice,
            label: l10n.setThePrice,
            positive: true,
            onTap: () =>
                openPurchaseSheet(context, existing: device, atPrice: true),
          )
        : device.needsPrice
        ? StepAction(
            key: 'phone-waits-for-price',
            icon: SolarIconsOutline.tagPrice,
            label: l10n.waitsForOwnersPrice,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.waitsForOwnersPriceHelp)),
            ),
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
        if (owner && device.owedToSeller > 0)
          MoreAction(
            key: 'pay-seller',
            icon: SolarIconsOutline.banknote,
            label: l10n.paySeller,
            onTap: () => _paySeller(context),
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
        // this shop. Owner only, and only when a bill could sell it: not on
        // the bench and with a selling price (flow review 19, R-114).
        if (owner && device.isSellable)
          MoreAction(
            key: 'sold-without-bill',
            icon: SolarIconsOutline.shop_2,
            label: l10n.soldElsewhere,
            destructive: true,
            onTap: () => _markSold(context, repo),
          ),
        // Sold elsewhere by mistake: back on the shelf, by the same people
        // who may mark it so. Never for a phone that went out on a bill:
        // cancelling that bill is what brings it back (R-114).
        if (owner && _soldElsewhere(device))
          MoreAction(
            key: 'sold-elsewhere-undo',
            icon: SolarIconsOutline.undoLeft,
            label: l10n.backOnTheShelf,
            destructive: true,
            onTap: () => _backOnShelf(context, repo),
          ),
      ],
    );
  }

  /// Sold with "Sold elsewhere", not on a bill.
  static bool _soldElsewhere(SecondHandDevice d) =>
      d.isSold && d.soldWithoutBill && d.saleId.isEmpty;

  /// Undoes "Sold elsewhere": asked first, then the sale comes off the
  /// record and the phone is in stock again (R-114).
  Future<void> _backOnShelf(
    BuildContext context,
    SecondHandRepository repo,
  ) async {
    if (!isShopAdmin(context, listen: false)) return;
    final l10n = context.l10n;
    final sure = await confirmSheet(
      context,
      title: l10n.backOnTheShelf,
      body: device.title,
      yes: l10n.backOnTheShelf,
      no: l10n.cancel,
      yesKey: const Key('sold-elsewhere-undo-yes'),
    );
    if (!sure || !context.mounted) return;
    // The record as it is now: it may have changed since the page opened.
    final now = repo.byId(device.id) ?? device;
    if (!_soldElsewhere(now)) return;
    await _run(
      context,
      () => repo.returnToStock(device.id, reason: 'sold elsewhere undone'),
      l10n.backOnTheShelf,
    );
  }

  /// The same paper as the sheet after a purchase (print_declaration.dart).
  void _printDeclaration(BuildContext context) =>
      printPurchaseDeclaration(context, device);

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
              // Goes away by itself, button or not (R-13).
              persist: false,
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
    // What its jobs in Repairs used (stock parts, material, outside labour)
    // went into this phone: each job's cost goes on the phone, once. Every
    // job of the phone is looked at, not only the newest (P9).
    final costJobs = jobsNotYetCosted(device, service.orders);
    final costJob = costJobs.firstOrNull;
    final jobLines = [for (final j in costJobs) ?jobRepairCost(j)];
    final fromJob = jobLines.isEmpty
        ? null
        : RepairCost(description: '', amount: repairTotalOf(jobLines));
    final result = await showInputSheet<(String, num, num)>(
      context: context,
      builder: (_) => _RepairDoneSheet(
        device: device,
        showMargins: canSeeMargins(context),
        setsPrice: isShopAdmin(context, listen: false),
        fromJob: fromJob,
        // With no job (marked by the old switch), what the purchase found
        // and no repair line names yet: not picked a second time either.
        jobWork: (job ?? costJob)?.complaints ?? complaintsFromPurchase(device),
      ),
    );
    if (result == null || !context.mounted) return;
    final (what, cost, price) = result;
    await _run(context, () async {
      await repo.save(
        withDetailsFromJob(device, job ?? costJob).copyWith(
          repairs: [
            ...device.repairs,
            ...jobLines,
            if (cost > 0) RepairCost(description: what, amount: cost),
          ],
          askingPrice: price,
        ),
        opened: device,
      );
      await repo.setRepairing(device.id, repairing: false);
      if (job != null) await service.complete(job.id);
    }, context.l10n.backOnTheShelf);
  }

  /// The same sheet and checks as the Owed to sellers page (pay_seller.dart).
  Future<void> _paySeller(BuildContext context) => paySeller(context, device);

  Future<void> _markSold(
    BuildContext context,
    SecondHandRepository repo,
  ) async {
    // The same checks as a bill, on the record as it is now: it may have
    // gone to the bench, lost its price or been sold since the page opened.
    if (!isShopAdmin(context, listen: false)) return;
    final now = repo.byId(device.id) ?? device;
    if (!now.isSellable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            now.isSold
                ? context.l10n.alreadySold
                : now.isBeingRepaired
                ? context.l10n.onBenchNotReady
                : context.l10n.waitsForOwnersPriceHelp,
          ),
        ),
      );
      return;
    }
    final sold = await showInputSheet<(num, String, String)>(
      context: context,
      askBeforeClose: true,
      builder: (_) => _SoldPriceDialog(askingPrice: device.askingPrice),
    );
    if (sold == null || !context.mounted) return;
    final (price, method, note) = sold;
    // How it was paid goes on the record, so Reports count the money in.
    await _run(
      context,
      () => repo.markSold(
        device.id,
        soldPrice: price,
        method: method,
        note: note,
      ),
      context.l10n.markedSold,
    );
  }

  /// Assign a label, or print the one this handset already has again.
  ///
  /// A record that already has a label keeps its number: a second number for
  /// one handset is a second sticker that resolves somewhere the first did
  /// not. So this either assigns or reprints, never both.
  /// "Printing…" over the screen while the label goes out.
  /// Which design and how many copies are asked first; closing that sheet
  /// prints nothing.
  Future<void> _label(BuildContext context) async {
    final choice = await pickLabelPrint(context, StickerUse.secondHand);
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
      kind: LabelTargetKind.secondHand,
      recordId: device.id,
      lang: lang,
      job: (entry, view) => LabelPrintJob.phone(
        device,
        number: entry.number,
        title: view?.title,
        subtitle: view?.subtitle ?? '',
        price: view?.price,
      ),
      choice: choice,
      known: device.labelNumber,
    );
    showRecordLabelMessage(messenger, l10n, result);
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
    } on NeedsInternet catch (e) {
      // A payment that clears what is owed, or selling it, without internet:
      // said in plain words instead of failing with nothing on the screen.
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
  /// The asking price to start, when there is one; never 0 (owner,
  /// 2026-12-24: a sale saved at ₹0 counted the whole cost as a loss).
  late final _controller = TextEditingController(
    text: widget.askingPrice > 0 ? formatIndianNumber(widget.askingPrice) : '',
  );

  /// How the money came in: it is money in on the Reports page. Nothing
  /// picked until tapped (owner, 2026-12-24), unless the shop has a usual
  /// way to pay (owner, 2026-12-29). One way only: the phone keeps one way
  /// it was paid, so there is no Split here.
  late final PayChoice _pay;

  @override
  void initState() {
    super.initState();
    // Read once here, not on first use: a sheet closed untouched would
    // first read it in dispose, when the settings can no longer be looked up.
    _pay = PayChoice.usualHere(context);
  }

  String? _priceError;
  String? _methodError;

  @override
  void dispose() {
    _controller.dispose();
    _pay.dispose();
    super.dispose();
  }

  /// Changed since it opened: closing would lose it (flow review 47).
  bool get _typed =>
      _pay.changed ||
      _pay.noteText.isNotEmpty ||
      _controller.text !=
          (widget.askingPrice > 0
              ? formatIndianNumber(widget.askingPrice)
              : '');

  @override
  Widget build(BuildContext context) =>
      AskBeforeClose(typed: () => _typed, child: _sheet(context));

  Widget _sheet(BuildContext context) {
    return InputSheet(
      title: Text(context.l10n.whatDidItGoOutAt),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          BigBox(
            controller: _controller,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: const Key('sold-price'),
              inputFormatters: moneyInput(),
              controller: _controller,
              keyboardType: moneyKeyboard,
              onChanged: (_) {
                if (_priceError != null) setState(() => _priceError = null);
              },
              decoration: InputDecoration(
                labelText: context.l10n.soldPrice,
                errorText: _priceError,
              ),
            ),
          ),
          Text(
            context.l10n.soldHowPaid,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          // Card too (owner, 2026-12-22).
          PayRow(
            name: 'sold-how',
            choice: _pay,
            split: false,
            cardCharge: false,
            rowKey: const Key('sold-how'),
            keyOf: (m) => Key('sold-how-$m'),
            error: _methodError,
            onChanged: () => setState(() => _methodError = null),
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
          key: const Key('sold-confirm'),
          onPressed: () {
            final price = asAmount(_controller.text);
            setState(() {
              _priceError = price <= 0 ? context.l10n.soldPriceNeeded : null;
              _methodError = _pay.problem(context, cardCharge: false);
            });
            if (_priceError != null || _methodError != null) return;
            Navigator.of(context).pop((price, _pay.method!, _pay.noteText));
          },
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
    // The open job, or the newest one it went through: a job already handed
    // over still shows, with the way to it, instead of "no job" (P9).
    final job = currentJobOf(device, context.watch<ServiceRepository>().orders);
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
                                job.technician.isNotEmpty
                                    ? job.technician
                                    : job.outsideOnly
                                    ? l10n.technicianOutside(job.workedBy)
                                    : l10n.benchNoTechnician,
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
            WideButton(
              key: Key(job == null ? 'make-repair-job' : 'open-repair-job'),
              onPressed: job == null
                  ? () => sendStockToRepair(context, device)
                  : () => context.go('/service/${job.id}'),
              icon: job == null
                  ? SolarIconsOutline.addCircle
                  : SolarIconsOutline.squareArrowRightUp,
              label: job == null ? l10n.benchMakeJob : l10n.benchOpenJob,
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
    final others = phonesNewestFirst([
      for (final d in batch)
        if (d.id != device.id) d,
    ]);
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
            color: ok ? GreenWhite.greenInk : theme.colorScheme.error,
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
    this.setsPrice = true,
  });

  final SecondHandDevice device;

  /// An admin: the selling price box shows. Staff finish the repair and the
  /// price stays as it is; only an admin sets it (owner, 2026-12-21).
  final bool setsPrice;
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

  late final _price = TextEditingController(text: _followedPrice());

  /// No price yet: the repair cost is not a selling price, so the box starts
  /// empty and nothing is filled in for it (owner, 2026-12-21).
  bool get _waitsForPrice => widget.device.askingPrice <= 0;

  /// The price follows the cost until somebody types a price of their own.
  bool _priceTouched = false;

  /// "Add it to the selling price": on, as before, so the profit stays; off
  /// keeps the selling price where it was.
  bool _addToPrice = true;

  /// The selling price the boxes add up to now.
  String _followedPrice() => _waitsForPrice
      ? ''
      : _money(
          priceWithCost(
            widget.device.askingPrice,
            _jobCost + asAmount(_cost.text),
            add: _addToPrice,
          ),
        );
  String? _whatError;
  String? _priceError;

  /// The cost is never skipped by accident (owner, 2026-12-24): when the
  /// repair job put no cost on the phone, the box must be filled, or "No
  /// cost" tapped (it puts 0). These jobs do not go through the hand-over
  /// page, so this is where their cost is asked.
  String? _costError;
  bool get _costRequired => _jobCost <= 0;

  static String _money(num v) => v == 0 ? '' : v.toString();

  @override
  void dispose() {
    _cost.dispose();
    _price.dispose();
    super.dispose();
  }

  void _costChanged(String _) {
    if (!_priceTouched) _price.text = _followedPrice();
    setState(() => _costError = null);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final cost = asAmount(_cost.text);
    final price = asAmount(_price.text);
    setState(() {
      _costError = _costRequired && _cost.text.trim().isEmpty
          ? l10n.costNeededOrNone
          : null;
      _whatError = cost > 0 && _what.isEmpty ? l10n.repairDoneWhatNeeded : null;
      // A phone that had a price keeps needing one; one still waiting for
      // its price may stay waiting. Staff are never asked.
      _priceError = widget.setsPrice && !_waitsForPrice && price <= 0
          ? l10n.repairDonePriceNeeded
          : null;
    });
    if (_costError != null || _whatError != null || _priceError != null) {
      return;
    }
    // A repair as big as what the phone cost is asked about first.
    if (!await confirmCostIfBig(
      context,
      cost: _jobCost + cost,
      buyPrice: widget.device.purchasePrice,
    )) {
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop((
      _what.join(', '),
      cost,
      widget.setsPrice ? price : widget.device.askingPrice,
    ));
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
          UnderBox(
            after: 0,
            action: _costRequired
                ? BoxAction(
                    key: const Key('repair-done-no-cost'),
                    label: l10n.costNoneTap,
                    onPressed: () {
                      _cost.text = '0';
                      _costChanged('0');
                    },
                  )
                : null,
            child: BigBox(
              controller: _cost,
              child: TextField(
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
                  errorText: _costError,
                ),
              ),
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
          if (widget.setsPrice && !_waitsForPrice && _jobCost + cost > 0)
            AddToPriceTick(
              key: const Key('repair-done-add-to-price'),
              amount: _jobCost + cost,
              value: _addToPrice,
              onChanged: (v) => setState(() {
                _addToPrice = v;
                _priceTouched = false;
                _price.text = _followedPrice();
              }),
            ),
          if (widget.setsPrice) ...[
            const SizedBox(height: 14),
            BigBox(
              controller: _price,
              child: TextField(
                key: const Key('repair-done-price'),
                controller: _price,
                keyboardType: keyboardFor('askingPrice'),
                inputFormatters: inputRuleFor('askingPrice'),
                onChanged: (_) => setState(() => _priceTouched = true),
                decoration: InputDecoration(
                  labelText: l10n.repairDonePrice,
                  prefixIcon: boxIcon(const Icon(SolarIconsOutline.tagPrice)),
                  prefixText: '₹ ',
                  helperText: _waitsForPrice
                      ? l10n.askingPriceLater
                      : _priceTouched
                      ? null
                      : l10n.repairDonePriceHint,
                  helperMaxLines: 2,
                  errorText: _priceError,
                ),
              ),
            ),
          ],
          if (widget.setsPrice &&
              widget.showMargins &&
              !(_waitsForPrice && asAmount(_price.text) <= 0))
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              child: Row(
                children: [
                  Icon(
                    SolarIconsOutline.graphUp,
                    size: 20,
                    color: profit < 0
                        ? theme.colorScheme.error
                        : GreenWhite.greenInk,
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
class _Hero extends StatelessWidget {
  const _Hero({required this.device});

  final SecondHandDevice device;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.shopColors;
    final grade = device.grade;
    final gradeColour = switch (grade) {
      'A' || 'A+' => c.good,
      'B' => c.wait,
      null => c.done,
      _ => c.stop,
    };
    final now = DateTime.now();
    final days = device.isSold ? null : daysInStock(device, now);
    return DetailHero(
      photos: device.photos,
      photosKey: const Key('device-hero'),
      summaryKey: const Key('device-summary'),
      summary: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SummaryTitle(
            device.title,
            badge: grade == null
                ? null
                : Container(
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
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Waiting for its price: that, not "In stock", is what it is.
              if (!device.needsPrice || device.isBeingRepaired)
                StateChip(status: device.status, givenBack: device.givenBack),
              if (device.needsPrice)
                StatusPill(
                  l10n.needsPrice,
                  color: c.wait,
                  soft: c.waitSoft,
                  icon: SolarIconsOutline.tagPrice,
                ),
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
                  style: const TextStyle(fontSize: 12.5, color: Forest.ink600),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens [route] on top of this page, inside the app. Nothing happens with
/// no router (a test that pumps the page alone).
void _openRoute(BuildContext context, String route) {
  if (GoRouter.maybeOf(context) != null) openPage(context, route);
}

/// A section's facts, with the pages they link to under them.
class _WithLinks extends StatelessWidget {
  const _WithLinks({required this.block, this.links = const []});

  final Widget block;
  final List<Widget> links;

  @override
  Widget build(BuildContext context) {
    if (links.isEmpty) return block;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [block, ...links],
    );
  }
}

/// One button to a linked page: the customer, the bill, the supplier.
class _OpenLink extends StatelessWidget {
  const _OpenLink({
    required this.keyName,
    required this.label,
    required this.onTap,
  });

  final String keyName;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: ButtonGap.between),
    child: WideButton(
      key: Key(keyName),
      onPressed: onTap,
      icon: SolarIconsOutline.squareArrowRightUp,
      label: label,
    ),
  );
}

/// The phone's repair lines, one row each in the order they were added. A
/// line that came from a job in Repairs opens that job.
class _RepairLines extends StatelessWidget {
  const _RepairLines({required this.device});

  final SecondHandDevice device;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // What each cost, only for those who may see costs.
    final margins = canSeeMargins(context);
    return Card(
      key: const Key('repair-lines'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  SolarIconsOutline.sledgehammer,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.repairs,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final (i, r) in device.repairs.indexed)
              ListTile(
                key: Key('repair-line-$i'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(SolarIconsOutline.sledgehammer),
                title: Text(
                  r.description.isEmpty ? context.l10n.repairs : r.description,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: !margins && r.job.isEmpty
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (margins) Text(rupees(r.amount)),
                          if (r.job.isNotEmpty)
                            const Icon(SolarIconsOutline.altArrowRight),
                        ],
                      ),
                onTap: r.job.isEmpty
                    ? null
                    : () => _openRoute(context, '/service/${r.job}'),
              ),
          ],
        ),
      ),
    );
  }
}

/// The red line of a phone the laptop check found locked when it was
/// bought: which locks, so nobody sells it on without seeing them.
class _LocksLine extends StatelessWidget {
  const _LocksLine({required this.device});

  final SecondHandDevice device;

  @override
  Widget build(BuildContext context) {
    if (device.locks.isEmpty) return const SizedBox.shrink();
    return Text(
      context.l10n.shdLockedWhenBought(lockNamesOf(context, device.locks)),
      key: const Key('phone-locks'),
      style: TextStyle(
        color: Theme.of(context).colorScheme.error,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
