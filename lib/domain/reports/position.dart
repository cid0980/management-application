/// WHAT IS NOT SETTLED, AND WHAT HAS NO PAYMENT BEHIND IT
///
/// The cash book says what moved. This says what has NOT moved yet, so no
/// money field in the app is left out of the report:
///
/// **Owed to the shop** — customers' unpaid bills, and what is left on
/// repairs handed back on credit.
/// **Owed by the shop** — the sellers of bought phones, and suppliers.
/// **Held for others** — advances taken on repairs still in the shop (not the
/// shop's money until the phone goes back) and customers' wallet credit.
/// **Costs written down with no payment** — what a repair's raw material and
/// outside labour, and a phone's repairs and other costs, came to. These are
/// *costs* (they decide a margin), but nothing records that they were paid, or
/// when, or how; if cash left the drawer for them it is in money out only when
/// it was also written as an expense. They are listed so the owner can see
/// them, never added into money out (that would count a payment twice).
///
/// A position is a position, not a flow: it does not change with the period
/// except where said.
library;

import '../common/dates.dart';
import '../common/money.dart';
import '../customers/customer.dart';
import '../inventory/purchase_costing.dart';
import '../inventory/second_hand_device.dart';
import '../sales/due_payments.dart';
import '../sales/sale.dart';
import '../service/repair_dues.dart';
import '../service/service_order.dart';
import '../suppliers/supplier_purchase.dart';

/// One line of the position: how much, and how many records are behind it.
class PositionLine {
  const PositionLine(this.amount, this.count);

  static const none = PositionLine(0, 0);

  final num amount;
  final int count;
}

class MoneyPosition {
  const MoneyPosition({
    required this.customersOwe,
    required this.owedToSellers,
    required this.owedToSuppliers,
    required this.repairAdvancesHeld,
    required this.walletCredit,
    required this.repairRawMaterial,
    required this.repairOutsideLabour,
    required this.phoneCosts,
  });

  /// Customers' unpaid bills (financed bills are the finance company's)
  /// and what is left on repairs handed back on credit.
  final PositionLine customersOwe;

  /// Part-paid phone purchases.
  final PositionLine owedToSellers;

  /// What the shop bought on credit and has not paid for.
  final PositionLine owedToSuppliers;

  /// Advances on repairs still in the shop.
  final PositionLine repairAdvancesHeld;

  /// What the shop owes customers in wallet credit.
  final PositionLine walletCredit;

  /// Written on repairs finished in the period, with no payment record.
  final PositionLine repairRawMaterial;
  final PositionLine repairOutsideLabour;

  /// Repairs and other costs written on phones bought in the period.
  final PositionLine phoneCosts;

  /// What the shop owes, in total, right now.
  num get shopOwes => roundMoney(
    owedToSellers.amount + owedToSuppliers.amount + walletCredit.amount,
  );

  /// Costs with no payment record behind them.
  num get unpaidTrail => roundMoney(
    repairRawMaterial.amount + repairOutsideLabour.amount + phoneCosts.amount,
  );

  bool get hasCostsWithoutPayment =>
      repairRawMaterial.amount > 0 ||
      repairOutsideLabour.amount > 0 ||
      phoneCosts.amount > 0;
}

MoneyPosition moneyPosition({
  required DateRange range,
  required Iterable<Sale> sales,
  required Iterable<ServiceOrder> orders,
  required Iterable<SecondHandDevice> stock,
  required Iterable<Customer> customers,
  Iterable<SupplierPurchase> suppliers = const [],
}) {
  final unpaid = unpaidSales(sales);
  // What is left on repairs handed back on credit: the same rule Home and
  // Due payments count it by, so the three say the same amount.
  final repairsOwing = [for (final a in repairDueAccounts(orders)) ...a.orders];

  final owingSellers = [
    for (final d in stock)
      if (d.owedToSeller > 0) d,
  ];
  final owingSuppliers = [
    for (final p in suppliers)
      if (p.due > 0) p,
  ];

  // Advances on jobs still in the shop: the customer's money until the phone
  // goes back, when it is set against the price.
  final holding = <ServiceOrder>[];
  num held = 0;
  for (final o in orders) {
    if (o.closed) continue;
    final sum = advanceLedger(o).fold<num>(0, (t, c) => t + c.amount);
    if (sum <= 0) continue;
    holding.add(o);
    held += sum;
  }

  final withCredit = [
    for (final c in customers)
      if (c.walletBalance > 0) c,
  ];

  // Costs written down in the period, by the day the job finished or the
  // phone was bought.
  num raw = 0, outside = 0, phone = 0;
  var rawN = 0, outsideN = 0, phoneN = 0;
  for (final o in orders) {
    if (!o.closed || !range.contains(o.completedAt)) continue;
    if (o.rawMaterialCost > 0) {
      raw += o.rawMaterialCost;
      rawN++;
    }
    // Only the part nobody has paid through the job: what was paid to the
    // outside person is in Money out already, on its day.
    final unpaidOutside = o.outsideLabourOwed;
    if (unpaidOutside > 0) {
      outside += unpaidOutside;
      outsideN++;
    }
  }
  for (final d in stock) {
    if (!range.contains(d.purchasedAt ?? d.createdAt)) continue;
    // A cost that came from the phone's own repair job is listed on that
    // job (material, labour), and its stock parts were paid through
    // purchases: not a second cost with no payment.
    final extra =
        repairTotalOf(d.repairs.where((r) => r.job.isEmpty)) + d.otherCost;
    if (extra > 0) {
      phone += extra;
      phoneN++;
    }
  }

  return MoneyPosition(
    customersOwe: PositionLine(
      roundMoney(
        unpaid.fold<num>(0, (t, s) => t + s.balanceDue) +
            repairsOwing.fold<num>(0, (t, o) => t + repairBalanceDue(o)),
      ),
      unpaid.length + repairsOwing.length,
    ),
    owedToSellers: PositionLine(
      roundMoney(owingSellers.fold<num>(0, (t, d) => t + d.owedToSeller)),
      owingSellers.length,
    ),
    owedToSuppliers: PositionLine(
      totalOwedToSuppliers(suppliers),
      owingSuppliers.length,
    ),
    repairAdvancesHeld: PositionLine(roundMoney(held), holding.length),
    walletCredit: PositionLine(
      roundMoney(withCredit.fold<num>(0, (t, c) => t + c.walletBalance)),
      withCredit.length,
    ),
    repairRawMaterial: PositionLine(roundMoney(raw), rawN),
    repairOutsideLabour: PositionLine(roundMoney(outside), outsideN),
    phoneCosts: PositionLine(roundMoney(phone), phoneN),
  );
}
