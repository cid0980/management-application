import '../../widgets/raw_suppliers.dart';
import '../../widgets/field_help.dart';
import '../../../domain/shops/permissions.dart';

import 'dart:math' as math;

import '../../widgets/contact_person_form.dart';
import '../../widgets/pay_fields.dart';
import '../../widgets/money_sheet.dart';
import '../../widgets/pay_row.dart';
import '../../widgets/pay_tiles.dart';
import '../../widgets/card_charge_picker.dart';
import '../../widgets/card_charge_text.dart';
import '../../widgets/cost_check.dart';
import '../../widgets/person_label.dart';
import '../../../data/firestore_errors.dart';
import '../../../l10n/rule_messages.dart';

import 'package:flutter/foundation.dart' show listEquals;

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import 'package:solar_icons/solar_icons.dart';

import '../../widgets/money_ledger.dart';

import '../../widgets/more_sheet.dart';
import '../../widgets/record_label.dart';
import '../../../domain/service/next_step.dart';

import '../../widgets/lock_card.dart';
import '../../widgets/no_cost_chip.dart';
import '../../widgets/detail_layout.dart';
import '../../widgets/photo_strip.dart';
import '../../widgets/input_rules.dart';

import 'package:provider/provider.dart';

import '../../../app/nav.dart';

import 'package:go_router/go_router.dart';

import '../../../data/offline_write.dart' show refuseHalfSplitOffline;
import '../../../data/second_hand_repository.dart';
import '../../../domain/inventory/imei.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/inventory/stock_repair.dart' show withJobCostUpdated;
import '../second_hand/second_hand_form_sheet.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../../app/auth_state.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/fact_icons.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/empty_state.dart';
import '../../theme/app_theme.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/products/product.dart';
import '../../../domain/products/product_list.dart';
import '../../../data/product_repository.dart';
import '../../../data/repair_parts.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/service/checklist.dart';
import '../../../domain/service/order_state.dart';
import '../../../domain/service/order_validation.dart';
import '../../../domain/service/repair_history.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../domain/service/raw_buy.dart';
import '../../../domain/service/service_order.dart';
import 'repair_for_bill_page.dart' show RepairForBill;
import 'send_status_link.dart';
import 'hand_over_page.dart';
import 'intake_parts.dart';
import 'missing_details.dart';
import 'repair_print.dart';
import '../../../domain/service/intake_condition.dart';
import 'technician_picker.dart';
import 'service_form_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/value_labels.dart';
import '../../../l10n/display_labels.dart';
import '../../../data/label_repository.dart';
import '../../../data/print_server.dart';
import '../../../domain/labels/label_target.dart';
import '../../widgets/busy.dart';
import '../../widgets/label_print_sheet.dart';
import '../../../domain/printing/sticker_layout.dart';
import '../../../data/settings_repository.dart';
import '../../widgets/contact_buttons.dart';
import '../ratings/rating_button.dart';
import '../../widgets/margins.dart';
import '../../../domain/common/contact_links.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/loading.dart';
import '../../theme/label_above_border.dart' show boxIcon;
import '../../widgets/page_buttons.dart';
import '../../widgets/usual_price.dart';

/// ONE JOB ON THE BENCH
///
/// The page where the two rules that matter actually meet somebody:
///
/// - **the status dropdown cannot say 'Completed'.** It is not hidden or
///   disabled — it is not in the list, because `statusOptionsFor` does not
///   return it for anyone, of any role.
/// - **'Hand the phone back' runs the pre-delivery checklist.** When it is
///   blocked the page names what is still unticked, rather than saying the
///   list is incomplete.
class ServiceDetailScreen extends StatelessWidget {
  const ServiceDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ServiceRepository>();
    final order = repo.byId(id);

    if (order == null) {
      // Loading is not "gone": say which.
      if (repo.loading) {
        return LoadingWords(first: context.l10n.loadingRecord, record: true);
      }
      // Older than the live list keeps: ask the server before saying it
      // is gone.
      return FetchingRecord(
        fetch: () => repo.fetchById(id),
        notFound: EmptyState(
          icon: SolarIconsOutline.magnifier,
          title: context.l10n.noServiceOrder(id),
          detail: context.l10n.deletedJobCardNote,
        ),
      );
    }

    // Moving a job back a step (to Received) is a switch of its own.
    final isAdmin = context.watch<AuthState>().can(Perm.repairBack);
    final now = DateTime.now();
    final items = repo.checklistItems;
    final check = canComplete(order, checklistItems: items);

    final l10n = context.l10n;
    final lockNone = order.lockType.isEmpty || order.lockType == 'None';
    final technician = personLabel(context, order.technician);
    final due = repairBalanceDue(order);

    return Scaffold(
      body: DetailList(
        // Folded rows sit closer than full cards (layout B).
        gap: 8,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          // Layout B, as on the handset page (owner, 2026-12-13): the
          // photos on top, the job's summary over their edge, the cards
          // that are worked from open, the rest folded to a line.
          _Header(order: order, now: now),
          FactBoxes([
            (
              l10n.complaints,
              order.complaints.map((c) => shopValue(context, c)).join(', '),
              danger: false,
            ),
          ]),
          if (!order.closed && order.expectedCompletionAt != null)
            FactBoxes([
              (
                l10n.promised,
                formatDayTime(order.expectedCompletionAt!),
                danger: order.lifecycleAt(now) == OrderLifecycle.overdue,
              ),
            ]),
          NightAmount(
            keyName: 'money',
            label: order.closed
                ? due > 0
                      ? l10n.balance
                      : l10n.charged
                : l10n.toCollect,
            amount: rupees(
              order.closed
                  ? due > 0
                        ? due
                        : order.finalPrice ?? 0
                  : order.toCollect,
            ),
            side: [
              Text(
                order.finalPrice == null
                    ? '${l10n.estimateQuoted} ${rupees(order.estimatedPrice)}'
                    : '${l10n.charged} ${rupees(order.finalPrice)}',
              ),
              if (order.advancePaid > 0)
                Text('${l10n.ledgerAdvance} ${rupees(order.advancePaid)}'),
            ],
            child: _RepairMoney(order: order),
          ),
          // To the customer's page when the job is linked to one, as on a
          // bill (S8).
          PersonCard(
            role: l10n.customer,
            name: order.customerName.isEmpty
                ? l10n.noNameGiven
                : order.customerName,
            phone: order.customerPhone,
            message: serviceCustomerMessage(context, order),
            nameKey: const Key('repair-customer-open'),
            onOpen: (order.customerId ?? '').isEmpty
                ? null
                : () => openPage(context, '/customers/${order.customerId}'),
            address: order.customerAddress,
            addressKey: const Key('repair-customer-address'),
          ),
          // The shop's own phone: the way back to it, in view.
          if (order.isShopStock) _StockPhoneCard(order: order),
          // It came in dead: what is still not known about it.
          if (!order.closed && missingDetails(order).isNotEmpty)
            MissingDetailsLine(order: order),
          _WhereCard(order: order, isAdmin: isAdmin),
          if (!order.closed && isUntestable(order.condition))
            FoundAfterCard(order: order, messageOf: serviceCustomerMessage),
          // Near the top, where it is seen: how far the checks are, and the
          // way into the hand-over page.
          _ChecklistCard(order: order, items: items, check: check),
          _VisitCard(order: order, visit: visitOf(order, repo.orders)),
          FactGrid(
            imei: order.imei,
            cells: [
              // How to get into the phone, as the technician needs it first:
              // the pattern drawn, a PIN hidden until shown.
              FactCell(
                l10n.lock,
                lockNone ? l10n.lockNone : shopValue(context, order.lockType),
                keyName: 'lock',
                child: LockCard(
                  type: order.lockType,
                  value: order.lockValue,
                  noCodeOnPurpose: order.lockCodeNotGiven,
                ),
              ),
              FactCell(
                l10n.technician,
                technician.isNotEmpty
                    ? technician
                    : order.outsideOnly
                    ? l10n.technicianOutside(order.outsideLabourBy.trim())
                    : l10n.nobodyYet,
                keyName: 'technician',
                child: _TechnicianCard(
                  order: order,
                  canChange:
                      canDo(context, Perm.repairTechnician) && !order.closed,
                ),
              ),
              FactCell(
                l10n.leftWithIt,
                order.accessories.isEmpty
                    ? l10n.nothingValue
                    : order.accessories
                          .map((a) => shopValue(context, a))
                          .join(', '),
              ),
              FactCell(
                order.completedAt != null ? l10n.handedBack : l10n.cameIn,
                _date(order.completedAt ?? order.receivedAt),
                keyName: 'schedule',
                child: FactBlock(
                  l10n.schedule,
                  icon: SolarIconsOutline.clockCircle,
                  {
                    l10n.cameIn: _date(order.receivedAt),
                    l10n.promised: _date(order.expectedCompletionAt),
                    if (order.completedAt != null)
                      l10n.handedBack: _date(order.completedAt),
                    if (order.warrantyUntil != null)
                      l10n.repairWarranty: order.underWarrantyAt(DateTime.now())
                          ? l10n.warrantyUntil(formatDay(order.warrantyUntil!))
                          : l10n.warrantyEnded(formatDay(order.warrantyUntil!)),
                  },
                ),
              ),
            ],
          ),
          FoldGroup(
            children: [
              FoldRow(
                keyName: 'device',
                icon: SolarIconsOutline.smartphone,
                title: l10n.device,
                summary: order.imei.isNotEmpty
                    ? order.brand
                    : 'IMEI: ${order.imeiNotRead ? l10n.imeiCannotRead : l10n.notRecorded}',
                child: FactBlock(
                  l10n.device,
                  icon: SolarIconsOutline.smartphone,
                  {
                    l10n.brand: order.brand,
                    l10n.model: order.model.isEmpty && order.modelNotSure
                        ? l10n.repNotSure
                        : order.model,
                    if (order.condition.isNotEmpty)
                      l10n.repCameInAs: conditionLabel(
                        context,
                        order.condition,
                      ),
                    'IMEI': order.imei.isEmpty
                        ? order.imeiNotRead
                              ? l10n.imeiCannotRead
                              : l10n.notRecorded
                        : order.imei,
                    // From the laptop check: saved with the job, shown here too.
                    if (order.ram.isNotEmpty) l10n.optionRam: order.ram,
                    if (order.storage.isNotEmpty)
                      l10n.stkStorage: order.storage,
                    if (order.serial.isNotEmpty) l10n.serial: order.serial,
                    l10n.leftWithIt: order.accessories.isEmpty
                        ? l10n.nothingValue
                        : order.accessories
                              .map((a) => shopValue(context, a))
                              .join(', '),
                  },
                ),
              ),
              FoldRow(
                keyName: 'complaints',
                icon: SolarIconsOutline.dangerTriangle,
                title: l10n.complaints,
                summary: order.complaints.isEmpty
                    ? l10n.nothingValue
                    : order.complaints
                          .map((c) => shopValue(context, c))
                          .join(', '),
                child: FactBlock(
                  l10n.complaints,
                  icon: SolarIconsOutline.dangerTriangle,
                  {
                    // The job card and the final bill are both built from these.
                    for (final c in order.complaints)
                      shopValue(context, c): ' ',
                    if (order.complaintNotes.isNotEmpty)
                      l10n.notes: order.complaintNotes,
                  },
                ),
              ),
              // Adding a photo works as before, from here; the photos
              // themselves are on top.
              FoldRow(
                keyName: 'photos',
                icon: SolarIconsOutline.gallery,
                title: l10n.photos,
                summary: '${order.photos.length}',
                child: PhotoStrip(
                  keyPrefix: 'repair-photo',
                  photos: order.photos,
                  slots: 2,
                  onAdd: order.closed
                      ? null
                      : (url) => repo.save(
                          order.copyWith(photos: [...order.photos, url]),
                          opened: order,
                        ),
                ),
              ),
              if (order.history.isNotEmpty)
                FoldRow(
                  keyName: 'history',
                  icon: SolarIconsOutline.history,
                  title: l10n.historyTitle,
                  summary: '${order.history.length}',
                  child: _HistoryCard(order: order),
                ),
            ],
          ),
          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: _Actions(order: order, isAdmin: isAdmin),
    );
  }

