import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../widgets/rise_in.dart';
import '../../../l10n/value_labels.dart';

import 'package:provider/provider.dart';

import '../../../app/nav.dart';
import '../../../data/customer_repository.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/common/money.dart';
import '../../../domain/common/search.dart';
import '../../../domain/sales/due_payments.dart';
import '../../../domain/service/repair_dues.dart';
import '../../../domain/sales/sale.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../../domain/common/contact_links.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shop_ui.dart';
import '../../widgets/page_top.dart';
import '../../widgets/field_help.dart';
import '../../../domain/common/initials.dart';
import '../../theme/green_white.dart';
import 'collect_dues.dart';
import 'finance_to_receive.dart';
import '../../shell/plus_room.dart';
import '../../../domain/shops/permissions.dart';
import '../../widgets/margins.dart';

/// DUE PAYMENTS
///
/// The list staff ring people from, so what is NOT on it matters more than
/// what is.
///
/// **A financed sale is never here.** The customer paid their down payment and
/// the financier pays the shop the rest, so the customer owes the shop
/// nothing. When financed sales appeared on this list, customers were rung and
/// chased for money they did not owe, over a settlement the financier had not
/// sent yet.
///
/// That exclusion is not a filter in this file. It comes out of
/// `balanceDueFor`, which returns zero for a finance method — one rule, one
/// place, so this page and the sale page cannot disagree.
///
/// Grouped by customer, because the person at the counter is one customer with
/// three bills, not three rows.
class DuePaymentsScreen extends StatefulWidget {
  const DuePaymentsScreen({super.key});

  @override
  State<DuePaymentsScreen> createState() => _DuePaymentsScreenState();
}

class _DuePaymentsScreenState extends State<DuePaymentsScreen> {
  String _query = SearchMemory.read('due-payments');

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SalesRepository>();
    final accounts = dueAccounts(repo.sales);
    // Repairs handed back with part unpaid are owed too.
    final repairs = repairDueAccounts(
      context.watch<ServiceRepository>().orders,
    );
    final owed = combinedDues(accounts, repairs);
    final total = owed.total;
    final now = DateTime.now();
    // What finance companies still owe the shop: its own card, as no
    // customer owes it (owner, 2026-12-24).
    final finance = financeToReceive(repo.sales);

    if (accounts.isEmpty && repairs.isEmpty && finance.isEmpty) {
      return UnderPageTop(
        child: EmptyState(
          icon: SolarIconsOutline.checkCircle,
          title: context.l10n.nothingOutstanding,
          detail: context.l10n.financedNotCountedHere,
        ),
      );
    }

    // One card per person: their bills and repairs together (owner,
    // 2026-12-20). The search box finds a person by name or number, or by a
    // bill or job of theirs. The total at the top stays everyone's.
    final shown = _peopleOf(accounts, repairs)
        .where(
          (p) =>
              matchesQuery(_query, [p.name, p.phone]) ||
              p.sales.any((s) => s.matches(_query)) ||
              p.orders.any((o) => o.matches(_query)),
        )
        .toList();

