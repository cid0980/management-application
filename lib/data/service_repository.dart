/// WHERE SERVICE ORDERS COME FROM
///
/// The transitions live here, not in the screens, because there are three
/// places an order's status can be moved from — the detail page, a scan, and
/// the checklist — and they have to agree.
///
/// Two of those transitions are not ordinary writes:
///
/// - **completing an order** goes through `canComplete`, never a status
///   write. A screen is given no way to write 'Completed' directly.
/// - **the order number** comes off an atomic counter, assigned once on first
///   save. Deriving it by counting gave two staff the same number.
library;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/common/counters.dart';
import '../domain/common/phone.dart';
import '../domain/labels/label_entry.dart';
import '../domain/common/money_months.dart' show hasMoneyBetween;
import 'bill_points.dart';
import 'customer_repository.dart';
import 'offline_write.dart' show NeedsInternet, ShopOnline;
import 'settings_repository.dart';
import '../domain/common/money.dart';
import '../domain/service/checklist.dart';
import '../domain/service/order_state.dart';
import '../domain/service/order_validation.dart';
import '../domain/service/raw_buy.dart';
import '../domain/service/repair_history.dart';
import '../domain/service/service_order.dart';
import '../domain/service/status_link.dart';
import '../domain/sales/sale.dart' show Collection;

abstract class ServiceRepository extends ChangeNotifier {
  List<ServiceOrder> get orders;
  bool get loading;
  String? get error;

  /// The pre-delivery labels, from settings. The checklist's keys are derived
  /// from these, once, for the whole list.
  List<String> get checklistItems;

  Future<void> load();

  ServiceOrder? byId(String id);

  /// Where the live list starts: open jobs plus everything touched since
  /// this. Null when every job is loaded (the in-memory store).
  DateTime? get liveSince;

  /// [byId], going to the server for a record outside the live list. Kept
  /// for the session once fetched, so [byId] finds it after.
  Future<ServiceOrder?> fetchById(String id);

  /// Jobs outside the live list, from the server: a customer's (by id or
  /// number), one job number, or one phone's (by [imei], its digits: a
  /// warranty claim can come back months later, R-108). Already-loaded jobs
  /// may come back too.
  Future<List<ServiceOrder>> fetchOlder({
    String? customerId,
    String? phone,
    String? number,
    String? imei,
  });

  /// Jobs handed back between [from] and [to], for a report over an older
  /// range.
  Future<List<ServiceOrder>> fetchClosedBetween(DateTime from, DateTime to);

  /// Every job, of any age, that sent work outside (an outside labour cost
  /// above zero): the Outside labour page adds them up per person. Reads
  /// only; already-loaded jobs may come back too.
  Future<List<ServiceOrder>> fetchOutsideLabourJobs();

  /// The job with the code for its customer's status link, given now to one
  /// from before the link (or left as it is).
  Future<ServiceOrder> ensureStatusToken(String id);

  /// Every job with raw material bought from [supplier], closed ones too:
  /// for the supplier's page, once when it opens.
  Future<List<ServiceOrder>> fetchRawMaterialJobs(String supplier);

  /// Jobs that moved money in the months from [from] to [to]: an advance
  /// taken on a job handed back later, a balance paid later, outside work
  /// paid (money_months.dart). Jobs last written before this existed are
  /// found by [fetchClosedBetween] only.
  Future<List<ServiceOrder>> fetchMoneyBetween(DateTime from, DateTime to);

  /// Save a new order or an existing one.
  ///
  /// A new order gets its number here. A status of 'Completed' passed in is
  /// ignored: completion is [complete]'s job and nothing else's.
  ///
  /// An edit passes [opened], the record as its form or page had it: then
  /// only what was changed there is written, on the record as it is now, so
  /// a sale, a payment or a tick from another phone stays (B-6, B-7).
  Future<ServiceOrder> save(ServiceOrder order, {ServiceOrder? opened});

  /// Move the status, within what `statusOptionsFor` allows for this role.
  ///
  /// Refused for anything not on that list, 'Completed' included — the gate is
  /// the checklist, and a dropdown must not be a way round it.
  Future<ServiceOrder> setStatus(
    String id,
    String status, {
    required bool isAdmin,
  });

  /// Tick or untick one pre-delivery check.
  Future<ServiceOrder> setCheck(String id, String key, {required bool ticked});

