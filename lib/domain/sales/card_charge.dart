import '../common/money.dart';

/// CARD CHARGE (owner, 2026-12-22)
///
/// A customer paying by card pays a little on top: the shop's rate for a
/// debit or a credit card (Settings), on the part paid by card only. Cash
/// and UPI are never charged. Every card payment counts: at the counter, a
/// repair's advance, a down payment, a balance collected later.

/// The two kinds of card, as stored on a bill or a repair.
const List<String> kCardKinds = ['Debit', 'Credit'];

/// The charge on [cardAmount] paid by card at [pct] per cent, in rupees.
/// Nothing when there is no rate or nothing paid by card.
num cardChargeFor(num cardAmount, num pct) {
  if (pct <= 0 || cardAmount <= 0) return 0;
  return roundMoney(cardAmount * pct / 100);
}

/// One line of card charge: what kind of card, at what rate, how much.
typedef CardChargeLine = ({String kind, num pct, num amount});

/// [lines] with the same card and rate added up, nothing left at zero.
/// A charge given back under one card also comes off the others: money back
/// is one payment, whichever cards it first came in by.
List<CardChargeLine> addUpCardCharges(Iterable<CardChargeLine> lines) {
  final sums = <(String, num), num>{};
  for (final l in lines) {
    final key = (l.kind, l.pct);
    sums[key] = roundMoney((sums[key] ?? 0) + l.amount);
  }
  var back = -sums.values.where((v) => v < 0).fold<num>(0, (t, v) => t + v);
  final out = <CardChargeLine>[];
  for (final e in sums.entries) {
    if (e.value <= 0) continue;
    final off = back < e.value ? back : e.value;
    back = roundMoney(back - off);
    final left = roundMoney(e.value - off);
    if (left > 0) out.add((kind: e.key.$1, pct: e.key.$2, amount: left));
  }
  return out;
}

/// A per cent as people write it: 2.5, not 2.50; 2, not 2.0.
String pctText(num v) => v == v.truncate() ? '${v.truncate()}' : '$v';
