import 'package:solar_icons/solar_icons.dart';

import '../../../l10n/value_labels.dart';

import '../../widgets/field_help.dart';

import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../theme/green_white.dart';

import 'package:provider/provider.dart';

import '../../../app/nav.dart';
import '../../../data/customer_repository.dart';
import '../../../data/enquiry_repository.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../widgets/plain_notes.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/more_sheet.dart';
import '../../widgets/shop_ui.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/common/money.dart';
import '../../../domain/enquiries/enquiry.dart';
import '../../../domain/enquiries/enquiry_state.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';
import 'enquiry_form_sheet.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/came_in_message.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/detail_layout.dart';
import '../../../l10n/display_labels.dart';
import '../../../l10n/rule_messages.dart';
import '../../../domain/enquiries/enquiry_handoff.dart';
import '../../../data/second_hand_repository.dart';
import 'enquiry_won.dart';
import '../service/service_form_sheet.dart';
import '../../widgets/input_sheet.dart';
import '../sales/sale_form_sheet.dart';
import '../../widgets/loading.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/page_buttons.dart';

/// ONE ENQUIRY
///
/// What was asked, who asked, and what came of it.
///
/// The status chips are free to go anywhere, because an enquiry has no
/// workflow to protect — somebody who quoted a price and then heard the
/// customer went elsewhere moves it straight to Lost, and reopening a Lost
/// enquiry because they came back is an ordinary Tuesday.
///
/// The one exception is **Won**, which asks what it became. An enquiry marked
/// won with nothing to point at is how a conversion rate gets inflated.
class EnquiryDetailScreen extends StatelessWidget {
  const EnquiryDetailScreen({super.key, required this.id, this.phoneId});

  final String id;

  /// The stock phone a "phone came in" alert told them about, when the page
  /// was opened from one (flow review #4). Null: the best match is shown.
  final String? phoneId;

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<EnquiryRepository>();
    final enquiry = repo.byId(id);

    if (enquiry == null) {
      if (repo.loading) {
        return LoadingWords(first: context.l10n.loadingRecord, record: true);
      }
      // Older than the live list keeps: ask the server before saying it
      // is gone.
      return FetchingRecord(
        fetch: () => repo.fetchById(id),
        notFound: EmptyState(
          icon: SolarIconsOutline.magnifier,
          title: context.l10n.noEnquiry(id),
        ),
      );
    }

    final theme = Theme.of(context);
    final now = DateTime.now();
    final validation = validateEnquiry(enquiry);

