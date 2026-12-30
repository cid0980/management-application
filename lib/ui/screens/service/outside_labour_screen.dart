import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../data/offline_write.dart' show refuseHalfSplitOffline;
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/sales/due_split.dart';
import '../../../domain/service/outside_labour.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/settings/option_set.dart' show normalizeOption;
import '../../../domain/settings/shop_settings.dart' show OptionKind;
import '../../../l10n/l10n.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/card_charge_picker.dart' show MoneyTaken;
import '../../widgets/input_sheet.dart' show showInputSheet;
import '../../widgets/money_sheet.dart';
import '../../widgets/rise_in.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/total_box.dart';
import '../../theme/green_white.dart';
import '../../../domain/common/contact_links.dart';
import '../../../domain/common/search.dart';
import '../../widgets/supplier_message.dart' show askSupplierNumber;
import '../../widgets/contact_person_form.dart';
import '../../shell/shell_plus_scope.dart';
import 'usual_prices_section.dart';
import 'service_detail_screen.dart' show payOutsideLabourSheet;
import '../../shell/plus_room.dart';
import '../../widgets/page_buttons.dart';

/// OUTSIDE LABOUR: WHO DID OUTSIDE WORK, AND WHAT THE SHOP STILL OWES THEM
///
/// One card per person, from the repair jobs themselves: what was agreed,
/// what has been paid, what is still owed, and each job under it. A payment
/// made here is the same payment as on the job's own page (it goes on that
/// job, on its day). Each person's phone number is kept in the shop's
/// settings (labourPhones), with Call and WhatsApp on their card.
class OutsideLabourScreen extends StatefulWidget {
  const OutsideLabourScreen({super.key});

  @override
  State<OutsideLabourScreen> createState() => _OutsideLabourScreenState();
}

class _OutsideLabourScreenState extends State<OutsideLabourScreen> {
  /// Jobs of any age read from the server; the live list wins over these.
  List<ServiceOrder> _older = const [];
  bool _loading = true;
  bool _olderFailed = false;

