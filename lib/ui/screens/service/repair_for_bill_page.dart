import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../data/service_repository.dart';
import '../../../l10n/l10n.dart';
import 'service_detail_screen.dart';

/// A REPAIR OPENED FROM A SALE, TO BE MADE READY (owner, 2026-12-24)
///
/// A repair picked on a new sale that is not ready yet opens its own page
/// over the sale, with a line on top saying the sale is kept. The sale
/// form stays open underneath, as it was filled: nothing on it is lost.
///
/// The page is the repair's usual page: Mark ready, then Hand the phone
/// back, the same checks and costs. Only the end is different: once the
/// hand-over steps are done, this page closes and the repair goes on the
/// sale (its form adds the line), instead of a new bill opening.
///
/// Answers true when the repair was handed over for the sale.
Future<bool> openRepairForBill(BuildContext context, String orderId) async {
  final repo = context.read<ServiceRepository>();
  final done = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider<ServiceRepository>.value(
        value: repo,
        child: RepairForBill(child: _RepairForBillPage(orderId: orderId)),
      ),
    ),
  );
  return done == true;
}

/// Marks a repair's page as opened from a sale: its hand-over then puts
/// the repair on that sale rather than opening a new bill.
class RepairForBill extends InheritedWidget {
  const RepairForBill({super.key, required super.child});

  /// Whether [context] is inside a repair page opened from a sale.
  static bool isOn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RepairForBill>() != null;

  @override
  bool updateShouldNotify(RepairForBill oldWidget) => false;
}

class _RepairForBillPage extends StatelessWidget {
  const _RepairForBillPage({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('repair-for-bill-back'),
          tooltip: l10n.backToSale,
          icon: const Icon(SolarIconsOutline.altArrowLeft),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: Text(l10n.repairForBillTitle),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Material(
              key: const Key('repair-for-bill-note'),
              color: scheme.primary.withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(SolarIconsOutline.infoCircle, color: scheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.repairForBillNote,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(child: ServiceDetailScreen(id: orderId)),
        ],
      ),
    );
  }
}
