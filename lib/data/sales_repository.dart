/// WHERE SALES COME FROM
///
/// This repository owns the one step that matters in this area: **completing a
/// sale**. It is a single operation that does all of it — assign the invoice
/// number, mark every handset on the bill sold, take the wallet payment, and
/// only then record the sale as completed.
///
/// It is one operation because the alternative was several, and the shop lived
/// with the result: stock came down as each line was added, so an abandoned
/// bill left the shelf short of stock it still had, and a handset marked sold
/// that was still in the cabinet.
///
/// It is also ordered the way it is on purpose. The stock writes happen
/// FIRST. If a handset has gone out from under the bill — someone else sold it
/// while this one was being built — the completion is refused and nothing is
/// written: no invoice number burnt, no wallet taken, no sale recorded. The
/// counter is told which handset, and can take it off the bill.
library;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../domain/common/money.dart';
import '../domain/common/counters.dart';
import '../domain/common/phone.dart';
import '../domain/customers/wallet.dart';
import '../domain/labels/label_entry.dart';
import '../domain/sales/due_payments.dart';
import '../domain/sales/exchange.dart';
import '../domain/sales/sale.dart';
import '../domain/sales/sale_item.dart';
import 'customer_repository.dart';
import '../domain/common/money_months.dart' show hasMoneyBetween;
import 'offline_write.dart' show NeedsInternet, ShopOnline;
import 'half_done_bill.dart';
import 'product_repository.dart';
import 'second_hand_repository.dart';

abstract class SalesRepository extends ChangeNotifier {
  List<Sale> get sales;
  bool get loading;
  String? get error;

  Future<void> load();

  Sale? byId(String id);

  /// Where the live list starts: drafts, bills still owed, and everything
  /// touched since this. Null when every bill is loaded (in-memory store).
  DateTime? get liveSince;

  /// [byId], going to the server for a record outside the live list. Kept
  /// for the session once fetched, so [byId] finds it after.
  Future<Sale?> fetchById(String id);

  /// Bills outside the live list, from the server: a customer's (by id or
  /// number), or one invoice number. Loaded bills may come back too.
  Future<List<Sale>> fetchOlder({
    String? customerId,
    String? phone,
    String? number,
  });

  /// Bills completed between [from] and [to], for a report over an older
  /// range.
  Future<List<Sale>> fetchCompletedBetween(DateTime from, DateTime to);

  /// Bills that moved money in the months from [from] to [to]: a balance
  /// collected, or a refund given, on a bill finished before them
  /// (money_months.dart). Bills last written before this existed are found
  /// by [fetchCompletedBetween] only.
  Future<List<Sale>> fetchMoneyBetween(DateTime from, DateTime to);

  /// Save a bill as a draft. Moves nothing.
  ///
  /// A status of completed passed in here is ignored: completing is
  /// [completeSale]'s job, because that is where the stock writes are.
  Future<Sale> saveDraft(Sale sale);

  /// Complete the bill. The one step that moves stock.
  ///
  /// Returns the outcome rather than throwing on a refusal: a handset sold out
  /// from under a half-built bill is an ordinary thing at a busy counter, and
  /// the counter needs to know which one.
  Future<SaleCompletion> completeSale(Sale sale);

  /// Collect part or all of an outstanding balance. Admin only — the rule is
  /// `canCollect`'s, and this runs it.
  /// Records [amount] received against a completed bill's balance, by
  /// [method], now. Admin only. By card, [cardChargePct] per cent goes on
  /// top of it and is never taken off the balance.
  Future<CollectionCheck> collect(
    String id,
    Object? amount, {
    required bool isAdmin,
    String method = 'Cash',
    String cardKind = '',
    num cardChargePct = 0,
    String note = '',
  });

  /// The label fields for this bill, so a scanned invoice barcode opens it.
  /// Null when the bill is gone.
  Map<String, Object?>? labelSnapshot(String id);

