import 'package:flutter/material.dart';

import '../../domain/common/dates.dart';
import '../../domain/common/money.dart';
import '../../l10n/l10n.dart';
import '../../l10n/value_labels.dart';

/// One payment: what for, how much, how it was paid, on which day. A negative
/// amount went back to the person (change, a refund).
class LedgerEntry {
  const LedgerEntry({
    required this.what,
    required this.amount,
    this.method = '',
    this.at,
    this.note = '',
  });

  final String what;
  final num amount;
  final String method;
  final DateTime? at;

  /// The payment note typed with it.
  final String note;
}

/// THE MONEY, ENTRY BY ENTRY
///
/// Every page that handles money shows it the same way: each payment on its
/// own line (what it was for, the method, the day, the amount), then what it
/// adds up to and what is still to come. A total alone ("Paid ₹1,300") says
/// nothing about how or when; the print had the details and the page did not.
class MoneyLedger extends StatelessWidget {
  const MoneyLedger({
    super.key,
    required this.title,
    required this.entries,
    this.totalLabel,
    this.remainingLabel,
    this.remaining,
    this.emptyText,
  });

  final String title;
  final List<LedgerEntry> entries;

  /// The sum of the entries, drawn under them (null: not drawn).
  final String? totalLabel;

  /// What is still to pay or collect, when there is anything.
  final String? remainingLabel;
  final num? remaining;

  /// Said when there are no entries.
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final total = entries.fold<num>(0, (t, e) => t + e.amount);
    String amountText(num v) => v < 0 ? '− ${rupees(-v)}' : rupees(v);
    return Column(
      key: Key('ledger-$title'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (entries.isEmpty)
          Text(emptyText ?? context.l10n.ledgerNothingYet, style: muted),
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.what),
                      Text(
                        [
                          if (e.method.isNotEmpty) shopValue(context, e.method),
                          if (e.at != null) formatDay(e.at!),
                        ].join(' · '),
                        style: muted,
                      ),
                      if (e.note.isNotEmpty) Text(e.note, style: muted),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  amountText(e.amount),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: e.amount < 0 ? theme.colorScheme.error : null,
                  ),
                ),
              ],
            ),
          ),
        if (totalLabel != null && entries.isNotEmpty) ...[
          const Divider(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(totalLabel!, style: theme.textTheme.titleSmall),
              ),
              Text(
                amountText(total),
                key: Key('ledger-total-$title'),
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
        ],
        if (remainingLabel != null && remaining != null && remaining! > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    remainingLabel!,
                    style: TextStyle(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  rupees(remaining!),
                  key: Key('ledger-remaining-$title'),
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
