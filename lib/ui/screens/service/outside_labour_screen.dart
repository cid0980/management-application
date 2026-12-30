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
import '../../widgets/page_top.dart';
import '../../theme/green_white.dart';
import '../../../domain/common/contact_links.dart';
import '../../../domain/common/search.dart';
import '../../widgets/contact_person_form.dart';
import '../../shell/shell_plus_scope.dart';
import 'usual_prices_section.dart';
import 'service_detail_screen.dart' show payOutsideLabourSheet;
import '../../shell/plus_room.dart';
import '../../widgets/page_buttons.dart';

/// OUTSIDE LABOUR: WHO DID OUTSIDE WORK, AND WHAT THE SHOP STILL OWES THEM
///
/// One part per person, from the repair jobs themselves: what was agreed,
/// what has been paid, what is still owed, and each job under it. A payment
/// made here is the same payment as on the job's own page (it goes on that
/// job, on its day). Each person's phone number is kept in the shop's
/// settings (labourPhones) and changed under Edit; a swipe rings or writes.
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
    final searching = _query.trim().isNotEmpty;
    final rows = <Widget>[
      if (_olderFailed)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            l10n.outsideLabourOlderNotLoaded,
            key: const Key('outside-older-failed'),
            style: kRowSmall,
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
      for (final (i, b) in shown.indexed)
        _PersonRow(
          balance: b,
          onPaid: _load,
          phone: phoneOf(b),
          note: settings?.settings.labourNote(b.name) ?? '',
          green: i.isOdd,
        ),
    ];
    return Scaffold(
      body: _loading && balances.isEmpty
          ? const UnderPageTop(
              child: Center(child: CircularProgressIndicator()),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PageTop(
                          line: balances.isEmpty
                              ? ''
                              : l10n.outsidePeopleCount(
                                  balances
                                      .where((b) => b.name.isNotEmpty)
                                      .length,
                                ),
                        ),
                        OwedFigure(
                          key: const Key('outside-total'),
                          words: owed > 0
                              ? l10n.outsideOweLabel(owing)
                              : l10n.outsideLabourNothingOwed,
                          owed: owed,
                          paid: balances.fold<num>(0, (t, b) => t + b.paid),
                          small: searching,
                          paidWord: l10n.outsideLabourPaidLabel,
                          owedWord: l10n.outsideLabourOwedLabel,
                        ),
                        // In the frame the + above the bar adds a person
                        // (ShellPlusScope).
                        if (!ShellPlusScope.covers(context))
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: OutlinedButton.icon(
                              key: const Key('outside-add-person'),
                              onPressed: settings == null ? null : _addPerson,
                              icon: const Icon(SolarIconsOutline.userPlus),
                              label: Text(l10n.outsideLabourAddPerson),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Stays put while the list scrolls, as on every page.
                  if (balances.isNotEmpty)
                    PinnedHeaderSliver(
                      child: NavySearchBlock(
                        fieldKey: const Key('outside-search'),
                        memoryKey: 'outside-labour',
                        hint: l10n.searchNameOrNumber,
                        onChanged: (v) => setState(() => _query = v),
                      ),
                    ),
                  SliverPadding(
                    padding: PlusRoom.under(
                      context,
                      const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    ),
                    sliver: SliverList.list(children: riseEach(rows)),
                  ),
                ],
              ),
            ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.green,
    required this.balance,
    required this.onPaid,
    this.phone = '',
    this.note = '',
  });

  final bool green;
  final OutsideLabourBalance balance;
  final Future<void> Function() onPaid;

  /// Their number from the shop's settings ('' when none is kept).
  final String phone;

  /// The note kept with them ('' when none).
  final String note;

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
    final named = balance.name.isNotEmpty;
    return DecoratedBox(
      key: Key('outside-person-${balance.name}'),
      decoration: kRowLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Right rings them, left opens WhatsApp. Only who it is slides.
          SwipeToContact(
            id: 'outside-${balance.name}',
            radius: 0,
            phone: phone,
            message: () => l10n.waHello(balance.name, shopNameOf(context)),
            child: ColoredBox(
              color: GreenWhite.surface,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    LetterDot(
                      balance.name,
                      green: green,
                      icon: named ? null : SolarIconsOutline.user,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            named ? balance.name : l10n.outsideLabourNoPerson,
                            style: kRowName,
                          ),
                          if (named && phone.isNotEmpty)
                            Text(
                              phone,
                              key: Key('outside-phone-${balance.name}'),
                              style: kRowSmall,
                            ),
                        ],
                      ),
                    ),
                    if (balance.owed > 0) ...[
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            rupees(balance.owed),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: GreenWhite.ink,
                            ),
                          ),
                          Text(
                            l10n.outsideLabourOwedLabel,
                            style: kRowSmall.copyWith(
                              color: GreenWhite.lossInk,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (callUri(phone) != null) ...[
                      const SizedBox(width: 10),
                      const SwipeGrip(),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (named && note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                note,
                key: Key('outside-note-${balance.name}'),
                style: kRowSmall,
              ),
            ),
          if (balance.agreed > 0) ...[
            PaidBar(paid: balance.paid, owed: balance.owed),
            const SizedBox(height: 5),
            BarEnds(
              '${l10n.outsideLabourPaidLabel} ${rupees(balance.paid)}',
              '${l10n.outsideLabourAgreed} ${rupees(balance.agreed)}',
            ),
          ],
          if (balance.notCosted.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.outsideLabourNotCosted('${balance.notCosted.length}'),
                key: Key('outside-not-costed-${balance.name}'),
                style: kRowSmall,
              ),
            ),
          for (final o in balance.jobs) _JobRow(order: o, onPaid: onPaid),
          if (named)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  // What they usually charge, by problem (owner, 2026-12-22).
                  Expanded(
                    child: OutlinedButton.icon(
                      key: Key('outside-prices-${balance.name}'),
                      style: _small,
                      onPressed: () => showUsualPrices(context, balance.name),
                      icon: const Icon(SolarIconsOutline.tagPrice, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l10n.usualPricesTitle, maxLines: 1),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // The form with their number and note.
                  Expanded(
                    child: OutlinedButton.icon(
                      key: Key('outside-edit-${balance.name}'),
                      style: _small,
                      onPressed: () =>
                          addOrEditOutsidePerson(context, name: balance.name),
                      icon: const Icon(SolarIconsOutline.pen, size: 18),
                      label: Text(l10n.edit),
                    ),
                  ),
                ],
              ),
            ),
          // Everything owed to one named person in one go. A job with no
          // person picked is paid from its own row, where the name is asked.
          if (named && balance.owedJobs.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: FilledButton.icon(
                key: Key('outside-pay-all-${balance.name}'),
                onPressed: () => _payAll(context),
                icon: const Icon(SolarIconsOutline.wallet, size: 20),
                label: Text(
                  l10n.outsideLabourPayAll(formatIndianNumber(balance.owed)),
                ),
              ),
            ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  static final _small = OutlinedButton.styleFrom(
    minimumSize: const Size(0, 46),
    padding: const EdgeInsets.symmetric(horizontal: 12),
  );
}

