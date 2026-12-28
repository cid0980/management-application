import '../inventory/imei.dart';
import '../inventory/second_hand_device.dart';
import '../products/product.dart';

/// WHAT A SCAN AT THE TOP OF A NEW SALE PUTS ON THE BILL
///
/// The scan row on the bill step (owner's pick B, 2026-12-08) reads one
/// barcode and the thing goes straight onto the bill: a phone on the shelf
/// by its IMEI (either SIM) or its shop label, or a product by its SKU or
/// shop label. Only a phone that can still be sold is offered (one that
/// cannot says why, [BillScanNotSellable]); a product is
/// found even when the shelf count says none, so the quantity sheet can say
/// so in words rather than the scan saying "not found".
sealed class BillScan {
  const BillScan();
}

class BillScanHandset extends BillScan {
  const BillScanHandset(this.device);
  final SecondHandDevice device;
}

class BillScanProduct extends BillScan {
  const BillScanProduct(this.product);
  final Product product;
}

/// A phone in the shop answers to this code, but it cannot be sold now: on
/// the bench, waiting for its price, or sold already. Said as that, not as
/// "nothing has this code", or the phone is entered again as a new one.
class BillScanNotSellable extends BillScan {
  const BillScanNotSellable(this.device);
  final SecondHandDevice device;
}

/// Nothing in the shop answers to this code.
class BillScanNothing extends BillScan {
  const BillScanNothing(this.code);
  final String code;
}

BillScan findForBill(
  String raw, {
  required Iterable<SecondHandDevice> devices,
  required Iterable<Product> products,
}) {
  final code = raw.trim();
  final digits = normalizeImei(code);
  if (code.isEmpty) return BillScanNothing(code);
  // Either IMEI by the one rule (14, 15 or 16 digits are the same phone;
  // imei.dart, flow review #26), or the phone's own sticker number.
  bool isThis(SecondHandDevice d) =>
      sameImeiNumber(d.imei, code) ||
      sameImeiNumber(d.imei2, code) ||
      (d.labelNumber != null && '${d.labelNumber}' == digits);
  // A phone that cannot be sold now: kept to say why, after a phone that can
  // and a product have had their turn.
  SecondHandDevice? notNow;
  if (digits.isNotEmpty) {
    for (final d in devices) {
      if (!isThis(d)) continue;
      if (d.isSellable) return BillScanHandset(d);
      notNow ??= d;
    }
  }
  final lower = code.toLowerCase();
  for (final p in products) {
    if ((p.sku.trim().isNotEmpty && p.sku.trim().toLowerCase() == lower) ||
        (digits.isNotEmpty &&
            p.labelNumber != null &&
            '${p.labelNumber}' == digits)) {
      return BillScanProduct(p);
    }
  }
  if (notNow != null) return BillScanNotSellable(notNow);
  return BillScanNothing(code);
}
