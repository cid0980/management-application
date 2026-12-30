import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/printing/documents.dart';
import '../../../data/sales_repository.dart';
import '../sales/bill_print.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/printing/print_look.dart';
import '../../../domain/service/order_validation.dart';
import '../../../domain/service/service_order.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../printing/print_sheet.dart';

/// THE JOB CARD, OR THE FINAL BILL ONCE HANDED BACK
///
/// One way to print a repair's paper, used by the job page and by the repair
/// form's "Save & print", so the two cannot print different papers.
///
/// [context] has to stay on screen while the print sheet is open: the form
/// calls this from the page it was opened over, after it has closed.
Future<void> printRepairPaper(
  BuildContext context,
  ServiceOrder order, {
  bool straight = false,
}) async {
  // Handed back on a sale bill: that bill is the paper, with what was paid
  // and what is still owed. The repair's own "final bill" would say FULLY
  // PAID on a part-paid bill (flow review #6). Jobs handed back before
  // 24 Dec keep their own final bill.
  if (order.closed && order.onBill) {
    final bill = context.read<SalesRepository>().byId(order.saleId);
    if (bill != null) {
      await printBill(context, bill, straight: straight);
      return;
    }
  }
  final result = validateJobCard(
    order,
    warrantyReturn: isWarrantyReturn(
      order,
      context.read<ServiceRepository>().orders,
    ),
  );
  if (!result.isValid) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ruleText(context, result.errors.values.first))),
    );
    return;
  }
  final checklist = context
      .read<SettingsRepository>()
      .settings
      .preDeliveryChecklist
      .values;
  final repairs = context.read<ServiceRepository>();
  await showPrintSheet(
    context,
    straight: straight,
    paper: order.closed ? PrintDoc.finalBill : PrintDoc.jobCard,
    title: order.closed
        ? context.l10n.printFinalBillTitle
        : context.l10n.printJobCardTitle,
    fileName: order.closed
        ? 'final-bill-${order.orderNumber}'
        : 'job-card-${order.orderNumber}',
    // The PIN or pattern is the customer's to share, so it is asked about,
    // and off unless someone turns it on.
    offerLockChoice: !order.closed,
    // Every phone in the visit on one print: the job cards one after
    // another, and the phones handed back on one bill.
    build: (shop, includeLock) {
      final visit = visitOf(order, repairs.orders);
      final handedBack = [
        for (final o in visit)
          if (o.closed) o,
      ];
      return order.closed
          ? handedBack.length > 1
                ? buildVisitFinalBillPdf(orders: handedBack, shop: shop)
                : buildFinalBillPdf(order: order, shop: shop)
          : buildJobCardPdf(
              order: order,
              shop: shop,
              checklist: checklist,
              includeLock: includeLock,
              visit: visit,
            );
    },
  );
}
