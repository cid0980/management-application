import '../ratings/rating.dart' show newRatingToken;
import 'service_order.dart';

/// THE CUSTOMER'S STATUS LINK (owner, 2026-12-29)
///
/// A small web page (hosting/status.html) that shows where a repair is, with
/// a button to call about it. The link carries an unguessable code kept on
/// the repair; the server keeps a public copy under that code, with nothing
/// private in it (functions/status.js).

/// The code [order] is stored with: the one the job has, or a new one. The
/// shop's own phones have no customer to show a page to.
String statusTokenFor(ServiceOrder? existing, ServiceOrder order) {
  if (order.isShopStock) return '';
  final had = existing?.statusToken ?? '';
  if (had.isNotEmpty) return had;
  return order.statusToken.isNotEmpty ? order.statusToken : newRatingToken();
}

/// The link for [token] at the shop's web address [base], or null when
/// either is missing.
Uri? statusLink(String? base, String token) {
  final address = (base ?? '').trim();
  if (address.isEmpty || token.isEmpty) return null;
  final parsed = Uri.tryParse(address.endsWith('/') ? address : '$address/');
  if (parsed == null || !parsed.hasScheme || parsed.host.isEmpty) return null;
  return parsed.resolve('status/$token');
}

/// The key the owner's number is kept under in `ShopSettings.callPhones`,
/// beside each staff member's under their uid.
const kOwnerCallKey = 'owner';
