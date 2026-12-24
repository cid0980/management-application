/// ONE LINE ON A BILL
///
/// A line is either a handset out of second-hand stock, a product off the
/// shelf, or something typed in by hand. The source matters, because it
/// decides what happens to stock when the sale completes:
///
/// - a **second-hand** line marks that one handset sold; there is only ever
///   one of it, so the quantity is fixed at 1;
/// - a **product** line brings the stock count down by the quantity;
/// - a **manual** line touches nothing. A fitting charge, a screen guard out
///   of the drawer nobody counts, a round-off.
///
/// The price is copied onto the line rather than read from the stock record at
/// bill time. A price corrected next week must not change a bill already
/// given to a customer.
library;

import '../inventory/purchase_costing.dart' show asAmount;

enum LineSource {
  /// A used handset. One of it, by definition.
  secondHand,

  /// New goods with a stock count.
  product,

  /// Typed in. Touches no stock.
  manual,

  /// A repair job handed back on this bill (owner, 2026-12-24): its charge
  /// is the line, [SaleItem.recordId] is the job and [SaleItem.paidBefore]
  /// the advance already taken on it. Touches no stock; completing the bill
  /// hands the phone back.
  repair,
}

class SaleItem {
  const SaleItem({
    required this.description,
    required this.unitPrice,
    this.quantity = 1,
    this.discount = 0,
    this.source = LineSource.manual,
    this.recordId,
    this.imei,
    this.labelNumber,
    this.costPrice = 0,
    this.ownDiscount,
    this.paidBefore = 0,
    this.discountReason = '',
  });

  final String description;

  /// Copied at bill time, on purpose. See the library note.
  final num unitPrice;

  final int quantity;

  /// Taken off this line's total, in rupees rather than a percentage: the
  /// counter haggles in rupees.
  final num discount;

  final LineSource source;

  /// The stock record this line came from, for the write that happens when the
  /// sale completes. Null on a manual line.
  final String? recordId;

  /// Printed on the invoice for a handset, because the IMEI is what a warranty
  /// claim is made against.
  final String? imei;

  final int? labelNumber;

  /// What one piece cost the shop, copied from the product when the line was
  /// put on the bill, so the bill's profit stays what it was on the day even
  /// if the cost price changes later. 0 on manual and second-hand lines, and
  /// on product lines saved before it was kept (read those as "not known").
  final num costPrice;

  /// The discount typed on this line by hand, kept on a bill with a discount
  /// group on it: [discount] is the larger of it and the group's percent.
  /// Kept so a draft reopened with its group taken off gives back exactly
  /// this, even when the group's percent changed or the group is gone
  /// (R-41). Null on lines saved before it was kept, and on bills with no
  /// group (there it is [discount]).
  final num? ownDiscount;

  /// A repair line only: the advance the customer already paid on the job,
  /// copied when the line was put on the bill. It is part of what the bill
  /// counts as paid, never money taken at the counter again (see
  /// [Sale.repairAdvance]). 0 on every other line.
  final num paidBefore;

  /// Why this line's price was lowered or a discount put on it, and who
  /// may ask (owner, 2026-12-24): the bill-wide discount had a reason, a
  /// line's had none. '' on lines saved before.
  final String discountReason;

  /// This line is a repair job.
  bool get isRepair => source == LineSource.repair;

  /// A used handset is one of one. Anything claiming otherwise is a mistake
  /// the line itself can correct.
  int get effectiveQuantity =>
      source == LineSource.secondHand || source == LineSource.repair
      ? 1
      : (quantity < 1 ? 1 : quantity);

  num get gross => unitPrice * effectiveQuantity;

  /// Never below zero: a discount bigger than the line is a typo, and a
  /// negative line total would quietly pay the customer.
  num get total {
    final net = gross - discount;
    return net < 0 ? 0 : net;
  }

  /// The discount is larger than the line. Flagged rather than silently
  /// clamped, so the counter sees it.
  bool get discountExceedsLine => discount > gross;

  /// Whether completing the sale has to write to stock for this line.
  bool get movesStock =>
      source == LineSource.secondHand || source == LineSource.product;

  SaleItem copyWith({
    String? description,
    num? unitPrice,
    int? quantity,
    num? discount,
    String? imei,
    int? labelNumber,
    String? discountReason,
  }) => SaleItem(
    description: description ?? this.description,
    unitPrice: unitPrice ?? this.unitPrice,
    quantity: quantity ?? this.quantity,
    discount: discount ?? this.discount,
    source: source,
    recordId: recordId,
    imei: imei ?? this.imei,
    labelNumber: labelNumber ?? this.labelNumber,
    costPrice: costPrice,
    ownDiscount: ownDiscount,
    paidBefore: paidBefore,
    discountReason: discountReason ?? this.discountReason,
  );

