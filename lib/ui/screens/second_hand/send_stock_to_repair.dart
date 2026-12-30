import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/service/intake_condition.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/save_guard.dart';
import 'send_to_repair_sheet.dart';

/// SEND THE SHOP'S OWN PHONE TO REPAIR — THE ONE WAY, FROM EVERYWHERE
///
/// Asks what is wrong, who fixes it and by when, then makes a real job in
/// Repairs (where the technician is told and the checklist is ticked) and
/// marks the phone as being repaired. The phone page's "Repair" and the
/// "Send to repair" switch on the purchase form both come here, so there is
/// no second, lesser way of "repairing" a phone that is not a job anywhere.
///
/// The way back is two taps, both visible: the job shows the phone and the
/// phone shows the job (`StockBenchCard`); when the repair is done the phone
/// goes back on the shelf with its cost.
///
/// [request]: what was already asked (Buy phone asks when its switch is turned
/// on; owner, 2026-12-30), so nothing is asked again here.
///
/// Returns the job, or null when it was cancelled or did not save.
Future<ServiceOrder?> sendStockToRepair(
  BuildContext context,
  SecondHandDevice device, {
  StockRepairRequest? request,
}) async {
  final service = context.read<ServiceRepository>();
  final stock = context.read<SecondHandRepository>();
  final l10n = context.l10n;
  final me = context.read<AuthState>().user?.uid ?? '';
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.maybeOf(context);
  final req =
      request ??
      await showInputSheet<StockRepairRequest>(
        context: context,
        builder: (_) => SendToRepairSheet(device: device),
      );
  if (req == null || !context.mounted) return null;
  final now = DateTime.now();
  final job = await guardSave(context, () async {
    final saved = await service.save(
      ServiceOrder(
        id: 'so-${now.millisecondsSinceEpoch}',
        customerName: l10n.shopStockCustomer,
        customerPhone: '',
        stockDeviceId: device.id,
        brand: device.brand,
        model: device.model,
        imei: device.imei,
        // How it is locked, from when it was bought: the technician needs
        // it to open the phone.
        lockType: device.lockType,
        lockValue: device.lockValue,
        // Bought dead: the job says so, and asks for what is missing before
        // it is marked Ready.
        condition: isUntestable(device.cameIn) ? device.cameIn : '',
        modelNotSure:
            isUntestable(device.cameIn) && device.model.trim().isEmpty,
        complaints: req.complaints,
        status: 'Received',
        technician: req.technician,
        technicianUid: req.technicianUid,
        outsideLabourBy: req.outsideBy,
        assignedAt: req.technicianUid.isEmpty ? null : now,
        assignedBy: req.technicianUid.isEmpty ? '' : me,
        receivedAt: now,
        expectedCompletionAt: req.promisedAt,
        createdAt: now,
      ),
    );
    await stock.setRepairing(device.id, repairing: true);
    return saved;
  });
  if (job != null && router != null) {
    messenger.showSnackBar(
      SnackBar(
        // Goes away by itself, button or not (R-13).
        persist: false,
        content: Text(l10n.sentToRepair),
        action: SnackBarAction(
          label: l10n.openSaved,
          onPressed: () => router.go('/service/${job.id}'),
        ),
      ),
    );
  }
  return job;
}
