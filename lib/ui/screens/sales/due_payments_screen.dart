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
import '../../widgets/total_box.dart';
import '../../theme/app_theme.dart';
import '../../theme/green_white.dart';
import 'collect_dues.dart';
import 'finance_to_receive.dart';
import '../../shell/plus_room.dart';
import '../../widgets/page_buttons.dart';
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
      return EmptyState(
        icon: SolarIconsOutline.checkCircle,
        title: context.l10n.nothingOutstanding,
        detail: context.l10n.financedNotCountedHere,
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

    return Column(
      children: [
        // Stays put while the list scrolls (owner, 2026-12-22).
        // A type box needs Material above it; this page can be shown on
        // its own (as in a test), not only under the app's Scaffold.
        Material(
          type: MaterialType.transparency,
          child: NavySearchBlock(
            fieldKey: const Key('due-search'),
            memoryKey: 'due-payments',
            hint: context.l10n.searchNameOrNumber,
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView(
            padding: PlusRoom.under(
              context,
              const EdgeInsets.fromLTRB(16, 4, 16, 16),
            ),
            children: riseEach([
              TotalBox(
                key: const Key('due-total'),
                parts: [
                  TotalPart(
                    context.l10n.owedByCount(owed.customers),
                    value: rupees(total),
                  ),
                ],
                helpKey: const Key('due-help'),
                helpTitle: context.l10n.navDuePayments,
                helpBody: context.l10n.financedNotHere,
              ),
              const SizedBox(height: 14),
              if (finance.isNotEmpty) ...[
                FinanceToReceiveCard(sales: finance, now: now),
                const SizedBox(height: 14),
              ],
              if (shown.isEmpty && _query.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    context.l10n.noMatchFor(_query),
                    key: const Key('due-no-match'),
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final person in shown) _PersonCard(person: person, now: now),
            ]),
          ),
        ),
      ],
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
class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.person, required this.now});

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
    final theme = Theme.of(context);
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

    Widget heading(String text, {Key? key}) => Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Text(
        text,
        key: key,
        style: theme.textTheme.labelLarge?.copyWith(
          color: AppTheme.textSecondary,
        ),
      ),
    );
    Widget row({
      Key? key,
      required IconData icon,
      required String title,
      required String detail,
      required num owed,
      required String route,
    }) => ListTile(
      key: key,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      leading: SoftIcon(icon),
      title: Text(title, style: theme.textTheme.bodyMedium),
      subtitle: Text(detail, style: theme.textTheme.bodySmall),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rupees(owed),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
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
    const line = LinedCard.line;

    return Padding(
      key: Key('due-person-${person.key}'),
      padding: const EdgeInsets.only(bottom: 12),
      child: LinedCard(
        children: [
          // Right rings them, left opens WhatsApp with the reminder
          // written, as on Repairs. Only who it is slides: the bills
          // and the buttons under it stay still (owner, 2026-12-22).
          SwipeToContact(
            id: 'due-${person.key}',
            phone: person.phone,
            message: () => _reminder(context),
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
                          Text(
                            [
                              if (person.phone.isNotEmpty)
                                formatPhone(person.phone),
                              if (person.sales.isNotEmpty)
                                l10n.billsCount(person.sales.length),
                            ].join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                          if (days != null) ...[
                            const SizedBox(height: 4),
                            StatusPill(
                              l10n.oldestDays(days),
                              color: GreenWhite.lossInk,
                              soft: const Color(0xFFFDEAEA),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      rupees(person.outstanding),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: GreenWhite.lossInk,
                        fontWeight: FontWeight.w700,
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
          if (person.sales.isNotEmpty) ...[
            line,
            heading(l10n.billsDueBills),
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
          ],
          if (person.orders.isNotEmpty) ...[
            line,
            heading(
              l10n.dueRepairsHeading,
              key: Key('due-repairs-heading-${person.key}'),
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
          ],
          if (mayCollect || customerId != null) ...[
            line,
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  if (customerId != null) ...[
                    Expanded(
                      child: TextButton(
                        key: Key('due-open-${person.key}'),
                        // A soft padded button, not bare words (owner, 2026-12-29).
                        style: BoxAction.look(context).copyWith(
                          minimumSize: const WidgetStatePropertyAll(
                            Size(0, 48),
                          ),
                        ),
                        onPressed: () =>
                            openPage(context, '/customers/$customerId'),
                        child: Text(
                          l10n.openTheCustomer,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    if (mayCollect) const SizedBox(width: 8),
                  ],
                  if (mayCollect)
                    Expanded(
                      child: FilledButton.icon(
                        key: Key('due-collect-${person.key}'),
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
