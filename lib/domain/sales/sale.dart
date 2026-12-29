/// ONE SALE
///
/// A bill at the counter. It has two lives, and the difference between them is
/// the most important rule in this area:
///
/// **A sale being built moves nothing. A completed sale moves stock.**
///
/// Stock used to come down as each line was added, which meant abandoning a
/// half-built bill — a customer changing their mind, a staff member closing
/// the sheet — left the shop short of stock it still had on the shelf, and a
/// second-hand handset marked sold that was still in the cabinet. Nothing
/// moves until the sale is completed, and completing it is one step that does
/// all of it.
library;

import '../common/dates.dart';
import '../common/phone.dart';
import '../common/search.dart';
import '../inventory/purchase_costing.dart' show asAmount;
import 'card_charge.dart';
import 'payment_methods.dart';
import '../common/money.dart';
import '../common/money_months.dart';
import '../inventory/second_hand_device.dart' show kExchangeWay;
import 'exchange.dart';
import 'sale_item.dart';

/// Where a bill is up to.
enum SaleStatus {
  /// Being built. Nothing has moved.
  draft,

  /// Done. Stock has come down and any handset is marked sold.
  completed,

  /// Reversed after completion. Kept rather than deleted — a bill that was
  /// given to a customer and then cancelled is part of the day's record, and
  /// deleting it is how a till came up short with nothing to explain it.
  cancelled,
}

