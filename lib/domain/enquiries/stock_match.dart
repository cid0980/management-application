/// A PHONE CAME IN THAT SOMEBODY ASKED FOR
///
/// A customer asks for a Samsung M30 and none is in. A week later a Samsung
/// A30 or another M30 is bought in. The shop should ring that customer, and
/// it only can if somebody remembers the enquiry. This file remembers it: it
/// matches every open enquiry for a phone against the phones that came into
/// stock after it was asked (owner, 24 December 2026).
///
/// The rules, as the owner agreed them on 24 December:
///
/// - **Brand and series, not brand alone.** A Samsung M30 enquiry matches
///   other Samsung M phones (M31, M30s, M21). A Samsung S24 is not a match
///   for somebody who asked for an M30. The series is the letters in front
///   of the model number ([seriesOf]).
/// - **The same model is always "call now"**, whatever its price.
/// - **Price: about ₹2,000 either side of the budget** they gave
///   ([kMatchWindow]). With a "most they will pay", the window runs from the
///   budget less ₹2,000 to that most plus ₹2,000.
/// - **No budget written:** the last price the shop sold that same model at,
///   with the same window round it. Never sold: the price is not checked and
///   the match is only a "maybe", so staff decide whether to call.
/// - Inside the window: "call now". Outside it, or a phone with no price
///   yet: "maybe".
/// - A closed enquiry gets nothing. Each enquiry is told about each phone
///   once ([StockMatch.key]); the server's push and the phone's own reminder
///   use the same key, so nobody is told twice.
///
/// Pure rules, no Firebase. `functions/matches.js` does the same for push
/// when the app is closed; the tests of both hold the same cases.
library;

import '../common/money.dart';
import '../inventory/second_hand_device.dart';
import 'enquiry.dart';

/// How far a phone's price may be from what the customer said (rupees).
const num kMatchWindow = 2000;

/// A phone that came in this long ago is not news any more.
const Duration kMatchFresh = Duration(days: 14);

/// What an enquiry is about that is not somebody wanting a phone: a repair
/// enquiry also names a brand and a model (their own phone), and a trade-in
/// is them selling one.
const Set<String> kNotBuyingAbout = {'Repair', 'Accessory', 'Trade-in value'};

enum MatchStrength {
  /// Same model, or the same series inside their price: ring them.
  callNow,

  /// The same series, but the price is outside, not set, or there was
  /// nothing to check it against. Staff decide.
  maybe,
}

/// What the price was checked against.
enum MatchBasis {
  /// The budget they gave on the enquiry.
  budget,

  /// No budget: the last price the shop sold that model at.
  lastSold,

  /// No budget and never sold: the price was not checked.
  none,
}

/// One enquiry and one phone that may suit it.
class StockMatch {
  const StockMatch({
    required this.enquiry,
    required this.device,
    required this.asked,
    required this.strength,
    required this.sameModel,
    required this.basis,
    this.basisPrice = 0,
  });

  final Enquiry enquiry;
  final SecondHandDevice device;

  /// The phone they asked about, as written ("Samsung M30").
  final String asked;
  final MatchStrength strength;

  /// The very model they asked for.
  final bool sameModel;
  final MatchBasis basis;

  /// Their budget, or the last selling price, that the window is round.
  final num basisPrice;

  bool get callNow => strength == MatchStrength.callNow;

  /// Told once: the same on the phone and on the server.
  String get key => matchKey(enquiry.id, device.id);
}

String matchKey(String enquiryId, String deviceId) =>
    'match:$enquiryId:$deviceId';

/// Where an alert for a match opens: the enquiry, with the phone that came
/// in, so the page shows that phone and Make a bill sells it (flow review
/// #4). The server's push opens the same (functions/matches.js).
String matchRoute(String enquiryId, String deviceId) =>
    '/enquiries/$enquiryId?phone=${Uri.encodeQueryComponent(deviceId)}';

/// The route of a match as the app opens it.
extension StockMatchRoute on StockMatch {
  String get route => matchRoute(enquiry.id, device.id);
}