    return Scaffold(
      body: DetailList(
        padding: const EdgeInsets.all(16),
        children: [
          // Layout B, as on the handset page (owner, 2026-12-13): the
          // summary over a panel on top, the status open, the rest folded.
          DetailHero(
            icon: SolarIconsOutline.chatRoundDots,
            summaryKey: const Key('enquiry-summary'),
            summary: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    // Open and not late: when to ring, not "Open" twice (#31).
                    if (enquiry.lifecycleAt(now) != EnquiryLifecycle.open)
                      _LifecyclePill(lifecycle: enquiry.lifecycleAt(now))
                    else if (enquiry.followUpAt != null)
                      StatusPill(
                        context.l10n.ringBackNamed(
                          formatDayAndTimeIfSet(enquiry.followUpAt!),
                        ),
                        color: GreenWhite.greenInk,
                        soft: GreenWhite.soft,
                        icon: SolarIconsOutline.incomingCall,
                      ),
                    // The status in the shop's words; an unrecognised one
                    // shows as itself (E12).
                    StatusPill(
                      shopValue(context, enquiry.status),
                      color: GreenWhite.greenInk,
                      soft: GreenWhite.soft,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SummaryTitle(enquiry.headline),
              ],
            ),
          ),
          NightAmount(
            keyName: 'money',
            label: enquiry.quotedPrice > 0
                ? context.l10n.quoted
                : context.l10n.theirBudget,
            amount: enquiry.quotedPrice > 0
                ? rupees(enquiry.quotedPrice)
                : enquiry.hasBudget
                ? rupees(enquiry.budget)
                : context.l10n.theyDidNotSay,
            side: [
              if (enquiry.quotedPrice > 0)
                Text(
                  '${context.l10n.theirBudget} ${enquiry.hasBudget ? rupees(enquiry.budget) : context.l10n.theyDidNotSay}',
                )
              else
                Text(context.l10n.notQuoted),
            ],
            child: FactBlock(context.l10n.money, {
              // Zero means they did not say, which is not a zero budget.
              context.l10n.theirBudget: enquiry.hasBudget
                  ? rupees(enquiry.budget)
                  : context.l10n.theyDidNotSay,
              if (enquiry.maxBudget > 0)
                context.l10n.maximumBudget: rupees(enquiry.maxBudget),
              context.l10n.quoted: enquiry.quotedPrice > 0
                  ? rupees(enquiry.quotedPrice)
                  : context.l10n.notQuoted,
            }),
          ),
          if (enquiry.quotedOverBudget)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                // Usually the reason the answer was no.
                context.l10n.quotedAgainstBudget(
                  formatIndianNumber(enquiry.quotedPrice),
                  formatIndianNumber(enquiry.budget),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          PersonCard(
            role: context.l10n.whoAsked,
            name: enquiry.customerName.isEmpty
                ? context.l10n.noNameGiven
                : enquiry.customerName,
            phone: enquiry.customerPhone,
            // Their phone came in: the message says so.
            message: switch (enquiry.closed
                ? null
                : _cameIn(context, enquiry, listen: true)) {
              final phone? => cameInMessage(
                context.l10n,
                enquiry: enquiry,
                device: phone,
                shop: shopNameOf(context),
              ),
              null => context.l10n.waEnquiry(
                enquiry.customerName,
                shopNameOf(context),
                enquiry.headline,
              ),
            },
          ),
          // The phone in stock that came in for them, as the alert said
          // (flow review #4, owner's B): tapping it opens that phone, and
          // Make a bill sells it.
          if (!enquiry.closed)
            if (_cameIn(context, enquiry, listen: true) case final phone?)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: _CameIn(phone: phone),
              ),
          const SizedBox(height: 4),
          _StatusPicker(enquiry: enquiry),
          FoldGroup(
            children: [
              FoldRow(
                keyName: 'who',
                icon: SolarIconsOutline.user,
                title: context.l10n.whoAsked,
                summary: [
                  enquiry.customerName.isEmpty
                      ? context.l10n.noNameGiven
                      : enquiry.customerName,
                  formatPhone(enquiry.customerPhone),
                ].join(' · '),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FactBlock(context.l10n.whoAsked, {
                      context.l10n.name: enquiry.customerName.isEmpty
                          ? context.l10n.noNameGiven
                          : enquiry.customerName,
                      context.l10n.shopPhone: formatPhone(
                        enquiry.customerPhone,
                      ),
                      if (enquiry.handledBy.isNotEmpty)
                        context.l10n.takenBy: enquiry.handledBy,
                    }),
                    // Who asked opens their customer page (E11).
                    if (_customerRoute(context, enquiry) case final route?)
                      _LinkButton(
                        keyName: 'enquiry-open-customer',
                        label: context.l10n.openTheCustomer,
                        route: route,
                      ),
                  ],
                ),
              ),
              FoldRow(
                keyName: 'asked',
                icon: SolarIconsOutline.chatRoundDots,
                title: context.l10n.whatTheyAsked,
                summary: enquiry.question.isNotEmpty
                    ? enquiry.question.split('\n').first
                    : enquiry.about.isNotEmpty
                    ? shopValue(context, enquiry.about)
                    : enquiry.devices.join(', '),
                child: FactBlock(context.l10n.whatTheyAsked, {
                  if (enquiry.about.isNotEmpty)
                    context.l10n.about: shopValue(context, enquiry.about),
                  if (enquiry.question.isNotEmpty)
                    context.l10n.inTheirWords: enquiry.question,
                  if (enquiry.devices.isNotEmpty)
                    context.l10n.device: enquiry.devices.join(', '),
                }),
              ),
              FoldRow(
                keyName: 'followup',
                icon: SolarIconsOutline.incomingCall,
                title: context.l10n.followUp,
                summary: enquiry.followUpAt == null
                    ? context.l10n.notSet
                    : formatDayAndTimeIfSet(enquiry.followUpAt!),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FactBlock(context.l10n.followUp, {
                      context.l10n.askedOn: _formatDate(enquiry.askedAt),
                      context.l10n.ringBack: enquiry.followUpAt == null
                          ? context.l10n.notSet
                          : formatDayAndTimeIfSet(enquiry.followUpAt!),
                      if (enquiry.closedAt != null)
                        context.l10n.dealtWith: _formatDate(enquiry.closedAt),
                      if (enquiry.outcomeRef.isNotEmpty)
                        context.l10n.whatItBecame: enquiry.outcomeRef,
                    }),
                    // What it became opens that bill or repair, when the
                    // reference is one this phone knows (E11).
                    if (_outcomeRoute(context, enquiry.outcomeRef)
                        case final route?)
                      _LinkButton(
                        keyName: 'enquiry-open-outcome',
                        label: context.l10n.openTheRecord,
                        route: route,
                      ),
                  ],
                ),
              ),
              if (enquiry.notes.isNotEmpty)
                FoldRow(
                  keyName: 'notes',
                  icon: SolarIconsOutline.document,
                  title: context.l10n.notes,
                  summary: enquiry.notes.split('\n').first,
                  child: FactBlock(context.l10n.notes, {'': enquiry.notes}),
                ),
            ],
          ),
          if (validation.warnings.keys.any((k) => k != 'quotedPrice'))
            // Over budget has its own line under Money (#32).
            PlainNotes([
              for (final e in validation.warnings.entries)
                if (e.key != 'quotedPrice') e.value,
            ]),
          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: StepBar(
        key: const Key('enquiry-actions'),
        moreKey: const Key('enquiry-more'),
        moreTitle: context.l10n.moreEnquiryTitle,
        // The enquiry became a job or a sale: the next step fits what was
        // asked about (FM #46) — a repair, or a bill for a phone or an
        // accessory. A settled enquiry has no next step.
        main: enquiry.closed
            ? null
            : (enquiry.about != 'Repair' && enquiry.about.isNotEmpty)
            ? StepAction(
                key: 'enquiry-make-bill',
                icon: SolarIconsOutline.billList,
                label: context.l10n.makeABill,
                onTap: () => _makeBill(context, enquiry),
              )
            : StepAction(
                key: 'enquiry-start-repair',
                icon: SolarIconsOutline.sledgehammer,
                label: context.l10n.startARepair,
                onTap: () => _startRepair(context, enquiry),
              ),
        more: [
          // A settled enquiry has nobody to ring back (FM #22).
          if (!enquiry.closed)
            MoreAction(
              key: 'enquiry-followup-set',
              icon: SolarIconsOutline.calendar,
              label: enquiry.followUpAt == null
                  ? context.l10n.setAFollowUp
                  : context.l10n.changeTheFollowUp,
              onTap: () => _pickFollowUp(context, enquiry),
            ),
          MoreAction(
            key: 'more-edit-enquiry',
            icon: SolarIconsOutline.pen,
            label: context.l10n.edit,
            onTap: () => openEnquirySheet(context, existing: enquiry),
          ),
        ],
      ),
    );
  }

  /// A bill for what they asked about, with their number on it and, when a
  /// price was quoted, a line for the phone at that price (owner,
  /// 2026-12-20); completed, the enquiry is Won with the invoice number.
  Future<void> _makeBill(BuildContext context, Enquiry enquiry) async {
    final repo = context.read<EnquiryRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    // The phone that came in for them, from stock, when there is one: sold
    // through the bill, it leaves stock (flow review #4). Otherwise the
    // typed line at the quoted price, as before.
    final phone = _cameIn(context, enquiry);
    final sale = await openSaleSheet(
      context,
      initialItems: phone != null
          ? [handsetLine(phone)]
          : enquiryBillLines(enquiry),
      initialPhone: enquiry.customerPhone,
      initialName: enquiry.customerName,
    );
    if (sale == null || !context.mounted) return;
    final ref = sale.invoiceNumber.isEmpty ? sale.id : sale.invoiceNumber;
    final result = await guardSave(
      context,
      () => repo.setStatus(enquiry.id, 'Won', outcomeRef: ref),
    );
    if (result != null && result.ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.enquiryWonAs(ref))));
    }
  }

  Future<void> _startRepair(BuildContext context, Enquiry enquiry) async {
    final order = await openServiceSheet(
      context,
      enquiryId: enquiry.id,
      // The quoted price goes in as the estimate (owner, 2026-12-20).
      prefill: enquiryRepairPrefill(enquiry),
    );
    if (order == null || !context.mounted) return;
    await enquiryWonByRepair(context, enquiry.id, order);
  }

  Future<void> _pickFollowUp(BuildContext context, Enquiry enquiry) async {
    final repo = context.read<EnquiryRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final now = DateTime.now();
    final picked = await pickDateSheet(
      context,
      // A ring-back is today or later, never in the past (FM #22).
      initial: enquiry.followUpAt != null && enquiry.followUpAt!.isAfter(now)
          ? enquiry.followUpAt!
          : now,
      first: now,
      last: DateTime(now.year + 2),
    );
    if (picked == null || !context.mounted) return;
    // Then the time, as the enquiry form asks it (report 2 #12).
    final old = enquiry.followUpAt;
    final time = await pickTimeSheet(
      context,
      initial: old == null
          ? const TimeOfDay(hour: 11, minute: 0)
          : TimeOfDay.fromDateTime(old),
    );
    if (time == null || !context.mounted) return;
    final at = DateTime(
      picked.year,
      picked.month,
      picked.day,
      time.hour,
      time.minute,
    );
    final said = context.l10n.ringBackOn(formatDayTime(at));
    if (!await guardRun(context, () => repo.setFollowUp(enquiry.id, at))) {
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(said)));
  }

  static T? _maybe<T>(BuildContext context, {bool listen = false}) {
    try {
      return Provider.of<T>(context, listen: listen);
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// The stock phone that came in for [enquiry]: the one the alert named,
  /// else the best "call now" match (`stockPhoneFor`). Null when none, or
  /// where this page has no stock to look at.
  SecondHandDevice? _cameIn(
    BuildContext context,
    Enquiry enquiry, {
    bool listen = false,
  }) {
    final stock = _maybe<SecondHandRepository>(context, listen: listen);
    if (stock == null) return null;
    return stockPhoneFor(
      enquiry,
      stock.devices,
      DateTime.now(),
      phoneId: phoneId,
    );
  }

  /// The page of the customer who asked: the one the enquiry points at,
  /// else the one in the book with its number. Null when neither.
  static String? _customerRoute(BuildContext context, Enquiry enquiry) {
    final id = enquiry.customerId;
    if (id != null && id.isNotEmpty) return '/customers/$id';
    final known = _maybe<CustomerRepository>(context)
        ?.byPhone(enquiry.customerPhone);
    return known == null ? null : '/customers/${known.id}';
  }

  /// The bill or repair an enquiry became. Saved as the bill's invoice
  /// number or the job's number (or the record's id when it had none);
  /// null for a note typed by hand, or a record this phone does not hold.
  static String? _outcomeRoute(BuildContext context, String ref) {
    final r = ref.trim();
    if (r.isEmpty) return null;
    for (final s in _maybe<SalesRepository>(context)?.sales ?? const <Sale>[]) {
      if (s.id == r || (s.invoiceNumber.isNotEmpty && s.invoiceNumber == r)) {
        return '/sales/${s.id}';
      }
    }
    for (final o
        in _maybe<ServiceRepository>(context)?.orders ??
            const <ServiceOrder>[]) {
      if (o.id == r || (o.orderNumber.isNotEmpty && o.orderNumber == r)) {
        return '/service/${o.id}';
      }
    }
    return null;
  }

  static String _formatDate(DateTime? d) {
    if (d == null) return 'not set';
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}

class _StatusPicker extends StatelessWidget {
  const _StatusPicker({required this.enquiry});

  final Enquiry enquiry;

  @override
  Widget build(BuildContext context) {
    final options = enquiryStatusOptions(enquiry.status);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.whatCameOfIt,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                // What Won asks for, behind the mark: no explaining note
                // sits on a page (owner, 2026-12-29).
                HelpButton(
                  title: context.l10n.whatCameOfIt,
                  body: context.l10n.wonAsksWhich,
                  size: 18,
                ),
              ],
            ),
            ChoiceRow<String>(
              values: options,
              selected: enquiry.status,
              labelOf: (s) => shopValue(context, s),
              keyOf: (s) => Key('enquiry-status-$s'),
              onPicked: (s) => _set(context, s),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _set(BuildContext context, String status) async {
    final repo = context.read<EnquiryRepository>();
    final messenger = ScaffoldMessenger.of(context);

    // Settling it another way is asked once, not done on one tap (FM #48).
    if (isEnquiryClosed(status) && !isEnquiryWon(status)) {
      final sure = await confirmSheet(
        context,
        title: context.l10n.enquiryMarkAs(status),
        body: context.l10n.enquiryMarkAsBody,
        yes: context.l10n.enquiryMarkAs(status),
        no: context.l10n.cancel,
        yesKey: const Key('enquiry-status-confirm'),
        destructive: false,
      );
      if (!sure || !context.mounted) return;
    }

    String? ref;
    if (isEnquiryWon(status) && enquiry.outcomeRef.trim().isEmpty) {
      ref = await showInputSheet<String>(
        context: context,
        builder: (_) => const _OutcomeDialog(),
      );
      // Cancelled: the status does not move, because Won without an outcome is
      // exactly what this is for.
      if (ref == null) {
        return;
      }
    }

    if (!context.mounted) return;
    final result = await guardSave(
      context,
      () => repo.setStatus(enquiry.id, status, outcomeRef: ref),
    );
    if (result == null) {
      return;
    }
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.ok
              ? context.l10n.statusNamed(status)
              : ruleText(context, result.message!),
        ),
      ),
    );
  }
}

