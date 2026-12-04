/// AN ADDRESS IN THREE BOXES, KEPT AS ONE LINE
///
/// People expect the usual form: address line, city, pincode. Every record
/// in the app (bill, repair, handset, customer, printed pages) keeps the
/// address as ONE text, so nothing stored changes. The boxes join into that
/// text ("12 Gandhi Road, Erode - 638001"), and an older address typed as
/// free text is split back into the boxes as well as it can be: whatever
/// cannot be told apart stays in the first box, so nothing is lost.
library;

/// An Indian pincode: six digits, not starting with 0.
final RegExp _pin = RegExp(r'^[1-9][0-9]{5}$');

bool isValidPincode(String value) => _pin.hasMatch(value.trim());

class AddressParts {
  const AddressParts({this.line = '', this.city = '', this.pincode = ''});

  final String line;
  final String city;
  final String pincode;

  bool get isEmpty => line.isEmpty && city.isEmpty && pincode.isEmpty;
}

/// The one-line address from its boxes. Empty boxes are left out.
String joinAddress({String line = '', String city = '', String pincode = ''}) {
  final l = line.trim().replaceAll(RegExp(r'\s*,\s*$'), '');
  final c = city.trim();
  final p = pincode.trim();
  final place = [if (c.isNotEmpty) c, if (p.isNotEmpty) p].join(' - ');
  return [if (l.isNotEmpty) l, if (place.isNotEmpty) place].join(', ');
}

/// The boxes from a stored one-line address.
///
/// A trailing six-digit pincode (with or without " - " before it) goes in its
/// box, and the last comma-separated piece before it is the city when there
/// is more than one piece. Anything else stays in the address line.
AddressParts parseAddress(String text) {
  var rest = text.trim();
  if (rest.isEmpty) return const AddressParts();
  var pin = '';
  final m = RegExp(
    r'^(.*?)[\s,\-]*\b([1-9][0-9]{5})\s*$',
    dotAll: true,
  ).firstMatch(rest);
  if (m != null) {
    pin = m.group(2)!;
    rest = m.group(1)!.trim().replaceAll(RegExp(r'[\s,\-]+$'), '');
  }
  var city = '';
  final cut = rest.lastIndexOf(',');
  if (cut > 0 && cut < rest.length - 1) {
    city = rest.substring(cut + 1).trim();
    rest = rest.substring(0, cut).trim();
  }
  return AddressParts(line: rest, city: city, pincode: pin);
}