/// Brands written more than one way, and the name that goes in front of
/// the model when the brand is a sub-brand ("Redmi Note 12" is a Xiaomi).
const Map<String, (String, String)> _brandAliases = {
  'redmi': ('xiaomi', 'redmi'),
  'poco': ('xiaomi', 'poco'),
  'mi': ('xiaomi', 'mi'),
  'iphone': ('apple', 'iphone'),
};

/// Words that say nothing about which phone it is.
const Set<String> _filler = {'galaxy'};

List<String> _words(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
    .trim()
    .split(' ')
    .where((w) => w.isNotEmpty)
    .toList();

/// A phone as the matching reads it: its brand, the words of its model
/// (brand and filler words taken out), its series and the whole model.
class PhoneKey {
  const PhoneKey(this.brand, this.words);

  final String brand;
  final List<String> words;

  bool get isEmpty => brand.isEmpty || words.isEmpty;

  /// The whole model with no spaces: "m30s", "redminote12".
  String get model => words.join();

  /// "m" for M30, "redmi note" for Redmi Note 12, "iphone" for iPhone 13,
  /// "" for a model that is only a number (OnePlus 11).
  String get series => seriesOf(words);
}

/// [brand] and [model] as the matching reads them.
PhoneKey phoneKey(String brand, String model) {
  final brandWords = _words(brand);
  var b = brandWords.join(' ');
  final words = _words(model);
  // The brand written again in the model: "Samsung Galaxy M30".
  while (words.isNotEmpty && brandWords.contains(words.first)) {
    words.removeAt(0);
  }
  words.removeWhere(_filler.contains);
  final alias = _brandAliases[b];
  if (alias != null) {
    b = alias.$1;
    if (words.isEmpty || words.first != alias.$2) words.insert(0, alias.$2);
  }
  // An iPhone written only as its number ("Apple" "13").
  if (b == 'apple' && words.isNotEmpty && RegExp(r'^\d').hasMatch(words[0])) {
    words.insert(0, 'iphone');
  }
  return PhoneKey(b, words);
}

/// The series: every word before the first one with a number in it, and
/// the letters in front of that number.
String seriesOf(List<String> words) {
  final i = words.indexWhere((w) => RegExp(r'\d').hasMatch(w));
  if (i < 0) return words.join(' ');
  final lead = RegExp(r'^[a-z]*').stringMatch(words[i]) ?? '';
  return [...words.take(i), if (lead.isNotEmpty) lead].join(' ');
}

/// "Samsung M30" from the enquiry's list of extra phones: the first word is
/// the brand.
(String, String) _splitDevice(String d) {
  final t = d.trim();
  final space = t.indexOf(' ');
  if (space < 0) return (t, '');
  return (t.substring(0, space), t.substring(space + 1).trim());
}

/// The phones [e] asks about: (as written, brand, model).
List<(String, String, String)> _askedPhones(Enquiry e) => [
  if (e.brand.trim().isNotEmpty && e.model.trim().isNotEmpty)
    (e.device, e.brand, e.model),
  for (final more in e.moreModels)
    if (_splitDevice(more).$2.isNotEmpty)
      (more.trim(), _splitDevice(more).$1, _splitDevice(more).$2),
];

/// Whether [device] is a phone [e] asked for: the very model, or the same
/// brand and series, whatever its price. Used once the phone is sold to
/// the person who asked: their enquiry is answered (flow review #4).
bool askedForPhone(Enquiry e, SecondHandDevice device) =>
    askedPhoneFor(e, device) != null;

/// The phone [e] asked for that [device] answers, as written ("Samsung
/// M30"), or null when it answers none.
String? askedPhoneFor(Enquiry e, SecondHandDevice device) {
  for (final (label, brand, model) in _askedPhones(e)) {
    final m = matchOne(
      enquiry: e,
      asked: label,
      want: phoneKey(brand, model),
      device: device,
      stock: const [],
    );
    if (m != null) return label;
  }
  return null;
}

/// Whether [e] is somebody wanting a phone that is still waiting.
bool wantsPhone(Enquiry e) =>
    !e.closed && !kNotBuyingAbout.contains(e.about.trim());

/// The last price the shop sold [key]'s exact model at, 0 when never.
num lastSoldPrice(PhoneKey key, Iterable<SecondHandDevice> stock) {
  SecondHandDevice? last;
  DateTime? lastAt;
  for (final d in stock) {
    if (!d.isSold || (d.soldPrice ?? 0) <= 0) continue;
    final k = phoneKey(d.brand, d.model);
    if (k.brand != key.brand || k.model != key.model) continue;
    final at = d.soldAt ?? d.updatedAt ?? d.createdAt;
    if (last == null ||
        (at != null && (lastAt == null || at.isAfter(lastAt)))) {
      last = d;
      lastAt = at;
    }
  }
  return last?.soldPrice ?? 0;
}

/// When [d] came into the shop.
DateTime? cameInAt(SecondHandDevice d) => d.createdAt ?? d.purchasedAt;

/// The match of one asked phone with one stock phone, or null.
StockMatch? matchOne({
  required Enquiry enquiry,
  required String asked,
  required PhoneKey want,
  required SecondHandDevice device,
  required Iterable<SecondHandDevice> stock,
}) {
  if (want.isEmpty) return null;
  final have = phoneKey(device.brand, device.model);
  if (have.isEmpty || have.brand != want.brand) return null;
  final sameModel = have.model == want.model;
  if (!sameModel && have.series != want.series) return null;

  var basis = MatchBasis.none;
  num low = 0, high = 0, around = 0;
  if (enquiry.hasBudget) {
    basis = MatchBasis.budget;
    around = enquiry.budget;
    final top = enquiry.maxBudget > enquiry.budget
        ? enquiry.maxBudget
        : enquiry.budget;
    low = enquiry.budget - kMatchWindow;
    high = top + kMatchWindow;
  } else {
    final sold = lastSoldPrice(want, stock);
    if (sold > 0) {
      basis = MatchBasis.lastSold;
      around = sold;
      low = sold - kMatchWindow;
      high = sold + kMatchWindow;
    }
  }
  final price = device.askingPrice;
  final inside =
      basis != MatchBasis.none && price > 0 && price >= low && price <= high;
  return StockMatch(
    enquiry: enquiry,
    device: device,
    asked: asked,
    strength: sameModel || inside ? MatchStrength.callNow : MatchStrength.maybe,
    sameModel: sameModel,
    basis: basis,
    basisPrice: roundMoney(around),
  );
}

/// Every open enquiry for a phone, against every phone that came in after
/// it was asked and in the last [kMatchFresh], the best match for each
/// enquiry and phone, "call now" first, then the newest phone first.
List<StockMatch> stockMatches({
  required Iterable<Enquiry> enquiries,
  required Iterable<SecondHandDevice> stock,
  required DateTime now,
}) {
  final fresh = [
    // Only a phone the bill could sell today: one on the bench or waiting
    // for its price is told once it is ready (flow review #25).
    for (final d in stock)
      if (d.isSellable &&
          cameInAt(d) != null &&
          !cameInAt(d)!.isBefore(now.subtract(kMatchFresh)))
        d,
  ];
  if (fresh.isEmpty) return const [];
  final out = <StockMatch>[];
  for (final e in enquiries) {
    if (!wantsPhone(e)) continue;
    final asked = _askedPhones(e);
    if (asked.isEmpty) continue;
    final since = e.askedAt ?? e.createdAt;
    for (final d in fresh) {
      if (since != null && cameInAt(d)!.isBefore(since)) continue;
      StockMatch? best;
      for (final (label, brand, model) in asked) {
        final m = matchOne(
          enquiry: e,
          asked: label,
          want: phoneKey(brand, model),
          device: d,
          stock: stock,
        );
        if (m == null) continue;
        if (best == null ||
            (m.callNow && !best.callNow) ||
            (m.callNow == best.callNow && m.sameModel && !best.sameModel)) {
          best = m;
        }
      }
      if (best != null) out.add(best);
    }
  }
  out.sort((a, b) {
    if (a.callNow != b.callNow) return a.callNow ? -1 : 1;
    return cameInAt(b.device)!.compareTo(cameInAt(a.device)!);
  });
  return out;
}