/// Owns its controller, because the dialog's widgets keep rebuilding while the
/// route animates out.
class _OutcomeDialog extends StatefulWidget {
  const _OutcomeDialog();

  @override
  State<_OutcomeDialog> createState() => _OutcomeDialogState();
}

class _OutcomeDialogState extends State<_OutcomeDialog> {
  final _controller = TextEditingController();

  /// Said here, with what was typed kept, rather than after the sheet has
  /// closed (FM #52).
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InputSheet(
    title: HelpTitle(
      text: context.l10n.whatDidThisBecome,
      help: context.l10n.wonOutcomeHelp,
      style: Theme.of(context).textTheme.titleLarge,
      beside: true,
    ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BigBox(
          controller: _controller,
          child: TextField(
            textInputAction: TextInputAction.next,
            key: const Key('outcome-ref'),
            controller: _controller,
            decoration: InputDecoration(
              prefixIcon: const Icon(SolarIconsOutline.notes, size: 20),
              labelText: context.l10n.saleRepairOrNote,
              hintText: 'INV-20260304-007',
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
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
        key: const Key('outcome-save'),
        onPressed: () {
          final block = wonBlockFor(_controller.text);
          if (block != null) {
            setState(
              () => _error = ruleText(context, kWonBlockMessages[block]!),
            );
            return;
          }
          Navigator.of(context).pop(_controller.text.trim());
        },
        child: Text(context.l10n.markWon),
      ),
    ],
  );
}

class _LifecyclePill extends StatelessWidget {
  const _LifecyclePill({required this.lifecycle});

  final EnquiryLifecycle lifecycle;

  @override
  Widget build(BuildContext context) {
    final c = context.shopColors;
    final (Color fg, Color soft) = switch (lifecycle) {
      EnquiryLifecycle.overdue => (c.stop, c.stopSoft),
      EnquiryLifecycle.open => (GreenWhite.greenInk, GreenWhite.soft),
      EnquiryLifecycle.closed => (c.done, c.doneSoft),
    };
    return StatusPill(
      enquiryLifecycleLabel(context, lifecycle),
      color: fg,
      soft: soft,
      icon: lifecycle == EnquiryLifecycle.overdue
          ? SolarIconsOutline.clockCircle
          : null,
    );
  }
}

/// "Came in": the stock phone that matched what they asked for, with its
/// price and sticker (flow review #4, owner's B). Tapping it opens that
/// phone's page. The selling price only, never what the shop paid.
class _CameIn extends StatelessWidget {
  const _CameIn({required this.phone});

  final SecondHandDevice phone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final number = phone.labelNumber;
    return Card(
      key: const Key('enquiry-came-in'),
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: const Icon(SolarIconsOutline.smartphone),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.enquiryCameIn, style: theme.textTheme.bodySmall),
            Text(
              [
                phone.title,
                if (phone.askingPrice > 0) rupees(phone.askingPrice),
              ].join(' · '),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        subtitle: Text(
          number == null
              ? l10n.enquiryCameInOpen
              : l10n.enquiryCameInSticker('$number'),
        ),
        trailing: const Icon(SolarIconsOutline.altArrowRight),
        onTap: () => openPage(context, '/inventory/second-hand/${phone.id}'),
      ),
    );
  }
}

/// A plain "open" link under a fact card, to the page it names.
class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.keyName,
    required this.label,
    required this.route,
  });

  final String keyName;
  final String label;
  final String route;

  @override
  // As wide as the card above it (owner, 2026-12-22).
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: ButtonGap.between),
    child: WideButton(
      key: Key(keyName),
      onPressed: () => openPage(context, route),
      icon: SolarIconsOutline.altArrowRight,
      label: label,
    ),
  );
}
