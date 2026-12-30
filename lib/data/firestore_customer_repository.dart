/// CUSTOMERS, OUT OF FIRESTORE
///
/// The same `CustomerRepository` the screens already talk to, backed by
/// `shops/{shopId}/customers` instead of a list in memory.
///
/// Three things shape this file, and they are the same three as every other
/// Firestore store here.
///
/// **It caches, because the interface is synchronous.** `customers` and
/// `byPhone` return values, not futures, because the list and the sale form's
/// autocomplete filter in the hand. So a snapshot listener is held open and
/// the last result kept.
///
/// **A wallet move is a transaction.** Read the balance, ask [applyMove],
/// write the new balance and the history line together. Two tills spending
/// the same credit at the same moment is the race the rule exists for, and an
/// ordinary `set()` would let the second one win by arriving later. The
/// history line is written inside the same transaction as the balance: a
/// balance that moved with no line against it is a wallet nobody can explain.
///
/// **Wallet history is loaded per customer, on demand.** A shop with a
/// thousand customers has a thousand little ledgers, and the list screen needs
/// none of them. The first call to [walletHistory] for a customer opens that
/// one sub-collection's listener and returns what it has — empty on the first
/// frame, filled on the next, which is why it notifies.
library;

import '../domain/service/repair_history.dart';

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/common/phone.dart';
import '../domain/customers/customer.dart';
import '../domain/customers/id_card_address.dart';
import '../domain/common/money.dart';
import '../domain/customers/wallet.dart';
import 'customer_repository.dart';
import 'firestore_errors.dart';
import 'offline_write.dart';
import 'firestore_paths.dart';