  /// Tick or untick several checks in one save (Tick all): one after another
  /// they showed one by one (owner, 2026-12-30).
  Future<ServiceOrder> setChecks(String id, Map<String, bool> ticks);

  /// Record what is being charged. Asked for before completion, because a
  /// completed order with no price is a phone handed back for free.
  ///
  /// [note]: why it is not the estimate, for the customer. '' (or a price that
  /// is the estimate) takes an old reason off.
  Future<ServiceOrder> setFinalPrice(String id, num price, {String note = ''});

  /// What the job cost the shop beyond stock parts: raw material and outside
  /// labour. Set from the repair page and the hand-over page, so nobody has
  /// to open the whole edit form for two numbers.
  ///
  /// [outsideBy] is who did the outside work: null leaves it as it is, '' takes
  /// the name off. A cost left null is not written: it stays as the job has
  /// it now, so a page's old copy cannot put back a cost changed on another
  /// phone (R-18).
  /// [rawNone] and [outsideNone]: with that cost 0, the job had none on
  /// purpose ("No cost" tapped); a 0 without it is not known yet (flow
  /// review 16). Written with the cost, never on their own.
  ///
  /// [rawFrom]: the suppliers the raw material was bought from. Their sum is
  /// its cost; an empty list takes them off, null leaves them (unless a cost
  /// given on its own no longer matches them, [rawCostWrite]).
  Future<ServiceOrder> setCosts(
    String id, {
    num? rawMaterial,
    List<RawBuy>? rawFrom,
    num? outsideLabour,
    String? outsideBy,
    bool rawNone = false,
    bool outsideNone = false,
  });

  /// Money paid to the outside person for this job: [amount] by [method],
  /// today. Checked against what is still owed to them as it stands.
  Future<ServiceOrder> payOutsideLabour(
    String id, {
    required num amount,
    String method = 'Cash',
    String note = '',
  });

  /// Records a part taken from stock for this job. The stock itself is moved
  /// by the product repository (`StockMoveKind.usedOnRepair`); this keeps
  /// what went into the phone and what it cost, on the job.
  Future<ServiceOrder> addPart(String id, PartUse part);

  /// Takes [part] off the job (the caller puts the stock back). Found by
  /// what it is and when it was fitted, not its place in the list; refused
  /// with [kPartNotOnJob] when it is no longer there, so no stock goes back
  /// for a part already taken off (R-110).
  Future<ServiceOrder> removePart(String id, PartUse part);

  /// Hand the phone back. The only way to 'Completed'.
  ///
  /// Returns the check rather than throwing when it is blocked: a half-ticked
  /// list is an ordinary state, and the page names what is left.
  /// [method] is how the balance ([ServiceOrder.toCollect]) was paid at the
  /// counter; it is recorded with the day, for Reports.
  /// [changeMethod]: how change was handed back when the advance was more
  /// than the charge (asked at the hand-over; the advance's method if not).
  /// [paidNow]: what the customer actually paid of that balance; null means
  /// all of it. Less than the balance leaves the rest due on their account
  /// ([ServiceOrder.creditLeft]), collected later with [collectDue].
  /// [walletUsed]: the part of the balance taken from the customer's wallet
  /// (the page moves the wallet; this records it). [discount], with why and
  /// who: what was taken off the charge, already out of the final price.
  /// [cardKind] and [cardChargePct]: paid by card, the card charge on what
  /// is paid now ([ServiceOrder.cardCharge]; owner, 2026-12-22).
  /// All of these are written once, the first time the phone goes back.
  /// [finalPrice]: what is charged, the discount already off, written in the
  /// same write as the discount, so a hand-over that does not go through
  /// leaves neither (the price used to be written first, on its own).
  Future<CompletionCheck> complete(
    String id, {
    num? finalPrice,
    String method = 'Cash',
    String? changeMethod,
    num? paidNow,
    num walletUsed = 0,
    num discount = 0,
    String discountReason = '',
    String discountBy = '',
    String cardKind = '',
    num cardChargePct = 0,
    // Paid in two ways ([method] 'Split'): the cash part; the rest of what
    // is paid now is UPI (pickupSplitParts).
    num splitCash = 0,
    // Handed back on a bill (owner, 2026-12-24): the bill's id and number.
    // The bill holds the money, so nothing is taken here: no pickup
    // payment, nothing left due, no wallet or card charge. The checks were
    // ticked before the bill was made.
    String saleId = '',
    String saleNumber = '',
    // On a bill (flow review 38): what of the advance goes back, once the
    // bill has taken its share; null on a bill from before, where it is
    // all of the advance above the charge.
    num? changeBack,
  });

