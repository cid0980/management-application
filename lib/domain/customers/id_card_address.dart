/// THE ADDRESS ON AN ID CARD, AS THE CUSTOMER'S OWN ADDRESS
///
/// A scanned card's words are kept with the ID details ("Address: ...",
/// "Pincode: ..."), and until now only some forms copied the address into
/// the customer's own Address, City and Pincode boxes. So a customer could
/// have a full address on their ID and an empty address on their record
/// (owner, 2026-12-22).
///
/// The rules here, used by every form that reads a card and by the one-time
/// fill of older customers:
///
/// - [addressFromIdCard] turns the card's address into the one line every
///   record keeps, shaped so that `parseAddress` splits it into the right
///   boxes: the district or town as the city, the pincode last, and the
///   state left out (an Aadhaar ends "..., Erode, Tamil Nadu - 638003", and
///   the state would otherwise land in the City box).
/// - [idAddressStep] says what a form does with it: fill an empty address,
///   ask before replacing a different one, or nothing.
/// - [customersToFillFromId] is the one-time fill: customers with an empty
///   address and an address in their ID details. Nothing already filled is
///   touched.
///
/// The ID details themselves are never changed: they stay as read.
library;

import '../common/address.dart';
import 'customer.dart';

/// States and union territories, as cards write them. Compared without
/// case, spaces or punctuation. Puducherry, Delhi and Chandigarh are not
/// here: there the state's name is the town's too, and it is the city.
const List<String> _states = [
  'Andhra Pradesh',
  'Arunachal Pradesh',
  'Assam',
  'Bihar',
  'Chhattisgarh',
  'Goa',
  'Gujarat',
  'Haryana',
  'Himachal Pradesh',
  'Jharkhand',
  'Karnataka',
  'Kerala',
  'Madhya Pradesh',
  'Maharashtra',
  'Manipur',
  'Meghalaya',
  'Mizoram',
  'Nagaland',
  'Odisha',
  'Orissa',
  'Punjab',
  'Rajasthan',
  'Sikkim',
  'Tamil Nadu',
  'Tamilnadu',
  'Telangana',
  'Tripura',
  'Uttar Pradesh',
  'Uttarakhand',
  'Uttaranchal',
  'West Bengal',
  'Andaman and Nicobar Islands',
  'Andaman & Nicobar Islands',
  'Dadra and Nagar Haveli and Daman and Diu',
  'Daman and Diu',
  'NCT of Delhi',
  'Jammu and Kashmir',
  'Jammu & Kashmir',
  'Ladakh',
  'Lakshadweep',
];

