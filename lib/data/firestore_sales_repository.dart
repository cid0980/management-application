/// SALES, OUT OF FIRESTORE
///
/// The same `SalesRepository` the screens already talk to, backed by
/// `shops/{shopId}/sales`. The order of the work in [completeSale] is the
/// whole file, and it is the same order the in-memory store does it in:
///
///   1. check every stock line, writing nothing,
///   2. take the wallet part, which can also refuse,
///   3. move the stock,
///   4. and only then does the bill become a sale and get its number.
///
/// **Stock moves only when a sale is completed.** A bill being built moves
/// nothing: the shop's old app took the handset off the shelf as soon as it
/// was added to a bill, so an abandoned bill hid a phone that was sitting in
/// the cabinet.
///
/// **An invoice number is minted last, off the counter.** An abandoned bill
/// must not burn a number out of the day's sequence, and a number handed out
/// twice is two bills the shop cannot tell apart.
///
/// **The writes to stock, products and the wallet go through those
/// repositories**, which is why this one holds them rather than a screen
/// wiring the four together. Each of those writes is a transaction of its own
/// — "sold always wins", "never below zero", "a wallet move below zero is
/// refused" — so a race on any one of them is settled where that rule lives.
///
/// Firestore has no transaction across all four, and this does not pretend to:
/// the checks in step 1 are what keep the ordinary case honest, and a line
/// that becomes unavailable in the half-second after it was checked is
/// refused by the stock repository itself rather than quietly oversold.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/common/money_months.dart';
import '../domain/common/money.dart';
import '../domain/common/counters.dart';
import '../domain/common/phone.dart';
import '../domain/customers/wallet.dart';
import '../domain/labels/label_entry.dart';
import '../domain/sales/due_payments.dart';
import '../domain/sales/exchange.dart';
import '../domain/sales/sale.dart';
import '../domain/sales/repair_line.dart';
import '../domain/sales/sale_item.dart';
import '../domain/service/service_order.dart';
import 'customer_repository.dart';
import 'firestore_counter.dart';
import 'firestore_errors.dart';
import 'offline_write.dart';
import 'live_window.dart';
import 'firestore_paths.dart';
import 'half_done_bill.dart';
import 'product_repository.dart';
import 'sales_repository.dart';
import 'second_hand_repository.dart';

class FirestoreSalesStore extends ChangeNotifier implements SalesRepository {
  FirestoreSalesStore({
    required this.scope,
    required this.stock,
    required this.products,
    required this.customers,
    NumberCounter? counter,
    this.today,
  }) : _counter = counter ?? FirestoreCounter(scope: scope);

  /// This shop, and only this shop.
  final ShopScope scope;

  /// Completing a bill writes to stock, so the sales store holds the stock
  /// store rather than a screen wiring the two together — a screen that forgot
  /// one of the writes is exactly the bug this shape prevents.
  final SecondHandRepository stock;

  /// And to new-goods stock, for the product lines on the bill.
  final ProductRepository products;

  /// And to the wallet, for the part of the payment that came out of it.
  final CustomerRepository customers;

  final NumberCounter _counter;

  /// Fixed in tests so an invoice number is predictable.
  final DateTime? today;

  List<Sale> _sales = const [];
  bool _loading = true;
  String? _error;
  bool _listening = false;

  DateTime get _now => today ?? DateTime.now();

  @override
  List<Sale> get sales => List.unmodifiable(_sales);

  @override
  bool get loading => _loading;

  @override
  String? get error => _error;

  @override
  Future<void> load() async {
    if (_listening) return;
    _listening = true;
    _loading = true;
    _error = null;
    notifyListeners();

    // Drafts and bills still owed, of any age, and anything touched in the
    // last 90 days: the live window (live_window.dart). Due Payments reads
    // every bill with a balance, so those are always in.
    final since = liveWindowStart(DateTime.now());
    _since = DateTime.now().subtract(kLiveWindow);
    _window = MergedListener(
      queries: [
        scope.sales.where('status', isEqualTo: SaleStatus.draft.name),
        scope.sales.where('balanceDue', isGreaterThan: 0),
        // Finance companies' shares not yet received, of any age (#3).
        scope.sales.where('financeOpen', isEqualTo: true),
        scope.sales.where('updatedAt', isGreaterThanOrEqualTo: since.iso),
        scope.sales.where('updatedAt', isGreaterThanOrEqualTo: since.ts),
      ],
      onData: (docs) {
        _sales = [for (final doc in docs) Sale.fromMap(doc.id, doc.data())];
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _loading = false;
        _error = describeFirestoreError(e, 'sales');
        notifyListeners();
      },
    )..start();
  }