  /// A bill a job was handed back on was cancelled: the job is open again,
  /// ready to hand back, with its advance as it was. Only when it is still
  /// on bill [saleId].
  Future<void> reopenFromBill(String id, {required String saleId});

  /// Money collected, after hand-over, against what was left due. Recorded
  /// with its day and method, so Reports counts it on the day it came in.
  /// Paid by card: [cardChargePct] per cent goes on top, never off the debt.
  Future<ServiceOrder> collectDue(
    String id, {
    required num amount,
    String method = 'Cash',
    String cardKind = '',
    num cardChargePct = 0,
    String note = '',
  });

  /// One more advance taken on a job that is still open: [amount] by
  /// [method], today. Added to what was paid in advance and kept as its own
  /// entry in the payments ([withAdvance]), so nobody has to edit the job
  /// and type the new running total. Works without internet like the other
  /// payments: it clears nothing owed (the balance is asked at hand-over).
  Future<ServiceOrder> addAdvance(
    String id, {
    required num amount,
    String method = 'Cash',
    String cardKind = '',
    num cardChargePct = 0,
    String note = '',
  });

  /// The pre-delivery checks [complete] holds an order to, in order.
  List<String> get preDeliveryChecklist;

  /// Returned without being repaired — the customer took it away, or the job
  /// could not be done. Closed, like completed, but no checklist: there is
  /// nothing to verify on a phone nobody worked on.
  /// [reason] is required. [refundAdvance]: the advance went back to the
  /// customer (recorded as money out today), or was kept as the fee
  /// (recorded as what was charged). [refundCardCharge]: the card charge on
  /// it goes back with it (Settings). [refundMethod]: how it went back, each
  /// part the way it was paid when null ([kSameWay]).
  Future<ServiceOrder> markReturned(
    String id, {
    required String reason,
    bool refundAdvance = true,
    bool refundCardCharge = true,
    String? refundMethod,
  });

  /// The label fields for this order, for the registry's snapshot and for the
  /// live values laid over it on a scan. Null when the order is gone.
  ///
  /// There is no `attachLabel` here, unlike second-hand: the registry is the
  /// record of which order a sticker belongs to, and nothing on an order needs
  /// to be searched by its label number. Second-hand carries a copy of the
  /// number only because the stock list searches on it.
  Map<String, Object?>? labelSnapshot(String id);
}

/// What may be charged for a job: zero (a goodwill repair) up to the app's
/// money limit, never below. Thrown as the message the counter shows.
void checkChargeable(num price) {
  if (price < 0 || price > kMaxMoney) {
    throw 'What is charged has to be between ₹0 and ₹9,99,99,999';
  }
}

/// A cost is zero or more, up to the app's money limit.
void checkCost(num cost) {
  if (cost < 0 || cost > kMaxMoney) {
    throw 'A cost has to be between ₹0 and ₹9,99,99,999';
  }
}

class NoSuchOrder implements Exception {
  const NoSuchOrder(this.id);
  final String id;
  @override
  String toString() => 'No service order $id';
}

/// A status a screen is not allowed to set.
class StatusNotAllowed implements Exception {
  const StatusNotAllowed(this.status, {this.becauseCompletion = false});

  final String status;

  /// True for 'Completed', which has its own door.
  final bool becauseCompletion;

  @override
  String toString() => becauseCompletion
      ? 'An order is completed by passing the pre-delivery checklist, '
            'not by setting its status.'
      : 'Not an allowed status change: $status';
}

class InMemoryServiceStore extends ChangeNotifier implements ServiceRepository {
  InMemoryServiceStore({
    List<ServiceOrder>? seed,
    List<String>? checklist,
    this.settings,
    this.customers,
    NumberCounter? counter,
    this.today,
  }) : _fixedChecklist = checklist,
       _counter = counter ?? InMemoryCounter() {
    _orders = [...(seed ?? _seedRecords())];
  }

  late List<ServiceOrder> _orders;

  /// The checklist labels come from the shop's settings, so editing them there
  /// changes what has to be ticked before the next phone goes back.
  ///
  /// A fixed list can be passed instead, which is what a test does when the
  /// labels are the thing under test rather than where they came from.
  final SettingsRepository? settings;

