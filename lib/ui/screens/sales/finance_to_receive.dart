import '../../../domain/shops/permissions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../app/auth_state.dart';
import '../../../data/sales_repository.dart';
import '../../../domain/common/dates.dart';
import '../../../domain/common/money.dart';
import '../../../domain/sales/sale.dart';
import '../../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/page_buttons.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/total_box.dart' show SoftIcon;

/// Financed bills whose finance company has not paid the shop yet, newest
/// last. A customer owes nothing on these, so they are never in the
/// person cards (due_payments_screen.dart); this list is the finance
/// companies' (owner, 2026-12-24).
List<Sale> financeToReceive(Iterable<Sale> sales) =>
    [
      for (final s in sales)
        if (s.financeToReceive > 0) s,
    ]..sort(
      (a, b) => (a.completedAt ?? a.createdAt ?? DateTime(2000)).compareTo(
        b.completedAt ?? b.createdAt ?? DateTime(2000),
      ),
    );

/// "FINANCE TO RECEIVE" ON DUE PAYMENTS (owner, 2026-12-24)
///
/// Each financed bill with what its company still owes the shop, its loan
/// number and how long it has waited. Received marks the money as come in,
/// after one question; only an admin can.
class FinanceToReceiveCard extends StatelessWidget {
  const FinanceToReceiveCard({super.key, required this.sales, required this.now});

  final List<Sale> sales;
  final DateTime now;

  bool _isAdmin(BuildContext context) {
    try {
      return context.read<AuthState>().can(Perm.financeReceived);
    } on ProviderNotFoundException {
      return false;
    }
  }

  Future<void> _received(BuildContext context, Sale sale) async {
    final l10n = context.l10n;
    final repo = context.read<SalesRepository>();
    final sure = await confirmSheet(
      context,
      title: l10n.financeReceivedQuestion(
        rupees(sale.financeToReceive),
        sale.paymentMethod,
      ),
      yes: l10n.financeReceived,
      no: l10n.cancel,
      yesKey: const Key('finance-received-yes'),
      destructive: false,
    );
    if (!sure || !context.mounted) return;
    await guardRun(context, () => repo.markFinanceReceived(sale.id));
  }

  @override
  Widget build(BuildContext context) {
    if (sales.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final admin = _isAdmin(context);
    final total = sales.fold<num>(0, (t, s) => t + s.financeToReceive);
    return Card(
      key: const Key('finance-to-receive'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.financeToReceiveTitle(rupees(total)),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 2),
            Text(
              l10n.financeToReceiveHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
            for (final s in sales) ...[
              const Divider(height: 18),
              Row(
                key: Key('finance-row-${s.id}'),
                children: [
                  const SoftIcon(SolarIconsOutline.handMoney),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          [
                            s.paymentMethod,
                            if (s.customerName.trim().isNotEmpty)
                              s.customerName.trim(),
                          ].join(' · '),
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          [
                            if (s.invoiceNumber.trim().isNotEmpty)
                              s.invoiceNumber.trim(),
                            s.financeRef.isNotEmpty
                                ? l10n.financeLoanNumber(s.financeRef)
                                : l10n.financeNoLoanNumber,
                            if ((s.completedAt ?? s.createdAt) case final at?)
                              l10n.financeWaitingSince(formatDay(at)),
                          ].join(' · '),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    rupees(s.financeToReceive),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (admin)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: BoxAction(
                      key: Key('finance-received-${s.id}'),
                      label: l10n.financeReceived,
                      icon: SolarIconsOutline.checkCircle,
                      onPressed: () => _received(context, s),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
