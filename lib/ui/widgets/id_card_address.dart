import 'package:flutter/material.dart';

import '../../domain/customers/aadhaar_text.dart';
import '../../domain/customers/id_card_address.dart';
import '../../l10n/l10n.dart';
import 'input_sheet.dart' show confirmSheet;

/// A SCANNED ID CARD'S ADDRESS, INTO THE CUSTOMER'S ADDRESS BOXES
///
/// Used by every form that reads an ID card (the customer form, Buy phone's
/// seller, and Buy phone's "add new customer"), so they all do the same
/// (owner, 2026-12-22):
///
/// - [box] empty: it is filled from the card, so Address, City and Pincode
///   show it and it is saved on the customer.
/// - [box] holds a different address: "Use the address from the ID card?"
///   is asked, and the card's address goes in only on yes.
/// - The same address, or a card with none: nothing changes.
///
/// [box] is the one-line address that `AddressFields` splits into its three
/// boxes. Returns whether [box] was changed.
Future<bool> takeIdCardAddress(
  BuildContext context,
  TextEditingController box,
  AadhaarDetails card,
) async {
  final fromCard = addressFromIdCard(card.address, pincode: card.pincode);
  switch (idAddressStep(current: box.text, fromCard: fromCard)) {
    case IdAddressStep.nothing:
      return false;
    case IdAddressStep.fill:
      box.text = fromCard;
      return true;
    case IdAddressStep.ask:
      final l10n = context.l10n;
      final current = box.text.trim();
      final yes = await confirmSheet(
        context,
        title: l10n.idAddressUseTitle,
        body: l10n.idAddressUseBody(current, fromCard),
        yes: l10n.idAddressUseYes,
        no: l10n.idAddressUseNo,
        yesKey: const Key('id-address-use'),
        destructive: false,
      );
      // The form may have closed while the question was open, and the box
      // may have been typed in meanwhile: only an unchanged box is replaced.
      if (!yes || !context.mounted || box.text.trim() != current) {
        return false;
      }
      box.text = fromCard;
      return true;
  }
}
