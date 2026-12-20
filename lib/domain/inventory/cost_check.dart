/// A COST AS BIG AS THE PHONE ITSELF
///
/// A repair or other cost typed on a second-hand phone that is as much as
/// was paid for the phone is nearly always a slip: the buy price typed into
/// the cost box. On 20 Dec 2026 a ₹25,000 phone got a ₹25,000 "repair" and
/// Reports showed a ₹20,000 loss on a ₹5,000 sale. Such a cost is asked
/// about before it is kept; it is not refused, because a phone bought dead
/// for little can need a big repair.
library;

import '../common/money.dart';

/// [cost] should be asked about: there is a buy price, and the cost is as
/// much as it or more.
bool costNeedsCheck(num cost, num buyPrice) =>
    buyPrice > 0 && cost > 0 && cost >= buyPrice;

/// The selling price after a repair cost, when "Add it to the selling
/// price" is ticked; unchanged when it is not.
num priceWithCost(num askingPrice, num cost, {required bool add}) =>
    add && cost > 0 ? roundMoney(askingPrice + cost) : askingPrice;
