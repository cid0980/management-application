import '../../domain/common/money.dart';
import '../../domain/enquiries/enquiry.dart';
import '../../domain/enquiries/stock_match.dart';
import '../../domain/inventory/second_hand_device.dart';
import '../../l10n/app_localizations.dart';

/// The WhatsApp message to a customer whose phone came in: what they asked
/// for, the phone that is here and its price when it has one. The assistant
/// and the enquiry page both send this one (owner, 2026-12-30).
String cameInMessage(
  AppLocalizations l10n, {
  required Enquiry enquiry,
  required SecondHandDevice device,
  required String shop,
}) {
  final asked = askedPhoneFor(enquiry, device) ?? enquiry.headline;
  final name = enquiry.customerName.trim();
  return device.askingPrice > 0
      ? l10n.waPhoneCameIn(
          name,
          shop,
          asked,
          device.title,
          rupees(device.askingPrice),
        )
      : l10n.waPhoneCameInNoPrice(name, shop, asked, device.title);
}
