/// WHAT AN ENQUIRY CARRIES INTO A BILL OR A REPAIR
///
/// "Make a bill" and "Start a repair" on an enquiry open the form with what
/// the enquiry already knows, so nothing is typed twice: the customer, the
/// phone asked about and the price quoted (owner, 2026-12-20). Everything
/// stays editable on the form; this only fills it in.
library;

import '../labels/intake_prefill.dart';
import '../sales/sale_item.dart';
import 'enquiry.dart';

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
