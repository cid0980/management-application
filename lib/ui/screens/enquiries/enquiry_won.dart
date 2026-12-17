import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/enquiry_repository.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/save_guard.dart';

/// The enquiry became this repair: marked Won with its job number. The same
/// whether the form was filled in one go or finished later from a draft.
Future<void> enquiryWonByRepair(
  BuildContext context,
  String enquiryId,
  ServiceOrder order,
) async {
  final repo = context.read<EnquiryRepository>();
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final ref = order.orderNumber.isEmpty ? order.id : order.orderNumber;
  final result = await guardSave(
    context,
    () => repo.setStatus(enquiryId, 'Won', outcomeRef: ref),
  );
  if (result != null && result.ok) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.enquiryWonAs(ref))));
  }
}
