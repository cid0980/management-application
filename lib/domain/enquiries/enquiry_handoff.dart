/// WHAT AN ENQUIRY CARRIES INTO A BILL OR A REPAIR
///
/// "Make a bill" and "Start a repair" on an enquiry open the form with what
/// the enquiry already knows, so nothing is typed twice: the customer, the
/// phone asked about and the price quoted (owner, 2026-12-20). Everything
/// stays editable on the form; this only fills it in.
library;

import '../inventory/second_hand_device.dart';
import '../labels/intake_prefill.dart';
import '../sales/sale_item.dart';
import 'enquiry.dart';
import 'stock_match.dart';

/// The phone in stock that came in for this enquiry and can be sold now:
/// the best "call now" match, the very model first (flow review #4). Make a
/// bill puts this phone on the bill, so the stock phone is sold and cannot
/// be sold again. Null: nothing in stock fits, and the typed line is used.
SecondHandDevice? stockPhoneFor(
  Enquiry enquiry,
  Iterable<SecondHandDevice> stock,
  DateTime now,
) {
  final matches = [
    for (final m in stockMatches(
      enquiries: [enquiry],
      stock: stock,
      now: now,
    ))
      if (m.callNow && m.device.isSellable) m,
  ];
  if (matches.isEmpty) return null;
  matches.sort((a, b) {
    if (a.sameModel != b.sameModel) return a.sameModel ? -1 : 1;
    return 0;
  });
  return matches.first.device;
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
