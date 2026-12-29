/// THE CASH BOOK: EVERY RUPEE THAT MOVED, ON THE DAY IT MOVED
///
/// One list of entries — what came in, what went out, how, when, and for
/// what — built from every place the app records a payment:
///
/// - **in:** the bill's payment at the counter, a balance collected later, the
///   finance company's share of a financed bill, a repair's advance and its
///   payment at pickup, a second-hand phone sold without a bill;
/// - **out:** a bill refund, change handed back on a repair, an expense (a
///   salary, the rent, tea), a payment to the seller of a bought phone, and a
///   payment to a supplier, and what a repair paid to someone for outside work.
///
/// Everything else in the report (takings, the how-paid split, the drawer
/// figure) is read off this one list, so the pages cannot disagree about what
/// "money in" means. The sums are checked by `cash_book_test.dart`: in minus
/// out is the net, the per-method rows add to the net, the per-day rows add to
/// the net, and the how-paid split is exactly the bill and repair entries.
///
/// **An entry is dated on the day the money moved.** A balance collected on
/// the 5th for a bill made on the 28th is the 5th's money. Wallet credit used
/// on a bill is not money at all and is not here (it is a position: see
/// `position.dart`).
library;

import '../common/dates.dart';
import '../common/money.dart';
import '../customers/customer.dart';
import '../expenses/expense.dart';
import '../inventory/second_hand_device.dart';
import '../sales/payment_methods.dart';
import '../sales/sale.dart';
import '../service/service_order.dart';
import '../suppliers/supplier_purchase.dart';

/// Where an entry came from. Stored nowhere: it is how the entry was built.
enum CashSource {
  billPaid,
  billBalance,
  financed,
  repair,
  billRefund,
  expense,
  phonePurchase,
  phoneSold,
  supplier,
  outsideLabour,

  /// Money a customer paid into their wallet (flow review #2).
  walletIn,
}

/// One movement of money. [amount] is signed: in is plus, out is minus.
class CashEntry {
  const CashEntry({
    required this.at,
    required this.amount,
    required this.method,
    required this.source,
    this.title = '',
    this.refId = '',
    this.countsAsBill = false,
  });

  final DateTime at;
  final num amount;

  /// 'Cash', 'UPI', 'Card', or a finance company's name.
  final String method;
  final CashSource source;

  /// What it was for, in the shop's words: the bill, the repair, the phone,
  /// the expense note.
  final String title;

  /// The record it came from (a bill id, an expense id), for opening it.
  final String refId;

  /// Whether the how-paid split counts a bill or job for this entry.
  final bool countsAsBill;

  bool get isIn => amount > 0;
  bool get isOut => amount < 0;

  /// How much, without the sign.
  num get size => amount.abs();

  /// What it is, in English, for files that leave the app (a spreadsheet, a
  /// PDF). The screens say it in the phone's language instead.
  String get kindName => switch (source) {
    CashSource.billPaid => 'Bill paid',
    CashSource.billBalance => 'Balance collected',
    CashSource.financed => "Finance company's share",
    CashSource.repair => isOut ? 'Change given back' : 'Repair payment',
    CashSource.billRefund => 'Bill refund',
    CashSource.expense => 'Expense',
    CashSource.phonePurchase => 'Phone bought',
    CashSource.phoneSold => 'Phone sold, no bill',
    CashSource.supplier => 'Supplier payment',
    CashSource.outsideLabour => 'Outside labour paid',
    CashSource.walletIn => 'Paid into wallet',
  };

  /// A finance company's share is owed to the shop, not in the drawer or the
  /// bank: it is money in on the books, and said so.
  /// Only on bills written before `paidBy` (the old reading, counted on the
  /// bill day by the company's name); a share received since is real money
  /// that came by cash or UPI (flow review #3).
  bool get isFinanceShare =>
      source == CashSource.financed && isFinanceMethod(method);
}

String _saleTitle(Sale s) {
  final who = s.customerName.trim();
  final no = s.invoiceNumber.trim();
  return [if (no.isNotEmpty) no, if (who.isNotEmpty) who].join(' · ');
}