    final searching = _query.trim().isNotEmpty;
    // A type box needs Material above it; this page can be shown on its own
    // (as in a test), not only under the app's Scaffold.
    return Material(
      type: MaterialType.transparency,
      child: CustomScrollView(
        slivers: [
          // While searching only its short line, so the keyboard leaves room
          // for what is found.
          if (searching)
            SliverToBoxAdapter(
              child: PageTop(
                key: const Key('due-total'),
                line:
                    '${context.l10n.owedByCount(owed.customers)} · ${rupees(total)}',
              ),
            )
          else
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PageTop(),
                  _DueTop(
                    total: total,
                    customers: owed.customers,
                    ages: duesByAge([
                      for (final a in accounts)
                        for (final s in a.sales)
                          (s.balanceDue, s.completedAt ?? s.createdAt),
                      for (final a in repairs)
                        for (final o in a.orders)
                          (repairBalanceDue(o), o.completedAt ?? o.createdAt),
                    ], now),
                  ),
                  if (finance.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: FinanceToReceiveCard(sales: finance, now: now),
                    ),
                ],
              ),
            ),
          // Stays put while the list scrolls (owner, 2026-12-22).
          PinnedHeaderSliver(
            key: const ValueKey('due-search-block'),
            child: NavySearchBlock(
              fieldKey: const Key('due-search'),
              memoryKey: 'due-payments',
              hint: context.l10n.searchNameOrNumber,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SliverPadding(
            key: const ValueKey('due-list'),
            padding: PlusRoom.under(
              context,
              const EdgeInsets.fromLTRB(16, 0, 16, 16),
            ),
            sliver: SliverList.list(
              children: riseEach([
                if (shown.isEmpty && searching)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      context.l10n.noMatchFor(_query),
                      key: const Key('due-no-match'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final (i, person) in shown.indexed)
                  _PersonRow(person: person, now: now, green: i.isOdd),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

/// All that customers owe, and how long it has waited.
class _DueTop extends StatelessWidget {
  const _DueTop({
    required this.total,
    required this.customers,
    required this.ages,
  });

  final num total;
  final int customers;
  final ({num week, num month, num older}) ages;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final parts = [
      (ages.older, GreenWhite.lossInk, l10n.dueOver30),
      (ages.month, GreenWhite.night, l10n.due8to30),
      (ages.week, GreenWhite.green, l10n.dueUpTo7),
    ].where((p) => p.$1 > 0).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  key: const Key('due-total'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.owedByCount(customers), style: kRowSmall),
                    BigFigure(rupees(total)),
                  ],
                ),
              ),
              HelpButton(
                key: const Key('due-help'),
                title: l10n.navDuePayments,
                body: l10n.financedNotHere,
              ),
            ],
          ),
          if (parts.isNotEmpty) ...[
            const SizedBox(height: 10),
            SplitBar([for (final p in parts) (p.$1, p.$2)]),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, (amount, color, words)) in parts.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            BarKey(color),
                            const SizedBox(width: 6),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  rupees(amount),
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: GreenWhite.ink,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(words, style: kRowSmall),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One person's bills and repairs with money owed, grouped under the same
/// key bills and repairs are each grouped by ([dueKeyOf]).
class _PersonDues {
  _PersonDues(this.key);

  final String key;
  String? customerId;
  String name = '';
  String phone = '';
  final sales = <Sale>[];
  final orders = <ServiceOrder>[];

  num get outstanding =>
      sales.fold<num>(0, (t, s) => t + s.balanceDue) +
      orders.fold<num>(0, (t, o) => t + repairBalanceDue(o));

  /// The longest a bill or a repair of theirs has been owing.
  int? daysOutstanding(DateTime now) {
    DateTime? oldest;
    for (final at in [
      for (final s in sales) s.completedAt ?? s.createdAt,
      for (final o in orders) o.completedAt ?? o.createdAt,
    ]) {
      if (at == null) continue;
      if (oldest == null || at.isBefore(oldest)) oldest = at;
    }
    return oldest == null ? null : now.difference(oldest).inDays;
  }

  void _take(String? id, String n, String ph) {
    if ((customerId ?? '').isEmpty && (id ?? '').isNotEmpty) customerId = id;
    if (name.isEmpty) name = n;
    if (phone.isEmpty) phone = ph;
  }
}

/// Bills and repairs owed, one entry per person, most owed first.
List<_PersonDues> _peopleOf(
  List<DueAccount> bills,
  List<RepairDueAccount> repairs,
) {
  final people = <String, _PersonDues>{};
  for (final a in bills) {
    final key = dueKeyOf(customerId: a.customerId, phone: a.customerPhone);
    final p = people[key] ??= _PersonDues(key);
    p._take(a.customerId, a.customerName, a.customerPhone);
    p.sales.addAll(a.sales);
  }
  for (final a in repairs) {
    final p = people[a.key] ??= _PersonDues(a.key);
    p._take(a.customerId, a.customerName, a.customerPhone);
    p.orders.addAll(a.orders);
  }
  return people.values.toList()
    ..sort((a, b) => b.outstanding.compareTo(a.outstanding));
}

/// One person: what they owe in all, their bills, their repairs, a way to
/// their page and one Collect for all of it (oldest first; admins only, as
/// on each bill and repair).
class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.person,
    required this.now,
    required this.green,
  });

  final bool green;

  final _PersonDues person;
  final DateTime now;