  static String _date(DateTime? d) => d == null ? 'not set' : formatDayTime(d);
}

/// The allowed status changes, and nothing else.
///
/// 'Completed' is absent from this list for every role: the checklist is the
/// door. 'Received' is absent for staff, because an order past it has been
/// looked at and saying otherwise hides work already done — an admin may put
/// it back.
/// What to tell the customer, for where their phone is now — in the shop's
/// language, signed with the shop's own name.
String serviceCustomerMessage(BuildContext context, ServiceOrder order) {
  final l10n = context.l10n;
  final shop = shopNameOf(context);
  final name = order.customerName;
  final device = order.device;
  final no = order.orderNumber;
  final words = switch (order.status) {
    'In Progress' => l10n.waServiceInProgress(name, device, no, shop),
    'Parts Awaiting' => l10n.waServiceParts(name, device, no, shop),
    'Awaiting Customer Approval' => l10n.waServiceApproval(
      name,
      device,
      no,
      shop,
    ),
    // Ready says so and names what to bring; once it is handed back the
    // message is a thank-you, not "please collect".
    'Ready' =>
      order.toCollect > 0
          ? l10n.waServiceReadyPay(
              name,
              device,
              no,
              formatIndianNumber(order.toCollect),
              shop,
            )
          : l10n.waServiceReady(name, device, no, shop),
    'Completed' => l10n.waServiceReturned(name, device, no, shop),
    'Returned' => l10n.waServiceReturned(name, device, no, shop),
    _ => l10n.waServiceReceived(name, device, no, shop),
  };
  // Why it is not the price they were told (owner, 2026-12-30).
  return order.priceChangeToTell && order.status != 'Completed'
      ? '$words\n\n${l10n.waPriceChanged(formatIndianNumber(order.estimatedPrice), formatIndianNumber(order.chargeBeforeDiscount), order.priceNote)}'
      : words;
}

/// The statuses the job can go to, with the one it has now ticked (18 Dec
/// no. 31). Opened from More and from the "Where is it now?" card.
void _changeRepairStatus(
  BuildContext context,
  ServiceOrder order, {
  required bool isAdmin,
}) {
  final options = statusOptionsFor(
    order.status,
    isAdmin: isAdmin,
  ).where((s) => s != 'Returned' && s != order.status).toList();
  showMoreSheet(
    context,
    title: context.l10n.whereIsItNow,
    asList: true,
    actions: [
      MoreAction(
        key: 'status-now',
        icon: SolarIconsOutline.record,
        label: serviceStatusLabel(context, order.status),
        current: true,
        onTap: () {},
      ),
      for (final s in options)
        MoreAction(
          key: 'status-$s',
          icon: SolarIconsOutline.record,
          label: serviceStatusLabel(context, s),
          onTap: () => _setRepairStatus(context, order, s, isAdmin: isAdmin),
        ),
    ],
  );
}

/// WHERE IS IT NOW: the four steps, with the current one marked. The one
/// button that moves the repair on is at the bottom of the page (the next
/// step), and "More" has the rest. While the job is open, tapping the card
/// opens the statuses: the steps look like something to tap (18 Dec no. 12).
class _WhereCard extends StatelessWidget {
  const _WhereCard({required this.order, required this.isAdmin});

  final ServiceOrder order;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const Key('repair-status'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: order.closed
            ? null
            : () => _changeRepairStatus(context, order, isAdmin: isAdmin),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!order.closed) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.whereIsItNow,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Icon(
                      SolarIconsOutline.altArrowRight,
                      size: 18,
                      color: GreenWhite.greenInk,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              _Track(
                step: order.closed ? 3 : trackStepOf(order.status),
                status: order.status,
              ),
              if (order.closed) ...[
                const SizedBox(height: 10),
                Text(
                  context.l10n.handedBackOn(
                    ServiceDetailScreen._date(order.completedAt),
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Mark ready, from outside this page (the full-screen alarm): the same
/// questions, save and message.
Future<void> markRepairReady(
  BuildContext context,
  ServiceOrder order, {
  required bool isAdmin,
}) => _setRepairStatus(context, order, kReadyStatus, isAdmin: isAdmin);

/// Moves a repair to [status]. Marking it Ready is the moment the customer
/// wants to hear about, so the message is offered right here, already
/// written with what there is to pay.
Future<void> _setRepairStatus(
  BuildContext context,
  ServiceOrder order,
  String status, {
  required bool isAdmin,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final repo = context.read<ServiceRepository>();
  if (status == kReadyStatus) {
    final go = await askBeforeReady(context, order);
    if (!go || !context.mounted) return;
    // What is charged is asked at Ready (owner, 2026-12-24): the "ready,
    // please pay" message used the estimate when nobody set the price, so
    // the customer heard a lower figure than the bill.
    if (order.finalPrice == null && !order.isShopStock) {
      final charge = await showInputSheet<_Charge>(
        context: context,
        builder: (_) => _ChargeDialog(estimate: order.estimatedPrice),
      );
      if (charge == null || !context.mounted) return;
      if (!await guardRun(
        context,
        () => repo.setFinalPrice(order.id, charge.price, note: charge.note),
      )) {
        return;
      }
      if (!context.mounted) return;
      order = order.copyWith(finalPrice: charge.price, priceNote: charge.note);
    }
  }
  try {
    await repo.setStatus(order.id, status, isAdmin: isAdmin);
    if (!context.mounted) return;
    final wa = status == kReadyStatus
        ? whatsAppUri(
            order.customerPhone,
            serviceCustomerMessage(context, order.copyWith(status: status)),
          )
        : null;
    messenger.showSnackBar(
      SnackBar(
        // Goes away by itself, button or not (R-13).
        persist: false,
        content: Text(
          context.l10n.statusNamed(serviceStatusLabel(context, status)),
        ),
        action: wa == null
            ? null
            : SnackBarAction(
                label: context.l10n.tellTheCustomer,
                onPressed: () =>
                    launchUrl(wa, mode: LaunchMode.externalApplication),
              ),
      ),
    );
  } on StatusNotAllowed catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(ruleText(context, plainError(e)))),
    );
  }
}

/// THE PRE-DELIVERY CHECKLIST
///
/// Labels come from settings; the keys are derived once for the whole list by
/// `checklistEntries`, which resolves collisions. That is why "Display OK" and
/// "Display: OK!" cannot share a checkbox — ticking one used to visibly untick
/// the other, and the order could be saved claiming a check nobody had done.
/// The other phones the customer brought in with this one, and a way to
/// add one more to the same visit.
class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.order, required this.visit});

  final ServiceOrder order;
  final List<ServiceOrder> visit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final others = [
      for (final o in visit)
        if (o.id != order.id) o,
    ];
    // A lone, closed job has nothing to show or add.
    if (others.isEmpty && order.closed) return const SizedBox.shrink();
    final add = order.closed
        ? null
        : AddAnotherButton(
            key: const Key('visit-add'),
            label: l10n.visitAddPhone,
            onPressed: () => openServiceSheet(context, sameVisitAs: order),
          );
    // Alone: just the button. With other phones: the list, then the button.
    if (others.isEmpty) {
      return KeyedSubtree(key: const Key('visit-card'), child: add!);
    }
    return Card(
      key: const Key('visit-card'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.visitPhones,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              l10n.visitPhoneCount(visit.length),
              style: theme.textTheme.bodySmall,
            ),
            for (final o in others)
              ListTile(
                key: Key('visit-${o.id}'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(SolarIconsOutline.smartphone),
                title: Text(o.device.isEmpty ? o.orderNumber : o.device),
                subtitle: Text(
                  '${o.orderNumber} · ${serviceStatusLabel(context, o.status)}',
                ),
                trailing: const Icon(SolarIconsOutline.altArrowRight),
                onTap: () => _openOther(context, o),
              ),
            if (add != null) ...[const SizedBox(height: 8), add],
          ],
        ),
      ),
    );
  }

  /// Over this page where there is a router; a plain push in a test.
  void _openOther(BuildContext context, ServiceOrder o) {
    if (GoRouter.maybeOf(context) != null) {
      openPage(context, '/service/${o.id}');
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider<ServiceRepository>.value(
            value: context.read<ServiceRepository>(),
            child: ServiceDetailScreen(id: o.id),
          ),
        ),
      );
    }
  }
}

class _ChecklistCard extends StatelessWidget {
  const _ChecklistCard({
    required this.order,
    required this.items,
    required this.check,
  });