  /// The customers' wallets: a job's own money earns points (flow review
  /// 39, bill_points.dart). Null: no points move (a test without them).
  final CustomerRepository? customers;

  final List<String>? _fixedChecklist;
  final NumberCounter _counter;

  /// Fixed in tests so an order number is predictable.
  final DateTime? today;

  bool _loading = false;
  String? _error;

  DateTime get _now => today ?? DateTime.now();

  @override
  List<ServiceOrder> get orders => List.unmodifiable(_orders);

  @override
  bool get loading => _loading;

  @override
  String? get error => _error;

  @override
  List<String> get checklistItems => List.unmodifiable(_checklist);

  @override
  List<String> get preDeliveryChecklist => _checklist;

  List<String> get _checklist =>
      _fixedChecklist ??
      settings?.settings.preDeliveryChecklist.values ??
      kDefaultPreDeliveryChecklist;

  @override
  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    _loading = false;
    notifyListeners();
  }

  @override
  Future<ServiceOrder?> fetchById(String id) async => byId(id);

  /// Everything is in memory: there is no window.
  @override
  DateTime? get liveSince => null;

  @override
  Future<List<ServiceOrder>> fetchOlder({
    String? customerId,
    String? phone,
    String? number,
    String? imei,
  }) async {
    final digits = (imei ?? '').replaceAll(RegExp(r'\D'), '');
    return [
      for (final o in _orders)
        if ((customerId != null &&
                customerId.isNotEmpty &&
                o.customerId == customerId) ||
            (phone != null &&
                phone.isNotEmpty &&
                normalizePhone(o.customerPhone) == normalizePhone(phone)) ||
            (number != null && number.isNotEmpty && o.orderNumber == number) ||
            (digits.isNotEmpty && o.imei == digits))
          o,
    ];
  }

  @override
  Future<List<ServiceOrder>> fetchOutsideLabourJobs() async => [
    for (final o in _orders)
      if (o.outsideLabourCost > 0 || o.outsideLabourBy.trim().isNotEmpty) o,
  ];

  @override
  Future<ServiceOrder> ensureStatusToken(String id) async {
    final order = byId(id);
    if (order == null) throw NoSuchOrder(id);
    if (order.statusToken.isNotEmpty) return order;
    return _replace(order.copyWith(statusToken: statusTokenFor(order, order)));
  }

  @override
  Future<List<ServiceOrder>> fetchRawMaterialJobs(String supplier) async => [
    for (final o in _orders)
      if (o.boughtRawFrom(supplier)) o,
  ];

  @override
  Future<List<ServiceOrder>> fetchMoneyBetween(
    DateTime from,
    DateTime to,
  ) async => [
    for (final o in _orders)
      if (hasMoneyBetween(o.moneyMonths, from, to)) o,
  ];

  @override
  Future<List<ServiceOrder>> fetchClosedBetween(
    DateTime from,
    DateTime to,
  ) async => [
    for (final o in _orders)
      if (o.completedAt != null &&
          !o.completedAt!.isBefore(from) &&
          !o.completedAt!.isAfter(to))
        o,
  ];

  @override
  ServiceOrder? byId(String id) => _orders.where((o) => o.id == id).firstOrNull;

  @override
  Future<ServiceOrder> save(ServiceOrder order, {ServiceOrder? opened}) async {
    final existing = byId(order.id);
    final now = DateTime.now();
    if (opened != null && existing != null) {
      final edit = repairEdit(
        opened: opened,
        edited: order.copyWith(
          customerPhone: normalizePhone(order.customerPhone),
        ),
        current: existing,
      );
      final merged = ServiceOrder.fromMap(existing.id, {
        ...edit.on(existing.toMap()),
        'updatedAt': now.toIso8601String(),
      });
      final stored = withHistory(
        existing,
        merged.copyWith(checklist: carryOver(_checklist, merged.checklist)),
        now,
      );
      _pointsCheck(existing, stored);
      _orders[_orders.indexWhere((o) => o.id == stored.id)] = stored;
      notifyListeners();
      await _points(existing, stored);
      return stored;
    }

    // Assigned once, off the counter, on first save only. A reissued number is
    // two job cards the shop cannot tell apart.
    var number = existing?.orderNumber ?? order.orderNumber;
    if (number.isEmpty) {
      final day = _now;
      final sequence = await _counter.next(dailyCounterKey('service', day));
      number = serviceOrderNumber(day, sequence);
    }

    var stored = order.copyWith(
      orderNumber: number,
      customerPhone: normalizePhone(order.customerPhone),
      // Completion is not a write. An edit carrying 'Completed' keeps whatever
      // the order actually is. Nor is 'Returned', unless it already was:
      // that goes through markReturned, which asks why and settles the
      // advance.
      status:
          order.status == 'Completed' ||
              (order.status == 'Returned' && existing?.status != 'Returned')
          ? (existing?.status ?? 'Received')
          : order.status,
      // The list from settings may have changed since this order was taken in.
      // Carry the ticks that still have an item, and drop the ones that do not.
      checklist: carryOver(_checklist, order.checklist),
      updatedAt: now,
      statusToken: statusTokenFor(existing, order),
    );
    stored = withHistory(existing, stored, now);
    if (existing != null) _pointsCheck(existing, stored);

    final index = _orders.indexWhere((o) => o.id == stored.id);
    if (index >= 0) {
      _orders[index] = stored;
    } else {
      _orders.add(stored);
    }
    notifyListeners();
    await _points(existing, stored);
    return stored;
  }

  @override
  Future<ServiceOrder> setStatus(
    String id,
    String status, {
    required bool isAdmin,
  }) async {
    final order = byId(id);
    if (order == null) throw NoSuchOrder(id);
    if (status == 'Completed') {
      throw const StatusNotAllowed('Completed', becauseCompletion: true);
    }
    // Returned has its own door too (markReturned): it asks why, and gives
    // the advance back or keeps it as the fee.
    if (status == 'Returned') throw const StatusNotAllowed('Returned');
    // Closed on another phone since this page opened (R-105).
    refuseIfClosed(order);
    if (!statusOptionsFor(order.status, isAdmin: isAdmin).contains(status)) {
      throw StatusNotAllowed(status);
    }
    return _replace(order.copyWith(status: status, updatedAt: DateTime.now()));
  }

  @override
  Future<ServiceOrder> setCheck(
    String id,
    String key, {
    required bool ticked,
  }) => setChecks(id, {key: ticked});

  @override
  Future<ServiceOrder> setChecks(String id, Map<String, bool> ticks) async {
    final order = byId(id);
    if (order == null) throw NoSuchOrder(id);
    return _replace(
      order.copyWith(
        checklist: {...order.checklist, ...ticks},
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<ServiceOrder> setFinalPrice(
    String id,
    num price, {
    String note = '',
  }) async {
    checkChargeable(price);
    final order = byId(id);
    if (order == null) throw NoSuchOrder(id);
    // A closed job's charge is settled (R-105).
    refuseIfClosed(order);
    return _replace(
      order.copyWith(
        finalPrice: price,
        priceNote: price == order.estimatedPrice ? '' : note.trim(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<ServiceOrder> setCosts(
    String id, {
    num? rawMaterial,
    List<RawBuy>? rawFrom,
    num? outsideLabour,
    String? outsideBy,
    bool rawNone = false,
    bool outsideNone = false,
  }) async {
    if (rawMaterial != null) checkCost(rawMaterial);
    if (outsideLabour != null) checkCost(outsideLabour);
    final order = byId(id);
    if (order == null) throw NoSuchOrder(id);
    if (outsideLabour != null && outsideLabour < order.outsideLabourPaid) {
      throw outsideCostBelowPaid(order.outsideLabourPaid);
    }
    // What was paid stays with the person it was paid to (R-106).
    final moved = outsidePersonChangeProblem(order, outsideBy);
    if (moved != null) throw moved;
    final raw = rawCostWrite(
      cost: rawMaterial,
      from: rawFrom,
      now: order.rawMaterialFrom,
    );
    return _replace(
      order.copyWith(
        rawMaterialCost: raw.cost,
        rawMaterialFrom: raw.from,
        outsideLabourCost: outsideLabour,
        rawCostNone: raw.cost == null ? null : raw.cost == 0 && rawNone,
        outsideCostNone: outsideLabour == null
            ? null
            : outsideLabour == 0 && outsideNone,
        outsideLabourBy: outsideBy?.trim(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<ServiceOrder> payOutsideLabour(
    String id, {
    required num amount,
    String method = 'Cash',
    String note = '',
  }) async {
    final order = byId(id);
    if (order == null) throw NoSuchOrder(id);
    final problem = outsideLabourPaymentProblem(order, amount);
    if (problem != null) throw problem;
    return _replace(
      order.copyWith(
        outsideLabourPayments: [
          ...order.outsideLabourPayments,
          Collection(
            amount: amount,
            method: method,
            at: DateTime.now(),
            note: note,
          ),
        ],
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<ServiceOrder> removePart(String id, PartUse part) async {
    final order = byId(id);
    if (order == null) throw NoSuchOrder(id);
    // Closed since the page opened: the part stays on it (R-105).
    refuseIfClosed(order);
    final index = partIndexIn(order.partsUsed, part);
    if (index < 0) throw kPartNotOnJob;
    return _replace(
      order.copyWith(
        partsUsed: [...order.partsUsed]..removeAt(index),
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<ServiceOrder> addPart(String id, PartUse part) async {
    final order = byId(id);
    if (order == null) throw NoSuchOrder(id);
    // Closed since the page opened: the caller puts the part back on the
    // shelf (R-105).
    refuseIfClosed(order);
    return _replace(
      order.copyWith(
        partsUsed: [...order.partsUsed, part],
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<CompletionCheck> complete(
    String id, {
    num? finalPrice,
    String method = 'Cash',
    String? changeMethod,
    num? paidNow,
    num walletUsed = 0,
    num discount = 0,
    String discountReason = '',
    String discountBy = '',
    String cardKind = '',
    num cardChargePct = 0,
    num splitCash = 0,
    String saleId = '',
    String saleNumber = '',
    num? changeBack,
  }) async {
    final stored = byId(id);
    if (stored == null) throw NoSuchOrder(id);
    final billed = saleId.isNotEmpty;
    if (finalPrice != null) checkChargeable(finalPrice);
    // The price goes on with the hand-over, not before it.
    final order = finalPrice == null
        ? stored
        : stored.copyWith(finalPrice: finalPrice);

    final check = canComplete(
      order,
      checklistItems: billed ? const [] : _checklist,
    );
    if (!check.allowed) return check;

    final now = DateTime.now();
    final first = order.completedAt == null;
    final back = changeOnBillOrHandover(
      order,
      billed: billed,
      changeBack: changeBack,
    );
    final ({num paidNow, num creditLeft}) split = billed
        ? (paidNow: 0, creditLeft: 0)
        : handOverSplit(order, paidNow, wallet: first ? walletUsed : 0);
    final parts = !billed && method == 'Split'
        ? pickupSplitParts(paidNow: split.paidNow, cash: splitCash, at: now)
        : const <Collection>[];
    final kept = pickupKeptMethod(parts, method);
    final charge = handOverCardCharge(kept, split.paidNow, cardChargePct);
    final next = order.copyWith(
      status: 'Completed',
      saleId: billed ? saleId : null,
      saleNumber: billed ? saleNumber : null,
      walletUsed: first && !billed ? walletUsed : null,
      discount: first ? discount : null,
      discountReason: first ? discountReason.trim() : null,
      discountBy: first ? discountBy : null,
      creditLeft: order.completedAt == null
          ? split.creditLeft
          : order.creditLeft,
      // Kept, so an order completed twice shows the first time it went out.
      completedAt: order.completedAt ?? now,
      warrantyDays: order.completedAt == null
          ? (settings?.settings.repairWarrantyDays ?? 0)
          : order.warrantyDays,
      pickupPayment: order.completedAt == null && split.paidNow > 0
          ? Collection(amount: split.paidNow, method: kept, at: now)
          : order.pickupPayment,
      pickupParts: order.completedAt == null && split.paidNow > 0
          ? parts
          : order.pickupParts,
      // The card charge on what was paid by card now: once.
      cardCharge: first ? charge : null,
      cardKind: first ? (charge > 0 ? cardKind : '') : null,
      cardChargePct: first ? (charge > 0 ? cardChargePct : 0) : null,
      // An advance more than the charge: the difference went back. On a
      // bill, only what the bill did not take (flow review 38).
      payments: order.completedAt == null && back > 0
          ? withPayment(
              order,
              Collection(
                amount: -back,
                method: changeMethod ?? order.advanceMethod,
                at: now,
              ),
            )
          : null,
      updatedAt: now,
    );
    // Change given back takes its points back, which needs internet.
    _pointsCheck(stored, next);
    final done = _replace(next);
    await _points(stored, done);
    return check;
  }

  @override
  Future<ServiceOrder> collectDue(
    String id, {
    required num amount,
    String method = 'Cash',
    String cardKind = '',
    num cardChargePct = 0,
    String note = '',
  }) async {
    final order = byId(id);
    if (order == null) throw NoSuchOrder(id);
    final problem = dueCollectionProblem(order, amount);
    if (problem != null) throw problem;
    final done = _replace(
      order.copyWith(
        duePayments: [
          ...order.duePayments,
          Collection.taken(
            amount: amount,
            method: method,
            at: DateTime.now(),
            cardKind: cardKind,
            cardChargePct: cardChargePct,
            note: note,
          ),
        ],
        updatedAt: DateTime.now(),
      ),
    );
    await _points(order, done);
    return done;
  }

  @override
  Future<ServiceOrder> addAdvance(
    String id, {
    required num amount,
    String method = 'Cash',
    String cardKind = '',
    num cardChargePct = 0,
    String note = '',
  }) async {
    final order = byId(id);
    if (order == null) throw NoSuchOrder(id);
    final problem = advanceProblem(order, amount);
    if (problem != null) throw problem;
    final now = DateTime.now();
    final taken = withAdvance(
      order,
      amount,
      method,
      now,
      cardKind: cardKind,
      cardChargePct: cardChargePct,
      note: note,
    );
    final done = _replace(
      order.copyWith(
        advancePaid: taken.advancePaid,
        advanceMethod: taken.advanceMethod,
        payments: taken.payments,
        updatedAt: now,
      ),
    );
    await _points(order, done);
    return done;
  }

  @override
  Future<void> reopenFromBill(String id, {required String saleId}) async {
    final order = byId(id);
    if (order == null || order.saleId != saleId || saleId.isEmpty) return;
    _replace(reopenedFromBill(order, DateTime.now()));
  }

  @override
  Future<ServiceOrder> markReturned(
    String id, {
    required String reason,
    bool refundAdvance = true,
    bool refundCardCharge = true,
    String? refundMethod,
  }) async {
    if (reason.trim().isEmpty) throw 'Say why it is going back unrepaired';
    final order = byId(id);
    if (order == null) throw NoSuchOrder(id);
    // Returned twice gave the advance back twice (R-105).
    refuseIfClosed(order);
    final now = DateTime.now();
    final advance = order.advancePaid;
    final next = order.copyWith(
      status: 'Returned',
      complaintNotes: [
        order.complaintNotes,
        'Returned: ${reason.trim()}',
      ].where((p) => p.isNotEmpty).join('\n'),
      completedAt: order.completedAt ?? now,
      // The advance: given back today, or kept as what was charged.
      payments: advance > 0 && refundAdvance
          ? [
              ...advanceLedger(order),
              ...advanceGoesBack(
                order,
                refundMethod ?? kSameWay,
                now,
                withCardCharge: refundCardCharge,
              ),
            ]
          : null,
      // What it earned: the advance kept as the fee, or nothing. A charge
      // set before it went back is not what was charged.
      finalPrice: advance > 0 && !refundAdvance ? advance : null,
      clearFinalPrice: !(advance > 0 && !refundAdvance),
      updatedAt: now,
    );
    // A refund takes the advance's points back, which needs internet.
    _pointsCheck(order, next);
    final done = _replace(next);
    await _points(order, done);
    return done;
  }

  @override
  Map<String, Object?>? labelSnapshot(String id) {
    final order = byId(id);
    if (order == null) return null;
    return {
      kLabelTitle: order.device,
      kLabelSubtitle: [
        order.orderNumber,
        if (order.customerName.isNotEmpty) order.customerName,
      ].where((p) => p.isNotEmpty).join(' · '),
      // The estimate, which is what the customer was quoted — a sticker on a
      // phone on the bench is read by whoever picks it up next.
      kLabelPrice: order.finalPrice ?? order.estimatedPrice,
      kLabelStatus: order.status,
    };
  }

  /// Money going back on a job that takes points off the wallet waits for
  /// internet, as a cancelled bill's points do (flow review 39): checked
  /// before anything moves.
  void _pointsCheck(ServiceOrder before, ServiceOrder after) {
    if (!ShopOnline.isOffline) return;
    final why = repairPointsNeedInternet(settings?.settings, before, after);
    if (why != null) throw NeedsInternet(why);
  }

  /// The job's money moved ([before] null: a new job): its wallet points
  /// follow (bill_points.dart). Points that could not be written are no
  /// reason to fail the payment, as on a bill.
  Future<void> _points(ServiceOrder? before, ServiceOrder after) async {
    final book = customers;
    if (book == null) return;
    final rules = settings?.settings;
    final was = before == null
        ? (earned: 0, back: 0)
        : repairPoints(rules, before);
    if (was == repairPoints(rules, after)) return;
    try {
      await giveRepairPoints(customers: book, settings: rules, order: after);
    } catch (_) {
      // Tried again the next time this job's money moves.
    }
  }

  ServiceOrder _replace(ServiceOrder order) {
    final index = _orders.indexWhere((o) => o.id == order.id);
    if (index < 0) throw NoSuchOrder(order.id);
    final stored = withHistory(_orders[index], order, DateTime.now());
    _orders[index] = stored;
    notifyListeners();
    return stored;
  }
}

/// Seed orders, each one a state the list has to get right.
List<ServiceOrder> _seedRecords() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return [
    // Overdue: promised two days ago and still in the shop.
    ServiceOrder(
      id: 'so-1',
      orderNumber: 'SO-20261018-001',
      customerId: 'c-1',
      customerName: 'Ramesh K',
      customerPhone: '9876543210',
      brand: 'Samsung',
      model: 'Galaxy M14',
      imei: '354879104523682',
      lockType: 'Pattern',
      lockValue: '1-2-3-6-9',
      accessories: const ['Charger'],
      complaints: const ['Not charging'],
      estimatedPrice: 1400,
      rawMaterialCost: 650,
      status: 'Parts Awaiting',
      technician: 'Suresh',
      receivedAt: today.subtract(const Duration(days: 6)),
      expectedCompletionAt: today.subtract(const Duration(days: 2)),
      createdAt: today.subtract(const Duration(days: 6)),
    ),
    // Due today.
    ServiceOrder(
      id: 'so-2',
      orderNumber: 'SO-20261022-002',
      customerId: 'c-2',
      customerName: 'Priya S',
      customerPhone: '9123456780',
      brand: 'Xiaomi',
      model: 'Redmi 13C',
      imei: '861234509876544',
      lockType: 'PIN',
      lockValue: '4417',
      complaints: const ['Display broken'],
      estimatedPrice: 2600,
      rawMaterialCost: 1750,
      status: 'In Progress',
      technician: 'Suresh',
      receivedAt: today.subtract(const Duration(days: 2)),
      expectedCompletionAt: today.add(const Duration(hours: 17)),
      createdAt: today.subtract(const Duration(days: 2)),
    ),
    // Closed last month, and promised before that. Closed beats overdue: this
    // is history, not an alarm, which is the rule the list got wrong.
    ServiceOrder(
      id: 'so-3',
      orderNumber: 'SO-20260915-004',
      customerId: 'c-5',
      customerName: 'Anand M',
      customerPhone: '9988776655',
      brand: 'Apple',
      model: 'iPhone 12',
      imei: '353012104567895',
      complaints: const ['Battery draining'],
      estimatedPrice: 3200,
      rawMaterialCost: 2100,
      finalPrice: 3200,
      status: 'Completed',
      technician: 'Mani',
      checklist: {
        for (final e in checklistEntries(kDefaultPreDeliveryChecklist))
          e.key: true,
      },
      receivedAt: today.subtract(const Duration(days: 40)),
      expectedCompletionAt: today.subtract(const Duration(days: 37)),
      completedAt: today.subtract(const Duration(days: 36)),
      createdAt: today.subtract(const Duration(days: 40)),
    ),
    // Written by an older build with a status this one has never heard of. It
    // keeps that status and still shows, rather than vanishing from every tab.
    ServiceOrder.fromMap('so-4', {
      'orderNumber': 'SO-20261020-003',
      'customerName': 'Kavitha R',
      'customerPhone': '+91 90000 11111',
      'brand': 'Vivo',
      'model': 'T2x',
      'complaints': ['Software / hanging'],
      'status': 'Waiting For Spare',
      'estimatedPrice': '900',
      'receivedAt': today.subtract(const Duration(days: 4)).toIso8601String(),
      'expectedCompletionAt': today
          .add(const Duration(days: 1))
          .toIso8601String(),
    }),
  ];
}
