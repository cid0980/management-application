/// A PHONE GIVEN IN EXCHANGE ON A BILL (owner, 2026-12-29)
///
/// The customer buys a mobile and hands their old one over: what the shop
/// pays for the old one comes off what they pay. It is a PAYMENT, not a
/// discount: the bill's total and its profit stay as they are, and the old
/// phone goes into Mobiles at that price.
///
/// The two records agree through the seller payments on the old phone: when
/// the bill is finished, the part that paid it is an [kExchangeWay] payment
/// naming the bill, so the seller is owed nothing for it, and it is never
/// money in the cash book on either side. Until then the old phone is in
/// Mobiles as "not paid yet".
library;

import '../common/money.dart';
import '../inventory/purchase_costing.dart' show asAmount;
import '../inventory/second_hand_device.dart';
import 'sale.dart';

/// What happens to the old phone when its bill is cancelled.
const String kExchangeReturned = 'returned';
const String kExchangeKept = 'kept';

/// The ways the part of the old phone's price above the bill can go to the
/// customer.
const List<String> kExchangeExtraWays = ['Cash', 'UPI', kWalletWay];

/// The old phone on a bill.
class ExchangePhone {
  const ExchangePhone({
    required this.phoneId,
    required this.title,
    required this.value,
    this.imei = '',
    this.extraWay = '',
    this.onCancel = '',
  });

  /// [device] as it goes on a bill: at what the shop still owes for it.
  factory ExchangePhone.of(SecondHandDevice device) => ExchangePhone(
    phoneId: device.id,
    title: device.title,
    imei: device.imei,
    value: device.owedToSeller,
  );

  /// Its record in `second_hand_mobiles`.
  final String phoneId;
  final String title;
  final String imei;

  /// What the shop pays for it.
  final num value;

  /// How the part above the bill was given to the customer: 'Cash', 'UPI'
  /// or 'Wallet'. Empty when the bill took all of it.
  final String extraWay;

  /// The bill was cancelled: [kExchangeReturned] (the old phone went back)
  /// or [kExchangeKept] (the shop keeps it and owes the customer its price).
  final String onCancel;

  ExchangePhone copyWith({
    String? title,
    String? imei,
    num? value,
    String? extraWay,
    String? onCancel,
  }) => ExchangePhone(
    phoneId: phoneId,
    title: title ?? this.title,
    imei: imei ?? this.imei,
    value: value ?? this.value,
    extraWay: extraWay ?? this.extraWay,
    onCancel: onCancel ?? this.onCancel,
  );

  /// Null when [raw] names no phone (every bill from before exchanges).
  static ExchangePhone? from(Object? raw) {
    if (raw is! Map) return null;
    final id = (raw['phoneId'] ?? '').toString().trim();
    if (id.isEmpty) return null;
    return ExchangePhone(
      phoneId: id,
      title: (raw['title'] ?? '').toString(),
      imei: (raw['imei'] ?? '').toString(),
      value: asAmount(raw['value']),
      extraWay: (raw['extraWay'] ?? '').toString(),
      onCancel: (raw['onCancel'] ?? '').toString(),
    );
  }

  Map<String, Object?> toMap() => {
    'phoneId': phoneId,
    'title': title,
    'imei': imei,
    'value': value,
    'extraWay': extraWay,
    'onCancel': onCancel,
  };
}

/// Why the bill cannot take this old phone now, or null when it can: its
/// record is gone, it went back, or its seller was paid some other way (or
/// by another bill) since.
String? exchangeProblem(Sale sale, SecondHandDevice? device) {
  final old = sale.exchange;
  if (old == null) return null;
  if (device == null) return 'the record is gone';
  if (device.givenBack) return 'given back to the customer';
  final paid = device.paymentsToSeller
      .where((p) => p.saleId != sale.id)
      .fold<num>(0, (t, p) => t + p.amount);
  return roundMoney(device.purchasePrice - paid) < old.value
      ? 'already paid for'
      : null;
}

/// The old phone's seller payments that [sale] stands for, as the bill is
/// now. A finished bill: the part that paid it, and the part above it by the
/// way it was given. Cancelled and kept: only what was really handed over.
/// Cancelled and given back: the same, and the customer hands the extra
/// back.
List<SellerPayment> exchangePayments(Sale sale) {
  final old = sale.exchange;
  if (old == null || !(sale.completed || sale.cancelled)) return const [];
  // A draft that was cancelled never paid for anything.
  if (sale.completedAt == null) return const [];
  final extra = sale.exchangeExtra;
  final way = old.extraWay.isEmpty ? 'Cash' : old.extraWay;
  final kept = sale.cancelled && old.onCancel != kExchangeReturned;
  final returned = sale.cancelled && old.onCancel == kExchangeReturned;
  return [
    if (sale.exchangePays > 0 && !kept)
      SellerPayment(
        amount: sale.exchangePays,
        method: kExchangeWay,
        at: sale.completedAt,
        saleId: sale.id,
      ),
    if (extra > 0)
      SellerPayment(
        amount: extra,
        method: way,
        at: sale.completedAt,
        saleId: sale.id,
      ),
    if (extra > 0 && returned)
      SellerPayment(
        amount: -extra,
        method: way,
        at: sale.cancelledAt,
        saleId: sale.id,
      ),
  ];
}

/// The old phone went back to the customer with this bill's cancel.
bool exchangeGivenBack(Sale sale) =>
    sale.cancelled &&
    sale.completedAt != null &&
    sale.exchange?.onCancel == kExchangeReturned;

/// What the extra comes to on the customer's wallet for this bill.
num exchangeOnWallet(Sale sale) =>
    sale.completedAt != null &&
        sale.exchange?.extraWay == kWalletWay &&
        !exchangeGivenBack(sale)
    ? sale.exchangeExtra
    : 0;

/// Whether [device] still has to be brought in line with [sale]: the phone
/// lost its connection between the two writes.
bool exchangeUnsettled(Sale sale, SecondHandDevice device) {
  final old = sale.exchange;
  if (old == null || old.phoneId != device.id) return false;
  if (sale.completedAt == null) return false;
  if (exchangeGivenBack(sale) != device.givenBack) return !device.givenBack;
  final wanted = exchangePayments(sale);
  final there = [
    for (final p in device.sellerPayments ?? const <SellerPayment>[])
      if (p.saleId == sale.id) p,
  ];
  if (wanted.length != there.length) return true;
  for (var i = 0; i < wanted.length; i++) {
    if (wanted[i].amount != there[i].amount ||
        wanted[i].method != there[i].method) {
      return true;
    }
  }
  return false;
}

/// [device]'s seller payments with [sale]'s own put as they should be, and
/// everybody else's left alone. Null when nothing changes.
List<SellerPayment>? withExchangePayments(SecondHandDevice device, Sale sale) =>
    !exchangeUnsettled(sale, device)
    ? null
    : [
        for (final p in device.paymentsToSeller)
          if (p.saleId != sale.id) p,
        ...exchangePayments(sale),
      ];

/// The customer's phones the shop has not paid for yet: one bought for an
/// exchange that was then closed is picked again, not typed in twice.
/// [taken]: the old phones already on another bill.
List<SecondHandDevice> phonesToExchange(
  Iterable<SecondHandDevice> all, {
  required String customerId,
  required bool Function(String phone) samePhone,
  Set<String> taken = const {},
}) => [
  for (final d in all)
    if (!d.isSold &&
        d.owedToSeller > 0 &&
        !taken.contains(d.id) &&
        (samePhone(d.sellerPhone) ||
            customerId.isNotEmpty && d.sellerCustomerId == customerId))
      d,
];