/// The money a bill moved inside [range]: what it took at the counter, what
/// was collected on it later, and what went back if it was cancelled.
///
/// The one rule for a bill's money; `paymentSplit` is built from it.
Iterable<CashEntry> saleCashEntries(Sale sale, DateRange range) sync* {
  final title = _saleTitle(sale);

  CashEntry make(
    DateTime? at,
    String method,
    num amount,
    CashSource source, {
    bool bill = true,
  }) => CashEntry(
    at: at ?? DateTime.fromMillisecondsSinceEpoch(0),
    amount: amount,
    method: method,
    source: source,
    title: title,
    refId: sale.id,
    countsAsBill: bill,
  );

  // A cancelled bill with a refund on record: its money stays on the days it
  // came in, and the refund comes off on the day it went back. (Older
  // cancelled bills, with no refund recorded, are left out as before.)
  final refund = sale.refund;

  // The finance company's share, on the day Received was pressed and by the
  // way it came (flow review #3). Until then it is owed to the shop, on
  // Due payments > Finance to receive and in Reports' not settled card,
  // never money in. Kept on a bill cancelled after it came: it did come in.
  if (sale.isFinanced &&
      sale.paidBy != null &&
      sale.financeReceivedAt != null &&
      range.contains(sale.financeReceivedAt)) {
    final share = roundMoney(sale.total - sale.amountPaid);
    if (share > 0) {
      yield make(
        sale.financeReceivedAt,
        sale.financeReceivedMethod.isEmpty
            ? sale.paymentMethod.trim()
            : sale.financeReceivedMethod,
        share,
        CashSource.financed,
      );
    }
  }
  if (sale.cancelled && refund != null) {
    final counter = sale.paidBy ?? _oldCounterMoney(sale);
    for (final c in sale.collections) {
      if (range.contains(c.at)) {
        yield make(c.at, c.method, c.withCharge, CashSource.billBalance);
      }
    }
    if (range.contains(sale.completedAt)) {
      for (final e in counter.entries) {
        yield make(sale.completedAt, e.key, e.value, CashSource.billPaid);
      }
      if (sale.cardCharge > 0) {
        yield make(
          sale.completedAt,
          'Card',
          sale.cardCharge,
          CashSource.billPaid,
          bill: false,
        );
      }
    }
    // Left on the wallet: no money went out. "Split": each part back the way
    // it came, in proportion.
    // Every way it came in: at the counter and any balance collected
    // later. Split over the counter payment alone, a bill part-paid in
    // cash and settled by UPI went back mostly by the wrong way.
    final parts = <String, num>{...counter};
    // The card charge came in by card with the rest.
    if (sale.cardCharge > 0) {
      parts['Card'] = (parts['Card'] ?? 0) + sale.cardCharge;
    }
    for (final c in sale.collections) {
      if (c.amount > 0) {
        parts[c.method] = (parts[c.method] ?? 0) + c.withCharge;
      }
    }
    final partsTotal = parts.values.fold<num>(0, (a, b) => a + b);
    if (refund.method == 'Split' && partsTotal > 0) {
      if (range.contains(refund.at)) {
        for (final e in parts.entries) {
          yield make(
            refund.at,
            e.key,
            -roundMoney(e.value * refund.amount / partsTotal),
            CashSource.billRefund,
          );
        }
      }
    } else if (refund.method != 'Wallet' && range.contains(refund.at)) {
      yield make(
        refund.at,
        refund.method,
        -refund.amount,
        CashSource.billRefund,
      );
    }
    return;
  }
  if (!sale.completed) return;

  // A balance collected later counts on the day it came in, by how it came
  // in — whatever day the bill itself was.
  for (final c in sale.collections) {
    if (range.contains(c.at)) {
      yield make(c.at, c.method, c.withCharge, CashSource.billBalance);
    }
  }
  if (!range.contains(sale.completedAt)) return;

  final method = sale.paymentMethod.trim().isEmpty
      ? 'Cash'
      : sale.paymentMethod.trim();
  final paidBy = sale.paidBy;
  if (paidBy != null) {
    // Each method's counter money in its own row: a split bill's cash is in
    // the drawer figure, a financed bill's down payment too.
    for (final e in paidBy.entries) {
      yield make(sale.completedAt, e.key, e.value, CashSource.billPaid);
    }
    // The card charge (owner, 2026-12-22): paid by card on top of the
    // bill, so it is in the card row; the bank keeps it.
    if (sale.cardCharge > 0) {
      yield make(
        sale.completedAt,
        'Card',
        sale.cardCharge,
        CashSource.billPaid,
        bill: false,
      );
    }
    // The finance company's share is counted on the day it reached the
    // shop (Received), not on the bill day (flow review #3): see the top of
    // this function.
  } else {
    // Bills written before paidBy: the old reading.
    final atCounter = isFinanceMethod(method)
        ? sale.total - sale.walletUsed
        : sale.amountPaid - sale.collectedLater;
    yield make(
      sale.completedAt,
      method,
      atCounter,
      isFinanceMethod(method) ? CashSource.financed : CashSource.billPaid,
      bill: atCounter > 0,
    );
  }
}