  final ServiceOrder order;
  final List<String> items;
  final CompletionCheck check;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final entries = checklistEntries(items);
    final ticked = entries.length - check.remaining.length;
    final all = entries.isNotEmpty && ticked == entries.length;
    final colors = context.shopColors;
    return Card(
      key: const Key('handover-card'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Closed: nothing left to tick, the card only says it was done.
        // Not Ready yet: Mark ready comes first, with its price question,
        // so the job is never billed at the estimate (flow review #13).
        onTap: order.closed
            ? null
            : isReady(order.status) || order.isShopStock
            ? () => _openHandOver(context, order)
            : () => ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.handOverReadyFirst))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                all
                    ? SolarIconsOutline.verifiedCheck
                    : SolarIconsOutline.checklist,
                color: all ? colors.good : theme.colorScheme.primary,
                size: 30,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.handOverCard,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entries.isEmpty
                          ? l10n.noChecklistConfigured
                          : l10n.checksTicked(ticked, entries.length),
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (entries.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: ticked / entries.length,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ],
                  ],
                ),
              ),
              if (!order.closed) ...[
                const SizedBox(width: 8),
                const Icon(SolarIconsOutline.altArrowRight),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The repair page's own hand-over, for the assistant's Hand over button:
/// the same page and the same steps after it (the shop phone's price, the
/// thank-you message).
Future<void> handOverFromAssistant(BuildContext context, ServiceOrder order) =>
    _openHandOver(context, order);

/// The hand-over page, and what it means when it comes back done.
Future<void> _openHandOver(BuildContext context, ServiceOrder order) async {
  // Opened from a sale being made (owner, 2026-12-24): the same checks and
  // costs, then this page closes and the repair goes on that sale.
  if (RepairForBill.isOn(context) && !order.isShopStock) {
    final navigator = Navigator.of(context);
    final done = await openHandOver(context, order.id, forBill: true);
    if (done && navigator.mounted) navigator.pop(true);
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  // Only an admin sets the selling price (owner, 2026-12-21).
  final admin = isShopAdmin(context, listen: false);
  final done = await openHandOver(context, order.id);
  if (done && order.isShopStock) {
    // The shop's own phone: its cost and new price are put on the phone.
    if (context.mounted) {
      openPage(context, '/inventory/second-hand/${order.stockDeviceId}');
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          admin ? l10n.stockRepairChecked : l10n.stockRepairCheckedStaff,
        ),
      ),
    );
  } else if (done) {
    final now = context.mounted
        ? context.read<ServiceRepository>().byId(order.id)
        : null;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          // On a sale bill: that bill is the paper (flow review #6).
          now != null && now.onBill
              ? l10n.repairOnBill(now.saleNumber)
              : l10n.handedBackPrintBill,
        ),
      ),
    );
    // One tap, never automatic (fix prompt 108, B3). Closed on a bill, the
    // Bill done sheet already offered the thank-you: not twice (flow
    // review 18).
    if (context.mounted && !(now?.onBill ?? false)) {
      await _offerRepairMessage(context, order, back: true);
    }
  }
}

/// "Hi Sanjay, your Apple iPhone 13 (Order: SO-…) has been handed back…":
/// the shop's old system sent it; here it is one tap, never automatic.
Future<void> _offerRepairMessage(
  BuildContext context,
  ServiceOrder order, {
  required bool back,
}) async {
  if (order.customerPhone.trim().isEmpty) return;
  final l10n = context.l10n;
  final shop = shopNameOf(context);
  final device = order.device.isEmpty ? order.title : order.device;
  await offerThankYou(
    context,
    phone: order.customerPhone,
    // Handed back repaired: thank you. Returned unrepaired: just tell them.
    title: back ? null : l10n.tellCustomerTitle,
    message: back
        ? l10n.thankYouRepairBack(
            order.customerName,
            device,
            order.orderNumber,
            shop,
          )
        : l10n.thankYouRepairReturned(
            order.customerName,
            device,
            order.orderNumber,
            shop,
          ),
  );
}

/// THE BOTTOM BAR: one big button, the next step, and "More".
///
/// Received: Start the repair. Being worked on: Mark ready. Waiting for a part
/// or a yes: back to work. Ready: Hand the phone back. Handed back: Print the
/// final bill. Everything else is in More (nextStepFor, domain/service).
class _Actions extends StatelessWidget {
  const _Actions({required this.order, required this.isAdmin});