/// Without case, spaces or punctuation; letters of any script are kept, so
/// two addresses written in Tamil are told apart too.
String _plain(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[\s\p{P}\p{S}]', unicode: true), '');

final Set<String> _stateKeys = {for (final s in _states) _plain(s)};

/// A label some cards put before a part ("VTC: ", "PO: ", "District: ").
final RegExp _label = RegExp(
  r'^(vtc|po|p\.o\.?|post|sub\s*district|district|dist\.?|state|pin\s*code|pincode|pin|locality|landmark|street|house\s*no\.?|city|town|village)\s*[:\-.]\s*',
  caseSensitive: false,
);

final RegExp _pinAnywhere = RegExp(r'\b([1-9][0-9]{5})\b');

/// The card's [address] (and its [pincode], when read apart) as one line in
/// the shape every record keeps: "12 Gandhi Road, Karungalpalayam, Erode -
/// 638003". Empty when the card had no address.
String addressFromIdCard(String address, {String pincode = ''}) {
  var text = address.replaceAll(RegExp(r'[\r\n]+'), ', ').trim();
  if (text.isEmpty) return '';
  // The pincode: the one read apart, else the last one in the text.
  var pin = pincode.trim();
  final found = _pinAnywhere.allMatches(text).map((m) => m[1]!).toList();
  if (pin.isEmpty && found.isNotEmpty) pin = found.last;
  if (pin.isNotEmpty) {
    text = text.replaceAll(RegExp(r'\b' + RegExp.escape(pin) + r'\b'), ' ');
  }
  String? district;
  final pieces = <String>[];
  for (final raw in text.split(RegExp(r'\s*,\s*|\s+-\s+'))) {
    final labelled = _label.firstMatch(raw.trim());
    var piece = raw.trim();
    if (labelled != null) piece = piece.substring(labelled.end).trim();
    piece = piece.replaceAll(RegExp(r'^[\s,\-.:]+|[\s,\-.:]+$'), '').trim();
    if (piece.isEmpty) continue;
    final name = labelled?.group(1)?.toLowerCase().replaceAll(' ', '') ?? '';
    if (name.startsWith('pin')) continue;
    // The state is left out: it is not the city, and the shop's customers
    // live in its own state.
    final isDistrict =
        name == 'district' ||
        name.startsWith('dist') ||
        name == 'city' ||
        name == 'town';
    if (name == 'state' ||
        (!isDistrict && _stateKeys.contains(_plain(piece)))) {
      continue;
    }
    if (isDistrict) district = piece;
    // A part written twice (Aadhaar repeats the town as PO and district).
    if (pieces.any((p) => _plain(p) == _plain(piece))) continue;
    pieces.add(piece);
  }
  if (pieces.isEmpty) return pin;
  // The city: the district when the card named one, else the last part.
  final city = district ?? pieces.last;
  pieces.removeWhere((p) => _plain(p) == _plain(city));
  if (pieces.isEmpty) {
    // One part only: it is the address line, not a city.
    return joinAddress(line: city, pincode: pin);
  }
  return joinAddress(line: pieces.join(', '), city: city, pincode: pin);
}

/// The address kept in a customer's ID details ("Address: ..." and
/// "Pincode: ..." lines, as a scanned card writes them), as one line.
/// Empty when the details hold no address.
String addressFromIdDetails(String idDetails) {
  var address = '';
  var pin = '';
  for (final raw in idDetails.split('\n')) {
    final line = raw.trim();
    final at = line.indexOf(':');
    if (at <= 0) continue;
    final name = line.substring(0, at).trim().toLowerCase();
    final value = line.substring(at + 1).trim();
    if (value.isEmpty) continue;
    if (name == 'address') {
      address = address.isEmpty ? value : '$address, $value';
    } else if (name == 'pincode' || name == 'pin code') {
      pin = value;
    }
  }
  if (address.isEmpty) return '';
  return addressFromIdCard(address, pincode: pin);
}

/// What a form does with the card's address.
enum IdAddressStep {
  /// The card had no address, or the customer already has this one.
  nothing,

  /// The customer's address is empty: fill it from the card.
  fill,

  /// The customer has a different address: ask before replacing it.
  ask,
}

/// Two addresses are the same when their boxes say the same thing, whatever
/// the commas, spaces and capitals.
bool sameAddress(String a, String b) {
  final x = parseAddress(a);
  final y = parseAddress(b);
  String key(AddressParts p) => _plain('${p.line}${p.city}${p.pincode}');
  return key(x) == key(y) || _plain(a) == _plain(b);
}

/// Whether [fromCard] should fill, be asked about, or be left, given the
/// address the form holds now ([current]).
IdAddressStep idAddressStep({
  required String current,
  required String fromCard,
}) {
  if (fromCard.trim().isEmpty) return IdAddressStep.nothing;
  if (current.trim().isEmpty) return IdAddressStep.fill;
  if (sameAddress(current, fromCard)) return IdAddressStep.nothing;
  return IdAddressStep.ask;
}

/// The one-time fill of older customers: each customer (hidden ones too, not
/// deleted ones) whose address is empty and whose ID details hold an
/// address, with that address. Customers with any address are left as they
/// are.
List<Customer> customersToFillFromId(Iterable<Customer> customers) => [
  for (final c in customers)
    if (!c.deleted && c.address.trim().isEmpty)
      if (addressFromIdDetails(c.idDetails) case final a when a.isNotEmpty)
        c.copyWith(address: a),
];