/// What was paid at the counter on a bill written before `paidBy` (24 Nov
/// 2026), by the bill's own method: the wallet's part and what was collected
/// later are not in it. A financed bill never said how its down payment was
/// paid, so that counts as cash.
Map<String, num> _oldCounterMoney(Sale sale) {
  final paid = roundMoney(
    sale.amountPaid -
        sale.walletUsed -
        sale.exchangePays -
        sale.collectedLater,
  );
  if (paid <= 0) return const {};
  final method = sale.paymentMethod.trim();
  return {method.isEmpty || isFinanceMethod(method) ? 'Cash' : method: paid};
}

/// The money a repair moved inside [range]: each advance and the payment at
/// pickup on its own day by its own method, and change handed back as a
/// minus.
Iterable<CashEntry> repairCashEntries(
  ServiceOrder order,
  DateRange range,
) sync* {
  for (final p in repairPayments(order)) {
    if (!range.contains(p.at)) continue;
    yield CashEntry(
      at: p.at!,
      // With any card charge on it (owner, 2026-12-22).
      amount: p.withCharge,
      method: p.method,
      source: CashSource.repair,
      title: order.title,
      refId: order.id,
      countsAsBill: true,
    );
  }
  // The card charge at hand-over (owner, 2026-12-22): in by card with the
  // payment, not a job of its own.
  final pickup = order.pickupPayment;
  if (order.cardCharge > 0 && pickup != null && range.contains(pickup.at)) {
    yield CashEntry(
      at: pickup.at!,
      amount: order.cardCharge,
      method: 'Card',
      source: CashSource.repair,
      title: order.title,
      refId: order.id,
    );
  }
}

/// What was paid to the outside person on a repair, each payment on its own
/// day by its own method: money out. (The job's profit already counts the
/// agreed cost; this is the cash that actually left.)
Iterable<CashEntry> outsideLabourCashEntries(
  ServiceOrder order,
  DateRange range,
) sync* {
  for (final p in order.outsideLabourPayments) {
    if (p.at == null || !range.contains(p.at) || p.amount == 0) continue;
    yield CashEntry(
      at: p.at!,
      amount: -p.amount,
      method: p.method,
      source: CashSource.outsideLabour,
      title: [
        order.title,
        if (order.outsideLabourBy.isNotEmpty) order.outsideLabourBy,
      ].join(' · '),
      refId: order.id,
    );
  }
}

/// How much of one method moved.
class MethodFlow {
  const MethodFlow(this.method, this.moneyIn, this.moneyOut);

  final String method;
  final num moneyIn;
  final num moneyOut;

  num get net => roundMoney(moneyIn - moneyOut);
}

/// How much moved on one day.
class DayFlow {
  const DayFlow(this.day, this.moneyIn, this.moneyOut);

  final DateTime day;
  final num moneyIn;
  final num moneyOut;

  num get net => roundMoney(moneyIn - moneyOut);
}

/// What the period's money came to, with the entries behind it.
class CashBook {
  const CashBook({required this.range, required this.entries});

  final DateRange range;

  /// Newest first.
  final List<CashEntry> entries;

  bool get isEmpty => entries.isEmpty;

  num get moneyIn => roundMoney(
    entries.where((e) => e.isIn).fold<num>(0, (t, e) => t + e.amount),
  );

  num get moneyOut => roundMoney(
    entries.where((e) => e.isOut).fold<num>(0, (t, e) => t + e.size),
  );

  num get net => roundMoney(moneyIn - moneyOut);

  /// In minus out, as a check the page can show next to the entries.
  int get count => entries.length;

  /// Each method's in and out, most money in first. Finance companies are
  /// their own rows.
  List<MethodFlow> get byMethod {
    final inn = <String, num>{};
    final out = <String, num>{};
    for (final e in entries) {
      final m = e.method.trim().isEmpty ? 'Cash' : e.method.trim();
      if (e.isIn) {
        inn[m] = (inn[m] ?? 0) + e.amount;
      } else {
        out[m] = (out[m] ?? 0) + e.size;
      }
    }
    final names = {...inn.keys, ...out.keys};
    return [
      for (final m in names)
        MethodFlow(m, roundMoney(inn[m] ?? 0), roundMoney(out[m] ?? 0)),
    ]..sort((a, b) {
      final c = b.moneyIn.compareTo(a.moneyIn);
      return c != 0 ? c : a.method.compareTo(b.method);
    });
  }

  /// One method's row (zeros when nothing moved by it).
  MethodFlow flowOf(String method) => byMethod.firstWhere(
    (m) => m.method == method,
    orElse: () => MethodFlow(method, 0, 0),
  );