  MergedListener? _window;
  DateTime? _since;

  @override
  DateTime? get liveSince => _since;

  @override
  Future<List<Sale>> fetchOlder({
    String? customerId,
    String? phone,
    String? number,
  }) async {
    final queries = [
      if (customerId != null && customerId.isNotEmpty)
        scope.sales.where('customerId', isEqualTo: customerId),
      if (phone != null && phone.isNotEmpty)
        scope.sales.where('customerPhone', isEqualTo: normalizePhone(phone)),
      if (number != null && number.isNotEmpty)
        scope.sales.where('invoiceNumber', isEqualTo: number.trim()),
    ];
    final results = [for (final q in queries) (await q.get()).docs];
    return [
      for (final doc in merged(results)) Sale.fromMap(doc.id, doc.data()),
    ];
  }

  @override
  Future<List<Sale>> fetchMoneyBetween(DateTime from, DateTime to) async => [
    for (final doc in await withMoneyBetween(scope.sales, from, to))
      Sale.fromMap(doc.id, doc.data()),
  ];

  @override
  Future<List<Sale>> fetchCompletedBetween(DateTime from, DateTime to) async {
    final snap = await scope.sales
        .where('completedAt', isGreaterThanOrEqualTo: from.toIso8601String())
        .where('completedAt', isLessThanOrEqualTo: to.toIso8601String())
        .get();
    return [for (final doc in snap.docs) Sale.fromMap(doc.id, doc.data())];
  }

  @override
  Sale? byId(String id) {
    for (final sale in _sales) {
      if (sale.id == id) return sale;
    }
    return _fetched[id];
  }

  /// Records outside the live list, fetched one at a time by [fetchById].
  final Map<String, Sale> _fetched = {};

  @override
  Future<Sale?> fetchById(String id) async {
    final known = byId(id);
    if (known != null) return known;
    final doc = await scope.sales.doc(id).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    final record = Sale.fromMap(id, data);
    _fetched[id] = record;
    notifyListeners();
    return record;
  }

  @override
  Future<Sale> saveDraft(Sale sale) async {
    final existing = await _known(sale.id);
    // Finished already, here or on another phone: a draft of it saved late
    // must not undo that (B-5).
    if (existing != null && existing.status != SaleStatus.draft) {
      return existing;
    }
    final stored = sale.copyWith(
      customerPhone: normalizePhone(sale.customerPhone),
      // A draft moves nothing, so it cannot be saved as completed.
      status: existing?.status == SaleStatus.completed
          ? SaleStatus.completed
          : SaleStatus.draft,
      // And it has no invoice number: an abandoned bill must not burn one out
      // of the day's sequence.
      invoiceNumber: existing?.invoiceNumber ?? '',
      updatedAt: DateTime.now(),
    );
    await _write(stored, isNew: existing == null);
    return stored;
  }

  /// Bills whose wallet part was taken, and from whom, until they are
  /// complete: a bill changed after a failed try gives it back.
  final Map<String, String> _walletTaken = {};

  /// The same for the phones and products such a try took off the shelf.
  final Map<String, ({Set<String> phones, Set<String> products})> _stockTaken =
      {};

  /// What a Complete of [sale] that stopped half way took, put back.
  Future<void> _giveBack(Sale sale) async {
    final took = _stockTaken[sale.id];
    await giveBackHalfDone(
      sale,
      stock: stock,
      products: products,
      customers: customers,
      phones: took?.phones ?? const {},
      pieces: took?.products ?? const {},
      walletOf: _walletTaken[sale.id],
    );
    _stockTaken.remove(sale.id);
    _walletTaken.remove(sale.id);
  }

