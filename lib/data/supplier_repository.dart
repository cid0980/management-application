/// WHERE SUPPLIER PURCHASES COME FROM
///
/// The rules (what is due, what may be paid) are in
/// `domain/suppliers/supplier_purchase.dart`; both stores apply them on the
/// write, so a form is not the only thing stopping an overpayment.
library;

import 'package:flutter/foundation.dart';

import '../domain/suppliers/supplier_purchase.dart';

abstract class SupplierRepository extends ChangeNotifier {
  /// Newest first.
  List<SupplierPurchase> get purchases;
  bool get loading;
  String? get error;

  Future<void> load();

  SupplierPurchase? byId(String id);

  String newId();

  /// Records a purchase (its first payments, if any, are on it). Throws the
  /// message to show when it cannot be saved.
  Future<SupplierPurchase> add(SupplierPurchase purchase);

  /// Adds [payment] to the purchase AS IT STANDS on the server, so two phones
  /// paying at once cannot overpay it. Throws the message to show when the
  /// payment is more than is still owed.
  Future<SupplierPurchase> pay(String id, SupplierPayment payment);
}

/// Newest first.
List<SupplierPurchase> newestPurchasesFirst(Iterable<SupplierPurchase> all) =>
    [...all]..sort((a, b) => b.boughtAt.compareTo(a.boughtAt));

class InMemorySupplierStore extends ChangeNotifier
    implements SupplierRepository {
  InMemorySupplierStore({List<SupplierPurchase>? seed}) {
    _all = [...(seed ?? const [])];
  }

  late List<SupplierPurchase> _all;
  int _next = 1;

  @override
  List<SupplierPurchase> get purchases =>
      List.unmodifiable(newestPurchasesFirst(_all));

  @override
  bool get loading => false;

  @override
  String? get error => null;

  @override
  Future<void> load() async {}

  @override
  SupplierPurchase? byId(String id) {
    for (final p in _all) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  String newId() => 'sup-new-${_next++}';

  @override
  Future<SupplierPurchase> add(SupplierPurchase purchase) async {
    final problem = supplierPurchaseProblem(purchase);
    if (problem != null) throw problem;
    _all.add(purchase);
    notifyListeners();
    return purchase;
  }

  @override
  Future<SupplierPurchase> pay(String id, SupplierPayment payment) async {
    final p = byId(id);
    if (p == null) throw 'That purchase is not there any more';
    final problem = supplierPaymentProblem(p, payment.amount);
    if (problem != null) throw problem;
    final next = p.copyWith(payments: [...p.payments, payment]);
    _all[_all.indexWhere((e) => e.id == id)] = next;
    notifyListeners();
    return next;
  }
}