  final ServiceOrder order;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final step = nextStepFor(order.status);
    void setStatus() =>
        _setRepairStatus(context, order, step.target!, isAdmin: isAdmin);
    // A job handed back with part unpaid: the next thing to do is collect it
    // (admins only, as on bills); the final bill moves into More.
    final due = repairBalanceDue(order);
    final collecting =
        order.status == 'Completed' &&
        due > 0 &&
        canDo(context, Perm.collectDue);
    final main = collecting
        ? StepAction(
            key: 'collect-due',
            icon: SolarIconsOutline.banknote,
            label: l10n.collectDueButton(rupees(due)),
            onTap: () => _collectDue(context),
            positive: true,
          )
        : switch (step.kind) {
            RepairStepKind.start => StepAction(
              key: 'next-step-start',
              icon: SolarIconsOutline.play,
              label: l10n.stepStart,
              onTap: setStatus,
            ),
            RepairStepKind.ready => StepAction(
              key: 'mark-ready',
              icon: SolarIconsOutline.checkCircle,
              label: l10n.markReady,
              onTap: setStatus,
              positive: true,
            ),
            RepairStepKind.resume => StepAction(
              key: 'next-step-resume',
              icon: SolarIconsOutline.play,
              label: step.from == 'Parts Awaiting'
                  ? l10n.stepResumeParts
                  : l10n.stepResumeApproval,
              onTap: setStatus,
            ),
            RepairStepKind.handBack => StepAction(
              key: 'hand-back',
              // The shop's own phone has no customer to hand it to: its checks.
              icon: order.isShopStock
                  ? SolarIconsOutline.checklist
                  : SolarIconsOutline.checkCircle,
              label: order.isShopStock
                  ? l10n.stockDoChecks
                  : l10n.handThePhoneBack,
              onTap: () => _openHandOver(context, order),
            ),
            // Handed back on a sale bill: the bill holds its money, so the
            // main button opens it (flow review #6).
            RepairStepKind.printBill when order.onBill => StepAction(
              key: 'open-the-bill',
              icon: Icons.receipt_long_outlined,
              label: l10n.shdOpenBill,
              onTap: () => openPage(context, '/sales/${order.saleId}'),
            ),
            RepairStepKind.printBill => StepAction(
              key: 'print-final-bill',
              icon: SolarIconsOutline.printer,
              label: l10n.printFinalBill,
              onTap: () => _print(context),
            ),
          };
    return KeyedSubtree(
      key: const Key('repair-actions'),
      child: StepBar(
        main: main,
        moreKey: const Key('repair-more'),
        moreTitle: l10n.moreRepairTitle,
        more: [
          if (collecting)
            MoreAction(
              key: 'print-final-bill',
              group: l10n.moreForPrint,
              icon: SolarIconsOutline.printer,
              label: l10n.printFinalBill,
              onTap: () => _print(context),
            ),
          ..._moreActions(context),
        ],
        // A handed-back repair: ask for a rating, from here.
        extra: [if (order.closed) RatingButton(order: order)],
      ),
    );
  }

  /// Everything that is not the next step, as plain rows.
  List<MoreAction> _moreActions(BuildContext context) {
    final l10n = context.l10n;
    final open = !order.closed;
    return [
      if (open)
        MoreAction(
          key: 'more-status',
          group: l10n.moreForJob,
          icon: SolarIconsOutline.transferHorizontal,
          label: l10n.moreChangeStatus,
          onTap: () => _changeRepairStatus(context, order, isAdmin: isAdmin),
        ),
      // The page where the customer sees where their phone is (owner,
      // 2026-12-29); sent with the first message, again from here.
      if (open && !order.isShopStock)
        MoreAction(
          key: 'more-status-link',
          group: l10n.moreForJob,
          icon: SolarIconsOutline.linkRound,
          label: l10n.sendStatusLink,
          onTap: () => sendStatusLink(context, order),
        ),
      if (open && !order.isShopStock)
        MoreAction(
          key: 'more-edit',
          group: l10n.moreForJob,
          icon: SolarIconsOutline.pen,
          label: l10n.edit,
          onTap: () => openServiceSheet(context, existing: order),
        ),
      if (open && !order.isShopStock)
        MoreAction(
          key: 'more-charge',
          group: l10n.moreForMoney,
          icon: Icons.currency_rupee,
          label: order.finalPrice == null
              ? l10n.setWhatIsCharged
              : l10n.chargedAmount(formatIndianNumber(order.finalPrice!)),
          onTap: () => _charge(context),
        ),
      // The owner can put a job's costs right at any time, a repair
      // already handed back on a bill included (owner, 2026-12-24).
      if (canDo(context, Perm.repairCosts))
        MoreAction(
          key: 'more-costs',
          group: l10n.moreForMoney,
          short: l10n.repCosts,
          icon: SolarIconsOutline.banknote,
          label: l10n.editCosts,
          onTap: () => _editCosts(context, order),
        ),
      if (open)
        MoreAction(
          key: 'use-part',
          group: l10n.moreForMoney,
          short: l10n.moreTilePart,
          icon: SolarIconsOutline.cpu,
          label: l10n.usePartFromStock,
          onTap: () => _usePart(context),
        ),
      if (open && order.partsUsed.isNotEmpty)
        MoreAction(
          key: 'remove-part',
          group: l10n.moreForMoney,
          icon: SolarIconsOutline.minusCircle,
          label: l10n.removePart,
          onTap: () => _removePart(context),
        ),
      if (order.isShopStock)
        MoreAction(
          key: 'open-stock-phone',
          group: l10n.moreForJob,
          icon: SolarIconsOutline.smartphone,
          label: l10n.stockOpenPhone,
          onTap: () => openPage(
            context,
            '/inventory/second-hand/${order.stockDeviceId}',
          ),
        ),
      // The repair sticker (Settings › Sticker label design), to stick on
      // the phone while it is in the shop.
      if (open)
        MoreAction(
          key: 'print-sticker',
          group: l10n.moreForPrint,
          short: l10n.moreTileSticker,
          icon: SolarIconsOutline.tag,
          label: l10n.printRepairSticker,
          onTap: () => _sticker(context),
        ),
      if (open)
        MoreAction(
          key: 'print-job-card',
          group: l10n.moreForPrint,
          short: l10n.printJobCardTitle,
          icon: SolarIconsOutline.printer,
          label: l10n.printJobCard,
          onTap: () => _print(context),
        ),
      if (open && !order.isShopStock)
        MoreAction(
          key: 'more-return',
          icon: SolarIconsOutline.undoLeft,
          label: l10n.returnedUnrepaired,
          destructive: true,
          onTap: () => _returnUnrepaired(context),
        ),
      // The customer sells the shop this phone (the owner, 2026-12-13).
      if (!order.isShopStock)
        MoreAction(
          key: 'more-buy-phone',
          foot: true,
          // The same hand as Home's "Buy phone".
          icon: SolarIconsOutline.handMoney,
          label: l10n.buyThisPhone,
          onTap: () => _buyPhone(context),
        ),
    ];
  }

  /// The shop buys the customer's phone into second-hand stock, through the
  /// usual purchase: price, money paid, every field, the seller's ID and
  /// signature. The job fills in the phone and the customer.
  ///
  /// Only once the job is closed (handed back, or returned unrepaired), so
  /// its own bill is settled first and nothing is owed twice; and never a
  /// second record of a phone already in stock.
  Future<void> _buyPhone(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (!order.closed) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.buyPhoneCloseFirst)));
      return;
    }
    // The one IMEI rule (imei.dart, flow review #26).
    if (imeiKey(order.imei).isNotEmpty) {
      final stock = context.read<SecondHandRepository>().devices;
      final inStock = stock
          .where(
            (d) =>
                !d.isSold &&
                (sameImeiNumber(d.imei, order.imei) ||
                    sameImeiNumber(d.imei2, order.imei)),
          )
          .firstOrNull;
      if (inStock != null) {
        final router = GoRouter.maybeOf(context);
        messenger.showSnackBar(
          SnackBar(
            // Goes away by itself, button or not (R-13).
            persist: false,
            content: Text(l10n.buyPhoneAlreadyInStock),
            action: router == null
                ? null
                : SnackBarAction(
                    key: const Key('buy-phone-open-stock'),
                    label: l10n.openSaved,
                    onPressed: () =>
                        router.push('/inventory/second-hand/${inStock.id}'),
                  ),
          ),
        );
        return;
      }
    }
    await openPurchaseSheet(context, fromRepair: order);
  }

  /// Any status, by name: waiting for parts, waiting for the customer's yes,
  /// or back a step. (Handed back is the hand-over page; returned has its own
  /// row, which asks why.)
  /// The repair sticker: the job keeps one label number, so printing again
  /// reprints the same sticker rather than taking a new number.
  /// Which design and how many copies are asked first; closing that sheet
  /// prints nothing.
  Future<void> _sticker(BuildContext context) async {
    final choice = await pickLabelPrint(context, StickerUse.repair);
    if (choice == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final stopped = context.l10n.printStopped;
    await whileBusy(
      context,
      _sendSticker(context, choice),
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

  Future<void> _sendSticker(
    BuildContext context,
    LabelPrintChoice choice,
  ) async {
    final labels = context.read<LabelRepository>();
    final printer = context.read<PrintServer>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    // Never silent: a number that could not be given is said (record_label).
    final result = await sendRecordLabel(
      labels: labels,
      printer: printer,
      kind: LabelTargetKind.service,
      recordId: order.id,
      lang: lang,
      job: (entry, _) => LabelPrintJob.repair(order, number: entry.number),
      choice: choice,
    );
    showRecordLabelMessage(messenger, l10n, result);
  }

  /// The job card, or the final bill once handed back (repair_print.dart,
  /// shared with the form's "Save & print").
  void _print(BuildContext context) => printRepairPaper(context, order);

  /// A part from the shop's stock fitted on this job ([fitPartFromStock]):
  /// off the shelf, then onto the job at today's cost price. If the shelf is
  /// empty the job is left as it was; if the job cannot take it, it goes
  /// back on the shelf.
  Future<void> _usePart(BuildContext context) async {
    final products = _maybeProducts(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (products == null) {
      return;
    }
    final inStock = productsNewestFirst(
      products.products.where((p) => p.stockCount > 0),
    );
    if (inStock.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.noPartsInStock)));
      return;
    }
    final repo = context.read<ServiceRepository>();
    final picked = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _PartPicker(products: inStock),
    );
    if (picked == null || !context.mounted) {
      return;
    }
    // Shelf and job in one step: if the job cannot take the part it goes
    // back on the shelf, and the failure is said like any other save.
    final moved = await guardSave(
      context,
      () => fitPartFromStock(
        products: products,
        repairs: repo,
        order: order,
        part: picked,
      ),
    );
    if (moved == null || !context.mounted) return;
    if (!moved.allowed) {
      messenger.showSnackBar(
        SnackBar(content: Text(ruleText(context, moved.message!))),
      );
      return;
    }
    // One tap took it off the shelf, so one tap puts it back (18 Dec list,
    // 33). The part just added is the last of its kind on the job.
    final part = repo
        .byId(order.id)
        ?.partsUsed
        .where((p) => p.productId == picked.id)
        .lastOrNull;
    messenger.showSnackBar(
      SnackBar(
        persist: false,
        content: Text(l10n.partUsedSaved(picked.title)),
        action: part == null
            ? null
            : SnackBarAction(
                label: l10n.taskUndo,
                onPressed: () async {
                  try {
                    await _partBack(repo, products, part);
                    messenger.showSnackBar(
                      SnackBar(content: Text(l10n.partRemovedSaved(part.name))),
                    );
                  } catch (_) {
                    messenger.showSnackBar(
                      SnackBar(content: Text(l10n.partUndoFailed)),
                    );
                  }
                },
              ),
      ),
    );
  }

  /// [part] off the job and back on the shelf.
  Future<void> _partBack(
    ServiceRepository repo,
    ProductRepository? products,
    PartUse part,
  ) async {
    // The part itself, not its place: the list may have changed on another
    // phone since this page drew it (R-110).
    await repo.removePart(order.id, part);
    if (products != null && part.productId.isNotEmpty) {
      await products.returnStock(
        part.productId,
        quantity: part.quantity,
        reason: 'Taken off ${order.orderNumber}',
        reference: order.id,
      );
    }
  }

  /// A part fitted by mistake comes off the job and goes back on the shelf
  /// (report 2, "for you to check").
  Future<void> _removePart(BuildContext context) async {
    final l10n = context.l10n;
    final repo = context.read<ServiceRepository>();
    final products = _maybeProducts(context);
    final messenger = ScaffoldMessenger.of(context);
    final index = await showInputSheet<int>(
      context: context,
      builder: (sheet) => PickSheet(
        title: Text(l10n.removePartTitle),
        children: [
          for (final (i, p) in order.partsUsed.indexed)
            ListTile(
              key: Key('remove-part-$i'),
              leading: const Icon(SolarIconsOutline.cpu),
              title: Text('${p.name} × ${p.quantity}'),
              onTap: () => Navigator.of(sheet).pop(i),
            ),
        ],
      ),
    );
    if (index == null || !context.mounted) return;
    final part = order.partsUsed[index];
    final sure = await confirmSheet(
      context,
      title: l10n.removePart,
      body: l10n.removePartBody(part.name),
      yes: l10n.removePart,
      no: l10n.keep,
      yesKey: const Key('remove-part-confirm'),
    );
    if (!sure || !context.mounted) return;
    if (!await guardRun(context, () => _partBack(repo, products, part))) {
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.partRemovedSaved(part.name))),
    );
  }

  static ProductRepository? _maybeProducts(BuildContext context) {
    try {
      return context.read<ProductRepository>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _collectDue(BuildContext context) async {
    final repo = context.read<ServiceRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final owed = repairBalanceDue(order);
    final settings = shopSettingsOf(context);
    final picked = await showInputSheet<List<MoneyTaken>>(
      context: context,
      askBeforeClose: true,
      builder: (_) => MoneySheet(
        name: 'collect-due',
        title: l10n.collectDueTitle,
        owed: owed,
        amountLabel: l10n.collectDueAmount,
        amountRequired: true,
        amountIcon: true,
        amountHelper: l10n.handOverLeftDue(rupees(owed)),
        check: (amount) => amount <= 0
            ? l10n.amountNeeded
            : amount > owed
            ? l10n.handOverPaidTooMuch
            : null,
        confirm: l10n.collectDueTitle,
        confirmKey: const Key('collect-due-save'),
        confirmIcon: SolarIconsOutline.banknote,
        settings: settings,
        rowKey: const Key('collect-due-method'),
        keyOf: (m) => Key('collect-due-$m'),
      ),
    );
    if (picked == null || picked.isEmpty || !context.mounted) return;
    // One payment, or the cash part and the UPI part of a split, each its
    // own entry against what was left due (change A).
    if (!await guardRun(context, () async {
      refuseHalfSplitOffline([for (final p in picked) p.amount], owed);
      for (final part in picked) {
        await repo.collectDue(
          order.id,
          amount: part.amount,
          method: part.method,
          cardKind: part.cardKind,
          cardChargePct: part.cardChargePct,
          note: part.note,
        );
      }
    })) {
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.collectDueSaved)));
  }

  Future<void> _charge(BuildContext context) async {
    final repo = context.read<ServiceRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final charge = await showInputSheet<_Charge>(
      context: context,
      builder: (_) => _ChargeDialog(
        // What was already set fills the box; the estimate is one tap under
        // it, never typed in for them (owner, 2026-12-24).
        estimate: order.estimatedPrice,
        current: order.finalPrice,
        note: order.priceNote,
      ),
    );
    if (charge == null) {
      return;
    }
    if (!context.mounted) return;
    if (!await guardRun(
      context,
      () => repo.setFinalPrice(order.id, charge.price, note: charge.note),
    )) {
      return;
    }
    if (!context.mounted) return;
    // With a reason, the customer can be told at once, with their link.
    final now = order.copyWith(
      finalPrice: charge.price,
      priceNote: charge.note,
    );
    messenger.showSnackBar(
      SnackBar(
        persist: false,
        content: Text(
          context.l10n.chargingAmount(formatIndianNumber(charge.price)),
        ),
        action:
            now.priceChangeToTell &&
                whatsAppUri(order.customerPhone, '') != null
            ? SnackBarAction(
                label: context.l10n.tellTheCustomer,
                onPressed: tellCustomerLater(context, now),
              )
            : null,
      ),
    );
  }

  Future<void> _returnUnrepaired(BuildContext context) async {
    final repo = context.read<ServiceRepository>();
    final messenger = ScaffoldMessenger.of(context);
    // The card charge on the advance goes back with it, unless Settings
    // says it stays (the same switch as a cancelled bill).
    final chargeBack = shopSettingsOf(context)?.cardChargeRefund ?? true;
    final picked = await showInputSheet<(String, bool, String)>(
      context: context,
      builder: (_) => _ReturnDialog(
        advance: order.advancePaid,
        cardCharge: chargeBack ? advanceCardCharge(order) : 0,
        advanceMethod: order.advanceMethod,
        parts: advanceParts(order),
      ),
    );
    if (picked == null) {
      return;
    }
    final (reason, refund, method) = picked;
    if (!context.mounted) return;
    if (!await guardRun(
      context,
      () => repo.markReturned(
        order.id,
        reason: reason,
        refundAdvance: refund,
        refundCardCharge: chargeBack,
        refundMethod: method,
      ),
    )) {
      return;
    }
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(context.l10n.returnedToCustomer)),
    );
    // One tap, never automatic (fix prompt 108, B3).
    await _offerRepairMessage(context, order, back: false);
  }
}

/// What is charged, and why it is not the estimate ('' when it is, or when no
/// reason was typed).
typedef _Charge = ({num price, String note});

/// Owns its controller, because the dialog's widgets keep rebuilding while the
/// route animates out.
class _ChargeDialog extends StatefulWidget {
  const _ChargeDialog({required this.estimate, this.current, this.note = ''});

  final num estimate;
  final String note;

  /// What is already set, if anything: it fills the box.
  final num? current;

  @override
  State<_ChargeDialog> createState() => _ChargeDialogState();
}