  @override
  Future<SaleCompletion> completeSale(Sale sale) async {
    // Read from Firestore rather than from the cache: completing twice would
    // take the stock down twice, and the other till may have completed this
    // bill a moment ago.
    final existing = await _stored(sale.id);
    if (existing != null && existing.completed) {
      return SaleCompletion.done(existing);
    }
    if (existing != null && existing.cancelled) {
      throw Sale.kCancelledElsewhere;
    }

    // What each product piece cost the shop, kept on its line (S12).
    sale = withLineCosts(sale, products);

    // 1. Check every stock line BEFORE writing anything.
    final unavailable = <UnavailableLine>[];
    final wanted = productQuantities(sale);
    for (final line in repeatedHandsets(sale)) {
      unavailable.add(UnavailableLine(line, 'on this bill twice'));
    }
    // A repair line is checked like a phone line (flow review #5): the job
    // read fresh, and refused when it was handed back or is on another
    // bill. A bill that waited for the internet is checked here too.
    for (final line in sale.repairLines) {
      final id = line.recordId ?? '';
      final data = id.isEmpty
          ? null
          : (await scope.serviceOrders.doc(id).get()).data();
      final problem = repairLineProblem(
        data == null ? null : ServiceOrder.fromMap(id, data),
        sale.id,
      );
      if (problem != null) unavailable.add(UnavailableLine(line, problem));
    }
    for (final line in sale.stockLines) {
      switch (line.source) {
        case LineSource.secondHand:
          final device = stock.byId(line.recordId ?? '');
          if (device == null) {
            unavailable.add(
              const UnavailableLine(
                SaleItem(description: 'A handset on this bill', unitPrice: 0),
                'the record is gone',
              ),
            );
          } else if (!device.isSellable &&
              // Marked sold by this very bill, which then stopped half way.
              !(device.isSold && device.saleId == sale.id)) {
            unavailable.add(
              UnavailableLine(
                line,
                device.isSold
                    ? 'already sold'
                    : device.needsPrice && !device.isBeingRepaired
                    ? 'no selling price yet'
                    : 'on the bench, not ready to sell',
              ),
            );
          }

        case LineSource.product:
          // Checked against the count, not a status: a product is a number,
          // and the useful answer names it.
          final product = products.byId(line.recordId ?? '');
          if (product == null) {
            unavailable.add(UnavailableLine(line, 'the product is gone'));
          } else if (product.stockCount <
              (wanted[line.recordId ?? ''] ?? line.effectiveQuantity) -
                  await products.soldOn(product.id, sale.id)) {
            // The whole bill's quantity of it, every line together.
            unavailable.add(
              UnavailableLine(
                line,
                'only ${product.stockCount} left, '
                '${wanted[line.recordId ?? '']} on the bill',
              ),
            );
          }

        case LineSource.manual:
        case LineSource.repair:
          break;
      }
    }
    // The old phone given in exchange can still pay (exchange.dart).
    final oldPhone = sale.exchange;
    if (oldPhone != null) {
      final why = exchangeProblem(sale, stock.byId(oldPhone.phoneId));
      if (why != null) {
        unavailable.add(
          UnavailableLine(
            SaleItem(description: oldPhone.title, unitPrice: 0),
            why,
          ),
        );
      }
    }
    if (unavailable.isNotEmpty) {
      return SaleCompletion.unavailable(unavailable);
    }

    // What a try that stopped half way took for a line no longer on the
    // bill goes back.
    final took = _stockTaken[sale.id];
    if (took != null) {
      final phones = {
        for (final line in sale.stockLines)
          if (line.source == LineSource.secondHand) line.recordId,
      };
      for (final id in took.phones.difference(phones)) {
        if (stock.byId(id)?.saleId == sale.id) {
          await stock.returnToStock(id, reason: 'taken off the bill');
        }
        took.phones.remove(id);
      }
      for (final id in took.products.difference(wanted.keys.toSet())) {
        if (await products.soldOn(id, sale.id) > 0) {
          await products.sell(id, quantity: 0, saleId: sale.id);
        }
        took.products.remove(id);
      }
    }

    // 2. The wallet, which can also refuse. Still nothing written to the sale.
    // Taken once for a bill, whatever happens after: tried again, only a
    // changed amount moves. A try that took it from somebody else, or a bill
    // that no longer uses it, gives it back first.
    final tookFrom = _walletTaken[sale.id];
    if (tookFrom != null &&
        (tookFrom != sale.customerId || sale.walletUsed <= 0)) {
      await customers.moveWallet(
        tookFrom,
        WalletMove(
          kind: WalletMoveKind.debit,
          amount: 0,
          reason: 'Not used on this bill',
          reference: sale.id,
          onceKey: walletPaidKey(sale.id),
        ),
      );
      _walletTaken.remove(sale.id);
    }
    if (sale.walletUsed > 0) {
      final customerId = sale.customerId;
      if (customerId == null) {
        return const SaleCompletion.walletRefused(
          'A wallet payment needs a customer record to take it from',
        );
      }
      final result = await customers.moveWallet(
        customerId,
        WalletMove(
          kind: WalletMoveKind.debit,
          amount: sale.walletUsed,
          reason: 'Against this bill',
          reference: sale.id,
          onceKey: walletPaidKey(sale.id),
        ),
      );
      if (result.refusal == WalletRefusal.needsInternet) {
        // Not refused, only too early: the bill waits (pending_bills.dart).
        throw NeedsInternet(result.refusalMessage!);
      }
      if (!result.allowed) {
        return SaleCompletion.walletRefused(result.refusalMessage!);
      }
      _walletTaken[sale.id] = customerId;
    }

    // 3. Mark the handsets sold at the price they went out at, and take the
    //    product quantities off the shelf. Both only now, and both for the
    //    same reason: a bill being built must move nothing.
    final taking = _stockTaken[sale.id] ??= (phones: {}, products: {});
    // A bill that waited for the internet is dated the day it was made, not
    // the day the internet came back (flow review 21): its phones too.
    final madeAt = sale.madeOfflineAt(DateTime.now());
    for (final line in sale.stockLines) {
      if (line.source == LineSource.secondHand) {
        taking.phones.add(line.recordId!);
        try {
          await stock.markSold(
            line.recordId!,
            soldPrice: lineNetOfBillDiscount(sale, line),
            soldAt: madeAt,
            // The bill and the buyer go on the phone's record (P3, S9).
            saleId: sale.id,
            buyerName: sale.customerName,
            buyerPhone: sale.customerPhone,
            buyerCustomerId: sale.customerId ?? '',
          );
        } on PhoneAlreadySold {
          // Another till sold it since the check above (R-99): this bill
          // gives back what it took and says which phone is gone.
          await _giveBack(sale);
          return SaleCompletion.unavailable([
            UnavailableLine(line, 'already sold'),
          ]);
        }
      }
    }
    // Each product once, with every line of it on the bill together: a
    // second move carrying this bill's id is taken for a repeat of the
    // first and moves nothing, so a product scanned twice (two lines) came
    // off the shelf once.
    for (final e in productQuantities(sale).entries) {
      taking.products.add(e.key);
      final result = await products.sell(
        e.key,
        quantity: e.value,
        saleId: sale.id,
      );
      // The last pieces went on another phone since the check above.
      if (!result.allowed) throw result.message!;
    }

    // 4. Only now does the sale become a sale, and only now does it get a
    //    number.
    //    A bill that waited for the internet takes its number from the
    //    counter now, but of the day it was made, and counts on that day.
    final day = madeAt ?? _now;
    final sequence = await _counter.next(dailyCounterKey('invoice', day));
    final now = DateTime.now();
    final completed = sale.copyWith(
      invoiceNumber: invoiceNumber(day, sequence),
      customerPhone: normalizePhone(sale.customerPhone),
      status: SaleStatus.completed,
      completedAt: madeAt ?? now,
      updatedAt: now,
    );
    final done = await _finish(completed);
    _walletTaken.remove(sale.id);
    _stockTaken.remove(sale.id);
    return SaleCompletion.done(done);
  }

