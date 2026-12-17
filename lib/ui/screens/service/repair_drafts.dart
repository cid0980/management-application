import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/checkup_watch.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/checkup/checkup.dart';
import '../../../domain/service/repair_draft.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/value_labels.dart';
import '../../widgets/kept_drafts.dart';
import '../enquiries/enquiry_won.dart';
import 'service_form_sheet.dart';

/// REPAIRS NOT FINISHED YET: the line on Repairs and the page behind it
/// (kept_drafts.dart).
final repairDrafts = DraftKind<RepairDraft>(
  name: 'repair',
  tick: repairDraftsTick,
  load: readRepairDrafts,
  readings: waitingReadings,
  withReadings: (d, read) => d.withReadings(read),
  finish: (context, d) async => await finishRepairDraft(context, d) != null,
  left: (context, d) => [
    for (final s in d.left)
      switch (s) {
        IntakeStep.customer => context.l10n.repStepCustomer,
        IntakeStep.issues => context.l10n.repStepLock,
        IntakeStep.money => context.l10n.repStepMoney,
      },
  ],
  about: (context, d) =>
      d.complaints.map((c) => shopValue(context, c)).join(', '),
  unsure: (d) => d.modelNotSure,
);

class RepairDraftsLine extends StatelessWidget {
  const RepairDraftsLine({super.key});

  @override
  Widget build(BuildContext context) => DraftsLine(kind: repairDrafts);
}

/// Opens [d] to go on with, in its visit and for its enquiry. The saved job,
/// or null.
Future<ServiceOrder?> finishRepairDraft(
  BuildContext context,
  RepairDraft d,
) async {
  final visit = d.visitOf.isEmpty
      ? null
      : context.read<ServiceRepository>().byId(d.visitOf);
  final order = await openServiceSheet(
    context,
    draft: d.key,
    sameVisitAs: visit,
  );
  if (order != null && d.enquiryId.isNotEmpty && context.mounted) {
    await enquiryWonByRepair(context, d.enquiryId, order);
  }
  return order;
}

/// What the laptop read for a draft whose form has not taken it yet.
Map<String, String> waitingReadings(BuildContext context, LaptopCheck? check) {
  final result = check?.result;
  if (result == null) return const {};
  return repairReadings(
    result,
    shopBrands: context
        .read<SettingsRepository>()
        .settings
        .list(OptionKind.brands)
        .values,
  );
}
