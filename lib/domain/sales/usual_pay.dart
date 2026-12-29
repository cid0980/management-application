/// THE SHOP'S USUAL WAY TO PAY (owner, 2026-12-29: "Build it")
///
/// The owner picks one in Settings, and every pay box in the app starts on
/// it, so staff stop tapping Cash on every bill. Anyone can still tap another
/// way. The amount boxes still start empty. Split and Finance are never the
/// start, and a way already saved on a record being edited always wins.
///
/// Stored with the shop's settings (`usualPay`): '' (pick each time, the
/// default and how every shop starts), 'Cash', 'UPI', 'Debit' (a debit card)
/// or 'Credit' (a credit card). "Credit" means paid by credit card: money not
/// paid stays due, as before, and is never the usual way.
library;

/// The values the setting can hold, besides '' (pick each time).
const List<String> kUsualPays = ['Cash', 'UPI', 'Debit', 'Credit'];

/// Where a pay box starts: the way, and by card the kind of card.
typedef UsualPay = ({String method, String? cardKind});

/// A stored value read safely: anything that is not one of [kUsualPays]
/// (an old shop with no such key, a value from a newer build) is ''.
String usualPayFrom(Object? stored) =>
    stored is String && kUsualPays.contains(stored) ? stored : '';

/// The setting as a way and a card kind: Cash and UPI as they are, a debit
/// or credit card as Card with its kind. Null for '' (pick each time).
UsualPay? usualPayOf(String setting) => switch (setting) {
  'Cash' => (method: 'Cash', cardKind: null),
  'UPI' => (method: 'UPI', cardKind: null),
  'Debit' => (method: 'Card', cardKind: 'Debit'),
  'Credit' => (method: 'Card', cardKind: 'Credit'),
  _ => null,
};

/// Where a place that offers [ways] starts: the setting, only when its way
/// is one of them (change given back takes only Cash or UPI, so a shop on
/// Debit card starts that one on nothing). Null: nothing is picked.
UsualPay? usualPayFor(String setting, {required Iterable<String> ways}) {
  final usual = usualPayOf(setting);
  if (usual == null || !ways.contains(usual.method)) return null;
  return usual;
}