class FirestoreCustomerStore extends ChangeNotifier
    implements CustomerRepository {
  FirestoreCustomerStore({required this.scope});

  /// This shop, and only this shop.
  final ShopScope scope;

  List<Customer> _customers = const [];
  bool _loading = true;
  String? _error;
  bool _listening = false;

  /// The phone's own copy, by id, while only changes are listened for
  /// (see [load]). A save is put in it at once, so the page shows the edit
  /// without waiting for the listener.
  Map<String, Customer>? _byId;

  final Map<String, List<WalletMove>> _history = {};
  final Map<String, StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
  _historyListeners = {};
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  @override
  // Hidden and deleted ones are off every list and picker; a hidden one
  // still opens from the bills it is on.
  List<Customer> get customers =>
      List.unmodifiable(_customers.where((c) => !c.hidden && !c.deleted));

  @override
  List<Customer> get withHidden =>
      List.unmodifiable(_customers.where((c) => !c.deleted));

  @override
  bool get loading => _loading;

  @override
  String? get error => _error;

  @override
  Future<void> load() async {
    // Idempotent: the list screen calls this on its retry button, and a second
    // listener would double every change notification.
    if (_listening) return;
    _listening = true;
    _loading = true;
    _error = null;
    notifyListeners();

    // A shop's customers do not change much between two opens of the app,
    // and a listener that reconnects after 30 minutes is charged as a new
    // query: 5,000 customers would be 5,000 reads every morning. So after
    // one full download, the phone's own copy is read (free) and only the
    // customers changed since then come from the server.
    final prefs = await _prefs();
    _prefsHeld = prefs;
    final key = 'customersSyncedAt:${scope.shopId}';
    final synced = DateTime.tryParse(prefs?.getString(key) ?? '');
    final fresh =
        synced != null &&
        DateTime.now().difference(synced) < const Duration(days: 7);
    if (fresh) {
      try {
        final cached = await scope.customers.get(
          const GetOptions(source: Source.cache),
        );
        if (cached.docs.isNotEmpty) {
          final byId = <String, Customer>{
            for (final doc in cached.docs)
              doc.id: Customer.fromMap(doc.id, doc.data()),
          };
          _customers = byId.values.toList();
          _byId = byId;
          _loading = false;
          notifyListeners();
          _listenForChanges(byId, sinceForDelta(byId.values, synced));
          return;
        }
      } catch (_) {
        // No copy on the phone: the full download below.
      }
    }

    _subscription = scope.customers.snapshots().listen(
      (snapshot) {
        _customers = [
          for (final doc in snapshot.docs) Customer.fromMap(doc.id, doc.data()),
        ];
        _loading = false;
        _error = null;
        notifyListeners();
        // Only a copy from the server counts as a full download.
        if (!snapshot.metadata.isFromCache) {
          prefs?.setString(key, DateTime.now().toIso8601String());
          unawaited(_fillAddressesFromIdOnce(prefs));
        }
      },
      onError: (Object e) {
        _loading = false;
        _error = describeFirestoreError(e, 'customers');
        notifyListeners();
      },
    );
  }

  /// Customers changed on any phone since [since], merged into [byId].
  void _listenForChanges(Map<String, Customer> byId, DateTime since) {
    _subscription = scope.customers
        .where('updatedAt', isGreaterThan: since.toIso8601String())
        .snapshots()
        .listen(
          (snapshot) {
            for (final doc in snapshot.docs) {
              byId[doc.id] = Customer.fromMap(doc.id, doc.data());
            }
            _customers = byId.values.toList();
            _error = null;
            notifyListeners();
            // The phone's copy and the server's changes together: the
            // whole book, as the server has it.
            if (!snapshot.metadata.isFromCache) {
              unawaited(_fillAddressesFromIdOnce(_prefsHeld));
            }
          },
          onError: (Object e) {
            _error = describeFirestoreError(e, 'customers');
            notifyListeners();
          },
        );
  }

  SharedPreferences? _prefsHeld;

  /// Asked once per start of this phone, then remembered as done.
  bool _idAddressesChecked = false;

  /// ONE TIME: OLDER CUSTOMERS GET THE ADDRESS ON THEIR ID CARD
  ///
  /// Customers saved before the card's address was copied to the customer
  /// (owner, 2026-12-22) have it only in their ID details. Once per shop on
  /// this phone, after the whole book has come from the server, each
  /// customer with an EMPTY address and an address in their ID details gets
  /// it written as their address. Only the address and the change time are
  /// written; nothing already filled is touched, and the ID details stay as
  /// they are. Works without internet too: the writes wait on the phone.
  Future<void> _fillAddressesFromIdOnce(SharedPreferences? prefs) async {
    if (_idAddressesChecked || prefs == null) return;
    _idAddressesChecked = true;
    final doneKey = 'idAddressFilled:${scope.shopId}';
    if (prefs.getBool(doneKey) == true) return;
    final fills = customersToFillFromId(_customers);
    try {
      final now = DateTime.now();
      for (var at = 0; at < fills.length; at += 400) {
        final batch = scope.firestore.batch();
        for (final c in fills.skip(at).take(400)) {
          batch.update(scope.customers.doc(c.id), {
            'address': c.address,
            'updatedAt': now.toIso8601String(),
          });
        }
        await localWrite(batch.commit());
      }
      for (final c in fills) {
        final filled = c.copyWith(updatedAt: now);
        _byId?[c.id] = filled;
        final i = _customers.indexWhere((x) => x.id == c.id);
        if (i >= 0) _customers = ([..._customers]..[i] = filled);
      }
      if (fills.isNotEmpty) notifyListeners();
      await prefs.setBool(doneKey, true);
    } catch (_) {
      // Not marked done: tried again on the next start.
    }
  }

  static Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  @override
  Customer? byId(String id) {
    for (final customer in _customers) {
      if (customer.id == id && !customer.deleted) return customer;
    }
    return null;
  }

  @override
  Customer? byPhone(String? phone) =>
      findByPhone(_customers.where((c) => !c.deleted), phone);

  @override
  Future<Customer> save(Customer customer) async {
    final existing = byId(customer.id);
    final stored = customer.copyWith(
      // Normalized on the way in as well as on the way out: a form writes
      // whatever was typed, and the same number written three ways is one
      // person.
      phone: normalizePhone(customer.phone),
      altPhone: normalizePhone(customer.altPhone),
      // The balance is never taken from a form. Only moveWallet changes it,
      // and a form that has been open while a sale completed would otherwise
      // write back the balance as it was when it opened.
      walletBalance: existing?.walletBalance ?? 0,
      // Stamped once, by the store, for whichever form added them: the
      // purchase form's "add new customer" sent none, so a seller added today
      // never counted as New Today and sorted as the oldest customer.
      createdAt: existing?.createdAt ?? customer.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final map = customerWriteFields(stored, isNew: existing == null);
    if (existing == null) {
      await localWrite(scope.customers.doc(stored.id).set(map));
    } else {
      // Merged rather than replaced, so a field this build does not know
      // about — written by a newer one, or by the import tool — is not wiped
      // by somebody editing an address.
      await localWrite(
        scope.customers.doc(stored.id).set(map, SetOptions(merge: true)),
      );
    }
    // The listener will deliver this back; returning the local value means the
    // caller does not wait a round trip to show it. It goes into the phone's
    // copy now as well: a listener that only hears of changes newer than the
    // newest record it holds (one stamped by a phone whose clock was ahead)
    // never delivered an edit back, and the customer page kept showing the
    // old ID as if Save had done nothing.
    _byId?[stored.id] = stored;
    final at = _customers.indexWhere((c) => c.id == stored.id);
    _customers = at < 0
        ? [..._customers, stored]
        : ([..._customers]..[at] = stored);
    notifyListeners();
    return stored;
  }

  @override
  Future<num> pointsEarnedOn(String id, String saleId) async {
    final snap = await scope
        .walletMoves(id)
        .where('reference', isEqualTo: saleId)
        .get();
    return pointsIn([
      for (final d in snap.docs) WalletMove.fromMap(d.data()),
    ], saleId);
  }

  @override
  List<WalletMove> walletHistory(String id) {
    _watchHistory(id);
    return List.unmodifiable((_history[id] ?? const <WalletMove>[]));
  }

  @override
  Future<WalletMoveResult> moveWallet(String id, WalletMove move) async {
    final ref = scope.customers.doc(id);
    final moveRef = scope.walletMoves(id).doc(move.onceKey);

    return onlineOrOffline(
      online: () => _moveWalletOnline(id, ref, moveRef, move),
      offline: () => _moveWalletOffline(id, ref, moveRef, move),
    );
  }

  /// Without internet: money in is added on this phone and sent later (as
  /// an increment, so two phones adding both count). Money out waits for
  /// internet: two phones could both spend the same balance.
  Future<WalletMoveResult> _moveWalletOffline(
    String id,
    DocumentReference<Map<String, dynamic>> ref,
    DocumentReference<Map<String, dynamic>> moveRef,
    WalletMove move,
  ) async {
    final data = await cachedData(ref);
    if (data == null) throw const NeedsInternet(kErrNoInternet);
    final customer = Customer.fromMap(id, data);
    final was = move.onceKey == null ? null : await cachedData(moveRef);
    final previous = was == null ? null : WalletMove.fromMap(was);
    if (previous == null && move.amount == 0) {
      return WalletMoveResult.allowed(customer.walletBalance);
    }
    final result = applyOnce(customer.walletBalance, previous, move);
    if (!result.allowed) return result;
    if (previous != null && previous.signed == move.signed) return result;
    // Any money out waits for internet, a smaller refund than before too.
    if (move.kind == WalletMoveKind.debit ||
        result.newBalance < customer.walletBalance) {
      return WalletMoveResult.refused(
        WalletRefusal.needsInternet,
        customer.walletBalance,
      );
    }
    final batch = scope.firestore.batch()
      ..update(ref, {
        'walletBalance': FieldValue.increment(
          roundMoney(result.newBalance - customer.walletBalance),
        ),
        'updatedAt': DateTime.now().toIso8601String(),
        ...?_paidInField(_stamped(move)),
      })
      ..set(moveRef, _stamped(move).toMap());
    await localWrite(batch.commit());
    return result;
  }

  /// Money paid into the wallet goes on the customer's list too, for the
  /// cash book (flow review #2).
  Map<String, Object?>? _paidInField(WalletMove m) =>
      m.kind == WalletMoveKind.credit && m.paidIn.isNotEmpty
      ? {
          'walletPaidIn': FieldValue.arrayUnion([
            WalletPaidIn(amount: m.amount, method: m.paidIn, at: m.at).toMap(),
          ]),
        }
      : null;

  WalletMove _stamped(WalletMove move) => WalletMove(
    kind: move.kind,
    amount: move.amount,
    reason: move.reason,
    paidIn: move.paidIn,
    note: move.note,
    reference: move.reference,
    at: move.at ?? DateTime.now(),
    // Who did it, on every line (report 2 #13): a bill moving points
    // names nobody, so whoever is signed in did it.
    by: (move.by ?? '').isNotEmpty
        ? move.by
        : (HistoryActor.name.isEmpty ? null : HistoryActor.name),
  );

  Future<WalletMoveResult> _moveWalletOnline(
    String id,
    DocumentReference<Map<String, dynamic>> ref,
    DocumentReference<Map<String, dynamic>> moveRef,
    WalletMove move,
  ) {
    return scope.firestore.runTransaction<WalletMoveResult>((
      transaction,
    ) async {
      final snapshot = await transaction.get(ref);
      if (!snapshot.exists) throw NoSuchCustomer(id);

      final customer = Customer.fromMap(id, snapshot.data()!);
      // The decision is the same function the in-memory store runs. Only the
      // read and the write around it differ.
      final was = move.onceKey == null
          ? null
          : (await transaction.get(moveRef)).data();
      final previous = was == null ? null : WalletMove.fromMap(was);
      if (previous == null && move.amount == 0 && move.onceKey != null) {
        return WalletMoveResult.allowed(customer.walletBalance);
      }
      final result = applyOnce(customer.walletBalance, previous, move);
      // A refusal leaves the balance exactly as it was — and writes no history
      // line, because nothing happened.
      if (!result.allowed) return result;
      // Made before, by this phone or another: nothing moves again.
      if (previous != null && previous.signed == move.signed) return result;

      final stamped = _stamped(move);

      transaction.update(ref, {
        'walletBalance': result.newBalance,
        // Every move stamps this. It is how the other till learns.
        'updatedAt': DateTime.now().toIso8601String(),
        ...?_paidInField(stamped),
      });
      transaction.set(moveRef, stamped.toMap());
      return result;
    });
  }

  /// Opens the listener on one customer's wallet history, once.
  void _watchHistory(String id) {
    if (_historyListeners.containsKey(id)) return;
    _historyListeners[id] = scope
        .walletMoves(id)
        // Newest first, which is the order the detail page shows. Ordered by
        // the field rather than sorted here so a long history can be limited
        // later without changing what "newest" means.
        .orderBy('at', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            _history[id] = [
              for (final doc in snapshot.docs) WalletMove.fromMap(doc.data()),
            ];
            notifyListeners();
          },
          // A history that cannot be read does not break the customer's page: the
          // balance is on the customer record itself. The error is reported
          // through the same field the list uses.
          onError: (Object e) {
            _error = describeFirestoreError(e, 'wallet history');
            notifyListeners();
          },
        );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    for (final listener in _historyListeners.values) {
      listener.cancel();
    }
    super.dispose();
  }
}

/// What a save of [stored] writes: everything for a new customer; for an
/// edit, everything but the wallet balance. The balance this phone holds may
/// be behind the server's (offline, or points given on the other till a
/// moment ago), and an edit merged with it would undo those wallet moves.
/// Only [CustomerRepository.moveWallet] changes the balance.
Map<String, Object?> customerWriteFields(
  Customer stored, {
  required bool isNew,
}) => isNew ? stored.toMap() : (stored.toMap()..remove('walletBalance'));