  @override
  Future<CollectionCheck> collect(
    String id,
    Object? amount, {
    required bool isAdmin,
    String method = 'Cash',
    String cardKind = '',
    num cardChargePct = 0,
    String note = '',
  }) async {
    final ref = scope.sales.doc(id);
    // The check on the bill stored as [data], and what it writes: null when
    // refused. [offline] writes the money as amounts to add, so two phones'
    // part payments both count.
    (CollectionCheck, Map<String, Object?>?) decide(
      Map<String, dynamic> data, {
      bool offline = false,
    }) {
      final sale = Sale.fromMap(id, data);
      // Asked of the bill as it stands in Firestore: what is still owed
      // depends on what has already been collected, and the other till may
      // have taken part of it.
      final check = canCollect(sale, amount, isAdmin: isAdmin);
      if (!check.isAllowed) return (check, null);
      // The payment that clears the bill waits for internet (owner's choice,
      // offline_write.dart).
      if (offline && check.remaining <= 0) {
        throw const NeedsInternet(kNeedsInternetClosingPayment);
      }

      final now = DateTime.now();
      final collected = Collection.taken(
        amount: roundMoney(sale.balanceDue - check.remaining),
        method: method,
        at: now,
        cardKind: cardKind,
        cardChargePct: cardChargePct,
        note: note,
      );
      final paid = roundMoney(sale.total - check.remaining);
      final months = sale
          .copyWith(collections: [...sale.collections, collected])
          .moneyMonths;
      return (
        check,
        <String, Object?>{
          'amountPaid': offline ? FieldValue.increment(collected.amount) : paid,
          // Kept in step with what was paid: Due Payments and the customer
          // page read the stored figure (S13).
          'balanceDue': offline
              ? FieldValue.increment(-collected.amount)
              : sale.copyWith(amountPaid: paid).balanceDue,
          // Appended, never rewritten: each collection keeps its own day and
          // method so the day it came in can be counted.
          'collections': FieldValue.arrayUnion([collected.toMap()]),
          // So Reports for this month finds the bill, whenever it was made.
          // Added on offline: another phone's month is kept (B-10).
          kMoneyMonths: offline ? FieldValue.arrayUnion(months) : months,
          'updatedAt': now.toIso8601String(),
        },
      );
    }

    return onlineOrOffline(
      online: () =>
          scope.firestore.runTransaction<CollectionCheck>((transaction) async {
            final snapshot = await transaction.get(ref);
            if (!snapshot.exists) throw NoSuchSale(id);
            final (check, updates) = decide(snapshot.data()!);
            if (updates != null) transaction.update(ref, updates);
            return check;
          }),
      offline: () async {
        final data = await cachedData(ref);
        if (data == null) throw NoSuchSale(id);
        final (check, updates) = decide(data, offline: true);
        if (updates != null) await localWrite(ref.update(updates));
        return check;
      },
    );
  }

