import '../common/money.dart';

/// CARD CHARGE (owner, 2026-12-22)
///
/// A customer paying by card pays a little on top: the shop's rate for a
/// debit or a credit card (Settings), on the part paid by card only. Cash
/// and UPI are never charged, nor a repair's advance.

/// The two kinds of card, as stored on a bill or a repair.
const List<String> kCardKinds = ['Debit', 'Credit'];

/// The charge on [cardAmount] paid by card at [pct] per cent, in rupees.
/// Nothing when there is no rate or nothing paid by card.
num cardChargeFor(num cardAmount, num pct) {
  if (pct <= 0 || cardAmount <= 0) return 0;
  return roundMoney(cardAmount * pct / 100);
}

/// A per cent as people write it: 2.5, not 2.50; 2, not 2.0.
String pctText(num v) => v == v.truncate() ? '${v.truncate()}' : '$v';
