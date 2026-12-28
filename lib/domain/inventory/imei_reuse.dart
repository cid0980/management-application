/// THE SAME IMEI, AGAIN (fix prompt 108, B7)
///
/// A phone the shop sold can come back: bought again, it is a new record with
/// a new label, and the old record and its bill stay as they are. A number
/// that is on a phone still in the shop (in stock, being repaired, on the
/// bench) is refused, as before. Both IMEI slots count, either way round.
library;

import 'imei.dart';
import 'second_hand_device.dart';

/// Both IMEIs of [d], each as the one rule reads it (`imeiKey`: 14, 15 and
/// 16 digits, spaces or dashes, are the same phone; flow review #26).
Set<String> _numbers(SecondHandDevice d) => {
  if (imeiKey(d.imei).isNotEmpty) imeiKey(d.imei),
  if (imeiKey(d.imei2).isNotEmpty) imeiKey(d.imei2),
};

/// The other records that share an IMEI with [d], newest first.
List<SecondHandDevice> sameImeiAs(
  SecondHandDevice d,
  Iterable<SecondHandDevice> all,
) {
  final mine = _numbers(d);
  if (mine.isEmpty) return const [];
  return [
    for (final x in all)
      if (x.id != d.id && _numbers(x).any(mine.contains)) x,
  ]..sort((a, b) => _when(b).compareTo(_when(a)));
}

DateTime _when(SecondHandDevice d) =>
    d.purchasedAt ?? d.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

/// Which box ('imei' or 'imei2') has a number still on a phone in the shop,
/// or null when every earlier record with it is sold.
String? imeiStillInShop(SecondHandDevice d, Iterable<SecondHandDevice> all) {
  for (final x in sameImeiAs(d, all)) {
    if (x.isSold) continue;
    final theirs = _numbers(x);
    if (theirs.contains(imeiKey(d.imei))) return 'imei';
    return 'imei2';
  }
  return null;
}

/// The latest sold record of the same phone, bought before [d]: shown on
/// [d]'s page as "Sold before on …".
SecondHandDevice? soldBefore(
  SecondHandDevice d,
  Iterable<SecondHandDevice> all,
) {
  for (final x in sameImeiAs(d, all)) {
    if (x.isSold && !_when(x).isAfter(_when(d))) return x;
  }
  return null;
}
