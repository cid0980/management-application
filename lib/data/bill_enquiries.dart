/// ENQUIRIES ANSWERED BY A BILL (flow review #4)
///
/// A customer asked for a phone, it came in, and they bought it. However
/// the phone went on the bill (From stock, a scan, the phone's own page or
/// the enquiry's Make a bill), their open enquiry is Won with the bill's
/// number once the bill is finished (`enquiriesAnsweredBy`). It stops
/// counting as open on Home and gets no more "a phone came in" alerts.
///
/// Run by the bill form when the bill completes, and by the waiting-bills
/// completer for a bill finished once the phone was back online.
library;

import '../domain/enquiries/enquiry_handoff.dart';
import '../domain/sales/sale.dart';
import 'enquiry_repository.dart';
import 'second_hand_repository.dart';

/// Marks Won every open enquiry [sale] answers. A failure is not a reason
/// to stop: the bill is finished either way, and the enquiry can still be
/// marked by hand.
Future<void> closeEnquiriesOnBill(
  EnquiryRepository enquiries,
  SecondHandRepository stock,
  Sale sale,
) async {
  final answered = enquiriesAnsweredBy(sale, enquiries.enquiries, stock.byId);
  if (answered.isEmpty) return;
  final ref = sale.invoiceNumber.isEmpty ? sale.id : sale.invoiceNumber;
  for (final e in answered) {
    try {
      await enquiries.setStatus(e.id, 'Won', outcomeRef: ref);
    } catch (_) {
      // Left open; the enquiry page still has Won.
    }
  }
}
