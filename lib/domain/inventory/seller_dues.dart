/// WHAT THE SHOP STILL OWES SELLERS
///
/// A phone bought with an advance is paid for in pieces. What is left is
/// [SecondHandDevice.owedToSeller]; this groups it by seller for Home and
/// the list behind it, so the one rule (price less what was handed over) is
/// in one place and the phone page, Reports and Home cannot disagree.
library;

import 'second_hand_device.dart';

/// One seller, and the phones the shop has not finished paying them for.
class SellerDue {
  const SellerDue({
    required this.key,
    required this.name,
    required this.phone,
    required this.phones,
  });

  /// The same seller across phones: their customer record, else their
  /// number, else their name.
  final String key;
  final String name;
  final String phone;

  /// Newest purchase first (owner, 2026-12-22); [since] says how long the
  /// oldest has waited.
  final List<SecondHandDevice> phones;

  num get owed => phones.fold<num>(0, (t, d) => t + d.owedToSeller);

  DateTime? get since {
    DateTime? oldest;
    for (final d in phones) {
      final at = d.purchasedAt ?? d.createdAt;
      if (at == null) continue;
      if (oldest == null || at.isBefore(oldest)) oldest = at;
    }
    return oldest;
  }
}

String _keyOf(SecondHandDevice d) {
  final id = d.sellerCustomerId;
  if (id != null && id.isNotEmpty) return 'c:$id';
  final phone = d.sellerPhone.trim();
  if (phone.isNotEmpty) return 'p:$phone';
  return 'n:${d.sellerName.trim().toLowerCase()}';
}

/// Every seller still owed something, the most owed first. A phone counts
/// whether it is still in stock or already sold: the money is owed either
/// way.
List<SellerDue> sellerDues(Iterable<SecondHandDevice> all) {
  final byKey = <String, List<SecondHandDevice>>{};
  for (final d in all) {
    if (d.owedToSeller <= 0) continue;
    byKey.putIfAbsent(_keyOf(d), () => []).add(d);
  }
  final out = [
    for (final e in byKey.entries)
      SellerDue(
        key: e.key,
        name: e.value
            .map((d) => d.sellerName.trim())
            .firstWhere((n) => n.isNotEmpty, orElse: () => ''),
        phone: e.value
            .map((d) => d.sellerPhone.trim())
            .firstWhere((n) => n.isNotEmpty, orElse: () => ''),
        phones: [...e.value]
          ..sort((a, b) {
            final x = a.purchasedAt ?? a.createdAt ?? DateTime(0);
            final y = b.purchasedAt ?? b.createdAt ?? DateTime(0);
            return y.compareTo(x);
          }),
      ),
  ]..sort((a, b) => b.owed.compareTo(a.owed));
  return out;
}

/// Everything owed, across sellers.
num totalOwedToSellers(Iterable<SellerDue> dues) =>
    dues.fold<num>(0, (t, d) => t + d.owed);