class _ChargeDialogState extends State<_ChargeDialog> {
  /// Empty until a price is set: pressing Set at once used to save the
  /// estimate even when more parts went in (owner, 2026-12-24).
  late final _controller = TextEditingController(
    text: widget.current == null ? '' : formatIndianNumber(widget.current!),
  );
  late final _note = TextEditingController(text: widget.note);

  /// The price typed is not the one the customer was told.
  bool get _changed =>
      widget.estimate > 0 &&
      _controller.text.trim().isNotEmpty &&
      asAmount(_controller.text) != widget.estimate;

  /// Shown under the box when Set is pressed with nothing in it. The sheet
  /// stays open with what was typed.
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InputSheet(
    title: Text(context.l10n.whatIsBeingCharged),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _price(context),
        if (_changed) ...[
          const SizedBox(height: 14),
          HelpAbove(
            title: context.l10n.priceWhy,
            body: context.l10n.priceWhyHelp,
            child: BigBox(
              controller: _note,
              child: TextField(
                key: const Key('charge-note'),
                controller: _note,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  label: FieldLabel(context.l10n.priceWhy),
                  counterText: '',
                ),
              ),
            ),
          ),
        ],
      ],
    ),
    actions: _buttons(context),
  );

  Widget _price(BuildContext context) => UnderBox(
    after: 0,
    action: widget.estimate > 0
        ? BoxAction(
            key: const Key('charge-use-estimate'),
            label: context.l10n.useEstimateAmount(rupees(widget.estimate)),
            onPressed: () => setState(() {
              final text = formatIndianNumber(widget.estimate);
              _controller.value = TextEditingValue(
                text: text,
                selection: TextSelection.collapsed(offset: text.length),
              );
              _error = null;
            }),
          )
        : null,
    child: HelpAbove(
      title: context.l10n.finalPrice,
      body: context.l10n.zeroIsAllowed,
      child: BigBox(
        controller: _controller,
        child: TextField(
          textInputAction: TextInputAction.next,
          key: const Key('charge-amount'),
          inputFormatters: moneyInput(),
          controller: _controller,
          keyboardType: moneyKeyboard,
          decoration: InputDecoration(
            label: FieldLabel(context.l10n.finalPrice),
            // Zero is allowed and has to be said: a completed order with no
            // price is a phone handed back for free, which is sometimes true
            // and never implicit.
            errorText: _error,
          ),
          onChanged: (_) => setState(() => _error = null),
        ),
      ),
    ),
  );

  List<Widget> _buttons(BuildContext context) => [
    TextButton(
      onPressed: () => Navigator.of(context).pop(),
      child: Text(context.l10n.cancel),
    ),
    FilledButton(
      key: const Key('charge-set'),
      onPressed: () {
        // Empty is not zero: say "0" for a free repair.
        if (_controller.text.trim().isEmpty) {
          setState(() => _error = context.l10n.handOverNeedPrice);
          return;
        }
        Navigator.of(context).pop((
          price: asAmount(_controller.text),
          note: _changed ? _note.text.trim() : '',
        ));
      },
      child: Text(context.l10n.setButton),
    ),
  ];
}

class _ReturnDialog extends StatefulWidget {
  const _ReturnDialog({
    this.advance = 0,
    this.cardCharge = 0,
    this.advanceMethod = 'Cash',
    this.parts = const {},
  });

  /// The card charge that goes back with the advance.
  final num cardCharge;

  /// Taken at intake: given back, or kept as the fee — asked, not assumed.
  final num advance;

  /// How the advance came in: where "how did it go back" starts.
  final String advanceMethod;

  /// What was paid in each way: more than one can go back the same ways
  /// (R-104).
  final Map<String, num> parts;

  @override
  State<_ReturnDialog> createState() => _ReturnDialogState();
}

class _ReturnDialogState extends State<_ReturnDialog> {
  final _controller = TextEditingController();

  /// Given back or kept as the fee: tapped, never assumed (owner,
  /// 2026-12-24). Null until then.
  bool? _refund;
  String? _refundError;

  bool get _twoWays => widget.parts.length > 1;

