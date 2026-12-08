import '../inventory/imei.dart';
import '../inventory/second_hand_device.dart';
import '../products/product.dart';

/// WHAT A SCAN AT THE TOP OF A NEW SALE PUTS ON THE BILL
///
/// The scan row on the bill step (owner's pick B, 2026-12-08) reads one
/// barcode and the thing goes straight onto the bill: a phone on the shelf
/// by its IMEI (either SIM) or its shop label, or a product by its SKU or
/// shop label. Only a phone that can still be sold is offered; a product is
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
  if (digits.isNotEmpty) {
    for (final d in devices) {
      if (!d.isSellable) continue;
      if (normalizeImei(d.imei) == digits ||
          (d.imei2.isNotEmpty && normalizeImei(d.imei2) == digits) ||
          (d.labelNumber != null && '${d.labelNumber}' == digits)) {
        return BillScanHandset(d);
      }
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
  return BillScanNothing(code);
}