  /// What is typed in the search box: narrows the cards, not the total.
  String _query = SearchMemory.read('outside-labour');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = context.read<ServiceRepository>();
    try {
      final found = await repo.fetchOutsideLabourJobs();
      if (!mounted) return;
      setState(() {
        _older = found;
        _olderFailed = false;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _olderFailed = true;
        _loading = false;
      });
    }
  }

  /// A new outside person: name, number and a note, in one form; the name
  /// joins the shop's list.
  Future<void> _addPerson() => addOrEditOutsidePerson(context);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final repo = context.watch<ServiceRepository>();
    SettingsRepository? settings;
    try {
      settings = context.watch<SettingsRepository>();
    } on ProviderNotFoundException {
      settings = null;
    }
    final names =
        settings?.settings.list(OptionKind.outsideLabour).sorted ??
        const <String>[];
    final live = repo.orders;
    final liveIds = {for (final o in live) o.id};
    final fromJobs = outsideLabourBalances([
      ...live,
      for (final o in _older)
        if (!liveIds.contains(o.id)) o,
    ]);
    // People on the shop's list with no job yet still get a card, so their
    // number can be kept and they can be called.
    final withJobs = {for (final b in fromJobs) normalizeOption(b.name)};
    final balances = [
      ...fromJobs,
      for (final n in names)
        if (!withJobs.contains(normalizeOption(n)))
          OutsideLabourBalance(name: n, jobs: const []),
    ];
    final owed = totalOwedOutside(balances);
    final owing = balances.where((b) => b.owed > 0).length;
    String phoneOf(OutsideLabourBalance b) =>
        settings?.settings.labourPhone(b.name) ?? '';
    // A person by name or number, or by a job of theirs. The total at the
    // top stays everyone's.
    final shown = balances
        .where(
          (b) =>
              matchesQuery(_query, [b.name, phoneOf(b)]) ||
              b.jobs.any((o) => o.matches(_query)),
        )
        .toList();
    return Scaffold(
      body: _loading && balances.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Stays put while the list scrolls, as on every page.
                if (balances.isNotEmpty)
                  NavySearchBlock(
                    fieldKey: const Key('outside-search'),
                    memoryKey: 'outside-labour',
                    hint: l10n.searchNameOrNumber,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: PlusRoom.under(
                        context,
                        const EdgeInsets.fromLTRB(16, 4, 16, 32),
                      ),
                      children: riseEach([
                        TotalBox(
                          key: const Key('outside-total'),
                          parts: [
                            owed > 0
                                ? TotalPart(
                                    l10n.outsideOweLabel(owing),
                                    value: rupees(owed),
                                  )
                                : TotalPart(l10n.outsideLabourNothingOwed),
                          ],
                        ),
                        // In the frame the + above the bar adds a person
                        // (ShellPlusScope).
                        if (!ShellPlusScope.covers(context))
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: OutlinedButton.icon(
                              key: const Key('outside-add-person'),
                              onPressed: settings == null ? null : _addPerson,
                              icon: const Icon(SolarIconsOutline.userPlus),
                              label: Text(l10n.outsideLabourAddPerson),
                            ),
                          ),
                        if (_olderFailed)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              l10n.outsideLabourOlderNotLoaded,
                              key: const Key('outside-older-failed'),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        if (balances.isEmpty)
                          EmptyState(
                            key: const Key('outside-none'),
                            icon: SolarIconsOutline.handShake,
                            title: l10n.outsideLabourPageEmpty,
                          ),
                        if (balances.isNotEmpty && shown.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              l10n.noMatchFor(_query),
                              key: const Key('outside-no-match'),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        for (final b in shown)
                          _PersonCard(
                            balance: b,
                            onPaid: _load,
                            phone: phoneOf(b),
                            note: settings?.settings.labourNote(b.name) ?? '',
                          ),
                      ]),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.balance,
    required this.onPaid,
    this.phone = '',
    this.note = '',
  });

  final OutsideLabourBalance balance;
  final Future<void> Function() onPaid;

  /// Their number from the shop's settings ('' when none is kept).
  final String phone;

  /// The note kept with them ('' when none).
  final String note;

  Future<void> _editPhone(BuildContext context) async {
    final SettingsRepository settings;
    try {
      settings = context.read<SettingsRepository>();
    } on ProviderNotFoundException {
      return;
    }
    final l10n = context.l10n;
    final typed = await askSupplierNumber(
      context,
      supplier: balance.name,
      initial: phone,
      title: l10n.outsideLabourPhoneOf(balance.name),
      canClear: true,
    );
    if (typed == null || !context.mounted) return;
    await guardRun(context, () async {
      final r = await settings.setLabourPhone(balance.name, typed);
      if (!r.ok) throw StateError(r.error ?? '');
    });
  }

  Future<void> _payAll(BuildContext context) async {
    final repo = context.read<ServiceRepository>();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final jobs = balance.owedJobs;
    // The one money sheet, Split too (owner, 2026-12-30).
    final paid = await showInputSheet<List<MoneyTaken>>(
      context: context,
      askBeforeClose: true,
      builder: (context) => MoneySheet(
        name: 'outside-all',
        title: l10n.outsideLabourPayTitle,
        intro: l10n.outsideLabourOwedHint(rupees(balance.owed)),
        owed: balance.owed,
        amountLabel: l10n.outsideLabourPayAmount,
        amountRequired: true,
        amountIcon: true,
        check: (amount) {
          final problem = outsidePaymentProblem(balance.owed, amount);
          return problem == null ? null : ruleText(context, problem);
        },
        confirm: l10n.save,
        // Money out: no card charge.
        cardCharge: false,
        moneyOut: true,
      ),
    );
    if (paid == null || !context.mounted) return;
    // One payment on each job, for what that job still owes, so every job
    // and Reports read the same as paying them one by one. The oldest job
    // first; the UPI part of a split goes on where the cash part stopped.
    final done = await guardRun(context, () async {
      final placed = splitEachOldestFirst(
        [
          // No day given: they are kept in the order they are in.
          for (final o in jobs)
            DueItem(kind: DueKind.repair, id: o.id, owed: o.outsideLabourOwed),
        ],
        [for (final p in paid) p.amount],
      );
      // Of a split, no job may get only its first half.
      for (final o in jobs) {
        refuseHalfSplitOffline([
          for (final parts in placed)
            for (final part in parts)
              if (part.item.id == o.id) part.amount,
        ], o.outsideLabourOwed);
      }
      for (final (i, money) in paid.indexed) {
        for (final part in placed[i]) {
          await repo.payOutsideLabour(
            part.item.id,
            amount: part.amount,
            method: money.method,
            note: money.note,
          );
        }
      }
    });
    if (done) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.outsideLabourPaidSaved(balance.name))),
      );
    }
    await onPaid();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final name = balance.name.isEmpty
        ? l10n.outsideLabourNoPerson
        : balance.name;
    final canCall = callUri(phone) != null;
    return Padding(
      key: Key('outside-person-${balance.name}'),
      padding: const EdgeInsets.only(top: 12),
      child: LinedCard(
        children: [
          // Right rings them, left opens WhatsApp. Only who it is slides.
          SwipeToContact(
            id: 'outside-${balance.name}',
            phone: phone,
            message: () => l10n.waHello(balance.name, shopNameOf(context)),
            child: ColoredBox(
              color: GreenWhite.surface,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: theme.textTheme.titleMedium),
                          if (balance.name.isNotEmpty && phone.isNotEmpty)
                            Text(
                              phone,
                              key: Key('outside-phone-${balance.name}'),
                              style: theme.textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    if (balance.owed > 0) ...[
                      const SizedBox(width: 8),
                      Text(
                        rupees(balance.owed),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: GreenWhite.lossInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    if (canCall) ...[
                      const SizedBox(width: 10),
                      const SwipeGrip(),
                    ],
                  ],
                ),
              ),
            ),
          ),
          // Their note, and the form with their name, number and note.
          if (balance.name.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
              child: Row(
                children: [
                  Expanded(
                    child: note.isEmpty
                        ? const SizedBox.shrink()
                        : Text(
                            note,
                            key: Key('outside-note-${balance.name}'),
                            style: theme.textTheme.bodySmall,
                          ),
                  ),
                  const SizedBox(width: 8),
                  BoxAction(
                    key: Key('outside-edit-${balance.name}'),
                    onPressed: () =>
                        addOrEditOutsidePerson(context, name: balance.name),
                    icon: SolarIconsOutline.pen,
                    label: l10n.edit,
                  ),
                ],
              ),
            ),
          AmountStrip([
            (l10n.outsideLabourAgreed, rupees(balance.agreed), false),
            (l10n.outsideLabourPaidLabel, rupees(balance.paid), false),
            (
              l10n.outsideLabourOwedLabel,
              rupees(balance.owed),
              balance.owed > 0,
            ),
          ]),
          if (balance.notCosted.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Text(
                l10n.outsideLabourNotCosted('${balance.notCosted.length}'),
                key: Key('outside-not-costed-${balance.name}'),
                style: theme.textTheme.bodySmall,
              ),
            ),
          for (final o in balance.jobs) ...[
            LinedCard.line,
            _JobRow(order: o, onPaid: onPaid),
          ],
          if (balance.name.isNotEmpty) ...[
            LinedCard.line,
            // What they usually charge, by problem (owner, 2026-12-22).
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: UsualPricesSection(person: balance.name),
            ),
            LinedCard.line,
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Their number: change it, or add one.
                  Expanded(
                    child: TextButton(
                      key: Key('outside-edit-phone-${balance.name}'),
                      style: BoxAction.look(context).copyWith(
                        minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
                      ),
                      onPressed: () => _editPhone(context),
                      child: Text(
                        phone.isEmpty
                            ? l10n.supplierAddPhone
                            : l10n.supplierChangePhone,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  // Everything owed to one named person in one go. A job with
                  // no person picked is paid from its own row, where the name
                  // is asked.
                  if (balance.owedJobs.length > 1) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        key: Key('outside-pay-all-${balance.name}'),
                        onPressed: () => _payAll(context),
                        child: Text(
                          l10n.outsideLabourPayAll(
                            formatIndianNumber(balance.owed),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _JobRow extends StatelessWidget {
  const _JobRow({required this.order, required this.onPaid});

  final ServiceOrder order;
  final Future<void> Function() onPaid;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final owed = order.outsideLabourOwed;
    final when = order.receivedAt ?? order.createdAt;
    return ListTile(
      key: Key('outside-job-${order.id}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      title: Text(
        [
          order.device.isEmpty ? order.orderNumber : order.device,
          rupees(order.outsideLabourCost),
        ].join(' · '),
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        [
          if (order.orderNumber.isNotEmpty) order.orderNumber,
          if (when != null) formatDay(when),
          if (order.customerName.isNotEmpty) order.customerName,
        ].join(' · '),
        style: theme.textTheme.bodySmall,
      ),
      onTap: () {
        if (GoRouter.maybeOf(context) != null) {
          context.push('/service/${order.id}');
        }
      },
      trailing: owed > 0
          ? OutlinedButton(
              key: Key('outside-pay-${order.id}'),
              onPressed: () async {
                await payOutsideLabourSheet(context, order);
                await onPaid();
              },
              child: Text(l10n.outsideLabourPayOne(rupees(owed))),
            )
          : !order.outsideCostKnown
          ? Text(
              l10n.outsideLabourNoAmount,
              key: Key('outside-no-amount-${order.id}'),
              style: theme.textTheme.bodySmall,
            )
          // "No cost" tapped on purpose: nothing to pay, nothing to type
          // (flow review 16).
          : order.outsideLabourCost <= 0
          ? Text(
              l10n.handOverNoCost,
              key: Key('outside-no-cost-${order.id}'),
              style: theme.textTheme.bodySmall,
            )
          : Text(
              l10n.outsideLabourJobPaid,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
    );
  }
}