  @override
  Future<Sale> markFinanceReceived(
    String id, {
    required String method,
    String note = '',
    DateTime? at,
  }) async {
    final sale = byId(id) ?? await _stored(id);
    if (sale == null) throw NoSuchSale(id);
    final when = at ?? DateTime.now();
    // Only the one field (and when it changed): nothing else on the bill is
    // touched, and a saved bill never writes it (sale.dart).
    await localWrite(
      scope.sales.doc(id).set({
        'financeReceivedAt': when.toIso8601String(),
        'financeReceivedMethod': method,
        'financeReceivedNote': note,
        'financeOpen': false,
        'updatedAt': when.toIso8601String(),
      }, SetOptions(merge: true)),
    );
    return sale.copyWith(
      financeReceivedAt: when,
      financeReceivedMethod: method,
      financeReceivedNote: note,
    );
  }

  @override
  Future<Sale> cancelSale(
    String id, {
    required String reason,
    required bool isAdmin,
    String refundMethod = 'Cash',
    num? refundAmount,
    String oldPhone = kExchangeKept,
  }) async {
    if (reason.trim().isEmpty) throw 'Say why the bill is cancelled';
    if (refundAmount != null && refundAmount < 0) {
      throw 'The refund cannot be less than zero';
    }
    final sale = await _stored(id);
    if (sale == null) throw NoSuchSale(id);

    if (!sale.completed) {
      // A draft moved nothing, unless its Complete stopped half way (R-100).
      await _giveBack(sale);
      final cancelled = sale.copyWith(
        status: SaleStatus.cancelled,
        notes: _withReason(sale.notes, reason),
        updatedAt: DateTime.now(),
      );
      await _write(cancelled, isNew: false);
      return cancelled;
    }

    // Only the owner cancels a finished bill (flow review #1).
    if (!isAdmin) throw 'Only the owner can cancel a finished bill';

    // A sold phone brought back: the shop may keep some of what was paid
    // (a deduction for wear or a missing box). Never more than was paid.
    // Checked before anything moves, so a refused cancel leaves the stock
    // where it was.
    // What was paid includes any card charge (Settings says whether it
    // goes back; the cancel sheet starts at that).
    if (refundAmount != null && refundAmount > sale.paidAtCounterAll) {
      throw 'The refund cannot be more than was paid '
          '(${sale.paidAtCounterAll})';
    }

    // The old phone goes back only while the shop still has it.
    final exchange = sale.exchange;
    if (exchange != null &&
        oldPhone == kExchangeReturned &&
        ((await stock.fetchById(exchange.phoneId))?.isSold ?? true)) {
      throw 'The old phone is not in the shop any more, so it cannot be '
          'given back';
    }

    // Points this bill earned come off the wallet again. Money out of a
    // wallet needs internet, so that is said before anything moves (B-9).
    num earned = 0;
    final pointsOf = sale.customerId;
    if (pointsOf != null) {
      try {
        earned = await customers.pointsEarnedOn(pointsOf, sale.id);
      } catch (_) {
        // Not readable here: the points stay; the bill is still cancelled.
      }
      if (earned > 0 && ShopOnline.isOffline) {
        throw NeedsInternet(
          kWalletRefusalMessages[WalletRefusal.needsInternet]!,
        );
      }
    }

    // The phones on it, one sold too long ago to be on this phone too: it
    // stayed Sold for ever (R-103). Read before anything moves.
    final sold = {
      for (final line in sale.stockLines)
        if (line.source == LineSource.secondHand)
          if (line.recordId case final id? when id.isNotEmpty)
            id: await stock.fetchById(id),
    };

    // Put the stock back. Handsets go through the one door that can un-sell
    // them — an ordinary save cannot, because `statusForSave` leaves a sold
    // device sold, which is the whole point of it. Product quantities go back
    // as a `returned` movement, so the history says why the count moved.
    // Each once for this bill: a cancel that stopped half way is pressed
    // again, and what already went back stays back (B-9).
    for (final line in sale.stockLines) {
      if (line.source != LineSource.secondHand) continue;
      final device = sold[line.recordId];
      if (device == null) continue;
      // Sold again on another bill since: that sale stands.
      if (device.saleId.isNotEmpty && device.saleId != sale.id) continue;
      await stock.returnToStock(
        line.recordId!,
        reason: 'bill ${sale.invoiceNumber} cancelled',
      );
    }
    for (final e in productQuantities(sale).entries) {
      if (products.byId(e.key) == null) continue;
      await products.returnStock(
        e.key,
        quantity: e.value,
        reason: 'Bill ${sale.invoiceNumber} cancelled',
        reference: sale.id,
        once: true,
      );
    }

    // The wallet part goes back on the wallet, always; the counter part
    // goes back the way the counter says (or onto the wallet).
    final now = DateTime.now();
    final customerId = sale.customerId;
    final paidBack = roundMoney(refundAmount ?? sale.counterPaid);
    final kept = roundMoney(sale.paidAtCounterAll - paidBack);
    if (customerId != null) {
      final toWallet =
          sale.walletUsed + (refundMethod == 'Wallet' ? paidBack : 0);
      // Sent even when it is nothing: a cancel that stopped half way and is
      // pressed again with the money going back in cash takes the first
      // refund off the wallet.
      final back = await customers.moveWallet(
        customerId,
        WalletMove(
          kind: WalletMoveKind.credit,
          amount: toWallet,
          reason: 'Bill ${sale.invoiceNumber} cancelled',
          reference: sale.id,
          onceKey: walletRefundKey(sale.id),
          at: now,
        ),
      );
      if (!back.allowed) throw back.refusalMessage!;
    }
    // Points this bill earned come off the wallet again (if they are still
    // there to take).
    if (customerId != null && earned > 0) {
      final taken = await customers.moveWallet(
        customerId,
        WalletMove(
          kind: WalletMoveKind.debit,
          amount: earned,
          reason: 'Points taken back: bill ${sale.invoiceNumber} cancelled',
          reference: sale.id,
          onceKey: walletPointsBackKey(sale.id),
          at: now,
        ),
      );
      if (taken.refusal == WalletRefusal.needsInternet) {
        throw NeedsInternet(taken.refusalMessage!);
      }
    }
    final cancelled = sale.copyWith(
      status: SaleStatus.cancelled,
      exchange: exchange?.copyWith(onCancel: oldPhone),
      notes: [
        _withReason(sale.notes, reason),
        if (kept > 0) 'Kept on return: $kept',
      ].join('\n'),
      refund: sale.counterPaid > 0
          ? Collection(
              amount: paidBack,
              method: customerId == null && refundMethod == 'Wallet'
                  ? 'Cash'
                  : refundMethod,
              at: now,
            )
          : null,
      updatedAt: now,
    );
    await _write(cancelled, isNew: false);
    return cancelled;
  }