class _JobRow extends StatelessWidget {
  const _JobRow({required this.order, required this.onPaid});

  final ServiceOrder order;
  final Future<void> Function() onPaid;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final owed = order.outsideLabourOwed;
    final when = order.receivedAt ?? order.createdAt;
    return ListTile(
      key: Key('outside-job-${order.id}'),
      contentPadding: EdgeInsets.zero,
      minTileHeight: 54,
      minVerticalPadding: 6,
      title: Text(
        [
          order.device.isEmpty ? order.orderNumber : order.device,
          rupees(order.outsideLabourCost),
        ].join(' · '),
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: GreenWhite.ink,
        ),
      ),
      subtitle: Text(
        [
          if (order.orderNumber.isNotEmpty) order.orderNumber,
          if (when != null) formatDay(when),
          if (order.customerName.isNotEmpty) order.customerName,
        ].join(' · '),
        style: kRowSmall,
      ),
      onTap: () {
        if (GoRouter.maybeOf(context) != null) {
          context.push('/service/${order.id}');
        }
      },
      trailing: owed > 0
          ? PayButton(
              key: Key('outside-pay-${order.id}'),
              onPressed: () async {
                await payOutsideLabourSheet(context, order);
                await onPaid();
              },
              words: l10n.outsideLabourPayOne(rupees(owed)),
            )
          : !order.outsideCostKnown
          ? Text(
              l10n.outsideLabourNoAmount,
              key: Key('outside-no-amount-${order.id}'),
              style: kRowSmall,
            )
          // "No cost" tapped on purpose: nothing to pay, nothing to type
          // (flow review 16).
          : order.outsideLabourCost <= 0
          ? Text(
              l10n.handOverNoCost,
              key: Key('outside-no-cost-${order.id}'),
              style: kRowSmall,
            )
          : Text(
              l10n.outsideLabourJobPaid,
              style: kRowSmall.copyWith(
                color: GreenWhite.greenInk,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }
}