  /// Reverse a completed sale: put the handsets back and keep the record.
  ///
  /// The bill is kept rather than deleted. A bill that was given to a customer
  /// and then cancelled is part of the day's record, and deleting it is how a
  /// till came up short with nothing to explain it.
  /// Cancels a bill. On a completed one the stock goes back, the wallet
  /// part goes back on the wallet, and what was paid at the counter is
  /// recorded as refunded by [refundMethod] ('Cash', 'UPI', 'Card', or
  /// 'Wallet' to leave it on their wallet). [reason] is required.
  /// [refundAmount], when given, is what goes back (at most what was paid
  /// at the counter); the rest is kept by the shop and stays in its takings.
  /// A finished bill is cancelled by the owner only ([isAdmin]), like
  /// Collect: a cancel gives money back and puts phones back in stock
  /// (flow review #1). A draft can be cancelled by anyone.
  Future<Sale> cancelSale(
    String id, {
    required String reason,
    required bool isAdmin,
    String refundMethod = 'Cash',
    num? refundAmount,

    /// A bill with an old phone given in exchange: [kExchangeReturned] or
    /// [kExchangeKept]. `settleExchange` then puts the phone's record right.
    String oldPhone = kExchangeKept,
  });

  /// The finance company's share of a financed bill reached the shop
  /// (owner, 2026-12-24: "Finance to receive"). Only that one field is
  /// written.
  /// [method] is how it came ('Cash', 'UPI', 'Card'); the cash book counts
  /// it that day, by that way (flow review #3).
  Future<Sale> markFinanceReceived(
    String id, {
    required String method,
    String note = '',
    DateTime? at,
  });
}

/// A line that cannot be sold, and why.
///
/// The reason is carried rather than derived, because the two cases read very
/// differently at a counter: a used handset is simply gone, while a product is
/// a number — "only two left of three on the bill" tells the person serving
/// what to change, where "not available" does not.
class UnavailableLine {
  const UnavailableLine(this.item, this.reason);

  final SaleItem item;
  final String reason;
}

/// What happened when a bill was completed.
class SaleCompletion {
  const SaleCompletion.done(this.sale)
    : unavailable = const [],
      walletRefusal = null;

  const SaleCompletion.unavailable(this.unavailable)
    : sale = null,
      walletRefusal = null;

  const SaleCompletion.walletRefused(this.walletRefusal)
    : sale = null,
      unavailable = const [];

  /// The completed sale, with its invoice number. Null on a refusal.
  final Sale? sale;

  /// The lines that cannot be sold. Named, so the counter can change that one
  /// line rather than guessing.
  final List<UnavailableLine> unavailable;

  /// Why the wallet payment could not be taken, if that is what stopped it.
  final String? walletRefusal;

  bool get completed => sale != null;

  String? get message {
    if (completed) return null;
    if (walletRefusal != null) return walletRefusal;
    final lines = unavailable
        .map((u) => '${u.item.description} — ${u.reason}')
        .join('; ');
    return 'Cannot complete this bill: $lines.';
  }
}

/// [sale] with each product line's cost per piece filled in from the
/// product as it is now, where the line has none yet (a draft started before
/// costs were kept). Lines that already carry a cost keep it: that is the
/// cost on the day the line went on the bill (S12).
Sale withLineCosts(Sale sale, ProductRepository products) {
  var changed = false;
  final items = <SaleItem>[];
  for (final line in sale.items) {
    final cost = line.source == LineSource.product && line.costPrice <= 0
        ? products.byId(line.recordId ?? '')?.costPrice ?? 0
        : 0;
    if (cost > 0) {
      changed = true;
      items.add(line.withCostPrice(cost));
    } else {
      items.add(line);
    }
  }
  return changed ? sale.copyWith(items: items) : sale;
}

class NoSuchSale implements Exception {
  const NoSuchSale(this.id);
  final String id;
  @override
  String toString() => 'No sale $id';
}

class InMemorySalesStore extends ChangeNotifier implements SalesRepository {
  InMemorySalesStore({
    required this.stock,
    required this.products,
    required this.customers,
    List<Sale>? seed,
    NumberCounter? counter,
    this.today,
  }) : _counter = counter ?? InMemoryCounter() {
    _sales = [...(seed ?? const [])];
  }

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

