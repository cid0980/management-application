/// WHAT THE SHOP BOUGHT FROM A SUPPLIER, AND WHAT IT STILL OWES THEM
///
/// A phone bought from a person already has this (price, payments, what is
/// owed — second_hand_device.dart). Stock bought from a SUPPLIER — screen
/// guards, chargers, parts, the lot — had only a name on the product, so the
/// shop could not say what a delivery cost, what had been paid, or what was
/// still due to the shop's biggest creditor.
///
/// One purchase is one delivery or invoice: its amount, and the payments
/// made against it (each money out on its own day, with how it was paid). What
/// is due is the amount less the payments — worked out here and nowhere else,
/// so Home, the supplier page and Reports cannot disagree.
library;

import '../common/dates.dart';
import '../common/money.dart';
import '../common/money_months.dart';
import '../inventory/purchase_costing.dart' show asAmount;
import '../sales/payment_methods.dart';

/// One payment to a supplier.
class SupplierPayment {
  const SupplierPayment({
    required this.amount,
    required this.method,
    required this.at,
    this.byName = '',
    this.note = '',
  });

  final num amount;
  final String method;
  final DateTime at;
  final String byName;

  /// What to remember about this payment (owner, 2026-12-29).
  final String note;

  factory SupplierPayment.fromMap(Map<String, Object?> m) => SupplierPayment(
    amount: asAmount(m['amount']),
    method: canonicalMethod(m['method']),
    at: normalizeDate(m['at']) ?? DateTime.now(),
    byName: (m['byName'] ?? '').toString(),
    note: (m['note'] ?? '').toString(),
  );

  Map<String, Object?> toMap() => {
    'amount': amount,
    'method': method,
    'at': at.toIso8601String(),
    if (byName.isNotEmpty) 'byName': byName,
    if (note.isNotEmpty) 'note': note,
  };
}

class SupplierPurchase {
  const SupplierPurchase({
    required this.id,
    required this.supplier,
    required this.amount,
    required this.boughtAt,
    this.invoiceNo = '',
    this.note = '',
    this.payments = const [],
    this.productName = '',
    this.byName = '',
    this.createdAt,
  });

  final String id;

  /// The supplier's name as it is on the shop's Suppliers list.
  final String supplier;

  /// What the delivery came to.
  final num amount;
  final DateTime boughtAt;
  final String invoiceNo;
  final String note;
  final List<SupplierPayment> payments;

  /// What it was, when it came in through a product ("Tempered glass × 50").
  final String productName;
  final String byName;
  final DateTime? createdAt;

  num get paid => roundMoney(payments.fold<num>(0, (t, p) => t + p.amount));

  /// The months it was paid in (money_months.dart).
  List<String> get moneyMonths =>
      moneyMonthsOf([for (final p in payments) p.at]);

  /// Still owed; never below zero.
  num get due {
    final left = roundMoney(amount - paid);
    return left < 0 ? 0 : left;
  }

  bool get settled => due <= 0;

  SupplierPurchase copyWith({List<SupplierPayment>? payments}) =>
      SupplierPurchase(
        id: id,
        supplier: supplier,
        amount: amount,
        boughtAt: boughtAt,
        invoiceNo: invoiceNo,
        note: note,
        payments: payments ?? this.payments,
        productName: productName,
        byName: byName,
        createdAt: createdAt,
      );

  factory SupplierPurchase.fromMap(String id, Map<String, Object?> m) =>
      SupplierPurchase(
        id: id,
        supplier: (m['supplier'] ?? '').toString(),
        amount: asAmount(m['amount']),
        boughtAt:
            normalizeDate(m['boughtAt']) ??
            normalizeDate(m['createdAt']) ??
            DateTime.now(),
        invoiceNo: (m['invoiceNo'] ?? '').toString(),
        note: (m['note'] ?? '').toString(),
        payments: [
          if (m['payments'] is Iterable)
            for (final p in m['payments'] as Iterable)
              if (p is Map) SupplierPayment.fromMap(p.cast<String, Object?>()),
        ],
        productName: (m['productName'] ?? '').toString(),
        byName: (m['byName'] ?? '').toString(),
        createdAt: normalizeDate(m['createdAt']),
      );

  Map<String, Object?> toMap() => {
    'supplier': supplier,
    'amount': amount,
    'boughtAt': boughtAt.toIso8601String(),
    'invoiceNo': invoiceNo,
    'note': note,
    'payments': [for (final p in payments) p.toMap()],
    'productName': productName,
    'byName': byName,
    'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    // Kept on the record so a query or an export need not recompute them.
    'paid': paid,
    'due': due,
    kMoneyMonths: moneyMonths,
  };
}

/// Why a purchase or a payment cannot be saved; null when it can.
String? supplierPurchaseProblem(SupplierPurchase p) {
  if (p.supplier.trim().isEmpty) return 'Pick which supplier this is from';
  if (p.amount <= 0) return 'What it came to has to be more than zero';
  if (p.amount > kMaxMoney) return 'That amount is too large';
  if (p.paid > p.amount) return 'More was paid than the purchase came to';
  return null;
}

/// Why a payment to a supplier cannot be taken, for the screen to say in
/// the shop's language (bug review 41); null when it can.
enum SupplierPaymentRefusal { noAmount, moreThanDue }

SupplierPaymentRefusal? supplierPaymentRefusal(SupplierPurchase p, num amount) {
  if (amount <= 0) return SupplierPaymentRefusal.noAmount;
  if (amount > p.due) return SupplierPaymentRefusal.moreThanDue;
  return null;
}

