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
import '../../theme/app_theme.dart';
import 'collect_dues.dart';
import '../../shell/plus_room.dart';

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

    if (accounts.isEmpty && repairs.isEmpty) {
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

    return ListView(
      padding: PlusRoom.under(context, const EdgeInsets.all(16)),
      children: riseEach([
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
        Text(
          context.l10n.owedByCustomers(
            formatIndianNumber(total),
            owed.customers,
          ),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.financedNotHere,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        if (shown.isEmpty)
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
    final name = person.name.isNotEmpty
        ? person.name
        : person.phone.isEmpty
        ? l10n.billsWalkIn
        : formatPhone(person.phone);

    Widget heading(String text, {Key? key, required Widget remind}) => Row(
      children: [
        Expanded(
          child: Text(
            text,
            key: key,
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        remind,
      ],
    );

    final card = Card(
      key: Key('due-person-${person.key}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(name, style: theme.textTheme.titleSmall)),
                Text(
                  rupees(person.outstanding),
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
            Text(
              [
                if (person.phone.isNotEmpty) formatPhone(person.phone),
                if (person.sales.isNotEmpty)
                  l10n.billsCount(person.sales.length),
                if (days != null) l10n.oldestDays(days),
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            if (person.sales.isNotEmpty) ...[
              heading(
                l10n.billsDueBills,
                remind: IconButton(
                  key: Key('remind-${person.phone}'),
                  tooltip: l10n.contactRemind,
                  icon: const Icon(
                    SolarIconsOutline.chatRoundDots,
                    color: Color(0xFF128C4A),
                  ),
                  onPressed: () => openContactLink(
                    context,
                    whatsAppUri(
                      person.phone,
                      l10n.waDueReminder(
                        person.name,
                        rupees(
                          person.sales.fold<num>(0, (t, s) => t + s.balanceDue),
                        ),
                        person.sales.map((s) => s.invoiceNumber).join(', '),
                        shopNameOf(context),
                      ),
                    ),
                  ),
                ),
              ),
              for (final sale in person.sales)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(sale.invoiceNumber),
                  subtitle: Text(
                    l10n.billedPaidMethod(
                      formatIndianNumber(sale.total),
                      formatIndianNumber(sale.amountPaid),
                      shopValue(context, sale.paymentLabel),
                    ),
                  ),
                  trailing: Text(rupees(sale.balanceDue)),
                  onTap: () => openPage(context, '/sales/${sale.id}'),
                ),
            ],
            if (person.orders.isNotEmpty) ...[
              heading(
                l10n.dueRepairsHeading,
                key: Key('due-repairs-heading-${person.key}'),
                remind: IconButton(
                  key: Key('remind-repair-${person.phone}'),
                  tooltip: l10n.contactRemind,
                  icon: const Icon(
                    SolarIconsOutline.chatRoundDots,
                    color: Color(0xFF128C4A),
                  ),
                  onPressed: () => openContactLink(
                    context,
                    whatsAppUri(
                      person.phone,
                      l10n.waRepairDueReminder(
                        person.name,
                        rupees(
                          person.orders.fold<num>(
                            0,
                            (t, o) => t + repairBalanceDue(o),
                          ),
                        ),
                        person.orders.map((o) => o.orderNumber).join(', '),
                        shopNameOf(context),
                      ),
                    ),
                  ),
                ),
              ),
              for (final o in person.orders)
                ListTile(
                  key: Key('repair-due-row-${o.id}'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(o.orderNumber),
                  subtitle: Text(o.device),
                  trailing: Text(rupees(repairBalanceDue(o))),
                  onTap: () => openPage(context, '/service/${o.id}'),
                ),
            ],
            const SizedBox(height: 4),
            // Wraps on a narrow phone or long words rather than running
            // off the card.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                if (customerId != null)
                  TextButton(
                    key: Key('due-open-${person.key}'),
                    onPressed: () => openPage(context, '/customers/$customerId'),
                    child: Text(l10n.openTheCustomer),
                  ),
                FilledButton.icon(
                  key: Key('due-collect-${person.key}'),
                  onPressed: () => collectOldestFirst(
                    context,
                    bills: person.sales,
                    repairs: person.orders,
                  ),
                  icon: const Icon(Icons.currency_rupee),
                  label: Text(l10n.collect),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    // Swipe right to call them, left for WhatsApp
    // (owner, 2026-12-22).
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SwipeToContact(
        id: 'due-${person.key}',
        phone: person.phone,
        outline: AppTheme.borderSubtle,
        message: () => l10n.waHello(person.name, shopNameOf(context)),
        child: card,
      ),
    );
  }
}