  late List<Sale> _sales;
  bool _loading = false;
  String? _error;

  DateTime get _now => today ?? DateTime.now();

  @override
  List<Sale> get sales => List.unmodifiable(_sales);

  @override
  bool get loading => _loading;

  @override
  String? get error => _error;

  @override
  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    _loading = false;
    notifyListeners();
  }

  @override
  Future<Sale?> fetchById(String id) async => byId(id);

  /// Everything is in memory: there is no window.
  @override
  DateTime? get liveSince => null;

  @override
  Future<List<Sale>> fetchOlder({
    String? customerId,
    String? phone,
    String? number,
  }) async => [
    for (final s in _sales)
      if ((customerId != null &&
              customerId.isNotEmpty &&
              s.customerId == customerId) ||
          (phone != null &&
              phone.isNotEmpty &&
              normalizePhone(s.customerPhone) == normalizePhone(phone)) ||
          (number != null && number.isNotEmpty && s.invoiceNumber == number))
        s,
  ];

  @override
  Future<List<Sale>> fetchMoneyBetween(DateTime from, DateTime to) async => [
    for (final s in _sales)
      if (hasMoneyBetween(s.moneyMonths, from, to)) s,
  ];

  @override
  Future<List<Sale>> fetchCompletedBetween(DateTime from, DateTime to) async =>
      [
        for (final s in _sales)
          if (s.completedAt != null &&
              !s.completedAt!.isBefore(from) &&
              !s.completedAt!.isAfter(to))
            s,
      ];

  @override
  Sale? byId(String id) => _sales.where((s) => s.id == id).firstOrNull;

  @override
  Future<Sale> saveDraft(Sale sale) async {
    final existing = byId(sale.id);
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
    _put(stored);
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
    final existing = byId(sale.id);
    if (existing != null && existing.completed) {
      // Already done. Completing twice would take the stock down twice.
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
    _put(completed);
    _walletTaken.remove(sale.id);
    _stockTaken.remove(sale.id);
    return SaleCompletion.done(completed);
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
    final sale = byId(id);
    if (sale == null) throw NoSuchSale(id);

    final check = canCollect(sale, amount, isAdmin: isAdmin);
    if (!check.isAllowed) return check;

    final now = DateTime.now();
    _put(
      sale.copyWith(
        amountPaid: roundMoney(sale.total - check.remaining),
        collections: [
          ...sale.collections,
          Collection.taken(
            amount: roundMoney(sale.balanceDue - check.remaining),
            method: method,
            at: now,
            cardKind: cardKind,
            cardChargePct: cardChargePct,
            note: note,
          ),
        ],
        updatedAt: now,
      ),
    );
    return check;
  }

  @override
  Future<Sale> markFinanceReceived(
    String id, {
    required String method,
    String note = '',
    DateTime? at,
  }) async {
    final sale = byId(id);
    if (sale == null) throw NoSuchSale(id);
    final received = sale.copyWith(
      financeReceivedAt: at ?? DateTime.now(),
      financeReceivedMethod: method,
      financeReceivedNote: note,
    );
    _put(received);
    return received;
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
    final sale = byId(id);
    if (sale == null) throw NoSuchSale(id);
    if (!sale.completed) {
      // A draft moved nothing, unless its Complete stopped half way (R-100).
      await _giveBack(sale);
      final cancelled = sale.copyWith(
        status: SaleStatus.cancelled,
        notes: _withReason(sale.notes, reason),
        updatedAt: DateTime.now(),
      );
      _put(cancelled);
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
    _put(cancelled);
    return cancelled;
  }

  static String _withReason(String notes, String reason) => [
    notes,
    if (reason.trim().isNotEmpty) 'Cancelled: ${reason.trim()}',
  ].where((p) => p.isNotEmpty).join('\n');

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

  void _put(Sale sale) {
    final index = _sales.indexWhere((s) => s.id == sale.id);
    if (index >= 0) {
      _sales[index] = sale;
    } else {
      _sales.add(sale);
    }
    notifyListeners();
  }
}