  /// Their page: the linked customer, or the one the book has on this
  /// number. Null when neither (a number nobody filed).
  String? _customerId(BuildContext context) {
    final id = person.customerId;
    if (id != null && id.isNotEmpty) return id;
    try {
      return context.read<CustomerRepository>().byPhone(person.phone)?.id;
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final days = person.daysOutstanding(now);
    final customerId = _customerId(context);
    // Only to who may: it used to show to all and refuse after the tap.
    final mayCollect = canDo(context, Perm.collectDue);
    final name = person.name.isNotEmpty
        ? person.name
        : person.phone.isEmpty
        ? l10n.billsWalkIn
        : formatPhone(person.phone);

    Widget row({
      Key? key,
      required IconData icon,
      required String title,
      required String detail,
      required num owed,
      required String route,
    }) => ListTile(
      key: key,
      contentPadding: const EdgeInsets.only(left: 54),
      minTileHeight: 50,
      minVerticalPadding: 4,
      horizontalTitleGap: 4,
      minLeadingWidth: 26,
      leading: Icon(icon, size: 20, color: GreenWhite.greenInk),
      // A bill's number stays in one piece on a narrow phone.
      title: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          title,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: GreenWhite.ink,
          ),
        ),
      ),
      subtitle: Text(detail, style: kRowSmall),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rupees(owed),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: GreenWhite.ink,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            SolarIconsOutline.altArrowRight,
            size: 18,
            color: GreenWhite.inkMuted,
          ),
        ],
      ),
      onTap: () => openPage(context, route),
    );
    final late = (days ?? 0) > 30;

    return DecoratedBox(
      key: Key('due-person-${person.key}'),
      decoration: kRowLine,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Right rings them, left opens WhatsApp with the reminder
          // written, as on Repairs. Only who it is slides: the bills
          // and the buttons under it stay still (owner, 2026-12-22).
          SwipeToContact(
            id: 'due-${person.key}',
            radius: 0,
            phone: person.phone,
            message: () => _reminder(context),
            child: ColoredBox(
              color: GreenWhite.surface,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    LetterDot(
                      person.name,
                      green: green,
                      letters: person.name.trim().isEmpty
                          ? null
                          : initialsOf(person.name),
                      icon: person.name.trim().isEmpty
                          ? SolarIconsOutline.user
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: kRowName),
                          Text(
                            [
                              if (person.phone.isNotEmpty)
                                formatPhone(person.phone),
                              if (person.sales.isNotEmpty)
                                l10n.billsCount(person.sales.length),
                            ].join(' · '),
                            style: kRowSmall,
                          ),
                          if (days != null)
                            Text(
                              l10n.oldestDays(days),
                              style: late
                                  ? kRowSmall.copyWith(
                                      color: GreenWhite.lossInk,
                                      fontWeight: FontWeight.w600,
                                    )
                                  : kRowSmall,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      rupees(person.outstanding),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.ink,
                      ),
                    ),
                    if (callUri(person.phone) != null) ...[
                      const SizedBox(width: 10),
                      const SwipeGrip(),
                    ],
                  ],
                ),
              ),
            ),
          ),
          for (final sale in person.sales)
            row(
              key: Key('bill-due-row-${sale.id}'),
              icon: SolarIconsOutline.billList,
              title: sale.invoiceNumber,
              detail: l10n.billedPaidMethod(
                formatIndianNumber(sale.total),
                formatIndianNumber(sale.amountPaid),
                shopValue(context, sale.paymentLabel),
              ),
              owed: sale.balanceDue,
              route: '/sales/${sale.id}',
            ),
          for (final o in person.orders)
            row(
              key: Key('repair-due-row-${o.id}'),
              icon: SolarIconsOutline.sledgehammer,
              title: o.orderNumber,
              detail: o.device,
              owed: repairBalanceDue(o),
              route: '/service/${o.id}',
            ),
          if (mayCollect || customerId != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 14),
              child: Row(
                children: [
                  if (customerId != null) ...[
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        key: Key('due-open-${person.key}'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 46),
                        ),
                        onPressed: () =>
                            openPage(context, '/customers/$customerId'),
                        icon: const Icon(SolarIconsOutline.user, size: 18),
                        label: Text(l10n.lapOpen),
                      ),
                    ),
                    if (mayCollect) const SizedBox(width: 10),
                  ],
                  if (mayCollect)
                    Expanded(
                      flex: 3,
                      child: FilledButton.icon(
                        key: Key('due-collect-${person.key}'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 46),
                        ),
                        onPressed: () => collectOldestFirst(
                          context,
                          bills: person.sales,
                          repairs: person.orders,
                        ),
                        icon: const Icon(Icons.currency_rupee),
                        label: Text(l10n.collect),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// One reminder for all they owe: the bills' own words when it is only
  /// bills, the repairs' when only repairs, and one message naming both with
  /// the total when it is both.
  String _reminder(BuildContext context) {
    final l10n = context.l10n;
    final amount = rupees(person.outstanding);
    final bills = person.sales.map((s) => s.invoiceNumber).join(', ');
    final jobs = person.orders.map((o) => o.orderNumber).join(', ');
    final shop = shopNameOf(context);
    if (person.orders.isEmpty) {
      return l10n.waDueReminder(person.name, amount, bills, shop);
    }
    if (person.sales.isEmpty) {
      return l10n.waRepairDueReminder(person.name, amount, jobs, shop);
    }
    return l10n.waAllDueReminder(person.name, amount, bills, jobs, shop);
  }
}