  /// What the drawer gained or lost: cash in less cash out.
  num get cashNet => flowOf('Cash').net;

  /// Every day with something in it, newest first.
  List<DayFlow> get byDay {
    final inn = <DateTime, num>{};
    final out = <DateTime, num>{};
    for (final e in entries) {
      final d = DateTime(e.at.year, e.at.month, e.at.day);
      if (e.isIn) {
        inn[d] = (inn[d] ?? 0) + e.amount;
      } else {
        out[d] = (out[d] ?? 0) + e.size;
      }
    }
    final days = {...inn.keys, ...out.keys}.toList()
      ..sort((a, b) => b.compareTo(a));
    return [
      for (final d in days)
        DayFlow(d, roundMoney(inn[d] ?? 0), roundMoney(out[d] ?? 0)),
    ];
  }

  /// In and out by where it came from.
  Map<CashSource, num> get bySource {
    final m = <CashSource, num>{};
    for (final e in entries) {
      m[e.source] = roundMoney((m[e.source] ?? 0) + e.size);
    }
    return m;
  }

  /// How much came in from [source].
  num inOf(CashSource source) => roundMoney(
    entries
        .where((e) => e.source == source && e.isIn)
        .fold<num>(0, (t, e) => t + e.amount),
  );

  /// How much went out through [source].
  num outOf(CashSource source) => roundMoney(
    entries
        .where((e) => e.source == source && e.isOut)
        .fold<num>(0, (t, e) => t + e.size),
  );

  /// What a finance company still has to pay the shop on bills in the period:
  /// on the books as money in, not in the drawer or the bank.
  num get financeShare => roundMoney(
    entries.where((e) => e.isFinanceShare).fold<num>(0, (t, e) => t + e.amount),
  );
}

/// Build the cash book for [range]. Everything is filtered here, not by the
/// caller, so no page can use a different idea of "in the period".
CashBook buildCashBook({
  required DateRange range,
  required Iterable<Sale> sales,
  required Iterable<ServiceOrder> orders,
  required Iterable<SecondHandDevice> stock,
  Iterable<Expense> expenses = const [],
  Iterable<SupplierPurchase> suppliers = const [],
  Iterable<Customer> customers = const [],
}) {
  final all = <CashEntry>[
    // Money paid into a wallet, on its day (flow review #2).
    for (final c in customers)
      for (final p in c.walletPaidIn)
        if (range.contains(p.at) && p.amount > 0)
          CashEntry(
            at: p.at!,
            amount: p.amount,
            method: p.method,
            source: CashSource.walletIn,
            title: c.name,
            refId: c.id,
          ),
    for (final s in sales) ...saleCashEntries(s, range),
    for (final o in orders) ...repairCashEntries(o, range),
    for (final o in orders) ...outsideLabourCashEntries(o, range),
    for (final e in expenses)
      if (range.contains(e.spentAt) && e.amount != 0)
        CashEntry(
          at: e.spentAt,
          amount: -e.amount,
          method: e.method.trim().isEmpty ? 'Cash' : e.method,
          source: CashSource.expense,
          title: e.headline,
          refId: e.id,
        ),
    for (final d in stock)
      for (final p in d.paymentsToSeller)
        if (range.contains(p.at) && p.amount != 0 && p.movesMoney)
          CashEntry(
            at: p.at!,
            amount: -p.amount,
            method: p.method,
            source: CashSource.phonePurchase,
            title: [
              d.title,
              if (d.sellerName.trim().isNotEmpty) d.sellerName.trim(),
            ].join(' · '),
            refId: d.id,
          ),
    // Sold without a bill ("Sold elsewhere"): its money in, on the day.
    for (final d in stock)
      if (d.soldWithoutBill && range.contains(d.soldAt))
        CashEntry(
          at: d.soldAt!,
          amount: d.soldPrice ?? 0,
          method: d.soldMethod,
          source: CashSource.phoneSold,
          title: d.title,
          refId: d.id,
        ),
    for (final (purchase, pay) in supplierPaymentsIn(suppliers, range))
      if (pay.amount != 0)
        CashEntry(
          at: pay.at,
          amount: -pay.amount,
          method: pay.method,
          source: CashSource.supplier,
          title: [
            purchase.supplier,
            if (purchase.productName.isNotEmpty) purchase.productName,
          ].join(' · '),
          refId: purchase.id,
        ),
  ].where((e) => e.amount != 0).toList()..sort((a, b) => b.at.compareTo(a.at));
  return CashBook(range: range, entries: all);
}
