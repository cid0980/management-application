/// SUPPLIER PURCHASES, OUT OF FIRESTORE
///
/// `shops/{shopId}/supplierPurchases`, newest first, the last 500 kept live.
/// Admin-only on the server (firestore.rules): what the shop owes its
/// suppliers is the owner's business, and the owner's phone is the one that
/// reads it.
library;

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/common/money_months.dart';
import '../domain/suppliers/supplier_purchase.dart';
import 'firestore_errors.dart';
import 'firestore_paths.dart';
import 'live_window.dart' show withMoneyBetween;
import 'supplier_repository.dart';

class FirestoreSupplierStore extends ChangeNotifier
    implements SupplierRepository {
  FirestoreSupplierStore({required this.scope, this.isAdmin = false});

  final ShopScope scope;

  /// Only an admin may read the collection; for anyone else nothing is
  /// opened (and nothing is shown).
  final bool isAdmin;

  List<SupplierPurchase> _all = const [];

  /// How many are kept live, newest first.
  static const _kept = 500;
  bool _loading = true;
  String? _error;
  bool _listening = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  CollectionReference<Map<String, dynamic>> get _col =>
      scope.collection(kSupplierPurchases);

  @override
  List<SupplierPurchase> get purchases => _all;

  @override
  bool get loading => _loading;

  @override
  String? get error => _error;

  @override
  Future<void> load() async {
    if (_listening) return;
    _listening = true;
    if (!isAdmin) {
      _loading = false;
      notifyListeners();
      return;
    }
    _loading = true;
    _error = null;
    notifyListeners();
    _sub = _col
        .orderBy('boughtAt', descending: true)
        .limit(_kept)
        .snapshots()
        .listen(
          (snap) {
            _all = List.unmodifiable([
              for (final d in snap.docs)
                SupplierPurchase.fromMap(d.id, d.data()),
            ]);
            _loading = false;
            _error = null;
            notifyListeners();
          },
          onError: (Object e) {
            _loading = false;
            _error = describeFirestoreError(e, 'supplier purchases');
            notifyListeners();
          },
        );
  }

  @override
  bool get holdsAll => _all.length < _kept;

  @override
  Future<List<SupplierPurchase>> fetchMoneyBetween(
    DateTime from,
    DateTime to,
  ) async {
    if (!isAdmin) return const [];
    return [
      for (final d in await withMoneyBetween(_col, from, to))
        SupplierPurchase.fromMap(d.id, d.data()),
    ];
  }

  @override
  SupplierPurchase? byId(String id) {
    for (final p in _all) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  String newId() => _col.doc().id;

  @override
  Future<SupplierPurchase> add(SupplierPurchase purchase) async {
    final problem = supplierPurchaseProblem(purchase);
    if (problem != null) throw problem;
    await localWrite(_col.doc(purchase.id).set(purchase.toMap()));
    return purchase;
  }

  @override
  Future<SupplierPurchase> pay(String id, SupplierPayment payment) {
    final ref = _col.doc(id);
    return scope.firestore.runTransaction<SupplierPurchase>((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) throw 'That purchase is not there any more';
      final current = SupplierPurchase.fromMap(id, snap.data()!);
      final problem = supplierPaymentProblem(current, payment.amount);
      if (problem != null) throw problem;
      final next = current.copyWith(payments: [...current.payments, payment]);
      tx.update(ref, {
        'payments': [for (final p in next.payments) p.toMap()],
        'paid': next.paid,
        'due': next.due,
        kMoneyMonths: next.moneyMonths,
      });
      return next;
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