class Sale {
  const Sale({
    required this.id,
    this.invoiceNumber = '',
    this.customerId,
    this.customerName = '',
    this.customerPhone = '',
    this.customerAddress = '',
    this.items = const [],
    this.paymentMethod = 'Cash',
    this.amountPaid = 0,
    this.walletUsed = 0,
    this.paidBy,
    this.refund,
    this.cardCharge = 0,
    this.cardKind = '',
    this.cardChargePct = 0,
    this.collections = const [],
    this.status = SaleStatus.draft,
    this.notes = '',
    this.paymentNote = '',
    this.soldBy = '',
    this.soldByUid = '',
    this.financeRef = '',
    this.financeReceivedAt,
    this.financeReceivedMethod = '',
    this.financeReceivedNote = '',
    this.billDiscount = 0,
    this.billDiscountReason = '',
    this.billDiscountBy = '',
    this.billDiscountMode = '',
    this.billDiscountValue = 0,
    this.discountGroup = '',
    this.interState = false,
    this.pendingCompletion = false,
    this.pendingSince,
    this.autoCompleteProblem = '',
    this.walkIn = false,
    this.advancePaysBill = false,
    this.repairChangeMethod = '',
    this.exchange,
    this.completedAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;

  /// "Walk-in" was picked in the customer box: a quick sale (a cover, a
  /// charger) with nobody named. Allowed only while nothing stays owed,
  /// nothing is taken from a wallet, it is not financed and no second-hand
  /// phone or IMEI is on it ([walkInRefusal]). Stored with an empty name
  /// and number; shown as "Walk-in". False on bills written before it.
  final bool walkIn;

  /// The customer is in another state: the bill's GST is IGST, not CGST
  /// plus SGST. Only printed when the shop charges GST.
  final bool interState;

  /// "Complete sale" was pressed with no internet: the bill is kept as a
  /// draft on the phone and completed automatically once the server can be
  /// reached (pending_bills.dart). Stock has not moved yet.
  final bool pendingCompletion;

  /// When "Complete sale" was first pressed with no internet (flow review
  /// 21). The bill completes later, but it is dated, numbered and counted
  /// (cash book, Reports, Home) on this day, the day the customer paid.
  /// Null on every other bill and on bills before it was kept.
  final DateTime? pendingSince;

  /// The time a bill that waited for the internet was made: [pendingSince]
  /// when it is not after [now]; null for a bill completed at the counter.
  DateTime? madeOfflineAt(DateTime now) {
    final at = pendingSince;
    return at != null && at.isBefore(now) ? at : null;
  }

  /// A bill that was waiting for the internet and could not be completed by
  /// itself once it was back (a phone on it was sold elsewhere meanwhile):
  /// why, as the completion said it. It is a draft again; the bill list and
  /// page say so, so somebody sorts it out. '' on every other bill; saving
  /// the bill from the form clears it.
  final String autoCompleteProblem;

  /// AN ADVANCE BIGGER THAN ITS REPAIR (flow review 38)
  ///
  /// True on bills made from now on: the repairs' advances pay the whole
  /// bill first (a cover bought with the repair too), and only what is
  /// left over goes back as change ([repairChangeMethod], Cash or UPI, as
  /// tapped). False on bills from before, which keep their old sums: each
  /// advance only against its own repair, the rest back in cash.
  final bool advancePaysBill;
  final String repairChangeMethod;

  /// The customer's old phone, given in exchange (owner, 2026-12-29): a
  /// payment on this bill, never a discount (exchange.dart). Null on every
  /// other bill.
  final ExchangePhone? exchange;

  /// `INV-20260304-007`, off the atomic counter. Assigned when the sale is
  /// COMPLETED, not when the bill is started: a half-built bill that was
  /// abandoned must not burn an invoice number out of the day's sequence.
  final String invoiceNumber;

  final String? customerId;
  final String customerName;
  final String customerPhone;

  /// Where the customer lives, as it was at the bill (printed on the invoice).
  /// Optional.
  final String customerAddress;

  final List<SaleItem> items;

  final String paymentMethod;

  /// What the customer handed over at the counter, wallet included.
  final num amountPaid;

  /// How much of [amountPaid] came out of the customer's wallet. Recorded
  /// separately because the wallet move is its own ledger entry.
  final num walletUsed;

  final SaleStatus status;
  final String notes;

  /// What to remember about how this bill was paid, and by whom ("his
  /// brother's GPay"), typed under Cash, UPI and Card (owner, 2026-12-29).
  /// For the shop: shown beside the payment, never printed.
  final String paymentNote;

  /// The staff member who made the sale (name, and their uid when picked
  /// from the staff list).
  final String soldBy;
  final String soldByUid;

  /// The finance company's loan / application number (Bajaj and the like),
  /// printed on the invoice with the down payment and what is financed.
  final String financeRef;

  /// When the finance company's share reached the shop (owner, 2026-12-24:
  /// "Finance to receive"). Null: still to come. Written only by the Received
  /// button, so a saved bill never clears it.
  final DateTime? financeReceivedAt;

  /// How the finance company's share came in ('Cash', 'UPI', 'Card'), said
  /// when Received is pressed (flow review #3). Empty on older bills. Written
  /// only by the Received button, like [financeReceivedAt].
  final String financeReceivedMethod;

  /// The payment note typed when it was received.
  final String financeReceivedNote;

  /// What the finance company still owes the shop on this bill: the total
  /// less the down payment, on a finished, financed bill not yet received.
  num get financeToReceive {
    if (!isFinanced || !completed || financeReceivedAt != null) return 0;
    final rest = total - amountPaid;
    return rest > 0 ? rest : 0;
  }

  /// A discount on the whole bill, in rupees, with why and who gave it
  /// (fix prompt 108, B8). Part of [totals]: the invoice, the balance and
  /// every figure see it.
  final num billDiscount;
  final String billDiscountReason;
  final String billDiscountBy;

  /// How the whole-bill discount was given (owner's choice in the box):
  /// '' in rupees, 'percent' as a part of the bill, 'finalPrice' as the
  /// price agreed. [billDiscountValue] is the percent or the price agreed
  /// (0 in rupees). A draft's lines can change after it: a percent then
  /// follows the lines, and a price agreed stays the price. '' and 0 on
  /// bills before it was kept, read as rupees.
  final String billDiscountMode;
  final num billDiscountValue;

  /// The shop's discount group picked for this bill ("Family"), or '' when
  /// none. The percent itself is already on the lines; this is kept so the
  /// bill reopens with the same group picked.
  final String discountGroup;
  final DateTime? completedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// HOW THE MONEY AT THE COUNTER CAME IN, BY METHOD
  ///
  /// {Cash: 500, UPI: 166} — the counter money only (not the wallet, not
  /// the financier), after any change was given back. Reports read this,
  /// so a split payment lands in each method's row and a financed sale's
  /// down payment is in the drawer. Null on bills written before it
  /// existed, which Reports read the old way.
  final Map<String, num>? paidBy;

  /// MONEY GIVEN BACK WHEN THE BILL WAS CANCELLED
  ///
  /// How much of what the customer paid at the counter went back, how
  /// ('Cash', 'UPI', 'Card', or 'Wallet' — left on their wallet) and when.
  /// Reports keep the bill's money on the days it came in and take this off
  /// on the day it went out, so a cancel does not rewrite last week.
  final Collection? refund;

  /// CARD CHARGE (owner, 2026-12-22)
  ///
  /// What the customer paid on top for paying by card: [cardChargePct] per
  /// cent of the card money kept at the counter (`paidBy['Card']`), by a
  /// [cardKind] card ('Debit' or 'Credit'). Paid with that card money, so
  /// it is never owed: [total], [amountPaid] and [balanceDue] are the goods
  /// alone, and the charge is its own line on the bill. The per cent is
  /// kept on the bill, so a later change in Settings does not rewrite it.
  /// 0 and empty on bills without one, and on bills before it existed.
  final num cardCharge;
  final String cardKind;
  final num cardChargePct;

  /// What is keyed into the card machine: the part paid by card and its
  /// charge, never the cash, wallet or credit part of the bill (R-98).
  num get onCardMachine => roundMoney((paidBy?['Card'] ?? 0) + cardCharge);

  /// The card charge on everything paid by card for this bill: at the
  /// counter ([cardCharge]) and on balances collected later.
  num get allCardCharge =>
      roundMoney(collections.fold<num>(cardCharge, (t, c) => t + c.charge));

  /// [allCardCharge], a line for each card and rate.
  List<CardChargeLine> get cardChargeLines => addUpCardCharges([
    (kind: cardKind, pct: cardChargePct, amount: cardCharge),
    for (final c in collections)
      (kind: c.cardKind, pct: c.cardChargePct, amount: c.charge),
  ]);

  /// Everything the customer handed over for this bill: the goods paid and
  /// the card charge.
  num get paidWithCharge => roundMoney(amountPaid + allCardCharge);

  /// What the customer paid at the counter, card charge included: the most
  /// a cancel can give back.
  num get paidAtCounterAll => roundMoney(counterPaid + allCardCharge);

  /// What the customer paid at the counter, collections included — not the
  /// wallet part.
  num get counterPaid {
    final p = amountPaid - walletUsed - repairAdvance - exchangePays;
    return p < 0 ? 0 : p;
  }

  BillTotals get totals => billTotals(items, billDiscount: billDiscount);

  num get total => totals.total;

  /// REPAIRS HANDED BACK ON THIS BILL (owner, 2026-12-24)
  ///
  /// A repair job is a line like a handset or a product: its charge is in
  /// [total], so the customer pays it with everything else. The advance
  /// already taken on the job is in [amountPaid] (like the wallet part) and
  /// never in the counter money, because the cash book counted it on the
  /// day it was taken. What the job made is counted with repairs, from the
  /// job ([ServiceOrder.realisedProfit]), so the bill's takings for Reports
  /// leave the repair lines out ([goodsTotal]).
  List<SaleItem> get repairLines => [
    for (final i in items)
      if (i.isRepair) i,
  ];

  /// What the repair lines went out at, after their share of a discount on
  /// the whole bill.
  num get repairCharged => roundMoney(
    repairLines.fold<num>(0, (t, l) => t + lineNetOfBillDiscount(this, l)),
  );

  /// The advance already paid on the repairs on this bill. On a bill from
  /// before [advancePaysBill]: each job's, up to what its line went out at
  /// (the rest was given back on the job). From now on: all of it, up to
  /// the whole bill, so it pays anything else bought too.
  num get repairAdvance => repairAdvanceOf(
    items,
    billDiscount: billDiscount,
    wholeBill: advancePaysBill,
  );

  /// What goes back to the customer from the repairs' advances.
  num get repairChange => repairChangeOf(
    items,
    billDiscount: billDiscount,
    wholeBill: advancePaysBill,
  );

  /// How much of the bill the old phone pays: its price, up to what is left
  /// after the repairs' advances. In [amountPaid], like the wallet part, and
  /// never counter money.
  num get exchangePays {
    final value = exchange?.value ?? 0;
    if (value <= 0) return 0;
    final left = roundMoney(total - repairAdvance);
    if (left <= 0) return 0;
    return value < left ? value : left;
  }

  /// The old phone is worth more than the bill: what goes to the customer.
  num get exchangeExtra => roundMoney((exchange?.value ?? 0) - exchangePays);

  /// When it was cancelled; null on a bill that stands.
  DateTime? get cancelledAt => cancelled ? refund?.at ?? updatedAt : null;

  /// The bill without its repair lines: the goods sold. Reports count this
  /// as the bill's takings, beside what repairs earned.
  num get goodsTotal => roundMoney(total - repairCharged);

  /// What the bill brought in on the day it was finished: the whole bill
  /// less the advance taken earlier on its repairs (Home counts that with
  /// the repairs, on its own day).
  num get takings => roundMoney(total - repairAdvance);

  bool get isFinanced => isFinanceMethod(paymentMethod);

  /// How the bill reads as paid: "Credit" while nothing has been paid on it
  /// (report #28), else the method it was booked under.
  String get paymentLabel =>
      !isFinanced && amountPaid <= 0 && walletUsed <= 0 && completed
      ? 'Credit'
      // The old phone paid all of it.
      : !isFinanced && exchangePays > 0 && exchangePays >= total
      ? kExchangeWay
      : paymentMethod;

  bool get completed => status == SaleStatus.completed;
  bool get cancelled => status == SaleStatus.cancelled;

  /// What the CUSTOMER still owes the shop.
  ///
  /// A financed sale is zero: the customer pays the financier, and what the
  /// financier owes the shop is a different ledger. This is why a financed
  /// sale must never appear in Due Payments, which chases customers.
  num get balanceDue =>
      balanceDueFor(total: total, paid: amountPaid, method: paymentMethod);

  /// Why a bill cancelled on another phone is not completed or kept here.
  static const kCancelledElsewhere = 'This bill was cancelled. Make a new one.';

  /// [balanceDue] on a bill that stands: a cancelled one is owed nothing.
  num get stillOwed => cancelled ? 0 : balanceDue;

  /// Cancelled: what the shop kept of the counter money. Null when the bill
  /// does not say what went back (cancelled before that was written down).
  num? get keptOnReturn => !cancelled || refund == null
      ? null
      : roundMoney(paidAtCounterAll - refund!.amount);

  /// Paid in full as far as the customer is concerned.
  bool get settled => balanceDue <= 0;

  /// Nobody is on the bill: no record, no number, no name (a walk-in
  /// sale). Pages show "Walk-in" for it.
  bool get noCustomer =>
      (customerId == null || customerId!.isEmpty) &&
      customerPhone.trim().isEmpty &&
      customerName.trim().isEmpty;

  /// The handset records this bill will mark sold on completion.
  List<SaleItem> get stockLines => [
    for (final i in items)
      if (i.movesStock) i,
  ];

  /// How many things are on the bill: a line of 2 covers is 2. The one count
  /// every page shows as "items".
  int get pieces => items.fold<int>(0, (t, i) => t + i.effectiveQuantity);

  String get title => invoiceNumber.isEmpty ? 'Draft bill' : invoiceNumber;

  /// What was sold, for the big line under the invoice number — so the
  /// number is not written twice (FM #55): "Galaxy A54", "Galaxy A54 +2".
  String get headline {
    if (items.isEmpty) return title;
    final first = items.first.description;
    return items.length == 1 ? first : '$first +${items.length - 1}';
  }

  bool matches(String? query) => matchesQuery(query, [
    invoiceNumber,
    if (noCustomer) 'Walk-in',
    customerName,
    customerPhone,
    customerAddress,
    paymentMethod,
    for (final i in items) i.description,
    for (final i in items) i.imei,
  ]);

  /// Money taken against this bill AFTER it was completed — a balance
  /// collected days later — each with its own day and method. Included in
  /// [amountPaid]; kept apart so Reports counts it on the day it came in, by
  /// how it came in, instead of on the day of the bill.
  final List<Collection> collections;

  /// Part of [amountPaid] that came in later, through [collections].
  num get collectedLater => collections.fold<num>(0, (s, c) => s + c.amount);

  /// The months this bill's money moved in: the day it was finished, each
  /// balance collected later, the refund (money_months.dart).
  List<String> get moneyMonths => moneyMonthsOf([
    completedAt,
    for (final c in collections) c.at,
    refund?.at,
  ]);

  Sale copyWith({
    String? invoiceNumber,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    List<SaleItem>? items,
    String? paymentMethod,
    num? amountPaid,
    num? walletUsed,
    Map<String, num>? paidBy,
    Collection? refund,
    num? cardCharge,
    String? cardKind,
    num? cardChargePct,
    List<Collection>? collections,
    SaleStatus? status,
    String? notes,
    String? paymentNote,
    String? soldBy,
    String? soldByUid,
    String? financeRef,
    DateTime? financeReceivedAt,
    String? financeReceivedMethod,
    String? financeReceivedNote,
    num? billDiscount,
    String? billDiscountReason,
    String? billDiscountBy,
    String? billDiscountMode,
    num? billDiscountValue,
    String? discountGroup,
    bool? interState,
    bool? pendingCompletion,
    DateTime? pendingSince,
    String? autoCompleteProblem,
    bool? walkIn,
    bool? advancePaysBill,
    String? repairChangeMethod,
    ExchangePhone? exchange,
    DateTime? completedAt,
    DateTime? updatedAt,
  }) => Sale(
    id: id,
    invoiceNumber: invoiceNumber ?? this.invoiceNumber,
    customerId: customerId ?? this.customerId,
    customerName: customerName ?? this.customerName,
    customerPhone: customerPhone ?? this.customerPhone,
    customerAddress: customerAddress ?? this.customerAddress,
    items: items ?? this.items,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    amountPaid: amountPaid ?? this.amountPaid,
    walletUsed: walletUsed ?? this.walletUsed,
    paidBy: paidBy ?? this.paidBy,
    refund: refund ?? this.refund,
    cardCharge: cardCharge ?? this.cardCharge,
    cardKind: cardKind ?? this.cardKind,
    cardChargePct: cardChargePct ?? this.cardChargePct,
    collections: collections ?? this.collections,
    status: status ?? this.status,
    notes: notes ?? this.notes,
    paymentNote: paymentNote ?? this.paymentNote,
    soldBy: soldBy ?? this.soldBy,
    soldByUid: soldByUid ?? this.soldByUid,
    financeRef: financeRef ?? this.financeRef,
    financeReceivedAt: financeReceivedAt ?? this.financeReceivedAt,
    financeReceivedMethod: financeReceivedMethod ?? this.financeReceivedMethod,
    financeReceivedNote: financeReceivedNote ?? this.financeReceivedNote,
    billDiscount: billDiscount ?? this.billDiscount,
    billDiscountReason: billDiscountReason ?? this.billDiscountReason,
    billDiscountBy: billDiscountBy ?? this.billDiscountBy,
    billDiscountMode: billDiscountMode ?? this.billDiscountMode,
    billDiscountValue: billDiscountValue ?? this.billDiscountValue,
    discountGroup: discountGroup ?? this.discountGroup,
    interState: interState ?? this.interState,
    pendingCompletion: pendingCompletion ?? this.pendingCompletion,
    pendingSince: pendingSince ?? this.pendingSince,
    autoCompleteProblem: autoCompleteProblem ?? this.autoCompleteProblem,
    walkIn: walkIn ?? this.walkIn,
    advancePaysBill: advancePaysBill ?? this.advancePaysBill,
    repairChangeMethod: repairChangeMethod ?? this.repairChangeMethod,
    exchange: exchange ?? this.exchange,
    completedAt: completedAt ?? this.completedAt,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  static Sale fromMap(String id, Map<String, Object?> map) => Sale(
    id: id,
    invoiceNumber: (map['invoiceNumber'] ?? '').toString().trim(),
    customerId: map['customerId'] as String?,
    customerName: (map['customerName'] ?? '').toString().trim(),
    customerPhone: normalizePhone((map['customerPhone'] ?? '').toString()),
    customerAddress: (map['customerAddress'] ?? '').toString().trim(),
    items: map['items'] is Iterable
        ? [
            for (final e in map['items'] as Iterable)
              if (e is Map) SaleItem.fromMap(Map<String, Object?>.from(e)),
          ]
        : const [],
    paymentMethod: canonicalMethod(map['paymentMethod']),
    amountPaid: asAmount(map['amountPaid']),
    walletUsed: asAmount(map['walletUsed']),
    paidBy: map['paidBy'] is Map
        ? {
            for (final e in (map['paidBy'] as Map).entries)
              if (asAmount(e.value) > 0) '${e.key}': asAmount(e.value),
          }
        : null,
    refund: map['refund'] is Map
        ? Collection.fromMap(Map<String, Object?>.from(map['refund'] as Map))
        : null,
    cardCharge: asAmount(map['cardCharge']),
    cardKind: (map['cardKind'] ?? '').toString().trim(),
    cardChargePct: asAmount(map['cardChargePct']),
    collections: map['collections'] is Iterable
        ? [
            for (final e in map['collections'] as Iterable)
              if (e is Map) Collection.fromMap(Map<String, Object?>.from(e)),
          ]
        : const [],
    // An unrecognised status reads as a draft, which is the state that
    // moves nothing. Guessing "completed" would take stock down twice.
    // "Completed" or " CANCELLED " is not a guess: read without case or
    // spaces, or a finished bill reads as a draft, is left out of the day's
    // takings, and can be completed again.
    status: switch ((map['status'] ?? '').toString().trim().toLowerCase()) {
      'completed' => SaleStatus.completed,
      'cancelled' => SaleStatus.cancelled,
      _ => SaleStatus.draft,
    },
    notes: (map['notes'] ?? '').toString().trim(),
    paymentNote: (map['paymentNote'] ?? '').toString().trim(),
    soldBy: (map['soldBy'] ?? '').toString().trim(),
    soldByUid: (map['soldByUid'] ?? '').toString(),
    financeRef: (map['financeRef'] ?? '').toString().trim(),
    financeReceivedAt: normalizeDate(map['financeReceivedAt']),
    financeReceivedMethod: (map['financeReceivedMethod'] ?? '').toString(),
    financeReceivedNote: (map['financeReceivedNote'] ?? '').toString(),
    billDiscount: map['billDiscount'] is num ? map['billDiscount'] as num : 0,
    billDiscountReason: (map['billDiscountReason'] ?? '').toString(),
    billDiscountBy: (map['billDiscountBy'] ?? '').toString(),
    billDiscountMode: (map['billDiscountMode'] ?? '').toString().trim(),
    billDiscountValue: asAmount(map['billDiscountValue']),
    discountGroup: (map['discountGroup'] ?? '').toString().trim(),
    interState: map['interState'] == true,
    pendingCompletion: map['pendingCompletion'] == true,
    pendingSince: normalizeDate(map['pendingSince']),
    autoCompleteProblem: (map['autoCompleteProblem'] ?? '').toString().trim(),
    walkIn: map['walkIn'] == true,
    advancePaysBill: map['advancePaysBill'] == true,
    repairChangeMethod: (map['repairChangeMethod'] ?? '').toString(),
    exchange: ExchangePhone.from(map['exchange']),
    completedAt: normalizeDate(map['completedAt']),
    createdAt: normalizeDate(map['createdAt']),
    updatedAt: normalizeDate(map['updatedAt']),
  );

  Map<String, Object?> toMap() => {
    'invoiceNumber': invoiceNumber,
    'customerId': customerId,
    'customerName': customerName,
    'customerPhone': customerPhone,
    'customerAddress': customerAddress,
    'items': [for (final i in items) i.toMap()],
    'paymentMethod': paymentMethod,
    'amountPaid': amountPaid,
    'walletUsed': walletUsed,
    // Written whole whenever the bill has one ({} when nothing was paid);
    // the store replaces the field rather than merging it, so a method
    // taken off the split does not stay behind (S1). Left out only on old
    // bills that never had it, which Reports read the old way.
    if (paidBy != null) 'paidBy': paidBy,
    if (refund != null) 'refund': refund!.toMap(),
    // Always written, 0 and empty too: a merged save must be able to take
    // a charge off a bill that is no longer paid by card.
    'cardCharge': cardCharge,
    'cardKind': cardKind,
    'cardChargePct': cardChargePct,
    kMoneyMonths: moneyMonths,
    'collections': [for (final c in collections) c.toMap()],
    'status': status.name,
    'notes': notes,
    'paymentNote': paymentNote,
    // Always written, empty too: a merged save must be able to clear them.
    'soldBy': soldBy,
    'soldByUid': soldByUid,
    'financeRef': financeRef,
    // A finished financed bill whose company has not paid yet: the live
    // list keeps it whatever its age, so it never drops off Finance to
    // receive after 90 days (flow review #3). Received writes false.
    if (financeToReceive > 0) 'financeOpen': true,
    // Always written: a merged save must be able to take it off again.
    'billDiscount': billDiscount,
    'billDiscountReason': billDiscountReason,
    'billDiscountBy': billDiscountBy,
    'billDiscountMode': billDiscountMode,
    'billDiscountValue': billDiscountValue,
    'discountGroup': discountGroup,
    'interState': interState,
    'pendingCompletion': pendingCompletion,
    // Always written, empty too: a merged save must be able to clear it.
    'pendingSince': pendingSince?.toIso8601String(),
    // Always written: a merged save clears it.
    'autoCompleteProblem': autoCompleteProblem,
    // Always written: a merged save must be able to take it off again.
    'walkIn': walkIn,
    // Always written: a merged save must be able to clear them.
    'advancePaysBill': advancePaysBill,
    'repairChangeMethod': repairChangeMethod,
    // Always written, null too: taken off a draft, it must go.
    'exchange': exchange?.toMap(),
    'total': total,
    'balanceDue': balanceDue,
    'completedAt': completedAt?.toIso8601String(),
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };
}

/// IS THIS BILL GOOD TO COMPLETE
///
/// One validator, as everywhere. Completing a sale is the step that moves
/// stock, so this is the gate in front of that write.
class SaleValidation {
  const SaleValidation(this.errors, this.warnings);

  final Map<String, String> errors;
  final Map<String, String> warnings;

  bool get isValid => errors.isEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
}

SaleValidation validateSale(Sale sale) {
  final errors = <String, String>{};
  final warnings = <String, String>{};

  if (sale.items.isEmpty) {
    errors['items'] = 'Nothing on the bill yet';
  }

  // A customer, because a balance left on a bill belongs to somebody, and a
  // warranty claim has to find who bought the handset. A walk-in (picked on
  // purpose) may have none, but only on a bill that needs nobody.
  if (sale.customerPhone.trim().isEmpty && sale.customerId == null) {
    if (!sale.walkIn) {
      errors['customer'] = 'A customer is needed — pick one or add them';
    } else {
      final refusal = walkInRefusal(sale);
      if (refusal != null) {
        // Something owed is fixed on the payment step; the rest by picking
        // a customer.
        errors[refusal == WalkInRefusal.owed ? 'amountPaid' : 'customer'] =
            walkInCode(refusal);
      }
    }
  }

  for (final item in sale.items) {
    if (item.description.trim().isEmpty) {
      errors['items'] = 'A line needs saying what it is';
      break;
    }
    if (item.unitPrice < 0) {
      errors['items'] = 'A line cannot have a negative price';
      break;
    }
    if (item.discountExceedsLine) {
      warnings['items'] =
          'A discount is larger than its line — it has been capped at the '
          'line total';
    }
  }

  if (!kPaymentMethods.contains(sale.paymentMethod)) {
    // Not refused: the shop may have added a financier this build has never
    // heard of. But a method nobody recognises cannot be known to be finance,
    // so it is treated as a direct payment and the counter is told.
    warnings['paymentMethod'] =
        '${sale.paymentMethod} is not one of the shop\'s payment methods — '
        'treated as a direct payment';
  }

  if (sale.amountPaid < 0) {
    errors['amountPaid'] = 'An amount paid cannot be negative';
  }
  if (sale.walletUsed > sale.total) {
    errors['walletUsed'] = 'More from the wallet than the whole bill';
  } else if (sale.walletUsed + sale.repairAdvance > sale.total) {
    errors['walletUsed'] =
        'The wallet and the advance come to more than '
        'the bill';
  } else if (sale.walletUsed + sale.repairAdvance + sale.exchangePays >
      sale.total) {
    errors['walletUsed'] =
        'The wallet and the old phone come to more than '
        'the bill';
  }

  if (sale.amountPaid > sale.total && !sale.isFinanced) {
    warnings['amountPaid'] =
        'Paid ₹${sale.amountPaid} against a ₹${sale.total} bill — '
        '₹${sale.amountPaid - sale.total} to give back';
  }

  if (sale.isFinanced) {
    // Recorded as fully paid whatever was handed over at the counter. The
    // customer owes nothing; the financier's settlement is a different ledger.
    warnings['paymentMethod'] =
        'Financed through ${sale.paymentMethod}: recorded as fully paid, and '
        'it will not appear in Due Payments';
  } else if (sale.balanceDue > 0) {
    warnings['amountPaid'] =
        '₹${formatIndianNumber(sale.balanceDue)} left on this bill — only an admin may collect it';
  }

  return SaleValidation(errors, warnings);
}

/// WHY A BILL WITH NO CUSTOMER CANNOT BE COMPLETED
///
/// A walk-in sale (a ₹150 cover) needs nobody's name. Everything below does:
/// money left owed belongs to somebody; a wallet is somebody's; a financed
/// sale has a borrower; a second-hand phone or an IMEI is what a warranty
/// claim or a police check is made against.
enum WalkInRefusal { owed, handset, wallet, financed }

/// Why [sale] cannot be completed as a walk-in, or null when it can.
WalkInRefusal? walkInRefusal(Sale sale) {
  if (sale.isFinanced) return WalkInRefusal.financed;
  if (sale.walletUsed > 0) return WalkInRefusal.wallet;
  // A repaired phone goes back to its owner, who is on the job.
  final handset = sale.items.any(
    (i) =>
        i.source == LineSource.secondHand ||
        i.isRepair ||
        (i.imei ?? '').trim().isNotEmpty,
  );
  if (handset || sale.exchange != null) return WalkInRefusal.handset;
  if (sale.balanceDue > 0) return WalkInRefusal.owed;
  return null;
}

/// How a walk-in refusal is written in the validation result: a code the
/// bill form words in the phone's language (`#walkIn:owed`).
const kWalkInCode = '#walkIn:';

String walkInCode(WalkInRefusal refusal) => '$kWalkInCode${refusal.name}';

/// WHAT "PAID AT THE COUNTER" MEANS WHEN NOTHING IS TYPED
///
/// Most bills are paid in full on the spot. With the box starting empty and
/// read as zero, a cash sale where nobody typed the amount was recorded as
/// the customer owing all of it — it showed up in Due Payments, and the owner
/// chased a customer who had paid. So an empty box means **paid in full**
/// (less anything taken from the wallet). A credit sale is still one tap
/// away: type 0, or what was actually paid.
num amountPaidFrom(String typed, {required num total, num walletUsed = 0}) {
  if (typed.trim().isEmpty) {
    final rest = total - walletUsed;
    return rest < 0 ? 0 : rest;
  }
  return asAmount(typed);
}

/// WHAT A BILL RECORDS AS PAID
///
/// From what was typed at the counter. The rules:
///
/// - **The wallet is on top of the counter money**, never inside it: ₹100
///   from the wallet and the rest at the counter pays a ₹300 bill in full.
/// - **Nothing typed means paid in full** — except on a financed sale, where
///   the box is the down payment and nothing typed means none.
/// - **More than is owed is change, not takings.** ₹9,999 handed over for a
///   ₹750 bill records ₹750; the ₹9,249 goes back to the customer.
/// - **Split** is the amounts by each method, added up.
/// - A **financed** sale's down payment is counter money (by
///   [downPaymentMethod]); the financier pays the rest of the bill. A down
///   payment split in cash and UPI ([downPaymentMethod] 'Split') is the
///   amounts in [downSplit], added up (change A, 25 Dec).
class BillPayment {
  const BillPayment({
    required this.amountPaid,
    required this.paidBy,
    required this.change,
  });

  /// Counter money kept + wallet: what goes on the bill as paid.
  final num amountPaid;

  /// The counter money kept, by method.
  final Map<String, num> paidBy;

  /// Handed back to the customer.
  final num change;
}

BillPayment settleBill({
  required num total,
  required String method,
  required String typed,
  num wallet = 0,
  Map<String, String> splitTyped = const {},
  String downPaymentMethod = 'Cash',
  Map<String, String> downSplit = const {},
}) {
  final owedAtCounter = total - wallet < 0 ? 0 : total - wallet;
  final finance = isFinanceMethod(method);
  // What came in at the counter, by method, before any change.
  final Map<String, num> given;
  if (method == 'Split') {
    given = {
      for (final e in splitTyped.entries)
        if (asAmount(e.value) > 0) e.key: asAmount(e.value),
    };
  } else if (finance && downPaymentMethod == 'Split') {
    given = {
      for (final e in downSplit.entries)
        if (asAmount(e.value) > 0) e.key: asAmount(e.value),
    };
  } else if (finance) {
    final down = typed.trim().isEmpty ? 0 : asAmount(typed);
    given = {if (down > 0) downPaymentMethod: down};
  } else {
    final paid = typed.trim().isEmpty ? owedAtCounter : asAmount(typed);
    given = {if (paid > 0) method: paid};
  }
  final handed = given.values.fold<num>(0, (a, b) => a + b);
  final change = roundMoney(
    handed > owedAtCounter ? handed - owedAtCounter : 0,
  );
  // The change comes out of cash first, then the rest in order.
  final kept = <String, num>{...given};
  var left = change;
  for (final m in ['Cash', ...kept.keys.where((k) => k != 'Cash')]) {
    if (left <= 0) break;
    final have = kept[m] ?? 0;
    final take = have < left ? have : left;
    if (take > 0) {
      kept[m] = roundMoney(have - take);
      left = roundMoney(left - take);
    }
  }
  kept.removeWhere((_, v) => v <= 0);
  final counter = kept.values.fold<num>(0, (a, b) => a + b);
  return BillPayment(
    amountPaid: roundMoney(counter + wallet),
    paidBy: kept,
    change: change,
  );
}

/// One later payment against a bill.
class Collection {
  const Collection({
    required this.amount,
    required this.method,
    this.at,
    this.charge = 0,
    this.cardKind = '',
    this.cardChargePct = 0,
    this.note = '',
  });

  /// [amount] taken now by [method], with the card charge on top when it was
  /// by card: [cardChargePct] per cent of it, by a [cardKind] card.
  factory Collection.taken({
    required num amount,
    required String method,
    DateTime? at,
    String cardKind = '',
    num cardChargePct = 0,
    String note = '',
  }) {
    final charge = method == 'Card' ? cardChargeFor(amount, cardChargePct) : 0;
    return Collection(
      amount: amount,
      method: method,
      at: at,
      charge: charge,
      cardKind: charge > 0 ? cardKind : '',
      cardChargePct: charge > 0 ? cardChargePct : 0,
      note: note,
    );
  }

  /// The same payment with another note.
  Collection withNote(String note) => Collection(
    amount: amount,
    method: method,
    at: at,
    charge: charge,
    cardKind: cardKind,
    cardChargePct: cardChargePct,
    note: note,
  );

  /// What it pays off. The card charge is never in it, so what is still owed
  /// is worked out from this alone.
  final num amount;
  final String method;
  final DateTime? at;

  /// The card charge paid on top of [amount] (owner, 2026-12-22), by a
  /// [cardKind] card at [cardChargePct] per cent. Minus when it went back
  /// with the money. 0 and empty on a payment without one.
  final num charge;
  final String cardKind;
  final num cardChargePct;

  /// What to remember about this payment: how it was paid and by whom
  /// (owner, 2026-12-29). Empty when nothing was typed. Never printed.
  final String note;

  /// The money that really moved: the amount and its card charge.
  num get withCharge => charge == 0 ? amount : roundMoney(amount + charge);

  factory Collection.fromMap(Map<String, Object?> m) => Collection(
    amount: asAmount(m['amount']),
    method: canonicalMethod(m['method']),
    at: normalizeDate(m['at']),
    charge: asAmount(m['charge']),
    cardKind: (m['cardKind'] ?? '').toString(),
    cardChargePct: asAmount(m['cardChargePct']),
    note: (m['note'] ?? '').toString(),
  );

  Map<String, Object?> toMap() => {
    'amount': amount,
    'method': method,
    'at': at?.toIso8601String(),
    // Only when there is one: a list written back must hold its old entries
    // exactly as they were, or offline they look changed (offlineUpdates).
    if (charge != 0) ...{
      'charge': charge,
      'cardKind': cardKind,
      'cardChargePct': cardChargePct,
    },
    if (note.isNotEmpty) 'note': note,
  };
}

/// HOW MUCH OF EACH PRODUCT THE WHOLE BILL TAKES
///
/// A product added on two lines (5 cables, then 5 more) is checked against
/// the shelf as 10, not as 5 twice — checked line by line, a shelf of 5
/// let 10 go out.
Map<String, int> productQuantities(Sale sale) {
  final out = <String, int>{};
  for (final line in sale.stockLines) {
    if (line.source != LineSource.product) continue;
    final id = line.recordId ?? '';
    out[id] = (out[id] ?? 0) + line.effectiveQuantity;
  }
  return out;
}

/// WHAT A LINE WENT OUT AT, AFTER THE DISCOUNT ON THE WHOLE BILL
///
/// A rupee discount on the whole bill ("₹309 off, regular customer") is
/// shared over the lines by their size, so a ₹10,000 phone on a ₹10,300
/// bill carries ₹300 of it and went out at ₹9,700. A handset is marked sold
/// at this, not at its line's ₹10,000: that overstated the phone's profit
/// by the discount, which the customer never paid. The same as the line
/// when there is no bill discount.
num lineNetOfBillDiscount(Sale sale, SaleItem line) {
  final linesTotal = sale.items.fold<num>(0, (t, i) => t + i.total);
  final whole = sale.totals.discount - (sale.totals.gross - linesTotal);
  if (whole <= 0 || linesTotal <= 0) return line.total;
  return roundMoney(line.total - whole * line.total / linesTotal);
}

/// The advance already paid on the repair lines among [items]: each job's,
/// up to what its line goes out at after its share of [billDiscount]. The
/// same share as [lineNetOfBillDiscount], for the bill form, which has
/// lines before it has a bill.
///
/// [wholeBill] (flow review 38): the advances pay the whole bill, not only
/// their own repair: all of them, up to the bill's total.
num repairAdvanceOf(
  Iterable<SaleItem> items, {
  num billDiscount = 0,
  bool wholeBill = false,
}) {
  final list = items.toList();
  final totals = billTotals(list, billDiscount: billDiscount);
  if (wholeBill) {
    final all = list.fold<num>(
      0,
      (t, l) => t + (l.isRepair && l.paidBefore > 0 ? l.paidBefore : 0),
    );
    final whole = totals.total < 0 ? 0 : totals.total;
    return roundMoney(all > whole ? whole : all);
  }
  final linesTotal = list.fold<num>(0, (t, i) => t + i.total);
  final whole = totals.discount - (totals.gross - linesTotal);
  num sum = 0;
  for (final line in list) {
    if (!line.isRepair) continue;
    final net = whole <= 0 || linesTotal <= 0
        ? line.total
        : roundMoney(line.total - whole * line.total / linesTotal);
    final before = line.paidBefore < 0 ? 0 : line.paidBefore;
    sum += before > net ? net : before;
  }
  return roundMoney(sum);
}

/// What goes back to the customer from the advances on the repair lines
/// among [items]: the part of each job's advance above what its line goes
/// out at (recorded on the job as change given back in cash). With
/// [wholeBill], only what is left once the whole bill is paid (flow review
/// 38).
num repairChangeOf(
  Iterable<SaleItem> items, {
  num billDiscount = 0,
  bool wholeBill = false,
}) {
  final list = items.toList();
  final before = list.fold<num>(
    0,
    (t, l) => t + (l.isRepair && l.paidBefore > 0 ? l.paidBefore : 0),
  );
  final back =
      before -
      repairAdvanceOf(list, billDiscount: billDiscount, wholeBill: wholeBill);
  return back > 0 ? roundMoney(back) : 0;
}

/// How the bill's change from the repairs' advances ([Sale.repairChange])
/// is shared over the jobs, by job id: each job gives back no more than its
/// own advance above its own line, the first lines first. What a job's
/// advance paid beyond its line is not change: it paid the rest of the
/// bill (flow review 38).
Map<String, num> repairChangeByJob(Sale sale) {
  var left = sale.repairChange;
  final out = <String, num>{};
  for (final line in sale.repairLines) {
    final id = line.recordId ?? '';
    if (id.isEmpty) continue;
    final net = lineNetOfBillDiscount(sale, line);
    final before = line.paidBefore < 0 ? 0 : line.paidBefore;
    final over = before > net ? roundMoney(before - net) : 0;
    final mine = left <= 0 ? 0 : (over > left ? left : over);
    out[id] = roundMoney(mine);
    left = roundMoney(left - mine);
  }
  return out;
}

/// Handset lines that repeat an earlier line's handset: one phone cannot be
/// sold twice on the same bill.
List<SaleItem> repeatedHandsets(Sale sale) {
  final seen = <String>{};
  return [
    for (final line in sale.stockLines)
      if (line.source == LineSource.secondHand &&
          !seen.add(line.recordId ?? line.imei ?? line.description))
        line,
  ];
}
