/// WHAT THE SHOP ALREADY HAS FOR A SCANNED CODE
///
/// Every scan of a phone first asks the shop's own records, and only then the
/// model table (owner, 2026-12-24: "show the mobile if the handset is in the
/// shop, if not show Buy"). A phone that is here opens its own page; one the
/// shop had before, or fixed before, is named; a product's barcode finds the
/// product. Nothing found is the only case where Buy leads.
///
/// Both IMEI slots of a phone count. A 14-digit IMEI (no check digit) and a
/// 16-digit IMEISV are the same phone as the 15-digit number: the first 14
/// digits are what identify it.
library;

import '../inventory/imei.dart';
import '../inventory/second_hand_device.dart';
import '../products/product.dart';
import '../service/service_order.dart';

class ShopMatch {
  const ShopMatch({
    this.inShop,
    this.hadBefore = const [],
    this.repairs = const [],
    this.product,
  });

  /// The phone with this number that is in the shop now (in stock, on the
  /// bench, waiting for a price). Null when none is.
  final SecondHandDevice? inShop;

  /// Earlier records of this phone that were sold, newest first.
  final List<SecondHandDevice> hadBefore;

  /// Repairs on a phone with this IMEI, newest first.
  final List<ServiceOrder> repairs;

  /// The product whose barcode (SKU) or shop label this is.
  final Product? product;

  bool get isEmpty =>
      inShop == null && hadBefore.isEmpty && repairs.isEmpty && product == null;
}

/// The digits that identify a phone: the first 14 of an IMEI. Empty when the
/// code is not an IMEI.
String _phoneKey(String raw) {
  final n = normalizeImei(raw);
  if (n.length < 14 || n.length > 16) return '';
  return n.substring(0, 14);
}

/// Whether [stored] (an IMEI box on a record) is the phone [key] names.
bool sameImei(String stored, String key) =>
    key.isNotEmpty && _phoneKey(stored) == key;

/// Whether [d] carries the IMEI [code] in either slot.
bool phoneHasImei(SecondHandDevice d, String code) {
  final key = _phoneKey(code);
  return sameImei(d.imei, key) || sameImei(d.imei2, key);
}

DateTime _bought(SecondHandDevice d) =>
    d.soldAt ??
    d.purchasedAt ??
    d.createdAt ??
    DateTime.fromMillisecondsSinceEpoch(0);

DateTime _taken(ServiceOrder o) =>
    o.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

/// What the shop has for [raw]: a phone by either IMEI, repairs by IMEI, a
/// product by its barcode or shop label.
ShopMatch findInShop(
  String raw, {
  Iterable<SecondHandDevice> devices = const [],
  Iterable<ServiceOrder> repairs = const [],
  Iterable<Product> products = const [],
}) {
  final code = raw.trim();
  if (code.isEmpty) return const ShopMatch();
  final key = _phoneKey(code);
  SecondHandDevice? here;
  final sold = <SecondHandDevice>[];
  final jobs = <ServiceOrder>[];
  if (key.isNotEmpty) {
    final seen = <String>{};
    for (final d in devices) {
      if (!seen.add(d.id)) continue;
      if (!sameImei(d.imei, key) && !sameImei(d.imei2, key)) continue;
      if (d.isSold) {
        sold.add(d);
      } else if (here == null || _bought(d).isAfter(_bought(here))) {
        here = d;
      }
    }
    final seenJobs = <String>{};
    for (final o in repairs) {
      if (!seenJobs.add(o.id)) continue;
      if (sameImei(o.imei, key)) jobs.add(o);
    }
  }
  sold.sort((a, b) => _bought(b).compareTo(_bought(a)));
  jobs.sort((a, b) => _taken(b).compareTo(_taken(a)));
  Product? product;
  final lower = code.toLowerCase();
  final digits = normalizeImei(code);
  for (final p in products) {
    final sku = p.sku.trim().toLowerCase();
    if ((sku.isNotEmpty && sku == lower) ||
        (digits.isNotEmpty &&
            digits == code &&
            p.labelNumber != null &&
            '${p.labelNumber}' == digits)) {
      product = p;
      break;
    }
  }
  return ShopMatch(
    inShop: here,
    hadBefore: sold,
    repairs: jobs,
    product: product,
  );
}

/// The brand and model the shop's own records give for an IMEI: the phone
/// here, a phone it had, or a repair, newest first. The shop's record is what
/// was checked in the hand, so it is a better guess than the model table.
/// Null when no record names a model.
({String brand, String model})? shopModelFor(ShopMatch match) {
  final phones = [?match.inShop, ...match.hadBefore];
  for (final d in phones) {
    if (d.brand.trim().isNotEmpty || d.model.trim().isNotEmpty) {
      return (brand: d.brand.trim(), model: d.model.trim());
    }
  }
  for (final o in match.repairs) {
    if (o.brand.trim().isNotEmpty || o.model.trim().isNotEmpty) {
      return (brand: o.brand.trim(), model: o.model.trim());
    }
  }
  return null;
}