/// The English of [supplierPaymentRefusal], as the stores throw it.
const kSupplierPayNoAmount = 'The amount has to be more than zero';

String? supplierPaymentProblem(SupplierPurchase p, num amount) =>
    switch (supplierPaymentRefusal(p, amount)) {
      null => null,
      SupplierPaymentRefusal.noAmount => kSupplierPayNoAmount,
      SupplierPaymentRefusal.moreThanDue =>
        'That is more than the ₹${formatIndianNumber(p.due)} still owed',
    };

/// The English line of a payment refused for being more than is owed: the
/// amount still owed is its first group.
final kSupplierPayTooMuch = RegExp(r'^That is more than the (.+) still owed$');

/// One supplier, and what the shop has bought from and owes them.
class SupplierBalance {
  const SupplierBalance({
    required this.name,
    required this.purchases,
    this.phonesDue = 0,
  });

  final String name;

  /// Newest first.
  final List<SupplierPurchase> purchases;

  /// Still to pay them for phones bought in Buy phone. Those are owed on the
  /// phone (Owed to sellers), so only the Suppliers pages add them in
  /// ([withPhonesOwed]); everywhere else this is 0 and nothing counts twice.
  final num phonesDue;

  /// All the shop owes them: their bills, and the phones.
  num get allDue => roundMoney(due + phonesDue);

  num get bought => roundMoney(purchases.fold<num>(0, (t, p) => t + p.amount));
  num get paid => roundMoney(purchases.fold<num>(0, (t, p) => t + p.paid));
  num get due => roundMoney(purchases.fold<num>(0, (t, p) => t + p.due));

  /// The oldest purchase still owed on: how long it has waited.
  DateTime? get owedSince {
    DateTime? oldest;
    for (final p in purchases) {
      if (p.due <= 0) continue;
      if (oldest == null || p.boughtAt.isBefore(oldest)) oldest = p.boughtAt;
    }
    return oldest;
  }
}

String _norm(String s) =>
    s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Whether two supplier names are the same supplier, the way the Suppliers
/// list groups them: case and extra spaces do not count. A blank name is
/// nobody's.
bool sameSupplierName(String? a, String? b) {
  final x = _norm(a ?? '');
  return x.isNotEmpty && x == _norm(b ?? '');
}

/// Every supplier with a purchase, the most owed first (then by name).
/// "Ritchie Mobiles" and "ritchie  mobiles" are one supplier.
List<SupplierBalance> supplierBalances(Iterable<SupplierPurchase> all) {
  final by = <String, List<SupplierPurchase>>{};
  final shown = <String, String>{};
  for (final p in all) {
    final k = _norm(p.supplier);
    if (k.isEmpty) continue;
    by.putIfAbsent(k, () => []).add(p);
    shown.putIfAbsent(k, () => p.supplier.trim());
  }
  final out =
      [
        for (final e in by.entries)
          SupplierBalance(
            name: shown[e.key]!,
            purchases: [...e.value]
              ..sort((a, b) => b.boughtAt.compareTo(a.boughtAt)),
          ),
      ]..sort((a, b) {
        final c = b.due.compareTo(a.due);
        return c != 0
            ? c
            : a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
  return out;
}

/// [balances] and, after them, every supplier on the shop's list ([names])
/// with no purchase yet, in name order, so a supplier added with the form
/// is on the Suppliers page before anything is bought from them. A name
/// already on [balances] (case and spacing ignored) is not added twice.
List<SupplierBalance> withListedSuppliers(
  List<SupplierBalance> balances,
  Iterable<String> names,
) {
  final have = {for (final b in balances) _norm(b.name)};
  final more = <SupplierBalance>[];
  for (final n in names) {
    final k = _norm(n);
    if (k.isEmpty || !have.add(k)) continue;
    more.add(SupplierBalance(name: n.trim(), purchases: const []));
  }
  more.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return [...balances, ...more];
}

/// [balances] with what is still to pay each supplier for phones ([owed]: the
/// supplier on each phone and what is owed on it, 0 once paid), as their own
/// page adds it. A supplier who only ever sold the shop phones joins the list.
/// The most owed first, the rest in the order they were in.
List<SupplierBalance> withPhonesOwed(
  List<SupplierBalance> balances,
  Iterable<(String supplier, num owed)> phones,
) {
  final owed = <String, num>{};
  final names = <String>[];
  for (final (supplier, amount) in phones) {
    final k = _norm(supplier);
    if (k.isEmpty) continue;
    names.add(supplier);
    owed[k] = (owed[k] ?? 0) + amount;
  }
  final out = [
    for (final b in withListedSuppliers(balances, names))
      SupplierBalance(
        name: b.name,
        purchases: b.purchases,
        phonesDue: roundMoney(owed[_norm(b.name)] ?? 0),
      ),
  ];
  return [
    ...[
      for (final b in out)
        if (b.allDue > 0) b,
    ]..sort((a, b) {
      final c = b.allDue.compareTo(a.allDue);
      return c != 0 ? c : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    }),
    for (final b in out)
      if (b.allDue <= 0) b,
  ];
}

/// What the shop owes all its suppliers together.
num totalOwedToSuppliers(Iterable<SupplierPurchase> all) =>
    roundMoney(all.fold<num>(0, (t, p) => t + p.due));

/// Payments to suppliers inside [range]: money out, each on its own day.
Iterable<(SupplierPurchase, SupplierPayment)> supplierPaymentsIn(
  Iterable<SupplierPurchase> all,
  DateRange range,
) sync* {
  for (final p in all) {
    for (final pay in p.payments) {
      if (range.contains(pay.at)) yield (p, pay);
    }
  }
}
