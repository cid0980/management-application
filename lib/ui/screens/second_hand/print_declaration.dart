import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/auth_state.dart';
import '../../../data/printing/documents.dart';
import '../../../data/second_hand_repository.dart';
import '../../../domain/inventory/purchase_validation.dart';
import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/printing/print_look.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../printing/print_sheet.dart';

/// PRINT A PHONE'S PURCHASE DECLARATION — THE ONE WAY, FROM EVERYWHERE
///
/// The phone page (its button and More) and the sheet after a purchase is
/// saved both come here, so the paper is the same: this phone and every
/// phone bought from the seller in the same go, the shop's own terms
/// (Settings > Bill and print details, in English on paper whatever the
/// app's language) and who is signed in.
///
/// Printing is offered either way: when something is missing the message
/// says what, which is more use than a disabled button.
Future<void> printPurchaseDeclaration(
  BuildContext context,
  SecondHandDevice device, {
  bool straight = false,
}) async {
  final declaration = validateDeclaration(device);
  if (!declaration.isValid) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ruleText(context, declaration.errors.values.first)),
      ),
    );
    return;
  }
  await showPrintSheet(
    context,
    straight: straight,
    paper: PrintDoc.declaration,
    title: context.l10n.printDeclarationTitle,
    fileName: 'declaration-${device.id}',
    build: (shop, _) => buildPurchaseDeclarationPdf(
      device: device,
      // Every phone bought from this seller in the same go.
      batch: batchOf(device, context.read<SecondHandRepository>().devices),
      shop: shop,
      staffName: _staffName(context),
    ),
  );
}

/// Who is signed in, for the paper. Empty rather than an error where nobody
/// is (a screen shown on its own, as in a test).
String _staffName(BuildContext context) {
  try {
    return context.read<AuthState>().user?.label ?? '';
  } on ProviderNotFoundException {
    return '';
  }
}
