/// SERVICE ORDERS, OUT OF FIRESTORE
///
/// The same `ServiceRepository` the screens already talk to, backed by
/// `shops/{shopId}/service_orders`.
///
/// **An order number is minted once, off the counter.** On first save only,
/// and from `counters/service-YYYYMMDD` rather than from counting documents. A
/// reissued number is two job cards the shop cannot tell apart. An order that
/// already has one keeps it, whatever a form sends.
///
/// **Completion is not a write.** `setStatus` refuses `Completed` and an edit
/// carrying it keeps whatever the order actually is — the only way an order is
/// completed is [complete], which asks `canComplete` first. That is the
/// checklist gate, and it is the rule the shop's old app did not have: a phone
/// went back to a customer with the lock pattern still on it because somebody
/// picked a dropdown value.
///
/// **The checklist comes from the shop's settings.** Editing it there changes
/// what has to be ticked before the next phone goes back. The labels may have
/// changed since an order was taken in, so a save carries over the ticks that
/// still have an item and drops the ones that do not.
///
/// **Status and completion go through a transaction**, because both are rules
/// about what the record currently says — what a status may move to depends on
/// the status it is on now, and a second till moving the same order is exactly
/// the race an ordinary `set()` would lose.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/common/counters.dart';
import '../domain/common/money_months.dart';
import '../domain/common/phone.dart';
import '../domain/labels/label_entry.dart';
import '../domain/service/checklist.dart';
import '../domain/service/order_state.dart';
import '../domain/service/order_validation.dart';
import '../domain/service/raw_buy.dart';
import '../domain/service/repair_history.dart';
import '../domain/service/service_order.dart';
import '../domain/service/status_link.dart';
import 'bill_points.dart';
import 'customer_repository.dart';
import 'firestore_counter.dart';
import 'firestore_errors.dart';
import 'live_window.dart';
import 'offline_write.dart';
import 'firestore_paths.dart';
import 'service_repository.dart';
import 'settings_repository.dart';
import '../domain/sales/sale.dart' show Collection;