  /// How the advance was paid, else the shop's usual way to pay (owner,
  /// 2026-12-29), else nothing: tapped (owner, 2026-12-30).
  late String? _method = _twoWays
      ? kSameWay
      : const ['Cash', 'UPI', 'Card'].contains(widget.advanceMethod)
      ? widget.advanceMethod
      : usualPayHere(context)?.method;
  String? _methodError;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InputSheet(
    title: Text(context.l10n.returnedWithoutRepair),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HelpAbove(
          title: context.l10n.why,
          body: context.l10n.goesOnTheRecord,
          child: BigBox(
            controller: _controller,
            child: TextField(
              textInputAction: TextInputAction.next,
              key: const Key('return-reason'),
              controller: _controller,
              decoration: InputDecoration(
                label: FieldLabel(context.l10n.why, required: true),
                // No checklist here: there is nothing to verify on a phone nobody
                // worked on. The reason is what the record needs instead.
                errorText: _error,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
          ),
        ),
        // The usual reasons, one tap each; anything else can be typed.
        PickRow(
          keyPrefix: 'return-why',
          typed: _controller.text,
          values: [
            context.l10n.reasonNoParts,
            context.l10n.reasonCustomerDeclined,
            context.l10n.reasonCannotRepair,
            context.l10n.reasonTooCostly,
          ],
          // A picked reason answers the error too (report 2 #9).
          onPicked: (v) => setState(() {
            _controller.text = v;
            _error = null;
          }),
        ),
        if (widget.advance > 0) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.advanceWhatHappened(rupees(widget.advance)),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          ChoiceRow<bool>(
            key: const Key('return-advance'),
            values: const [true, false],
            selected: _refund,
            labelOf: (r) => r
                ? context.l10n.advanceGivenBack
                : context.l10n.advanceKeptAsFee,
            keyOf: (r) => Key(r ? 'advance-refund' : 'advance-keep'),
            onPicked: (r) => setState(() {
              _refund = r;
              _refundError = null;
            }),
          ),
          PickError(_refundError),
          // Given back: asked how, as the hand-over asks for change
          // (report 2 #2, the same question here).
          if (_refund == true) ...[
            const SizedBox(height: 10),
            Text(
              context.l10n.advanceHowBack,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            PayTiles(
              key: const Key('return-refund-method'),
              ways: [if (_twoWays) kSameWay, 'Cash', 'UPI', 'Card'],
              picked: _method,

              keyOf: (m) => Key('return-refund-$m'),
              onPicked: (m) => setState(() {
                _method = m;
                _methodError = null;
              }),
            ),
            PickError(_methodError),
            if (_method == kSameWay) ...[
              const SizedBox(height: 8),
              Text(
                [
                  for (final e in widget.parts.entries)
                    '${shopValue(context, e.key)} ${rupees(e.value)}',
                ].join(' · '),
                key: const Key('return-back-parts'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
            if (widget.cardCharge > 0) ...[
              const SizedBox(height: 8),
              Text(
                context.l10n.advanceBackWithCharge(
                  rupees(roundMoney(widget.advance + widget.cardCharge)),
                ),
                key: const Key('return-back-total'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ],
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        key: const Key('return-confirm'),
        onPressed: () {
          if (_controller.text.trim().isEmpty) {
            setState(() => _error = context.l10n.returnNeedReason);
            return;
          }
          if (widget.advance > 0 && _refund == null) {
            setState(() => _refundError = context.l10n.pickAdvanceBackOrKept);
            return;
          }
          if (_refund == true && _method == null) {
            setState(() => _methodError = context.l10n.pickHowBack);
            return;
          }
          Navigator.of(context)
              .pop((_controller.text.trim(), _refund ?? false, _method ?? ''));
        },
        child: Text(context.l10n.returnIt),
      ),
    ],
  );
}

/// THE REPAIR'S MONEY, ENTRY BY ENTRY
///
/// What was quoted and charged; every payment with what it was for, how it was
/// paid and the day (the advance, the change given back, what was collected at
/// pickup); what is still to collect. For those who may see costs, what it
/// cost (raw material, labour, each part) and what was made. After the
/// hand-over this is the answer to "how much, how, for what" that only the
/// print used to give.
/// On a repair of the shop's own phone: which phone, and the way back to it.
class _StockPhoneCard extends StatelessWidget {
  const _StockPhoneCard({required this.order});

  final ServiceOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      key: const Key('stock-phone-card'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FactIcon(
                  SolarIconsOutline.smartphone,
                  meaning: l10n.stockPhoneCardTitle,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HelpTitle(
                        text: l10n.stockPhoneCardTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        help: l10n.stockPhoneCardHint,
                        size: 18,
                        beside: true,
                      ),
                      const SizedBox(height: 2),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            WideButton(
              key: const Key('open-stock-phone-card'),
              onPressed: () => openPage(
                context,
                '/inventory/second-hand/${order.stockDeviceId}',
              ),
              icon: SolarIconsOutline.squareArrowRightUp,
              label: l10n.stockOpenPhone,
            ),
          ],
        ),
      ),
    );
  }
}

class _RepairMoney extends StatelessWidget {
  const _RepairMoney({required this.order});

  final ServiceOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final margins = canSeeMargins(context);
    final entries = [
      for (final p in advanceLedger(order)) ...[
        LedgerEntry(
          what: p.amount < 0 ? l10n.ledgerGivenBack : l10n.ledgerAdvance,
          amount: p.amount,
          method: p.method,
          at: p.at,
          note: p.note,
        ),
        // Paid by card: the charge on top (owner, 2026-12-22).
        if (p.charge != 0)
          LedgerEntry(
            what: cardChargeWords(l10n, p.cardKind, p.cardChargePct),
            amount: p.charge,
            method: p.method,
            at: p.at,
          ),
      ],
      // Paid at pickup in two ways: a line for each part.
      if (order.pickupParts.isNotEmpty) ...[
        for (final p in order.pickupParts)
          LedgerEntry(
            what: l10n.ledgerAtPickup,
            amount: p.amount,
            method: p.method,
            at: p.at,
          ),
      ] else if (order.pickupPayment != null && order.pickupPayment!.amount > 0)
        LedgerEntry(
          what: l10n.ledgerAtPickup,
          amount: order.pickupPayment!.amount,
          method: order.pickupPayment!.method,
          at: order.pickupPayment!.at,
        ),
      // Paid by card at hand-over: the charge on top (owner, 2026-12-22).
      if (order.cardCharge > 0)
        LedgerEntry(
          what: cardChargeWords(l10n, order.cardKind, order.cardChargePct),
          amount: order.cardCharge,
          method: 'Card',
          at: order.pickupPayment?.at,
        ),
      // Taken from their wallet at hand-over: no new money, but paid.
      if (order.walletUsed > 0)
        LedgerEntry(
          what: l10n.paidFromWallet,
          amount: order.walletUsed,
          at: order.completedAt,
        ),
      for (final p in order.duePayments) ...[
        LedgerEntry(
          what: l10n.ledgerDueCollected,
          amount: p.amount,
          method: p.method,
          at: p.at,
          note: p.note,
        ),
        if (p.charge != 0)
          LedgerEntry(
            what: cardChargeWords(l10n, p.cardKind, p.cardChargePct),
            amount: p.charge,
            method: p.method,
            at: p.at,
          ),
      ],
    ];
    Widget line(String label, String value, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 8),
          // Flexible: a long value ("not charged yet" in Tamil) wraps rather
          // than running off the card.
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: TextStyle(fontWeight: bold ? FontWeight.w800 : null),
              ),
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.zero,
      child: Card(
        key: const Key('repair-money'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.currency_rupee, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    l10n.money,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              line(l10n.estimateQuoted, rupees(order.estimatedPrice)),
              // Null, not zero, until it is charged.
              line(
                l10n.charged,
                order.finalPrice == null
                    ? l10n.notChargedYet
                    : rupees(order.finalPrice),
                bold: order.finalPrice != null,
              ),
              if (order.priceChangeToTell) line(l10n.priceWhy, order.priceNote),
              // A discount at hand-over: the charge above is after it.
              if (order.discount > 0)
                line(
                  l10n.repairDiscount,
                  [
                    '- ${rupees(order.discount)}',
                    if (order.discountReason.isNotEmpty) order.discountReason,
                    if (order.discountBy.isNotEmpty) order.discountBy,
                  ].join(' · '),
                ),
              // Handed back on a bill, which holds its money: one tap opens
              // it (owner, 2026-12-24).
              if (order.onBill)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TapPill(
                      key: const Key('repair-on-bill'),
                      onTap: () => openPage(context, '/sales/${order.saleId}'),
                      icon: SolarIconsOutline.bill,
                      label: l10n.repairOnBill(order.saleNumber),
                    ),
                  ),
                ),
              const Divider(height: 18),
              MoneyLedger(
                title: l10n.ledgerPaid,
                entries: entries,
                totalLabel: l10n.ledgerPaidTotal,
                // Still to collect while it is open; nothing once handed back.
                remainingLabel: order.closed
                    ? l10n.ledgerStillDue
                    : l10n.ledgerStillToCollect,
                // Open: what they pay at hand-over. Handed back: what was
                // left on their account and has not been collected. On a
                // sale bill, what that bill still has owing (flow review #6).
                remaining: order.closed
                    ? order.onBill
                          ? _billOwing(context, order) ??
                                repairBalanceDue(order)
                          : repairBalanceDue(order)
                    : order.toCollect,
                emptyText: l10n.ledgerNothingYet,
              ),
              // More money towards the job while it is in the shop: one more
              // payment, not an edit of the running total.
              if (!order.closed && !order.isShopStock)
                Padding(
                  padding: const EdgeInsets.only(top: ButtonGap.between),
                  child: WideButton(
                    key: const Key('repair-take-advance'),
                    onPressed: () => _takeAdvance(context, order),
                    icon: SolarIconsOutline.banknote,
                    label: l10n.repairsTakeAdvance,
                  ),
                ),
              // The advance was more than the job: what went back (#19). On
              // a bill, only what the bill did not take (flow review 38).
              if (order.closed &&
                  order.finalPrice != null &&
                  changeGivenBackOf(order) > 0)
                line(
                  l10n.changeGivenBack,
                  [
                    rupees(changeGivenBackOf(order)),
                    if (order.payments.where((p) => p.amount < 0).lastOrNull
                        case final back?)
                      shopValue(context, back.method),
                  ].join(' · '),
                ),
              if (margins) ...[
                const Divider(height: 18),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    l10n.ledgerCosts,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                line(l10n.rawMaterial, rupees(order.rawMaterialCost)),
                // Which suppliers it came from, a part of the line above.
                for (final b in order.rawMaterialFrom)
                  line('· ${b.supplier}', rupees(b.amount)),
                line(l10n.outsideLabour, rupees(order.outsideLabourCost)),
                if (order.outsideLabourBy.isNotEmpty)
                  line(l10n.outsideLabourPerson, order.outsideLabourBy),
                // What has actually gone out to them, one line a payment.
                for (final p in order.outsideLabourPayments)
                  line(
                    [
                      [
                        if (p.at != null) formatDay(p.at!),
                        shopValue(context, p.method),
                      ].join(' · '),
                      if (p.note.isNotEmpty) p.note,
                    ].join('\n'),
                    '− ${rupees(p.amount)}',
                  ),
                if (order.outsideLabourCost > 0) ...[
                  if (order.outsideLabourPayments.isNotEmpty)
                    line(
                      l10n.outsideLabourPaidSoFar,
                      rupees(order.outsideLabourPaid),
                    ),
                  line(
                    l10n.outsideLabourStillOwed,
                    rupees(order.outsideLabourOwed),
                    bold: order.outsideLabourOwed > 0,
                  ),
                ],
                if (order.outsideLabourOwed > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: ButtonGap.between,
                    ),
                    child: WideButton(
                      key: const Key('repair-pay-outside'),
                      onPressed: () => payOutsideLabourSheet(context, order),
                      icon: SolarIconsOutline.handShake,
                      label: l10n.outsideLabourPayButton,
                    ),
                  ),
                for (final p in order.partsUsed)
                  line(
                    '${p.name}${p.quantity > 1 ? ' × ${p.quantity}' : ''}',
                    rupees(p.unitCost * p.quantity),
                  ),
                line(l10n.costs, rupees(order.costs), bold: true),
                const SizedBox(height: 6),
                // Two numbers, one tap: no hunting through the edit form.
                // The owner at any time, as in More; staff only while the
                // job is open, never after the bill (flow review 16).
                if (context.watch<AuthState>().can(Perm.repairCosts) &&
                    (isShopAdmin(context) || !order.closed))
                  Material(
                    color: GreenWhite.soft,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: GreenWhite.edge),
                    ),
                    child: InkWell(
                      key: const Key('repair-edit-costs'),
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _editCosts(context, order),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              SolarIconsOutline.pen,
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                l10n.editCosts,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const Divider(height: 18),
                line(
                  order.closed ? l10n.profitMade : l10n.profitAtEstimate,
                  order.closed
                      ? (order.realisedProfit == null
                            ? l10n.notChargedYet
                            : rupees(order.realisedProfit))
                      : rupees(order.estimatedProfit),
                  bold: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One more advance on an open job: how much and how, added as its own
/// payment (ServiceRepository.addAdvance). The method starts where the last
/// advance on this phone was taken.
Future<void> _takeAdvance(BuildContext context, ServiceOrder order) async {
  final repo = context.read<ServiceRepository>();
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final settings = shopSettingsOf(context);
  final toCollect = order.toCollect;
  final picked = await showInputSheet<List<MoneyTaken>>(
    context: context,
    askBeforeClose: true,
    builder: (_) => MoneySheet(
      name: 'take-advance',
      title: l10n.repairsTakeAdvance,
      amountLabel: l10n.repairsAdvanceAmount,
      amountRequired: true,
      amountIcon: true,
      autofocus: true,
      amountHelper: toCollect > 0
          ? '${l10n.ledgerStillToCollect}: ${rupees(toCollect)}'
          : null,
      check: (amount) => amount <= 0 ? l10n.amountNeeded : null,
      confirm: l10n.repairsTakeAdvance,
      confirmKey: const Key('take-advance-save'),
      confirmIcon: SolarIconsOutline.banknote,
      settings: settings,
      rowKey: const Key('take-advance-method'),
      keyOf: (m) => Key('take-advance-$m'),
    ),
  );
  if (picked == null || picked.isEmpty || !context.mounted) return;
  // One advance, or the cash part and the UPI part of a split, each its own
  // payment on the job (change A), as a split advance on a new job is.
  if (!await guardRun(context, () async {
    for (final part in picked) {
      await repo.addAdvance(
        order.id,
        amount: part.amount,
        method: part.method,
        cardKind: part.cardKind,
        cardChargePct: part.cardChargePct,
        note: part.note,
      );
    }
  })) {
    return;
  }
  final taken = picked.fold<num>(0, (t, p) => t + p.amount);
  messenger.showSnackBar(
    SnackBar(
      content: Text(l10n.repairsAdvanceTaken(rupees(roundMoney(taken)))),
    ),
  );
}

/// Raw material and outside labour for one job, in a small sheet.
Future<void> _editCosts(BuildContext context, ServiceOrder order) async {
  final repo = context.read<ServiceRepository>();
  // An empty box comes back null: not known yet (flow review 16).
  final picked =
      await showInputSheet<(num?, num?, String, bool?, List<RawBuy>)>(
        context: context,
        askBeforeClose: true,
        builder: (_) => _CostsSheet(order: order),
      );
  if (picked == null || !context.mounted) return;
  final settings = settingsOrNull(context);
  // The shop's own phone: a job cost as big as what the phone was bought
  // for is asked about before it is kept (cost_check.dart).
  if (order.isShopStock) {
    SecondHandDevice? phone;
    try {
      phone = context.read<SecondHandRepository>().byId(order.stockDeviceId);
    } on ProviderNotFoundException {
      phone = null;
    }
    if (phone != null &&
        !await confirmCostIfBig(
          context,
          cost: (picked.$1 ?? 0) + (picked.$2 ?? 0) + order.partsCost,
          buyPrice: phone.purchasePrice,
        )) {
      return;
    }
    if (!context.mounted) return;
  }
  final saved = await guardSave<ServiceOrder>(
    context,
    () => repo.setCosts(
      order.id,
      // Both written, as before; a 0 from "No cost" is kept apart from a
      // box left empty, which is not known yet (flow review 16).
      rawMaterial: picked.$1 ?? 0,
      rawFrom: picked.$5,
      outsideLabour: picked.$2 ?? 0,
      outsideBy: picked.$3,
      rawNone: picked.$1 == 0,
      outsideNone: picked.$2 == 0,
    ),
  );
  final done = saved != null;
  // The shop's own phone, already back from this repair: the job's line on
  // the phone follows the new costs, so the phone's cost and profit stay
  // right (R-115). Its asking price is left as it is.
  if (saved != null && saved.isShopStock && context.mounted) {
    await _jobCostOntoPhone(context, saved);
  }
  if (done) {
    await keepUsualPriceIfTicked(
      settings,
      person: picked.$3,
      problems: order.complaints,
      price: picked.$2 ?? 0,
      keep: picked.$4,
    );
  }
}

/// [job]'s costs, changed after Repair done, put on its phone's line for it
/// ([withJobCostUpdated]). Nothing when the phone has no line for the job
/// yet: Repair done puts it on then.
Future<void> _jobCostOntoPhone(BuildContext context, ServiceOrder job) async {
  SecondHandRepository? stock;
  try {
    stock = context.read<SecondHandRepository>();
  } on ProviderNotFoundException {
    stock = null;
  }
  final phone = stock?.byId(job.stockDeviceId);
  if (stock == null || phone == null) return;
  final updated = withJobCostUpdated(phone, job);
  if (updated == null) return;
  final phones = stock;
  await guardRun(context, () => phones.save(updated, opened: phone));
}

/// The row of the shop's outside-labour people: tap one, or "+ New" to add a
/// name that joins the list for next time. A tap on the one marked clears it.
class OutsidePersonRow extends StatelessWidget {
  const OutsidePersonRow({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    List<String> names;
    SettingsRepository? settings;
    try {
      settings = context.watch<SettingsRepository>();
      names = settings.settings.list(OptionKind.outsideLabour).sorted;
    } on ProviderNotFoundException {
      names = const [];
    }
    Future<void> add(String typed) async {
      final name = await addContactPerson(
        context,
        ContactKind.outsidePerson,
        settings: settings,
        typed: typed,
      );
      if (name != null) onChanged(name);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.outsideLabourPerson,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 6),
        PickRow(
          keyPrefix: 'outside-person',
          // [typed] is who is picked, not a box: a find box of its own.
          findBox: true,
          values: [
            if (value.isNotEmpty && !names.contains(value)) value,
            ...names,
          ],
          typed: value,
          addLabel: (v) => l10n.addNamed('"$v"'),
          onNew: () => add(''),
          onAdd: add,
          onPicked: (v) => onChanged(v == value ? '' : v),
        ),
        if (value.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              value,
              key: const Key('outside-person-picked'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }
}

class _CostsSheet extends StatefulWidget {
  const _CostsSheet({required this.order});

  final ServiceOrder order;

  @override
  State<_CostsSheet> createState() => _CostsSheetState();
}

class _CostsSheetState extends State<_CostsSheet> {
  // The hand-over's boxes (flow review 16): "No cost" is a tap, and an
  // empty box is not known yet.
  late final _raw = TextEditingController(
    text: costBoxText(
      widget.order.rawMaterialCost,
      none: widget.order.rawCostNone,
    ),
  );
  late final _outside = TextEditingController(
    text: costBoxText(
      widget.order.outsideLabourCost,
      none: widget.order.outsideCostNone,
    ),
  );
  late String _by = widget.order.outsideLabourBy;
  late List<RawBuy> _rawFrom = widget.order.rawMaterialFrom;
  String? _outsideError;
  bool? _keepUsual;

  @override
  void dispose() {
    _raw.dispose();
    _outside.dispose();
    super.dispose();
  }

  /// Changed since it opened: closing would lose it (flow review 47).
  bool get _typed =>
      _raw.text !=
          (widget.order.rawMaterialCost > 0
              ? '${widget.order.rawMaterialCost}'
              : '') ||
      _outside.text !=
          (widget.order.outsideLabourCost > 0
              ? '${widget.order.outsideLabourCost}'
              : '') ||
      _by != widget.order.outsideLabourBy ||
      !listEquals(_rawFrom, widget.order.rawMaterialFrom);

  @override
  Widget build(BuildContext context) =>
      AskBeforeClose(typed: () => _typed, child: _sheet(context));

  Widget _sheet(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.ledgerCosts),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BigBox(
            controller: _raw,
            child: TextField(
              key: const Key('costs-raw'),
              controller: _raw,
              autofocus: _rawFrom.isEmpty,
              // Their sum once a supplier is picked.
              readOnly: _rawFrom.isNotEmpty,
              keyboardType: moneyKeyboard,
              inputFormatters: moneyInput(),
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l10n.rawMaterial,
                prefixIcon: const Icon(Icons.currency_rupee, size: 20),
              ),
            ),
          ),
          NoCostChip(
            chipKey: const Key('costs-raw-none'),
            picked: _raw.text.trim() == '0',
            onTap: () => setState(() {
              _raw.text = _raw.text.trim() == '0' ? '' : '0';
              _rawFrom = const [];
            }),
          ),
          RawSuppliers(
            value: _rawFrom,
            cost: _raw,
            onChanged: (v) => setState(() => _rawFrom = v),
          ),
          BigBox(
            controller: _outside,
            child: TextField(
              key: const Key('costs-outside'),
              controller: _outside,
              keyboardType: moneyKeyboard,
              inputFormatters: moneyInput(),
              decoration: InputDecoration(
                labelText: l10n.outsideLabour,
                prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                errorText: _outsideError,
              ),
              onChanged: (_) => setState(() => _outsideError = null),
            ),
          ),
          NoCostChip(
            chipKey: const Key('costs-outside-none'),
            picked: _outside.text.trim() == '0',
            onTap: () => setState(() {
              _outside.text = _outside.text.trim() == '0' ? '' : '0';
              _outsideError = null;
            }),
          ),
          const SizedBox(height: 10),
          OutsidePersonRow(
            value: _by,
            onChanged: (v) => setState(() {
              _by = v;
              _outsideError = null;
              fillUsualPrice(
                context,
                person: v,
                problems: widget.order.complaints,
                cost: _outside,
              );
            }),
          ),
          UsualPriceBox(
            person: _by,
            problems: widget.order.complaints,
            cost: _outside.text,
            keep: _keepUsual,
            onKeepChanged: (v) => setState(() => _keepUsual = v),
            onUse: (v) => setState(() => _outside.text = formatMoneyInput(v)),
          ),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('costs-save'),
          onPressed: () {
            final outside = asAmount(_outside.text);
            // Not less than what the outside person has already been paid.
            if (outside < widget.order.outsideLabourPaid) {
              setState(
                () => _outsideError = ruleText(
                  context,
                  outsideCostBelowPaid(widget.order.outsideLabourPaid),
                ),
              );
              return;
            }
            // Nor another person once the one on it was paid (R-106).
            final moved = outsidePersonChangeProblem(widget.order, _by);
            if (moved != null) {
              setState(() => _outsideError = ruleText(context, moved));
              return;
            }
            num? typed(TextEditingController c) =>
                c.text.trim().isEmpty ? null : asAmount(c.text);
            Navigator.of(context)
                .pop((typed(_raw), typed(_outside), _by, _keepUsual, _rawFrom));
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// Pays the outside person: to whom (the row), how much, how, today. The name
/// goes on the job when it was not there yet, so the payment says whom it
/// went to.
Future<void> payOutsideLabourSheet(
  BuildContext context,
  ServiceOrder order,
) async {
  final repo = context.read<ServiceRepository>();
  final l10n = context.l10n;
  var by = order.outsideLabourBy;
  final paid = await showInputSheet<List<MoneyTaken>>(
    context: context,
    askBeforeClose: true,
    builder: (_) => _PayOutsideSheet(order: order, onPerson: (v) => by = v),
  );
  if (paid == null || !context.mounted) return;
  by = by.trim();
  final messenger = ScaffoldMessenger.of(context);
  final done = await guardRun(context, () async {
    refuseHalfSplitOffline([
      for (final p in paid) p.amount,
    ], order.outsideLabourOwed);
    // The name goes on the job only when it had none. Paying someone else
    // never moves the job (and what was paid on it) to them; the sheet
    // refuses that. Only the name: the costs stay as the job has them now.
    if (order.outsideLabourBy.trim().isEmpty && by.isNotEmpty) {
      await repo.setCosts(order.id, outsideBy: by);
    }
    // One payment, or the cash part and the UPI part of a split, each its
    // own entry; the rest stays owed to them (change A).
    for (final p in paid) {
      await repo.payOutsideLabour(
        order.id,
        amount: p.amount,
        method: p.method,
        note: p.note,
      );
    }
  });
  if (done) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.outsideLabourPaidSaved(by))),
    );
  }
}

/// The shared money sheet, with the person over the amount.
class _PayOutsideSheet extends StatefulWidget {
  const _PayOutsideSheet({required this.order, required this.onPerson});

  final ServiceOrder order;
  final ValueChanged<String> onPerson;

  @override
  State<_PayOutsideSheet> createState() => _PayOutsideSheetState();
}

class _PayOutsideSheetState extends State<_PayOutsideSheet> {
  late String _by = widget.order.outsideLabourBy;
  String? _byError;

  bool _personIsRight() {
    final l10n = context.l10n;
    final onJob = widget.order.outsideLabourBy.trim();
    setState(() {
      _byError = _by.trim().isEmpty
          ? l10n.outsideLabourNeedPerson
          // The job is another person's: what is paid here is counted for
          // them, so someone else is not paid here.
          : onJob.isNotEmpty && _by.trim() != onJob
          ? l10n.outsideLabourPayOnlyJobs(onJob)
          : null;
    });
    return _byError == null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final owed = widget.order.outsideLabourOwed;
    return MoneySheet(
      name: 'outside-pay',
      title: l10n.outsideLabourPayTitle,
      intro: l10n.outsideLabourOwedHint(rupees(owed)),
      above: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutsidePersonRow(
            value: _by,
            onChanged: (v) {
              setState(() {
                _by = v;
                _byError = null;
              });
              widget.onPerson(v);
            },
          ),
          if (_byError case final e?)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                e,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      alsoCheck: _personIsRight,
      owed: owed,
      amountLabel: l10n.outsideLabourPayAmount,
      amountRequired: true,
      amountIcon: true,
      check: (amount) {
        final problem = outsideLabourPaymentProblem(widget.order, amount);
        return problem == null ? null : ruleText(context, problem);
      },
      confirm: l10n.save,
      confirmKey: const Key('outside-pay-save'),
      rowKey: const Key('outside-pay-method'),
      // Money out: no card charge.
      cardCharge: false,
      moneyOut: true,
    );
  }
}

/// Products with something on the shelf, searchable, one tap to pick.
class _PartPicker extends StatefulWidget {
  const _PartPicker({required this.products});

  final List<Product> products;

  @override
  State<_PartPicker> createState() => _PartPickerState();
}

class _PartPickerState extends State<_PartPicker> {
  String _query = '';

  /// '' is every category.
  String _category = '';

  @override
  Widget build(BuildContext context) {
    final categories = groupsByCount(widget.products.map((p) => p.category));
    final rows = widget.products
        .where(
          (p) =>
              p.matches(_query) &&
              (_category.isEmpty || p.category.trim() == _category),
        )
        .toList();
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    // Above the keyboard while typing, above the phone's own buttons when
    // not: the last parts were behind them (B-25).
    final below = keyboard > 0 ? keyboard : media.viewPadding.bottom;
    return Container(
      height: math.min(
        media.size.height * 0.7 + keyboard,
        media.size.height - media.viewPadding.top - 60,
      ),
      padding: EdgeInsets.only(bottom: below),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              textInputAction: TextInputAction.search,
              key: const Key('part-search'),
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: boxIcon(
                  const Icon(SolarIconsOutline.magnifier, size: 20),
                ),
                hintText: context.l10n.usePartFromStock,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          if (categories.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: ChoiceRow<String>(
                values: ['', ...categories],
                selected: _category,
                labelOf: (c) =>
                    c.isEmpty ? context.l10n.all : shopValue(context, c),
                keyOf: (c) => Key('part-category-${c.isEmpty ? 'all' : c}'),
                onPicked: (c) => setState(() => _category = c),
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                for (final p in rows)
                  PickTile(
                    key: Key('part-${p.id}'),
                    icon: SolarIconsOutline.sledgehammer,
                    title: p.title,
                    subtitle: [
                      context.l10n.nowOnTheShelf('${p.stockCount}'),
                      if (p.category.isNotEmpty) shopValue(context, p.category),
                    ].join(' · '),
                    onTap: () => Navigator.of(context).pop(p),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The top of the job (layout B): its photos, big and swipeable, and over
/// their edge where it stands, the phone, what is wrong with it, and the
/// customer with Call and WhatsApp.
class _Header extends StatelessWidget {
  const _Header({required this.order, required this.now});

  final ServiceOrder order;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final c = context.shopColors;
    final lifecycle = order.lifecycleAt(now);
    final (Color fg, Color soft) = switch (lifecycle) {
      OrderLifecycle.overdue => (c.stop, c.stopSoft),
      OrderLifecycle.closed => (c.done, c.doneSoft),
      OrderLifecycle.open when isReady(order.status) => (c.good, c.goodSoft),
      OrderLifecycle.open => (GreenWhite.greenInk, GreenWhite.soft),
    };
    return DetailHero(
      photos: order.photos,
      photosKey: const Key('repair-hero'),
      summaryKey: const Key('repair-summary'),
      summary: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (order.orderNumber.isNotEmpty)
                Text(
                  order.orderNumber,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              StatusPill(
                serviceStatusLabel(context, order.status),
                color: fg,
                soft: soft,
              ),
              if (lifecycle == OrderLifecycle.overdue)
                StatusPill(
                  orderLifecycleLabel(context, lifecycle),
                  color: c.stop,
                  soft: c.stopSoft,
                  icon: SolarIconsOutline.clockCircle,
                ),
            ],
          ),
          const SizedBox(height: 8),
          SummaryTitle(
            order.modelNotSure && order.model.isEmpty
                ? [
                    order.device,
                    l10n.repModelNotSure,
                  ].where((p) => p.isNotEmpty).join(' · ')
                : order.device.isEmpty
                ? order.title
                : order.device,
          ),
        ],
      ),
    );
  }
}

/// Where a job is, in the four steps the customer cares about:
/// 0 received, 1 being worked on (waiting for parts or for a yes counts),
/// 2 ready, 3 handed back.
int trackStepOf(String status) => switch (status) {
  'Received' => 0,
  'Ready' => 2,
  'Completed' || 'Returned' => 3,
  _ => 1,
};

/// Received → Working → Ready → Handed back, with the current step marked.
class _Track extends StatelessWidget {
  const _Track({required this.step, this.status});

  final int step;

  /// The job's own status. While it is being worked on but is really
  /// waiting — for a part, for the customer's yes — the middle step says
  /// that, so the track and the status buttons below it never give two
  /// different answers to "where is it now?".
  final String? status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final middle = step == 1 && status != null && status != 'In Progress'
        ? serviceStatusLabel(context, status!)
        : l10n.trackWorking;
    final labels = [
      l10n.trackReceived,
      middle,
      l10n.homeReady,
      step == 3 && status == 'Returned'
          ? serviceStatusLabel(context, 'Returned')
          : l10n.trackHandedBack,
    ];
    Widget dot(int i) {
      final done = i < step;
      final here = i == step;
      return Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done || here ? GreenWhite.green : AppTheme.surface,
          border: Border.all(
            color: done || here ? GreenWhite.greenInk : AppTheme.borderSubtle,
            width: 2,
          ),
        ),
        child: done
            ? const Icon(
                SolarIconsOutline.checkCircle,
                size: 14,
                color: Colors.white,
              )
            : here
            ? Center(
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              )
            : null,
      );
    }

    return Semantics(
      label: labels[step.clamp(0, 3)],
      child: Column(
        key: Key('track-$step'),
        children: [
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0)
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i <= step
                          ? GreenWhite.green
                          : AppTheme.borderSubtle,
                    ),
                  ),
                dot(i),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: Text(
                    labels[i],
                    textAlign: switch (i) {
                      0 => TextAlign.left,
                      3 => TextAlign.right,
                      _ => TextAlign.center,
                    },
                    maxLines: 2,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: i == step ? FontWeight.w700 : null,
                      color: i == step ? AppTheme.text : AppTheme.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Who is on the job. The owner changes it here, from the job itself; the
/// new person's phone takes over its reminders and alarms.
class _TechnicianCard extends StatelessWidget {
  const _TechnicianCard({required this.order, required this.canChange});

  final ServiceOrder order;
  final bool canChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = personLabel(context, order.technician);
    return Card(
      key: const Key('technician-card'),
      child: ListTile(
        // The icon says "technician"; the name is what matters.
        leading: FactIcon(
          SolarIconsOutline.userHands,
          meaning: l10n.technician,
        ),
        // Named, like every other fact: "nobody yet" alone did not say
        // what nobody was.
        title: Text(
          l10n.technician,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppTheme.textSecondary, fontSize: 12.5),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name.isNotEmpty
                  ? (order.technicianUid.isEmpty
                        ? l10n.technicianNotLinked(name)
                        : name)
                  : order.outsideOnly
                  ? l10n.technicianOutside(order.outsideLabourBy.trim())
                  : l10n.nobodyYet,
              key: const Key('tech-card-name'),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppTheme.text,
              ),
            ),
            // A shop technician on the job who sent part of it outside:
            // who did the outside work, seen by everyone, not only in Money.
            if (name.isNotEmpty && order.outsideLabourBy.trim().isNotEmpty)
              Text(
                l10n.technicianOutside(order.outsideLabourBy.trim()),
                key: const Key('tech-card-outside'),
              ),
          ],
        ),
        trailing: canChange
            ? TextButton(
                key: const Key('technician-change'),
                onPressed: () => _change(context),
                child: Text(l10n.technicianChange),
              )
            : null,
        onTap: canChange ? () => _change(context) : null,
      ),
    );
  }

  Future<void> _change(BuildContext context) async {
    final repo = context.read<ServiceRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    // (uid, name) for a staff member; (_outsidePick, name) for an outside
    // labour person.
    final picked = await showModalBottomSheet<(String, String)>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheet) {
        // Picking an outside person calls onPicked('', '') and then
        // onOutsidePicked in the same tap: the sheet closes once, after
        // both, with the last choice.
        (String, String)? choice;
        var closing = false;
        void choose((String, String) c) {
          choice = c;
          if (closing) return;
          closing = true;
          Future.microtask(() {
            if (sheet.mounted) Navigator.of(sheet).pop(choice);
          });
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HelpTitle(
                  text: l10n.technician,
                  style: Theme.of(sheet).textTheme.titleMedium,
                  help: l10n.technicianPickHint,
                  size: 18,
                  beside: true,
                ),
                const SizedBox(height: 10),
                TechnicianPicker(
                  uid: order.technicianUid,
                  name: order.technician,
                  outsideBy: order.outsideLabourBy,
                  onPicked: (uid, name) => choose((uid, name)),
                  onOutsidePicked: (name) => choose((_outsidePick, name)),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null || !context.mounted) return;
    final (uid, name) = picked;
    if (uid == _outsidePick) {
      await _putOutside(context, name);
      return;
    }
    if (uid == order.technicianUid && name == order.technician) return;
    final ok = await guardRun(
      context,
      () => repo.save(
        order.copyWith(
          technician: name,
          technicianUid: uid,
          assignedAt: uid.isEmpty ? null : DateTime.now(),
          assignedBy: context.read<AuthState>().user?.uid ?? '',
        ),
        opened: order,
      ),
    );
    if (!ok) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.technicianChanged(name))),
    );
  }

