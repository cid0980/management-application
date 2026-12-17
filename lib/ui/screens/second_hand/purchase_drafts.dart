import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/second_hand_repository.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/checkup/checkup.dart';
import '../../../domain/inventory/purchase_draft.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/kept_drafts.dart';
import 'second_hand_form_sheet.dart';

/// PHONES NOT BOUGHT YET: the line on Mobiles and the page behind it
/// (kept_drafts.dart).
final purchaseDrafts = DraftKind<PurchaseDraft>(
  name: 'buy',
  tick: purchaseDraftsTick,
  load: readPurchaseDrafts,
  readings: (context, check) => switch (check?.result) {
    null => const {},
    final result => planBuyFill(
      result,
      shopBrands: context
          .read<SettingsRepository>()
          .settings
          .list(OptionKind.brands)
          .values,
    ).read,
  },
  withReadings: (d, read) => d.withReadings(read),
  finish: (context, d) async => await finishPurchaseDraft(context, d) != null,
  left: (context, d) => [
    for (final s in d.left)
      switch (s) {
        PurchaseStep.seller => context.l10n.seller,
        PurchaseStep.phone => context.l10n.wizPhone,
        PurchaseStep.money => context.l10n.wizMoney,
        PurchaseStep.photos => context.l10n.photos,
        PurchaseStep.sign => context.l10n.wizSign,
      },
  ],
  unsure: (d) => d.modelNotSure,
  locked: (d, check) => check?.result?.locks.isNotEmpty ?? d.locked,
);

class PurchaseDraftsLine extends StatelessWidget {
  const PurchaseDraftsLine({super.key});

  @override
  Widget build(BuildContext context) => DraftsLine(kind: purchaseDrafts);
}

/// Opens [d] to go on with, from its repair job or with its seller. The
/// phone saved, or null.
Future<SecondHandDevice?> finishPurchaseDraft(
  BuildContext context,
  PurchaseDraft d,
) => openPurchaseSheet(
  context,
  draft: d.key,
  sameSellerAs: d.sameSellerAs.isEmpty
      ? null
      : context.read<SecondHandRepository>().byId(d.sameSellerAs),
  fromRepair: d.jobId.isEmpty
      ? null
      : context.read<ServiceRepository>().byId(d.jobId),
);
