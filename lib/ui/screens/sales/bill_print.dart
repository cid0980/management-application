import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../../data/firestore_errors.dart';
import '../../../data/printing/documents.dart';
import '../../../domain/printing/print_look.dart';
import '../../../domain/sales/sale.dart';
import '../../../l10n/l10n.dart';
import '../../printing/print_sheet.dart';

/// PRINTING AND SENDING ONE BILL
///
/// The bill page and the "Bill done" sheet print the same paper the same
/// way: one function each, so the two cannot drift apart.

String _fileName(Sale sale) => 'bill-${sale.invoiceNumber}';

/// The print sheet for [sale]: look, print, or send.
Future<void> printBill(
  BuildContext context,
  Sale sale, {
  bool straight = false,
}) => showPrintSheet(
  context,
  straight: straight,
  paper: PrintDoc.bill,
  title: context.l10n.printBillTitle,
  fileName: _fileName(sale),
  build: (shop, _) => buildInvoicePdf(sale: sale, shop: shop),
);

/// The bill's PDF straight to the phone's share sheet (WhatsApp and more),
/// the same paper the print sheet's Send makes.
Future<void> shareBill(BuildContext context, Sale sale) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  try {
    final header = await loadShopHeader(context, PrintDoc.bill);
    final bytes = await buildInvoicePdf(sale: sale, shop: header);
    await Printing.sharePdf(bytes: bytes, filename: '${_fileName(sale)}.pdf');
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.printFailed(plainError(e)))),
    );
  }
}