  /// The outside labour person becomes the one on the job: nobody from the shop, and the same person in the job's costs.
  Future<void> _putOutside(BuildContext context, String name) async {
    final repo = context.read<ServiceRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final ok = await guardRun(context, () async {
      // Asked before the shop's person comes off: a job that already paid
      // another outside person keeps them (R-106).
      final moved = outsidePersonChangeProblem(
        repo.byId(order.id) ?? order,
        name,
      );
      if (moved != null) throw moved;
      if (order.technician.isNotEmpty || order.technicianUid.isNotEmpty) {
        await repo.save(
          order.copyWith(
            technician: '',
            technicianUid: '',
            assignedBy: context.read<AuthState>().user?.uid ?? '',
          ),
          opened: order,
        );
      }
      // Through the costs write: a save merges and cannot take a name off.
      // Only the name: the costs stay as the job has them now, not as this
      // page last saw them.
      await repo.setCosts(order.id, outsideBy: name);
    });
    if (!ok) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.technicianChanged(l10n.technicianOutside(name))),
      ),
    );
  }
}

/// Marks an outside labour person picked in the change sheet.
const _outsidePick = '\u0000outside';

/// Who did what to the job, newest first: "Ready · 25/11/2026, 5:10 PM ·
/// by Suresh". Written by the repair store on every change.
class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.order});

  final ServiceOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    String what(RepairEvent e) => switch (e.kind) {
      'received' => l10n.historyReceived,
      'technician' =>
        e.detail.isEmpty
            ? l10n.historyTechnicianNone
            : l10n.historyTechnician(e.detail),
      'status' => l10n.historyStatus(serviceStatusLabel(context, e.detail)),
      'price' => l10n.historyPrice(rupees(num.tryParse(e.detail) ?? 0)),
      'handedBack' =>
        (num.tryParse(e.detail) ?? 0) > 0
            ? l10n.historyHandedBackPaid(rupees(num.parse(e.detail)))
            : l10n.historyHandedBack,
      'returned' => l10n.historyReturned,
      'part' => l10n.historyPart(e.detail),
      'partRemoved' => l10n.historyPartRemoved(e.detail),
      _ => e.kind,
    };
    final events = order.history.reversed.toList();
    return Card(
      key: const Key('repair-history'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.historyTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            for (final (i, e) in events.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5, right: 10),
                      child: Icon(
                        SolarIconsBold.record,
                        size: 8,
                        color: i == 0 ? GreenWhite.greenInk : AppTheme.border,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            what(e),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            [
                              formatDayTime(e.at),
                              if (e.byName.isNotEmpty) l10n.historyBy(e.byName),
                            ].join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What the sale bill a repair was handed back on still has owing, or null
/// when that bill is not on this phone (flow review #6).
num? _billOwing(BuildContext context, ServiceOrder order) {
  try {
    return context.watch<SalesRepository>().byId(order.saleId)?.balanceDue;
  } on ProviderNotFoundException {
    return null;
  }
}