class FirestoreServiceStore extends ChangeNotifier
    implements ServiceRepository {
  FirestoreServiceStore({
    required this.scope,
    this.settings,
    this.customers,
    NumberCounter? counter,
    this.today,
  }) : _counter = counter ?? FirestoreCounter(scope: scope);

  /// This shop, and only this shop.
  final ShopScope scope;

  /// The checklist labels come from the shop's settings, so editing them there
  /// changes what has to be ticked before the next phone goes back.
  final SettingsRepository? settings;

  /// The customers' wallets: a job's own money earns points (flow review
  /// 39, bill_points.dart). Null: no points move.
  final CustomerRepository? customers;

  final NumberCounter _counter;

  /// The number being taken for a new job, by its id. Save pressed again
  /// after "Not confirmed" sends the same id while the first counter call
  /// may still be going: it waits for that number instead of taking a
  /// second one.
  final Map<String, Future<String>> _minting = {};

  /// Fixed in tests so an order number is predictable.
  final DateTime? today;

  List<ServiceOrder> _orders = const [];
  bool _loading = true;
  String? _error;
  bool _listening = false;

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
      settings?.settings.preDeliveryChecklist.values ??
      kDefaultPreDeliveryChecklist;

  @override
  Future<void> load() async {
    if (_listening) return;
    _listening = true;
    _loading = true;
    _error = null;
    notifyListeners();

    // Open jobs of any age, jobs handed back with money still owed of any
    // age, and anything touched in the last 90 days: the live window
    // (live_window.dart). Older closed jobs come on demand.
    final since = liveWindowStart(DateTime.now());
    _since = DateTime.now().subtract(kLiveWindow);
    _window = MergedListener(
      queries: [
        scope.serviceOrders.where(
          'status',
          whereNotIn: const ['Completed', 'Returned'],
        ),
        scope.serviceOrders.where(kBalanceDue, isGreaterThan: 0),
        scope.serviceOrders.where(
          'updatedAt',
          isGreaterThanOrEqualTo: since.iso,
        ),
        scope.serviceOrders.where(
          'updatedAt',
          isGreaterThanOrEqualTo: since.ts,
        ),
      ],
      onData: (docs) {
        // `fromMap` normalizes, which is what keeps an order written by an
        // older build — with a status this one has never heard of — showing
        // in the list rather than vanishing from every tab.
        _orders = [
          for (final doc in docs) ServiceOrder.fromMap(doc.id, doc.data()),
        ];
        _backfillBalances(docs);
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = describeFirestoreError(e, 'service orders');
        notifyListeners();
      },
    )..start();
  }

  MergedListener? _window;
  DateTime? _since;

  /// A job saved before the balance was stored, with money still owed,
  /// gets it written once — while it is still in the 90-day window — so the
  /// "still owed" query keeps it after that. Every such job is in the window
  /// when this build first opens (the shop's data is younger than 90 days).
  final Set<String> _backfilled = {};

  void _backfillBalances(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    for (final doc in docs) {
      final due = missingBalanceDue(doc.id, doc.data());
      if (due == null || !_backfilled.add(doc.id)) continue;
      // Only the one field: nothing else on the job changes. A phone that
      // cannot write it now tries again on its next start.
      unawaited(
        doc.reference.update({kBalanceDue: due}).catchError((Object _) {
          _backfilled.remove(doc.id);
        }),
      );
    }
  }

  @override
  DateTime? get liveSince => _since;

  @override
  Future<List<ServiceOrder>> fetchOlder({
    String? customerId,
    String? phone,
    String? number,
    String? imei,
  }) async {
    // A job's IMEI is kept as its digits (ServiceOrder.fromMap).
    final digits = (imei ?? '').replaceAll(RegExp(r'\D'), '');
    final queries = [
      if (customerId != null && customerId.isNotEmpty)
        scope.serviceOrders.where('customerId', isEqualTo: customerId),
      if (phone != null && phone.isNotEmpty)
        scope.serviceOrders.where(
          'customerPhone',
          isEqualTo: normalizePhone(phone),
        ),
      if (number != null && number.isNotEmpty)
        scope.serviceOrders.where('orderNumber', isEqualTo: number.trim()),
      if (digits.isNotEmpty)
        scope.serviceOrders.where('imei', isEqualTo: digits),
    ];
    final results = [for (final q in queries) (await q.get()).docs];
    return [
      for (final doc in merged(results))
        ServiceOrder.fromMap(doc.id, doc.data()),
    ];
  }

  @override
  Future<List<ServiceOrder>> fetchMoneyBetween(
    DateTime from,
    DateTime to,
  ) async => [
    for (final doc in await withMoneyBetween(scope.serviceOrders, from, to))
      ServiceOrder.fromMap(doc.id, doc.data()),
  ];

  @override
  Future<List<ServiceOrder>> fetchClosedBetween(
    DateTime from,
    DateTime to,
  ) async {
    final snap = await scope.serviceOrders
        .where('completedAt', isGreaterThanOrEqualTo: from.toIso8601String())
        .where('completedAt', isLessThanOrEqualTo: to.toIso8601String())
        .get();
    return [
      for (final doc in snap.docs) ServiceOrder.fromMap(doc.id, doc.data()),
    ];
  }

  @override
  Future<List<ServiceOrder>> fetchOutsideLabourJobs() async {
    final snap = await scope.serviceOrders
        .where('outsideLabourCost', isGreaterThan: 0)
        .get();
    // And jobs with an outside person picked but no amount typed yet.
    final picked = await scope.serviceOrders
        .where('outsideLabourBy', isGreaterThan: '')
        .get();
    final ids = <String>{};
    final found = [
      for (final doc in [...snap.docs, ...picked.docs])
        if (ids.add(doc.id)) ServiceOrder.fromMap(doc.id, doc.data()),
    ];
    // Kept, so a payment made from the Outside labour page on a job older
    // than the live list finds it (byId).
    for (final o in found) {
      if (!_orders.any((l) => l.id == o.id)) _fetched[o.id] = o;
    }
    return found;
  }

  @override
  Future<ServiceOrder> ensureStatusToken(String id) => _transact(
    id,
    (order) => {
      if (order.statusToken.isEmpty && !order.isShopStock)
        'statusToken': statusTokenFor(order, order),
    },
  );

  @override
  Future<List<ServiceOrder>> fetchRawMaterialJobs(String supplier) async {
    final snap = await scope.serviceOrders
        .where('rawMaterialSuppliers', arrayContains: rawSupplierKey(supplier))
        .get();
    return [
      for (final doc in snap.docs) ServiceOrder.fromMap(doc.id, doc.data()),
    ];
  }

  @override
  ServiceOrder? byId(String id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return _fetched[id];
  }

  /// Records outside the live list, fetched one at a time by [fetchById].
  final Map<String, ServiceOrder> _fetched = {};

  @override
  Future<ServiceOrder?> fetchById(String id) async {
    final known = byId(id);
    if (known != null) return known;
    final doc = await scope.serviceOrders.doc(id).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    final record = ServiceOrder.fromMap(id, data);
    _fetched[id] = record;
    notifyListeners();
    return record;
  }

  @override
  Future<ServiceOrder> save(ServiceOrder order, {ServiceOrder? opened}) async {
    if (opened != null) {
      return _transact(order.id, (current) {
        final edit = repairEdit(
          opened: opened,
          edited: order.copyWith(
            customerPhone: normalizePhone(order.customerPhone),
          ),
          current: current,
        );
        // The list from settings may have changed since this order was
        // taken in: carry the ticks that still have an item.
        final ticks = carryOver(_checklist, current.checklist);
        final updates = {
          ...edit.set,
          for (final key in edit.cleared) key: FieldValue.delete(),
          if (!mapEquals(ticks, current.checklist)) 'checklist': ticks,
        };
        if (updates.isEmpty) return const {};
        return {...updates, 'updatedAt': DateTime.now().toIso8601String()};
      });
    }
    final ref = scope.serviceOrders.doc(order.id);
    ServiceOrder? existing;
    try {
      final snapshot = await ref.get();
      existing = snapshot.exists
          ? ServiceOrder.fromMap(order.id, snapshot.data()!)
          : null;
    } on FirebaseException catch (e) {
      // Offline, a job this phone has never seen cannot be read from the
      // server or the local copy — which is exactly a new job. Anything
      // other than "offline" is a real failure.
      if (e.code != 'unavailable') rethrow;
      existing = byId(order.id);
    }

    // Minted once, before the write, because a counter is a transaction of
    // its own and an order number has to be the same on every later save.
    var number = existing?.orderNumber ?? order.orderNumber;
    if (number.isEmpty) number = await _numberFor(order.id);

    var stored = order.copyWith(
      orderNumber: number,
      customerPhone: normalizePhone(order.customerPhone),
      // Completion is not a write. See the class note. Nor is 'Returned',
      // unless it already was: that is markReturned's.
      status:
          order.status == 'Completed' ||
              (order.status == 'Returned' && existing?.status != 'Returned')
          ? (existing?.status ?? 'Received')
          : order.status,
      // The list from settings may have changed since this order was taken
      // in: carry the ticks that still have an item.
      checklist: carryOver(_checklist, order.checklist),
      updatedAt: DateTime.now(),
      statusToken: statusTokenFor(existing, order),
    );
    stored = withHistory(existing, stored, DateTime.now());
    // Money given back that takes points off the wallet waits for internet
    // (flow review 39).
    if (existing != null && ShopOnline.isOffline) {
      final why = _pointsOffline(existing, stored);
      if (why != null) throw NeedsInternet(why);
    }

    if (existing == null) {
      await localWrite(ref.set(stored.toMap()));
    } else {
      // Merged, so a field this build does not know about is not wiped by an
      // edit to the complaint list.
      await localWrite(ref.set(stored.toMap(), SetOptions(merge: true)));
    }
    _points(existing, stored);
    return stored;
  }

  /// A new job's number, taken once per job id (see [_minting]). A failed
  /// try is forgotten, so the next Save asks again.
  Future<String> _numberFor(String id) {
    final pending = _minting[id];
    if (pending != null) return pending;
    final minted = _mintNumber();
    _minting[id] = minted;
    minted.then<void>(
      (_) {},
      onError: (Object _) {
        _minting.remove(id);
      },
    );
    return minted;
  }

  Future<String> _mintNumber() async {
    final day = _now;
    try {
      final sequence = await _counter.next(dailyCounterKey('service', day));
      return serviceOrderNumber(day, sequence);
    } on FirebaseException catch (e) {
      // The counter is a transaction and cannot run offline. Take the job
      // in anyway, with a number that cannot clash with a counted one.
      if (e.code != 'unavailable') rethrow;
      return offlineServiceOrderNumber(DateTime.now());
    }
  }

  @override
  Future<ServiceOrder> setStatus(
    String id,
    String status, {
    required bool isAdmin,
  }) {
    // Refused before the transaction opens: this one does not depend on what
    // the record says.
    if (status == 'Completed') {
      throw const StatusNotAllowed('Completed', becauseCompletion: true);
    }
    // Returned has its own door too (markReturned): it asks why, and gives
    // the advance back or keeps it as the fee.
    if (status == 'Returned') throw const StatusNotAllowed('Returned');
    return _transact(id, (order) {
      // Closed on another phone since this page opened (R-105).
      refuseIfClosed(order);
      // What a status may move to depends on the status it is on NOW, which
      // is why this is read inside the transaction.
      if (!statusOptionsFor(order.status, isAdmin: isAdmin).contains(status)) {
        throw StatusNotAllowed(status);
      }
      return {'status': status, 'updatedAt': DateTime.now().toIso8601String()};
    });
  }

  @override
  Future<ServiceOrder> setCheck(
    String id,
    String key, {
    required bool ticked,
  }) => setChecks(id, {key: ticked});

  @override
  Future<ServiceOrder> setChecks(String id, Map<String, bool> ticks) {
    return _transact(
      id,
      (order) => {
        // Each key by its own path, so two staff ticking two different items
        // do not overwrite each other's tick.
        for (final t in ticks.entries) 'checklist.${t.key}': t.value,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  @override
  Future<ServiceOrder> setFinalPrice(String id, num price, {String note = ''}) {
    checkChargeable(price);
    return _transact(id, (order) {
      // A closed job's charge is settled (R-105).
      refuseIfClosed(order);
      return {
        'finalPrice': price,
        'priceNote': price == order.estimatedPrice ? '' : note.trim(),
        'updatedAt': DateTime.now().toIso8601String(),
      };
    });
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
  }) {
    if (rawMaterial != null) checkCost(rawMaterial);
    if (outsideLabour != null) checkCost(outsideLabour);
    return _transact(id, (order) {
      // Against what has been paid as it stands in Firestore.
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
      return {
        // Left out when null: the job keeps the cost it has now.
        'rawMaterialCost': ?raw.cost,
        if (raw.from != null) ...rawBuysMap(raw.from!),
        'outsideLabourCost': ?outsideLabour,
        // "No cost" on purpose goes with its cost (flow review 16).
        if (raw.cost != null) 'rawCostNone': raw.cost == 0 && rawNone,
        if (outsideLabour != null)
          'outsideCostNone': outsideLabour == 0 && outsideNone,
        if (outsideBy != null) 'outsideLabourBy': outsideBy.trim(),
        'updatedAt': DateTime.now().toIso8601String(),
      };
    });
  }

  @override
  Future<ServiceOrder> payOutsideLabour(
    String id, {
    required num amount,
    String method = 'Cash',
    String note = '',
  }) {
    return _transact(id, (order) {
      // Checked against what is owed as it stands in Firestore, so two phones
      // paying the same person cannot pay twice.
      final problem = outsideLabourPaymentProblem(order, amount);
      if (problem != null) throw problem;
      return {
        'outsideLabourPayments': [
          for (final p in order.outsideLabourPayments) p.toMap(),
          Collection(
            amount: amount,
            method: method,
            at: DateTime.now(),
            note: note,
          ).toMap(),
        ],
        'updatedAt': DateTime.now().toIso8601String(),
      };
    }, onlineOnly: (before, after) => clearsOutsideLabour(before, after));
  }

  @override
  Future<ServiceOrder> removePart(String id, PartUse part) {
    return _transact(id, (order) {
      // Closed since the page opened: the part stays on it (R-105).
      refuseIfClosed(order);
      // Found by what it is, in the list as it is now: taken off on another
      // phone already, it is refused, so the caller puts no stock back
      // (R-110).
      final index = partIndexIn(order.partsUsed, part);
      if (index < 0) throw kPartNotOnJob;
      final left = [...order.partsUsed]..removeAt(index);
      return {
        'partsUsed': [for (final p in left) p.toMap()],
        'updatedAt': DateTime.now().toIso8601String(),
      };
    });
  }

  @override
  Future<ServiceOrder> addPart(String id, PartUse part) {
    return _transact(id, (order) {
      // Closed since the page opened: the caller puts the part back on the
      // shelf (R-105).
      refuseIfClosed(order);
      return {
        // The whole list, read inside the transaction: an arrayUnion would
        // merge two identical batteries fitted the same second into one.
        'partsUsed': [for (final p in order.partsUsed) p.toMap(), part.toMap()],
        'updatedAt': DateTime.now().toIso8601String(),
      };
    });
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
    if (finalPrice != null) checkChargeable(finalPrice);
    // Handed back on a bill: the bill took the money.
    final billed = saleId.isNotEmpty;
    final ref = scope.serviceOrders.doc(id);
    // The job before and after the hand-over, for its points (flow review
    // 39): set by the last run of [handOver] that writes.
    ServiceOrder? pointsBefore;
    ServiceOrder? pointsAfter;
    // What the hand-over writes to the job stored as [data]; null updates
    // when the gate refuses. [closing] is true when money taken now clears
    // what is owed, which must wait for internet (offline_write.dart).
    (CompletionCheck, Map<String, Object?>?, bool) handOver(
      Map<String, Object?> data,
    ) {
      // The price goes on with the hand-over, in the same write as the
      // discount, not before it.
      final stored = ServiceOrder.fromMap(id, data);
      final order = finalPrice == null
          ? stored
          : stored.copyWith(finalPrice: finalPrice);
      // The gate. Asked of the record as it stands in Firestore, not as this
      // device last saw it — a tick cleared on the other till has to count.
      // On a bill the checks were ticked before the bill was made; the
      // bill is already finished, so the phone goes back with it.
      final check = canComplete(
        order,
        checklistItems: billed ? const [] : _checklist,
      );
      if (!check.allowed) return (check, null, false);

      final now = DateTime.now();
      // Judged on the record as it stands now: what is owed, and so what may
      // be left due.
      final first = order.completedAt == null;
      final back = changeOnBillOrHandover(
        order,
        billed: billed,
        changeBack: changeBack,
      );
      final ({num paidNow, num creditLeft}) split = billed
          ? (paidNow: 0, creditLeft: 0)
          : handOverSplit(order, paidNow, wallet: first ? walletUsed : 0);
      // Paid in two ways: one payment per part, kept as its bigger part.
      final parts = !billed && method == 'Split'
          ? pickupSplitParts(paidNow: split.paidNow, cash: splitCash, at: now)
          : const <Collection>[];
      final kept = pickupKeptMethod(parts, method);
      final handedBack = withHistory(
        order,
        order.copyWith(
          status: 'Completed',
          pickupPayment: order.completedAt == null && split.paidNow > 0
              ? Collection(amount: split.paidNow, method: kept, at: now)
              : order.pickupPayment,
          pickupParts: order.completedAt == null && split.paidNow > 0
              ? parts
              : order.pickupParts,
        ),
        now,
      );
      final updates = <String, Object?>{
        'history': [for (final e in handedBack.history) e.toMap()],
        'status': 'Completed',
        'finalPrice': ?finalPrice,
        // Kept, so an order completed twice shows the first time it went out.
        'completedAt': (order.completedAt ?? now).toIso8601String(),
        // The policy as it stands when the phone goes out, once.
        if (order.completedAt == null)
          'warrantyDays': settings?.settings.repairWarrantyDays ?? 0,
        // What was paid at pickup, how and when — once.
        if (order.completedAt == null && split.paidNow > 0)
          'pickupPayment': Collection(
            amount: split.paidNow,
            method: kept,
            at: now,
          ).toMap(),
        if (order.completedAt == null && parts.isNotEmpty)
          'pickupParts': [for (final p in parts) p.toMap()],
        // Paid by card: the charge on what was paid now (owner,
        // 2026-12-22). Written on every first hand-over, 0 too.
        if (first)
          ...() {
            final charge = handOverCardCharge(
              kept,
              split.paidNow,
              cardChargePct,
            );
            return {
              'cardCharge': charge,
              'cardKind': charge > 0 ? cardKind : '',
              'cardChargePct': charge > 0 ? cardChargePct : 0,
            };
          }(),
        // Part left unpaid: owed on their account until collected.
        if (order.completedAt == null && split.creditLeft > 0)
          'creditLeft': split.creditLeft,
        // The bill it went out on, which holds its money.
        if (billed) ...{'saleId': saleId, 'saleNumber': saleNumber},
        // Taken from the customer's wallet, and the discount: once.
        if (first && !billed && walletUsed > 0) 'walletUsed': walletUsed,
        if (first && discount > 0) ...{
          'discount': discount,
          'discountReason': discountReason.trim(),
          'discountBy': discountBy,
        },
        // An advance more than the charge: the difference went back. On a
        // bill, only what the bill did not take (flow review 38).
        if (order.completedAt == null && back > 0)
          'payments': [
            for (final p in withPayment(
              order,
              Collection(
                amount: -back,
                method: changeMethod ?? order.advanceMethod,
                at: now,
              ),
            ))
              p.toMap(),
          ],
        'updatedAt': now.toIso8601String(),
      };
      // So Reports for a month finds the job by the money it moved then,
      // and the live list by what is left owed on it.
      final after = ServiceOrder.fromMap(id, {...data, ...updates});
      updates[kMoneyMonths] = after.moneyMonths;
      updates[kBalanceDue] = repairBalanceDue(after);
      pointsBefore = stored;
      pointsAfter = after;
      final closing =
          !billed &&
          handOverClears(order, paidNow, wallet: first ? walletUsed : 0);
      return (check, updates, closing);
    }

    final done = await onlineOrOffline(
      online: () =>
          scope.firestore.runTransaction<CompletionCheck>((transaction) async {
            final snapshot = await transaction.get(ref);
            if (!snapshot.exists) throw NoSuchOrder(id);
            final (check, updates, _) = handOver(snapshot.data()!);
            if (updates != null) transaction.update(ref, updates);
            return check;
          }),
      offline: () async {
        final data = await cachedData(ref);
        if (data == null) throw const NeedsInternet(kErrNoInternet);
        final (check, updates, closing) = handOver(data);
        if (updates == null) return check;
        // Money from the wallet is refused offline before this is reached
        // (the wallet move comes first on the hand-over page).
        if (closing) throw const NeedsInternet(kNeedsInternetClosingPayment);
        // Change given back takes its points back (flow review 39).
        final why = _pointsOffline(pointsBefore, pointsAfter);
        if (why != null) throw NeedsInternet(why);
        await writeOffline(ref, data, updates);
        return check;
      },
    );
    final from = pointsBefore;
    final to = pointsAfter;
    if (done.allowed && from != null && to != null) _points(from, to);
    return done;
  }

  @override
  Future<ServiceOrder> collectDue(
    String id, {
    required num amount,
    String method = 'Cash',
    String cardKind = '',
    num cardChargePct = 0,
    String note = '',
  }) {
    return _transact(id, (order) {
      // Checked against the balance as it stands in Firestore, so two tills
      // collecting the same due cannot take it twice.
      final problem = dueCollectionProblem(order, amount);
      if (problem != null) throw problem;
      return {
        'duePayments': [
          for (final p in order.duePayments) p.toMap(),
          Collection.taken(
            amount: amount,
            method: method,
            at: DateTime.now(),
            cardKind: cardKind,
            cardChargePct: cardChargePct,
            note: note,
          ).toMap(),
        ],
        'updatedAt': DateTime.now().toIso8601String(),
      };
    }, onlineOnly: (before, after) => clearsRepairDue(before, after));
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
    final ref = scope.serviceOrders.doc(id);
    final now = DateTime.now();
    // Checked against the job as it stands in Firestore: a job handed back
    // on another phone meanwhile takes no advance.
    Map<String, Object?> change(ServiceOrder order) {
      final problem = advanceProblem(order, amount);
      if (problem != null) throw problem;
      final taken = withAdvance(
        order,
        amount,
        method,
        now,
        cardKind: cardKind,
        cardChargePct: cardChargePct,
        note: note,
      );
      return {
        'advancePaid': taken.advancePaid,
        'advanceMethod': taken.advanceMethod,
        'payments': [for (final p in taken.payments) p.toMap()],
        'updatedAt': now.toIso8601String(),
      };
    }

    // The job as it was, for its points (flow review 39).
    ServiceOrder? before;
    final added = await onlineOrOffline(
      online: () =>
          scope.firestore.runTransaction<ServiceOrder>((transaction) async {
            final snapshot = await transaction.get(ref);
            if (!snapshot.exists) throw NoSuchOrder(id);
            before = ServiceOrder.fromMap(id, snapshot.data()!);
            final (updates, after) = _changeOf(id, snapshot.data()!, change);
            transaction.update(ref, updates);
            return after;
          }),
      // Without internet, as _transact does, except the advance itself is
      // added on rather than written: two phones each taking an advance
      // offline both count, as both their payments are kept.
      offline: () async {
        final data = await cachedData(ref);
        if (data == null) throw const NeedsInternet(kErrNoInternet);
        before = ServiceOrder.fromMap(id, data);
        final (updates, after) = _changeOf(id, data, change);
        await localWrite(
          ref.update({
            ...offlineUpdates(data, updates),
            'advancePaid': FieldValue.increment(amount),
          }),
        );
        return after;
      },
    );
    final was = before;
    if (was != null) _points(was, added);
    return added;
  }

  @override
  Future<void> reopenFromBill(String id, {required String saleId}) async {
    if (saleId.isEmpty) return;
    await _transact(id, (order) {
      // Only while it is still on that bill.
      if (order.saleId != saleId) return const {};
      return {
        'status': kReadyStatus,
        'completedAt': null,
        'saleId': '',
        'saleNumber': '',
        // The bill's discount went with the bill: the job is back at its
        // price before it (flow review 17), so a new bill starts full.
        ...reopenedPriceUpdates(order),
        'updatedAt': DateTime.now().toIso8601String(),
      };
    });
  }

  @override
  Future<ServiceOrder> markReturned(
    String id, {
    required String reason,
    bool refundAdvance = true,
    bool refundCardCharge = true,
    String? refundMethod,
  }) {
    if (reason.trim().isEmpty) {
      throw 'Say why it is going back unrepaired';
    }
    return _transact(id, (order) {
      // Returned twice gave the advance back twice (R-105).
      refuseIfClosed(order);
      final now = DateTime.now();
      final advance = order.advancePaid;
      return {
        'status': 'Returned',
        'complaintNotes': [
          order.complaintNotes,
          'Returned: ${reason.trim()}',
        ].where((p) => p.isNotEmpty).join('\n'),
        'completedAt': (order.completedAt ?? now).toIso8601String(),
        // The advance: given back today, or kept as what was charged.
        if (advance > 0 && refundAdvance)
          'payments': [
            for (final p in [
              ...advanceLedger(order),
              ...advanceGoesBack(
                order,
                refundMethod ?? kSameWay,
                now,
                withCardCharge: refundCardCharge,
              ),
            ])
              p.toMap(),
          ],
        // What it earned: the advance kept as the fee, or nothing. A charge
        // set before it went back is not what was charged.
        'finalPrice': advance > 0 && !refundAdvance ? advance : null,
        'updatedAt': now.toIso8601String(),
      };
    });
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
      // What the customer was quoted — a sticker on a phone on the bench is
      // read by whoever picks it up next.
      kLabelPrice: order.finalPrice ?? order.estimatedPrice,
      kLabelStatus: order.status,
    };
  }

  /// Read, decide, write — as one step.
  ///
  /// [change] is given the order as it currently stands in Firestore and
  /// returns the fields to write. Dotted keys are field paths, so one tick is
  /// written without sending the whole checklist back.
  ///
  /// Without internet the same [change] runs on this phone's own copy and is
  /// written to be sent later (offline_write.dart). [onlineOnly] names what
  /// must still wait for internet: given the order and what the change would
  /// make it, it returns the reason, or null when the change may be made
  /// offline.
  Future<ServiceOrder> _transact(
    String id,
    Map<String, Object?> Function(ServiceOrder current) change, {
    String? Function(ServiceOrder before, ServiceOrder after)? onlineOnly,
  }) async {
    final ref = scope.serviceOrders.doc(id);
    // The job as it was, for its points (flow review 39).
    ServiceOrder? was;
    final done = await onlineOrOffline(
      online: () =>
          scope.firestore.runTransaction<ServiceOrder>((transaction) async {
            final snapshot = await transaction.get(ref);
            if (!snapshot.exists) throw NoSuchOrder(id);
            was = ServiceOrder.fromMap(id, snapshot.data()!);
            final (updates, after) = _changeOf(id, snapshot.data()!, change);
            if (updates.isEmpty) return after;
            transaction.update(ref, updates);
            return after;
          }),
      offline: () async {
        final data = await cachedData(ref);
        if (data == null) throw const NeedsInternet(kErrNoInternet);
        final before = ServiceOrder.fromMap(id, data);
        was = before;
        final (updates, after) = _changeOf(id, data, change);
        if (updates.isEmpty) return after;
        // Money given back that takes points off the wallet waits for
        // internet too, as a cancelled bill's points do (flow review 39).
        final why =
            onlineOnly?.call(before, after) ?? _pointsOffline(before, after);
        if (why != null) throw NeedsInternet(why);
        await writeOffline(ref, data, updates);
        return after;
      },
    );
    final from = was;
    if (from != null) _points(from, done);
    return done;
  }

  /// Points one wallet move at a time, in the order the money moved on
  /// this phone, so a later sum is never written before an earlier one.
  Future<void> _pointsQueue = Future<void>.value();

  /// The job's money moved ([before] null: a new job): its wallet points
  /// follow (bill_points.dart), after the write and with nothing waiting on
  /// them, as a bill's points are given. Points that cannot be written are
  /// no reason to fail the payment; the next money on the job tries again.
  void _points(ServiceOrder? before, ServiceOrder after) {
    final book = customers;
    if (book == null) return;
    final rules = settings?.settings;
    final was = before == null
        ? (earned: 0, back: 0)
        : repairPoints(rules, before);
    if (was == repairPoints(rules, after)) return;
    _pointsQueue = _pointsQueue
        .then(
          (_) =>
              giveRepairPoints(customers: book, settings: rules, order: after),
        )
        .then<void>((_) {}, onError: (Object _) {});
  }

  /// Without internet: the reason to wait when going from [before] to
  /// [after] takes points off the customer's wallet, or null.
  String? _pointsOffline(ServiceOrder? before, ServiceOrder? after) =>
      before == null || after == null
      ? null
      : repairPointsNeedInternet(settings?.settings, before, after);

  /// What [change] writes to the order stored as [data], with what follows
  /// from it (the months Reports finds it by, what is still owed, the
  /// history line), and the order as it will stand.
  (Map<String, Object?>, ServiceOrder) _changeOf(
    String id,
    Map<String, Object?> data,
    Map<String, Object?> Function(ServiceOrder current) change,
  ) {
    final current = ServiceOrder.fromMap(id, data);
    final updates = {...change(current)};
    if (updates.isEmpty) return (updates, current);

    // Read back from what is written, so the caller gets what landed rather
    // than what it hoped for. Dotted keys are applied by hand, since the
    // stored map is nested.
    final merged = _apply(data, updates);
    // A change to the job's money (an advance, a payment, a refund) moves
    // the months Reports finds it by.
    final months = ServiceOrder.fromMap(id, merged).moneyMonths;
    if (!listEquals([...?(data[kMoneyMonths] as List?)], months)) {
      updates[kMoneyMonths] = months;
      merged[kMoneyMonths] = months;
    }
    // And what is still owed, which the live list asks for.
    final due = repairBalanceDue(ServiceOrder.fromMap(id, merged));
    if (data[kBalanceDue] != due) {
      updates[kBalanceDue] = due;
      merged[kBalanceDue] = due;
    }
    // Who did it and when, in the same write.
    final logged = withHistory(
      current,
      ServiceOrder.fromMap(id, merged),
      DateTime.now(),
    );
    if (logged.history.length != current.history.length) {
      final history = [for (final e in logged.history) e.toMap()];
      updates['history'] = history;
      merged['history'] = history;
    }
    return (updates, ServiceOrder.fromMap(id, merged));
  }

  static Map<String, Object?> _apply(
    Map<String, Object?> data,
    Map<String, Object?> updates,
  ) {
    final merged = {...data};
    for (final entry in updates.entries) {
      final dot = entry.key.indexOf('.');
      if (entry.value is FieldValue) {
        // Taken off the record (an edit that emptied it).
        merged.remove(entry.key);
        continue;
      }
      if (dot < 0) {
        merged[entry.key] = entry.value;
        continue;
      }
      final parent = entry.key.substring(0, dot);
      final child = entry.key.substring(dot + 1);
      merged[parent] = {
        ...?(merged[parent] as Map?)?.cast<String, Object?>(),
        child: entry.value,
      };
    }
    return merged;
  }

  @override
  void dispose() {
    _window?.cancel();
    super.dispose();
  }
}

/// What a job saved before `balanceDue` was stored still needs written, so
/// the live window's "still owed" query finds it once it is older than 90
/// days. Null when there is nothing to write.
num? missingBalanceDue(String id, Map<String, dynamic> data) {
  if (data.containsKey(kBalanceDue)) return null;
  final due = repairBalanceDue(ServiceOrder.fromMap(id, data));
  return due > 0 ? due : null;
}

/// Why collecting this payment must wait for internet: it clears what the
/// customer owes on the job (the owner's choice, offline_write.dart). Null
/// when part of it is still owed afterwards, or nothing was owed.
String? clearsRepairDue(ServiceOrder before, ServiceOrder after) =>
    repairBalanceDue(before) > 0 && repairBalanceDue(after) <= 0
    ? kNeedsInternetClosingPayment
    : null;

/// Why paying outside labour must wait for internet: it settles what they
/// are owed on the job.
String? clearsOutsideLabour(ServiceOrder before, ServiceOrder after) =>
    before.outsideLabourOwed > 0 && after.outsideLabourOwed <= 0
    ? kNeedsInternetClosingPayment
    : null;
