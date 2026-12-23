/// ANOTHER PHONE FROM THE SAME SELLER
///
/// "Save & buy another" opens the next phone straight after the last one,
/// with the seller still at the counter: their signature, the moment they
/// agreed and the "ID checked" tick are this visit's, and come along.
///
/// "Buy another from this seller" on a phone's page can be weeks later. The
/// seller is the same person (name, numbers, ID card photos), but this is a
/// new visit: the phone is bought today, and the seller reads and signs again
/// for it, with their ID checked again (bug review 2026-12-23, #25).
library;

import '../common/dates.dart';
import 'second_hand_device.dart';

/// Whether the next phone from [seller] is bought on the same visit as
/// [seller] was: [justBought] by "Save & buy another", or bought today.
bool sameSellerVisit(
  SecondHandDevice seller, {
  required bool justBought,
  required DateTime now,
}) => justBought || isSameDay(seller.purchasedAt ?? seller.createdAt, now);