  /// The same line with [cost] as its cost price per piece.
  SaleItem withCostPrice(num cost) => SaleItem(
    description: description,
    unitPrice: unitPrice,
    quantity: quantity,
    discount: discount,
    source: source,
    recordId: recordId,
    imei: imei,
    labelNumber: labelNumber,
    costPrice: cost,
    ownDiscount: ownDiscount,
    paidBefore: paidBefore,
    discountReason: discountReason,
  );

  /// The same line with [own] as the discount typed on it by hand; null
  /// keeps none.
  SaleItem withOwnDiscount(num? own) => SaleItem(
    description: description,
    unitPrice: unitPrice,
    quantity: quantity,
    discount: discount,
    source: source,
    recordId: recordId,
    imei: imei,
    labelNumber: labelNumber,
    costPrice: costPrice,
    ownDiscount: own,
    paidBefore: paidBefore,
    discountReason: discountReason,
  );

  /// The same line with [advance] as what was already paid on its job.
  SaleItem withPaidBefore(num advance) => SaleItem(
    description: description,
    unitPrice: unitPrice,
    quantity: quantity,
    discount: discount,
    source: source,
    recordId: recordId,
    imei: imei,
    labelNumber: labelNumber,
    costPrice: costPrice,
    ownDiscount: ownDiscount,
    paidBefore: advance,
    discountReason: discountReason,
  );

  /// The same line at another price (a repair's price changed on its page
  /// while the bill was kept, flow review #14).
  SaleItem withUnitPrice(num price) => SaleItem(
    description: description,
    unitPrice: price,
    quantity: quantity,
    discount: discount,
    source: source,
    recordId: recordId,
    imei: imei,
    labelNumber: labelNumber,
    costPrice: costPrice,
    ownDiscount: ownDiscount,
    paidBefore: paidBefore,
    discountReason: discountReason,
  );

  Map<String, Object?> toMap() => {
    'description': description,
    'unitPrice': unitPrice,
    'quantity': quantity,
    'discount': discount,
    'source': source.name,
    'recordId': recordId,
    'imei': imei,
    'labelNumber': labelNumber,
    'costPrice': costPrice,
    // Only when there is one: the lines of a bill with no group stay as
    // they were written.
    if (ownDiscount != null) 'ownDiscount': ownDiscount,
    // Only on a repair line with an advance.
    if (paidBefore > 0) 'paidBefore': paidBefore,
    if (discountReason.isNotEmpty) 'discountReason': discountReason,
  };

  static SaleItem fromMap(Map<String, Object?> map) => SaleItem(
    description: (map['description'] ?? '').toString().trim(),
    unitPrice: asAmount(map['unitPrice'] ?? map['price']),
    quantity: _int(map['quantity']) ?? 1,
    discount: asAmount(map['discount']),
    source: switch ((map['source'] ?? '').toString()) {
      'secondHand' || 'second_hand' => LineSource.secondHand,
      'product' => LineSource.product,
      'repair' => LineSource.repair,
      _ => LineSource.manual,
    },
    recordId: map['recordId'] as String?,
    imei: map['imei'] as String?,
    labelNumber: _int(map['labelNumber']),
    // Missing on lines saved before it was kept.
    costPrice: asAmount(map['costPrice']),
    // Missing on lines saved before it was kept, and with no group.
    ownDiscount: map['ownDiscount'] == null
        ? null
        : asAmount(map['ownDiscount']),
    paidBefore: asAmount(map['paidBefore']),
    discountReason: (map['discountReason'] ?? '').toString().trim(),
  );

  static int? _int(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim());
    return null;
  }
}

/// What the lines add up to before payment.
class BillTotals {
  const BillTotals({
    required this.gross,
    required this.discount,
    required this.total,
    required this.lineCount,
  });

  final num gross;
  final num discount;
  final num total;
  final int lineCount;
}

/// [billDiscount]: a discount on the whole bill, in rupees (fix prompt 108,
/// B8). Capped at what the lines come to: it never takes the bill below
/// zero, and never raises it.
BillTotals billTotals(Iterable<SaleItem> items, {num billDiscount = 0}) {
  num gross = 0;
  num discount = 0;
  num total = 0;
  var count = 0;
  for (final item in items) {
    gross += item.gross;
    // The discount as it actually applied, not as it was typed: a discount
    // bigger than the line cannot take money off the rest of the bill.
    discount += item.gross - item.total;
    total += item.total;
    count++;
  }
  final whole = billDiscount <= 0
      ? 0
      : (billDiscount > total ? total : billDiscount);
  return BillTotals(
    gross: gross,
    discount: discount + whole,
    total: total - whole,
    lineCount: count,
  );
}
