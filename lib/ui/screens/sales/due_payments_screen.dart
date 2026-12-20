import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../widgets/rise_in.dart';
import '../../../l10n/value_labels.dart';

import 'package:provider/provider.dart';

import '../../../app/nav.dart';
import '../../../data/sales_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/common/phone.dart';
import '../../../domain/common/money.dart';
import '../../../domain/common/search.dart';
import '../../../domain/sales/due_payments.dart';
import '../../../domain/service/repair_dues.dart';
import '../../../domain/service/service_order.dart' show repairBalanceDue;
import '../../../l10n/l10n.dart';
import '../../../domain/common/contact_links.dart';
import '../../widgets/contact_buttons.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/shop_ui.dart';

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

    // The search box finds a customer by name or number, or by a bill or job
    // of theirs. The total at the top stays everyone's.
    final shownSales = accounts
        .where(
          (a) =>
              matchesQuery(_query, [a.customerName, a.customerPhone]) ||
              a.sales.any((s) => s.matches(_query)),
        )
        .toList();
    final shownRepairs = repairs
        .where(
          (a) =>
              matchesQuery(_query, [a.customerName, a.customerPhone]) ||
              a.orders.any((o) => o.matches(_query)),
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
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
        if (shownSales.isEmpty && shownRepairs.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.noMatchFor(_query),
              key: const Key('due-no-match'),
              textAlign: TextAlign.center,
            ),
          ),
        for (final account in shownSales)
          _AccountCard(account: account, now: now),
        if (shownRepairs.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(
              context.l10n.dueRepairsHeading,
              key: const Key('due-repairs-heading'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final account in shownRepairs)
            _RepairAccountCard(account: account),
        ],
      ]),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.account, required this.now});

  final DueAccount account;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final days = account.daysOutstanding(now);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    account.customerName.isNotEmpty
                        ? account.customerName
                        : account.customerPhone.isEmpty
                        ? context.l10n.billsWalkIn
                        : formatPhone(account.customerPhone),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  rupees(account.outstanding),
                  style: theme.textTheme.titleSmall,
                ),
                IconButton(
                  key: Key('remind-${account.customerPhone}'),
                  tooltip: context.l10n.contactRemind,
                  icon: const Icon(
                    SolarIconsOutline.chatRoundDots,
                    color: Color(0xFF128C4A),
                  ),
                  onPressed: () => openContactLink(
                    context,
                    whatsAppUri(
                      account.customerPhone,
                      context.l10n.waDueReminder(
                        account.customerName,
                        rupees(account.outstanding),
                        account.sales.map((s) => s.invoiceNumber).join(', '),
                        shopNameOf(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Text(
              [
                formatPhone(account.customerPhone),
                context.l10n.billsCount(account.sales.length),
                if (days != null) context.l10n.oldestDays(days),
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            for (final sale in account.sales)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(sale.invoiceNumber),
                subtitle: Text(
                  context.l10n.billedPaidMethod(
                    formatIndianNumber(sale.total),
                    formatIndianNumber(sale.amountPaid),
                    shopValue(context, sale.paymentLabel),
                  ),
                ),
                trailing: Text(rupees(sale.balanceDue)),
                // Collecting happens on the sale, where the rule lives.
                onTap: () => openPage(context, '/sales/${sale.id}'),
              ),
            if (account.customerId != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () =>
                      openPage(context, '/customers/${account.customerId}'),
                  child: Text(context.l10n.openTheCustomer),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One customer's repairs with a balance due. Collecting happens on the
/// repair, where the rule lives (admins only, as on bills).
class _RepairAccountCard extends StatelessWidget {
  const _RepairAccountCard({required this.account});

  final RepairDueAccount account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: Key('repair-due-${account.key}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    account.customerName.isNotEmpty
                        ? account.customerName
                        : account.customerPhone.isEmpty
                        ? context.l10n.billsWalkIn
                        : formatPhone(account.customerPhone),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  rupees(account.outstanding),
                  style: theme.textTheme.titleSmall,
                ),
                IconButton(
                  key: Key('remind-repair-${account.customerPhone}'),
                  tooltip: context.l10n.contactRemind,
                  icon: const Icon(
                    SolarIconsOutline.chatRoundDots,
                    color: Color(0xFF128C4A),
                  ),
                  onPressed: () => openContactLink(
                    context,
                    whatsAppUri(
                      account.customerPhone,
                      context.l10n.waRepairDueReminder(
                        account.customerName,
                        rupees(account.outstanding),
                        account.orders.map((o) => o.orderNumber).join(', '),
                        shopNameOf(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Text(
              formatPhone(account.customerPhone),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            for (final o in account.orders)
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
        ),
      ),
    );
  }
}
