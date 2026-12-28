/// WHAT AN ENQUIRY CARRIES INTO A BILL OR A REPAIR
///
/// "Make a bill" and "Start a repair" on an enquiry open the form with what
/// the enquiry already knows, so nothing is typed twice: the customer, the
/// phone asked about and the price quoted (owner, 2026-12-20). Everything
/// stays editable on the form; this only fills it in.
library;

import '../common/phone.dart';
import '../inventory/second_hand_device.dart';
import '../labels/intake_prefill.dart';
import '../sales/sale.dart';
import '../sales/sale_item.dart';
import 'enquiry.dart';
import 'stock_match.dart';

/// The phone in stock that came in for this enquiry and can be sold now:
/// the best "call now" match, the very model first (flow review #4). Make a
/// bill puts this phone on the bill, so the stock phone is sold and cannot
/// be sold again. Null: nothing in stock fits, and the typed line is used.
///
/// [phoneId] is the phone an alert told them about (the alert opens the
/// enquiry with it): that phone is the one, "call now" or "maybe", as long
/// as it still matches and can still be sold. The enquiry page shows it as
/// "Came in", and Make a bill sells it.
SecondHandDevice? stockPhoneFor(
  Enquiry enquiry,
  Iterable<SecondHandDevice> stock,
  DateTime now, {
  String? phoneId,
}) {
  final all = stockMatches(enquiries: [enquiry], stock: stock, now: now);
  final told = phoneId?.trim() ?? '';
  if (told.isNotEmpty) {
    for (final m in all) {
      if (m.device.id == told && m.device.isSellable) return m.device;
    }
  }
  final matches = [
    for (final m in all)
      if (m.callNow && m.device.isSellable) m,
  ];
  if (matches.isEmpty) return null;
  matches.sort((a, b) {
    if (a.sameModel != b.sameModel) return a.sameModel ? -1 : 1;
    return 0;
  });
  return matches.first.device;
}

/// The open enquiries a finished bill answers (flow review #4): the bill's
/// customer asked for a phone, and a phone of that brand and series is on
/// the bill from stock. However the phone got on the bill (From stock, a
/// scan, the phone's own page, the enquiry), the enquiry is then Won with
/// the bill's number, so it stops counting as open and gets no more alerts.
///
/// [phoneById] finds the stock phone of a line (its brand and model).
List<Enquiry> enquiriesAnsweredBy(
  Sale sale,
  Iterable<Enquiry> enquiries,
  SecondHandDevice? Function(String id) phoneById,
) {
  if (!sale.completed) return const [];
  final id = sale.customerId?.trim() ?? '';
  final phone = sale.customerPhone.trim();
  if (id.isEmpty && phone.isEmpty) return const [];
  final sold = [
    for (final line in sale.items)
      if (line.source == LineSource.secondHand)
        if (phoneById(line.recordId ?? '') case final d?) d,
  ];
  if (sold.isEmpty) return const [];
  return [
    for (final e in enquiries)
      if (wantsPhone(e) &&
          ((id.isNotEmpty && (e.customerId ?? '') == id) ||
              samePhone(e.customerPhone, phone)) &&
          sold.any((d) => askedForPhone(e, d)))
        e,
  ];
}

/// The bill line for what they asked about, at the price quoted: a typed-in
/// line (it touches no stock), built as the bill's own "other item" is.
/// None when nothing was quoted, so a bill never starts with a ₹0 line.
List<SaleItem> enquiryBillLines(Enquiry enquiry) {
  if (enquiry.quotedPrice <= 0) return const [];
  final device = enquiry.device.trim();
  final description = device.isNotEmpty ? device : enquiry.headline.trim();
  return [
    SaleItem(
      description: description,
      unitPrice: enquiry.quotedPrice,
      quantity: 1,
      discount: 0,
    ),
  ];
}

/// The repair form's start: the phone, the customer, what they asked, and
/// the quoted price as the estimate (none when nothing was quoted).
IntakePrefill enquiryRepairPrefill(Enquiry enquiry) => IntakePrefill(
  brand: enquiry.brand,
  model: enquiry.model,
  customerPhone: enquiry.customerPhone,
  customerName: enquiry.customerName,
  notes: enquiry.question,
  estimate: enquiry.quotedPrice > 0 ? enquiry.quotedPrice : 0,
);
