import '../common/money.dart';
import '../inventory/purchase_costing.dart' show asAmount;

/// RAW MATERIAL FOR A REPAIR, BOUGHT FROM A SUPPLIER
///
/// One supplier and what was paid there for this job (owner, 2026-12-29). A
/// job can have several. A record only: it adds nothing to what the shop
/// owes that supplier and nothing to the cash book.
class RawBuy {
  const RawBuy({required this.supplier, required this.amount});

  final String supplier;
  final num amount;

  factory RawBuy.fromMap(Map<String, Object?> m) => RawBuy(
    supplier: (m['supplier'] ?? '').toString().trim(),
    amount: asAmount(m['amount']),
  );

  Map<String, Object?> toMap() => {'supplier': supplier, 'amount': amount};

  @override
  bool operator ==(Object other) =>
      other is RawBuy && other.supplier == supplier && other.amount == amount;

  @override
  int get hashCode => Object.hash(supplier, amount);
}

/// The raw material cost when it was bought from [buys]: their sum.
num rawBuysTotal(Iterable<RawBuy> buys) =>
    roundMoney(buys.fold<num>(0, (t, b) => t + b.amount));

/// A stored list, or none when it does not add up to [cost]: an app from
/// before this changed the cost on its own, so the list is out of date.
List<RawBuy> readRawBuys(Object? stored, num cost) {
  if (stored is! Iterable) return const [];
  final buys = [
    for (final e in stored)
      if (e is Map)
        if (RawBuy.fromMap(Map<String, Object?>.from(e)) case final b
            when b.supplier.isNotEmpty && b.amount > 0)
          b,
  ];
  return rawBuysTotal(buys) == roundMoney(cost) ? buys : const [];
}

/// A supplier's name as jobs are looked up by it: case and extra spaces do
/// not count (sameSupplierName).
String rawSupplierKey(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// What a job's costs become: the cost, and who it was bought from. [cost]
/// and [from] null are left as [now] has them. A list decides the cost; a
/// cost typed on its own takes a list off that no longer adds up to it.
({num? cost, List<RawBuy>? from}) rawCostWrite({
  required num? cost,
  required List<RawBuy>? from,
  required List<RawBuy> now,
}) {
  if (from != null && from.isNotEmpty) {
    return (cost: rawBuysTotal(from), from: from);
  }
  if (from == null && cost != null && now.isNotEmpty) {
    return (
      cost: cost,
      from: rawBuysTotal(now) == roundMoney(cost) ? null : const [],
    );
  }
  return (cost: cost, from: from);
}

/// The two keys a job keeps its raw material suppliers under: the list, and
/// their names alone, so a supplier's page can find its jobs. Written when
/// empty too, so taking them off clears them.
Map<String, Object?> rawBuysMap(List<RawBuy> buys) => {
  'rawMaterialFrom': [for (final b in buys) b.toMap()],
  'rawMaterialSuppliers': [
    ...{for (final b in buys) rawSupplierKey(b.supplier)},
  ],
};
