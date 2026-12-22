import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/service/outside_labour.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/settings/option_set.dart' show normalizeOption;
import '../../../domain/settings/shop_settings.dart' show OptionKind;
import '../../../l10n/l10n.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/rise_in.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/supplier_message.dart' show askSupplierNumber;
import '../../widgets/contact_person_form.dart';
import '../../shell/shell_plus_scope.dart';
import 'usual_prices_section.dart';
import 'service_detail_screen.dart'
    show askPaymentMethod, payOutsideLabourSheet;
import '../../shell/plus_room.dart';
import '../../widgets/page_buttons.dart';
import '../../theme/app_theme.dart' show AppTheme;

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
    return Scaffold(
      body: _loading && balances.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: PlusRoom.under(
                  context,
                  const EdgeInsets.fromLTRB(16, 16, 16, 32),
                ),
                children: riseEach([
                  Card(
                    key: const Key('outside-total'),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(SolarIconsOutline.handShake),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              owed > 0
                                  ? l10n.outsideLabourOwedTotal(
                                      formatIndianNumber(owed),
                                      owing,
                                    )
                                  : l10n.outsideLabourNothingOwed,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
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
                  for (final b in balances)
                    _PersonCard(
                      balance: b,
                      onPaid: _load,
                      phone: settings?.settings.labourPhone(b.name) ?? '',
                      note: settings?.settings.labourNote(b.name) ?? '',
                    ),
                ]),
              ),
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
    final method = await askPaymentMethod(context, balance.owed);
    if (method == null || !context.mounted) return;
    // One payment on each job, for what that job still owes, so every job
    // and Reports read the same as paying them one by one.
    final done = await guardRun(context, () async {
      for (final o in balance.owedJobs) {
        await repo.payOutsideLabour(
          o.id,
          amount: o.outsideLabourOwed,
          method: method,
        );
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
    final name = balance.name.isEmpty ? l10n.outsideLabourNoPerson : balance.name;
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
    // Swipe right to call them, left for WhatsApp, as on every list with a
    // number (owner, 2026-12-22).
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SwipeToContact(
        id: 'outside-${balance.name}',
        phone: phone,
        outline: AppTheme.borderSubtle,
        message: () => l10n.waHello(balance.name, shopNameOf(context)),
        child: _card(context, name, stat),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    String name,
    Widget Function(String, num, {bool bad}) stat,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      key: Key('outside-person-${balance.name}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                // Their name, number and note in one form.
                if (balance.name.isNotEmpty)
                  BoxAction(
                    key: Key('outside-edit-${balance.name}'),
                    onPressed: () =>
                        addOrEditOutsidePerson(context, name: balance.name),
                    icon: SolarIconsOutline.pen,
                    label: l10n.edit,
                  ),
              ],
            ),
            if (note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  note,
                  key: Key('outside-note-${balance.name}'),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            // Their number, with Call and WhatsApp; or a way to add one.
            if (balance.name.isNotEmpty) ...[
              if (phone.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(phone, key: Key('outside-phone-${balance.name}')),
                const SizedBox(height: 8),
                ContactButtons(phone: phone, message: ''),
              ],
              const SizedBox(height: ButtonGap.underBox),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: BoxAction(
                  key: Key('outside-edit-phone-${balance.name}'),
                  onPressed: () => _editPhone(context),
                  icon: SolarIconsOutline.phone,
                  label: phone.isEmpty
                      ? l10n.supplierAddPhone
                      : l10n.supplierChangePhone,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                stat(l10n.outsideLabourAgreed, balance.agreed),
                stat(l10n.outsideLabourPaidLabel, balance.paid),
                stat(
                  l10n.outsideLabourOwedLabel,
                  balance.owed,
                  bad: balance.owed > 0,
                ),
              ],
            ),
            // Everything owed to one named person in one go. A job with no
            // person picked is paid from its own row, where the name is asked.
            if (balance.name.isNotEmpty && balance.owedJobs.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: FilledButton.icon(
                  key: Key('outside-pay-all-${balance.name}'),
                  onPressed: () => _payAll(context),
                  icon: const Icon(SolarIconsOutline.handShake),
                  label: Text(
                    l10n.outsideLabourPayAll(formatIndianNumber(balance.owed)),
                  ),
                ),
              ),
            if (balance.notCosted.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.outsideLabourNotCosted('${balance.notCosted.length}'),
                  key: Key('outside-not-costed-${balance.name}'),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            // What they usually charge, by problem (owner, 2026-12-22).
            if (balance.name.isNotEmpty)
              UsualPricesSection(person: balance.name),
            const SizedBox(height: 6),
            for (final o in balance.jobs) _JobRow(order: o, onPaid: onPaid),
          ],
        ),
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
      contentPadding: EdgeInsets.zero,
      title: Text(
        [
          order.device.isEmpty ? order.orderNumber : order.device,
          rupees(order.outsideLabourCost),
        ].join(' · '),
      ),
      subtitle: Text(
        [
          if (order.orderNumber.isNotEmpty) order.orderNumber,
          if (when != null) formatDay(when),
          if (order.customerName.isNotEmpty) order.customerName,
        ].join(' · '),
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
          : order.outsideLabourCost <= 0
          ? Text(
              l10n.outsideLabourNoAmount,
              key: Key('outside-no-amount-${order.id}'),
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