  @override
  Map<String, Object?>? labelSnapshot(String id) {
    final sale = byId(id);
    if (sale == null) return null;
    return {
      kLabelTitle: sale.title,
      kLabelSubtitle: [
        if (sale.customerName.isNotEmpty) sale.customerName,
        '${sale.totals.lineCount} item(s)',
      ].join(' · '),
      kLabelPrice: sale.total,
      kLabelStatus: switch (sale.status) {
        SaleStatus.draft => 'Draft',
        SaleStatus.completed => 'Completed',
        SaleStatus.cancelled => 'Cancelled',
      },
    };
  }

  static String _withReason(String notes, String reason) => [
    notes,
    if (reason.trim().isNotEmpty) 'Cancelled: ${reason.trim()}',
  ].where((p) => p.isNotEmpty).join('\n');

  /// Writes [bill] as completed, unless another phone (or an earlier try whose
  /// answer was lost) completed it first: then that one stands, with its own
  /// number, and it is what comes back (B-5).
  Future<Sale> _finish(Sale bill) {
    final ref = scope.sales.doc(bill.id);
    return scope.firestore.runTransaction<Sale>((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data();
      if (snapshot.exists && data != null) {
        final stored = Sale.fromMap(bill.id, data);
        if (stored.completed) return stored;
        if (stored.cancelled) throw Sale.kCancelledElsewhere;
        final map = bill.toMap();
        transaction.set(ref, map, SetOptions(mergeFields: map.keys.toList()));
      } else {
        transaction.set(ref, bill.toMap());
      }
      return bill;
    });
  }

  /// The bill as this phone can know it: from the server, or without
  /// internet from its own copy. A bill never saved before is in neither
  /// (B-19).
  Future<Sale?> _known(String id) async {
    final data = await storedData(scope.sales.doc(id));
    return data == null ? null : Sale.fromMap(id, data);
  }

  /// The bill as Firestore holds it, not as this device last saw it.
  Future<Sale?> _stored(String id) async {
    final snapshot = await scope.sales.doc(id).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return Sale.fromMap(id, data);
  }

  Future<void> _write(Sale sale, {required bool isNew}) async {
    final ref = scope.sales.doc(sale.id);
    if (isNew) {
      await localWrite(ref.set(sale.toMap()));
    } else {
      // Merged, so a field this build does not know about is not wiped by a
      // collection or a cancellation.
      // Each field the bill writes replaces the stored one whole (a map
      // too): merged key by key, a payment split re-saved as Cash alone
      // kept its old UPI part (S1).
      final map = sale.toMap();
      await localWrite(
        ref.set(map, SetOptions(mergeFields: map.keys.toList())),
      );
    }
  }

  @override
  void dispose() {
    _window?.cancel();
    super.dispose();
  }
}
